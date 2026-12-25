//=============================================================================
// DS9_KiraEVA.
//=============================================================================
class DS9_KiraEVA expands CTV_Female;

//
// import the mesh & animations
//
#exec MESH C3DIMPORT MESH=DS9_KiraEVA C3DFILE=MODELS\DS9_Kira_EVA.c3d CHARSCALE=98
#exec MESH C3DALTMESH MESH=DS9_KiraEVA ALTMESH=shared.Female
#exec MESH C3DALTMESH MESH=DS9_KiraEVA ALTMESH=shared.Male


#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runf TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runf TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runb TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runb TIME=0.88 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runl TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runl TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runr TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=runr TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkf TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkf TIME=0.76 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkb TIME=0.23 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkb TIME=0.70 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkl TIME=0.57 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkl TIME=0.96 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkr TIME=0.52 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=walkr TIME=0.95 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=dodgel TIME=0.72 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=dodgel TIME=0.82 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=dodger TIME=0.61 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=dodger TIME=0.77 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkb TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkf TIME=0.31 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkl TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkl TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkr TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchwalkr TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=climbd TIME=0.50 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=climbd TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=climbu TIME=0.45 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=climbu TIME=0.01 FUNCTION=FootStep
/*
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawlb TIME=0.51 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawlb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawlf TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawlf TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawll TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawll TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawlr TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crawlr TIME=0.01 FUNCTION=FootStep
*/

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakb TIME=0.32 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakb TIME=0.85 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakf TIME=0.40 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakl TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakl TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakr TIME=0.36 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=sneakr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wadeb TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wadeb TIME=0.71 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wadef TIME=0.19 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wadef TIME=0.81 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wadel TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wadel TIME=0.78 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wader TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=wader TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=turnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=turnr TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchturnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=crchturnr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ledgel TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ledgel TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ledgel TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ledger TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ledger TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ledger TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=death1 TIME=0.43 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=death1 TIME=0.64 FUNCTION=BodyFall

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=jump TIME=0.77 FUNCTION=ApplyJumpVelocity

#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateCard		TIME=0.55 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateCon			TIME=0.42 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateConMulti	TIME=0.17 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateConMulti	TIME=0.55 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateConMulti	TIME=0.86 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateWall		TIME=0.45 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateWallMulti	TIME=0.12 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateWallMulti	TIME=0.38 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateWallMulti	TIME=0.64 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=ActivateWallMulti	TIME=0.88 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=Pickup				TIME=0.49 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraEVA SEQ=Push					TIME=0.27 FUNCTION=PlayActivateSound

//=============================================================================

function PostBeginPlay()
{
	FliTexture'EVA_Suit_Flick'.Mode = Play_Loop;
	FliTexture'EVA_Suit_Flick'.Rate = 0.125;
	MultiSkins[2] = texture'EVA_Suit_Flick';
	Super.PostBeginPlay();
}

