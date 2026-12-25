//=============================================================================
//
//	DS9_WoundedEnsign3
//
//	script file for wounded ensign, primarily a prop, no character interaction
//
//=============================================================================

class DS9_WoundedEnsign3 extends DS9_WoundedEnsign;

#exec MESH NOTIFY MESH=DS9_WoundedEnsign SEQ=WoundedGive		TIME=0.30	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=DS9_WoundedEnsign SEQ=WoundedGive		TIME=0.50	FUNCTION=HoldCard

//************************************************************
//	Functions
//************************************************************
function PlayTwitch()
{
	PlayAnim('WoundedIdle', TwitchPlaySpeed, 0.1);
}

function PlayHelp()
{
	PlayAnim('WoundedHelp', HelpPlaySpeed, 0.1);
}

function PlayGiveCard()
{
	PlayAnim('WoundedGive', 1.0, 0.1);
}

//************************************************************
//	Default Properties
//************************************************************
