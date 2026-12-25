
//=============================================================================
//
//	DS9_Vorta_Male.uc
//
//=============================================================================

class DS9_Vorta_Male expands DS9_Vorta;

     
//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=VortaMale			C3DFILE=MODELS\DS9_Vorta_Male.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=VortaMale			ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=VortaMale BONE=Thumb1-L H11=-0.173649 H12=0.984809 H13=0.000000 H21=-0.984809 H22=-0.173649 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaMale BONE=Thumb1-L R11=-0.335513 R12=0.078420 R13=-0.938768 R21=-0.838145 R22=-0.479782 R23=0.259472 R31=-0.430055 R32=0.873877 R33=0.226700 R41=0.339304 R42=0.837406 R43=2.311314 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=VortaMale BONE=Thumb2-L H11=-0.342021 H12=-0.939694 H13=0.000000 H21=0.939694 H22=-0.342021 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaMale BONE=Thumb2-L R11=0.539903 R12=0.570973 R13=0.618465 R21=-0.839070 R22=0.423456 R23=0.341545 R31=-0.066880 R32=-0.703336 R33=0.707708 R41=0.000000 R42=0.000000 R43=2.445787 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=VortaMale BONE=Thumb1-R H11=-0.173648 H12=-0.984808 H13=0.000000 H21=0.984808 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaMale BONE=Thumb1-R R11=0.954980 R12=-0.254216 R13=0.153039 R21=0.272022 R22=0.956083 R23=-0.109280 R31=-0.118535 R32=0.145987 R33=0.982177 R41=-2.244358 R42=0.329326 R43=1.006321 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=VortaMale BONE=Thumb2-R H11=-0.087156 H12=0.996195 H13=0.000000 H21=-0.996195 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=VortaMale BONE=Thumb2-R R11=0.030765 R12=-0.961807 R13=-0.272000 R21=0.948844 R22=0.113660 R23=-0.294585 R31=0.314248 R32=-0.249022 R33=0.916098 R41=-0.000000 R42=0.000000 R43=2.445788 RFLAG=4

#exec MESH NOTIFY MESH=VortaMale SEQ=Fire				TIME=0.05	FUNCTION=FirePsychicBlast
#exec MESH NOTIFY MESH=VortaMale SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=VortaMale SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=VortaMale SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaMale SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaMale SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaMale SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaMale SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaMale SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=VortaMale SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaMale SEQ=runr				TIME=0.99	FUNCTION=FootStep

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
