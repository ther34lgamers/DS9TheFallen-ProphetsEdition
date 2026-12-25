//=============================================================================
// DS9_KiraCard.
//=============================================================================
class DS9_KiraCard expands CTV_Female;

//
// import the mesh & animations
//
#exec MESH C3DIMPORT MESH=DS9_KiraCard C3DFILE=MODELS\DS9_Kira_Card.c3d CHARSCALE=94
#exec MESH C3DALTMESH MESH=DS9_KiraCard ALTMESH=shared.Female
#exec MESH C3DALTMESH MESH=DS9_KiraCard ALTMESH=shared.Male


#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runf TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runf TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runb TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runb TIME=0.88 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runl TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runl TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runr TIME=0.44 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=runr TIME=0.92 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkf TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkf TIME=0.76 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkb TIME=0.23 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkb TIME=0.70 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkl TIME=0.57 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkl TIME=0.96 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkr TIME=0.52 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=walkr TIME=0.95 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=dodgel TIME=0.72 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=dodgel TIME=0.82 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=dodger TIME=0.61 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=dodger TIME=0.77 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkb TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkf TIME=0.31 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkl TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkl TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkr TIME=0.10 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchwalkr TIME=0.60 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=climbd TIME=0.50 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=climbd TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=climbu TIME=0.45 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=climbu TIME=0.01 FUNCTION=FootStep
/*
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawlb TIME=0.51 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawlb TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawlf TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawlf TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawll TIME=0.48 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawll TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawlr TIME=0.49 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crawlr TIME=0.01 FUNCTION=FootStep
*/

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakb TIME=0.32 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakb TIME=0.85 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakf TIME=0.40 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakf TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakl TIME=0.37 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakl TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakr TIME=0.36 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=sneakr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wadeb TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wadeb TIME=0.71 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wadef TIME=0.19 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wadef TIME=0.81 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wadel TIME=0.22 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wadel TIME=0.78 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wader TIME=0.26 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=wader TIME=0.80 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=turnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=turnr TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchturnl TIME=0.01 FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=crchturnr TIME=0.01 FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ledgel TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ledgel TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ledgel TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ledger TIME=0.01 FUNCTION=Exertion
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ledger TIME=0.45 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ledger TIME=0.79 FUNCTION=HandSlap

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=death1 TIME=0.43 FUNCTION=HandSlap
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=death1 TIME=0.64 FUNCTION=BodyFall

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=jump TIME=0.77 FUNCTION=ApplyJumpVelocity

#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateCard		TIME=0.55 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateCon			TIME=0.42 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateConMulti	TIME=0.17 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateConMulti	TIME=0.55 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateConMulti	TIME=0.86 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateWall		TIME=0.45 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateWallMulti	TIME=0.12 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateWallMulti	TIME=0.38 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateWallMulti	TIME=0.64 FUNCTION=PlayTapSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=ActivateWallMulti	TIME=0.88 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=Pickup				TIME=0.49 FUNCTION=PlayActivateSound
#exec MESH NOTIFY MESH=DS9_KiraCard SEQ=Push				TIME=0.27 FUNCTION=PlayActivateSound

//=============================================================================

//---------------------------------
function bool TweenToClambering( float tweentime )
//---------------------------------
{
	local float Diff;
	Diff = LedgeHeight - (Location.Z - CollisionHeight);
	if ( Diff < 40 && HeadRoom >= StandCollisionHeight )
	{
//		Diff = 1.0 - FClamp( (Diff * 0.01 + 0.01), 0.0, 1.0 );
		Diff = fmin( 32.0f, Diff );
		Diff = 0.77 - ((Diff / 32.0f) * 0.24); //1.0 - FClamp( (Diff * 0.005 + 0.36), 0.0, 1.0 );
		TweenAnim('bigstep', 0.05 );
		TweenAnimFrame = Diff;
		ClamberTweenFrame = TweenAnimFrame;
		return false;
	}
	else
	{
		Diff -= 40;
		if ( Diff < 60 )
			Diff = FClamp( 0.39 - ((Diff / 70.0f) * 0.37), 0.0, 1.0 ); //1.0 - FClamp( (Diff * 0.005 + 0.36), 0.0, 1.0 );
		else
			Diff = 0.03;
		TweenAnim('ledgeu', tweentime );
		TweenAnimFrame = Diff;
		PlaySound( S_ClamberSound, SLOT_None, 0.5, false, 320.0, 0.9+(FRand()*0.2) );
		ClamberTweenFrame = TweenAnimFrame;
		return true;
	}
}

//---------------------------------
function bool PlayClambering()
//---------------------------------
{
	if ( AnimSequence == 'ledgeu' )
	{
		if ( ClamberTweenFrame > 0.0 )
			DodgeClickTimer = 104;
		PlayFoleySound( FS_MaleBreath, 0.1 + FRand()*0.2 );
		PlayAnim( 'ledgeu', 0.9 );
		AnimFrame = ClamberTweenFrame;
		return true;
	}
	else
	{
		DodgeClickTimer = 130;
		FootStep();
		PlayAnim( 'bigstep', 1.0 );
		AnimFrame = ClamberTweenFrame;
		return false;
	}
}


