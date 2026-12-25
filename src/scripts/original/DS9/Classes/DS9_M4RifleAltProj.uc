/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleAltProj
*
*  Author        Simon Hallam
*
*  Date          00-02-15
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleAltProj expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=M4RifleAltProjMesh C3DFILE=MODELS\DS9_JemRiflePulse.c3d

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=DS9_Audio_Projectile FILE=sounds\crd_dsrptr_prjctl_alt.wav


//
// variables
//
var sound   AudioFire[4];
var sound   AudioImpact[3];
var CTVE_Sprite ParticleMaster;
var float NextDummySoundTime;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    00-02-15 Simon  -started-
*****************************************************************************/
simulated function PostBeginPlay()
{
    Speed = class'DS9_M4Rifle'.default.AltProjectileSpeed;
    MaxSpeed = class'DS9_M4Rifle'.default.AltProjectileSpeed;
	Velocity = Speed * vector(Rotation);
	SetTimer(0.010 + FRand() * 0.010, FALSE);

    PlayDummySound(1.0, 2048);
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
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local CTV_WeaponImpactFX ImpactFX;

    PlayDummySound(1.0, 768);

    if(HitActor != None)
        HitActor.TakeDamage(Damage,
                            Owner,
                            HitLocation,
                            HitNormal * 200.0,
                            'Poisoned');

    Spawn(class'DS9_M4RifleAltExplosion', self,, HitLocation + HitNormal, Rotator(HitNormal));

    if(ParticleMaster != None)
        ParticleMaster.Destroy();

    Destroy();
}

/*****************************************************************************
  STATE:        ProjectileFlying
  DESCRIPTION:
  REVISIONS:    00-02-15 Simon  -started-
*****************************************************************************/
auto state ProjectileFlying
{
    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  Generates triling particles behind the main projectile.
      REVISIONS:    00-02-03 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        local CTVE_MultiMesh MM;
        local int i;

        if(NextDummySoundTime < Level.TimeSeconds)
        {
            PlayDummySound(1.0, 768);
            NextDummySoundTime = Level.TimeSeconds + 0.1;
        }

        if(Level.bHighDetailMode)
        {
            if(ParticleMaster == None)
                ParticleMaster = Spawn(class'DS9_M4RifleParticle', Self,,,);

            for(i = 0; i < 6; i++)
            {
                MM = ParticleMaster.NewMultiMesh();
                MM.DrawScale = (FRand() * 0.15) + 0.015;
                MM.Location = Location + VRand() * 4.0;
                MM.Lifespan = (FRand() * 0.2) + 0.2;
            }
        }

    	SetTimer(0.010 + FRand() * 0.010, FALSE);
    }
}

//
// defaults
//
