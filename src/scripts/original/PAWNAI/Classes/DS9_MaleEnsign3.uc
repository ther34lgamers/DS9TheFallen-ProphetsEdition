

//=============================================================================
//
//	DS9_MaleEnsign3
//
//=============================================================================

class DS9_MaleEnsign3 expands DS9_MaleEnsign;


//=============================================================================
//
//	Resources
//
//=============================================================================
// Model Data
#exec MESH C3DIMPORT	MESH=MaleEnsign3	C3DFILE=MODELS\DS9_MaleEnsign3.c3d CHARSCALE=91
#exec MESH C3DALTMESH	MESH=MaleEnsign3	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=MaleEnsign3 BONE=Thumb1-L H11=-0.087156 H12=0.996195 H13=0.000000 H21=-0.996195 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign3 BONE=Thumb1-L R11=-0.027752 R12=0.459264 R13=-0.887867 R21=-0.974829 R22=-0.209003 R23=-0.077640 R31=-0.221224 R32=0.863363 R33=0.453504 R41=0.321928 R42=0.618500 R43=1.382815 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=MaleEnsign3 BONE=Thumb2-L H11=-0.258820 H12=-0.965928 H13=0.000000 H21=0.965928 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign3 BONE=Thumb2-L R11=0.272459 R12=0.903519 R13=0.330799 R21=-0.777238 R22=0.004013 R23=0.629200 R31=0.567165 R32=-0.428539 R33=0.703337 R41=0.000000 R42=0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=MaleEnsign3 BONE=Thumb1-R H11=-0.258819 H12=-0.965926 H13=0.000000 H21=0.965926 H22=-0.258819 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign3 BONE=Thumb1-R R11=0.903333 R12=-0.106941 R13=0.415436 R21=0.013105 R22=0.974872 R23=0.222456 R31=-0.428779 R32=-0.195504 R33=0.882022 R41=-1.339132 R42=0.395465 R43=0.960064 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=MaleEnsign3 BONE=Thumb2-R H11=0.087156 H12=0.996196 H13=0.000000 H21=-0.996196 H22=0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=MaleEnsign3 BONE=Thumb2-R R11=0.171631 R12=-0.925370 R13=0.337991 R21=0.935985 R22=0.046122 R23=-0.349014 R31=0.307378 R32=0.376255 R33=0.874044 R41=-0.000000 R42=0.000000 R43=2.452310 RFLAG=4

// animation triggers
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=ActivateCard			TIME=0.05	FUNCTION=CreateCard
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=ActivateCard			TIME=0.50	FUNCTION=HoldCard

#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=TricorderScanLoop	TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=TricorderScan1		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=TricorderScan2		TIME=0.10	FUNCTION=PlayTricorderScanSound
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=TricorderIdle		TIME=0.10	FUNCTION=PlayTricorderScanSound

#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=runr					TIME=0.99	FUNCTION=FootStep

#exec MESH NOTIFY MESH=MaleEnsign3 SEQ=FirePhaser			TIME=0.10	FUNCTION=FirePhaser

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
