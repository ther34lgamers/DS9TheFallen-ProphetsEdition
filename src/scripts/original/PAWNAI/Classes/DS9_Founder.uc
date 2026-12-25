
//=============================================================================
//
//	DS9_Founder
//
//=============================================================================

class DS9_Founder expands DS9_PawnAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=Founder	C3DFILE=MODELS\DS9_Founder.c3d CHARSCALE=90
#exec MESH C3DALTMESH	MESH=Founder	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Founder BONE=Thumb1-L H11=0.000000 H12=1.000000 H13=0.000000 H21=-1.000000 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Founder BONE=Thumb1-L R11=0.087895 R12=0.274454 R13=-0.957576 R21=-0.967166 R22=-0.206614 R23=-0.147994 R31=-0.238466 R32=0.939142 R33=0.247282 R41=-0.157716 R42=0.533938 R43=1.823532 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Founder BONE=Thumb2-L H11=-0.173648 H12=-0.984808 H13=0.000000 H21=0.984808 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Founder BONE=Thumb2-L R11=0.132421 R12=0.978335 R13=0.159159 R21=-0.951775 R22=0.080670 R23=0.296006 R31=0.276753 R32=-0.190680 R33=0.941834 R41=0.000000 R42=-0.000000 R43=2.452310 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Founder BONE=Thumb1-R H11=0.707108 H12=-0.707108 H13=0.000000 H21=0.707108 H22=0.707108 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Founder BONE=Thumb1-R R11=0.979964 R12=-0.171064 R13=-0.102203 R21=0.196138 R22=0.918605 R23=0.343122 R31=0.035187 R32=-0.356285 R33=0.933735 R41=-1.628587 R42=-0.373463 R43=0.766394 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Founder BONE=Thumb2-R H11=-0.866026 H12=0.500000 H13=0.000000 H21=-0.500000 H22=-0.866026 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Founder BONE=Thumb2-R R11=0.047543 R12=-0.883646 R13=0.465743 R21=0.996957 R22=0.070849 R23=0.032649 R31=-0.061847 R32=0.462772 R33=0.884320 R41=0.000000 R42=0.000000 R43=2.452308 RFLAG=4

#exec MESH NOTIFY MESH=Founder SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Founder SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Founder SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Founder SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Founder SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Founder SEQ=runr				TIME=0.99	FUNCTION=FootStep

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


//=============================================================================
// Misc	
//=============================================================================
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


//=============================================================================
//	MeleeAttack
//=============================================================================
function MissedEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();

	if ( MeleeProjectile2 != None )
		CTV_MeleeProjectile(MeleeProjectile2).Miss();
}

function PlayMeleeAttack(optional int AttackType)
{
	PlayMeleeGunButt();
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
