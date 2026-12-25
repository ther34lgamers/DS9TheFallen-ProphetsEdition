

//*****************************************************************************
//*****************************************************************************
//
//	DS9_KaiWinn.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_KaiWinn expands DS9_FriendlyAI;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=KaiWinn		C3DFILE=MODELS\KaiWinn.c3d CHARSCALE=80
#exec MESH C3DALTMESH	MESH=KaiWinn		ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=KaiWinn		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=KaiWinn BONE=Thumb1-L H11=-0.087156 H12=0.996196 H13=0.000000 H21=-0.996196 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=KaiWinn BONE=Thumb1-L R11=0.055941 R12=0.381141 R13=-0.922825 R21=-0.835073 R22=-0.488776 R23=-0.252494 R31=-0.547288 R32=0.784749 R33=0.290938 R41=0.872497 R42=1.251245 R43=1.932841 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=KaiWinn BONE=Thumb2-L H11=0.422619 H12=-0.906308 H13=0.000000 H21=0.906308 H22=0.422619 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=KaiWinn BONE=Thumb2-L R11=0.161047 R12=0.776120 R13=0.609677 R21=-0.937010 R22=-0.073776 R23=0.341429 R31=0.309969 R32=-0.626258 R33=0.715348 R41=-0.000000 R42=-0.000000 R43=2.404313 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=KaiWinn BONE=Thumb1-R H11=-0.500000 H12=-0.866026 H13=0.000000 H21=0.866026 H22=-0.500000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=KaiWinn BONE=Thumb1-R R11=0.903743 R12=-0.346529 R13=0.251396 R21=0.165537 R22=0.824404 R23=0.541286 R31=-0.394817 R32=-0.447560 R33=0.802399 R41=-1.835846 R42=0.869976 R43=1.411692 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=KaiWinn BONE=Thumb2-R H11=0.342021 H12=0.939693 H13=0.000000 H21=-0.939693 H22=0.342021 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=KaiWinn BONE=Thumb2-R R11=0.428083 R12=-0.718460 R13=0.548237 R21=0.846411 R22=0.106108 R23=-0.521854 R31=0.316759 R32=0.687429 R33=0.653534 R41=-0.000000 R42=0.000000 R43=2.404312 RFLAG=4

#exec MESH NOTIFY MESH=KaiWinn SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=KaiWinn SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=KaiWinn SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=KaiWinn SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=KaiWinn SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=KaiWinn SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=KaiWinn SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=KaiWinn SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=KaiWinn SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=KaiWinn SEQ=runr				TIME=0.99	FUNCTION=FootStep


//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var (AI_MeleeCombat) int	PunchDamage;
var (AI_MeleeCombat) int	PunchMomentum;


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
	dlog("AI-KaiWinn : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}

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
	dlog("AI-KaiWinn : Work, Begin   :"$Self);

	GotoState('Roaming','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
