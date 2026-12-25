//=============================================================================
// Ammo.
//=============================================================================
class Ammo extends Pickup
	abstract;

#exec Texture Import File=Textures\Ammo.pcx Name=S_Ammo Mips=Off Flags=2

var() travel int AmmoAmount;
var() travel int MaxAmmo;
var() class<ammo> ParentAmmo;    // Class of ammo to be represented in inventory
var() byte UsedInWeaponSlot[10];
var   ammo  PAmmo;


var()   localized string HaveMaxAmmo;		// ctv addition
var()   class<Weapon> ParentWeapon;    // need some access data

// Network replication
//
replication
{
	// Things the server should send to the client.
	reliable if( Role==ROLE_Authority && bNetOwner )
		AmmoAmount;
}

event float BotDesireability(Pawn Bot)
{
	local Ammo AlreadyHas;

	if ( ParentAmmo != None )
		AlreadyHas = Ammo(Bot.FindInventoryType(ParentAmmo));
	else
		AlreadyHas = Ammo(Bot.FindInventoryType(Class));
	if ( AlreadyHas == None )
		return (0.35 * MaxDesireability);
	if ( AlreadyHas.AmmoAmount == 0 )
		return MaxDesireability;
	if (AlreadyHas.AmmoAmount >= AlreadyHas.MaxAmmo) 
		return -1;

	return ( MaxDesireability * FMin(1, 0.15 * MaxAmmo/AlreadyHas.AmmoAmount) );
}

function bool CanPlayerHaveMe()
{
	// we need to find player's weapon or lack of and determine from there

	// NOTE: It can be confusing if you forget that this item is an item picked up
	//		  while HandlPickupQuery is the item in the player's inventory.
	// we search for the ammo class in the players inventory


	local float MaxAllow;
	local Inventory Inv;
	local ammo playerAmmo;
	local bool bHaveWeapon;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.Class == Class ) // does the player have this type of ammo already
			playerAmmo = Ammo( Inv );

		if( Weapon( Inv ) != None )
		if( Weapon( Inv ).AmmoType != None )	// batleth has no ammo for example
		if( Weapon( Inv ).AmmoType.Class == Class ) // do we already have the weapon
			bHaveWeapon = true;

		Inv = Inv.Inventory;
	}
			
	if( playerAmmo == None )
		return true;		// we don't have any so definitely let us pick it up

	MaxAllow = MaxAmmo;

	// if we don't have the weapon we only allow the max - the pickup when we get the ammo - no wastage
	if( ! bHaveWeapon )
	{
		if( ParentWeapon == None )
			log( "ParentWeapon is none!" );
		MaxAllow -= ParentWeapon.Default.PickUpAmmoCount;	 
	}

	if( playerAmmo.AmmoAmount >= MaxAllow )	// if we have excess, block it
	{
		if( Level.Player.myHud != None )						// ctv
			Level.Player.myHud.HudMessage( HaveMaxAmmo );		// ctv	
		return false;
	}
	
	return true; // ok, pick it up
}

