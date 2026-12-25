/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_SwarmGenerator
*
*  Author        Lee Cooper
*
*  Date          99-10-19
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*		
*		See relevant SR3_XXXXXXSwarm class for list/explanation of editable parameters.
*
*********************************************************************************/

class SR3_SwarmGenerator expands CTVE_Generator
		abstract;


var(SR3_SwarmGenerator) float	MaxAccel;		// Maximum acceleration.
var(SR3_SwarmGenerator) float	MaxSpeed;		// Maximum speed.
var(SR3_SwarmGenerator) float	Period;			// How often we update the motion of
											// each object (seconds).
var(SR3_SwarmGenerator) float	Strength;		// Strength of the attraction to the next
											// target point.
var(SR3_SwarmGenerator) float	TargetRange;	// Variation in target poisions around	
											// main swarm position.

var(SR3_SwarmGenerator) float	ActivationDist;	// When player is beyond this distance from the
											// creature, it goes into a dormant state to
											// reduce processor usage.

var(SR3_SwarmGenerator) float	MaxSwarmRoamDist;	// Max distance swarm will roam away from initial
												// placement position

var(SR3_SwarmGenerator) float	MaxSwarmSpeed;		// Maximum speed that swarm as a whole moves
var(SR3_SwarmGenerator) float	SwarmAttraction;	// How strongly swarm is attaracted to target


/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Initialises swarm variables.
  REVISIONS:    99-10-19 Lee  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();

	LocationVariance=vect(10.0, 10.0, 10.0);
}

/*****************************************************************************
  FUNCTION:     Default properties
  DESCRIPTION:
  REVISIONS:    99-10-28 Lee  -started-
*****************************************************************************/
