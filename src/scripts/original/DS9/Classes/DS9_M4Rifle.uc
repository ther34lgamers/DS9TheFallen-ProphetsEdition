/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4Rifle
*
*  Author        Simon Hallam
*
*  Date          99-11-23
*
*  Portability   Platform dependent (unreal)
*
*  Description   The Jem Hadar M4 Rifle weapon, primary fire button fires 3 ultra
*                fast polaron energy plasts, secondary fire button fires single
*                polaron energy blast
*********************************************************************************/
class DS9_M4Rifle expands DS9_Weapon;

//
// import the graphic resources we need
//
#exec MESH C3DIMPORT MESH=DS9_M4RifleMesh C3DFILE=..\ds9\MODELS\DS9_M4Rifle.c3d
#exec MESHMAP NEW MESHMAP=DS9_M4RifleMesh MESH=DS9_M4RifleMesh
#exec OBJ LOAD FILE=textures\JHM4Rifle.utx PACKAGE=DS9.JHM4Rifle
#exec MESHMAP SETTEXTURE MESHMAP=DS9_M4RifleMesh NUM=1 TEXTURE=JHM4Rifle

#exec TEXTURE IMPORT NAME=M4RifleHudTexture	FILE=..\ds9\Textures\W_JemM4Rifle.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=M4RifleReloadSound1 FILE=..\ds9\sounds\jem_m4rifle_load2.wav


#exec AUDIO IMPORT NAME=M4RifleAltFire1 FILE=..\ds9\sounds\crd_dsrptr_rifle_A.wav
#exec AUDIO IMPORT NAME=M4RifleAltFire2 FILE=..\ds9\sounds\crd_dsrptr_rifle_B.wav
#exec AUDIO IMPORT NAME=M4RifleAltFire3 FILE=..\ds9\sounds\crd_dsrptr_rifle_C.wav


//
// variables
//
var Vector BarrelOffset[3];
var Vector ParticleStreamLocation[3];
var Vector CreateLocation;
var CTVE_Sprite RifleParticle;
var float AltRefireRate;
var CTV_WeaponImpactFX ImpactFX;

var sound AudioAltFire[3];

/*****************************************************************************
  FUNCTION:     PlayFireSound
  DESCRIPTION:
  REVISIONS:    99-11-23 Simon  -started-
*****************************************************************************/
function PlayFireSound()
{
}

/*****************************************************************************
  FUNCTION:     PlayAltFireSound
  DESCRIPTION:
  REVISIONS:    99-11-23 Simon  -started-
*****************************************************************************/
function PlayAltFireSound()
{
}

/*****************************************************************************
  FUNCTION:     Fire
  DESCRIPTION:  called when the player presses the fire button & we're outside
                 of the NormalFire or AltFiring states
  REVISIONS:    99-11-23 Simon  -started-
*****************************************************************************/
function Fire(float Value)
{
    if(Level.Player.Health <= 0)
        return;

	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

    GotoState('NormalFire');
}

/*****************************************************************************
  FUNCTION:     AltFire
  DESCRIPTION:  called when the player presses the anternate fire button &
                we're outside of the NormalFire or AltFiring states
  REVISIONS:    99-11-23 Simon  -started-
*****************************************************************************/
function AltFire(float Value)
{
    if(Level.Player.Health <= 0)
        return;

	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

    GotoState('AltFiring');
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
  STATE:        NormalFire
  DESCRIPTION:
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
state NormalFire
{
    /*****************************************************************************
      STATE:        Fire
      DESCRIPTION:
      REVISIONS:    99-11-23 Simon  -started-
    *****************************************************************************/
	function Fire(float F)
	{
	}

    /*****************************************************************************
      STATE:        AltFire
      DESCRIPTION:
      REVISIONS:    99-11-23 Simon  -started-
    *****************************************************************************/
	function AltFire(float F)
	{
	}

Begin:

    if(AmmoType.UseAmmo(10))
    {
		Recoil();
        Spawn(class'DS9_M4RifleProj', self);
        Spawn(class'DS9_M4RifleMuzzleFlash', self,, WeaponTipLocation);
       	RecordFireTime();
		Sleep(0.5);
        PlaySound(sound'M4RifleReloadSound1', SLOT_Talk, 0.5,,,, TRUE);

        if((RefireRate - 0.5) > 0.0)
            Sleep(RefireRate - 0.5);
    }

    GotoState('Idle');
}

/*****************************************************************************
  STATE:        AltFiring
  DESCRIPTION:
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
state AltFiring
{
    /*****************************************************************************
      STATE:        Fire
      DESCRIPTION:
      REVISIONS:    99-11-23 Simon  -started-
    *****************************************************************************/
	function Fire(float F)
	{
	}

    /*****************************************************************************
      STATE:        AltFire
      DESCRIPTION:
      REVISIONS:    99-11-23 Simon  -started-
    *****************************************************************************/
	function AltFire(float F)
	{
	}

Begin:

    if(AmmoType.UseAmmo(15))
    {
		Recoil();
		RecordFireTime();
//		PlaySound(AudioAltFire[Rand(3)], SLOT_None, 500, FALSE, 60.0 ,0.75 + ((Frand() * 0.05)), FALSE);
//		PlaySound(AudioAltFire[Rand(3)], SLOT_None, 1.0, FALSE, 60.0 ,0.75 + ((Frand() * 0.05)), FALSE);
        PlaySound(AudioAltFire[Rand(3)], SLOT_None, 1.0);
        Spawn(class'DS9_M4RifleAltProj', Owner,, WeaponTipLocation, WeaponTipRotation);
        Sleep(AltRefireRate);
    }

    GotoState('Idle');
}


//
// defaults
//
