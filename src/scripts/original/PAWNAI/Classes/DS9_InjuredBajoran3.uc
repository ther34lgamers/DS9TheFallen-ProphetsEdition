
//=============================================================================
//
//	DS9_InjuredBajoran3
//
//	script file for wounded Bajoran, primarily a prop, no character interaction
//
//=============================================================================

class DS9_InjuredBajoran3 extends DS9_InjuredBajoran;

#exec MESH NOTIFY MESH=InjuredBajoran SEQ=Wounded3Give		TIME=0.30	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=InjuredBajoran SEQ=Wounded3Give		TIME=0.75	FUNCTION=HoldCard

//************************************************************
//	Functions
//************************************************************
function PlayTwitch()
{
	PlayAnim('Wounded3Idle', TwitchPlaySpeed, 0.1);
}

function PlayHelp()
{
	PlayAnim('Wounded3Help', HelpPlaySpeed, 0.1);
}

function PlayGiveCard()
{
	PlayAnim('Wounded3Give', 1.0, 0.1);
}

//************************************************************
//	Default Properties
//************************************************************
