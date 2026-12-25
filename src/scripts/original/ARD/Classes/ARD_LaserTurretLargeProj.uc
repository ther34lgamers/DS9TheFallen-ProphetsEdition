/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_LaserTurretLargeProj
*
*  Author        Simon Hallam
*
*  Date          00-03-03
*
*  Portability   Platform dependent (unreal)
*
*  Description   The projectile that wall & ceiling mounted laser turrets in
*                Arduria fire out
*********************************************************************************/
class ARD_LaserTurretLargeProj expands DS9_ProjectileHoming;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=ArdTurretLargeProjMesh C3DFILE=MODELS\DS9_JemRiflePulse.c3d

//
// import the audio resources we'll need
//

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
    Super.PostBeginPlay();

    AxisScale.X = 14.0;
    AxisScale.Y = 8.0;
    AxisScale.Z = 8.0;

	Velocity = Speed * vector(Rotation);
	Acceleration = 100.0 * vector(Rotation);

    PlayDummySound(1.0, 4096);
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    local rotator NewRotation;

    Super.Tick(DeltaTime);

    NewRotation = Rotation;
    NewRotation.Roll = Rand(0xFFFF);
    SetRotation(NewRotation);

    if(NextDummySoundTime < Level.TimeSeconds)
    {
        PlayDummySound(1.0, 768);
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
	local CTV_Earthquake quake;
    local CTV_WeaponImpactFX ImpactFX;
	local ARD_LaserTurretExplosionWave PreCash;

    PlayDummySound(1.0, 1280);

	Instigator = Level.Player;

//    HurtRadius(15, DS9_TurretController(owner).ProjectileSplashRadius, 'exploded', MomentumTransfer, HitLocation);
    HurtRadius(35, 256, 'exploded', MomentumTransfer, HitLocation);

    ImpactFX = Spawn(class'DS9.ARD_LaserTurretSmallImpactFX', self,, HitLocation + HitNormal, Rotator(HitNormal));
	Spawn(class'ARD_LaserTurretExplosionWave', self,, HitLocation + HitNormal, Rotator(vect(1.0,0.0,0.0)));
    ImpactFX.HitActor = HitActor;
    ImpactFX.Init();

    if(Rand(100) < 50)
        PlaySound(AudioImpact[Rand(3)], SLOT_None, 1.0,,,, TRUE);

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 0.5;
	quake.Radius = 200;
	quake.Magnitude = 0.6;
	quake.Speed= 400.0;

    Destroy();
}

//
// defaults
//
