/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Tricorder_Actor
*
*  Author        Michel de Messieres
*
*  Date          06-7-00
*********************************************************************************/

class DS9_Tricorder_Actor extends Decoration;

var float KillAmbientInThisTime;

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	if( KillAmbientInThisTime > 0 )
	{
		KillAmbientInThisTime -= DeltaTime;
		if( KillAmbientInThisTime <= 0 )
		{
			KillAmbientInThisTime = 0.0;
			AmbientSound = None;
		}
	}
}

/*****************************************************************************
  FUNCTION:        TempScan
*****************************************************************************/
function TempScan( float time )
{
	AmbientSound=Sound'DS9.HudSounds.H_TricorderScan';
	SoundVolume = 100;
	KillAmbientInThisTime = time;
}

/*****************************************************************************
  FUNCTION:        defaultproperties
*****************************************************************************/
