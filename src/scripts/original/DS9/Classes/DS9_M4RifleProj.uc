/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleProj
*
*  Author        Simon Hallam
*
*  Date          99-12-14
*
*  Portability   Platform dependent (unreal)
*
*  Description   The JemHadar M4Rifle primary projectile
*********************************************************************************/
class DS9_M4RifleProj expands DS9_Projectile;

//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=M4RifleFireSound1 FILE=..\ds9\sounds\jem_m4rifle_dist.wav

//
// variables
//
var sound AudioFire[3];
var Vector BarrelOffset[3];
var Vector ParticleStreamOffset[3];
var Vector CreateLocation;

var float MaxDamageRange;
var float MaxDamageRadius;

var int DamageActorCount;

var CTVE_Sprite RifleParticle;
var CTV_WeaponImpactFX ImpactFX;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-12-14 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local vector EndTrace;
    local rotator dummy;
    local vector WeaponAxesX, WeaponAxesY, WeaponAxesZ;
    local vector TargetLocation, TargetVector, TargetNormal;
    local actor TargetActor;
    local DS9_M4Rifle M4Rifle;

    PlayDummySound(1.0, 2560);
//    PlaySound(AudioFire[Rand(3)], SLOT_Talk, 500,,,, TRUE);
    PlaySound(AudioFire[Rand(3)], SLOT_None, 0.8,,,, TRUE);

    if(Owner.IsA('DS9_M4Rifle'))
    {
        M4Rifle = DS9_M4Rifle(Owner);

        InstantHit(M4Rifle.WeaponTipLocation,
                   M4Rifle.WeaponTipRotation,
                   M4Rifle.WeaponAxesX,
                   M4Rifle.WeaponAxesY,
                   M4Rifle.WeaponAxesZ,
                   M4Rifle.TargetActor,
                   M4Rifle.TargetLocation,
                   M4Rifle.TargetVector,
                   M4Rifle.TargetNormal);
    }
    else
    {
        //
        // throw out a trace to see if the gun has anything in its sight
        //
        GetAxes(Rotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
        EndTrace = Location + (10000.0 * WeaponAxesX);
        TargetActor = Trace(TargetLocation, TargetNormal, EndTrace, Location, TRUE);

        //
        // figure out what we hit (if anything)
        //
        if(TargetActor != None && (TargetActor.IsA('Pawn') || TargetActor.IsA('Decoration')))
        {
            //
            // we've got ourselves a target!
            //
            TargetVector = TargetActor.Location - Location;
        }
        else
        {
            //
            // target... there's no target
            //
            if(TargetActor != None)
            {
                //
                // well... we did hit something - but it doesn't qualify as a real target object
                //
                TargetLocation = TargetLocation;
                TargetVector = TargetLocation - Location;
            }
            else
            {
                //
                // the trace hit nothing at all - not even the level geometry
                //
                TargetLocation = EndTrace;
                TargetVector = EndTrace - Location;
            }
        }

        //
        // now do the instant hit stuff
        //
        InstantHit(Location,
                   Rotation,
                   WeaponAxesX,
                   WeaponAxesY,
                   WeaponAxesZ,
                   TargetActor,
                   TargetLocation,
                   TargetVector,
                   TargetNormal);
    }
}

