//=============================================================================
// DS9_GivePlayerItem.
//
// Michel de Messieres
//=============================================================================
class DS9_GivePlayerItem expands Effects;

var() class<Inventory> item;
var() bool bActivateImmediately;
var() bool bDoHudMessage;
var() bool bRemoveItem;

event Trigger( actor Other, pawn EventInstigator )
{
	local Inventory theItem;

	// check if we already have it
	theItem = Level.Player.Inventory;

	while( theItem != None )
	{
		if( theItem.Class == item )
			return; // no need

		theItem = theItem.Inventory;
	}

	if( bRemoveItem )
	{
		theItem = Level.Player.Inventory;

		while( theItem != None )
		{
			if( theItem.Class == item )
			{
				if( theItem == Level.Player.Weapon )
					Level.Player.HolsterWeapon();
				theItem.LifeSpan = 0.5;
				return;
			}	

			theItem = theItem.Inventory;
		}
	}
	else
	{
		theItem = Spawn( item );
		theItem.SpawnCopy( Level.Player );

		if( Level.Player.myHud != None && bDoHudMessage )
		if( theItem.IsA( 'DS9_BombsForWorf' ) == false ) // this always starts in the inventory
			Level.Player.myHud.HudMessage( theItem.TricorderName );

		if( bActivateImmediately )
		{
			if( theItem.IsA( 'DS9_Tricorder' ) )
			{
				Level.Player.Tricorder();
			}
			else
			{
				if( CTV_Weapon( theItem ) != None )
				if( DS9_Hud( Level.Player.myHud ) != None )
					DS9_Hud( Level.Player.myHud ).SwitchWeapon( CTV_Weapon( theItem ) );
			}
		}
	}
}

