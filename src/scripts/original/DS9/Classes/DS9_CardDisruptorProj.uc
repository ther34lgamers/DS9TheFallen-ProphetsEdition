/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorProj
*
*  Author        Simon Hallam
*
*  Date          99-09-08
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_CardDisruptorProj expands DS9_Projectile;

//
// import graphic resources we need
//
#exec MESH C3DIMPORT MESH=CardDisruptorPulseMesh7a C3DFILE=..\ds9\MODELS\DS9_CardassianDisruptorPulse07a.c3d
#exec MESH C3DIMPORT MESH=CardDisruptorPulseMesh7 C3DFILE=..\ds9\MODELS\DS9_CardassianDisruptorPulse07.c3d

//
// import audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_Impact1 FILE=..\ds9\sounds\DS9_CardDisruptor_Impact_1.wav
#exec AUDIO IMPORT NAME=Audio_Impact2 FILE=..\ds9\sounds\DS9_CardDisruptor_Impact_3.wav
#exec AUDIO IMPORT NAME=Audio_Impact3 FILE=..\ds9\sounds\DS9_CardDisruptor_Impact_4.wav

#exec AUDIO IMPORT NAME=DS9_Audio_Projectile FILE=..\ds9\sounds\projectile_nu_a.wav

//
// variables
//
var actor  Tracer;
var actor  ParticleTrailBase;

var rotator RotateInital;
var rotator RotateVel;

var sound  AudioImpact[3];

var vector WiggleOffsetY, WiggleOffsetZ;
var float  RotAngleY, RotAngleZ;
var float  RotRateY, RotRateZ;
var vector WeaponAxesX, WeaponAxesY, WeaponAxesZ;
var float  RadiusY, RadiusZ;
var float  SizeFactor, SizeChangeAngle, SizeChangeRate;
var vector NextLocation, PrevLocation;
var bool   bDyingButWaitingForParticleEffects;
var bool   bAltMode;
var bool   bExplodeWithoutDamage;
var float  NextDummySoundTime;

var CTVE_MultiMesh MM;
var int i, j;
var vector X, Y, Z;
var vector ImpactLocation;
var vector ImpactNormal;
var float rnd1, rnd2, rnd3;
var float TargetRangeFromCamera;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    RotateInital.Pitch = Rotation.Pitch;
    RotateInital.Roll  = FRand() * 65000.0;
    RotateInital.Yaw   = Rotation.Yaw;

    RotateVel.Pitch = 0.0;
    RotateVel.Roll  = 100000.0;
    RotateVel.Yaw   = 0.0;

    SetRotation(RotateInital);
}

/*****************************************************************************
  FUNCTION:     Follow
  DESCRIPTION:  We assume we've already been clicked into either a Leader or
                Chaser role in the CardDisruptors alt fire mode, this function
                tells us which object we'll track onto.
  REVISIONS:    00-01-20 Simon  -started-
*****************************************************************************/
function Follow(actor ThingToFollow, actor MultiMeshBaseObject, vector AxesX, vector AxesY, vector AxesZ, float SizeRate)
{
    local float Wavelength;
    local int temp1;

    bAltMode = TRUE;
    Tracer = ThingToFollow;
    ParticleTrailBase = MultiMeshBaseObject;
    WeaponAxesX = AxesX;
    WeaponAxesY = AxesY;
    WeaponAxesZ = AxesZ;
    SizeChangeRate = SizeRate;
    PrevLocation = Location - 10.0 * AxesX;
    NextLocation = Location;
    SoundRadius = 50;
    SoundVolume = 50;

    AmbientSound=None;
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
                99-09-20 Simon  Moved a bunch of stuff out from Explode()
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation, Normal(Velocity));
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local CTV_WeaponImpactFX ImpactFX;
    local Pawn InstigatorOwner;

    SetPhysics(PHYS_None);
	bBlockPlayers = FALSE;
	bBlockActors = FALSE;
    Mesh = None;
    AmbientSound = None;
    SoundRadius = 0.0;
    Velocity = vect(0.0, 0.0, 0.0);
    Acceleration = vect(0.0, 0.0, 0.0);

	if(Owner == None || Instigator == HitActor)
    {
        GotoState('ExplodedAlready');
        return;
    }

	// hurt owner if it is a reflected shot
	if( Instigator == None )
		Instigator = Level.Player;

	if( Owner.Instigator == None )
		Owner.Instigator = level.Player;

    if(!bExplodeWithoutDamage)
    {
        PlayDummySound(1.0, 448);
        PlaySound(AudioImpact[Rand(3)], SLOT_None, 0.7,,,, TRUE);

        if(HitActor != None &&
           HitActor != Level &&
           HitActor != Owner)
        {
        	if( ReflectCount == Default.ReflectCount )
            {
                HitActor.TakeDamage(Damage,
                                    Owner,
                                    HitLocation,
                                    HitNormal * MomentumTransfer,
                                    'disruptor');
            }
        	else
            {
                HitActor.TakeDamage(Damage,
                                    self,
                                    HitLocation,
                                    HitNormal * MomentumTransfer,
                                    'disruptor');
            }
        }
    }

    if(bAltMode)
    {
        if(Level.bHighDetailMode)
        {
            //
            // do the alt projectile explosion
            //
            ImpactFX = Spawn(class'DS9_CardDisruptorAltSmallImpactFX',
                             Owner,,
                             HitLocation + HitNormal,
                             Rotator(HitNormal));

            ImpactFX.HitActor = HitActor;
            ImpactFX.Init();
        }
    }
    else
    {
        //
        // do the regular projectile explosion
        //
        Spawn(class'DS9_CardDisruptorHalo', self,, HitLocation + HitNormal, Rotator(HitNormal));

        ImpactLocation = HitLocation;
        ImpactNormal = HitNormal;

        GotoState('ImpactFXNormal');
        return;
    }

    GotoState('ExplodedAlready');
}