/*****************************************************************************
  FUNCTION:     InstantHit
  DESCRIPTION:  Does damage to the target & spawns various after effects RIGHT
                THIS FREAKIN INSTANT!
  REVISIONS:    99-12-14 Simon  -started-
*****************************************************************************/
function InstantHit(vector WeaponTipLocation,
                    rotator WeaponTipRotation,
                    vector WeaponAxesX,
                    vector WeaponAxesY,
                    vector WeaponAxesZ,
                    actor TargetActor,
                    vector TargetLocation,
                    vector TargetVector,
                    vector TargetNormal)
{
    local vector RealLocation;
    local actor PotentialTarget;
    local float PotentialTargetRange;
    local float DistanceFromShotLine;
    local float ShotRadiusAtThisRange;
    local vector PotentialTargetVector;
    local vector PotentialTargetNormal;
    local vector tempVector1, tempVector2;
    local float DamageScalar;
    local float MomentumAmount;
    local int DamagedActorCount;

    local float RangeToTarget, Spread;
    local vector X, Y, Z;

    RealLocation = Location;
    SetLocation(TargetLocation);
    PlayDummySound(1.0, 1024);
    SetLocation(RealLocation);

    HitActor = Trace(TargetLocation, TargetNormal, Location + 6000.0 * WeaponAxesX, Location, FALSE);

    if(HitActor == NONE)
    {
        TargetLocation = Location + MaxDamageRange * WeaponAxesX;
        TargetNormal = WeaponAxesX;
    }

    TargetVector = TargetLocation - Location;
    RangeToTarget = VSize(TargetVector);
	GetAxes(rotator(TargetNormal), X, Y, Z);

    RealLocation = Location;
    SetLocation(Location + (WeaponAxesX * MaxDamageRange * 0.5));

    Velocity = WeaponAxesX * 1500.0;//OwnerProj.Velocity / 30;

    foreach radiusactors(class'actor', PotentialTarget, (MaxDamageRange * 0.5) + 4.0)
    {
        if(PotentialTarget != self &&
           PotentialTarget != owner &&
           (owner != None && owner.owner != PotentialTarget) &&
           ((PotentialTarget.IsA('Pawn') && Pawn(PotentialTarget).Health > 0.0) || PotentialTarget.IsA('Decoration')))
        {
            //
            // figure out whether PotentialTarget is within our "damage cone" or not
            //
            PotentialTargetVector = PotentialTarget.Location - RealLocation;
            PotentialTargetRange  = vsize(PotentialTargetVector);
            ShotRadiusAtThisRange = PotentialTargetRange * (MaxDamageRadius / MaxDamageRange);
            DistanceFromShotLine  = vsize(PotentialTarget.Location - (RealLocation + (WeaponAxesX * PotentialTargetRange)));

            if(PotentialTargetRange > 1024.0)
                ShotRadiusAtThisRange = 228.0;

//            if(!owner.IsA('DS9_Weapon') && ShotRadiusAtThisRange > 8.0)
            if(!owner.IsA('DS9_Weapon') && ShotRadiusAtThisRange > 16.0)    // <Simon 00-10-20> Increased at Richards request
                ShotRadiusAtThisRange = 16.0;

            if(DistanceFromShotLine < (ShotRadiusAtThisRange + PotentialTarget.CollisionRadius) ||
               PotentialTargetRange < 64)
            {
                //
                // PotentialTarget IS within the "damage cone", if we've got line of sight to it we're gonna give it some damage
                //
                if(Trace(tempVector1, tempVector2, RealLocation, PotentialTarget.Location, FALSE) == NONE)
                {
                    DamageScalar = 1.0 - (PotentialTargetRange / MaxDamageRange);

                    if(PotentialTargetRange > 128)
                        DamageScalar *= 1.0 - (DistanceFromShotLine / (ShotRadiusAtThisRange + PotentialTarget.CollisionRadius));

                    MomentumAmount = MomentumTransfer * DamageScalar * DamageScalar;

                    if(MomentumAmount < 360.0)
                        MomentumAmount = 360.0;

                    Damage = 36.0 * DamageScalar;
                    if(Damage > 30.0)
                        Damage = 30.0;

                    PotentialTargetNormal = -(PotentialTargetVector / PotentialTargetRange);

                    PotentialTarget.TakeDamage(Damage,
                                               Owner.Instigator,
                                               PotentialTarget.Location,
                                               MomentumAmount * PotentialTargetNormal,
                                               'M4Rifle');

                	Spawn(class'DS9_JemRifleExplosion',
                          self,,
                          PotentialTarget.Location + PotentialTargetNormal * 20.0,
                          Rotator(PotentialTargetNormal));

                    if(Level.bHighDetailMode)
                        Spawn(class'DS9_M4RifleImpactParticle1',
                                         self,,
                                         PotentialTarget.Location + PotentialTargetNormal,
                                         Rotator(PotentialTargetNormal));

                    DamagedActorCount ++;
                }
            }
        }
    }

    //
    // add some extra visual flashy stuff:
    //  line of particles
    //  1 or 3 rings depending upon how close the HitActor is
    //
    SetLocation(RealLocation);

    if(DamagedActorCount < 3)
    {
        if(RangeToTarget < 300.0 || !Level.bHighDetailMode)
        {
            Spawn(class'DS9_M4RifleImpactGlow',
                  self,,
                  TargetLocation + TargetNormal,
                  Rotator(TargetNormal));
        }
        else
        {
            if(RangeToTarget < 500.0)
                Spread = RangeToTarget * 0.02;
            else
                Spread = 500.0 * 0.02;

            Spawn(class'DS9_M4RifleImpactGlow',
                  self,,
                  TargetLocation + 4.0 * X + ((BarrelOffset[0].Y * Y + BarrelOffset[0].Z * Z) * Spread * 6.0) + TargetNormal,
                  Rotator(TargetNormal));

            Spawn(class'DS9_M4RifleImpactGlow',
                  self,,
                  TargetLocation + 4.0 * X + ((BarrelOffset[1].Y * Y + BarrelOffset[1].Z * Z) * Spread * 6.0) + TargetNormal,
                  Rotator(TargetNormal));

            Spawn(class'DS9_M4RifleImpactGlow',
                  self,,
                  TargetLocation + 4.0 * X + ((BarrelOffset[2].Y * Y + BarrelOffset[2].Z * Z) * Spread * 6.0) + TargetNormal,
                  Rotator(TargetNormal));
        }
    }

    if(DamagedACtorCount == 0 && Level.bHighDetailMode)
    {
        Spawn(class'DS9_M4RifleImpactParticle1',
              self,,
              TargetLocation + TargetNormal,
              Rotator(TargetNormal));
    }

    CreateParticleBeam(TargetVector, WeaponAxesX, WeaponTipLocation);

	SetTimer(1.0, FALSE);
}

