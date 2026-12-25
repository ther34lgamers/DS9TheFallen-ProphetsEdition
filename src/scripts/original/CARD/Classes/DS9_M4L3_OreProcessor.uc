/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4L3_OreProcessor
*
*  Author        Michel de Messieres
*
*  Date          99-09-31
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Runs all effects pertaining to ore processor effect M-04 L-03
*********************************************************************************/

class DS9_M4L3_OreProcessor expands DS9_M4L3_OreProcessorClasses;

/****************
Variables 
****************/

var		Vector	Base;					// the ore processor is a cylinder with this base
var()   float	AverageRockFallTime;	// average time between rock falls
var()   float   RadiusOfLight;			// how far light flash extends
var()	float	Height;					// Height of the ore processor
var()	float	Radius;					// Radius of the ore processor - for particle motion

var()	enum	EProcessorStyle
{
	OldExplo,
	NewExplo
} ProcessorStyle;

var() name	GravityFXTag[8];				// this dude gets sucked in

var     float	LightBurstPhase;		// after each impact, we have a yellow light burst
var		bool	LightBurstGrow;			// is the light burst growing or fading
var		float	LightBurstTime;			// how many seconds for light burst
var     int		NumParticles;			// max particles that can fly in the vortex
var     float   Energy;					// energy of the entie system, 
var     float   SinOffset, SinOffset2;	// sin effect on voertex goes through phases
var     bool    ShuttingDown;			// is the processor shutting down
var     float   LowZ;					// about bottom of particle cylinder
var     float   HighZ;					// about top of particle cylinder
var     float   StartingEnergy;			// remembers original energy
var     int     ZapSoundPhase;			// which zap sound to use

var DS9_M4L3_OreProcessorParticle Particle[ 50 ];

/**************************
Gravity Sucker Variables
**************************/
var()	float	GravityRadius;			// how far we can grab people
var()	float	GravityPower;			// inverse square applied ( see Tick )
var()	float	GravityScaleIncrease;	// how much gravity increases when ring hits
var		float	StartingGravityPower;
var		Actor	GravityActor[20];
var		int		NumGravityActors;

/**************************
Time Variables
**************************/
var     float   LastPlasmaRing;		// don't allow too many rings in too short a time
var     float   FallSoundTime;		// don't lap these on top
var     float   RingSoundDelay;		// don't overlap these either
var		float	ZapSoundDelay;

/**************************
Damage Variables
**************************/
var()	int		DamageAmount;
var()	float	DamageRadius;

/**************************
Sounds
***************************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

#exec AUDIO IMPORT FILE=Sounds\DS9_OreRocksFalling.wav				NAME=FallSnd		GROUP="OreProcessor"
#exec AUDIO IMPORT FILE=Sounds\DS9_OreRocksTumbling.wav				NAME=TumbleSnd		GROUP="OreProcessor"
#exec AUDIO IMPORT FILE=Sounds\DS9_SingleRock.wav					NAME=SingleRockSnd	GROUP="OreProcessor"

var sound Zap1, Zap2, Zap3, VortexSound, Tumble, Fall, SingleRock, RingSound;

function RingDamage()
{
	Instigator = Level.Player;
	HurtRadius( DamageAmount, DamageRadius, 'Exploded', 0, Location + Vect( 0,0,500 ) );
}

/*****************************************************************************
  FUNCTION:     TriggerShutdown
*****************************************************************************/
auto state() TriggerShutdown
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		ShutDown(); // begin shutdown process
	}

	event BeginState()
	{
		SetTimer( AverageRockFallTime * FRand() + AverageRockFallTime/2, false );
	}
}

