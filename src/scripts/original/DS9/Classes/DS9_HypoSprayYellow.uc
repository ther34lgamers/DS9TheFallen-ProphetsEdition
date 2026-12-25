//=============================================================================
// DS9_HypoSprayYellow.
//=============================================================================
class DS9_HypoSprayYellow expands PickUp;

#exec MESH C3DIMPORT MESH=DS9_HypoSprayYellow C3DFILE=MODELS\HypoSprayYellow.c3d
#exec TEXTURE IMPORT NAME=I_HypoSprayYellow FILE=TEXTURES\I_HypoSprayYellow.flc GROUP="Icons" MIPS=OFF

var(DS9_HypoSprayYellow) int MaxAmmount;
var(DS9_HypoSprayYellow) localized String CurePoisonMessage;
var(DS9_HypoSprayYellow) localized String HealMessage;
var(DS9_HypoSprayYellow) localized String HealMaxMessage;
var(DS9_HypoSprayYellow) localized String NotPoisonedMessage;
var(DS9_HypoSprayYellow)  localized String HaveMaxMessage;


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
	local DS9_HypoSprayYellow playerSpray;

	Inv = Level.Player.Inventory;
	
	while( Inv != None )
	{
		if( DS9_HypoSprayYellow ( Inv ) != None )
		{
			playerSpray = DS9_HypoSprayYellow ( Inv );
			break;
		}
		Inv = Inv.Inventory;
	}

	if( playerSpray == None )
		return true;

	if( playerSpray.NumCopies >= MaxAmmount - 1 )
		return false;

	return true;
}

auto state Pickup
{
	function Touch( actor Other )
	{
		local Inventory Inv;
		local DS9_HypoSprayYellow playerSpray;
		
		if( Other == Level.Player && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;
	
			while( Inv != None )
			{
				if( DS9_HypoSprayYellow ( Inv ) != None )
				{
					playerSpray = DS9_HypoSprayYellow ( Inv );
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
	if( Level.Player.bPoisoned )
	{
		HudMessage( CurePoisonMessage );

		Level.Player.bPoisoned = false;

		--NumCopies;
		if( NumCopies < 0 )
			Destroy();
	}
	else
		HudMessage( NotPoisonedMessage );
}

