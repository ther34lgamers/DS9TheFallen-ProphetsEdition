/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4L3_OreProcessorFallingOre
*
*  Author        Michel de Messieres
*
*  Date          99-09-1
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class DS9_M4L3_OreProcessorFallingOre expands DS9_M4L3_OreProcessorClasses;

var float		ZVelocity;				// the vertical velocity
var rotator		Rot;					// how fast rock spins
var bool		bSpawnPlasmaRing;		// should we spawn a plasma ring
var DS9_M4L3_OreProcessor Manager;		// the ore processor
var bool		bDidSetUp;				// must call at tick

#exec MESH C3DIMPORT MESH=DS9_FallingOre C3DFILE=MODELS\DS9_OreLarge.c3d

/*****************************************************************************
  FUNCTION      SetUp
  DESCRIPTION:  
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
function SetUp()
{
	local Vector NewLoc;

	if( bDidSetUp )
		return;
	bDidSetUp = True;

	Manager = DS9_M4L3_OreProcessor ( owner );

	NewLoc.X = Manager.Base.X + ( FRand() - 0.5 ) * Manager.Radius / 3;
	NewLoc.Y = Manager.Base.Y + ( FRand() - 0.5 ) * Manager.Radius / 3;
	NewLoc.Z = Manager.Base.Z + Manager.Height + 50 + 200 * FRand();
	SetLocation( NewLoc );

	Rot.Yaw = FRand() * 64000;					// randomize rotation
	Rot.Pitch = FRand() * 64000;
	Rot.Roll = FRand() * 64000;

	if( bSpawnPlasmaRing )
		DrawScale = FRand() + 0.5;
	else
		DrawScale = FRand() / 7 + 0.13;
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  event called every frame so we can setup the animation
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
event Tick( float Delta )
{
	local Vector NewLoc;
	local Rotator NewRot;

	SetUp();

	if( Manager == None )
		return;

	ZVelocity -= Delta * 8;
	NewLoc = Location;
	NewLoc.Z += ZVelocity;
	SetLocation( NewLoc );

	NewRot = Rotation;
	NewRot += Rot * Delta;
	SetRotation( NewRot );

//	if( bSpawnPlasmaRing )
//		ParticleResponseToFallingOre( Delta );

	if( Location.Z < Manager.Base.Z + 4 ) // dropped onto laser grid
	{
		if( Manager.ShuttingDown )
			Manager.RequestTumbleSound();
		else if( bSpawnPlasmaRing )
			Manager.SpawnPlasmaRing( Location);
		Destroy();
	}
}

/*****************************************************************************
  FUNCTION      ParticleResponseToFallingOre
  DESCRIPTION:  Excite any nearbye particles
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/
function ParticleResponseToFallingOre( float DeltaTime )
{
	local int n;
	local Vector ParV, OreV, d;
	local float Dist, ScaleIncrease, GlowIncrease;
	local float Ratio;
	local float MaxEffectDist;

	MaxEffectDist = 300;

	for( n=0; n<Manager.NumParticles; ++n )
	{
		if( Manager.Particle[n] != None )
		{
			ParV = Manager.Particle[n].Location; 
			d = ParV - Location;

			Dist = Sqrt( d.x*d.x + d.y*d.y + d.z*d.z );

			if( Dist < MaxEffectDist )	
			{
				ScaleIncrease = MaxEffectDist - Dist;
				ScaleIncrease /= MaxEffectDist; // gives us a factor
				ScaleIncrease *= 2;
				ScaleIncrease += 1; // makes d 1-2
				Manager.Particle[n].Energy += Manager.Particle[n].Energy * DeltaTime * ScaleIncrease;
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-09-01 Michel  -started-
*****************************************************************************/

