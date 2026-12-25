/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_FlockPawn
*
*  Author        Michel de Messieres
*
*  Date          99-09-30
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/
class CTV_FlockPawn extends Pawn;

/**********************
EditableVariables
**********************/
var()	byte	AttackDamage;		// how much damage we can do if flock is hostile
	
/**********************
Internal Variables
**********************/
var	Vector	FlockOffset;		// offset from center of flock
var	Vector  FlockOffsetDrift;	// flock offset changes in flock
var	CTV_FlockGenerator	Flock;	// which flock we belong to
var float FrameRate;			// stores a frame rate for utility management
var bool   bLeader;
var bool   bDestroy;			// flock should destroy this member permanently, not respawn ( corpse for ex )
var bool   bDying;

singular event BaseChange()
{
	// don't do the damage and jumping thing
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Flock = CTV_FlockGenerator( Owner );	// get pointer to schoool manager class

	if ( Flock == None )
	{
		log("Warning - Can't add SmallFish directly. Use SmallFishSchool.");
		Destroy();
	}

	FlockOffset = VRand() * Flock.FlockRadius;

	FlockOffsetDrift = VRand() * 50;
}

/*****************************************************************************
  FUNCTION:     StopMoving
  DESCRIPTION:	Just stop the pawn
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function StopMoving()
{
	Velocity=Vect(0,0,0);
	Acceleration=Vect(0,0,0);
}

/*****************************************************************************
  FUNCTION:     InFlock
  DESCRIPTION:	are we in the flock
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function bool InFlock()
{
	if( VSize( Location - Flock.Location ) < Flock.FlockRadius )
		return true;
	return false;
}	

/*****************************************************************************
  FUNCTION:     DistanceToFlock
  DESCRIPTION:	how far from the flock center are we
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function float DistanceToFlock()
{
	return (  VSize( Location - Flock.Location - FlockOffset )  );
}	

/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function Destroyed()
{ 
	bDying=True;
	Flock.FlockMemberDied();
	Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
