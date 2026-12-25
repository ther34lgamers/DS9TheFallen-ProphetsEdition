/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleAltImpactMark
*
*  Author        Simon Hallam
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleAltImpactMark expands CTV_ImpactMark;

#exec TEXTURE IMPORT NAME=M4RifleImpactMark1 FILE=Textures\JemM4ImpactMark.pcx

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  secondary constructor
  REVISIONS:    99-12-02 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local Rotator NewRot;

    Super.PostBeginPlay();

    NewRot = Rotation;
    NewRot.Roll += Rand(65536);
    SetRotation(NewRot);

    DrawScale *= (FRand() * 0.15) + 0.5250;
}

//
//
//
