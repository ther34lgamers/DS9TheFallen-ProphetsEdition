/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianPhaserFX
*
*  Author        Simon Hallam
*
*  Date          00-03-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardassianPhaserFX expands DS9_BajoranPhaserFXPlayer;


/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    HeadVelocity = class'DS9_CardassianPhaser'.default.ProjectileSpeed;
    Super.PostBeginPlay();
    BeamSectionColorFilter = vect(1.0, 0.3, 0.5);
    TailParticleColorFilter = vect(1.0, 0.3, 0.5);
}


