

//*****************************************************************************
//*****************************************************************************
//
//	DS9_Damar.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_Damar expands DS9_FriendlyAI;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=Damar		C3DFILE=MODELS\Damar.c3d  CHARSCALE=98
#exec MESH C3DALTMESH	MESH=Damar		ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=Damar		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Damar BONE=Thumb1-L H11=-0.866027 H12=0.500000 H13=0.000000 H21=-0.500000 H22=-0.866027 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Damar BONE=Thumb1-L R11=-0.025955 R12=0.287658 R13=-0.957383 R21=-0.977883 R22=-0.206138 R23=-0.035426 R31=-0.207543 R32=0.935286 R33=0.286646 R41=0.065611 R42=0.522188 R43=2.800612 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Damar BONE=Thumb2-L H11=0.819152 H12=-0.573576 H13=0.000000 H21=0.573576 H22=0.819152 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Damar BONE=Thumb2-L R11=-0.000818 R12=0.960969 R13=0.276660 R21=-0.967582 R22=-0.070636 R23=0.242488 R31=0.252565 R32=-0.267493 R33=0.929871 R41=0.000000 R42=0.000000 R43=2.452306 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Damar BONE=Thumb1-R H11=-0.965927 H12=-0.258819 H13=0.000000 H21=0.258819 H22=-0.965927 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Damar BONE=Thumb1-R R11=0.976425 R12=-0.187580 R13=0.106968 R21=0.170773 R22=0.973977 R23=0.149129 R31=-0.132156 R32=-0.127343 R33=0.983032 R41=-2.716797 R42=0.272261 R43=1.007413 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Damar BONE=Thumb2-R H11=0.766045 H12=0.642788 H13=0.000000 H21=-0.642788 H22=0.766045 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Damar BONE=Thumb2-R R11=0.335139 R12=-0.909925 R13=0.244380 R21=0.934856 R22=0.288898 R23=-0.206365 R31=0.117176 R32=0.297621 R33=0.947466 R41=0.000000 R42=-0.000000 R43=2.452309 RFLAG=4

#exec MESH NOTIFY MESH=Damar SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Damar SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Damar SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Damar SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Damar SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Damar SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Damar SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Damar SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Damar SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Damar SEQ=runr				TIME=0.99	FUNCTION=FootStep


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
	dlog("AI-Damar : Work, Begin   :"$Self);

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
	dlog("AI-Damar : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
