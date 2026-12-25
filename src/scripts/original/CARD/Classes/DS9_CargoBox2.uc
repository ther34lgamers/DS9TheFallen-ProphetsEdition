//=============================================================================
// DS9_CargoBox2.
//=============================================================================
class DS9_CargoBox2 expands DS9_Cargo;

#exec MESH C3DIMPORT MESH=DS9_CargoBox2 C3DFILE=MODELS\CargoBox2.c3d

function PostBeginPlay()
{
	if( Contents == None )
		Contents = class'DS9.DS9_CardDisruptorAmmo';

	Super.PostBeginPlay();
}

