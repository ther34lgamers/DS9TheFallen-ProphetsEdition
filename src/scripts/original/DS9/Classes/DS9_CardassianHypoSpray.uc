//=============================================================================
// DS9_CardassianHypoSpray
//
// Michel de Messieres
//
//=============================================================================
class DS9_CardassianHypoSpray expands PickUp;

#exec MESH C3DIMPORT MESH=DS9_CardassianHypoSpray C3DFILE=MODELS\DS9_CardassianHypoSpray.c3d
#exec TEXTURE IMPORT NAME=I_CardassianHypoSpray FILE=TEXTURES\I_CardHypSpry.flc GROUP="Icons" MIPS=OFF

var( DS9_CardassianHypoSpray ) int MaxAmmount;
var( DS9_CardassianHypoSpray ) localized String HealMessage;
var( DS9_CardassianHypoSpray ) localized String HealMaxMessage;
var( DS9_CardassianHypoSpray ) localized String HaveMaxMessage;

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
	local DS9_CardassianHypoSpray playerSpray;

	Inv = Level.Player.Inventory;
	
	while( Inv != None )
	{
		if( DS9_CardassianHypoSpray ( Inv ) != None )
		{
			playerSpray = DS9_CardassianHypoSpray ( Inv );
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
		local DS9_CardassianHypoSpray playerSpray;
		
		if( Other == Level.Player && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;
	
			while( Inv != None )
			{
				if( DS9_CardassianHypoSpray ( Inv ) != None )
				{
					playerSpray = DS9_CardassianHypoSpray ( Inv );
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

