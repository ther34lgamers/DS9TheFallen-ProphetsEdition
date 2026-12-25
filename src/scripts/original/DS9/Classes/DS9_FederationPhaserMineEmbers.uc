/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMineEmbers
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description   Explosion ring: Growing spinning ring of sprites / particles
*
*********************************************************************************/

class DS9_FederationPhaserMineEmbers expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=WhiteParticle  FILE=Textures\DS9_ParticleWht.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=YellowParticle FILE=Textures\DS9_ParticleYel.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	MM.Acceleration = Vect( 0, 0, -260 );

	if( FRand() < 0.5 )
	{
		MM.Location += VRand() * 18;
		MM.Location.Z = Location.Z + FRand() * 10;
		MM.Velocity = MM.Location - Location;
	}
	else
	{
		MM.Location += VRand() * 3;
		MM.Location.Z += FRand() * 25;
		MM.Velocity = MM.Location - Location;
	}

	if( FRand() < 0.5 )
		MM.Texture = Texture'WhiteParticle';
	else
		MM.Texture = Texture'YellowParticle';

	MM.Velocity *= 10;
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
