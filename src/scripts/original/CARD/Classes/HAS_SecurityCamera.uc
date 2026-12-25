/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_SecurityCamera
*
*  Author        Simon Hallam
*
*  Date          00-04-06
*
*  Portability   Platform dependent (unreal)
*
*  Description   Ceiling mounted gun turret for the Arduria level
*********************************************************************************/
class HAS_SecurityCamera expands DS9_TurretController;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=HASSecurityCameraBaseMesh    C3DFILE=MODELS\HAS_SecurityCameraBase.c3d
#exec MESH C3DIMPORT MESH=HASSecurityCameraBracketMesh C3DFILE=MODELS\HAS_SecurityCameraBracket.c3d
#exec MESH C3DIMPORT MESH=HASSecurityCameraMesh        C3DFILE=MODELS\HAS_SecurityCamera.c3d

//#exec TEXTURE IMPORT NAME=HasCameraBustedTex FILE=Textures\ArdLCamWMountD_01.pcx

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    EndOfGunMuzzleOffset = vect(12.8, 0.0, 0.0);

    Turret = Spawn(class'DS9_TurretPiece', self,, location, rotation);
    Turret.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;   // turret is only allowed yaw control
    Turret.Mesh = Mesh'HASSecurityCameraBracketMesh';
    Turret.DrawScale = 0.08;
    Turret.PitchOrYaw = 2;
	Turret.Multiskins[0] = Multiskins[0];
	Turret.Multiskins[1] = Multiskins[1];

    Gun = Spawn(class'HAS_SecurityCameraLens', self,, location, rotation);
    Gun.RotationRate.Pitch = TrackingPitchVelocityInDegrees * 182.0444444;  // gun is only allowed pitch & yaw control
    Gun.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;      // gun is only allowed pitch & yaw control
    Gun.Mesh = Mesh'HASSecurityCameraMesh';
    Gun.DrawScale = 0.08;
    Gun.PitchOrYaw = 1;
	Gun.Multiskins[0] = Multiskins[0];
	Gun.Multiskins[1] = Multiskins[1];

    Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION      FireGunIfReloaded
  DESCRIPTION:
  REVISIONS:    00-08-09 Simon  -started-
*****************************************************************************/
function FireGunIfReloaded()
{
}

