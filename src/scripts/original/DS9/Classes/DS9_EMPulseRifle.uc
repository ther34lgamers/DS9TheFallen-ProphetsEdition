/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifle
*
*  Author        Simon Hallam
*
*  Date          00-03-24
*
*  Portability   Platform dependent (unreal)
*
*  Description	 DS9's BFG, it's one big fucking gun.
*********************************************************************************/
class DS9_EMPulseRifle expands DS9_Weapon;

//
// import graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=EMPulseRifleMesh C3DFILE=MODELS\DS9_EMPulseRifle.c3d
#exec TEXTURE IMPORT NAME=EMPulseRifleHUDTexture FILE=Textures\W_GriPulse.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

//
// inport the audio resources we'll need
//
#exec AUDIO IMPORT NAME=Audio_EMPulseRifleBuildup FILE=..\ds9\sounds\grig_plse_build_e.wav

//
// variables
//
var() float  MaxPulsePowerBuildupTime;
var() float  AmmoUseRate;
var() float  AltAmmoUseRate;

var  sound   AudioBuild;

var  float   AmmoUsed;
var  float   StartFireTime;
var  float   StopFireTime;
var  float   ReloadTime;
var  float   PulsePowerFactor;

var  DS9_EMPulseRifleProj TheProjectile;

/*****************************************************************************
  FUNCTION:     Fire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function Fire(float Value)
{
	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

    if(((Level.TimeSeconds - StartFireTime) > 0.25) && AmmoType.AmmoAmount > 0)
	{
        bStillFiring = TRUE;
		GotoState('NormalFire');
	}
}

/*****************************************************************************
  FUNCTION:     AltFire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function AltFire(float Value)
{
	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

    if(((Level.TimeSeconds - StartFireTime) > 0.25) && AmmoType.AmmoAmount > 0)
	{
        PlayAnim('open');

        bStillFiring = TRUE;
	    GotoState('AltFiring');
	}
}

/*****************************************************************************
  STATE:        AltFiring
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
state AltFiring
{
    event BeginState()
    {
        AmmoUsed = 0.0;
        PulsePowerFactor = 0.0;
        StartFireTime = Level.TimeSeconds;

        //
        // use up some ammo
        //
        if(AmmoType.AmmoAmount < 5)
            AmmoType.UseAmmo(AmmoType.AmmoAmount);
        else
            AmmoType.UseAmmo(5);

        //
        // create the projectile that's gonna get fired
        //
        if(TheProjectile == None)
            TheProjectile = Spawn(class'DS9_EMPulseRifleProj', Owner,, WeaponTipLocation, WeaponTipRotation);
    }

    event EndState()
    {
        bStillFiring = FALSE;
        StopFireTime = Level.TimeSeconds;
        AmbientSound = None;

        PlayAnim('open');
        AnimFrame = 1.0;
        bAnimReversed = TRUE;
    }

	function FireTheProjectile()
	{
		RecordFireTime();
	
		Level.Player.bAltFire = 0;
		AmbientSound = None;

		if(TheProjectile != None)
		{
			if(PulsePowerFactor > 1.0)
				PulsePowerFactor = 1.0;

			TheProjectile.SetLocation(WeaponTipLocation);
			TheProjectile.SetRotation(WeaponTipRotation);
			TheProjectile.SetPowerFactor(PulsePowerFactor);
			TheProjectile.GotoState('Flying');
//			RecoilAmount = 2 + 10 * PulsePowerFactor;
//			RecoilAmount = 5 + 7 * PulsePowerFactor;
			RecoilAmount = 8 + 8 * PulsePowerFactor;
			Recoil();
			TheProjectile = None;   // we've been a good parent, raised our TheProjectile well & taught it all we know.
									// Now it's time for TheProjectile to venture out into the world on it's own & make
									// a little carniage & havoc without our support.
		}
		GoToState('Idle');
	}

	function Tick(float DeltaTime)
	{
        Global.Tick(DeltaTime);

        //
        // if we've got ammo to use & we're not already at maximum pulse power, use up the ammo & set the PulsePowerFactor
        //
        if(PulsePowerFactor < 1.0 && AmmoType.AmmoAmount > 0)
        {
            AmbientSound = AudioBuild;

            AmmoUsed += AmmoUseRate * DeltaTime;
            if(AmmoUsed >= 1.0)
            {
                //
                // use the ammo
                //
                AmmoType.UseAmmo(AmmoUsed);
                AmmoUsed -= int(AmmoUsed);
            }

            //
            // calc the pulse power factor
            //
            PulsePowerFactor += DeltaTime * (1.0 / MaxPulsePowerBuildupTime);

            if(PulsePowerFactor > 1.0)
            {
                PulsePowerFactor = 1.0;
                FireTheProjectile();
                return;
            }
            else
                TheProjectile.SetPowerFactor(PulsePowerFactor);

			if(Level.Player.bAltFire == 0)
			{
				FireTheProjectile();
				return;
			}
        }
        else
        {
            //
            // we must've run out of ammo, fire the projectile now!
            //
            FireTheProjectile();
            return;
        }

        if(TheProjectile != None)
        {
            TheProjectile.SetLocation(WeaponTipLocation);
            TheProjectile.SetRotation(WeaponTipRotation);
        }
	}


Begin:

}

/*****************************************************************************
  STATE:        NormalFire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
                00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
state NormalFire
{
    event BeginState()
    {
        AmmoUsed = 1.0;                     // wanna use a sungle chunck off ammo straight away so the projectile
                                            // will get created straight away (if we actually have the ammo to use)
        PulsePowerFactor = 0.0;
        StartFireTime = Level.TimeSeconds;

        if(AmmoType.AmmoAmount < 5)
            AmmoType.UseAmmo(AmmoType.AmmoAmount);
        else
            AmmoType.UseAmmo(5);

        TheProjectile = Spawn(class'DS9_EMPulseRifleProj', Owner,, WeaponTipLocation, WeaponTipRotation);
        FireTheProjectile();
    }

    event EndState()
    {
        bStillFiring = FALSE;
        StopFireTime = Level.TimeSeconds;
        AmbientSound = None;
    }

	function FireTheProjectile()
	{
		RecordFireTime();

		Level.Player.bFire = 0;
		AmbientSound = None;

		if(TheProjectile != None)
		{
			if(PulsePowerFactor > 1.0)
				PulsePowerFactor = 1.0;

			TheProjectile.SetLocation(WeaponTipLocation);
			TheProjectile.SetRotation(WeaponTipRotation);
			TheProjectile.SetPowerFactor(PulsePowerFactor);
			TheProjectile.GotoState('Flying');
			RecoilAmount = 2 + 10 * PulsePowerFactor;
			Recoil();
			TheProjectile = None;   // we've been a good parent, raised our TheProjectile well & taught it all we know.
									// Now it's time for TheProjectile to venture out into the world on it's own & make
									// a little carniage & havoc without our support.
		}
		GoToState('Idle');
	}

//	function Tick(float DeltaTime)
//	{
//        Global.Tick(DeltaTime);
//	}

Begin:
	RecordFireTime();
}


//
// defaults
//
