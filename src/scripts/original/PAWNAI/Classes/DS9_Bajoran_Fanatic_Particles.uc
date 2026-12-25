/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Bajoran_Fanatic_Particles
*
*  Author        Michel de Messieres
*
*  Date          00-06-9  
*
*********************************************************************************/

class DS9_Bajoran_Fanatic_Particles expands CTVE_Generator;

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Acceleration.Z = -200;
	MM.Velocity = VRand() * Speed;
	MM.Velocity.Z *= 0.4;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
