/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Fan_Particles
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   Our position and rotation match the fan we are spawning for
*
*********************************************************************************/

class DS9_Fan_Particles expands CTVE_Generator;

var vector X, Y, Z;

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh   
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Vect1 += ( FRand() * 2 - 1 ) * X;
	MM.Vect1 += ( FRand() * 2 - 1 ) * Y;
	MM.Vect2 = Z;
	MM.Phase = ( FRand() * 2 ) - 1;
}

/*****************************************************************************
  FUNCTION:     CreateInitialActor
  DESCRIPTION:  Spawn the seed actor for the multi meshes.   
*****************************************************************************/
function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.SetPhysics( PHYS_FanParticle );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
