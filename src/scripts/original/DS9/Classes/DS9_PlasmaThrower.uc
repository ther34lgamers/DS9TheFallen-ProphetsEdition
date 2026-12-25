/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaThrower
*
*  Author        Michel de Messieres
*
*  Date          99-12-24
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/
class DS9_PlasmaThrower expands DS9_Weapon;

var( DS9_PlasmaThrower ) float	AmmoUseRate;			// how much ammo is used per second by the alt fire
var( DS9_PlasmaThrower ) float	FireBallMaxAmmo;		// max ammo used by a fireball
// art
#exec MESH C3DIMPORT MESH=DS9_PlasmaThrower C3DFILE=MODELS\DS9_PlasmaThrower.c3d
#exec TEXTURE IMPORT NAME=DS9_PlasmaThrowerHudTexture FILE=Textures\W_GriPlasma.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

#exec MESHMAP NEW MESHMAP=DS9_PlasmaThrower MESH=DS9_PlasmaThrower
#exec OBJ LOAD FILE=textures\DS9_GriPThrower.utx PACKAGE=DS9
#exec MESHMAP SETTEXTURE MESHMAP=DS9_PlasmaThrower NUM=1 TEXTURE=Gri_PlasmaB

// sound
#exec AUDIO IMPORT FILE=Sounds\plsma_lp_1.wav		NAME=DS9_PlasmaThrower_Loop	GROUP="DS9_PlasmaThrower"

#exec AUDIO IMPORT FILE=Sounds\plsma_throw_1.wav	NAME=DS9_PlasmaThrower_A	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_2.wav	NAME=DS9_PlasmaThrower_B	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_3.wav	NAME=DS9_PlasmaThrower_C	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_4.wav	NAME=DS9_PlasmaThrower_D	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_5.wav	NAME=DS9_PlasmaThrower_E	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_on.wav	NAME=DS9_PlasmaThrower_On	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_off.wav	NAME=DS9_PlasmaThrower_Off	GROUP="DS9_PlasmaThrower"



var sound Loop;
var sound Overlay[5];	// played with directional changes
var sound PlasmaOn;
var sound PlasmaOff;
var float PowerUp;
var float RefireBallWait;

// variables
var DS9_PlasmaThrower_Steam steam;
var float			AmmoUsed;			// since ammo is an int, we save smaller changes as a float until they build up to 1

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float DeltaTime )
{
	Super.Tick( deltaTime );

	RefireBallWait -= deltaTime;


	if( Level.player.Weapon == self )
		AmbientSound = sound'Engine.CTVE_PlayerPawn_UnderWater';
	else
		AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     Fire
*****************************************************************************/
function Fire( float Value )
{
	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

	if( AmmoCount() > 0 && IsInState( 'idle' ) )
		GotoState( 'NormalFire' );
}

/*****************************************************************************
  FUNCTION:     bNormalFiring
  DECRIPTION:   Is the weapon currently being normal fired
*****************************************************************************/
function bool bNormalFiring()
{	
	if( bHidden || Level.Player.Health <= 0 || Level.Player.bFire == 0 || Level.Player.Weapon != self || AmmoType.AmmoAmount <= 0 )
		return false;
	return true;
}

/*****************************************************************************
  FUNCTION:     bAltFiring
  DECRIPTION:   Is the weapon currently being alt fired
*****************************************************************************/
function bool bAltFiring()
{	
	if( bHidden || Level.Player.Health <= 0 || Level.Player.bAltFire == 0 || Level.Player.Weapon != self || AmmoType.AmmoAmount <= 0 )
		return false;
	return true;
}

/*****************************************************************************
  FUNCTION:     AltFire
*****************************************************************************/
function AltFire( float Value )
{
	if( AmmoType.AmmoAmount <= 20 )
	{
		PlayNoAmmoSound();
		return;
	}

	if( ! AmmoType.UseAmmo( 20 ) )
		return;

	if( RefireBallWait > 0 )
		return;

	RefireBallWait = 0.5;

	Recoil();

	Spawn( class'DS9_PlasmaStreamProjectile', self, , WeaponTipLocation, Rotation );

	PlaySound( PlasmaOn, SLOT_NONE, 1.0, false, ,1.0  ); 
}

/*****************************************************************************
  FUNCTION:     DepleteAmmo
  DECRIPTION:   Reduce the ammo amount
*****************************************************************************/
function DepleteAmmo( float DeltaTime )
{	
    AmmoUsed += AmmoUseRate * DeltaTime;
	if(AmmoUsed >= 1.0)
    {
		AmmoType.UseAmmo( AmmoUsed );
        AmmoUsed -= int( AmmoUsed );
    }
}

/*****************************************************************************
  FUNCTION:     NormalFire
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
state NormalFire
{
	function Tick( float deltaTime )
	{
		RecordFireTime();

		Global.Tick( deltaTime );

		if( Owner == Level.Player )
		{
			Owner.Velocity -= Vector( Rotation ) * 500 * DeltaTime;
			Owner.Velocity.Z += FRand() * 10;
		}

		DepleteAmmo( DeltaTime );

		if( bNormalFiring() == False )
			GotoState( 'Idle' );
	}

	function BeginState()
	{
		SpawnSteam();
	}

	function EndState()
	{
		KillSteam();
		Level.Player.bFire = 0;
	}

	event bool PutDown()
	{
    	GoToState( 'Idle' );
		return true;
	}
	event bool HolsterWeapon()
	{
    	GoToState( 'Idle' );
		return true;
	}
}


/*****************************************************************************
  FUNCTION:     SpawnSteam
*****************************************************************************/
function SpawnSteam()
{
	if( steam != None )
		return;
	steam = Spawn( class'DS9_PlasmaThrower_Steam', self );
}

/*****************************************************************************
  FUNCTION:     KillSteam
*****************************************************************************/
function KillSteam()
{
	if( steam == None )
		return;
	steam.Kill();
	steam = None;
}

/*****************************************************************************
  FUNCTION:     AltFiring
*****************************************************************************/
state AltFiring
{
}

/*****************************************************************************
  FUNCTION:     ProjectileFire
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    return None;
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	KillSteam();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
