/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ImpactMark
*
*  Author        Lee Cooper	
*
*  Date          99-10-4
*
*  Portability   Platform dependent (unreal)
*
*  Description	Base class of impact pock marks.
*********************************************************************************/
class CTV_ImpactMark expands CTV_Quad
	abstract;


var(CTV_ImpactMark) float MarkSize;
var(CTV_ImpactMark) float CurvatureThreshold;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  secondary constructor
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local Rotator NewRot;

    Super.PostBeginPlay();

    NewRot = Rotation;
    NewRot.Roll += Rand(65536);
    SetRotation(NewRot);

    DrawScale *= (FRand() * 0.3) + 0.7;
}

//
// initial defaults
//
