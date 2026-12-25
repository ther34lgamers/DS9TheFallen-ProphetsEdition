
//=============================================================================
//
//	DS9_Klingon2.uc
//
//=============================================================================

class DS9_Klingon2 expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=klingon2		C3DFILE=MODELS\DS9_Klingon2.c3d CHARSCALE=89
#exec MESH C3DALTMESH	MESH=klingon2		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=klingon2 BONE=Thumb1-L H11=0.000000 H12=1.000001 H13=0.000000 H21=-1.000001 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon2 BONE=Thumb1-L R11=-0.137698 R12=0.323816 R13=-0.936048 R21=-0.960207 R22=-0.275488 R23=0.045950 R31=-0.242990 R32=0.905126 R33=0.348864 R41=0.453205 R42=0.768635 R43=2.072308 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=klingon2 BONE=Thumb2-L H11=-0.342020 H12=-0.939694 H13=0.000000 H21=0.939694 H22=-0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon2 BONE=Thumb2-L R11=0.210348 R12=0.919844 R13=0.331127 R21=-0.880912 R22=0.031448 R23=0.472237 R31=0.423970 R32=-0.391027 R33=0.816915 R41=0.000000 R42=0.000000 R43=2.452309 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=klingon2 BONE=Thumb1-R H11=0.087155 H12=-0.996196 H13=0.000000 H21=0.996196 H22=0.087155 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon2 BONE=Thumb1-R R11=0.859488 R12=0.046725 R13=0.509050 R21=-0.119198 R22=0.986699 R23=0.110690 R31=-0.497099 R32=-0.155811 R33=0.853611 R41=-2.337008 R42=0.016950 R43=1.564505 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=klingon2 BONE=Thumb2-R H11=-0.087156 H12=0.996196 H13=0.000000 H21=-0.996196 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=klingon2 BONE=Thumb2-R R11=-0.028117 R12=-0.974223 R13=0.223843 R21=0.585763 R22=-0.197514 R23=-0.786051 R31=0.809999 R32=0.109017 R33=0.576213 R41=-0.000000 R42=-0.000000 R43=2.452308 RFLAG=4

#exec MESH NOTIFY MESH=Klingon2 SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Klingon2 SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Klingon2 SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon2 SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon2 SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon2 SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon2 SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Klingon2 SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Klingon2 SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Klingon2 SEQ=runr				TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-Klingon2 : Work, Begin   :"$Self);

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
	dlog("AI-Klingon2 : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
