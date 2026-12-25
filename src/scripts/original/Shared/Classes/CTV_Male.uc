//=============================================================================
// CTV_Male.
//=============================================================================
class CTV_Male expands CTV_Human
	abstract;

function Gasp()
{
	if( myHud == None || myHud.HudEvent( 120 ) ) // is ok to gasp
		PlayFoleySound( FS_MaleGasp );
}

