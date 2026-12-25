
//=============================================================================
//
//	DS9_Nog
//
//=============================================================================

class DS9_Nog expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=Nog	C3DFILE=MODELS\DS9_Nog.c3d CHARSCALE=80
#exec MESH C3DALTMESH	MESH=Nog	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Nog BONE=Thumb1-L H11=-0.422619 H12=0.906309 H13=0.000000 H21=-0.906309 H22=-0.422619 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Nog BONE=Thumb1-L R11=0.017261 R12=0.139331 R13=-0.990098 R21=-0.827145 R22=-0.554339 R23=-0.092429 R31=-0.561727 R32=0.820548 R33=0.105678 R41=0.391421 R42=0.705628 R43=0.977083 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Nog BONE=Thumb2-L H11=0.766046 H12=0.642789 H13=0.000000 H21=-0.642789 H22=0.766046 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Nog BONE=Thumb2-L R11=0.159783 R12=0.803501 R13=0.573466 R21=-0.868942 R22=-0.161180 R23=0.467943 R31=0.468421 R32=-0.573074 R33=0.672438 R41=-0.000000 R42=-0.000000 R43=2.409564 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Nog BONE=Thumb1-R H11=-0.642788 H12=-0.766045 H13=0.000000 H21=0.766045 H22=-0.642788 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Nog BONE=Thumb1-R R11=0.876687 R12=-0.478931 R13=0.045601 R21=0.389518 R22=0.762244 R23=0.517004 R31=-0.282364 R32=-0.435480 R33=0.854788 R41=-0.942018 R42=0.339535 R43=0.509101 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Nog BONE=Thumb2-R H11=0.258819 H12=-0.965927 H13=0.000000 H21=0.965927 H22=0.258819 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Nog BONE=Thumb2-R R11=0.607262 R12=-0.725675 R13=0.323470 R21=0.760398 R22=0.412834 R23=-0.501365 R31=0.230288 R32=0.550424 R33=0.802497 R41=0.000000 R42=-0.000000 R43=2.409565 RFLAG=4

#exec MESH NOTIFY MESH=Nog SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Nog SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Nog SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Nog SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Nog SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Nog SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Nog SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Nog SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Nog SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Nog SEQ=runr					TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-Nog : Work, Begin   :"$Self);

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
	dlog("AI-Nog : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
