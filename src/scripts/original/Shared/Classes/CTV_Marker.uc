//=============================================================================
// CTV_Marker
//=============================================================================
class CTV_Marker expands CTVE_Sprite;

// Camera facing marker sprite - used for debugging etc.

#exec TEXTURE IMPORT NAME=CyanPen FILE=Textures\CyanPen.pcx

function PreBeginPlay()
{
	Super.PreBeginPlay();
}

/*
function Tick(float DeltaTime)
{
	local vector NewLocation;

	NewLocation = Level.Player.Location;
	NewLocation.Z = Level.Player.EyeZ; 
	SetLocation( NewLocation );
}
*/
