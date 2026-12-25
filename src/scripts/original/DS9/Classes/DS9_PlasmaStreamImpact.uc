/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaStreamImpact
*
*  Author        Michel de Messieres
*
*  Date          99-09-30
*********************************************************************************/

class DS9_PlasmaStreamImpact expands CTVE_Quad;

function PostBeginPlay()
{
	MultiSkins[0] = Texture;
}

function Tick( float deltaTime )
{
	ScaleGlow -= 2.0 * deltaTime;

	AmbientGlow = ScaleGlow * 255;

	if( ScaleGlow < 0 )
		Destroy();
}

