/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Projectile
*
*  Author        Simon Hallam
*
*  Date          99-11-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   Baseclass for DS9 projectiles
*********************************************************************************/
class DS9_Projectile expands Projectile;

//
// variables
//
var Actor HitActor;
var bool bReflectForceFields;	// do we reflect off force fields
var int ReflectCount;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-11-24 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
	if(Owner!=none)
	{
		Velocity = Speed * vector(Rotation) + Owner.Velocity;
	}else{
		Velocity = Speed * vector(Rotation);
	}
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:
  REVISIONS:    99-11-24 Simon  -started-
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation, Normal(Velocity));
}

/*****************************************************************************
  FUNCTION:     Bump2
  DESCRIPTION:
  REVISIONS:    00-03-05 Michel  -started-
*****************************************************************************/
function bool ReflectsOnForceField( Actor Other )
{
    HitActor = Other;
	if( DS9_ForceField_Mover( Other ) != None )
	if( DS9_ForceField_Mover( Other ).bReflect )
	if( bReflectForceFields && ReflectCount > 0 )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     Bump2
  DESCRIPTION:
  REVISIONS:    00-03-05 Michel  -started-
*****************************************************************************/
event Bump2( Actor Other, Vector HitLocation, Vector HitNormal )
{
    HitActor = Other;
}

/*****************************************************************************
  FUNCTION:     Bump
  DESCRIPTION:
  REVISIONS:    00-03-05 Michel  -started-
*****************************************************************************/
event Bump( Actor Other )
{
    HitActor = Other;
	if( ReflectsOnForceField( Other ) )
		return;	// bump2 handled the reflection
	Super.Bump( Other );
}

/*****************************************************************************
  FUNCTION:     HitWall
  DESCRIPTION:
  REVISIONS:    99-11-24 Simon  -started-
*****************************************************************************/
simulated function HitWall(vector HitNormal, actor Wall)
{
	local vector reflectPath;
	local actor newSpawn;
	local float thedot;

    HitActor = Wall;

	if( ReflectsOnForceField( Wall ) )
	if( bReflectForceFields )
	{
		// reflect the projectile
		Velocity = Vector( Rotation ) * VSize( Velocity );
		thedot = Velocity Dot HitNormal;
		if( thedot > 0 )
			thedot *= -1;

		reflectPath = Velocity - ( 2 * thedot * HitNormal );	
		newSpawn = Spawn( self.class, owner, , Location, Rotator( reflectPath ) );
		newSpawn.bBlockPlayers = True;
		newSpawn.bBlockActors = True;
		DS9_Projectile( newSpawn ).ReflectCount = ReflectCount - 1;
		Destroy();	// kill the old one
		return;
	}

    Explode(Location, HitNormal);
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    99-11-24 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    Destroy();
}

//
// defaults
//
