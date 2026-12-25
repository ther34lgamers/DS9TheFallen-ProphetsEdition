/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         InventoryTrigger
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

class InventoryTrigger expands Triggers;

var() class<actor> Item[8];  // Valid Actor Types
var() bool bKillItem;		// kill item when used
var() bool bUseOnce;		// does it only work once
/*****************************************************************************
  FUNCTION:     ProcessItemActivation
  DESCRIPTION:
  REVISIONS:    99-12-14 Michel  -started-
*****************************************************************************/
function bool ProcessItemActivation( Inventory theItem )
{
	local Actor A;
	local int i;

	for( i=0; i<8; ++i )
	{
		if( ClassIsChildOf( theItem.Class, Item[i] ) )
		{
			if( Event != '' )
			{
				foreach AllActors( class 'Actor', A, Event )
					A.Trigger( theItem, Level.Player );	
				foreach GhostActors( class 'Actor', A, Event )
					A.Trigger( theItem, Level.Player );	
				
				if( bKillItem )
					theItem.Destroy();

				if( bUseOnce )
					Destroy();

				return true; // don't process event twice
			}
		}
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-14 Michel  -started-
*****************************************************************************/
