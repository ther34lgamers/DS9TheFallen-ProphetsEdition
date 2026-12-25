/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionLiquidBurst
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

class CTV_ExplosionLiquidBurst expands CTVE_Generator;

var int IndexPhase;	// we combine pieces in groups of 3

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Velocity = VRand() * 100;
	MM.Velocity.Z = 100 + FRand() * 100;
	MM.Acceleration = Vect( 0, 0, -400 );

	++IndexPhase;

	if( IndexPhase > 2 )
		IndexPhase = 0;
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
