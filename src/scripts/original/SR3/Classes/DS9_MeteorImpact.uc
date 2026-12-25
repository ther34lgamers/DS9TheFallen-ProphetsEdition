/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MeteorImpact
*
*  Author        Michel de Messieres
*
*  Date          99-11-23
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_MeteorImpact expands CTV_Quad;

//#exec TEXTURE IMPORT NAME=DS9_MeteorImpact FILE=Textures\SR3Meteor04.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

auto state alive
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
	}

	begin:
}

function Tick( float DeltaTime )
{
	DrawScale += 6 * DeltaTime;
	ScaleGlow -= 2.0 * DeltaTime;

	if( ScaleGlow < 0 )
		Destroy();
}	

