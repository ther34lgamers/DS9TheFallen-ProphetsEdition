/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ParticleExplosion
*
*  Author        Michel de Messieres
*
*  Date          00-01-03
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_ParticleExplosion expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=DS9_ParticleExplosion FILE=Textures\Partcle.flc GROUP=Skins Mips=Off Mask=Off Flags=2

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	MM.Texture = Texture;
	MM.Acceleration = Vect( 0, 0, -200 );
}

