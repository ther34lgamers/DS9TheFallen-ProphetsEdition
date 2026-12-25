//=============================================================================
// CIN_SiskoEVA2Hand.
//=============================================================================
class CIN_SiskoEVA2Hand expands CIN_Player;

#exec MESH C3DIMPORT	MESH=DS9_SiskoEVA2Hand   C3DFILE=MODELS\DS9_Sisko_EVA.c3d CHARSCALE=98
#exec MESH C3DALTMESH	MESH=DS9_SiskoEVA2Hand	ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=DS9_SiskoEVA2Hand	ALTMESH=shared.Male

#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon

#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA2Hand SEQ=runr				TIME=0.99	FUNCTION=FootStep

