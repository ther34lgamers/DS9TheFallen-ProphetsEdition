/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SniperMuzzleFlash
*
*  Author        Simon Hallam
*
*  Date          00-08-10
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_SniperMuzzleFlash expands CTV_MuzzleFlash;

#exec TEXTURE IMPORT NAME=FederationPhaserRifleMuzzleFlash FILE=Textures\DS9_FederationPhaserRifleMuzzleFlashFX.PCX GROUP=Skins

/*****************************************************************************
  FUNCTION:     LockToWeaponTip
  DESCRIPTION:  Locks us to the tip of the gun
  REVISIONS:    00-01-18 Simon  -started-
*****************************************************************************/
event LockToWeaponTip()
{
    local vector NewLoc;

    local vector WeaponTipLocation;
    local rotator Rot;
    local vector AxesX, AxesY, AxesZ;

    SetLocation(CTV_Weapon(Owner).WeaponTipLocation + CTV_Weapon(Owner).WeaponAxesX * 30.0 - CTV_Weapon(Owner).WeaponAxesZ * 20.0 );
}

