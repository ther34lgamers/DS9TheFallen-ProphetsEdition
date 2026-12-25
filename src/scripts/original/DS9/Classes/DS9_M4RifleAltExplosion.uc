/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleAltExplosion
*
*  Author        Simon Hallam
*
*  Date          99-11-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   Effect seen when a DS9_M4Rifle blast impacts
*********************************************************************************/
class DS9_M4RifleAltExplosion expands CTVE_Sprite;

//
// import graphic resources we need
//
#exec TEXTURE IMPORT NAME=DS9_M4RifleParticleTexture FILE=Textures\DS9_JemHadarM4RifleProj_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_M4RifleFogTexture FILE=Textures\DS9_JemHadarM4RifleAltFog_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

//
// variables
//
var float   NextDoDamageTime;
var float   DoDamageRadius;
var float   SphereRadius;
var float   SphereRadiusVelocity;
var float   SphereParticleManic;
var CTVE_MultiMesh SphereParticleMM[32];
var float   SphereParticleRadius[32];
var float   SphereParticleRadiusVelocity[32];
var float   SphereParticleLifespan[32];

var float   SphereParticleLattitudeBase[32], SphereParticleLattitude[32], SphereParticleLattitudeOffsetTime[32], SphereParticleLattitudeOffsetPeriod[32], SphereParticleLattitudeOffsetAmplitude[32];
var float   SphereParticleLongitudeBase[32], SphereParticleLongitude[32], SphereParticleLongitudeOffsetTime[32], SphereParticleLongitudeOffsetPeriod[32], SphereParticleLongitudeOffsetAmplitude[32];

var int     SquirlyPC;

var sound   ExplosionSound;

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    local int i;
    local float Lattitude, Longitude, Radius, rcl;

    SphereRadius += DeltaTime * SphereRadiusVelocity;

    SphereParticleManic -= DeltaTime * 8.0;
    if(SphereParticleManic < 1.0)
        SphereParticleManic = 1.0;

    for(i = 0; i < SquirlyPC; i++)
        if(SphereParticleLifespan[i] > Level.TimeSeconds)
        {
            if(SphereParticleRadius[i] < 250.0)
            {
                SphereParticleRadius[i] += DeltaTime * SphereParticleRadiusVelocity[i];
            }

            SphereParticleLattitude[i] = SphereParticleLattitudeBase[i] + SphereParticleManic * SphereParticleLattitudeOffsetAmplitude[i] * sin(SphereParticleLattitudeOffsetTime[i]);
            SphereParticleLattitudeOffsetTime[i] += DeltaTime * SphereParticleManic * SphereParticleLattitudeOffsetPeriod[i];

            SphereParticleLongitude[i] = SphereParticleLongitudeBase[i] + SphereParticleManic * SphereParticleLongitudeOffsetAmplitude[i] * sin(SphereParticleLongitudeOffsetTime[i]);
            SphereParticleLongitudeOffsetTime[i] += DeltaTime * SphereParticleManic * SphereParticleLongitudeOffsetPeriod[i];

            Radius = SphereParticleRadius[i];
            Lattitude = SphereParticleLattitude[i];
            Longitude = SphereParticleLongitude[i];

            rcl = Radius * cos(Lattitude);

            SphereParticleMM[i].Location.X = Location.X + (rcl * cos(Longitude));
            SphereParticleMM[i].Location.Y = Location.Y + (rcl * sin(Longitude));
            SphereParticleMM[i].Location.Z = Location.Z + (Radius * sin(Lattitude));
        }
}

/*****************************************************************************
  FUNCTION:     CreateParticleTrail
  DESCRIPTION:
  REVISIONS:    00-02-16 Simon  -started-
*****************************************************************************/
function CreateParticleTrail()
{
    local CTVE_MultiMesh MM;
    local vector FogLocation;
    local int i, ParticleCount;
    local float Lattitude, Longitude, Radius, FogLifespan;
	local Pawn OtherPawn;

    for(i = 0; i < SquirlyPC; i++)
        if(SphereParticleLifespan[i] > Level.TimeSeconds)
        {
            MM = NewMultiMesh();
            MM.DrawScale = (FRand() * 0.15) + 0.015;
            MM.Texture = Texture'DS9_M4RifleParticleTexture';
            MM.Location = SphereParticleMM[i].Location;
            MM.Lifespan = 0.4;

            ParticleCount++;
        }

    if(ParticleCount > 0)
        DoDamageRadius = SphereRadius;
}

/*****************************************************************************
  FUNCTION:     DoDamage
  DESCRIPTION:
  REVISIONS:    00-02-16 Simon  -started-
*****************************************************************************/
function DoDamage()
{
  	local Pawn OtherPawn;

    if(NextDoDamageTime < Level.TimeSeconds)
    {
    	foreach RadiusPawns(class'Pawn', OtherPawn, DoDamageRadius)
    	{
            OtherPawn.TakeDamage(6.25 * (1.0 - (vsize(OtherPawn.Location - Location) / 384)),
                                 Level.Player,
                                 Location,
                                 vect(0.0, 0.0, 0.0),
                                 'Poisoned');
        }

        NextDoDamageTime = Level.TimeSeconds + 0.25;
    }
}

