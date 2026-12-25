/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_LaserTurretTargetBeam
*
*  Author        Simon Hallam
*
*  Date          00-03-11
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class ARD_LaserTurretTargetBeam expands DS9_BeamWeaponFX;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=LaserTurretTargetBeamMesh C3DFILE=MODELS\ARD_LaserTurretTargetBeam2.c3d

#exec OBJ LOAD FILE=textures\DS9_JemLTurret.utx PACKAGE=ARD.DS9_JemLTurret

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
