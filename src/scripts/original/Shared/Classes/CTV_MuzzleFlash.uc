/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_MuzzleFlash
*
*  Author        Simon Hallam
*
*  Date          99-09-16
*
*  Portability   Platform dependent (unreal)
*
*  Description   A sprite based muzzle flash designed to increase in size to a
*                preset maximum (acceleration & velocity params settable), then
*                fade out to nothing (acceleration & velocity params settable)
*                then destroy ourself
*********************************************************************************/
class CTV_MuzzleFlash expands CTVE_Sprite;

//
// variables (like you couldn't tell!)
//
var() float MaxDrawScale;
var() float DrawScaleVelocity;
var() float DrawScaleAcceleration;
var() float ScaleGlowVelocity;
var() float ScaleGlowAcceleration;
var vector WeaponTipOffsetNPC;

/*****************************************************************************
  FUNCTION:     LockToWeaponTip
  DESCRIPTION:  Locks us to the tip of the gun
  REVISIONS:    00-01-18 Simon  -started-
*****************************************************************************/
event LockToWeaponTip()
{
    local vector WeaponTipLocation;
    local rotator Rot;
    local vector AxesX, AxesY, AxesZ;

    if(Owner == None)
        return;

    if(Owner.IsA('CTV_Weapon'))
        SetLocation(CTV_Weapon(Owner).WeaponTipLocation);
    else
    {
		if( CTV_AiPawn( Owner ) != None && CTV_AiPawn( Owner ).Phaser != None )
			CTV_AiPawn( Owner ).Phaser.C3DGetAttachPtCoords( 'FirePoint', WeaponTipLocation, Rot );
		else if( Pawn( Owner ) != None )
			Owner.C3DGetAttachPtCoords('GunTip', WeaponTipLocation, Rot);
		else
			Owner.C3DGetAttachPtCoords('FirePoint', WeaponTipLocation, Rot);

//        if(WeaponTipOffsetNPC.X != 0.0 ||
//           WeaponTipOffsetNPC.Y != 0.0 ||
//           WeaponTipOffsetNPC.Z != 0.0)
//        {
            GetAxes(Rot, AxesX, AxesY, AxesZ);
            WeaponTipLocation += AxesX * WeaponTipOffsetNPC.X +
                                 AxesY * WeaponTipOffsetNPC.Y +
                                 AxesZ * WeaponTipOffsetNPC.Z;
//        }

        SetLocation(WeaponTipLocation);
    }
}

/*****************************************************************************
  FUNCTION:     WhatShouldIDoAfterFadeIn
  DESCRIPTION:  gets called after we've faded all the way in
  REVISIONS:    99-09-16 Simon -started-
*****************************************************************************/
function WhatShouldIDoAfterFadeIn()
{
    GoToState('FadeOut');
}

/*****************************************************************************
  STATE:        FadeIn
  DESCRIPTION:  We've just been created, increase our DrawScale to it's max
                value (DrawScaleMax) then kick into the Idle state waiting for
                our owner object to tell us when to fade out
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
auto state FadeIn
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite gets bigger
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        LockToWeaponTip();

        DrawScale+= DrawScaleVelocity * DeltaTime;
        ScaleGlowVelocity += ScaleGlowAcceleration * DeltaTime;

        if(DrawScale > MaxDrawScale)
        {
            DrawScale = MaxDrawScale;
            WhatShouldIDoAfterFadeIn();
        }
    }
}

/*****************************************************************************
  STATE:        FadeOut
  DESCRIPTION:  yousay weesa gonna fadeout & die?
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
state FadeOut
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite fades out, we kill ourself when ScaleGlow is less
                    than Zero
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        LockToWeaponTip();

        ScaleGlow += ScaleGlowVelocity * DeltaTime;
        ScaleGlowVelocity += ScaleGlowAcceleration * DeltaTime;

        if(ScaleGlow < 0.0)
            Destroy();
    }
}

//
// initial defaults
//
