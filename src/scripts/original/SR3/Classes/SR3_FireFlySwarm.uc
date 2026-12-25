/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_FireFlySwarm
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

class SR3_FireFlySwarm expands SR3_SwarmGenerator;

#exec TEXTURE IMPORT NAME=FireFly_01 FILE=Textures\SR3_FireFly_01.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_02 FILE=Textures\SR3_FireFly_02.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_03 FILE=Textures\SR3_FireFly_03.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_04 FILE=Textures\SR3_FireFly_04.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_05 FILE=Textures\SR3_FireFly_05.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_06 FILE=Textures\SR3_FireFly_06.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_07 FILE=Textures\SR3_FireFly_07.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=FireFly_08 FILE=Textures\SR3_FireFly_08.pcx Mips=Off Mask=Off Flags=2

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Phase = Rand(8);	// use the phase to store the texture index
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
