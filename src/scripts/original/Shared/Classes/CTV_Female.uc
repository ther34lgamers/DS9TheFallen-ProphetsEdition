//=============================================================================
// CTV_Female.
//=============================================================================
class CTV_Female expands CTV_Human
	abstract;

function Gasp()
{
	if( myHud == None || myHud.HudEvent( 120 ) ) // is ok to gasp
		PlayFoleySound( FS_FemaleGasp );
}

