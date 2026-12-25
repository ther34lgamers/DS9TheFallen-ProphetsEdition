/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_IKControl
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Manipulate bones
*
*********************************************************************************/

class CTVE_IKControl expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() enum	EIKType
{
	IK_Head
}IKType;
var() name	TargetActorTag;
var() float Duration;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var pawn ControlledPawn;

//-----------------------------------
function PostBeginPlay()
//-----------------------------------
{
	Disable('Tick');
}

//-----------------------------------
function Tick( float DeltaTime )
//-----------------------------------
{
	if ( bActive && ControlledPawn != None )
	{
		ControlledPawn.HeadTargetTimer = Level.TimeSeconds + 1;
		return;
	}
	Disable('Tick');
}

// Freeze some actors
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

	// Find the target actor
	if ( TargetActorTag != '' )
		foreach AllActors( class 'Actor', A, TargetActorTag )
			break;

	// Find the actor to control
	if ( A != None )
		if( Event != '' )
			foreach AllPawns( class 'pawn', ControlledPawn, Event )
			{
				ControlledPawn.HeadTarget = A;
				if ( Duration > 0 )
					ControlledPawn.HeadTargetTimer = Level.TimeSeconds + Duration;
				else
				{
					ControlledPawn.HeadTargetTimer = Level.TimeSeconds + 1;
					Enable('Tick');
				}
				break;
			}

	if ( Next != None )
		Next.Trigger( Self, None );
}

// Stop moving & animating actors and trigger next commander
//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local pawn P;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive=false;

	if( Event != '' )
		foreach AllPawns( class 'Pawn', P, Event )
			P.HeadTarget = None;
}

//-----------------------------------
