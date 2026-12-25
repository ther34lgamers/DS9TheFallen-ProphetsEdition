/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionBoil
*
*  Author        Michel de Messieres
*
*  Date          99-08-10
*
*  Portability   Platform dependent (unreal)
*
*  Description   boiling explosion core.
*
*********************************************************************************/

class CTV_ExplosionBoil expands CTVE_Generator;

var float ExploRadius;

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local vector ranOffset;

	ranOffset = ExploRadius * VRand() * Index / MaxGenerated;
	ranOffset.Z = Abs( ranOffset.Z );

	MM.Location = MM.Location + ranOffset;

	MM.Velocity = 0.1 * Index * ranOffset;
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/

