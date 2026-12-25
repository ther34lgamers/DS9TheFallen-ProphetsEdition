
//=============================================================================
//
//	DS9_InjuredBajoran1
//
//	script file for wounded Bajoran, primarily a prop, no character interaction
//
//=============================================================================

class DS9_InjuredBajoran1 extends DS9_InjuredBajoran;

#exec MESH NOTIFY MESH=InjuredBajoran SEQ=WoundedGive		TIME=0.30	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=InjuredBajoran SEQ=WoundedGive		TIME=0.75	FUNCTION=HoldCard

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

