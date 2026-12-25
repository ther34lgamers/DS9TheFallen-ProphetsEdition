

//*****************************************************************************
//*****************************************************************************
//
//	DS9_ShrimpHead.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_ShrimpHead expands DS9_FriendlyAI;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=ShrimpHead		C3DFILE=MODELS\ShrimpHead.c3d CHARSCALE=89
#exec MESH C3DALTMESH	MESH=ShrimpHead		ALTMESH=shared.Male

#exec MESH NOTIFY MESH=ShrimpHead SEQ=ActivateCard	TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=ShrimpHead SEQ=ActivateCard	TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=ShrimpHead SEQ=BlownF		TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ShrimpHead SEQ=BlownB		TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ShrimpHead SEQ=BlownR		TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ShrimpHead SEQ=BlownL		TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ShrimpHead SEQ=Death2		TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ShrimpHead SEQ=Death1		TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runb			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runb			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runf			TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runf			TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runl			TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runl			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runr			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ShrimpHead SEQ=runr			TIME=0.99	FUNCTION=FootStep

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat) int		PunchDamage;
var(AI_MeleeCombat) int		PunchMomentum;


//=============================================================================
//
//	Function Definitions
//
//=============================================================================
function ChooseLeader( float Radius )
{
}


//=============================================================================
//
//	States
//
//=============================================================================
//*******************************************************************************
//	Work
//*******************************************************************************
State Work
{
ignores	HearNoise,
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
		Falling,
		Landed,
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


Begin:
	dlog("AI-ShrimpHead : Work, Begin   :"$Self);

	GotoState('Roaming','Begin');
}

//*******************************************************************************
//	Attack
//*******************************************************************************
State Attack
{
ignores	HearNoise,
		Tick,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

Begin:
	dlog("AI-ShrimpHead : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