/*****************************************************************************
  STATE:        ProjectileExploding
  DESCRIPTION:
  REVISIONS:    00-02-15 Simon  -started-
*****************************************************************************/
auto state ProjectileExploding
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-02-04 Simon  -started-
    *****************************************************************************/
    event BeginState()
    {
        local int i;
        local CTVE_MultiMesh MM;
        local CTV_WeaponImpactFX ImpactFX;

        if(Level.bHighDetailMode)
            SquirlyPC = 32;
        else
            SquirlyPC = 16;

        PlaySound(ExplosionSound, SLOT_NONE, 1.0, FALSE, 5000, 0.75 + FRand() * 0.25);

        Spawn(class'DS9_M4RifleAltShockwave', self,, Location, Rotation);

        DoDamageRadius = SphereRadius;
        SphereParticleManic = 4.0;

        for(i = 0; i < SquirlyPC; i++)
        {
            SphereParticleRadius[i] = 0.0;
            SphereParticleRadiusVelocity[i] = SphereRadiusVelocity + FRand() * 50.0 + 100.0;

            SphereParticleLattitudeOffsetAmplitude[i] = FRand() * 0.4;
            SphereParticleLongitudeOffsetAmplitude[i] = FRand() * 0.4;

            SphereParticleLattitudeBase[i] = FRand() * 6.28;
            SphereParticleLongitudeBase[i] = FRand() * 6.28;

            SphereParticleLattitudeOffsetTime[i] = FRand() * 6.28;
            SphereParticleLongitudeOffsetTime[i] = FRand() * 6.28;

            SphereParticleLattitudeOffsetPeriod[i] = FRand() * 8.0 + 3.0;
            SphereParticleLongitudeOffsetPeriod[i] = FRand() * 8.0 + 3.0;

            SphereParticleMM[i] = NewMultiMesh();
            SphereParticleMM[i].DrawScale = 0.2;
            SphereParticleMM[i].ScaleGlow = 0.5;
            SphereParticleMM[i].Texture = Texture'DS9_M4RifleParticleTexture';
            SphereParticleMM[i].Location = Location;

            if(Rand(10) > 8)
                SphereParticleMM[i].Lifespan = FRand() * 0.7 + 0.8;
            else
                SphereParticleMM[i].Lifespan = FRand() * 0.7 + 1.2;

            SphereParticleLifespan[i] = Level.TimeSeconds + SphereParticleMM[i].Lifespan;
        }

    	SetTimer(0.01, FALSE);
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  Generates triling particles behind the main projectile.
      REVISIONS:    00-02-16 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        CreateParticleTrail();
        DoDamage();

    	SetTimer(0.01, FALSE);
    }

Begin:

    Sleep(0.4);
    GotoState('GetFoggy');
}

/*****************************************************************************
  STATE:        ProjectileExploding
  DESCRIPTION:
  REVISIONS:    00-02-15 Simon  -started-
*****************************************************************************/
state GetFoggy
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-10-29 Simon  -started-
    *****************************************************************************/
    event BeginState()
    {
        local CTVE_MultiMesh MM;
        local vector FogLocation;
        local int i, ParticleCount;
        local float Lattitude, Longitude, Radius, FogLifespan, rcl;

        for(i = 0; i < SquirlyPC * 0.25; i++)
        {
            MM = NewMultiMesh();
            MM.Location = Location + VRand() * 20.0;
            MM.ScaleGlow = 0.15;
            MM.Lifespan = 5.5;
            MM.Texture = Texture'DS9_M4RifleFogTexture';
            MM.DrawScale = 4.0;
        }
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  Generates trailing particles behind the main projectile.
      REVISIONS:    00-02-16 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        local CTVE_MultiMesh MM;
        local vector FogLocation;
        local int i, ParticleCount;
        local float Lattitude, Longitude, Radius, FogLifespan, rcl;

        CreateParticleTrail();
        DoDamage();

    	SetTimer(0.04, FALSE);

        for(i = 0; i < SquirlyPC * 0.25; i++)
        {
            Lattitude = FRand() * 6.28;
            Longitude = FRand() * 6.28;
            Radius = 180.0 - FRand() * 70.0;

            rcl = Radius * cos(Lattitude);

            FogLocation.X = Location.X + (rcl * cos(Longitude));
            FogLocation.Y = Location.Y + (rcl * sin(Longitude));
            FogLocation.Z = Location.Z + (Radius * sin(Lattitude));

            if(PointCheck(FogLocation))
            {
                MM = NewMultiMesh();
                MM.Location = FogLocation;
                MM.ScaleGlow = 0.1 + (FRand() * 0.2);
                MM.Lifespan = 5.0;
                MM.Texture = Texture'DS9_M4RifleFogTexture';
                MM.DrawScale = 1.5;
            }
        }
    }

Begin:

    SphereRadius = 32.0;
    Sleep(0.5);
    GotoState('FadeoutAndDie');
}

/*****************************************************************************
  STATE:        FadeoutAndDie
  DESCRIPTION:
  REVISIONS:    00-02-15 Simon  -started-
*****************************************************************************/
state FadeoutAndDie
{
    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  Generates triling particles behind the main projectile.
      REVISIONS:    00-02-16 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        CreateParticleTrail();
        DoDamage();

    	SetTimer(0.01, FALSE);
    }

Begin:

    Sleep(1.3);
    Destroy();
}

