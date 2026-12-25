/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_StrikeFighter_Trigger
*
*  Author        Michel de Messieres
*********************************************************************************/
class Baj_StrikeFighter_Trigger expands Triggers;

// note - fighter will scan list and tell each 
var Baj_StrikeFighter theFighter;

// note - fighter will scan list and tell each 
var() enum EToState
{
	Fighter_DropBelowBridge,
	Fighter_Hover,	
	Fighter_Swoop,
	Fighter_Destroy,
} NewState;

var() bool bCannotRepeat;

function Touch( Actor Other )
{
	if( Other == Level.Player )
		Execute();
}

function Trigger( actor Other, pawn EventInstigator )
{
	Execute();
}

function Execute()
{
	if( theFighter == None )
		return;		// error

	switch( NewState )
	{
		case Fighter_DropBelowBridge:
			if( theFighter.IsInState( 'DropBelowBridge' ) == False )
			{
				// BroadCastMessage( "DropBelowBridge" );
				theFighter.GotoState( 'DropBelowBridge' );
				if( bCannotRepeat )
					Destroy();
			}
			break;
		case Fighter_Hover:
			if( theFighter.IsInState( 'Hovering' ) == False )
			if( theFighter.IsInState( 'Knocked' ) == False )
			{
				// BroadCastMessage( "Hovering" );
				theFighter.GotoState( 'Hovering' );
				if( bCannotRepeat )
					Destroy();
			}
			break;
		case Fighter_Swoop:
			if( theFighter.IsInState( 'Hovering' ) || theFighter.IsInState( 'Knocked' ) )
				theFighter.GotoState( 'TurnAround' );
			else
			{
				if( theFighter.IsInState( 'SwoopOut' ) == False )
				if( theFighter.IsInState( 'Approach' ) == False )
				if( theFighter.IsInState( 'Recover' ) == False )
				if( theFighter.IsInState( 'FlatDive' ) == False )
				{
					// BroadCastMessage( "SwoopOut" );
					theFighter.GotoState( 'SwoopOut' );
					if( bCannotRepeat )
						Destroy();
				}
			}
			break;
		case Fighter_Destroy:
			theFighter.Destroy();
			break;
	}
}

