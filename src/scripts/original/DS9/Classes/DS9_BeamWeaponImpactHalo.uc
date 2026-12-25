/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamWeaponImpactHalo
*
*  Author        Simon Hallam
*
*  Date          99-08-19
*
*  Portability   Platform dependent (unreal)
*
*  Description   A quad based impact halo designed to increase in size to a
*                preset maximum (acceleration & velocity params settable), wait
*                until the owning object kicks us over to the FadeOut state, then
*                fade out to nothing (acceleration & velocity params settable)
*                then destroy ourself
*********************************************************************************/
class DS9_BeamWeaponImpactHalo expands CTV_ImpactHalo;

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
      DESCRIPTION:  the sprite gets bigger
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local Rotator NewRot;

        NewRot = Rotation;
        NewRot.Roll += Rand(65536);
        SetRotation(NewRot);
    }
}

//
// initial defaults
//