/*****************************************************************************
  EVENT:        Timer
  DESCRIPTION:  Kill off our multi mesh particle base object as well as
                ourself.
  REVISIONS:    00-04-30 Simon  -started-
*****************************************************************************/
function Timer()
{
    if(RifleParticle != NONE)
        RifleParticle.Destroy();

    Destroy();
}

/*****************************************************************************
  STATE:        CreateParticleBeam
  DESCRIPTION:
  REVISIONS:    99-11-29 Simon  -started-
*****************************************************************************/
function CreateParticleBeam(vector TargetVector, vector WeaponAxesX, vector WeaponTipLocation)
{
    local CTVE_MultiMesh MM;
    local float Length;
    local float RndRange;
    local float Rnd;
    local int ParticleCount;
    local int i, j;

    Length = vsize(TargetVector);
    ParticleCount = Length * 0.10;

    if(Level.bHighDetailMode)
    {
        if(ParticleCount > 20)
            ParticleCount = 20;
    }
    else
    {
        if(ParticleCount > 10)
            ParticleCount = 10;
    }

    if(Length > 3000.0)
        Length = 3000.0;

    RndRange = sqrt(Length);

    RifleParticle = Spawn(class'DS9_M4RifleParticle', Self,,,);

    for(i = 0; i < ParticleCount; i++)
    {
        for(j = 0; j < 3; j++)
        {
            Rnd = Rand(Rand(Length)) + 32.0;
            MM = RifleParticle.NewMultiMesh();
            MM.DrawScale = (FRand() * 0.15) + 0.015;
            MM.Location = WeaponTipLocation + ParticleStreamOffset[j] + WeaponAxesX * Rnd;
            MM.Lifespan = (Rnd * 0.0002) + 0.275;
        }
    }
}

//
// defaults
//
