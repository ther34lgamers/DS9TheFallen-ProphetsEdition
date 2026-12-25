

//=============================================================================
//
//	DS9_MaleEnsign2
//
//=============================================================================

class DS9_MaleEnsign2 expands DS9_MaleEnsign;


//=============================================================================
//
//	Resources
//
//=============================================================================
// Model Data
#exec MESH C3DIMPORT	MESH=MaleEnsign2	C3DFILE=MODELS\DS9_MaleEnsign2.c3d CHARSCALE=91
#exec MESH C3DALTMESH	MESH=MaleEnsign2	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=MaleEnsign2 BONE=Thumb1-L H11=-0.173649 H12=0.984809 H13=0.000000 H21=-0.984809 H22=-0.173649 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign2 BONE=Thumb1-L R11=-0.113589 R12=0.393674 R13=-0.912207 R21=-0.917047 R22=-0.394805 R23=-0.056192 R31=-0.382264 R32=0.830152 R33=0.405862 R41=0.147204 R42=0.390103 R43=1.349717 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=MaleEnsign2 BONE=Thumb2-L H11=-0.087156 H12=-0.996195 H13=0.000000 H21=0.996195 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign2 BONE=Thumb2-L R11=0.239551 R12=0.884511 R13=0.400325 R21=-0.801873 R22=-0.052220 R23=0.595212 R31=0.547375 R32=-0.463593 R33=0.696753 R41=-0.000000 R42=-0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=MaleEnsign2 BONE=Thumb1-R H11=-0.500000 H12=-0.866026 H13=0.000000 H21=0.866026 H22=-0.500000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign2 BONE=Thumb1-R R11=0.835783 R12=-0.424445 R13=0.348349 R21=0.203065 R22=0.828368 R23=0.522115 R31=-0.510162 R32=-0.365631 R33=0.778513 R41=-1.322223 R42=0.201067 R43=0.740882 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=MaleEnsign2 BONE=Thumb2-R H11=0.173649 H12=0.984810 H13=0.000000 H21=-0.984810 H22=0.173649 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign2 BONE=Thumb2-R R11=0.451875 R12=-0.750087 R13=0.482891 R21=0.821605 R22=0.139049 R23=-0.552844 R31=0.347533 R32=0.646560 R33=0.679105 R41=0.000000 R42=-0.000000 R43=2.452309 RFLAG=4

// animation triggers
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=runr					TIME=0.99	FUNCTION=FootStep

#exec MESH NOTIFY MESH=MaleEnsign2 SEQ=FirePhaser			TIME=0.10	FUNCTION=FirePhaser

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
