/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_BoxLocker
*
*  Author        Lee Cooper
*
*  Date          99-10-26
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class JER_BoxLocker expands DS9_Drum;

#exec MESH C3DIMPORT MESH=JER_BoxLockerMsh C3DFILE=MODELS\JER_BoxLocker.c3d

function PostBeginPlay()
{
	if( Contents == None )
		Contents = class'DS9.DS9_BajoranHypoSpray';

	Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-10-26 Lee  -started-
*****************************************************************************/
