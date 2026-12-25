/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MeteorParticles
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
class DS9_MeteorParticles expands CTVE_Generator;

//#exec TEXTURE IMPORT NAME=DS9_MeteorParticles FILE=Textures\SR3Meteor03.PCX GROUP=Skins

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
//	MM.Texture = Texture;
	MM.Acceleration = Vect( 0, 0, -200 );
}

