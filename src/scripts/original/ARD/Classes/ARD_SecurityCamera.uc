/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_SecurityCamera
*
*  Author        Simon Hallam & Paul Im
*
*  Date          00-04-06
*
*  Portability   Platform dependent (unreal)
*
*  Description   Ceiling mounted gun turret for the Arduria level
*********************************************************************************/
class ARD_SecurityCamera expands DS9_TurretController;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=ARDSecurityCameraBaseMesh    C3DFILE=MODELS\ArdLCamWMount.c3d
#exec MESH C3DIMPORT MESH=ARDSecurityCameraBracketMesh C3DFILE=MODELS\ArdLCamWArm.c3d
#exec MESH C3DIMPORT MESH=ARDSecurityCameraMesh        C3DFILE=MODELS\ArdLCamWCam.c3d

#exec TEXTURE IMPORT NAME=ArdCameraBustedTex FILE=Textures\ArdLCamWMountD_01.pcx

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    EndOfGunMuzzleOffset = vect(32.0, 0.0, 52.0);

    Turret = Spawn(class'DS9.DS9_TurretPiece', self,, location, rotation);
    Turret.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;   // turret is only allowed yaw control
    Turret.Mesh = Mesh'ARDSecurityCameraBracketMesh';
    Turret.PitchOrYaw = 2;
	Turret.Multiskins[0] = Multiskins[0];
	

    Gun = Spawn(class'ARD_SecurityCameraLens', self,, location, rotation);
    Gun.RotationRate.Pitch = TrackingPitchVelocityInDegrees * 182.0444444;  // gun is only allowed pitch & yaw control
    Gun.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;      // gun is only allowed pitch & yaw control
    Gun.Mesh = Mesh'ARDSecurityCameraMesh';
    Gun.PitchOrYaw = 1;
	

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

