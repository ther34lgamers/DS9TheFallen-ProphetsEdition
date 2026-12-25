/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_ArachnidAcid
*
*  Author        Michel de Messieres
*
*  Date          99-11-06
*
*  Portability   Platform dependent (unreal)
*  
*  Description   Spider makes pool of acid 
*  
*********************************************************************************/

class ARD_ArachnidAcid expands CTVE_Quad;

#exec TEXTURE IMPORT NAME=ARD_ArachnidAcid FILE=Textures\DS9_BloodLand.pcx

function Tick( float deltaTime )
{
	if( LifeSpan > 20 )
		DrawScale += deltaTime * 0.5;
	else
		DrawScale -= deltaTime * 0.5;
}

