/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_HotSparks
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   Our position and rotation match the fan we are spawning for
*
*********************************************************************************/

/*********************************************************************************
							
							Instructions

			Place DS9_HotSparks so the direction is normal to the surface.
				Example: For a console, the direction should point straight out of the console.

			RangeWidth
			RangeHeight
				This is the range over the surface that sparks will be spawned.
				Sparks are spawned in a plane defined by the direction.

			SparkVelocity
				Approximate speed of sparks

			bEventuallyStops
				If true, sparks will eventually cease ( about a minute later )

			ALl the usual CTVE_generator rules apply.


*********************************************************************************/

class DS9_HotSparks expands CTVE_Generator;

/*****************************************************************************
  Editable Variables   
*****************************************************************************/
var( DS9_HotSparks ) float RangeWidth;			// in plane defined by normal
var( DS9_HotSparks ) float RangeHeight;			// in plane defined by normal
var( DS9_HotSparks ) float SparkVelocity;		// how fast they fly
var( DS9_HotSparks ) bool  bEventuallyStops;	// if true, sparks will die out in about 10 seconds
var( DS9_HotSparks ) float SparkingLife;		// how long all sparks last
var( DS9_HotSparks ) float SparkingRateChange;	// speed rate slows down as it dies
var( DS9_HotSparks ) byte LightHue;				// sets the flashing light
var( DS9_HotSparks ) Vector Color;				// sets the color filter
var( DS9_HotSparks ) bool  bUseLineOfSight;	// do we use line of sight check
var( DS9_HotSparks ) bool  bPointSource;	// do we use single point as source

/*****************************************************************************
  Internal Variables   
*****************************************************************************/
var Vector X, Y, Z;				// the axes
var float InitialLifeSpan;		// the starting lifespan
var DS9_HotSparksLight Light;
var vector LightShift;
var vector seedLocation;			// used to generate a burst
var vector seedVel;
var int OptimizeTick;
var int OriginalMaxGenerated;
var bool bWasTriggered;
var() bool bLightFX;

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

var sound SparkSound[4];

/*****************************************************************************
  FUNCTION:     Generate   
  DESCRIPTION:  Creates 1 new element
*****************************************************************************/
function Generate()
{
	local CTVE_MultiMesh MM;

	MM = InitialActor.MultiMesh.NewUninitialized();

	MM.Style = 3;

	MM.DrawScale = Size + SizeVariance * FRand();
	MM.LifeSpan = ActorLifespan + FRand() * ActorLifespanVariance;
	MM.ScaleGlow = MaxScaleGlow;

	if( bPointSource )
		MM.Location = Location;
	else if( FRand() < 0.8 )
		MM.Location = seedLocation;
	else
		MM.Location = RandomLocation();

	MM.Velocity = X * SparkVelocity * FRand();
	MM.Velocity += seedVel * ( FRand() * 2 - 1 );
	MM.Velocity += VRand() * SparkVelocity * 0.2;

	MM.Acceleration.Z = -600;

	MM.AxisScale.X = 2 * FRand();

	MM.ColorFilter = Color;

	Generated++;
	TimeToGenerate = Rate + RateVariance * FRand();
}

/*****************************************************************************
  FUNCTION:     Spawned
*****************************************************************************/
function Spawned()
{
	Tag='';	// clear the tag - no trigger control
	bIsTriggeredOn = false;
	bIsTriggeredOff = false;
}


function DuplicateHack()
{
	local CTVE_Sparks spark;

	spark = Spawn( class'CTVE_Sparks', Level, , Location, Rotation );

	spark.RangeWidth = RangeWidth;
	spark.RangeHeight = RangeHeight;

	spark.bActive = ! IsInState( 'Dormant' );

	spark.LightHue = LightHue;
	spark.Color = Color;

	spark.bDirectional = ! bPointSource;

	if( spark.MaxWaitTime < 0.2 )
		spark.MaxWaitTime = 0.2;

	spark.Tag = Tag;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	// if we are in the level replace with the new optimized version


	GetAxes( Rotation, X, Y, Z );

	LightShift = Vector( Rotation );
	LightShift *= 10 / VSize( LightShift );
	seedLocation = RandomLocation();

	OriginalMaxGenerated = MaxGenerated;

	DuplicateHack();
	Destroy();
}

/*****************************************************************************
  FUNCTION:     PlayerInRange
*****************************************************************************/
function bool PlayerInRange()
{
	local vector v;
	local float zed;

	if( bUseLineOfSight && InPlayerSight() )
		return true;

	v = Level.Player.Location - Location;
	zed = v.z;
	v.Z = 0;
	if( VSize( v ) < CollisionRadius )
	if( zed < CollisionHeight  && zed > -CollisionHeight )
		return true;
	return false;
}

