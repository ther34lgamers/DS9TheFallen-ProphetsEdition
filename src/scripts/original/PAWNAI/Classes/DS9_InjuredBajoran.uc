
//=============================================================================
//
//	DS9_InjuredBajoran
//
//	script file for wounded bajoran, primarily a prop, no character interaction
//  10-10-00 : as usual, this objects function has changed, now has interaction
//
//	Base Class
//=============================================================================


class DS9_InjuredBajoran extends CTVE_Pawn
	abstract;


//************************************************************
//	Animation Data
//************************************************************
#exec MESH C3DIMPORT	MESH=InjuredBajoran			C3DFILE=MODELS\DS9_InjuredBajoran.c3d CHARSCALE=98
#exec MESH C3DALTMESH	MESH=InjuredBajoran			ALTMESH=shared.Male

//************************************************************
//	Variables
//************************************************************
var(InjuredBajoran) float TwitchPlaySpeed;
var(InjuredBajoran) float HelpPlaySpeed;

var					float WaitForCardGrabTime;
var					actor InvenInHand;

//************************************************************
//	Functions
//************************************************************
function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 120;
	theRange = 500;
}

function PlayTwitch()
{
	elog("FX : Injured Bajoran - Dummy Function Call, PlayTwitch() ");
	Error("Dummy Function Call");
}

function PlayHelp()
{
	elog("FX : Injured Bajoran - Dummy Function Call, PlayHelp() ");
	Error("Dummy Function Call");
}

function PlayGiveCard()
{
	elog("FX : Injured Bajoran - Dummy Function Call, PlayGiveCard() ");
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
	local vector	CardLoc;
	local Rotator	CardRot;

	if ( Self.IsInState('Sequence') )
		return;

	if ( DropWhenKilled != None )
	{
		C3DGetAttachPtCoords( 'LPalm', CardLoc, CardRot );
		InvenInHand = Spawn(DropWhenKilled,,,CardLoc);
//		InvenInHand = Spawn(DropWhenKilled,,,Location+Vector(Rotation)*(10+CollisionRadius));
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
	if ( Self.IsInState('Sequence') )
		return;

	AnimRate = 0.0;
	WaitForCardGrabTime = Level.TimeSeconds;
	InvenInHand.C3DDetach(Self);
	InvenInHand.GotoState('Pickup');
//	InvenInHand.SetCollision( TRUE, FALSE, FALSE );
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
	Function ChooseAction()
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
	dlog("InjuredBajoran : Begin   :"$self);

	Goto('Start');

Start:
	dlog("InjuredBajoran : Start	 :"$self);

	ChooseAction();
	sleep(0.01);

Twitch:
	dlog("InjuredBajoran : Twitch   :"$self);

	PlayTwitch();
	FinishAnim();
	Goto('Done');

Help:
	dlog("InjuredBajoran : Help   :"$self);

	PlayHelp();
	FinishAnim();
	Goto('Done');

DoNothing:
	dlog("InjuredBajoran : DoNothing   :"$self);

	Sleep(0.01);
	Goto('Done');

Done:
	dlog("InjuredBajoran : Done   :"$self);

	Goto('Start');

GiveCard:
	dlog("InjuredBajoran : GiveCard   :"$Self);

	Disable('Tick');
	PlayGiveCard();
	FinishAnim();

WaitForCardGrab:
	dlog("InjuredBajoran : WaitForCardGrab   :"$Self);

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
