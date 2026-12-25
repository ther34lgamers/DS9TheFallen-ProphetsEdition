/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardDevice_Trigger
*
*  Author        Michel de Messieres
*  
*********************************************************************************/

class DS9_SecurityCardDevice_Trigger expands Triggers;

enum ETriggerType
{
	TT_AlwaysTurnOn,
	TT_AlwaysTurnOff,
	TT_Toggle
};

var() ETriggerType triggerType;

function Trigger( actor Other, pawn EventInstigator )
{
	// we trigger the alarm box we are tagged to
	local DS9_SecurityCardDevice a;

	foreach AllActors( class'DS9_SecurityCardDevice', a, Event )
	{
		switch( triggerType )
		{
			case TT_AlwaysTurnOn:
				if( a.bActivated )
					return;
				a.TurnOn();
				break;
			case TT_AlwaysTurnOff:
				if( a.bActivated == false )
					return;
				a.TurnOff();			
				break;
			case TT_Toggle:
				if( a.bActivated )
					a.TurnOff();
				else
					a.TurnOn();
				break;
		}
	}
}
	
