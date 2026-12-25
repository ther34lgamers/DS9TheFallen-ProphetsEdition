/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_TriggerControl
*
*  Author        Michel de Messieres
*
*  Description  Triggers that cover large areas can fail - this is for player only
*
*********************************************************************************/
class CTV_TriggerControl expands Keypoint;

var bool bPlayerIn;			// is player in my zone
var float CheckTime;		// time between checks

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	SetTimer( CheckTime, True );	// every CheckTime seconds we process player
}

/*****************************************************************************
  FUNCTION:     Timer
*****************************************************************************/
function Timer()
{
	local vector v;
	v = Location - Level.Player.Location;

	if( v.Z < CollisionHeight && v.Z > -CollisionHeight ) 
	{
		v.Z = 0;
		if( VSize( v ) < CollisionRadius )
		{
			// we are in zone
			if( ! bPlayerIn )
			{
				DoTrigger();
				bPlayerIn = True;
				return;
			}
			else
				return;
		}
	}

	if( bPlayerIn )
	{
		DoUnTrigger();
		bPlayerIn = False;
	}
}

/*****************************************************************************
  FUNCTION:     DoTrigger
*****************************************************************************/
function DoTrigger()
{
	local Actor A;
	if( Event == '' )
		return;
	ForEach AllActors( class 'Actor', A, Event )	// send the Trigger		
		A.Trigger( Self, None );
}

/*****************************************************************************
  FUNCTION:     DoUnTrigger
*****************************************************************************/
function DoUnTrigger()
{
	local Actor A;
	if( Event == '' )
		return;
	ForEach AllActors( class 'Actor', A, Event )	// send the UnTrigger		
		A.UnTrigger( Self, None );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
