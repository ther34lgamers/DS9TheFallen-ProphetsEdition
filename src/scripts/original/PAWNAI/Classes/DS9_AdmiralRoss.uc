

//*****************************************************************************
//*****************************************************************************
//
//	DS9_AdmiralRoss.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_AdmiralRoss expands DS9_FriendlyAI;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=AdRoss		C3DFILE=MODELS\AdmiralRoss.c3d CHARSCALE=97
#exec MESH C3DALTMESH	MESH=AdRoss		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=AdRoss BONE=Thumb1-L H11=-0.258820 H12=-0.965928 H13=0.000000 H21=0.965928 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=AdRoss BONE=Thumb1-L R11=0.264857 R12=-0.036771 R13=-0.963589 R21=-0.817462 R22=-0.538597 R23=-0.204139 R31=-0.511480 R32=0.841763 R33=-0.172710 R41=0.162283 R42=1.445635 R43=2.091744 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=AdRoss BONE=Thumb2-L H11=0.866026 H12=-0.500000 H13=0.000000 H21=0.500000 H22=0.866026 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=AdRoss BONE=Thumb2-L R11=-0.281757 R12=0.711844 R13=0.643348 R21=-0.951713 R22=-0.122145 R23=-0.281655 R31=-0.121912 R32=-0.691640 R33=0.711883 R41=-0.000000 R42=0.000000 R43=1.663462 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=AdRoss BONE=Thumb1-R H11=-0.422618 H12=0.906308 H13=0.000000 H21=-0.906308 H22=-0.422618 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=AdRoss BONE=Thumb1-R R11=0.992260 R12=0.010857 R13=0.123851 R21=-0.043903 R22=0.962617 R23=0.267352 R31=-0.116317 R32=-0.270716 R33=0.955626 R41=-1.974994 R42=0.238742 R43=1.885738 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=AdRoss BONE=Thumb2-R H11=0.939694 H12=-0.342021 H13=0.000000 H21=0.342021 H22=0.939694 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=AdRoss BONE=Thumb2-R R11=0.073136 R12=-0.978312 R13=0.193809 R21=0.925916 R22=-0.005605 R23=-0.377697 R31=0.370591 R32=0.207073 R33=0.905422 R41=0.000000 R42=-0.000000 R43=1.663462 RFLAG=4

#exec MESH NOTIFY MESH=AdRoss SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=AdRoss SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=AdRoss SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=AdRoss SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=AdRoss SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=AdRoss SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=AdRoss SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=AdRoss SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=AdRoss SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=AdRoss SEQ=runr				TIME=0.99	FUNCTION=FootStep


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
	dlog("AI-ARoss : Work, Begin   :"$Self);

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
	dlog("AI-ARoss : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
