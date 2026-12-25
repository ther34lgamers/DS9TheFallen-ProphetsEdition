/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JemRifleProj
*
*  Author        Simon Hallam
*
*  Date          00-02-03
*
*  Portability   Platform dependent (unreal)
*
*  Description
*                SPECIAL NOTE: The player character never gets a weapon that will
*                              fire this projectile
*********************************************************************************/
class DS9_JemRifleProj expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JemRifleProjMesh C3DFILE=MODELS\DS9_JemRiflePulse.c3d

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleFire1 FILE=sounds\DS9_CardassianPhaserRifle_Fire_1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleFire3 FILE=sounds\DS9_CardassianPhaserRifle_Fire_3.wav

#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleImpact1 FILE=sounds\DS9_CardassianPhaserRifle_Impact_1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleImpact3 FILE=sounds\DS9_CardassianPhaserRifle_Impact_3.wav

//
// variables
//
var sound   AudioFire[2];
var sound   AudioImpact[2];
var actor   HitActor;
var CTVE_Sprite RifleParticle;
var float   TargetStretch;
var float   NextDummySoundTime;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    99-05-10 Matt   -started-
                99-09-21 Simon  Randomises the doppler effected projectile
                                sound, calcs initial velocity & acceleration
                                values, plays fire sound
*****************************************************************************/
simulated function PostBeginPlay()
{
    PlaySound(AudioFire[Rand(2)], SLOT_None, 1.0,,,, TRUE);              // play the fire sound

	Velocity = Speed * vector(Rotation);
	Acceleration = 100.0 * vector(Rotation);

    if(Level.bHighDetailMode)
    	SetTimer(0.060 + FRand() * 0.10, FALSE);
}

/*****************************************************************************
  FUNCTION:     Timer
  DESCRIPTION:
  REVISIONS:    00-02-03 Simon  -started-
*****************************************************************************/
function Timer()
{
    local CTVE_MultiMesh MM;

    if(RifleParticle == None)
        RifleParticle = Spawn(class'DS9_M4RifleParticle', Self,,,);

    MM = RifleParticle.NewMultiMesh();
    MM.DrawScale = (FRand() * 0.15) + 0.015;
    MM.Location = Location + VRand() * 4.0;
    MM.Lifespan = (FRand() * 0.4) + 0.6;

	SetTimer(0.010 + FRand() * 0.010, FALSE);
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    00-02-03 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    local vector HitLocation, HitNormal;
    local vector AxisX;

    if(NextDummySoundTime < Level.TimeSeconds)
    {
        PlayDummySound(1.0, 768);
        NextDummySoundTime = Level.TimeSeconds + 0.2;
    }

    //
    // if there's something immediately ahead of us make our length shrink down to normal size
    //
    AxisX = Normal(Velocity);
    HitActor = Trace(HitLocation, HitNormal, Location + AxisX * 256.0, Location + AxisX * 4.0, TRUE);

    if((HitActor != None) &&
       (HitActor.bProjTarget || (HitActor == Level) || (HitActor.bBlockActors && HitActor.bBlockPlayers)) &&
       ((Pawn(HitActor) == None) || Pawn(HitActor).AdjustHitLocation(HitLocation, Velocity)))
    {
        TargetStretch = 1.0;
    }

    //
    // handle stretching or shrinking our length
    //
    if(AxisScale.X < TargetStretch)
        AxisScale.X += DeltaTime * 4.0;
    else
        AxisScale.X -= DeltaTime * 24.0;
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

	// must be energy so shield will work
    HurtRadius(Damage, 96.0, 'Energy', MomentumTransfer, HitLocation);

    ImpactFX = Spawn(class'DS9_JemRifleImpactFX', self,, HitLocation + HitNormal, Rotator(HitNormal));
    ImpactFX.HitActor = HitActor;
    ImpactFX.Init();

					// so the explostion know who it hit
    Spawn(class'DS9_JemRifleExplosion', self,, HitLocation + HitNormal, Rotator(HitNormal));

    if(Level.bHighDetailMode)
        Spawn(class'DS9.DS9_ImpactParticleBits', self,, HitLocation + HitNormal, Rotator(HitNormal));

    if(RifleParticle != None)
        RifleParticle.Destroy();

    PlayDummySound(1.0, 768);
    PlaySound(AudioImpact[Rand(2)], SLOT_None, 0.7,,,, TRUE);

    Destroy();
}

//
// defaults
//
