/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ArduriaLaserTurretLarge
*
*  Author        Simon Hallam
*
*  Date          99-07-23
*
*  Portability   Platform dependent (unreal)
*
*  Description   Large mounted gun turret for the Arduria level
*********************************************************************************/
class DS9_ArduriaLaserTurretLarge expands DS9_TurretController;

//
// import the graphic resources we need
//
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretLargeBaseMesh C3DFILE=MODELS\ARD_LaserTurretLargeBase.c3d
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretLargeTurretMesh C3DFILE=MODELS\ARD_LaserTurretLargeTurret.c3d
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretLargeGunMesh C3DFILE=MODELS\ARD_LaserTurretLargeGuns.c3d

//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_ArdTurretLargeFire1 FILE=sounds\turret_sml_fire1.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretLargeFire2 FILE=sounds\turret_sml_fire2.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretLargeFire3 FILE=sounds\turret_sml_fire3.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretLargeFire4 FILE=sounds\turret_sml_fire4.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretLargeFire5 FILE=sounds\turret_sml_fire5.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretLargeFire6 FILE=sounds\turret_sml_fire6.wav

//
// variables
//
var sound  ARD_AudioTurretFire[6];
var vector EndOfGunMuzzleOffsetL;
var vector EndOfGunMuzzleOffsetR;
var int    LeftOrRight;
var ARD_LaserTurretLargeEye ISpyWithMyLittleEye;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    EndOfGunMuzzleOffset  = vect(230.0,   0.0, -8.0);
    EndOfGunMuzzleOffsetL = vect(230.0,  80.0, -8.0);
    EndOfGunMuzzleOffsetR = vect(230.0, -80.0, -8.0);

    Turret = Spawn(class'DS9.DS9_TurretPiece', self,, location, rotation);
    Turret.DrawScale = 10.0;
    Turret.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;   // turret is only allowed yaw control
    Turret.Mesh = Mesh'ArduriaLaserTurretLargeTurretMesh';
	
	//Turret.Multiskins[0] = Multiskins[0];
//    Turret.PitchOrYaw = 2;

    Gun = Spawn(class'DS9_ArduriaLaserTurretLargeGun', self,, location, rotation);
    Gun.DrawScale = 10.0;
    Gun.RotationRate.Pitch = TrackingPitchVelocityInDegrees * 182.0444444;  // gun is only allowed pitch & yaw control
    Gun.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;      // gun is only allowed pitch & yaw control
    Gun.Mesh = Mesh'ArduriaLaserTurretLargeGunMesh';
//    Gun.PitchOrYaw = 1;
	Turret.Multiskins[0] = Gun.Multiskins[0];

    ISpyWithMyLittleEye = Spawn(class'ARD_LaserTurretLargeEye', self,, location, rotation);

	//Spawn(class'ARD_LaserTurretExplosionWavePreCash', self,, location, rotation);

    Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION      FireGunIfReloaded
  DESCRIPTION:  Tries to fire the gun, whether we can or not depends upon when
                we last fired & how many shots are left in the current 'round'
                NOTE: Does no checking to see if the
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
function FireGunIfReloaded()
{
     ShotsLeftInRound = 1;
     FireGun();
     NextOkayToFireTime = Level.TimeSeconds + DelayBetweenShotsInSeconds;

     PlaySound(AudioGunEcho, SLOT_Talk, 10.0);
}

/*****************************************************************************
  FUNCTION      UpdateEndOfGunMuzzleLocation
  DESCRIPTION:  Updates the EndOfGunMuzzleLocation member based upon the
                EndOfGunMuzzleOffset member setup by whatever object is
                derived from us & our current pit & yaw.
  REVISIONS:    99-07-21 Simon  -started-
*****************************************************************************/
function UpdateEndOfGunMuzzleLocation()
{
    GetAxes(Gun.Rotation, GunAxesX, GunAxesY, GunAxesZ);
    EndOfGunMuzzleLocation = Location + EndOfGunMuzzleOffsetR.X * GunAxesX +
                                        EndOfGunMuzzleOffsetR.Y * GunAxesY +
                                        EndOfGunMuzzleOffsetR.Z * GunAxesZ;

    GunRootLocation = Location + GunRootOffset.X * GunAxesX +
                                 GunRootOffset.Y * GunAxesY +
                                 GunRootOffset.Z * GunAxesZ;
}

/*****************************************************************************
  FUNCTION      TakeDamage
  DESCRIPTION:  This weapon is invincible, we therefore never reduce the
                Health value
  REVISIONS:    99-00-07 Simon  -started-
*****************************************************************************/
function TakeDamage(int NDamage,
                    Actor instigatedBy,
                    Vector hitlocation,
                    Vector momentum,
                    name damageType)
{
    //
    // we never take damage because we are INVINCIBLE - Muhaahhhhhahahahahaaaa
    //
}

/*****************************************************************************
  FUNCTION      FireGun
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function FireGun()
{
    local vector FireLocation, X, Y, Z;
    local DS9_ProjectileHoming NewProjectile;

//    if(shotsfired != 0)
//        return;
//    shotsfired++;

    GetAxes(Gun.Rotation, X, Y, Z);

    FireLocation = Location + EndOfGunMuzzleOffsetL.X * X +
                              EndOfGunMuzzleOffsetL.Y * Y +
                              EndOfGunMuzzleOffsetL.Z * Z;

    NewProjectile = Spawn(class'ARD_LaserTurretLargeProj', self,, FireLocation, Gun.Rotation);
    NewProjectile.SetTarget(Target);

    FireLocation = Location + EndOfGunMuzzleOffsetR.X * X +
                              EndOfGunMuzzleOffsetR.Y * Y +
                              EndOfGunMuzzleOffsetR.Z * Z;

    NewProjectile = Spawn(class'ARD_LaserTurretLargeProj', self,, FireLocation, Gun.Rotation);
    NewProjectile.SetTarget(Target);

    PlaySound(ARD_AudioTurretFire[Rand(6)], SLOT_None, 1.0);

	Super.FireGun();
}

