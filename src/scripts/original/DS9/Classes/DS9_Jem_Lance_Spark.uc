/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance_Spark
*
*  Author        Michel de Messieres
*
*********************************************************************************/
class DS9_Jem_Lance_Spark expands DS9_Spark;
 
/*****************************************************************************
  FUNCTION:     C3DPreRender
*****************************************************************************/
event C3DPreRender()
{
	SetPhysics( PHYS_Spark );
	PerformPhysics( 0.1 );	// time doesn't matter for an updating spark
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
