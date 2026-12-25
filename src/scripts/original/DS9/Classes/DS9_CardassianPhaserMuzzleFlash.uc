/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianPhaserMuzzleFlash
*
*  Author        Simon Hallam
*
*  Date          00-03-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardassianPhaserMuzzleFlash expands DS9_PhaserMuzzleFlash;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  Makes this version of the muzzle flash look redder
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    Super.PostBeginPlay();
    ColorFilter = vect(1.0, 0.3, 0.5);
}

