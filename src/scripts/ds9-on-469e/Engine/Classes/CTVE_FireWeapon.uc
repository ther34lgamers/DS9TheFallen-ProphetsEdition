/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_FireWeapon
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Makes an actor fire his weapon on command
*
*********************************************************************************/

class CTVE_FireWeapon expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() name	FiringActorTag;				// The actor who will be firing
var() name	TargetActorTag;				// An optional actor to target
var() float	MinTimeBetweenShots;		// Minimum time between each shot
var() float	MaxTimeBetweenShots;		// Maximum time between each shot
var() int	ShotsPerSalvo;				// Maximum shots to fire each salvo
var() int	TimesToRepeatSalvo;			// How many times to repeat this salvo
var() float MinTimeBetweenSalvos;		// Minimum time between salvos
var() float MaxTimeBetweenSalvos;		// Maximum time between salvos

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal
var int		ShotsFired;
var int		RepeatsPlayed;
var actor	FiringActor;
var actor	TargetActor;

//-----------------------------------
function PreBeginPlay()
//-----------------------------------
{
	Disable('Tick');
}

//-----------------------------------
function FireWeapon()
//-----------------------------------
{
	FiringActor.CutSceneFire( TargetActor );
	ShotsFired++;
	if ( ShotsFired < ShotsPerSalvo )
		SetTimer( MinTimeBetweenShots + (FRand()*(MaxTimeBetweenShots-MinTimeBetweenShots)), false );
	else
	{
		ShotsFired = 0;
		RepeatsPlayed++;
		if ( RepeatsPlayed < TimesToRepeatSalvo )
			SetTimer( MinTimeBetweenSalvos + (FRand()*(MaxTimeBetweenSalvos-MinTimeBetweenSalvos)), false );
		else
		{
			SetTimer( 0.0, false );
			UnTrigger( None, None );
		}
	}
}

//-----------------------------------
function Timer()
//-----------------------------------
{
	if ( FiringActor != None )
		FireWeapon();
}

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	bActive = true;

	// Find the firing actor
	if ( FiringActorTag != '' )
		foreach AllActors( class 'Actor', FiringActor, FiringActorTag )
			break;
	if ( FiringActor != None )
	{
		// Find any target actor
		if ( TargetActorTag != '' )
			foreach AllActors( class 'Actor', TargetActor, TargetActorTag )
				break;
		FireWeapon();
	}
	else
	{
		log("ERROR: " $self $" could not find actor to match tag '" $FiringActorTag $"'" );
		UnTrigger( None, None );
	}
}

//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive = false;

	if ( Next != None )
		Next.Trigger( Self, None );
}

//-----------------------------------

defaultproperties
{
      Texture=68
      MinTimeBetweenShots=0.100000
      MaxTimeBetweenShots=0.100000
      ShotsPerSalvo=1
      MinTimeBetweenSalvos=1.000000
      MaxTimeBetweenSalvos=1.000000
      bStatic=False
      bDirectional=False
}
