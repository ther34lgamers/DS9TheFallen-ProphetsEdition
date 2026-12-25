
//=============================================================================
//
//	DS9_Vorta_FeMale.uc
//
//=============================================================================

class DS9_Vorta_FeMale expands DS9_Vorta;

     
//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=VortaFeMale		C3DFILE=MODELS\DS9_Vorta_FeMale.c3d CHARSCALE=96
#exec MESH C3DALTMESH	MESH=VortaFeMale		ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=VortaFeMale		ALTMESH=shared.Male

#exec MESH NOTIFY MESH=VortaFeMale SEQ=Fire				TIME=0.05	FUNCTION=FirePsychicBlast
#exec MESH NOTIFY MESH=VortaFeMale SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=VortaFeMale SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=VortaFeMale SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaFeMale SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaFeMale SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaFeMale SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaFeMale SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=VortaFeMale SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=VortaFeMale SEQ=runr				TIME=0.99	FUNCTION=FootStep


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
