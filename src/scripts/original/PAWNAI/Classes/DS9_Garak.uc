
//=============================================================================
//
//	DS9_Garak
//
//=============================================================================

class DS9_Garak expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=Garak	C3DFILE=MODELS\DS9_Garak.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=Garak	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Garak BONE=Thumb1-L H11=-0.766045 H12=0.642788 H13=0.000000 H21=-0.642788 H22=-0.766045 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Garak BONE=Thumb1-L R11=0.138260 R12=0.342216 R13=-0.929395 R21=-0.988596 R22=0.104250 R23=-0.108681 R31=0.059697 R32=0.933821 R33=0.352727 R41=0.154951 R42=0.888398 R43=1.506212 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Garak BONE=Thumb2-L H11=0.707107 H12=-0.707107 H13=0.000000 H21=0.707107 H22=0.707107 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Garak BONE=Thumb2-L R11=0.095598 R12=0.945464 R13=0.311386 R21=-0.917622 R22=-0.037535 R23=0.395682 R31=0.385791 R32=-0.323560 R33=0.863988 R41=0.000000 R42=0.000000 R43=2.583674 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Garak BONE=Thumb1-R H11=-0.906309 H12=-0.422619 H13=0.000000 H21=0.422619 H22=-0.906309 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Garak BONE=Thumb1-R R11=0.980126 R12=-0.130960 R13=0.149122 R21=0.107954 R22=0.982311 R23=0.153126 R31=-0.166534 R32=-0.133982 R33=0.976909 R41=-1.450783 R42=-0.015022 R43=0.977243 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Garak BONE=Thumb2-R H11=0.707107 H12=0.707108 H13=0.000000 H21=-0.707108 H22=0.707107 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Garak BONE=Thumb2-R R11=0.190046 R12=-0.980525 R13=0.049590 R21=0.809307 R22=0.127865 R23=-0.573305 R31=0.555798 R32=0.149087 R33=0.817841 R41=0.000000 R42=-0.000000 R43=2.583674 RFLAG=4

#exec MESH NOTIFY MESH=Garak SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Garak SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Garak SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Garak SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Garak SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Garak SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Garak SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Garak SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Garak SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Garak SEQ=runr				TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-Garak : Work, Begin   :"$Self);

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
	dlog("AI-Garak : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
