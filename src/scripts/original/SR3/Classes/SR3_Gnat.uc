/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Gnat
*
*  Author        Lee Cooper
*
*  Date          99-10-19
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*		
*		See SR3_GnatSwarm for list/explanation of editable parameters.
*
*********************************************************************************/

class SR3_Gnat expands SR3_SwarmObject;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-11-04 Lee  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();

	AttachedSound[0].SoundPitch = 78;
	AttachedSound[1].SoundPitch = 78;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
