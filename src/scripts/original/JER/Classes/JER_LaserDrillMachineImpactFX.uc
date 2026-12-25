/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_LaserDrillMachineImpactFX
*
*  Author        Simon Hallam
*
*  Date          99-10-25
*
*  Portability   Platform dependent (unreal)
*
*  Description   Effect seen when one of the LaserDrillMachine beams hits something
*********************************************************************************/
class JER_LaserDrillMachineImpactFX expands CTV_WeaponImpactFX;


/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-10-22 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local float rnd;

    rnd = frand();
    if(rnd < 0.5)
    {
        Spawn(class'JER_LaserDrillDebris', self,, Location, Rotation);
    }

    Super.PostBeginPlay();
}


