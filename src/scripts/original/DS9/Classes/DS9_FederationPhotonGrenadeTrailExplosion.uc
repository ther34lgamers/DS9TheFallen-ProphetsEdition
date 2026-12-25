/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhotonGrenadeTrailExplosion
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
class DS9_FederationPhotonGrenadeTrailExplosion expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=WhiteParticle  FILE=Textures\DS9_ParticleWht.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=YellowParticle FILE=Textures\FGLexpparticle02a.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

function PostBeginPlay()
{
	Hurt();
}

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	if( FRand() < 0.5 )
		MM.Texture = Texture'WhiteParticle';
	else
		MM.Texture = Texture'YellowParticle';

	MM.Acceleration = Vect( 0, 0, -200 );

	MM.ColorFilter.Z = FRand();
}

function Hurt() 
{
	// turning off the hurt, level designers no like dying from sparks
	//	HurtRadius( 90, 60, 'Exploded', 10000, Location );
}

