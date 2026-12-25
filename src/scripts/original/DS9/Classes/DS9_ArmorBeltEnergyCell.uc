/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ArmorBeltEnergyCell
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
* 
*********************************************************************************/

class DS9_ArmorBeltEnergyCell expands Pickup;

#exec MESH C3DIMPORT MESH=DS9_ArmorBeltEnergyCell C3DFILE=MODELS\ShieldBeltCell.c3d

var localized string AlreadyFull;
var localized string NoBelt;

function bool CanPlayerHaveMe()
{
	// if we don't have armor belt energy cell, we can't have it
	local inventory Inv;
	local bool bHasBelt;

	Inv = Level.Player.Inventory;
	
	while( Inv != None )
	{
		if( Inv.IsA( 'DS9_ArmorBelt' ) )
		{
			bHasBelt = true;

			if( DS9_ArmorBelt( Inv ).Charge >= DS9_ArmorBelt( Inv ).Default.Charge )
			{
				DoReport( AlreadyFull );
				return false;	// already have enough
			}

			break;
		}

		Inv = Inv.Inventory;
	}

	if( bHasBelt == false )
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudMessage( NoBelt );
		return false;
	}



	return true;
}

auto state Pickup
{
	function Touch( actor Other )
	{
		local Inventory theBelt;
		local Inventory Inv;

		if ( Level.Player == Other && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;

			while( Inv != None )
			{
				if( Inv.IsA( 'DS9_ArmorBelt' ) )
				{
					theBelt = Inv;
					break;				
				}
				Inv = Inv.Inventory;
			}

			if( theBelt == None )
			{
				DoReport( NoBelt );
				return;	// don't have a belt to recharge so don't pick it up
			}

			if( theBelt.Charge >= theBelt.Default.Charge )
			{
				DoReport( AlreadyFull );
				return;	// already have enough
			}

			DoReport( TricorderName );

			theBelt.Charge = theBelt.Default.Charge;

			Destroy();
		}
	}
}

function DoReport( String theReport )
{
	if( level.Player.myHud == None )
		return;

	Level.Player.myHud.HudMessage( theReport );
}


