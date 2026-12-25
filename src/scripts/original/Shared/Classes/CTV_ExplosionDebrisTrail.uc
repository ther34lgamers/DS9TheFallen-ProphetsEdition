/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionDebrisTrail
* 
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*********************************************************************************/

class CTV_ExplosionDebrisTrail expands CTVE_Generator;

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-09-28 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Velocity = Velocity + VRand() * VSize( Velocity ) / 10;
//	DeltaSpeed = 20;
}


/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
