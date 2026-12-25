/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeTrailBurst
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
class DS9_FederationPhotonGrenadeTrailBurst expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=WhiteParticle  FILE=Textures\DS9_ParticleWht.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=YellowParticle FILE=Textures\FGLexpparticle02a.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	if( FRand() < 0.5 )
		MM.Texture = Texture'WhiteParticle';
	else
		MM.Texture = Texture'YellowParticle';

	MM.Acceleration = Vect( 0, 0, -200 );

	MM.ColorFilter.Z = FRand();
}

