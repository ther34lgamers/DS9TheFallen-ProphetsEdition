
//=============================================================================
//
//	DS9_Klingon1.uc
//
//=============================================================================

class DS9_Klingon1 expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT 	MESH=klingon1			C3DFILE=MODELS\DS9_Klingon1.c3d CHARSCALE=97
#exec MESH C3DALTMESH	MESH=klingon1			ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=klingon1 BONE=Thumb1-L H11=0.000000 H12=1.000000 H13=0.000000 H21=-1.000000 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon1 BONE=Thumb1-L R11=-0.106587 R12=0.394252 R13=-0.912802 R21=-0.813572 R22=-0.562347 R23=-0.147886 R31=-0.571615 R32=0.726867 R33=0.380691 R41=0.360218 R42=0.962918 R43=2.132967 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=klingon1 BONE=Thumb2-L H11=-0.500001 H12=-0.866026 H13=0.000000 H21=0.866026 H22=-0.500001 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon1 BONE=Thumb2-L R11=0.475312 R12=0.748727 R13=0.462049 R21=-0.633108 R22=-0.073608 R23=0.770557 R31=0.610946 R32=-0.658782 R33=0.439037 R41=0.000000 R42=0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=klingon1 BONE=Thumb1-R H11=0.000000 H12=-1.000001 H13=0.000000 H21=1.000001 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon1 BONE=Thumb1-R R11=0.921628 R12=-0.063608 R13=0.382871 R21=-0.119210 R22=0.892419 R23=0.435217 R31=-0.369358 R32=-0.446742 R33=0.814881 R41=-2.057276 R42=0.350166 R43=1.118463 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=klingon1 BONE=Thumb2-R H11=-0.173648 H12=0.984808 H13=0.000000 H21=-0.984808 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon1 BONE=Thumb2-R R11=0.131373 R12=-0.965081 R13=0.226635 R21=0.719221 R22=-0.064549 R23=-0.691779 R31=0.682251 R32=0.253882 R33=0.685624 R41=-0.000000 R42=0.000000 R43=2.452308 RFLAG=4

#exec MESH NOTIFY MESH=Klingon1 SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Klingon1 SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Klingon1 SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon1 SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon1 SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon1 SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon1 SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon1 SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Klingon1 SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon1 SEQ=runr				TIME=0.99	FUNCTION=FootStep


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
	dlog("AI-Klingon1 : Work, Begin   :"$Self);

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
	dlog("AI-Klingon1 : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
