//=============================================================================
//
//	DS9_WoundedEnsign2
//
//	script file for wounded ensign, primarily a prop, no character interaction
//
//=============================================================================


class DS9_WoundedEnsign2 extends DS9_WoundedEnsign;

#exec MESH NOTIFY MESH=DS9_WoundedEnsign SEQ=Wounded3Give		TIME=0.30	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=DS9_WoundedEnsign SEQ=Wounded3Give		TIME=0.50	FUNCTION=HoldCard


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
