//=============================================================================
// DS9_Sisko.
//=============================================================================
class DS9_Sisko expands CTV_Male;

#exec AUDIO IMPORT NAME=TempTalk FILE=Sounds\t_sisko01.wav

#exec MESH C3DIMPORT MESH=DS9_Sisko C3DFILE=MODELS\DS9_Sisko.c3d CHARSCALE=100
#exec MESH C3DALTMESH MESH=DS9_Sisko ALTMESH=shared.Male


//
// footfall timing for animations in file DS9_Sisko.c3d dated 02/09/99
//
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runf TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runf TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runb TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runb TIME=0.88 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runl TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runl TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runr TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=runr TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkf TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkf TIME=0.76 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkb TIME=0.23 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkb TIME=0.70 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkl TIME=0.57 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkl TIME=0.96 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkr TIME=0.52 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=walkr TIME=0.95 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=dodgel TIME=0.72 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=dodgel TIME=0.82 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=dodger TIME=0.61 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=dodger TIME=0.77 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkb TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkf TIME=0.31 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkl TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkl TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkr TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchwalkr TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=climbd TIME=0.50 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=climbd TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=climbu TIME=0.45 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=climbu TIME=0.01 FUNCTION=FootStep
/*
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawlb TIME=0.51 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawlb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawlf TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawlf TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawll TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawll TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawlr TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crawlr TIME=0.01 FUNCTION=FootStep
*/

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakb TIME=0.32 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakb TIME=0.85 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakf TIME=0.40 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakl TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakl TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakr TIME=0.36 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=sneakr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wadeb TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wadeb TIME=0.71 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wadef TIME=0.19 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wadef TIME=0.81 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wadel TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wadel TIME=0.78 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wader TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=wader TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=turnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=turnr TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchturnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=crchturnr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ledgel TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ledgel TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ledgel TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ledger TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ledger TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ledger TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=death1 TIME=0.43 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=death1 TIME=0.64 FUNCTION=BodyFall

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=jump TIME=0.77 FUNCTION=ApplyJumpVelocity

#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateCard		TIME=0.55 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateCon		TIME=0.42 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateConMulti	TIME=0.17 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateConMulti	TIME=0.55 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateConMulti	TIME=0.86 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateWall		TIME=0.45 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateWallMulti	TIME=0.12 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateWallMulti	TIME=0.38 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateWallMulti	TIME=0.64 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=ActivateWallMulti	TIME=0.88 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=Pickup				TIME=0.49 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_Sisko SEQ=Push				TIME=0.27 FUNCTION=PlayActivateSound

//=============================================================================

/*
function PlayLocalPunch( bool Left )
{
	if ( Left )
		C3DPlayAnim( 'UpperTorso', 'MelPnchL', true, 1.0, 0.1, 'Bip01_Spine1', true, false, false );
	else
		C3DPlayAnim( 'UpperTorso', 'MelPnchR', true, 1.0, 0.1, 'Bip01_Spine1', true, false, false );
}
*/

