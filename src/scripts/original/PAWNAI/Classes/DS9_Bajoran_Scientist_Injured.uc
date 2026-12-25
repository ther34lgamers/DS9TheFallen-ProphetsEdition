
//=============================================================================
//
//	DS9_Bajoran_Scientist_Injured
//
//=============================================================================

class DS9_Bajoran_Scientist_Injured expands DS9_FriendlyAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=BajScientistInjured	C3DFILE=MODELS\DS9_BajorianScientistInjured.c3d CHARSCALE=98
#exec MESH C3DALTMESH	MESH=BajScientistInjured	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=BajScientistInjured BONE=Thumb1-L H11=-0.000000 H12=-1.000001 H13=0.000000 H21=1.000001 H22=-0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajScientistInjured BONE=Thumb1-L R11=0.238461 R12=-0.169824 R13=-0.956190 R21=-0.891042 R22=-0.429848 R23=-0.145871 R31=-0.386242 R32=0.886787 R33=-0.253821 R41=0.227727 R42=1.142918 R43=3.003265 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajScientistInjured BONE=Thumb2-L H11=0.906308 H12=-0.422618 H13=0.000000 H21=0.422618 H22=0.906308 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajScientistInjured BONE=Thumb2-L R11=-0.068923 R12=0.903402 R13=0.423223 R21=-0.996199 R22=-0.084987 R23=0.019178 R31=0.053294 R32=-0.420292 R33=0.905823 R41=0.000000 R42=-0.000000 R43=1.879611 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=BajScientistInjured BONE=Thumb1-R H11=-0.342021 H12=0.939693 H13=0.000000 H21=-0.939693 H22=-0.342021 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajScientistInjured BONE=Thumb1-R R11=0.974865 R12=-0.217680 R13=0.047837 R21=0.189937 R22=0.923731 R23=0.332686 R31=-0.116607 R32=-0.315231 R33=0.941842 R41=-2.492192 R42=0.195886 R43=1.795350 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajScientistInjured BONE=Thumb2-R H11=0.996195 H12=0.087156 H13=0.000000 H21=-0.087156 H22=0.996195 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajScientistInjured BONE=Thumb2-R R11=0.184086 R12=-0.906852 R13=0.379123 R21=0.931768 R22=0.038205 R23=-0.361041 R31=0.312927 R32=0.419717 R33=0.852007 R41=-0.000000 R42=-0.000000 R43=1.879611 RFLAG=4

#exec MESH NOTIFY MESH=BajScientistInjured SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=BajScientistInjured SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=BajScientistInjured SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajScientistInjured SEQ=runr					TIME=0.99	FUNCTION=FootStep

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var (AI_MeleeCombat) int	PunchDamage;
var (AI_MeleeCombat) int	PunchMomentum;


function PostBeginPlay()
{
	Extents.X = 10;
	Extents.Y = 10;
	Extents.Z = 10;

	AltExtents.X = 10;
	AltExtents.Y = 10;
	AltExtents.Z = 10;

	Super.PostBeginPlay();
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
	dlog("AI-BSI : Attack, Begin   :"$Self);

	GotoState('Cowering','Begin');
}


//=============================================================================
//	General Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseLeader
//	Purpose:		To Choose A Leader among a group of attackers
//	Parameters:		none
//	Return Val:		none
//	Date:			8/30/99
//	Version:		1.0
//	NOTE:			this should handle all cases
//					1) if the pawn is the only entry in the enemy list he becomes the leader
//					2) as each item is added to the enemy list of the enemy they check the first entry
//						and get the leadership info from them
//					so by default the first one on the scene becomes the leader, and all later additions
//					will follow that one
////////////////////////////////////////////////////////////////////////////////////
function ChooseLeader( float Radius )
{
}




//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
