//=============================================================================
// DS9_CargoBoxOctagon.
//=============================================================================
class DS9_CargoBoxOctagon expands DS9_Cargo;

#exec MESH C3DIMPORT MESH=DS9_CargoBoxOctagon C3DFILE=MODELS\CargoBoxOctagon.c3d

function PostBeginPlay()
{
	if( Contents == None )
	{
		if( FRand() < 0.33 )
			Contents = class'DS9.DS9_FederationPhaserRifleAmmo';
		else if( FRand() < 0.5 )
			Contents = class'DS9.DS9_FederationPhotonGrenadeAmmo';
		else
			Contents = class'DS9.DS9_FederationPhaserMines';
	}

	Super.PostBeginPlay();
}

