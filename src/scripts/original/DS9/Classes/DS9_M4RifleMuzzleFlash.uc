/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleMuzzleFlash
*
*  Author        Simon Hallam
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleMuzzleFlash expands CTV_MuzzleFlash;

//
// get the graphic resources we need
//
#exec TEXTURE IMPORT NAME=M4RifleMuzzleFlash FILE=..\ds9\Textures\jm4rmf02.flc

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-05-08 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    WeaponTipOffsetNPC.X = 0.0;
    WeaponTipOffsetNPC.Y =-8.0;
    WeaponTipOffsetNPC.Z = 0.0;
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  Locks us to the tip of the gun
  REVISIONS:    99-12-01 Simon  -started-
*****************************************************************************/
event Tick(float DeltaTime)
{
    LockToWeaponTip();
}

/*****************************************************************************
  STATE:        Wait
  DESCRIPTION:  Hang around for a while before triggering the FadeOut state
  REVISIONS:    99-12-01 Simon  -started-
*****************************************************************************/
auto state Wait
{
Begin:

    Sleep(0.2);
    GoToState('FadeOut');
}

//
// defaults
//
