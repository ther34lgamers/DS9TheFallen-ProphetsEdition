/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_GnatSwarm
*
*  Author        Lee Cooper
*
*  Date          99-10-19
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*
*			MaxAccel		// Maximum acceleration.
*
*			MaxSpeed		// Maximum speed.
*
*			Period			// How often we update the motion of
*							// each object (seconds).
*
*			Strength		// Strength of the attraction to the next
*
*			TargetRange		// Variation in target poisions around	
*							// main swarm position.
*
*			ActivationDist	// When player is beyond this distance from the
*							// creature, it goes into a dormant state to
*							// reduce processor usage.
*
*			MaxSwarmRoamDist	// Max distance swarm will roam away from initial
*								// placement position
*
*			MaxSwarmSpeed		// Maximum speed that swarm as a whole moves
*
*			SwarmAttraction		// How strongly swarm is attaracted to target
*
*********************************************************************************/

class SR3_GnatSwarm expands SR3_SwarmGenerator;

#exec TEXTURE IMPORT NAME=Gnat_01 FILE=Textures\SR3_Gnat_01.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=Gnat_02 FILE=Textures\SR3_Gnat_02.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=Gnat_03 FILE=Textures\SR3_Gnat_03.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=Gnat_04 FILE=Textures\SR3_Gnat_04.pcx Mips=Off Mask=Off Flags=2

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Phase = Rand(4);	// use the phase to store the texture index
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
