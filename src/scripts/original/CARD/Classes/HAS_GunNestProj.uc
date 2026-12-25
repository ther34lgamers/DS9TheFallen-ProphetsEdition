/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_GunNestProj
*
*  Author        Simon Hallam
*
*  Date          00-04-06
*
*  Portability   Platform dependent (unreal)
*
*  Description   The projectile that Haas'terrel gun nest fires out.
*********************************************************************************/
class HAS_GunNestProj expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=HasGunNestProjMesh C3DFILE=MODELS\HAS_GunNestProj.c3d

//
// variables
//
var sound   AudioImpact[3];
var float   NextDummySoundTime;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    99-09-21 Simon  -started-
*****************************************************************************/
simulated function PostBeginPlay()
{
    local rotator NewRotation;

    Super.PostBeginPlay();

    NewRotation = Rotation;
    NewRotation.Roll = Rand(0xFFFF);
    SetRotation(NewRotation);

	Velocity = DS9_TurretController(owner).ProjectileSpeedInitial * vector(Rotation);
    MaxSpeed = DS9_TurretController(owner).ProjectileSpeedMax;
	Acceleration = DS9_TurretController(owner).ProjectileAcceleration * vector(Rotation);

    AxisScale.X = 8.0;
    AxisScale.Y = 1.0;
    AxisScale.Z = 1.0;

    PlayDummySound(1.0, 2560);
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  Handles us colliding with another actor
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);

    if(NextDummySoundTime < Level.TimeSeconds)
    {
        PlayDummySound(1.0, 512);
        NextDummySoundTime = Level.TimeSeconds + 0.2;
    }
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:  Handles us colliding with another actor
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation,Normal(HitLocation-Other.Location));
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local CTV_WeaponImpactFX ImpactFX;

	if( Instigator == None )
		Instigator = level.Player;

//    HurtRadius(5, DS9_TurretController(owner).ProjectileSplashRadius, 'exploded', MomentumTransfer, HitLocation);
//    HurtRadius(3, 16, 'exploded', MomentumTransfer, HitLocation);

    if(HitActor != None)
    	HitActor.TakeDamage(3,
	    					Instigator,
							HitLocation,
							MomentumTransfer * HitNormal,
		    				'exploded');
    else
        HurtRadius(3, 64, 'exploded', MomentumTransfer, HitLocation);

    ImpactFX = Spawn(class'DS9_CardassianPhaserImpactFX', self,, HitLocation + HitNormal, Rotator(HitNormal));
    ImpactFX.HitActor = HitActor;
    ImpactFX.Init();

    if(Rand(100) < 50)
        PlaySound(AudioImpact[Rand(3)], SLOT_None, 1.0,,,, TRUE);

    PlayDummySound(1.0, 512);

    Destroy();
}

//
// defaults
//