/*****************************************************************************
  STATE:        NormalFire
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
*****************************************************************************/
auto state NormalFire
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-09-09 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        Global.Tick(DeltaTime);
        SetRotation(Rotation + (RotateVel * DeltaTime));

        if(NextDummySoundTime < Level.TimeSeconds)
        {
            PlayDummySound(1.0, 448);
            NextDummySoundTime = Level.TimeSeconds + 0.2;
        }
	}

Begin:

    Mesh=Mesh'CardDisruptorPulseMesh7a';
    PlayAnim('CarDisruptorPulse07a', 3.0);

    Velocity = class'DS9_CardDisruptor'.default.ProjectileSpeed * vector(Rotation);
    MaxSpeed = class'DS9_CardDisruptor'.default.ProjectileSpeed;
}

/*****************************************************************************
  STATE:        ExplodedAlready
  DESCRIPTION:  Once we've done some damage we need to hang around for a
                second or so to allow multimeshed particles to fade out before
                we destroy ourself
  REVISIONS:    99-12-16 Simon  -started-
*****************************************************************************/
state ExplodedAlready
{
    ignores Bump, Touch;

Begin:

    Sleep(1.0);
    Destroy();
}

/*****************************************************************************
  STATE:        Chaser
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
*****************************************************************************/
state Chaser
{
    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    99-12-15 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        local CTVE_MultiMesh MM;

        MM = ParticleTrailBase.NewMultiMesh();
        MM.Location = Location;
        MM.DrawScale = (FRand() * 0.20) + 0.30;
        MM.Lifespan = FRand() * 0.16 + 0.16;

        SetTimer(FRand() * 0.005 + 0.005, TRUE);
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-09-13 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        WiggleOffsetY = WeaponAxesY * (RadiusY * sin(RotAngleY) * SizeFactor);
        WiggleOffsetZ = WeaponAxesZ * (RadiusZ * sin(RotAngleZ) * SizeFactor);

        RotAngleY += RotRateY * DeltaTime;
        RotAngleZ += RotRateZ * DeltaTime;

        NextLocation = Tracer.Location + WiggleOffsetY + WiggleOffsetZ;

        Velocity = (NextLocation - PrevLocation) / DeltaTime;

        SetRotation(rotator(Velocity));
        PrevLocation = NextLocation;

        SizeFactor = sin(SizeChangeAngle);
        SizeChangeAngle += DeltaTime * SizeChangeRate;
	}

Begin:

    SetTimer(0.02, TRUE);

    Mesh=Mesh'CardDisruptorPulseMesh7a';
    PlayAnim('CarDisruptorPulse07a', 2.0);

    Acceleration = vect(0.0, 0.0, 0.0);

    RotAngleY = FRand() * 6.28;
    RotAngleZ = FRand() * 6.28;

    RotRateY = (FRand() - 0.5) * 20.0;
    RotRateZ = (FRand() - 0.5) * 20.0;

    RadiusY = FRand() * 16.0 + 16.0;
    RadiusZ = FRand() * 16.0 + 16.0;

    SizeFactor = 0.0;
}

state ImpactFXNormal
{
    ignores Bump, Touch;

Begin:

    if(Level.bHighDetailMode)
    {
        Sleep(0.01);

        SetPhysics(PHYS_Particle);
        Velocity = vect(0.0, 0.0, 0.0);
        Acceleration = vect(0.0, 0.0, 0.0);
        DrawType = DT_Sprite;
        Texture = Texture'JDS9_CardDisImpactParticle1';
        DrawScale = 0.0;

    	GetAxes(rotator(ImpactNormal), X, Y, Z);

        TargetRangeFromCamera = vsize(Level.Player.Camera.Location - ImpactLocation);
        i = 3 - (TargetRangeFromCamera * 0.00125);

        if(i < 1)
            i = 1;

        Sleep(0.01);

        for(j = i; j > 0; j--)
        {
            rnd1 = FRand() * 24.0;
            rnd2 = (FRand() - 0.5) * 600.0;
            rnd3 = (FRand() - 0.5) * 600.0;

            MM = NewMultiMesh();
    	    MM.DrawScale = 0.40;
            MM.ScaleGlow = 2.00;
            MM.LifeSpan  = 0.50;
        	MM.Velocity  = X * rnd1 + Y * rnd2 + Z * rnd3;
            MM.Acceleration = vect(0,0,-160);

            MM = NewMultiMesh();
    	    MM.DrawScale = 0.40;
            MM.ScaleGlow = 2.00;
            MM.LifeSpan  = 0.50;
        	MM.Velocity  = X * rnd1 + Y * rnd3 + Z * rnd2;
            MM.Acceleration = vect(0,0,-160);

            Sleep(0.01);

            if(TargetRangeFromCamera < 700)
            {
                MM = NewMultiMesh();

                MM.Texture = Texture'JDS9_PhaserImpactSmokePuff';
        	    MM.DrawScale = 0.20 + rnd1 * 0.0333333;
                MM.ScaleGlow = 0.40;
                MM.LifeSpan  = 0.5;
                MM.Location  = ImpactLocation + ImpactNormal * 3.0 + VRand() * 2.0;
            	MM.Velocity  = vect (0,0,40);
                MM.Acceleration = vect(0,0,160);
            }

            Sleep(0.02);
        }

        SpawnDecal(ImpactLocation + ImpactNormal, Rotator(ImpactNormal), Texture'JDS9_PhaserImpactMark', 0.165);

        Sleep(1.0);
        Destroy();
    }
}

