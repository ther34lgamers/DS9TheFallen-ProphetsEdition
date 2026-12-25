//=============================================================================
// DS9_JemHadarHypoSpray.
//=============================================================================
class DS9_JemHadarHypoSpray expands PickUp;

#exec MESH C3DIMPORT MESH=DS9_JemHadarHypoSpray C3DFILE=MODELS\JemHadarHypoSpray.c3d
#exec TEXTURE IMPORT NAME=I_JemHadarHypoSpray FILE=TEXTURES\I_JemHypoSpray.flc GROUP="Icons" MIPS=OFF

var( DS9_JemHadarHypoSpray ) int MaxAmmount;
var( DS9_JemHadarHypoSpray ) localized String HealMessage;
var( DS9_JemHadarHypoSpray ) localized String HealMaxMessage;
var( DS9_JemHadarHypoSpray ) localized String HaveMaxMessage;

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
	local DS9_JemHadarHypoSpray playerSpray;

	Inv = Level.Player.Inventory;
	
	while( Inv != None )
	{
		if( DS9_JemHadarHypoSpray ( Inv ) != None )
		{
			playerSpray = DS9_JemHadarHypoSpray ( Inv );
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
		local DS9_JemHadarHypoSpray playerSpray;
		
		if( Other == Level.Player && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;
	
			while( Inv != None )
			{
				if( DS9_JemHadarHypoSpray ( Inv ) != None )
				{
					playerSpray = DS9_JemHadarHypoSpray ( Inv );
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

		if( Level.Player.Health < Level.Player.Default.Health || Level.Player.bPoisoned )
			HudMessage( HealMessage );
		else
			HudMessage( HealMaxMessage );

		--NumCopies;
		if( NumCopies < 0 )
			Destroy();
	}
}

