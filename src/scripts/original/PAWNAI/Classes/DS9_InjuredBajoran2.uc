
//=============================================================================
//
//	DS9_InjuredBajoran2
//
//	script file for wounded Bajoran, primarily a prop, no character interaction
//
//=============================================================================

class DS9_InjuredBajoran2 extends DS9_InjuredBajoran;

#exec MESH NOTIFY MESH=InjuredBajoran SEQ=Wounded2Give		TIME=0.35	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=InjuredBajoran SEQ=Wounded2Give		TIME=0.50	FUNCTION=HoldCard

//************************************************************
//	Functions
//************************************************************
function PlayTwitch()
{
	PlayAnim('Wounded2Idle', TwitchPlaySpeed, 0.1);
}

function PlayHelp()
{
	PlayAnim('Wounded2Help', HelpPlaySpeed, 0.1);
}

function PlayGiveCard()
{
	PlayAnim('Wounded2Give', 1.0, 0.1);
}

//************************************************************
//	Default Properties
//************************************************************
