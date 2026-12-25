/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Inventory 
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description  
*
*********************************************************************************/

// DS9-on-469e: declared native because the compiler wants the superclass of a native class (Pickup) to be native;
// there is no C++ class, the layout library binds it as a script class.
class CTVE_Inventory expands Inventory native
	abstract;

var bool bDisplaySupplyInHud;
var int LastCheckForMinimum; // used to determine if we need more

/*****************************************************************************
  FUNCTION:     GiveTo( 
*****************************************************************************/
function GiveTo( pawn Other )
{
	Instigator = Other;
	BecomeItem();
	Other.AddInventory( Self );

	if( Other == Level.Player )
		HudReport();

	GotoState('Idle2');
}

/*****************************************************************************
  FUNCTION:     ProcessItemSelect( 
*****************************************************************************/
function bool ProcessItemSelect( Inventory theItem )
{
	return false; 
}

/*****************************************************************************
  FUNCTION:     CheckInventoryTriggers()
*****************************************************************************/
function bool CheckInventoryTriggers()
{
	local InventoryTrigger A;

	ForEach Level.Player.TouchingActors( class'InventoryTrigger', A )
	{
		if( A.ProcessItemActivation( self ) )
			return true;
	}

	if( ProcessItemSelect( self ) )	// move this up to block inventory trigger but I don't think we ever want to
		return false;

	return false;
}

// Michel
function bool ItemReady()
{
	// used by DLG Engine
	return false; // default
}


/*****************************************************************************
  FUNCTION:     Activate
  DESCRIPTION:	Override to check the InventoryTriggers
  REVISIONS:    99-12-14 Michel  -started-
*****************************************************************************/
function Activate()
{
	if( bActivatable )
	{
		if (Level.Game.LocalLog != None)
			Level.Game.LocalLog.LogItemActivate(Self, Pawn(Owner));
		if (Level.Game.WorldLog != None)
			Level.Game.WorldLog.LogItemActivate(Self, Pawn(Owner));

//		if ( M_Activated != "" )
//		Pawn(Owner).ClientMessage(ItemName$M_Activated);
			
		GoToState('Activated');
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-14 Michel  -started-
*****************************************************************************/

defaultproperties
{
      bProjectsShadows=True
}
