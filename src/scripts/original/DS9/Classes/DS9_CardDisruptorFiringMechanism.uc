/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorFiringMechanism
*
*  Author        Simon Hallam
*
*  Date          00-03-23
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_CardDisruptorFiringMechanism expands DS9_Weapon;

//
// import the sound resources we need
//
#exec AUDIO IMPORT NAME=Audio_DisruptorLoop FILE=sounds\disruptor_lp.wav
#exec AUDIO IMPORT NAME=Audio_DisruptorEnd FILE=sounds\disruptor_end.wav

//
// variables
//
var sound AudioDisruptorEnd;

var DS9_CardDisruptorProjTracer Tracer;
var DS9_CardDisruptorProj Chaser;
var float AngularOffset;
var float SizeChangeRate;
var float LastPrimaryFireTime;
var int PrimaryShotsStillToFireCount, i;
var rotator dummyrot;
var bool bAutoDestroyIfOwnerIsNotPlayer;
var int InitialTicks;
var bool bUsedSomeAmmo;
var float fSoundVolume;
var bool bPlayerLetgo;

var DS9_CardDisruptorMuzzleFlash MuzzleFlash;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-10-15 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    MuzzleFlash = Spawn(class'DS9_CardDisruptorMuzzleFlash', self);
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    InitialTicks++;
    if(InitialTicks == 5)
        DoNextAppropriateState();
}

/*****************************************************************************
  FUNCTION:     DoNextAppropriateState
  DESCRIPTION:  Stub that does nothing, real functionality is provided in
                state code.
  REVISIONS:    00-04-30 Simon  -started-
*****************************************************************************/
function DoNextAppropriateState()
{
    //
    // does nothing, real functionality happens in state code implementation(s)
    //
}

/*****************************************************************************
  FUNCTION:     SetFireVector
  DESCRIPTION:  NPC owners call this function to set the vector between the
                weapon tip to the targeted world location the projectiles will
                be fired at.  The value is used to determine the projectiles
                orientation & "swoop in" point.
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
function SetTargetVector(vector NewTargetVector)
{
    TargetVector = NewTargetVector;
    WeaponTipLocation = Location;
    WeaponTipRotation = Rotator(TargetVector);
}

/*****************************************************************************
  FUNCTION:     FirePrimary
  DESCRIPTION:  Derived weapons & NPC owners call this function to launch
                disruptor projectiles
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
function FirePrimary(int NumShotsToFire)
{
    PrimaryShotsStillToFireCount = NumShotsToFire;
    GotoState('FirePrimaryState');
}

/*****************************************************************************
  FUNCTION:     FireSecondary
  DESCRIPTION:  Derived weapons & NPC owners call this function to launch
                disruptor projectiles
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
function FireSecondary()
{
    GotoState('FireSecondaryState');
}

/*****************************************************************************
  FUNCTION:     ProjectileFire
  DESCRIPTION:
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    return None;
}

/*****************************************************************************
  FUNCTION:     PlayFireSound
  DESCRIPTION:
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
function PlayFireSound()
{
    PlayDummySound(1.0, 2048);
}

/*****************************************************************************
  FUNCTION:     PlayAltFireSound
  DESCRIPTION:
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
function PlayAltFireSound()
{
    PlayDummySound(1.0, 2560);
    PlaySound(AudioDisruptorEnd, SLOT_None, 1.0,,,, TRUE);
}

/*****************************************************************************
  STATE:        FirePrimaryState
  DESCRIPTION:
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
state FirePrimaryState
{
	function Fire(float F)
	{
	}

	function AltFire(float F)
	{
	}

Begin:

    fSoundVolume = 250.0;
    SoundVolume = 250;
    AmbientSound = Sound'Audio_DisruptorLoop';

    while(PrimaryShotsStillToFireCount > 0)
    {
        Owner.C3DGetAttachPtCoords('GunTip', WeaponTipLocation, dummyrot);

        Spawn(class'DS9_CardDisruptorProj', owner,, WeaponTipLocation, WeaponTipRotation);

        if(MuzzleFlash != NONE)
            MuzzleFlash.Fire();

        PlayFireSound();

        LastPrimaryFireTime = Level.TimeSeconds;

        Sleep(RefireRate);

        PrimaryShotsStillToFireCount--;
    }

    GotoState('FadeSoundThenDieOrIdle');
}

state FadeSoundThenDieOrIdle
{
    function Tick(float DeltaTime)
    {
        Global.Tick( deltaTime );

        if(fSoundVolume > 0.0)
        {
            fSoundVolume -= DeltaTime * 1500.0;
            if(fSoundVolume < 0.0)
                fSoundVolume = 0.0;
            SoundVolume = fSoundVolume;
        }
        else
        {
            fSoundVolume = 0.0;
            SoundVolume = 0;
        }
    }

Begin:

    Sleep(0.5);

    if(bAutoDestroyIfOwnerIsNotPlayer)
    {
        if(MuzzleFlash != NONE)
            MuzzleFlash.Destroy();

        Destroy();
    }

    GotoState('Idle');
}

/*****************************************************************************
  STATE:        PlayerFirePrimaryState
  DESCRIPTION:
  REVISIONS:    00-10-15 Simon  -started-
*****************************************************************************/
state PlayerFirePrimaryState
{
	function Fire(float F)
	{
	}

	function AltFire(float F)
	{
	}

    function EndState()
    {
        if(Owner == Level.Player && Level.Player.bFire == 0)
            PlaySound(AudioDisruptorEnd, SLOT_None, 0.5,,,, TRUE);
    }

Begin:

    fSoundVolume = 250.0;
    SoundVolume = 250;
    AmbientSound = Sound'Audio_DisruptorLoop';

	GetWeaponTipData(ProjectileSpeed, WeaponTipLocation, WeaponTipRotation);
//    Spawn(class'DS9_CardDisruptorProj', self,, WeaponTipLocation, WeaponTipRotation);
    Spawn(class'DS9_CardDisruptorProj', Level.Player,, WeaponTipLocation, WeaponTipRotation);
    LastPrimaryFireTime = Level.TimeSeconds;

    if(MuzzleFlash != NONE)
        MuzzleFlash.Fire();

//    Sleep(0.001);

    InformAIOfImenentFire();
    PlayFireSound();

    Sleep(RefireRate);
    GotoState('Idle');
}

