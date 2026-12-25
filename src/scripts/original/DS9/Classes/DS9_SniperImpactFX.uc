/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SniperImpactFX
*
*  Author        Simon Hallam
*
*  Date          00-08-14
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_SniperImpactFX expands projectile;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-08-14 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    PlayDummySound(1.0, 256.0);
//    PlaySound(sound'DS9_Audio_PhaserRifleSniperFire1', SLOT_None, 1.0, TRUE, 1000, , FALSE);
	SetTimer(1.0, FALSE);
}

/*****************************************************************************
  FUNCTION:     Timer
  DESCRIPTION:
  REVISIONS:    00-08-14 Simon  -started-
*****************************************************************************/
function Timer()
{
    Destroy();
}

//
// initial defaults
//
