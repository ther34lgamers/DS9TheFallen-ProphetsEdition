
//=============================================================================
//
//	DS9_Obsidian_Male.
//
//=============================================================================

class DS9_Obsidian_Male expands DS9_ObsidianOrderScientist;


//=============================================================================
//
//	Resources
//
//=============================================================================
#exec MESH C3DIMPORT	MESH=Obsidian_Male		C3DFILE=MODELS\DS9_Obsidian_Male.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=Obsidian_Male		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Obsidian_Male BONE=Thumb1-L H11=0.000000 H12=-1.000001 H13=0.000000 H21=1.000001 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Male BONE=Thumb1-L R11=0.071095 R12=0.283110 R13=-0.956450 R21=-0.996364 R22=-0.025005 R23=-0.081463 R31=-0.046979 R32=0.958761 R33=0.280303 R41=-1.208848 R42=-0.700160 R43=1.782355 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Obsidian_Male BONE=Thumb2-L H11=-0.173648 H12=-0.984809 H13=0.000000 H21=0.984809 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Male BONE=Thumb2-L R11=-0.042779 R12=0.998939 R13=0.017165 R21=-0.984759 R22=-0.045058 R23=0.167996 R31=0.168591 R32=-0.009718 R33=0.985638 R41=0.000000 R42=0.000000 R43=2.217267 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Obsidian_Male BONE=Thumb1-R H11=0.422619 H12=0.906311 H13=0.000000 H21=-0.906311 H22=0.422619 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Male BONE=Thumb1-R R11=0.987194 R12=-0.059062 R13=0.148327 R21=0.073904 R22=0.992593 R23=-0.096637 R31=-0.141517 R32=0.106359 R33=0.984226 R41=-1.720746 R42=-1.218119 R43=-0.021356 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Obsidian_Male BONE=Thumb2-R H11=0.000000 H12=1.000000 H13=0.000000 H21=-1.000000 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Male BONE=Thumb2-R R11=-0.047126 R12=-0.981643 R13=-0.184839 R21=0.859240 R22=0.054530 R23=-0.508664 R31=0.509404 R32=-0.182793 R33=0.840891 R41=0.000000 R42=-0.000000 R43=2.217266 RFLAG=4

#exec MESH NOTIFY MESH=Obsidian_Male SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=Obsidian_Male SEQ=BlownF		TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=BlownB		TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=BlownR		TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=BlownL		TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=Death2		TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=Death1		TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkb		TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkb		TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkf		TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkf		TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkl		TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkl		TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkr		TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=walkr		TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runb		TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runb		TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runf		TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runf		TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runl		TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runl		TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runr		TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Male SEQ=runr		TIME=0.99	FUNCTION=FootStep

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
