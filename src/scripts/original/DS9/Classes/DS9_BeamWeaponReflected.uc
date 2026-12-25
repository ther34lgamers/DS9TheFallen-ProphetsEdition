/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamWeaponReflected
*
*  Author        Simon Hallam
*
*  Date          99-09-18
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_BeamWeaponReflected expands DS9_BeamWeaponFX;

//
// import the graphic resources we'll need
//
#exec Texture Import Name=DrillMachineBeamTex_00 File=textures\XFedHandPhaserFX_a00.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_01 File=textures\XFedHandPhaserFX_a01.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_02 File=textures\XFedHandPhaserFX_a02.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_03 File=textures\XFedHandPhaserFX_a03.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_04 File=textures\XFedHandPhaserFX_a04.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_05 File=textures\XFedHandPhaserFX_a05.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_06 File=textures\XFedHandPhaserFX_a06.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=DrillMachineBeamTex_07 File=textures\XFedHandPhaserFX_a07.pcx Mips=Off Mask=Off Flags=2

var bool bCalledKillEverythingNicely;

event Spawned()
{
	RealOwner = Owner;
    SetOwner(None);
}

function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local vector WeaponAxesY, WeaponAxesZ;

    if(OwnerHitForceField != None && OwnerHitForceField.ForceField != None)
    {
        WeaponTipLocation = OwnerHitForceField.HitLocation + OwnerHitForceField.HitNormal;
        WeaponTipRotation = Rotator(OwnerHitForceField.BeamAxesX - 2 * (OwnerHitForceField.BeamAxesX DOT OwnerHitForceField.HitNormal) * OwnerHitForceField.HitNormal);
    }
    else
    {
        if(!bCalledKillEverythingNicely)
        {
            if(OwnerHitForceField != None)
                OwnerHitForceField.ReflectBeam = None;

            bCalledKillEverythingNicely = TRUE;
            KillEverythingNicely();
        }
    }

    GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
}

