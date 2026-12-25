
//=============================================================================
//
//	DS9_PrylarObanak
//
//=============================================================================

class DS9_PrylarObanak expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=PrylarObanek	C3DFILE=MODELS\DS9_PrylarObanak.c3d CHARSCALE=93
#exec MESH C3DALTMESH	MESH=PrylarObanek	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=PrylarObanek BONE=Thumb1-L H11=-0.000000 H12=-1.000001 H13=0.000000 H21=1.000001 H22=-0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrylarObanek BONE=Thumb1-L R11=0.314507 R12=0.157992 R13=-0.936017 R21=-0.824353 R22=-0.443458 R23=-0.351839 R31=-0.470671 R32=0.882263 R33=-0.009231 R41=0.365913 R42=1.339148 R43=2.156289 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=PrylarObanek BONE=Thumb2-L H11=0.939693 H12=-0.342020 H13=0.000000 H21=0.342020 H22=0.939693 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrylarObanek BONE=Thumb2-L R11=-0.209379 R12=0.813651 R13=0.542342 R21=-0.900871 R22=-0.376196 R23=0.216595 R31=0.380260 R32=-0.443229 R33=0.811759 R41=-0.000000 R42=-0.000000 R43=1.663460 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=PrylarObanek BONE=Thumb1-R H11=-0.342020 H12=0.939694 H13=0.000000 H21=-0.939694 H22=-0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrylarObanek BONE=Thumb1-R R11=0.978772 R12=-0.020908 R13=-0.203971 R21=0.079612 R22=0.955509 R23=0.284078 R31=0.188952 R32=-0.294280 R33=0.936873 R41=-2.049900 R42=0.377391 R43=1.573203 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=PrylarObanek BONE=Thumb2-R H11=1.000000 H12=0.000000 H13=0.000000 H21=0.000000 H22=1.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=7
#exec MESH C3D_R_BONEADJ MESH=PrylarObanek BONE=Thumb2-R R11=0.133364 R12=-0.927021 R13=0.350496 R21=0.873169 R22=0.277201 R23=0.400921 R31=-0.468820 R32=0.252574 R33=0.846413 R41=-0.000000 R42=0.000000 R43=1.698093 RFLAG=4

#exec MESH NOTIFY MESH=PrylarObanek SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=PrylarObanek SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=PrylarObanek SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrylarObanek SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrylarObanek SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrylarObanek SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrylarObanek SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrylarObanek SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrylarObanek SEQ=runr				TIME=0.99	FUNCTION=FootStep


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
	dlog("AI-PrylarObanek : Work, Begin   :"$Self);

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
	dlog("AI-PrylarObanek : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
