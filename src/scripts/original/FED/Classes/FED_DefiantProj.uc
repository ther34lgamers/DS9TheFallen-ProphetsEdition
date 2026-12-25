/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         FED_DefiantProj
*
*  Author        Simon Hallam
*
*  Date          00-10-04
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class FED_DefiantProj expands DS9_Projectile;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    00-02-15 Simon  -started-
*****************************************************************************/
simulated function PostBeginPlay()
{
	Velocity = Speed * vector(Rotation);
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
                99-09-20 Simon  Moved a bunch of stuff out from Explode()
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation, Normal(Velocity));
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    Destroy();
}

//
// defaults
//
