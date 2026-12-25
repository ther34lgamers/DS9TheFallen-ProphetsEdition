/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_LaserDrillDebris
*
*  Author        Simon
*
*  Date          99-10-26
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
//class JER_LaserDrillDebris expands DS9_Decoration_Jerrado;
class JER_LaserDrillDebris expands Projectile;

//
//
//
#exec MESH C3DIMPORT MESH=LaserDrillDebris C3DFILE=models\DS9_OreLarge.c3d

//
//
//
//var rotator		AngularVelocity;            // how fast rock spins


/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-10-26 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
//    AngularVelocity.Roll  = frand() * 64000;
//    AngularVelocity.Pitch = frand() * 64000;
//    AngularVelocity.Yaw   = frand() * 64000;

    DrawScale = (frand() * (DrawScale - 0.1)) + 0.30;

    Velocity = vector(Rotation) * 200.0;
    Velocity.X += (frand() - 0.5 ) * 80.0;
    Velocity.Y += (frand() - 0.5 ) * 80.0;
    Velocity.Z += 200.0;

    Acceleration = vect(0.0, 0.0, -500.0);
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-26 Simon  -started-
*****************************************************************************/