/*****************************************************************************
  STATE:        FireSecondaryState
  DESCRIPTION:
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
state FireSecondaryState
{
	function Fire(float F)
	{
	}

	function AltFire(float F)
	{
	}

    /*****************************************************************************
      STATE:        CalcSizeChangeRate
      DESCRIPTION:  Calculates the rate of change of the radius of the alt fire
                    effect so that the 'rockets' will either all curve in
                    perfectly to meet at the target location or just angle gently
                    out based upon how glose the weapon is to the target location
      REVISIONS:    00-01-24 Simon  -started-
    *****************************************************************************/
    function float CalcSizeChangeRate()
    {
        local float TargetRange;
        local int temp;

        TargetRange = VSize(TargetVector);

        if(TargetRange < 580.0)
        {
            return 8.0;
        }
        else
        {
            temp = TargetRange / 900.0;

            if(temp < 1)
                temp = 1;

            if(temp > 3)
                temp = 3;

            return (class'DS9_CardDisruptorProjTracer'.default.Speed / TargetRange) * (temp * 3.14159);
        }
}

Begin:

    PlayAltFireSound();

	if( Owner == Level.Player )
		GetWeaponTipData( AltProjectileSpeed, WeaponTipLocation, WeaponTipRotation );

    if(MuzzleFlash != NONE)
        MuzzleFlash.Fire();

    Tracer = Spawn(class'DS9_CardDisruptorProjTracer', self,, WeaponTipLocation, WeaponTipRotation);

    SizeChangeRate = CalcSizeChangeRate();

    if(Owner.IsA('CTV_Player'))
    {
        for(i = 0; i < 5; i++)
        {
            if(AmmoType.AmmoAmount < 2)
                bUsedSomeAmmo = AmmoType.UseAmmo(AmmoType.AmmoAmount);
            else
                bUsedSomeAmmo = AmmoType.UseAmmo(2);

            if(bUsedSomeAmmo)
            {
                Chaser = Spawn(class'DS9_CardDisruptorProj', owner,, WeaponTipLocation, WeaponTipRotation);
                Chaser.Follow(Tracer, Tracer, WeaponAxesX, WeaponAxesY, WeaponAxesZ, SizeChangeRate);
                Chaser.GotoState('Chaser');
                Tracer.AddProj(Chaser);
            }
        }
    }
    else
    {
        GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);

        for(i = 0; i < 5; i++)
        {
            Chaser = Spawn(class'DS9_CardDisruptorProj', owner,, WeaponTipLocation, WeaponTipRotation);
            Chaser.Follow(Tracer, Tracer, WeaponAxesX, WeaponAxesY, WeaponAxesZ, SizeChangeRate);
            Chaser.GotoState('Chaser');
            Tracer.AddProj(Chaser);
        }
    }

	Sleep(AltRefireRate);

    if(bAutoDestroyIfOwnerIsNotPlayer && Owner != Level.Player)
    {
        Sleep(0.5);

        if(MuzzleFlash != NONE)
            MuzzleFlash.Destroy();

        Destroy();
    }

    GotoState('Idle');
}

state Idle
{
    function Tick(float DeltaTime)
    {
        if(Owner == Level.Player)
        {
			Global.Tick( deltaTime );

            if((bPlayerLetgo && fSoundVolume > 0.0) ||
               Level.Player.Weapon != self ||
               Level.Player.bFire == 0 ||
               AmmoType.AmmoAmount == 0 ||
               (owner.IsA('CTV_Player') && CTV_Player(Level.Player).bWeaponObstructed))
            {
                bPlayerLetgo = TRUE;

                if(fSoundVolume > 0.0)
                {
                    fSoundVolume -= DeltaTime * 1500.0;
                    if(fSoundVolume < 0.0)
                        fSoundVolume = 0.0;
                    SoundVolume = fSoundVolume;
                }
                else
                {
                    fSoundVolume = 0.0;
                    SoundVolume = 0;
                }
            }
            else
            {
                if(AmmoType.AmmoAmount != 0 &&
                   !bPlayerLetgo)
                {
                    fSoundVolume = 250.0;
                    SoundVolume = 250;
                }
            }
        }
    }
}

