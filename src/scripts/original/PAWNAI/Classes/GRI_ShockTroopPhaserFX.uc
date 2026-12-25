/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         GRI_ShockTroopPhaserFX
*
*  Author        Simon Hallam
*
*  Date          00-06-05
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class GRI_ShockTroopPhaserFX expands DS9_BajoranPhaserFX;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-06-05 Simon  -started-
                00-06-07 Simon  Rollback to revious version of this function
                                (we like this thing being green!)
                00-07-28 Simon  Didn't like it green after all, is now
                                filtered purple
*****************************************************************************/
function PostBeginPlay()
{
    Super.PostBeginPlay();
    BeamSectionColorFilter = vect(0.8, 0.0, 1.0);
    TailParticleColorFilter = vect(0.8, 0.0, 1.0);
}

/*****************************************************************************
  FUNCTION:     CalcWeaponTipRotationAndLocation
  DESCRIPTION:
  REVISIONS:    00-06-07 Simon  Based on GRI_ShockTroopCutterFX.uc
*****************************************************************************/
function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local vector	WeaponAxesY, WeaponAxesZ;
	local vector	Loc;
	local Rotator	Rot;

	if ( Owner == None )
		return;

	GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);

}


