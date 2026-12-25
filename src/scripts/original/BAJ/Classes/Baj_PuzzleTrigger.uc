/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_PuzzleTrigger
*
*********************************************************************************/
class Baj_PuzzleTrigger expands CTVE_PlayerActivate;

var bool bWorking;
var bool bEnabled;

//--------------------------------
function Touch( actor Other )
//--------------------------------
{
	if( bWorking && bEnabled )
		Super.Touch( Other );
}

//--------------------------------
function Trigger( actor Other, pawn EventInstigator )
//--------------------------------
{
	if( bWorking && bEnabled )
		Super.Trigger( Other, EventInstigator );
}

//--------------------------------
function BeginEvent()
//--------------------------------
{
	local actor A;

	// Success!!!
	if ( bUsesInventoryItem )
	{
		if ( UseItem == None || !CanActivateItem() )
		{
			EndEvent();
			return;
		}
		ProcessItemActivate();
	}
	else
	{
		// pass self for puzzle
		if( Event != '' )
		{
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( self, None );
			foreach GhostActors( class 'Actor', A, Event )
				A.Trigger( self, None );
		}
	}
	PlayActivateSound();

	// Destroy if trigger once only
	if ( bTriggerOnceOnly )
		Destroy();
	else
		bWaiting = false;
}

