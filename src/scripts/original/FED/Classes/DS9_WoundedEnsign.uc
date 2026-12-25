
//=============================================================================
//
//	DS9_WoundedEnsign
//
//	script file for wounded ensign, primarily a prop, no character interaction
//  10-10-00 : this objects function has changed, now has interaction
//
//	Base Class
//=============================================================================


class DS9_WoundedEnsign extends CTVE_Pawn
	abstract;


//************************************************************
//	Animation Data
//************************************************************
#exec MESH C3DIMPORT	MESH=DS9_WoundedEnsign		C3DFILE=MODELS\DS9_WoundedEnsign.c3d CHARSCALE=96
#exec MESH C3DALTMESH	MESH=DS9_WoundedEnsign 		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb1-L H11=-0.087156 H12=-0.996197 H13=0.000000 H21=0.996197 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb1-L R11=0.202504 R12=0.029517 R13=-0.978839 R21=-0.812900 R22=-0.552301 R23=-0.184828 R31=-0.546067 R32=0.833125 R33=-0.087849 R41=0.506062 R42=1.070304 R43=2.230566 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb2-L H11=0.707107 H12=-0.707107 H13=0.000000 H21=0.707107 H22=0.707107 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb2-L R11=0.091655 R12=0.982090 R13=0.164636 R21=-0.971048 R22=0.051518 R23=0.233278 R31=0.220618 R32=-0.181251 R33=0.958373 R41=0.000000 R42=-0.000000 R43=1.870828 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb1-R H11=-0.642792 H12=0.766049 H13=0.000000 H21=-0.766049 H22=-0.642792 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb1-R R11=0.978696 R12=-0.205127 R13=-0.010987 R21=0.187476 R22=0.870049 R23=0.455976 R31=-0.083974 R32=-0.448309 R33=0.889953 R41=-2.151988 R42=0.528813 R43=1.119373 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb2-R H11=0.906308 H12=0.422618 H13=0.000000 H21=-0.422618 H22=0.906308 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_WoundedEnsign BONE=Thumb2-R R11=0.206957 R12=-0.875053 R13=0.437565 R21=0.977825 R22=0.170246 R23=-0.122020 R31=0.032280 R32=0.453114 R33=0.890870 R41=-0.000000 R42=-0.000000 R43=1.870830 RFLAG=4

//************************************************************
//	Variables
//************************************************************
var(WoundedEnsign)	float TwitchPlaySpeed;
var(WoundedEnsign)	float HelpPlaySpeed;

var					float WaitForCardGrabTime;
var					actor InvenInHand;

//************************************************************
//	Functions
//************************************************************
function PlayTwitch()
{
	elog("FX : Wounded Ensign - Dummy Function Call, PlayTwitch() ");
	Error("Dummy Function Call");
}

function PlayHelp()
{
	elog("FX : Wounded Ensign - Dummy Function Call, PlayHelp() ");
	Error("Dummy Function Call");
}

function PlayGiveCard()
{
	elog("FX : Wounded Ensign - Dummy Function Call, PlayGiveCard() ");
	Error("Dummy Function Call");
}

function ChooseNextState()
{
	GotoState('Idle','Begin');
}

function ChooseAttackStyle()
{
	GotoState('Idle','Begin');
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreateCard
//	Purpose:		Handles giving the player self carried inven
//	Parameters:		none
//	Date:			10/03/00
//	Version:		1.0
//	NOTE:			Pawn creates the card at start of anim, and places in hand
////////////////////////////////////////////////////////////////////////////////////
function CreateCard()
{
	local vector CardLoc;
	local rotator CardRot;
	
	if ( DropWhenKilled != None )
	{
		C3DGetAttachPtCoords( 'LPalm', CardLoc, CardRot );
		InvenInHand = Spawn(DropWhenKilled,,,CardLoc);
		if ( InvenInHand != None && InvenInHand.IsA('Inventory') )
		{
			Inventory(InvenInHand).Event = DropWhenKilledEvent;
			Inventory(InvenInHand).GotoState('Sleeping');
			InvenInHand.bHidden = FALSE;
			InvenInHand.SetCollision(FALSE, FALSE, FALSE);
			InvenInHand.C3DAttach( Self, 'LPalm', 'Center' );
		}
		DropWhenKilled = None;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		HoldCard
//	Purpose:		Handles giving the player self carried inven
//	Parameters:		none
//	Date:			10/03/00
//	Version:		1.0
//	NOTE:			Pawns Wait for the player to take the card
////////////////////////////////////////////////////////////////////////////////////
function HoldCard()
{
	AnimRate = 0.0;
	WaitForCardGrabTime = Level.TimeSeconds;
	InvenInHand.C3DDetach(Self);
	InvenInHand.GotoState('Pickup');
	GotoState('Idle','WaitForCardGrab');
}

//************************************************************
//	States
//************************************************************
Auto State() Idle
{
ignores	TakeDamage,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
		ZoneChange,
		Touch,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		KillCredit,
		SpecialHandling,
		EncroachingOn,
		EncroachedBy,
		KilledBy,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Idle:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Idle:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( ptrPlayer == None )
			ptrPlayer = GetPlayer();

		if ( ptrPlayer == None )
			return;

		if ( DropWhenKilled != None )
			if ( VSize(ptrPlayer.Location - Self.Location) < 196 )
				GotoState('Idle','GiveCard');

	}

	//-----------------------------------------------------------------------------
	//	Idle:ChooseAction
	//-----------------------------------------------------------------------------
	function ChooseAction()
	{
		local float	temp;

		temp = Frand();
		if ( temp <= 0.60 )
			GotoState('Idle','DoNothing');
		else if ( temp > 0.60 && temp < 0.85 )
			GotoState('Idle','Twitch');
		else
			GotoState('Idle','Help');
	}

Begin:
	dlog("WoundedEnsign : Begin   :"$self);

	Goto('Twitch');

Start:
	dlog("WoundedEnsign : Start	 :"$self);

	ChooseAction();
	sleep(0.01);

Twitch:
	dlog("WoundedEnsign : Twitch   :"$self);

	PlayTwitch();
	FinishAnim();
	Goto('Done');

Help:
	dlog("WoundedEnsign : Help   :"$self);

	PlayHelp();
	FinishAnim();
	Goto('Done');

DoNothing:
	dlog("WoundedEnsign : DoNothing   :"$self);

	Sleep(0.01);
	Goto('Done');

Done:
	dlog("WoundedEnsign : Done   :"$self);

	Goto('Start');

GiveCard:
	dlog("WoundedEnsign : GiveCard   :"$Self);
	
	Disable('Tick');

	FinishAnim();
	PlayGiveCard();
	FinishAnim();

WaitForCardGrab:
	dlog("WoundedEnsign : WaitForCardGrab   :"$Self);

	if ( WaitForCardGrabTime + 5.0 < Level.TimeSeconds )
	{
		AnimRate = 1.0;
		InvenInHand.SetPhysics(PHYS_Falling);
		FinishAnim();
		Goto('Begin');
	}
	else if ( InvenInHand.bHidden )
	{
		Goto('Begin');
	}
	else
	{
		sleep(0.01);
		Goto('WaitForCardGrab');
	}
}

//************************************************************
//	Default Properties
//************************************************************
