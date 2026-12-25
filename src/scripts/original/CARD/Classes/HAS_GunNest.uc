/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_GunNest
*
*  Author        Simon Hallam
*
*  Date          00-04-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   Ceiling mounted gun turret for the Arduria level
*********************************************************************************/
class HAS_GunNest expands DS9_TurretController;

//
// base
//
#exec MESH C3DIMPORT MESH=HASGunNestBaseMesh   C3DFILE=MODELS\HAS_GunNestBase.c3d
#exec MESH C3DIMPORT MESH=HASGunNestTurretMesh C3DFILE=MODELS\HAS_GunNestNeck.c3d
#exec MESH C3DIMPORT MESH=HASGunNestGunMesh    C3DFILE=MODELS\HAS_GunNestGun.c3d

//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_HASGunNestFire1 FILE=sounds\turret_sml_fire1.wav
#exec AUDIO IMPORT NAME=Audio_HASGunNestFire2 FILE=sounds\turret_sml_fire2.wav
#exec AUDIO IMPORT NAME=Audio_HASGunNestFire3 FILE=sounds\turret_sml_fire3.wav
#exec AUDIO IMPORT NAME=Audio_HASGunNestFire4 FILE=sounds\turret_sml_fire4.wav
#exec AUDIO IMPORT NAME=Audio_HASGunNestFire5 FILE=sounds\turret_sml_fire5.wav
#exec AUDIO IMPORT NAME=Audio_HASGunNestFire6 FILE=sounds\turret_sml_fire6.wav

#exec OBJ LOAD FILE=..\sounds\ElectricSFX.uax

//
// variables
//
var float HitVolume;
var sound  ARD_AudioTurretFire[6];
var sound  ShieldHit1, ShieldHit2;
var bool bUpperGunFire;
var() float		lightSize;
var GunSpotLight HeadLight;	//Paul im

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    EndOfGunMuzzleOffset = vect(149.6, 0.0, 91.6);

    Turret = Spawn(class'DS9_TurretPiece', self,, location, rotation);
    Turret.SetLocation(Location + vect(0.0, 0.0, 99.2));
    Turret.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;   // turret is only allowed yaw control
    Turret.Mesh = Mesh'HASGunNestTurretMesh';
    Turret.DrawScale = 3.1;
	Turret.Multiskins[0] = Multiskins[0];
	Turret.Multiskins[1] = Multiskins[1];
	Turret.Multiskins[2] = Multiskins[2];


    Gun = Spawn(class'HAS_GunNestGun', self,, location, rotation);
    Gun.SetLocation(Location + vect(0.0, 0.0, 99.2));
    Gun.RotationRate.Pitch = TrackingPitchVelocityInDegrees * 182.0444444;  // gun is only allowed pitch & yaw control
    Gun.RotationRate.Yaw = TrackingYawVelocityInDegrees * 182.0444444;      // gun is only allowed pitch & yaw control
    Gun.Mesh = Mesh'HASGunNestGunMesh';
    Gun.DrawScale = 3.1;
	Gun.Multiskins[0] = Multiskins[0];
	Gun.Multiskins[1] = Multiskins[1];
	Gun.Multiskins[2] = Multiskins[2];

	HeadLight = Spawn(class'GunSpotLight', self,, location, rotation);
	
    Spawn(class'HAS_GunNestLightBeam', Gun,, location, rotation);

    Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION      Attachlight
  DESCRIPTION:
  REVISIONS:    00-08-23 Simon  -started-
*****************************************************************************/
function Attachlight()
{
	HeadLight.drawScale = lightSize;
	HeadLight.C3DAttach(Gun , 'GunLight','GunAttach' );	
}

/*****************************************************************************
  FUNCTION      UpdateEndOfGunMuzzleLocation
  DESCRIPTION:
  REVISIONS:    00-08-23 Simon  -started-
*****************************************************************************/
function UpdateEndOfGunMuzzleLocation()
{
    local rotator scratch;

    if(Gun != None)
    {
        GetAxes(Gun.Rotation, GunAxesX, GunAxesY, GunAxesZ);

        if(bUpperGunFire)
            Gun.C3DGetAttachPtCoords('FirePoint1', EndOfGunMuzzleLocation, scratch);
        else
            Gun.C3DGetAttachPtCoords('FirePoint2', EndOfGunMuzzleLocation, scratch);
    }
    else
        GetAxes(Turret.Rotation, GunAxesX, GunAxesY, GunAxesZ);

    GunRootLocation = Turret.Location;

    if(bCreateSparkParticlesWhenDamaged && FRand() < FlailSpazFactor)
        CreateMalfunctionSparks(1);
}

/*****************************************************************************
  FUNCTION      FireGun
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    00-02-29 Simon  -started-
*****************************************************************************/
function FireGun()
{
    if(bUpperGunFire)
    {
        Gun.PlayAnim('RecoilTop', 1.5);
        Spawn(class'HAS_GunNestProj', self,, EndOfGunMuzzleLocation + GunAxesZ * 8.0, Gun.Rotation + GetRandomizedTargetRotOffset());
    }
    else
    {
        Gun.PlayAnim('RecoilBottom', 1.5);
        Spawn(class'HAS_GunNestProj', self,, EndOfGunMuzzleLocation + GunAxesZ * -8.0, Gun.Rotation + GetRandomizedTargetRotOffset());
    }

    PlaySound(ARD_AudioTurretFire[Rand(6)], SLOT_None, 1.0);

    bUpperGunFire = !bUpperGunFire;

	Super.FireGun();
}

/*****************************************************************************
  FUNCTION      TakeDamage
  DESCRIPTION:  Does absolutely nothing because this gun is invincible
                MUHAHAHAMAHAHARRRghhhh...
  REVISIONS:    00-03-04 Simon  -started-
*****************************************************************************/
function TakeDamage(int NDamage,
                    Actor instigatedBy,
                    Vector hitlocation,
                    Vector momentum,
                    name damageType)
{
	Spawn(class'DS9_GunNestShield',self);
	Spawn(class'DS9_GunNestShield',Gun);
	Spawn(class'DS9_GunNestShield',Turret);

	if( FRand() < 0.5 )
		PlaySound( ShieldHit1 ,Slot_None, HitVolume );
	else
		PlaySound( ShieldHit2 ,Slot_None, HitVolume );

    //
    // trigger an event if necessary
    //
    if(!bGoBackToBeingDormant &&
       (bTriggerEventAfterBeingAttacked || (Health <= 0 && bTriggerEventWhenDestroyed)))
    {
        //
        // Arghhhhhhhhh!!! SET THE ALARM... SET THE ALARM... QUICK!!!!!!!!!!!
        //
        Target = instigatedBy;

        if(Event != '')
    	    foreach AllActors(class'Actor', MatchingTagActor, Self.Event)
                MatchingTagActor.Trigger(Self, Self);

        if(Target == Level.Player)
            bThePlayerIsABadPerson = TRUE;
    }

    if(bAskClosePawnAIForHelp)
        AlertAIPawns(AskClosePawnAIForHelpRadius);
}

