
//=============================================================================
//
//	DS9_Bashir.
//
//=============================================================================
class DS9_Bashir expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
#exec MESH C3DIMPORT	MESH=Bashir		C3DFILE=MODELS\ds9_Bashir.c3d CHARSCALE=92
#exec MESH C3DALTMESH	MESH=Bashir		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Bashir BONE=Thumb1-L H11=-0.258820 H12=-0.965927 H13=0.000000 H21=0.965927 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Bashir BONE=Thumb1-L R11=0.122414 R12=0.606736 R13=-0.785423 R21=-0.956076 R22=-0.140283 R23=-0.257379 R31=-0.266342 R32=0.782429 R33=0.562912 R41=-0.100901 R42=1.066434 R43=1.783884 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Bashir BONE=Thumb2-L H11=1.000000 H12=0.000000 H13=0.000000 H21=0.000000 H22=1.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=7
#exec MESH C3D_R_BONEADJ MESH=Bashir BONE=Thumb2-L R11=-0.051017 R12=0.997209 R13=0.054542 R21=-0.717471 R22=-0.074587 R23=0.692584 R31=0.694719 R32=-0.003799 R33=0.719272 R41=0.000000 R42=-0.000000 R43=1.639604 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Bashir BONE=Thumb1-R H11=0.422619 H12=0.906309 H13=0.000000 H21=-0.906309 H22=0.422619 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Bashir BONE=Thumb1-R R11=0.929181 R12=-0.140296 R13=0.342015 R21=0.084719 R22=0.981393 R23=0.172409 R31=-0.359833 R32=-0.131221 R33=0.923762 R41=-1.708165 R42=-0.046839 R43=1.259526 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Bashir BONE=Thumb2-R H11=0.984808 H12=-0.173648 H13=0.000000 H21=0.173648 H22=0.984808 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Bashir BONE=Thumb2-R R11=0.025565 R12=-0.989751 R13=-0.140519 R21=0.895644 R22=0.085114 R23=-0.436558 R31=0.444043 R32=-0.114693 R33=0.888637 R41=0.000000 R42=-0.000000 R43=1.639603 RFLAG=4

#exec MESH NOTIFY MESH=Bashir SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Bashir SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Bashir SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Bashir SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Bashir SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Bashir SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Bashir SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Bashir SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Bashir SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Bashir SEQ=runr				TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-Bas : Work, Begin   :"$Self);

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
	dlog("AI-Bas : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
