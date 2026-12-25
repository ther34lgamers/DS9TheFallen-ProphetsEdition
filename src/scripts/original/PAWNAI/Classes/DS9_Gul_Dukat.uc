
//=============================================================================
//
//	DS9_Gul_Dukat
//
//=============================================================================

class DS9_Gul_Dukat expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=GulDukat	C3DFILE=MODELS\DS9_GulDukat.c3d CHARSCALE=98
#exec MESH C3DALTMESH	MESH=GulDukat	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=GulDukat BONE=Thumb1-L H11=-0.996196 H12=0.087156 H13=0.000000 H21=-0.087156 H22=-0.996196 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=GulDukat BONE=Thumb1-L R11=0.061607 R12=0.520623 R13=-0.851563 R21=-0.994935 R22=0.099936 R23=-0.010882 R31=0.079437 R32=0.847918 R33=0.524142 R41=-0.093679 R42=0.731981 R43=1.670012 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=GulDukat BONE=Thumb2-L H11=0.939693 H12=-0.342020 H13=0.000000 H21=0.342020 H22=0.939693 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=GulDukat BONE=Thumb2-L R11=0.197339 R12=0.977227 R13=-0.078023 R21=-0.634673 R22=0.188011 R23=0.749563 R31=0.747162 R32=-0.098399 R33=0.657320 R41=0.000000 R42=0.000000 R43=2.851779 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=GulDukat BONE=Thumb1-R H11=-0.984809 H12=-0.173648 H13=0.000000 H21=0.173648 H22=-0.984809 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=GulDukat BONE=Thumb1-R R11=0.719752 R12=0.130307 R13=0.681920 R21=-0.129547 R22=0.990202 R23=-0.052481 R31=-0.682065 R32=-0.050567 R33=0.729567 R41=-1.620489 R42=-0.171390 R43=1.074228 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=GulDukat BONE=Thumb2-R H11=0.996195 H12=0.087156 H13=0.000000 H21=-0.087156 H22=0.996195 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=GulDukat BONE=Thumb2-R R11=-0.034016 R12=-0.990607 R13=0.132455 R21=0.631018 R22=-0.124063 R23=-0.765785 R31=0.775025 R32=0.057532 R33=0.629309 R41=0.000000 R42=-0.000000 R43=2.851779 RFLAG=4

#exec MESH NOTIFY MESH=GulDukat SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=GulDukat SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=GulDukat SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=GulDukat SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=GulDukat SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=GulDukat SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=GulDukat SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=GulDukat SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=GulDukat SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GulDukat SEQ=runr				TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-GulDukat : Work, Begin   :"$Self);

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
	dlog("AI-GulDukat : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}




//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
