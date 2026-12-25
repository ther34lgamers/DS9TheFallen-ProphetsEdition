/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_MosquitoSwarm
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

class SR3_MosquitoSwarm expands SR3_SwarmGenerator;

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
