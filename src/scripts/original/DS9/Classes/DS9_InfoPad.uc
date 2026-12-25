//=============================================================================
// DS9_InfoPad - Michel
//
//=============================================================================
class DS9_InfoPad expands PickUp
	abstract;

var(FileInfo) String DocumentInfo;			// where we get our document from

function Activate()
{
	if( Level.Player.myHud != None )
		DS9_Hud( Level.Player.myHud ).ActivateInfoPad( self );
}

function bool HandlePickupQuery( inventory Item )
{
	// we intentionally cut out all the blocking here for multiple copies

	if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}

