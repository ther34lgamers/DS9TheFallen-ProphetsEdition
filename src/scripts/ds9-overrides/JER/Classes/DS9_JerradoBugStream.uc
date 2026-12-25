/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoBugStream
*
*  Author        Michel de Messieres
*
*  Date          99-09-30
*
*  Portability   Platform dependent (unreal)
*
*  Description
*                SPECIAL NOTE: The player character never gets a weapon that will
*                              fire this projectile
*********************************************************************************/
class DS9_JerradoBugStream expands CTVE_Generator;

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float factor;
	factor = float( MaxGenerated - Index ) / float(MaxGenerated);	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)

	MM.Location -= Owner.Velocity * ( FRand() * 30 ) / VSize( Owner.Velocity );

	MM.Velocity = Owner.Velocity * 0.5;

	MM.Acceleration = Owner.Acceleration;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
