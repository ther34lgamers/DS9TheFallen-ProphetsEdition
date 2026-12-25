/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_LaserDrillMachineBeam
*
*  Author        Simon Hallam
*
*  Date          99-09-18
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class JER_LaserDrillMachineBeam expands DS9_BeamWeaponFX;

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

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=DrillMachineBeamSound FILE=sounds\DS9_FederationPhaserRifle_Beam.wav


/*****************************************************************************
  FUNCTION:     CalcWeaponTipRotationAndLocation
  DESCRIPTION:
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local vector WeaponAxesY, WeaponAxesZ;

    WeaponTipLocation = Location;
    WeaponTipRotation = Rotation;
    GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
}

//
// defaults
//
