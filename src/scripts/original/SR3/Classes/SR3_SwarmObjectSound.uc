/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_SwarmObjectSound
*
*  Author        Lee Cooper
*
*  Date          99-10-19
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*		
*		See relevant SR3_XXXXXXSwarm class for list/explanation of editable parameters.
*
*********************************************************************************/

class SR3_SwarmObjectSound expands Decoration;

#exec AUDIO IMPORT NAME=SR3_SwarmObjectS1 FILE=Sounds\SR3_SwarmObject_01.wav

var sound	SwarmSnd;

function Activate()
{
	AmbientSound=SwarmSnd;
}

function Deactivate()
{
	AmbientSound=None;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
