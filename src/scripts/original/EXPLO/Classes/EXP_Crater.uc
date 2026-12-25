/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Crater
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Crater expands CTVE_Quad;

#exec TEXTURE IMPORT NAME=EXP_Crater FILE=Textures\EXP_Crater.pcx

function PostBeginPlay()
{
	if( EXP_Explosion( Owner ) != None )
		DrawScale = EXP_Explosion( Owner ).Crater_Size;

	MultiSkins[0] = Texture;
	Skin = Texture;
}


