/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ArduriaLaserTurretCeiling
*
*  Author        Simon Hallam
*
*  Date          99-07-23
*
*  Portability   Platform dependent (unreal)
*
*  Description   Ceiling mounted gun turret for the Arduria level
*********************************************************************************/
class DS9_ArduriaLaserTurretCeiling expands DS9_TurretController;

//
// base
//
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretCeilingBaseMesh C3DFILE=MODELS\ARD_LaserTurretCeilingBase.c3d
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretCeilingBaseBustedMesh C3DFILE=MODELS\ARD_LaserTurretCeilingBaseScorched.c3d

#exec MESH C3DIMPORT MESH=ArduriaLaserTurretCeilingTurretMesh C3DFILE=MODELS\ARD_LaserTurretCeilingTurret.c3d
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretCeilingTurretBustedMesh C3DFILE=MODELS\ARD_LaserTurretCeilingTurretScorched.c3d

#exec MESH C3DIMPORT MESH=ArduriaLaserTurretCeilingGunMesh C3DFILE=MODELS\ARD_LaserTurretCeilingGun.c3d

//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingFire1 FILE=sounds\turret_sml_fire1.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingFire2 FILE=sounds\turret_sml_fire2.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingFire3 FILE=sounds\turret_sml_fire3.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingFire4 FILE=sounds\turret_sml_fire4.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingFire5 FILE=sounds\turret_sml_fire5.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingFire6 FILE=sounds\turret_sml_fire6.wav

//
// variables
//
var sound  ARD_AudioTurretFire[6];
var DS9_TurretMuzzleFlashHalo	HaloFx;
var DS9_TurretMuzzleFlash		FlashFx;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    EndOfGunMuzzleOffset = vect(40.0, -32.0, -12.0);
    GunRootOffset = vect(0.0, -32.0, -12.0);

    Turret = Spawn(class'DS9.DS9_TurretPiece', self,, location, rotation);
    Turret.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;   // turret is only allowed yaw control
    Turret.Mesh = Mesh'ArduriaLaserTurretCeilingTurretMesh';
	Turret.Multiskins[0] = Multiskins[0];

    Gun = Spawn(class'DS9_ArduriaLaserTurretCeilingGun', self,, location, rotation);
    Gun.RotationRate.Pitch = TrackingPitchVelocityInDegrees * 182.0444444;  // gun is only allowed pitch & yaw control
    Gun.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;      // gun is only allowed pitch & yaw control
    Gun.Mesh = Mesh'ArduriaLaserTurretCeilingGunMesh';

	HaloFx = Spawn(class'DS9_TurretMuzzleFlashHalo',self);
	FlashFx = Spawn(class'DS9_TurretMuzzleFlash',self);

    Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION      FireGun
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function FireGun()
{
    local vector GunEndLocation;

//    local vector NewTargetLocation;
//    local rotator GunRelRandRot;
//
//    if(Target != None)
//    {
//        NewTargetLocation = TargetLocation;
//        NewTargetLocation.X += (FRand() - 0.5) * Target.CollisionRadius * 0.6;
//        NewTargetLocation.Y += (FRand() - 0.5) * Target.CollisionRadius * 0.6;
//        NewTargetLocation.Z += (FRand() - 0.5) * Target.CollisionHeight * 0.8;
//        GunRelRandRot = rotator((NewTargetLocation - EndOfGunMuzzleLocation) << Gun.Rotation);
//    }

	GunEndLocation = EndOfGunMuzzleLocation;
	GunEndLocation = GunEndLocation + 27 * GunAxesX +
                                       0 * GunAxesY +
                                       0 * GunAxesZ;	

	HaloFx.ChangeLocation(GunEndLocation,Gun.Rotation);
	FlashFx.ChangeLocation(GunEndLocation,Gun.Rotation);

    Spawn(class'ARD_LaserTurretSmallProj', self,, EndOfGunMuzzleLocation, Gun.Rotation + GetRandomizedTargetRotOffset());
    PlaySound(ARD_AudioTurretFire[Rand(6)], SLOT_None, 1.0);

	Super.FireGun();
}

