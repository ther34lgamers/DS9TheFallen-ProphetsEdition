//=============================================================================
// DS9_SiskoEVA.
//=============================================================================
class DS9_SiskoEVA expands CTV_Male;

#exec MESH C3DIMPORT MESH=DS9_SiskoEVA C3DFILE=MODELS\DS9_Sisko_EVA.c3d CHARSCALE=97
#exec MESH C3DALTMESH MESH=DS9_SiskoEVA ALTMESH=shared.Male

//
// footfall timing for animations in file DS9_SiskoEVA.c3d dated 02/09/99
//
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runf TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runf TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runb TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runb TIME=0.88 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runl TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runl TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runr TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=runr TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkf TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkf TIME=0.76 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkb TIME=0.23 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkb TIME=0.70 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkl TIME=0.57 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkl TIME=0.96 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkr TIME=0.52 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=walkr TIME=0.95 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=dodgel TIME=0.72 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=dodgel TIME=0.82 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=dodger TIME=0.61 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=dodger TIME=0.77 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkb TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkf TIME=0.31 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkl TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkl TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkr TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchwalkr TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=climbd TIME=0.50 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=climbd TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=climbu TIME=0.45 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=climbu TIME=0.01 FUNCTION=FootStep
/*
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawlb TIME=0.51 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawlb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawlf TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawlf TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawll TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawll TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawlr TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crawlr TIME=0.01 FUNCTION=FootStep
*/

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakb TIME=0.32 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakb TIME=0.85 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakf TIME=0.40 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakl TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakl TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakr TIME=0.36 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=sneakr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wadeb TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wadeb TIME=0.71 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wadef TIME=0.19 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wadef TIME=0.81 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wadel TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wadel TIME=0.78 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wader TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=wader TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=turnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=turnr TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchturnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=crchturnr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ledgel TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ledgel TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ledgel TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ledger TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ledger TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ledger TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=death1 TIME=0.43 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=death1 TIME=0.64 FUNCTION=BodyFall

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=jump TIME=0.77 FUNCTION=ApplyJumpVelocity

#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateCard		TIME=0.55 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateCon		TIME=0.42 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateConMulti	TIME=0.17 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateConMulti	TIME=0.55 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateConMulti	TIME=0.86 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateWall		TIME=0.45 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateWallMulti	TIME=0.12 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateWallMulti	TIME=0.38 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateWallMulti	TIME=0.64 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=ActivateWallMulti	TIME=0.88 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA SEQ=Pickup				TIME=0.49 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_SiskoEVA	SEQ=Push				TIME=0.27 FUNCTION=PlayActivateSound

#exec TEXTURE IMPORT NAME=EVA_Suit_Flick FILE=Textures\EVAP.flc

//=============================================================================

function PostBeginPlay()
{
	FliTexture'EVA_Suit_Flick'.Mode = Play_Loop;
	FliTexture'EVA_Suit_Flick'.Rate = 0.125;
	MultiSkins[2] = texture'EVA_Suit_Flick';
	Super.PostBeginPlay();
}

