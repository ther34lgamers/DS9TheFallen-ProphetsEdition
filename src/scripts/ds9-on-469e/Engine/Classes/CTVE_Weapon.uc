/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Weapon
*
*  Author        GAry Priest
*
*  Date          00-02-05
*
*  Portability   Platform dependent (unreal)
*
*  Description   Wrapper to Unreal's weapon class
*
*********************************************************************************/
class CTVE_Weapon expands Weapon
	abstract;

var(IKSetup) bool    bUseIK;
var(IKSetup) bool    bSingleHanded;
var(IKSetup) vector	 IK_UpperArmOffset;
var(IKSetup) vector  IK_LowerArmOffset;
var(IKSetup) float   IK_UpperArmRot;
var(IKSetup) float   IK_LowerArmRot;
var(IKSetup) float   IK_PivotRatio;
var(IKSetup) Rotator IK_PreRotate;
var(IKSetup) float	 IK_LeftHandRelease;
var(IKSetup) float	 IK_BackTwistScalar;

var  rotator WeaponTipRotation;                                 // orientation of the gun
var  vector  WeaponTipLocation;                                 // where the tip of the gun is currently at

var int LastCheckForMinimum; // used to determine if we need more for beam down

function GetWeaponTipData( float ProjectileSpeed, out vector TipLocation, out rotator TipRotation );
function int GetModulationFrequency();

//====================================
function Fire( float Value )
//====================================
{
	if (AmmoType.UseAmmo(1))
		GotoState('NormalFire');
}

//====================================
function AltFire( float Value )
//====================================
{
	if (AmmoType.UseAmmo(1))
		GotoState('AltFiring');
}

//====================================
function bool PutDown()
//====================================
{
//	log(self $"@@@@@@@@@@@@ Put Down");
	Level.Player.bForceFirstPerson = False; // default all weapons to 3rd person - michel
	bChangeWeapon = true;
	return true;
}

//====================================
state NormalFire
//====================================
{
Begin:
}

//====================================
state AltFiring
//====================================
{
Begin:
}

//====================================
state Idle
//====================================
{
	function bool PutDown()
	{
//		log(self $"@@@@@@@@@@@@ Idle - Put Down");
		Global.PutDown();
		GotoState('WeaponDown');
		return True;
	}

Begin:
// comment this back in to have switching of weapons at 0 ammo - michel
//	if ( (AmmoType != None) && (AmmoType.AmmoAmount<=0) )
//		Pawn(Owner).SwitchToBestWeapon();  //Goto Weapon that has Ammo

//	log(self $"@@@@@@@@@@@@ Idle - Begin");
	// Keep firing is player still pressing fire?
	if ( Pawn(Owner).bFire!=0 )
		Fire(0.0);
	else if ( Pawn(Owner).bAltFire!=0 )
		AltFire(0.0);
	else if ( bChangeWeapon )
		GotoState('WeaponDown');
}

// New weapon is tweening up
//====================================
state WeaponUp
//====================================
{
ignores Fire, AltFire;

	function Tick( float DeltaTime )
	{
//		log(self $"@@@@@@@@@@@@ WeaponUp - Tick");
		// Player tells us when he's done tweening
		if ( CTVE_PlayerPawn(Owner) == None || CTVE_PlayerPawn(Owner).Weapon != self )
			GotoState('Idle2');
		if ( CTVE_PlayerPawn(Owner).CanChangeWeapon( true ) )
		{
			bChangeWeapon = false;
			GotoState('Idle');
		}
	}

	function bool PutDown()
	{
//		log(self $"@@@@@@@@@@@@ WeaponUp - Put Down");
		Global.PutDown();
		GotoState('WeaponDown');
		return True;
	}
}

// Old weapon is tweening down
//====================================
State WeaponDown
//====================================
{
ignores Fire, AltFire;

	function Tick( float DeltaTime )
	{
//		log(self $"@@@@@@@@@@@@ WeaponDown - Tick");
		// Player tells us when he's done tweening
		if ( CTVE_PlayerPawn(Owner) == None || CTVE_PlayerPawn(Owner).Weapon != self || CTVE_PlayerPawn(Owner).CanChangeWeapon( false ) )
		{
			bChangeWeapon = false;
			if ( CTVE_PlayerPawn(Owner).Weapon == self )
				CTVE_PlayerPawn(Owner).ChangedWeapon();
			GotoState('Idle2');
		}
	}

	function bool PutDown()
	{
//		log(self $"@@@@@@@@@@@@ WeaponDown - Put Down");
		return Global.PutDown();
	}
}

//====================================
function BringUp()
//====================================
{
//	log(self $"@@@@@@@@@@@@ Bring Up");
//	GotoState('Idle');
	GotoState('WeaponUp');
}

function Finish();

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/

defaultproperties
{
      bUseIK=True
      IK_UpperArmOffset=(X=-6.000000,Y=6.000000,Z=-20.000000)
      IK_LowerArmOffset=(X=15.000000,Y=2.000000,Z=12.000000)
      IK_UpperArmRot=140.000000
      IK_LowerArmRot=-20.000000
      IK_PivotRatio=1.000000
      IK_LeftHandRelease=180.000000
      bProjectsShadows=True
}
