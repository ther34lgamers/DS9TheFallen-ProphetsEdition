/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_ThreeWayEvent
*
*  Author		Gary Priest
*
*  Date			00-02-13
*
*  Portability	Platform dependent (unreal)
*
*  Description	Similar to triggers, mainly used to control Cut-Scene events
*
*********************************************************************************/

class CTVE_ThreeWayEvent expands CTVE_Commander;

// NOTES:
// This default commander just sends trigger events (same as triggers)
// BUT, It sends different events depending upon which character is currently playing

//-----------------------------------
// USAGE - EDITOR VARIABLES
//-----------------------------------

//Editable
var() name		SiskoEvent;			// The event to send if playing as sisko
var() name		WorfEvent;			// The event to send if playing as worf
var() name		KiraEvent;			// The event to send if playing as kira
var() string	Mission;			// Optional mission ID (a substring of the playerstart's tag)

//-----------------------------------
// PRIVATE, INTERNAL VARIABLES
//-----------------------------------

//-----------------------------------
function SendTriggerEvent( name PlayerEvent )
//-----------------------------------
{
	local actor A;

	if( PlayerEvent != '' )
	{
		foreach AllActors( class 'Actor', A, PlayerEvent )
			A.Trigger( self, None );
		foreach GhostActors( class 'Actor', A, PlayerEvent )
			A.Trigger( self, None );
	}
}

//-----------------------------------
function SendUnTriggerEvent( name PlayerEvent )
//-----------------------------------
{
	local actor A;

	if( PlayerEvent != '' )
	{
		foreach AllActors( class 'Actor', A, PlayerEvent )
			A.UnTrigger( self, None );
		foreach GhostActors( class 'Actor', A, PlayerEvent )
			A.UnTrigger( self, None );
	}
}

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	// Make sure we're valid in this mission
	if ( Level.Player.PlayerStart != None && Len(Mission) > 0 )
		if ( InStr( Level.Player.PlayerStart.Tag, Mission ) < 0 )
			return;

	bActive = true;

	if ( Level.Player != None )
	{
    	if( Level.Player.IsA( 'DS9_Sisko' ) )
	    	SendTriggerEvent( SiskoEvent );
		else if( Level.Player.IsA( 'DS9_SiskoBeaten' ) )
	    	SendTriggerEvent( SiskoEvent );
		else if( Level.Player.IsA( 'DS9_SiskoES' ) )
			SendTriggerEvent( SiskoEvent );
		else if( Level.Player.IsA( 'DS9_SiskoEVA' ) )
			SendTriggerEvent( SiskoEvent );
		else if( Level.Player.IsA( 'DS9_Worf' ) )
	    	SendTriggerEvent( WorfEvent );
		else if( Level.Player.IsA( 'DS9_WorfBeaten' ) )
		    SendTriggerEvent( WorfEvent );
		else if( Level.Player.IsA( 'DS9_WorfES' ) )
    		SendTriggerEvent( WorfEvent );
		else if( Level.Player.IsA( 'DS9_WorfEVA' ) )
			SendTriggerEvent( WorfEvent );
		else if( Level.Player.IsA( 'DS9_Kira' ) )
			SendTriggerEvent( KiraEvent );
		else if( Level.Player.IsA( 'DS9_KiraBeaten' ) )
			SendTriggerEvent( KiraEvent );
		else if( Level.Player.IsA( 'DS9_KiraCard' ) )
			SendTriggerEvent( KiraEvent );
		else if( Level.Player.IsA( 'DS9_KiraEVA' ) )
			SendTriggerEvent( KiraEvent );
	}

	if ( Next != None )
		Next.Trigger( Self, None );
}

//-----------------------------------
event UnTrigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local actor A;

	if ( !bActive || (bOnlyStopWhenSplineEnds && !Other.IsA('CTVE_Spline')) )
		return;
	bActive = false;

	if ( Level.Player != None )
	{
		if ( Level.Player.IsA('DS9_Sisko') )
			SendUnTriggerEvent( SiskoEvent );
		else if ( Level.Player.IsA('DS9_Worf') )
			SendUnTriggerEvent( WorfEvent );
		else if ( Level.Player.IsA('DS9_Kira') )
			SendUnTriggerEvent( KiraEvent );
	}
}

//-----------------------------------
