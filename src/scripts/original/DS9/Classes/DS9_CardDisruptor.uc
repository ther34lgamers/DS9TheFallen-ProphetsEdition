/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptor
*
*  Author        Simon Hallam
*
*  Date          99-09-07
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptor expands DS9_CardDisruptorFiringMechanism;

#exec MESH C3DIMPORT MESH=DS9_CardDisruptorMesh C3DFILE=MODELS\DS9_CardassianDisruptor.c3d
#exec TEXTURE IMPORT NAME=CardDisruptorHudTexture	FILE=Textures\W_CardDisruptor.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

var bool bUsedSomeAmmo;

/*****************************************************************************
  STATE:        Fire
  DESCRIPTION:
  REVISIONS:    00-06-29 Simon  -started-
*****************************************************************************/
function Fire(float Value)
{
	if(AmmoType.AmmoAmount <= 0)
	{
		PlayNoAmmoSound();
		return;
	}

    if(owner.IsA('CTV_Player') && CTV_Player(Level.Player).bWeaponObstructed)
        return;

    if(Level.Player.Health > 0)
    {
        if(AmmoType.AmmoAmount < 2)
            bUsedSomeAmmo = AmmoType.UseAmmo(AmmoType.AmmoAmount);
        else
            bUsedSomeAmmo = AmmoType.UseAmmo(2);

        if(bUsedSomeAmmo)
        {
//            bPlayerLetgo = FALSE;
        	RecordFireTime();
	        RecoilAmount=7;
        	Recoil();
            GotoState('PlayerFirePrimaryState');
        }
    }
}

/*****************************************************************************
  STATE:        AltFire
  DESCRIPTION:
  REVISIONS:    00-06-29 Simon  -started-
*****************************************************************************/
function AltFire( float Value )
{
	if(AmmoType.AmmoAmount <= 0)
	{
		PlayNoAmmoSound();
		return;
	}

    GotoState('AltFiring');
}

/*****************************************************************************
  STATE:        AltFiring
  DESCRIPTION:
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
state AltFiring
{
	function Fire(float F)
	{
	}

	function AltFire(float F)
	{
	}

Begin:

	RecordFireTime();
	RecoilAmount=10;
	Recoil();
	RecoilAmount = Default.RecoilAmount;
    FireSecondary();
}

