//=============================================================================
// CTVE_OpsTrigger
//
// Michel de Messieres
//
//=============================================================================
class CTVE_OpsTrigger expands CTVE_Engine;

var() int OpsPhase;
var() enum EOpsCharacter
{
	OPS_Sisko,
	OPS_Kira,
	OPS_Worf
} Player;
var() string Exit_DS9_URL;	// leaving ds9 URL
var() string SetMapTitle;

function bool MatchesPlayer()
{
	switch( Player )
	{
		case OPS_Sisko:
			if( Level.Player.IsA( 'DS9_Sisko' ) )
				return true;
			if( Level.Player.IsA( 'DS9_SiskoBeaten' ) )
				return true;
			if( Level.Player.IsA( 'DS9_SiskoES' ) )
				return true;
			if( Level.Player.IsA( 'DS9_SiskoEVA' ) )
				return true;
			break;
		case OPS_Worf:
			if( Level.Player.IsA( 'DS9_Worf' ) )
				return true;
			if( Level.Player.IsA( 'DS9_WorfBeaten' ) )
				return true;
			if( Level.Player.IsA( 'DS9_WorfES' ) )
				return true;
			if( Level.Player.IsA( 'DS9_WorfEVA' ) )
				return true;
			break;
		case OPS_Kira:
			if( Level.Player.IsA( 'DS9_Kira' ) )
				return true;
			if( Level.Player.IsA( 'DS9_KiraBeaten' ) )
				return true;
			if( Level.Player.IsA( 'DS9_KiraCard' ) )
				return true;
			if( Level.Player.IsA( 'DS9_KiraEVA' ) )
				return true;
			break;
	}
}

function Execute()
{
	local Actor A;
	local CTVE_EndLevel el;

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( Level.Player, Level.Player );
		foreach GhostActors( class 'Actor', A, Event )
			A.Trigger( Level.Player, Level.Player );
	}

	if( Exit_DS9_URL != "" )
	{
		foreach AllActors( class'CTVE_EndLevel', el )
		{
			if( el.bLeavesDS9 )
			{
				el.URL = Exit_DS9_URL;
			}
		}
	}

	if( SetMapTitle != "" )
		Level.Title = SetMapTitle;
}

