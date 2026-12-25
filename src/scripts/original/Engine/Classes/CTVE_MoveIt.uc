/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_MoveIt
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Moves an actor
*
*********************************************************************************/

class CTVE_MoveIt expands CTVE_Commander;

// NOTES:
// This MoveIt commander moves & animates actors (optional) (can move multiple actors)
// This is usually used for a simple latent move, or instant "pop" to new location.
// Otherwise you should use the spline system for more complex moves and animations.

// Place it where you want your actor to move to.
// Set the directional arrow in the direction you want actor to face when done moving.
// Set the 'Event' variable to indicate which actors to move.
// Triggers the next commander when done moving (latent)

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() enum EMoveType			// How to move the actor
{
	MT_Instant,					// "Pop" actor to this new location (default)
	MT_Latent,					// Move actor to this location over time
}MoveType;

var()	bool	bLockToFloor;	// Whether to lock the moving actor to the floor (default = true)
var()	float	MoveSpeed;		// Rate to move if using MT_Latent (units per second)
var()	name	MoveAnimation;	// Animation to play when moving, if any. (will loop until move is done)
var()	name	ExitAnimation;	// Animation to tween to when done, if any.
var()	float	AnimationRate;	// Speed to play the animation (default 1.0) 
var()	float	TweenRate;		// Rate to tween between animations in seconds (default 0.1)

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal

//-----------------------------------
function ProxyTick( actor A, float DeltaTime )
//-----------------------------------
{
	local vector	NewLocation, Move, HitLocation, HitNormal;
	local rotator	Rot;
	local float		Distance, Movelength, Latency;

	if ( MoveType == MT_Instant )
		return;

	// Move this actor towards target at a certain speed
	Move = Location - A.Location;
	if ( bLockToFloor )
		Move.Z = 0.0;
	Distance = VSize(Move);
	Movelength = MoveSpeed * DeltaTime;
	if ( Distance > Movelength )
		Move = Move * (MoveLength / Distance);
	NewLocation = A.Location + Move;

	// Try to find floor?
	if ( bLockToFloor )
	{
		if ( Trace( HitLocation, HitNormal, NewLocation + vect(0,0,-100), NewLocation ) != None )
		{
			NewLocation = HitLocation;
			NewLocation.Z += A.CollisionHeight + 1.0;
			if ( HitNormal.Z < 1.0 )
			{
				HitLocation = NewLocation;
				HitLocation.Z += CollisionRadius;
				A.SetLocation( HitLocation );
				A.Move( NewLocation - HitLocation );
			}
			else
				A.SetLocation( NewLocation );
		}
		else
			A.SetLocation( NewLocation );
	}
	else
		A.SetLocation( NewLocation );

	// Interpolate to new rotation
	if ( Distance <= 1.0 )
		Rot = Rotation;
	else
		Rot = rotator( Move );
	A.SetRotation( InterpolateRotation( A.Rotation, Rot, FClamp( DeltaTime * 3.0, 0.0, 1.0 ) ) );

//	log("F: " $A.Location $" T: " $Location $" N: " $NewLocation $" H: " $HitLocation $" M: " $Move );

	// Check if we're done moving and rotating
	Rot -= A.Rotation;
	if ( Distance <= 2.0 && Abs(Rot.Pitch)<300 && Abs(Rot.Yaw)<300 && Abs(Rot.Roll)<300 )
		UnTrigger( self, None );

//	log("D: " $Distance $" R: " $Rot );

}

//-----------------------------------
function StopMoving( actor A )
//-----------------------------------
{
	if ( A.MoveCommander == self )
	{
		A.MoveCommander = None;
		if ( A.AnimCommander == None )
		{
			if( A.PreferredExitFrozenState != '' )
				A.GotoState(A.PreferredExitFrozenState);
			else
				A.GotoState('Auto');
		}
		if ( ExitAnimation != '' )
			A.TweenAnim( ExitAnimation, TweenRate );
	}
}

// Start moving & animating actors
//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( bActive )
		return;
	bActive = true;

	// If no event is set, but the caller is a commander, use this commanders event
	if ( Event == '' && Other.IsA('CTVE_Commander') )
		Event = Other.Event;

//	log("Trigger Moveit - " $Event );

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
			// Tell other commanders this actors now mine
			if ( A.MoveCommander != None )
				A.MoveCommander.UnTrigger( Self, None );
			// Tell this actor he's now under my control
			A.GotoState('Frozen');
			A.MoveCommander = self;
			// Instantly move, or set up for latent movement
			if ( MoveType == MT_Instant )
			{
				A.SetLocation( Location );
				A.SetRotation( Rotation );
			}
			if ( MoveAnimation != '' )
				A.LoopAnim( MoveAnimation, AnimationRate, TweenRate );
		}
	}

	// Trigger next immediately?
	if ( MoveType == MT_Instant )
	{
		if ( Next != None )
			Next.Trigger( Self, None );
		UnTrigger( self, None );
	}
}

// Stop moving & animating actors and trigger next commander
//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive=false;

//	log("UnTrigger Moveit - " $Event );

	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			if ( A.MoveCommander == self )
				StopMoving( A );

	// Trigger next when done?
	if ( MoveType != MT_Instant )
		if ( Next != None )
			Next.Trigger( Self, None );
}

//-----------------------------------
