
//=============================================================================
//
//	DS9_OBrien
//
//=============================================================================

class DS9_OBrien expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=OBrien	C3DFILE=MODELS\DS9_OBrien.c3d CHARSCALE=90
#exec MESH C3DALTMESH	MESH=OBrien	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=OBrien BONE=Thumb1-L H11=0.087155 H12=-0.996196 H13=0.000000 H21=0.996196 H22=0.087155 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=OBrien BONE=Thumb1-L R11=0.120567 R12=0.327724 R13=-0.937051 R21=-0.917512 R22=-0.323590 R23=-0.231225 R31=-0.378998 R32=0.887631 R33=0.261677 R41=-0.035953 R42=1.160816 R43=2.766947 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=OBrien BONE=Thumb2-L H11=0.965926 H12=-0.258819 H13=0.000000 H21=0.258819 H22=0.965926 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=OBrien BONE=Thumb2-L R11=-0.182448 R12=0.901746 R13=0.391881 R21=-0.949436 R22=-0.265161 R23=0.168126 R31=0.255519 R32=-0.341391 R33=0.904525 R41=0.000000 R42=0.000000 R43=1.663460 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=OBrien BONE=Thumb1-R H11=0.000000 H12=1.000002 H13=0.000000 H21=-1.000002 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=OBrien BONE=Thumb1-R R11=0.940454 R12=-0.239765 R13=0.241027 R21=0.151434 R22=0.930190 R23=0.334441 R31=-0.304383 R32=-0.278022 R33=0.911094 R41=-2.669188 R42=0.014410 R43=1.622395 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=OBrien BONE=Thumb2-R H11=0.984809 H12=-0.173648 H13=0.000000 H21=0.173648 H22=0.984809 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=OBrien BONE=Thumb2-R R11=0.379009 R12=-0.912601 R13=0.153353 R21=0.921791 R22=0.386925 R23=0.024396 R31=-0.081600 R32=0.132113 R33=0.987871 R41=-0.000000 R42=0.000000 R43=1.663461 RFLAG=4

#exec MESH NOTIFY MESH=OBrien SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=OBrien SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=OBrien SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=OBrien SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=OBrien SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=OBrien SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=OBrien SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=OBrien SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=OBrien SEQ=walkb					TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkb					TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkf					TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkf					TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkl					TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkl					TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkr					TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=walkr					TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=OBrien SEQ=runr					TIME=0.99	FUNCTION=FootStep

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
	dlog("AI-OBrien : Work, Begin   :"$Self);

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
	dlog("AI-OBrien : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