function bool HandlePickupQuery( inventory Item )
{
	local float MaxAllow;
	local Inventory Inv;
	local bool bHaveWeapon;

	if ( (class == item.class) || 
		(ClassIsChildOf(item.class, class'Ammo') && (class == Ammo(item).parentammo)) ) 
	{
		// ctv -> added message to tell player you are carrying the max amount of this ammo
		
		// NOTE - if player doesn't have weapon we don't want to get more ammo than max - pickupammount
			//
		Inv = Level.Player.Inventory;

		while( Inv != None )
		{
			if( Weapon( Inv ) != None )
			{
				if( Weapon( Inv ).AmmoType != None )	// batleth has no ammo for example
				if( Weapon( Inv ).AmmoType.Class == Class ) // do we already have the weapon
					bHaveWeapon = true;
			}
					
			Inv = Inv.Inventory;
		}
			
		MaxAllow = MaxAmmo;

		if( ! bHaveWeapon )
		{
			if( ParentWeapon == None )
				log( "ParentWeapon is none!" );
			MaxAllow -= ParentWeapon.Default.PickUpAmmoCount;	 
		}

		if (AmmoAmount >= MaxAllow)
		{
			if( Level.Player.myHud != None )						// ctv
				Level.Player.myHud.HudMessage( HaveMaxAmmo );		// ctv	
			return true;
		}


		if (Level.Game.LocalLog != None)
			Level.Game.LocalLog.LogPickup(Item, Pawn(Owner));
		if (Level.Game.WorldLog != None)
			Level.Game.WorldLog.LogPickup(Item, Pawn(Owner));
// ctv		if (PickupMessageClass == None)
// ctv			Pawn(Owner).ClientMessage( Item.PickupMessage, 'Pickup' );
// ctv		else
// ctv			Pawn(Owner).ReceiveLocalizedMessage( Item.PickupMessageClass, 0, None, None, Self.Class );
		item.PlaySound( item.PickupSound );
		AddAmmo(Ammo(item).AmmoAmount);
		item.SetRespawn();

		if( Level.Player.myHud != None )					// ctv
			Level.Player.myHud.HudMessage( ItemName );		// ctv

		return true;				
	}
	if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}

// This function is called by an actor that wants to use ammo.  
// Return true if ammo exists 
//
function bool UseAmmo(int AmountNeeded)
{
	if (AmmoAmount < AmountNeeded) return False;   // Can't do it
	AmmoAmount -= AmountNeeded;
	return True;
}

// If we can, add ammo and return true.  
// We we are at max ammo, return false
//
function bool AddAmmo(int AmmoToAdd)
{
	If (AmmoAmount >= MaxAmmo) return false;
	AmmoAmount += AmmoToAdd;
	if (AmmoAmount > MaxAmmo) AmmoAmount = MaxAmmo;
	return true;
}

/*****************************************************************************
  FUNCTION:     GetReportText				CTV ADDITION
*****************************************************************************/
function String GetReportText()
{
	return ItemName;
}

/*****************************************************************************
  FUNCTION:     GetTricorderText			CTV ADDITION
*****************************************************************************/
function String GetTricorderText( int Line )
{
	local String Str;

	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			Str = TricorderBig2 $ " ";		// ex: Supply: 50
			Str = Str $ AmmoAmount;
			return Str;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}


function inventory SpawnCopy( Pawn Other )
{
	local Inventory Copy;

	if ( parentammo != None )
	{
		Copy = spawn(parentammo,Other);
		Copy.Tag           = Tag;
		Copy.Event         = Event;
		Copy.Instigator    = Other;
		Ammo(Copy).AmmoAmount = AmmoAmount;
		Copy.BecomeItem();
		Other.AddInventory( Copy );
		Copy.GotoState('');
		if ( Level.Game.ShouldRespawn(self) )
			GotoState('Sleeping');
		else
			Destroy();
		return Copy;
	}
	Copy = Super.SpawnCopy(Other);
	Ammo(Copy).AmmoAmount = AmmoAmount; 
	return Copy;
}

defaultproperties
{
      AmmoAmount=0
      MaxAmmo=0
      ParentAmmo=None
      UsedInWeaponSlot(0)=0
      UsedInWeaponSlot(1)=0
      UsedInWeaponSlot(2)=0
      UsedInWeaponSlot(3)=0
      UsedInWeaponSlot(4)=0
      UsedInWeaponSlot(5)=0
      UsedInWeaponSlot(6)=0
      UsedInWeaponSlot(7)=0
      UsedInWeaponSlot(8)=0
      UsedInWeaponSlot(9)=0
      PAmmo=None
      PickupMessage="You picked up some ammo."
      RespawnTime=30.000000
      MaxDesireability=0.200000
      Texture=Texture'Engine.S_Ammo'
      bCollideActors=False
}
