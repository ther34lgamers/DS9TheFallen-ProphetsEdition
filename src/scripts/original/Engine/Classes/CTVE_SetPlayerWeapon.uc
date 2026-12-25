/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_SetPlayerWeapon
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Freeze an actor till untriggered (works on multiple actors)
*
*********************************************************************************/

class CTVE_SetPlayerWeapon expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() class<Weapon> NewPlayerWeapon;

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal

// Freeze some actors
//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local Inventory Inv;
	local Weapon FoundWeapon;
	local string	NewWeaponString;

	if ( bActive )
		return;
	bActive = true;

	if ( NewPlayerWeapon != None )
	{
		// Search for the weapon
		Inv = Level.Player.Inventory;
		while( Inv != None )
		{
			if ( Inv.Class == NewPlayerWeapon )
			{
				FoundWeapon = Weapon(Inv);
				break;
			}
			Inv = Inv.Inventory;
		}
		// If we did not find it, spawn one and give it to the player?
		if ( FoundWeapon == None )
		{
			FoundWeapon = Spawn( NewPlayerWeapon );
			if ( FoundWeapon != None )
				FoundWeapon.SpawnCopy(Level.Player);
		}
		// If we have a valid weapon, set it
		if ( FoundWeapon != None && Level.Player.Weapon != FoundWeapon )
			Level.Player.Weapon = FoundWeapon;
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

// Stop moving & animating actors and trigger next commander
//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive=false;
}

//-----------------------------------
