
//=============================================================================
//
//	DS9_Obsidian_FeMale.
//
//=============================================================================

class DS9_Obsidian_FeMale expands DS9_ObsidianOrderScientist;


//=============================================================================
//
//	Resources
//
//=============================================================================
#exec MESH C3DIMPORT	MESH=Obsidian_FeMale	C3DFILE=MODELS\ds9_Obsidian_Female.c3d CHARSCALE=98
#exec MESH C3DALTMESH	MESH=Obsidian_FeMale	ALTMESH=shared.Female
#exec MESH C3DALTMESH	MESH=Obsidian_FeMale	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Obsidian_FeMale BONE=Thumb1-L H11=-0.173648 H12=-0.984809 H13=0.000000 H21=0.984809 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_FeMale BONE=Thumb1-L R11=-0.053310 R12=0.030321 R13=-0.998120 R21=-0.972263 R22=-0.229539 R23=0.044956 R31=-0.227745 R32=0.972828 R33=0.041716 R41=-0.266014 R42=1.087582 R43=1.485324 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Obsidian_FeMale BONE=Thumb2-L H11=-0.422618 H12=-0.906308 H13=0.000000 H21=0.906308 H22=-0.422618 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_FeMale BONE=Thumb2-L R11=0.192679 R12=0.957246 R13=0.215778 R21=-0.977235 R22=0.167285 R23=0.130504 R31=0.088828 R32=-0.236011 R33=0.967683 R41=-0.000000 R42=0.000000 R43=1.403242 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Obsidian_FeMale BONE=Thumb1-R H11=-0.258820 H12=0.965927 H13=0.000000 H21=-0.965927 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_FeMale BONE=Thumb1-R R11=0.862286 R12=-0.309026 R13=0.401250 R21=0.058336 R22=0.847612 R23=0.527435 R31=-0.503086 R32=-0.431384 R33=0.748897 R41=-1.396494 R42=-0.442492 R43=1.123634 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Obsidian_FeMale BONE=Thumb2-R H11=-0.500001 H12=0.866027 H13=0.000000 H21=-0.866027 H22=-0.500001 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_FeMale BONE=Thumb2-R R11=0.352476 R12=-0.771223 R13=0.530081 R21=0.836971 R22=0.006407 R23=-0.547217 R31=0.418630 R32=0.636541 R33=0.647748 R41=-0.000000 R42=-0.000000 R43=1.403239 RFLAG=4

#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=BlownF		TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=BlownB		TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=BlownR		TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=BlownL		TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=Death2		TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=Death1		TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkb		TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkb		TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkf		TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkf		TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkl		TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkl		TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkr		TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=walkr		TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runb			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runb			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runf			TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runf			TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runl			TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runl			TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runr			TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_FeMale SEQ=runr			TIME=0.99	FUNCTION=FootStep

var localized string TricorderSub2b;
var string HeldItemName;

/*****************************************************************************
  FUNCTION:     GetHeldItemName
*****************************************************************************/
function string GetHeldItemName()
{
	local inventory temp;
	local string theName;
	if( DropWhenKilled != None )
	{
		temp = Spawn( DropWhenKilled );
		if( temp != None )
		{
			theName = temp.GetTricorderText( 1 );
			temp.Destroy();
			return theName;
		}
		else
			log( "Failed to spawn temp: " $ DropWhenKilled );
	}
	return TricorderSub2b;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	HeldItemName = GetHeldItemName();
	Super.PostBeginPlay();
}


/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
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
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2 $ " " $ HeldItemName;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
