/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_ShipProj
*
*  Author        Simon Hallam
*
*  Date          00-10-04
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class ARD_ShipProj expands DS9_JemRifleProj;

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
    Super.PostBeginPlay();

//    AxisScale.Y = 1.5;
//    AxisScale.Z = 1.5;

    AxisScale.Y = 0.75;
    AxisScale.Z = 0.75;

	SetTimer(5.0, FALSE);
}

/*****************************************************************************
  FUNCTION:     Timer
  DESCRIPTION:
  REVISIONS:    00-02-03 Simon  -started-
*****************************************************************************/
function Timer()
{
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
    local rotator NewRot;
    local CTVE_MultiMesh MM;

    if(Level.bHighDetailMode)
    {
        if(RifleParticle == None)
            RifleParticle = Spawn(class'DS9_M4RifleParticle', Self,,,);

        MM = RifleParticle.NewMultiMesh();
        MM.DrawScale = (FRand() * 0.15) + 0.15;
        MM.Location = Location + VRand() * 8.0;
        MM.Lifespan = (FRand() * 0.25) + 0.35;

        MM = RifleParticle.NewMultiMesh();
        MM.DrawScale = (FRand() * 0.15) + 0.15;
        MM.Location = Location + VRand() * 4.0;
        MM.Lifespan = (FRand() * 0.25) + 0.35;
    }

    //
    //
    //
    NewRot = Rotation;
    NewRot.Roll += Rand(65536);
    SetRotation(NewRot);

    //
    // if there's something immediately ahead of us make our length shrink down to normal size
    //
    AxisX = Normal(Velocity);
    HitActor = Trace(HitLocation, HitNormal, Location + AxisX * 64.0, Location + AxisX * 4.0, TRUE);

    if((HitActor != None) &&
       (HitActor.bProjTarget || (HitActor == Level) || (HitActor.bBlockActors && HitActor.bBlockPlayers)) &&
       ((Pawn(HitActor) == None) || Pawn(HitActor).AdjustHitLocation(HitLocation, Velocity)))
    {
        TargetStretch = 1.0;
    }
    else
    {
//        TargetStretch = 24.0;
        TargetStretch = 12.0;
    }

    //
    // handle stretching or shrinking our length
    //
    if(AxisScale.X < TargetStretch)
        AxisScale.X += DeltaTime * 96.0;
    else
        AxisScale.X -= DeltaTime * 128.0;
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local CTV_WeaponImpactFX ImpactFX;

    SetPhysics(PHYS_None);
	bBlockPlayers = FALSE;
	bBlockActors = FALSE;

	if( Instigator == None )
		Instigator = level.Player;

	// must be energy so shield will work
    HurtRadius(Damage, 96.0, 'Energy', 0.0, HitLocation);

    ImpactFX = Spawn(class'DS9_JemRifleImpactFX', self,, HitLocation + HitNormal, Rotator(HitNormal));
    ImpactFX.HitActor = HitActor;
    ImpactFX.Init();

					// so the explostion know who it hit
    Spawn(class'DS9_JemRifleExplosion', self,, HitLocation + HitNormal, Rotator(HitNormal));

    if(Level.bHighDetailMode)
        Spawn(class'DS9.DS9_ImpactParticleBits', self,, HitLocation + HitNormal, Rotator(HitNormal));

    PlaySound(AudioImpact[Rand(2)], SLOT_None, 0.7,,,, TRUE);

    GotoState('WaitThenDie');
}

state WaitThenDie
{

Begin:

    bHidden = TRUE;
    Sleep(0.70);

    if(RifleParticle != None)
        RifleParticle.Destroy();

    Destroy();
}

//
// defaults
//