/*****************************************************************************
  FUNCTION      PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	local int n;
	for( n=0; n<NumParticles; ++n )
		Particle[n] = None;						// make sure all inited to None

	Base = Vect( 0, 0, -360 );					// TEMP - determines the location of the ore shaft
	SetLocation( Base );						// set the location
	
	LowZ  = Location.Z;							// lower limit of particle activity
	HighZ = Height - 300;						// upper limit of particle activity

	AmbientSound = VortexSound;

	GetGravityActors();

	StartingGravityPower = GravityPower;
}

/*****************************************************************************
  FUNCTION      GetGravityActors
*****************************************************************************/
function GetGravityActors()
{
	local Actor A;
	local int i;

	numGravityActors = 0;

	for( i = 0; i < ArrayCount( GravityFXTag ); ++i )
	{
		if( GravityFXTag[i] != '' )
		{
			foreach AllActors( class'Actor', A, GravityFXTag[i] )
			{
				GravityActor[numGravityActors] = A;
				++numGravityActors;
				if( numGravityActors >= ArrayCount( GravityActor ) )
					return;
			}
			foreach GhostActors( class'Actor', A, GravityFXTag[i] )
			{
				GravityActor[numGravityActors] = A;
				++numGravityActors;
				if( numGravityActors >= ArrayCount( GravityActor ) )
					return;
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:     Timer
*****************************************************************************/
function Timer()
{
	local DS9_M4L3_OreProcessorFallingOre Rock;	// used to set rocks in various starting positions
	local int n;
	local vector Pos;							

	for( n = 0; n < 10; ++n )							// spawn some dirt
		Spawn(class'DS9_M4L3_OreProcessorFallingOre', self,, Location, Rotation );										// all rocks fall with some dirt
		
	if( FRand() < 0.3 )									// spawn multiple rock falls 1 out of 3 times
	{
		PlaySound( Tumble, Slot_None );				// sound of rocks tumbling down ore shaft
		for( n = 0; n < 3; ++n )						// spawn a group of rocks
		{
			Rock = Spawn(class'DS9_M4L3_OreProcessorFallingOre', self,, ,  );
			Rock.bSpawnPlasmaRing = True;				// make it a big one
			Pos.X = Rock.Location.X + n * 30 - 30;		// shift to keep big rocks from overlapping
			Pos.Y = Rock.Location.Y + n * 15 - 15; 
			Pos.Z = Rock.Location.Z + n * 15 - 15;	
			Rock.SetLocation( Pos );
		}
	}
	else												// spawn single rock fall 2 out of 3 times
	{
		PlaySound( SingleRock, Slot_None );			// sound of single rock falling down ore shaft
		Rock = Spawn(class'DS9_M4L3_OreProcessorFallingOre', self,, Location, Rotation );
		Rock.bSPawnPlasmaRing = True;					// make it a big one
	}

	SetTimer( AverageRockFallTime * FRand() + AverageRockFallTime/2, false );
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float DeltaTime )
{	
	// update the sin effects which control the motion of the particles
//	SinOffset += 200 * DeltaTime;
//	while( SinOffset > Height )
//		SinOffset -= Height;
//	SinOffset2 += 70 * DeltaTime;
//	while( SinOffset2 > Height )
//		SinOffset2 -= Height;

	if( GravityRadius > 0 )
		RunGravity( DeltaTime );			// run the gravity effect

	// handle the shutting down process if necessary
	if( ShuttingDown && Energy > StartingEnergy/3 ) // don't kill all energy or particles lose all spiral
		Energy -= DeltaTime * 1;

	// handle gravity
	if( GravityPower > StartingGravityPower )
		GravityPower -= StartingGravityPower * deltaTime * GravityScaleIncrease;
}


/*****************************************************************************
  FUNCTION:     ApplyGravityToActor
*****************************************************************************/
function ApplyGravityToActor( Actor A, float deltaTime )
{
	local Vector d;	
	local float Dist;
	local float Force;
	local bool GotOne;
	local float zDiff, mag;
	local float DeltaAngleToRotation;			// how much we spin around center
	local float TheSin, TheCos, OffX, OffY;

	if( A == None )
		return;

	if( A.bIsGhost )
		return;

	deltaAngleToRotation = 1.14 * 6.28 / 4.0; // about 45 degrees

	TheSin = Sin( DeltaAngleToRotation );		// this will be the same for each
	TheCos = Cos( DeltaAngleToRotation );		// actor found so do it only once.

	d = Location - A.Location;			// difference vector
	Dist = Sqrt( d.x*d.x + d.y*d.y );	// calculate x-y distance
		
	if( Dist > 100 )												// avoid doing effect right at center where physics gets funny
	if( Dist < GravityRadius )										// are we within range
	if( A.Location.Z > Base.Z && A.Location.Z < Base.Z + Height )	// are we in vertical range
	{
		Force = 1000000.0 * DeltaTime * GravityPower / ( Dist * Dist ); // inverse square law of vortex sucking

		d *= Force / Dist;					// normalize and apply force

		OffX = d.x;							// save copy
		OffY = d.y;							// save copy
	
		d.X = OffX * TheSin - OffY * TheCos;// apply a rotational force to make dude spin
		d.Y = OffX * TheCos + OffY * TheSin;
	
		A.Velocity += d; 

		if( Dist > 200 )
		{
			A.Velocity.Z += deltaTime * 4;
			A.SetPhysics( PHYS_Newtonian );	// we have to make em fall - override AI which prevents falling off edges
		}
		else
			A.SetPhysics( PHYS_Falling );
			

		// max out velocity
		d = A.Velocity;
		mag = Sqrt( d.x * d.x + d.y * d.y + d.z * d.z );
		if( mag > 40000 * DeltaTime )
		{
			d /= mag;
			if( mag > 20000 * DeltaTime )
				mag = 20000 * DeltaTime;
			A.Velocity = d * mag;
		}
	}
}

/*****************************************************************************
  FUNCTION:     ApplyGravityToPawn
*****************************************************************************/
function ApplyGravityToPawn( Pawn A, float deltaTime )
{
	local Vector d;	
	local float Dist;
	local float Force;
	local bool GotOne;
	local float zDiff, mag;
	local float DeltaAngleToRotation;			// how much we spin around center
	local float TheSin, TheCos, OffX, OffY;

	if( A == None )
		return;

	if( A.bIsGhost )
		return;

	deltaAngleToRotation = 1.14 * 6.28 / 4.0; // about 45 degrees

	TheSin = Sin( DeltaAngleToRotation );		// this will be the same for each
	TheCos = Cos( DeltaAngleToRotation );		// actor found so do it only once.

	d = Location - A.Location;			// difference vector
	Dist = Sqrt( d.x*d.x + d.y*d.y );	// calculate x-y distance
		
	if( Dist > 100 )												// avoid doing effect right at center where physics gets funny
	if( Dist < GravityRadius )										// are we within range
	if( A.Location.Z > Base.Z && A.Location.Z < Base.Z + Height )	// are we in vertical range
	{
		Force = 1000000.0 * DeltaTime * GravityPower / ( Dist * Dist ); // inverse square law of vortex sucking

		d *= Force / Dist;					// normalize and apply force

		OffX = d.x;							// save copy
		OffY = d.y;							// save copy
	
//		d.X = OffX * TheSin - OffY * TheCos;// apply a rotational force to make dude spin
//		d.Y = OffX * TheCos + OffY * TheSin;
	
		d.Z += 250 * deltaTime;

		A.Velocity += d; 
		
		if( Level.Player != A )
		{
			A.GroundSpeed = 500;
			A.MaxDesiredSpeed = 500;
			A.DesiredSpeed = 500; // not positive yet why this is needed, but walking physics kills the maxspeed	
		}

		if( A != Level.Player )
			A.SetPhysics( PHYS_Falling );	// we have to make em fall - override AI which prevents falling off edges
	
		// max out velocity
		d = A.Velocity;
		mag = VSize( d );
		if( mag > 40000 * DeltaTime )
		{
			d /= mag;
			if( mag > 20000 * DeltaTime )
				mag = 20000 * DeltaTime;
			A.Velocity = d * mag;
		}
	}
}

/*****************************************************************************
  FUNCTION:     RunGravity
*****************************************************************************/
event RunGravity( float DeltaTime )
{
	local Pawn A; // potential victim to be sucked in
	local int i;
	if( ShuttingDown )							// don't do gravity effect if we are off
		return;

	ApplyGravityToPawn( Level.Player, deltaTime );
	
	for( i = 0; i < NumGravityActors; ++i )
	{
		if( Pawn( GravityActor[i] ) != none )
			ApplyGravityToPawn( Pawn( GravityActor[i] ), deltaTime );
		else
			ApplyGravityToActor( GravityActor[i], deltaTime );
	}
}

/*****************************************************************************
  FUNCTION      SpawnPlasmaRing
*****************************************************************************/
function SpawnPlasmaRing( Vector SpawnOrigin)
{
	local vector Loc, ParticleLoc;													// to create location for fire halo
	local int n;														// to count out particles created
	local CTV_ExplosionHalo FireBurst;									// will be used to create fire halo
	local CTV_ExplosionParticle Fire;
	local CTV_ExplosionLightFlash LightFlash;

	if( ShuttingDown )
		return;
	
	if( LastPlasmaRing > Level.TimeSeconds - 0.2 )										
		return;															// don't overlap rings too closely, let 1 serve for two hits

	LastPlasmaRing = Level.TimeSeconds;												// no more rings for PlasmaRingDelay seconds.												// create a brief burst of light from impact

	Spawn(class'DS9_M4L3_OreProcessorPlasmaRing', self,, Location, );	// spawn the ring

	RingDamage();

	GravityPower *= GravityScaleIncrease;

	if( ProcessorStyle == OldExplo )
	{
		RequestZapSound();
		SpawnParticleBurst();												// creates a burst of particles that float up in air

		Loc = Vect( 0, 0, 0 );
		LightFlash = Spawn(class'CTV_ExplosionLightFlash', self,, Loc, );	// spawn a fat light
		LightFlash.LightHue = 35;
		LightFlash.LifeSpan = 0.7;
		LightFlash.MaxRadius = RadiusOfLight;
		LightFlash.MaxBrightness = 255;
		LightFlash.BurnLevel = 10;
		LightFlash.LightEffect = LE_Cylinder;


		// create a red halo at top of pit where player can see it
		Loc = Location;
		Loc.Z += 200;
		FireBurst = Spawn( class'CTV_ExplosionHalo',,, Loc, );
		FireBurst.BurnLevel = 4;
		FireBurst.DrawScale = 50;
		FireBurst.DeltaScale = 1.0;
		FireBurst.LifeSpan = 1.0;
	}
	else
		Spawn( class'Zap_Explosion', self, , Location + Vect( 0,0,100 ), Rotator( Vect( 0,0,1 ) ) );		
}

function DestroyActor( Actor Other )
{
	local inventory inv;

	if( Pawn( Other ) != None )
	{
		if( Other != Level.Player )
			Spawn( class'Zap_Explosion', self, , Other.Location + Vect( 0,0,150 ), Rotator( Vect( 0,0,1 ) ) );		
		else
			Spawn( class'Zap_Explosion', self, , Other.Location, Rotator( Vect( 0,0,1 ) ) );		

		Instigator = level.Player;
		HurtRadius( 10000, 250, 'exploded', 0, Other.Location );	
		if( Other != Level.Player )
			Other.Destroy();
		else
		{
			Other.Style = STY_Blended;
			Other.ScaleGlow = 0.0;

			// clear out any attached items
			inv = Level.Player.Inventory;

			while( inv != None )
			{
				inv.bHidden = true;		// set all the items back hidden again
				inv = inv.Inventory;
			}
		}
	}
}

event Touch( Actor Other )
{
	if( ShuttingDown == false )
		DestroyActor( Other );
}

event Bump( Actor Other )
{
	if( ShuttingDown == false )
		DestroyActor( Other );
}

/*****************************************************************************
  FUNCTION      SpawnParticleBurst
*****************************************************************************/
function SpawnParticleBurst()
{
	local int n;
	local float Degree;
	local int Count;

	Count = 0;
	for( n=0; n<NumParticles; ++n )
	{
		if( Particle[n] == None )
		{
			Particle[n] = Spawn(class'DS9_M4L3_OreProcessorParticle', self,, Location, Rotation ); 
			Particle[n].Index = n;

			Degree = FRand();
		
			Particle[n].ZHeight =  50 + 50 * Degree;
			Particle[n].ZVelocity = 5 + Degree * 8;

			Particle[n].EnergyBase = 1 + Degree * 10;
			Particle[n].Energy = Particle[n].EnergyBase;

			++Count;

			if( Count > 15 )
				break;
		}
	}
}

/*****************************************************************************
  FUNCTION      ShutDown
*****************************************************************************/
function ShutDown()
{
	AmbientSound = None;
	ShuttingDown = True;					
}

/*****************************************************************************
  FUNCTION      DestroyPlasmaSegments
*****************************************************************************/
function DestroyPlasmaParticles()
{
	local int n;
	for( n = 0; n < NumParticles; ++n )
	{
		if( Particle[n] != None )
			Particle[n].Destroy();
		Particle[n] = None;
	}
}

/*****************************************************************************
  EVENT:		Destroy
*****************************************************************************/
event Destroyed()
{
	DestroyPlasmaParticles();
}

/*****************************************************************************
  FUNCTION      RequestTumbleSound
*****************************************************************************/
function RequestTumbleSound()
{
	if( FallSoundTime > Level.TimeSeconds - 0.2 || !ShuttingDown )
		return;
	PlaySound( Fall, Slot_None ); 
	FallSoundTime = Level.TimeSeconds;
}

/*****************************************************************************
  FUNCTION      RequestRingSound
*****************************************************************************/
function RequestRingSound()
{
	if( RingSoundDelay > Level.TimeSeconds - 0.2 || ShuttingDown )
		return;
	PlaySound( RingSound, Slot_None ); 
	RingSoundDelay = Level.TimeSeconds;
}

/*****************************************************************************
  FUNCTION      RequestZapSound
*****************************************************************************/
function RequestZapSound()
{
	if( ZapSoundDelay > Level.TimeSeconds - 0.2 || ShuttingDown )
		return;
	switch( ZapSoundPhase )
	{
		case 0:
			PlaySound( Zap1, Slot_None );
			break;
		case 1:
			PlaySound( Zap2, Slot_None );
			break;
		case 2:
			PlaySound( Zap3, Slot_None );
			break;
	}
	++ZapSoundPhase;
	if( ZapSoundPhase > 2 )
		ZapSoundPhase = 0;

	ZapSoundDelay = Level.TimeSeconds;
}

/*****************************************************************************
  FUNCTION:		defaultproperties
*****************************************************************************/

