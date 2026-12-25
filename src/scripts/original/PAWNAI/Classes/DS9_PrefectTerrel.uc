
//=============================================================================
//
//	DS9_PrefectTerrel.
//
//=============================================================================
class DS9_PrefectTerrel expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
#exec MESH C3DIMPORT	MESH=PrefectTerrel		C3DFILE=MODELS\ds9_Prefect_Terrel.c3d CHARSCALE=96
#exec MESH C3DALTMESH	MESH=PrefectTerrel		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=PrefectTerrel BONE=Thumb1-L H11=0.087156 H12=-0.996201 H13=0.000000 H21=0.996201 H22=0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrefectTerrel BONE=Thumb1-L R11=0.302192 R12=0.320780 R13=-0.897661 R21=-0.953118 R22=0.117730 R23=-0.278789 R31=0.016251 R32=0.939819 R33=0.341314 R41=-0.748676 R42=0.404992 R43=1.090731 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=PrefectTerrel BONE=Thumb2-L H11=0.173648 H12=-0.984809 H13=0.000000 H21=0.984809 H22=0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrefectTerrel BONE=Thumb2-L R11=-0.140138 R12=0.983384 R13=-0.115472 R21=-0.911119 R22=-0.082419 R23=0.403835 R31=0.387607 R32=0.161801 R33=0.907516 R41=-0.000000 R42=-0.000000 R43=2.248268 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=PrefectTerrel BONE=Thumb1-R H11=0.087156 H12=0.996197 H13=0.000000 H21=-0.996197 H22=0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrefectTerrel BONE=Thumb1-R R11=0.777435 R12=-0.122716 R13=0.616906 R21=0.230293 R22=0.968233 R23=-0.097617 R31=-0.585318 R32=0.217956 R33=0.780983 R41=-1.050174 R42=-0.787565 R43=0.848137 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=PrefectTerrel BONE=Thumb2-R H11=-0.087156 H12=0.996197 H13=0.000000 H21=-0.996197 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=PrefectTerrel BONE=Thumb2-R R11=-0.119472 R12=-0.934674 R13=-0.334843 R21=0.672762 R22=0.171815 R23=-0.719638 R31=0.730155 R32=-0.311245 R33=0.608281 R41=-0.000000 R42=0.000000 R43=2.248267 RFLAG=4

#exec MESH NOTIFY MESH=PrefectTerrel SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=PrefectTerrel SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=PrefectTerrel SEQ=runr				TIME=0.99	FUNCTION=FootStep

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat) int		PunchDamage;
var(AI_MeleeCombat) int		PunchMomentum;

// localized string data
var	localized		string	TricorderSub1b;
var	localized		string	TricorderSub2b;
var	localized		string	TricorderSub3b;



//=============================================================================
//
//	Function Definitions
//
//=============================================================================
function ChooseLeader( float Radius )
{
}

//*****************************************************************************
//  GetTricorderText
//******************************************************************************
function String GetTricorderText( int Line )
{
	local int missionLevel;

	missionLevel = GetMissionLevel();

	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			return TricorderBig2;
			break;
		case 4:
			if( missionLevel < 4 )
				return TricorderSub1;
			else
				return TricorderSub1b;
			break;
		case 5:
			if( missionLevel < 4 )
				return TricorderSub2;
			else
				return TricorderSub2b;
			break;
		case 6:
			if( missionLevel < 4 )
				return TricorderSub3;
			else
				return TricorderSub3b;
			break;	
	}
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
	dlog("AI-PT : Work, Begin   :"$Self);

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
	dlog("AI-PT : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
