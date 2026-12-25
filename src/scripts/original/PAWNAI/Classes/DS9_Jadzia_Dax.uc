
//=============================================================================
//
//	DS9_Jadzia_Dax
//
//=============================================================================

class DS9_Jadzia_Dax expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=JadziaDax	C3DFILE=MODELS\DS9_JadziaDax.c3d CHARSCALE=93
#exec MESH C3DALTMESH	MESH=JadziaDax	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=JadziaDax BONE=Thumb1-L H11=0.258820 H12=-0.965927 H13=0.000000 H21=0.965927 H22=0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JadziaDax BONE=Thumb1-L R11=0.124935 R12=0.023038 R13=-0.991900 R21=-0.913655 R22=-0.387102 R23=-0.124071 R31=-0.386824 R32=0.921752 R33=-0.027313 R41=-0.001903 R42=0.794627 R43=2.100930 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JadziaDax BONE=Thumb2-L H11=0.984809 H12=-0.173648 H13=0.000000 H21=0.173648 H22=0.984809 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JadziaDax BONE=Thumb2-L R11=-0.095052 R12=0.941715 R13=0.322711 R21=-0.992624 R22=-0.065144 R23=-0.102272 R31=-0.075288 R32=-0.330051 R33=0.940957 R41=0.000000 R42=0.000000 R43=1.663461 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=JadziaDax BONE=Thumb1-R H11=-0.342022 H12=0.939695 H13=0.000000 H21=-0.939695 H22=-0.342022 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JadziaDax BONE=Thumb1-R R11=0.939333 R12=-0.095909 R13=0.329381 R21=-0.015926 R22=0.946918 R23=0.321141 R31=-0.342692 R32=-0.306898 R33=0.887927 R41=-2.036638 R42=-0.023444 R43=0.885726 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JadziaDax BONE=Thumb2-R H11=1.000000 H12=-0.000000 H13=0.000000 H21=0.000000 H22=1.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JadziaDax BONE=Thumb2-R R11=0.046189 R12=-0.933711 R13=0.355043 R21=0.960084 R22=-0.056667 R23=-0.273927 R31=0.275888 R32=0.353524 R33=0.893819 R41=-0.000000 R42=0.000000 R43=1.663461 RFLAG=4

#exec MESH NOTIFY MESH=JadziaDax SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=JadziaDax SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=JadziaDax SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JadziaDax SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JadziaDax SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JadziaDax SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JadziaDax SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JadziaDax SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=JadziaDax SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JadziaDax SEQ=runr				TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-JDax : Work, Begin   :"$Self);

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
	dlog("AI-JDax : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
