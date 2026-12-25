

//=============================================================================
//
//	DS9_MaleEnsign1
//
//=============================================================================

class DS9_MaleEnsign1 expands DS9_MaleEnsign;


//=============================================================================
//
//	Resources
//
//=============================================================================
// Model Data
#exec MESH C3DIMPORT	MESH=MaleEnsign1	C3DFILE=MODELS\DS9_MaleEnsign1.c3d CHARSCALE=89
#exec MESH C3DALTMESH	MESH=MaleEnsign1	ALTMESH=shared.Male

// animation triggers
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=runr					TIME=0.99	FUNCTION=FootStep

#exec MESH NOTIFY MESH=MaleEnsign1 SEQ=FirePhaser			TIME=0.10	FUNCTION=FirePhaser

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat)	int		PunchDamage;
var(AI_MeleeCombat) int		PunchMomentum;


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
