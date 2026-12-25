//=============================================================================
// InventorySpot.
//=============================================================================
class InventorySpot extends NavigationPoint
	native;

var Inventory markedItem;

defaultproperties
{
      markedItem=None
      bEndPointOnly=True
      bHiddenEd=True
      bCollideWhenPlacing=False
      CollisionHeight=40.000000
}
