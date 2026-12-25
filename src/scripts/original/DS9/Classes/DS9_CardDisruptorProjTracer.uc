/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorProjTracer
*
*  Author        Simon Hallam
*
*  Date          00-01-20
*
*  Portability   Platform dependent (unreal)
*
*  Description   Invisible tracer object used by the CardDisruptor alt fire to
*                give the 'rockets' an object to track onto.  Is also used as the
*                base object for the multimesh particle trails behind each
*                'rocket'
*********************************************************************************/
class DS9_CardDisruptorProjTracer expands DS9_Projectile;

//
// import the graphic resources we need
//
#exec TEXTURE IMPORT NAME=RedParticleTexture FILE=Textures\ParticleRed1.PCX

//
//
//
#exec AUDIO IMPORT NAME=CardDisruptorTracerSound FILE=..\ds9\sounds\crd_dsrptr_prjctl_alt.wav

//
// variables
//
var DS9_CardDisruptorProj RocketProj[8];
var int RocketProjCount;
var float NextDummySoundTime;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-04-14 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    Speed = class'DS9_CardDisruptor'.default.AltProjectileSpeed;
    Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     AddProj
  DESCRIPTION:
  REVISIONS:    00-01-24 Simon  -started-
*****************************************************************************/
function AddProj(DS9_CardDisruptorProj Proj)
{
    RocketProj[RocketProjCount] = Proj;
    RocketProjCount++;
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
  FUNCTION:     HitWall
  DESCRIPTION:
  REVISIONS:    99-09-22 Simon  -started-
*****************************************************************************/
simulated function HitWall(vector HitNormal, actor Wall)
{
    HitActor = Wall;
    Explode(Location, HitNormal);
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
                00-07-03 Simon  All remaining rockets now do a small explosion
                                regardless of whether a big explosion gets
                                played too.
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local CTV_WeaponImpactFX ImpactFX;
    local DS9_CardDisruptorBigTrailParticle BigTrailParticle;
    local int i, AliveCount;

    PlayDummySound(1.0, 1024);

    AliveCount = 0;
    for(i=0; i < RocketProjCount; i++)
        if(RocketProj[i] != None && !RocketProj[i].bDeleteMe && !RocketProj[i].bDyingButWaitingForParticleEffects)
        {
            RocketProj[i].bExplodeWithoutDamage = TRUE;
            RocketProj[i].Explode(RocketProj[i].Location, HitNormal);   // each alive rocket does a small explosion
            AliveCount++;                                               // we keep a count of how many rockets were left in the group
        }

    if(AliveCount > 2)
    {
        //
        // there are at least 3 rockets still tracking us, we're gonna do a big explosion
        //
        Spawn(class'DS9_ExplosionSound', self,, HitLocation);

        ImpactFX = Spawn(class'DS9_CardDisruptorAltBigImpactFX',
                         Owner,,
                         HitLocation + HitNormal,
                         Rotator(HitNormal));

        ImpactFX.HitActor = HitActor;
        ImpactFX.Init();

        if(Level.bHighDetailMode)
        {
            Spawn(class'DS9_CardDisruptorBigTrailParticle',
                  Owner,,
                  HitLocation + HitNormal,
                  Rotator(HitNormal));

            Spawn(class'DS9_CardDisruptorBigTrailParticle',
                  Owner,,
                  HitLocation + HitNormal,
                  Rotator(HitNormal));

            if(Rand(10) > 5)
            {
                BigTrailParticle = Spawn(class'DS9_CardDisruptorBigTrailParticle',
                                         Owner,,
                                         HitLocation + HitNormal,
                                         Rotator(HitNormal));

                if(vsize(Location - Level.Player.Location) < 400.0)
                    BigTrailParticle.SendByCamera();
            }
        }
    }

    Owner.HurtRadius(4.0 * AliveCount, 100.0, 'damage', 100.0 * AliveCount, HitLocation);

    Destroy();
}

/*****************************************************************************
  STATE:        Flying
  DESCRIPTION:  We're just gonna fly forwards for a few seconds then destroy
                ourself
  REVISIONS:    00-01-20 Simon  -started-
*****************************************************************************/
auto state Flying
{
    function Tick(float DeltaTime)
    {
        Super.Tick(DeltaTime);

        if(NextDummySoundTime < Level.TimeSeconds)
        {
            PlayDummySound(1.0, 768);
            NextDummySoundTime = Level.TimeSeconds + 0.2;
        }
    }

Begin:

    Velocity = Speed * vector(Rotation);
}

