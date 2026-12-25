/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamWeaponMuzzleFlash
*
*  Author        Simon Hallam
*
*  Date          99-09-15
*
*  Portability   Platform dependent (unreal)
*
*  Description   A sprite based muzzle flash designed to increase in size to a
*                preset maximum (acceleration & velocity params settable), wait
*                until the owning object kicks us over to the FadeOut state, then
*                fade out to nothing (acceleration & velocity params settable)
*                then destroy ourself
*********************************************************************************/
class DS9_BeamWeaponMuzzleFlash expands CTV_MuzzleFlash;

/*****************************************************************************
  FUNCTION:     WhatShouldIDoAfterFadeIn
  DESCRIPTION:  gets called after we've faded all the way in
  REVISIONS:    99-09-16 Simon -started-
*****************************************************************************/
function WhatShouldIDoAfterFadeIn()
{
    GoToState('Idle');
}

/*****************************************************************************
  STATE:        Idle
  DESCRIPTION:  Does absolutely nothing, we expect our parent class to kick us
                into the FadeOut state whenever it feels like it - this is so
                weapons with long beam times can have an extended muzzle flash
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
state Idle
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  locks us to the weapon tip
      REVISIONS:    00-01-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        LockToWeaponTip();
    }
}

//
// initial defaults
//
