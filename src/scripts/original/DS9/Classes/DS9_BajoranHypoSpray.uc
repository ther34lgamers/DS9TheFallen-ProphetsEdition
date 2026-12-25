//=============================================================================
// DS9_BajoranHypoSpray.
//=============================================================================
class DS9_BajoranHypoSpray expands PickUp;

// fix me - using jem hadar code for now
#exec MESH C3DIMPORT MESH=DS9_BajoranHypoSpray C3DFILE=MODELS\DS9_BajoranHypoSpray.c3d
#exec TEXTURE IMPORT NAME=I_DS9_BajoranHypoSpray FILE=TEXTURES\I_BajHypoSpray.flc GROUP="Icons" MIPS=OFF

var() int MaxAmmount;
var() localized String HealMessage;
var() localized String HealMaxMessage;
var() localized String HaveMaxMessage;
var() localized string CurePoisonMessage;

function HudReport()
{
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
	local DS9_BajoranHypoSpray playerSpray;

	Inv = Level.Player.Inventory;
	
	while( Inv != None )
	{
		if( DS9_BajoranHypoSpray ( Inv ) != None )
		{
			playerSpray = DS9_BajoranHypoSpray ( Inv );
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
		local DS9_BajoranHypoSpray playerSpray;
		
		if( Other == Level.Player && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;
	
			while( Inv != None )
			{
				if( DS9_BajoranHypoSpray ( Inv ) != None )
				{
					playerSpray = DS9_BajoranHypoSpray ( Inv );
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

		//		if( Level.Player.myHud != None )
		//			Level.Player.myHud.HudEvent( 50 ); // make sure the inventory shows

				Destroy();
			}
		}
		else
			Super.Touch( Other );
	}
}

function Activate()
{
	if( Level.Player.Health < Level.Player.Default.Health )
	{
		Level.Player.Health += Level.Player.Default.Health / 2;

		if( Level.Player.Health > Level.Player.Default.Health )
			Level.Player.Health = Level.Player.Default.Health;

		if( Level.Player.bPoisoned )
		{
			Level.Player.bPoisoned = false;
			HudMessage( CurePoisonMessage );
		}
		else if( Level.Player.Health < Level.Player.Default.Health )
			HudMessage( HealMessage );
		else
			HudMessage( HealMaxMessage );

		--NumCopies;
		if( NumCopies < 0 )
			Destroy();
	}
}

