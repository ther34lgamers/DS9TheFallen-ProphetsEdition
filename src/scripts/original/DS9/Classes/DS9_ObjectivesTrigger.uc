//=============================================================================
// DS9_ObjectivesTrigger.   Michel 
//=============================================================================
class DS9_ObjectivesTrigger expands Triggers;

var() int ObjectiveID;
var() bool bForceCompleteOnTrigger;
var() localized string ActivateMessage;
var() localized string CompleteMessage;

var bool bShowedMessage;

function Trigger( actor Other, pawn EventInstigator )
{
	if( ObjectiveID < 1 || ObjectiveID >= Level.MaxObjectives )
		return;

	++Level.Objective_State[ObjectiveID];

	if( bForceCompleteOnTrigger )
		Level.Objective_State[ObjectiveID] = 1;

	if( Level.Player.myHud != None && ! bShowedMessage )
	{
		bShowedMessage = true;

		SetTimer( 0.5, false );
	}
}

function Timer()
{
	if( Level.Objective_State[ObjectiveID] == 1 )
		Level.Player.myHud.HudMessage( CompleteMessage );
	else
		Level.Player.myHud.HudMessage( ActivateMessage $ " " $ Level.Objective_Title[ObjectiveID] );
}

