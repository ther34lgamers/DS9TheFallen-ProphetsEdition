

//=============================================================================
//
//	DS9_FemaleEnsign1
//
//=============================================================================

class DS9_FemaleEnsign1 expands DS9_FemaleEnsign;


//=============================================================================
//
//	Resources
//
//=============================================================================
// Model Data
#exec MESH C3DIMPORT	MESH=FemaleEnsign1	C3DFILE=MODELS\DS9_Female_Ensign_1.c3d CHARSCALE=99
#exec MESH C3DALTMESH	MESH=FemaleEnsign1	ALTMESH=shared.FeMale
#exec MESH C3DALTMESH	MESH=FemaleEnsign1	ALTMESH=shared.Male

// animation triggers
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=ActivateCard		TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=ActivateCard		TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=runr				TIME=0.99	FUNCTION=FootStep

#exec MESH NOTIFY MESH=FemaleEnsign1 SEQ=FirePhaser			TIME=0.10	FUNCTION=FirePhaser


var(AI_MeleeCombat)	int		PunchDamage;
var(AI_MeleeCombat) int		PunchMomentum;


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
