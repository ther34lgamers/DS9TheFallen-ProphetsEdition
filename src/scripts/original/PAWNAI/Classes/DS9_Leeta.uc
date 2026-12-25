

//*****************************************************************************
//*****************************************************************************
//
//	DS9_Leeta.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_Leeta expands DS9_FriendlyAI;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=Leeta		C3DFILE=MODELS\Leeta.c3d CHARSCALE=98
#exec MESH C3DALTMESH	MESH=Leeta		ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=Leeta		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Leeta BONE=Thumb1-L H11=-0.087156 H12=-0.996196 H13=0.000000 H21=0.996196 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Leeta BONE=Thumb1-L R11=0.270611 R12=0.237686 R13=-0.932888 R21=-0.948820 R22=0.229756 R23=-0.216695 R31=0.162830 R32=0.943780 R33=0.287694 R41=-0.645807 R42=0.366012 R43=0.805841 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Leeta BONE=Thumb2-L H11=0.173648 H12=-0.984809 H13=0.000000 H21=0.984809 H22=0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Leeta BONE=Thumb2-L R11=-0.373064 R12=0.881311 R13=-0.290034 R21=-0.906619 R22=-0.279847 R23=0.315807 R31=0.197158 R32=0.380765 R33=0.903409 R41=0.000000 R42=0.000000 R43=2.198834 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Leeta BONE=Thumb1-R H11=0.342021 H12=0.939695 H13=0.000000 H21=-0.939695 H22=0.342021 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Leeta BONE=Thumb1-R R11=0.881146 R12=-0.224126 R13=0.416400 R21=0.255962 R22=0.966469 R23=-0.021442 R31=-0.397624 R32=0.125472 R33=0.908951 R41=-0.771749 R42=-0.614782 R43=0.504319 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Leeta BONE=Thumb2-R H11=-0.087156 H12=0.996195 H13=0.000000 H21=-0.996195 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Leeta BONE=Thumb2-R R11=0.171116 R12=-0.954528 R13=-0.244139 R21=0.801905 R22=0.278897 R23=-0.528366 R31=0.572429 R32=-0.105364 R33=0.813158 R41=0.000000 R42=-0.000000 R43=2.198834 RFLAG=4

#exec MESH NOTIFY MESH=Leeta SEQ=ActivateCard	TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Leeta SEQ=ActivateCard	TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Leeta SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Leeta SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Leeta SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Leeta SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Leeta SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Leeta SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Leeta SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runb			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runb			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runf			TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runf			TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runl			TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runl			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runr			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Leeta SEQ=runr			TIME=0.99	FUNCTION=FootStep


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
////////////////////////////////////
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
	dlog("AI-Leeta : Work, Begin   :"$Self);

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
	dlog("AI-Leeta : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
