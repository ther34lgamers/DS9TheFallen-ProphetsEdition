
//=============================================================================
//
//	DS9_Vorta_Weyoun.uc
//
//=============================================================================

class DS9_Vorta_Weyoun expands DS9_Vorta;

     
//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=VortaWeyoun		C3DFILE=MODELS\DS9_Vorta_Weyoun.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=VortaWeyoun		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=VortaWeyoun BONE=Thumb1-L H11=-0.087156 H12=0.996196 H13=0.000000 H21=-0.996196 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaWeyoun BONE=Thumb1-L R11=-0.221675 R12=0.173285 R13=-0.959602 R21=-0.974016 R22=0.007507 R23=0.226360 R31=0.046429 R32=0.984844 R33=0.167117 R41=0.008002 R42=0.487215 R43=2.539723 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=VortaWeyoun BONE=Thumb2-L H11=-0.087156 H12=-0.996195 H13=0.000000 H21=0.996195 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaWeyoun BONE=Thumb2-L R11=0.055064 R12=0.994624 R13=-0.087718 R21=-0.801894 R22=0.096396 R23=0.589641 R31=0.594927 R32=0.037872 R33=0.802888 R41=-0.000000 R42=-0.000000 R43=2.445788 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=VortaWeyoun BONE=Thumb1-R H11=-0.087156 H12=-0.996196 H13=0.000000 H21=0.996196 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaWeyoun BONE=Thumb1-R R11=0.887308 R12=-0.138693 R13=0.439867 R21=0.131450 R22=0.990223 R23=0.047060 R31=-0.442085 R32=0.016064 R33=0.896850 R41=-2.495738 R42=0.018675 R43=0.674223 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=VortaWeyoun BONE=Thumb2-R H11=-0.258820 H12=0.965927 H13=0.000000 H21=-0.965927 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaWeyoun BONE=Thumb2-R R11=0.190346 R12=-0.978063 R13=-0.084650 R21=0.817108 R22=0.205634 R23=-0.538566 R31=0.544158 R32=0.033346 R33=0.838321 R41=-0.000000 R42=-0.000000 R43=2.445789 RFLAG=4

#exec MESH NOTIFY MESH=VortaWeyoun SEQ=Fire			TIME=0.05	FUNCTION=FirePsychicBlast

#exec MESH NOTIFY MESH=VortaWeyoun SEQ=BlownF		TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=BlownB		TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=BlownR		TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=BlownL		TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=VortaWeyoun SEQ=ActivateCard TIME=0.1	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=ActivateCard TIME=0.5	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkb		TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkb		TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkf		TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkf		TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkl		TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkl		TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkr		TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=walkr		TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runb			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runb			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runf			TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runf			TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runl			TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runl			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runr			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaWeyoun SEQ=runr			TIME=0.99	FUNCTION=FootStep


//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Super.PostBeginPlay();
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
