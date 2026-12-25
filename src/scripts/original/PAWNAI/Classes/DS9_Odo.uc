
//=============================================================================
//
//	DS9_Odo
//
//=============================================================================

class DS9_Odo expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=Odo	C3DFILE=MODELS\DS9_Odo.c3d CHARSCALE=100
#exec MESH C3DALTMESH	MESH=Odo	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Odo BONE=Thumb1-L H11=0.342020 H12=-0.939693 H13=0.000000 H21=0.939693 H22=0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Odo BONE=Thumb1-L R11=0.008637 R12=0.091150 R13=-0.995800 R21=-0.861235 R22=-0.505360 R23=-0.053728 R31=-0.508135 R32=0.858082 R33=0.074137 R41=-0.130866 R42=1.090504 R43=1.491398 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Odo BONE=Thumb2-L H11=0.939693 H12=-0.342020 H13=0.000000 H21=0.342020 H22=0.939693 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Odo BONE=Thumb2-L R11=0.216582 R12=0.826940 R13=0.518907 R21=-0.973722 R22=0.221323 R23=0.053709 R31=-0.070432 R32=-0.516904 R33=0.853143 R41=-0.000000 R42=-0.000000 R43=2.083406 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Odo BONE=Thumb1-R H11=-0.173649 H12=0.984809 H13=0.000000 H21=-0.984809 H22=-0.173649 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Odo BONE=Thumb1-R R11=0.869534 R12=-0.283053 R13=0.404755 R21=0.156714 R22=0.935275 R23=0.317389 R31=-0.468387 R32=-0.212545 R33=0.857597 R41=-1.394762 R42=-0.009495 R43=1.266187 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Odo BONE=Thumb2-R H11=0.984811 H12=0.173650 H13=0.000000 H21=-0.173650 H22=0.984811 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Odo BONE=Thumb2-R R11=0.322331 R12=-0.943331 R13=-0.078977 R21=0.876204 R22=0.328888 R23=-0.352289 R31=0.358299 R32=0.044351 R33=0.932554 R41=0.000000 R42=-0.000000 R43=2.083406 RFLAG=4

#exec MESH NOTIFY MESH=Odo SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Odo SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Odo SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Odo SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Odo SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Odo SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Odo SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Odo SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Odo SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Odo SEQ=runr					TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-Odo : Work, Begin   :"$Self);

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
	dlog("AI-Odo : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
