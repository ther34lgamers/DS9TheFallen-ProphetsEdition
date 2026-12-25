/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_Animator
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Animates an actor
*
*********************************************************************************/

class CTVE_Animator expands CTVE_Commander;

// NOTES:
// This animation commander animates actors (can animate multiple actors)
// Set the 'Event' variable to indicate which actors to animate.
// Triggers the next commander when done animating (latent)

enum EAnimGroup
{
	AGP_FullBody,
	AGP_UpperTorso,
	AGP_LowerTorso
};

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var()	name	Animation;		// Animation sequence to play
var()	name	ExitAnimation;	// Animation to tween to when done (if any)
var()	int		LoopsToPlay;	// How many loops to play (0 = infinite, default 1)
var()	float	SecondsToPlay;	// How many seconds to play (works in combination with LoopsToPlay)
var()	float	AnimationRate;	// Speed to play the animation (default 1.0) 
var()	float	TweenRate;		// Rate to tween between animations in seconds (default 0.1)
var()	bool	bDivideRateBySplineSpeed; // Divide the animation rate by spline movement speed (ie. slow down as spline speed slows)
var()	EAnimGroup AnimationGroup;	// Which anim group to play the animation upon
//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var(debug) int		LoopsPlayed;	// How many loops of this animation we've played
var(debug) float	SecondsPlayed;	// How many seconds we've been playing this particular animation
var(debug) actor	Controller;		// Because we may be playing anims on multiple actors, only use one actor as the controller
var(debug) CTVE_Spline SpeedSpline;	// Spline used to adjust speed

//-----------------------------------
function int GetAnimationGroup()
//-----------------------------------
{
	return AnimationGroup;
}

// Check to see if we're done animating
//-----------------------------------
function CheckForDone()
//-----------------------------------
{
	if ( LoopsToPlay > 0 && LoopsPlayed >= LoopsToPlay && SecondsPlayed >= SecondsToPlay )
		UnTrigger( self, None);
}

//-----------------------------------
function ProxyTick( actor A, float DeltaTime )
//-----------------------------------
{
	if ( A != Controller )
		return;

	// May need to adjust animation playback speed to suit speed of spline
	if ( bDivideRateBySplineSpeed && SpeedSpline != None )
		A.AnimRate = SpeedSpline.TimeSpeed / AnimationRate;

//	log("Animrate: " $A $"    " $A.AnimSequence $"   " $A.AnimFrame $"   "  $A.AnimRate);

	SecondsPlayed+=DeltaTime;
	CheckForDone();
}

// Called by animating actor on receiving an AnimEnd event
//-----------------------------------
function ProxyAnimEnd( actor A )
//-----------------------------------
{
	// Return if receiving "tween done" event
	if ( A != Controller || A.AnimFrame < 0.0 )
		return;

	LoopsPlayed++;
	CheckForDone();

	if ( bActive && Animation != '' && A.AnimCommander == self )
		StartAnim( A, 0 );

//	log("Anim: " $LoopsPlayed $"   " $A);
}

//-----------------------------------
function ProxyC3DAnimEnd( actor A, name AnimGroup )
//-----------------------------------
{
	// Return if not controller
	if ( A != Controller )
		return;

	LoopsPlayed++;
	CheckForDone();

	if ( bActive )
	{
		if ( Animation != '' && A.AnimCommander == self )
			StartAnim( A, 0 );
	}
	else
		A.C3DTweenOutAnim( AnimGroup, 0.1 );

//	log("C3DAnim: " $LoopsPlayed $"   " $A);
}

//-----------------------------------
function StartAnim( actor A, float TweenTime )
//-----------------------------------
{
	local float	Rate;

	if ( Animation == '' )
		return;

	// Play animation, may need to adjust by spline speed
	if ( bDivideRateBySplineSpeed && SpeedSpline != None )
		Rate = SpeedSpline.TimeSpeed / AnimationRate;
	else
		Rate = AnimationRate;

	if ( AnimationGroup == AGP_FullBody )
	{
		// Force a tween time if we're not currently playing the correct animation
		if ( A.AnimSequence != Animation )
			TweenTime = 0.1;
		A.PlayAnim( Animation, Rate, TweenTime );
	}
	else if ( AnimationGroup == AGP_UpperTorso )
		A.C3DPlayAnim( 'UpperTorso', Animation, true, Rate, TweenTime, 'Bip01_Spine', false, false, false );
	else
		A.C3DPlayAnim( 'LowerTorso', Animation, true, Rate, TweenTime, 'Bip01_Spine', false, false, false );
}

//-----------------------
function PreBeginPlay()
//-----------------------
{
	local CTVE_Spline S;
	local CTVE_Commander C, N;

	Super.PreBeginPlay();

//	bDivideRateBySplineSpeed = false;
//	AnimationRate = 1.0;

	// If we want to adjust animation rate by spline speed, we'll have to find the spline we're associated with
	if ( bDivideRateBySplineSpeed )
	{
		if ( Spline != None )
		{
			// We already had the speed spline
			SpeedSpline = Spline;
		}
		else
		{
			// See if we're attached to a spline
			foreach AllActors( class 'CTVE_Spline', S )
			{
				C = S.Commander;
				// Search through commanders attached to this spline
				while( SpeedSpline == None && C != None )
				{
					if ( C == self )
					{
						SpeedSpline = S;
						break;
					}
					N = C.Next;
					// Search through the commanders attached to this commander
					while( SpeedSpline == None && N != None )
					{
						if ( N == self )
						{
							SpeedSpline = S;
							break;
						}
						N = N.Next;
					}
					C = C.Commander;
				}
				if ( SpeedSpline != None )
					break;
			}
		}
	}
}

// Start animating actors
//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A, C;

	SecondsPlayed = 0.0;
	LoopsPlayed = 0;
	bActive=true;

	// If no event is set, but the caller is a commander, use this commanders event
	if ( Event == '' && Other.IsA('CTVE_Commander') )
		Event = Other.Event;

//	log("Trigger Animator: " $Event $" - " $Animation );

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
//			log("Trigger Animator: " $A );
			// Tell other commanders this actors now mine, or just freeze the actor
			if ( A.AnimCommander != None && A.AnimCommander != self )
			{
				C = A.AnimCommander;
				A.AnimCommander = self;
				C.UnTrigger( Self, None );
			}
			else
			{
				A.AnimCommander = self;
				A.GotoState('Frozen');
			}
			Controller = A;
			StartAnim( A, TweenRate );
		}
	}
}

// Stop animating actors and trigger next commander
//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	// If we were never active or we're forced to only untrigger when the spline ends, abort.
	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive=false;

//	log("UnTrigger Animator" $Event $" - " $Animation );

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
			if ( A.AnimCommander == self )
			{
				A.AnimCommander = None;
				if ( A.MoveCommander == None )
				{
					if( A.PreferredExitFrozenState != '' )
						A.GotoState(A.PreferredExitFrozenState);
					else
						A.GotoState('Auto');
				}
				if ( ExitAnimation != '' )
					A.TweenAnim( ExitAnimation, TweenRate );
				else
					AnimRate = 0.0;
			}
		}
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

//-----------------------------------
