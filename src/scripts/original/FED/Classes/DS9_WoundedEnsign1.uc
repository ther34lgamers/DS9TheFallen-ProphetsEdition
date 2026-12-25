//=============================================================================
//
//	DS9_WoundedEnsign1
//
//	script file for wounded ensign, primarily a prop, no character interaction
//
//=============================================================================


class DS9_WoundedEnsign1 extends DS9_WoundedEnsign;

#exec MESH NOTIFY MESH=DS9_WoundedEnsign SEQ=Wounded2Give		TIME=0.35	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=DS9_WoundedEnsign SEQ=Wounded2Give		TIME=0.50	FUNCTION=HoldCard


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

  
