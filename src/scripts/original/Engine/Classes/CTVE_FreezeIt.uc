/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_FreezeIt
*
*  Author		Gary Priest
*
*  Date			00-04-30
*
*  Portability	Platform dependent (unreal)
*
*  Description	Freeze an actor till untriggered (works on multiple actors)
*
*********************************************************************************/

class CTVE_FreezeIt expands CTVE_Commander;

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//Internal

// Freeze some actors
//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( bActive )
		return;
	bActive = true;

	// If no event is set, but the caller is a commander, use this commanders event
	if ( Event == '' && Other.IsA('CTVE_Commander') )
		Event = Other.Event;

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
		{
			// Tell other commanders this actors now mine
			if ( A.MoveCommander != None )
				A.MoveCommander.UnTrigger( Self, None );
			// Tell this actor he's now under my control
			A.GotoState('Frozen');
			A.MoveCommander = self;
		}
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

// Stop moving & animating actors and trigger next commander
//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive=false;

	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			if ( A.MoveCommander == self )
			{
				A.MoveCommander = None;
				if ( A.AnimCommander == None )
				{
					if( A.PreferredExitFrozenState != '' )
						A.GotoState(A.PreferredExitFrozenState);
					else
						A.GotoState('Auto');
				}
			}
}

//-----------------------------------
