//=============================================================================
// DS9_CargoBoxPyramid.
//=============================================================================
class DS9_CargoBoxPyramid expands DS9_Cargo;

#exec MESH C3DIMPORT MESH=DS9_CargoBoxPyramid C3DFILE=MODELS\CargoBoxPyramid.c3d

function PostBeginPlay()
{
	if( Contents == None )
	{
		if( FRand() < 0.5 )
			Contents = class'DS9.DS9_HypoSprayRed';
		else
			Contents = class'DS9.DS9_HypoSprayYellow';
	}

	Super.PostBeginPlay();
}