/*****************************************************************************
  STATE:		Dormant   
*****************************************************************************/
state Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bWasTriggered = True;
		OptimizeTick = 9999;	// so it starts right away
	}

	function Tick( float deltaTime )
	{
		if( bWasTriggered )
		{
			if( bEventuallyStops )
			{
				Rate += deltaTime * SparkingRateChange;	// takes about a minute to die out
		
				SparkingLife -= deltaTime;
				if( SparkingLife <= 0 )
					Destroy();
			}

			++OptimizeTick;
			if( OptimizeTick > 20 )
			{
				if( PlayerInRange() )
					GotoState( 'Generating' );
				OptimizeTick = 0;
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	if( light != None )
		light.Destroy();
	Super.Destroyed();
}


/*****************************************************************************
  STATE:		Repeating   
*****************************************************************************/
state Repeating
{
	function Timer()
	{
		if( bLightFX && light == None )
		{
			light = Spawn( class'DS9_HotSparksLight', self, , Location, );
			light.LightHue = LightHue;
		}
		
		if( light != None )
			light.SetLocation( seedLocation );

		GotoState('Generating');
	}


	function Tick( float deltaTime )
	{
		++OptimizeTick;
		if( OptimizeTick > 50 )
		{
			if( PlayerInRange() == False )
				GotoState( 'Dormant' );
			OptimizeTick = 0;
		}
	}

	function BeginState()
	{
		if( light != None )
			light.Destroy();
		light = none;

		Super.BeginState();
		if( !bPointSource )
			seedLocation = RandomLocation();

		MaxGenerated = FRand() * OriginalMaxGenerated + OriginalMaxGenerated / 2;
		PlaySparkSound();
	}
}

/*****************************************************************************
  FUNCTION:     RandomSeedVel
*****************************************************************************/
function RandomSeedVel()
{
	local vector v;
	v = Location;
	v += ( FRand() - 0.5 ) * Y;
	v += ( FRand() - 0.5 ) * Z;
	seedVel = v * SparkVelocity * 4;
}

/*****************************************************************************
  FUNCTION:     RandomLocation
*****************************************************************************/
function vector RandomLocation()
{
	local vector v;
	v = Location;
	v += ( FRand() - 0.5 ) * RangeWidth  * Y;
	v += ( FRand() - 0.5 ) * RangeHeight * Z;
	return v;
}

/*****************************************************************************
  STATE:     Generating
*****************************************************************************/
state Generating
{
	function Tick( float deltaTime )
	{
		local int count;

		if( bEventuallyStops )
		{
			Rate += deltaTime * SparkingRateChange;	// takes about a minute to die out
		
			SparkingLife -= deltaTime;
			if( SparkingLife <= 0 )
				Destroy();
		}

		Global.Tick( DeltaTime );

		if( InitialActor == None )
		{
			CreateInitialActor();
			InitialActor.CreateMultiMeshBase();
		}

		if( InitialActor != None )
		{
			InitialActor.DisableShutdownForSomeTime( 3.0 ); // keep our child actor alive with us

			while ( Generated < MaxGenerated )
			{
				DeltaTime -= TimeToGenerate;
				if ( DeltaTime > 0.0 )
				{
					Generate();
					++count;
					if( count > 3 )
						break;
				}
				else
				{
					TimeToGenerate = -DeltaTime;
					break;
				} 
			}
		}
		
		if( Generated >= MaxGenerated && MaxGenerated != 0 )	
		{
			if ( bIsRepeatable )
				GotoState('Repeating');
			else
				GotoState('Destroying');
		}
	}
}

/*****************************************************************************
  STATE:		Start   
*****************************************************************************/
auto state Start
{
begin:
		if ( !bIsTriggeredOn )
			GotoState('Generating');		// Start immediately if not triggered
		else
			GotoState('Dormant');			// Wait for a trigger
}

/*****************************************************************************
  FUNCTION:     SpawnSpark
*****************************************************************************/
function SpawnSpark()
{
/*
	local DS9_Spark spark;
	local vector v1, v2;
	local float dist;

	v1 = seedLocation;
	v2 = RandomLocation();
	dist = VSize( v1 - v2 );
	if( dist < RangeWidth / 2 && dist < RangeHeight / 2 )
		return;

	if( dist < 20 )
		return;

	spark = Spawn( class'DS9_Spark', self,,Location, );

	spark.StartLoc = v1;
	spark.FinishLoc = v2;

	spark.StartPath = LightShift;
	spark.FinishPath = LightShift;

	spark.bFade = True;

	spark.FadeSpeed = 3;
*/
}

/*****************************************************************************
  FUNCTION:     PlaySparkSound  
*****************************************************************************/
function PlaySparkSound()
{
	PlaySound( SparkSound[ Rand( ArrayCount(SparkSound) ) ], Slot_None, FRand() * 0.2 + 0.2, false, 600 , 0.97 + FRand() * 0.06 );
}

function bool InPlayerSight()
{
	local vector a, b;

	if( Trace( a, b, Location, Level.Player.OldCameraLocation, false ) != Level )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
