//=============================================================================
// DS9_HypoSprayRed.
//=============================================================================
class DS9_HypoSprayRed expands PickUp;

#exec MESH C3DIMPORT MESH=DS9_HypoSprayRed C3DFILE=MODELS\HypoSprayRed.c3d
#exec TEXTURE IMPORT NAME=I_HypoSprayRed FILE=TEXTURES\I_HypoSprayRed.flc GROUP="Icons" MIPS=OFF

var( DS9_HypoSprayRed ) int MaxAmmount;
var( DS9_HypoSprayRed ) localized String HealMessage;
var( DS9_HypoSprayRed ) localized String HealMaxMessage;
var( DS9_HypoSprayRed)  localized String HaveMaxMessage;

function HudReport()
{
	if( Owner == None || Owner.IsA( 'DS9_MedKit' ) == false )
		HudMessage( ItemName );
}

function String GetReportText()
{	
	return ItemName;
}

function bool CanPlayerHaveMe()
{
	// if we have max - we have to cancel
	local inventory Inv;
	local DS9_HypoSprayRed playerSpray;

	Inv = Level.Player.Inventory;
	
	while( Inv != None )
	{
		if( DS9_HypoSprayRed ( Inv ) != None )
		{
			playerSpray = DS9_HypoSprayRed ( Inv );
			break;
		}
		Inv = Inv.Inventory;
	}

	if( playerSpray == None )
		return true;

	if( playerSpray.NumCopies >= MaxAmmount - 1 )
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudMessage( HaveMaxMessage );
		return false;
	}

	return true;
}

auto state Pickup
{
	function Touch( actor Other )
	{
		local Inventory Inv;
		local DS9_HypoSprayRed playerSpray;
		
		if( Other == Level.Player && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;
	
			while( Inv != None )
			{
				if( DS9_HypoSprayRed ( Inv ) != None )
				{
					playerSpray = DS9_HypoSprayRed ( Inv );
					break;
				}
				Inv = Inv.Inventory;
			}
			
			if( playerSpray == None )
				Super.Touch( Other );
			else if( playerSpray.NumCopies < MaxAmmount-1 )
			{
				++playerSpray.NumCopies;
				HudReport();

	//			if( Level.Player.myHud != None )
	//				Level.Player.myHud.HudEvent( 50 ); // make sure the inventory shows
				Destroy();
			}
		}
		else
			Super.Touch( Other );
	}
}

function Activate()
{
	// heals 50% max
	if( Level.Player.Health < Level.Player.Default.Health )
	{
		Level.Player.Health += Level.Player.Default.Health / 2;

		if( Level.Player.Health > Level.Player.Default.Health )
			Level.Player.Health = Level.Player.Default.Health;

		if( Level.Player.Health < Level.Player.Default.Health || Level.Player.bPoisoned )
			HudMessage( HealMessage );
		else
			HudMessage( HealMaxMessage );

		--NumCopies;
		if( NumCopies < 0 )
			Destroy();
	}
}

