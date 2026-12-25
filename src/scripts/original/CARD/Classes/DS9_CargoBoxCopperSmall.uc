//=============================================================================
// DS9_CargoBoxCopperSmall.
//=============================================================================
class DS9_CargoBoxCopperSmall expands DS9_Cargo;

#exec MESH C3DIMPORT MESH=DS9_CargoBoxCopperSmall C3DFILE=MODELS\CargoBoxCopperSmall.c3d

function PostBeginPlay()
{
	if( Contents == None )
		Contents = class'DS9.DS9_CardassianHypoSpray';

	Super.PostBeginPlay();
}

