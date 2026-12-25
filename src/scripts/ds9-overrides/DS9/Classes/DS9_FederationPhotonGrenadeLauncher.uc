/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeLauncher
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
class DS9_FederationPhotonGrenadeLauncher expands DS9_Weapon;

#exec MESH C3DIMPORT MESH=DS9_FederationPhotonGrenadeLauncher C3DFILE=MODELS\DS9_GrenadeLauncher.c3d
#exec TEXTURE IMPORT NAME=DS9_GrenadeLauncherHudTexture FILE=Textures\W_FedGrenadeLauncher.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

var int		NumLoaded;				// how many extras have we popped in
var int		NumInCartridge;			// number of grenades currently in the launcher
var float	LaunchWeight;			// a weighting factor to estimate number of grenades on screen

#exec AUDIO IMPORT FILE=Sounds\FPDG_launch.wav	NAME=DS9_FederationPhotonGrenadeLauncher_FireSound		GROUP="DS9_FederationPhotonGrenadeLauncher"
#exec AUDIO IMPORT FILE=Sounds\FPDG_reload.wav	NAME=DS9_FederationPhotonGrenadeLauncher_ReloadSound	GROUP="DS9_FederationPhotonGrenadeLauncher"
var sound FireSound, ReloadSound;

/*****************************************************************************
  FUNCTION:     HandlePickupQuery
*****************************************************************************/
function bool HandlePickupQuery( inventory Item )
{
	if( DS9_FederationPhotonGrenadeAmmo ( Item ) != None )
		PlayLoadAnim();	// reload the weapon

	return Super.HandlePickupQuery( Item );
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	if( Level.Player.Weapon != self )
		return;

	LaunchWeight -= deltaTime;
	if( LaunchWeight < 0 ) 
		LaunchWeight = 0;

	if( AmmoType.AmmoAmount > 0 && NumLoaded <= 0 )
		PlayLoadAnim();
}

/*****************************************************************************
  FUNCTION:     Fire
*****************************************************************************/
function Fire( float Value )
{
	GotoState( 'NormalFire' );
}

/*****************************************************************************
  FUNCTION:     NormalFire
*****************************************************************************/
state NormalFire
{
	function AltFire( float Value )
	{}

	function Fire( float Value )
	{}

	begin:
		if( NumLoaded <= 0 )	
			Goto( 'loadCanister' );		// don't have any - try to load some	

		LaunchGrenade();				// take 1 from NumLoaded

		if( NumLoaded > 0 )				// are we rapid fire
		{
			Sleep( 0.2 );				// brief delay between rapid fires

			if( Level.Player.bFire == 0 )
				Goto( 'done' );
			else
				Goto( 'begin' );
		}
		else if( NumInCartridge > 0 )	// can we load another
		{
			++NumLoaded;			// load it
			--NumInCartridge;		// gone from cartidge
			PlayRecoilAnim();		// recoils from shot
			Goto( 'done' );			// now we can exit
		}
		else						// time to reload a canister
		{
			Goto( 'loadCanister' );
		}

	loadCanister:
		Sleep( 0.6 );	// or it interferes with last sounds
		if( AmmoType.AmmoAmount <= 0 )	// out of ammo?
			Goto( 'done' );				// no more ammo to play with
		else							// load some more ammo
		{
		//	PlayLoadAnim(); // actually the tick will handle this for us
		//	FinishAnim();
		}

		Goto( 'done' );

	done:
		Sleep( 0.2 );
		FinishAnim();
		GotoState( 'Idle' );
}

/*****************************************************************************
  FUNCTION:     LaunchGrenade
*****************************************************************************/
function LaunchGrenade()
{
	local vector  v;
	local rotator r;
	local DS9_FederationPhotonGrenade grenade;

	if( ! AmmoType.UseAmmo( 1 ) )
		return;

	Recoil();

	PlaySound( FireSound, SLOT_Talk, 500, false, 2048 );

	C3DGetAttachPtCoords( 'FirePoint', v, r );

	grenade = Spawn(class'DS9_FederationPhotonGrenade', Self,, v, Rotation );


	LaunchWeight += 1.0;

	--NumLoaded;		// the grenade we are firing

	if( grenade != None )
	{
		grenade.NumParticles = int( 5 - LaunchWeight ) * 5;	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
		if( grenade.NumParticles < 2 )
			grenade.NumParticles = 2;
	}
	else
		Spawn(class'DS9_FederationPhotonGrenadeExplosion', Self,, v );	// we shot straight into something

	Spawn(class'DS9_FederationPhotonGrenadeCanister', Self,, Location + VRand() * 8, Rotation );
}

/*****************************************************************************
  FUNCTION:     AltFire
*****************************************************************************/
function AltFire( float Value )
{
	GotoState( 'AltFiring' );
}

/*****************************************************************************
  FUNCTION:     AltFiring
*****************************************************************************/
state AltFiring
{
	function AltFire( float Value )
	{}

	function Fire( float Value )
	{}

	begin:
		if( NumInCartridge > 0 )
			PlayLoadAnim();

		FinishAnim();	
		GotoState( 'Idle' );
}

/*****************************************************************************
  FUNCTION:     PlayLoadAnim
*****************************************************************************/
function PlayLoadAnim()
{
	if( NumInCartridge <= 0 )
	{
		NumInCartridge = AmmoType.AmmoAmount;
		if( NumInCartridge > 6 )
			NumInCartridge = 6;

		if( NumInCartridge <= 0 )
			return;
	}

	++NumLoaded;
	--NumInCartridge;

	PlaySound( ReloadSound, SLOT_Talk, 0.5, false, 512 );

	switch( NumInCartridge )
	{
		case 0:
			PlayAnim( 'Rotation5' );
			break;
		case 1:
			PlayAnim( 'Rotation4' );
			break;
		case 2:
			PlayAnim( 'Rotation3' );
			break;
		case 3:
			PlayAnim( 'Rotation2' );
			break;
		case 4:
			PlayAnim( 'Rotation1' );
			break;
		case 5:
			PlayAnim( 'Load' );
			break;
		default:
			PlayAnim( 'Load' );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     PlayRecoilAnim
*****************************************************************************/
function PlayRecoilAnim()
{
// CURRENTLY USING LOAD ANIMS SINCE RECOILS SEEMS TO BE BUGGY AND SNAP TO FINAL FRAME
	switch( NumInCartridge )
	{
		case 0:
			PlayAnim( 'Rotation5' );
			break;
		case 1:
			PlayAnim( 'Rotation4' );
			break;
		case 2:
			PlayAnim( 'Rotation3' );
			break;
		case 3:
			PlayAnim( 'Rotation2' );
			break;
		case 4:
			PlayAnim( 'Rotation1' );
			break;
		case 5:
			PlayAnim( 'Load' );
			break;
	}

	return;

	switch( NumInCartridge )
	{
		case 0:
			PlayAnim( 'Recoil6' );
			break;
		case 1:
			PlayAnim( 'Recoil5' );
			break;
		case 2:
			PlayAnim( 'Recoil4' );
			break;
		case 3:
			PlayAnim( 'Recoil3' );
			break;
		case 4:
			PlayAnim( 'Recoil2' );
			break;
		case 5:
			PlayAnim( 'Recoil1' );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     ProjectileFire
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    return None;
}

/*****************************************************************************
  STATE:        RestoreMultiTexture
*****************************************************************************/
function RestoreMultiTexture()
{
	bMultiTextureOn = true;
	bMultiTextureEnvMap = true;
	MultiTextureTwoStyle = STY_Modulated;
}

/*****************************************************************************
  STATE:        defaultproperties
*****************************************************************************/
