/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianPhaserEndcap
*
*  Author        Simon Hallam
*
*  Date          00-03-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardassianPhaserEndcap expands DS9_BajoranPhaserEndcap;


/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-03-21 Simon  -started-
                00-03-23 Simon  Added color filter stuff.
*****************************************************************************/
function PostBeginPlay()
{
    Super.PostBeginPlay();
    ColorFilter = vect(1.0, 0.5, 0.7);
//    StationaryMM.ColorFilter = vect(1.0, 0.5, 0.7);
//    CameraFacingMM.ColorFilter = vect(1.0, 0.5, 0.7);
}


