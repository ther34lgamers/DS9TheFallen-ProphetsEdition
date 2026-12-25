/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil_Flash
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil_Flash expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_ImpactParticleBits FILE=Textures\DS9_JemHadarM4RifleProj_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

#exec OBJ LOAD FILE=..\textures\ds9genfx.utx

function Tick(float DeltaTime)
{
	if(ScaleGlow > 0)
	{
		ScaleGlow -= DeltaTime*3;
		if(ScaleGlow < 0)
			ScaleGlow = 0.0;
	}

	if(DrawScale < 4.0)
	{
		DrawScale += DeltaTime*4;
	}
}

