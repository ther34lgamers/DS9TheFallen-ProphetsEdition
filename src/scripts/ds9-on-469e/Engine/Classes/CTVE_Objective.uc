//=============================================================================
// CTVE_Objective - Michel
//
//=============================================================================
class CTVE_Objective expands Info;

var() bool bActive;
var() bool bMissionCritical;
var(FileInfo) String DocumentInfo;				// where we get our document from
var() float Rank;								// lower means higher in the list
var() localized string CompleteMissionString;	
var() localized string ActivateMissionString;
var bool bCompleted;

function HudMessage( String theText )
{
	if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( theText );
}

//============================================================================
function Trigger( actor Other, pawn EventInstigator )
//============================================================================
{
	if( !bActive )
	{
		HudMessage( ActivateMissionString );
		bActive = true;
	}
	else
	{
		bCompleted = true;
		HudMessage( CompleteMissionString );	
	}
}

defaultproperties
{
      Rank=1.000000
}
