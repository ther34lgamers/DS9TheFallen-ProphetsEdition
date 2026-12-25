 //=============================================================================
// CTVE_Weather.
//=============================================================================
class CTVE_Weather extends Effects
	native;

struct WeatherBlockStruct
{
	var Vector	Pos;
	var float	Radius;
	var float	Height;
	var int 	bCheck;	// do we need to check this one
	var int     bBox;	// is it cubic
	var float   XSize;
	var float   YSize;
	var float   ZSize;
	var float	SpawnRange;
};

/************************************
** Editable Variables
*************************************/

var() float WindForce;				// 0-1 : strength of wind
var() float Intensity;				// 0-1 : how many particles
var() float WindActivity;			// 0-1 : how often wind changes
var() float Chaos;					// 0-1 : random motion

var() bool  bActive;				// trigger event toggles weather on or off

var() bool  bMachineDependent;		// adjust rate based on machine
var() float MaxMachineIntensity;
var() float MinMachineIntensity;

var() float Size;					// the size of the particles
var() float SizeVariance;			// the size variance of the particles
var() float MaxScaleGlow;			// the maximum brightness of the particles

var() float CliffDropZ;				// how much to drop particles off of cliffs

var() bool	bInvertWeatherBlockers;	// do we only add particles where there are weather blockers

/************************************
** Internal Variables
*************************************/
var int CheckBlock[ 60 ];	// optimized list of blocks we need to check
var int NumCheckBlocks;

var int NumBlocks;

var WeatherBlockStruct Block[ 60 ];

var vector	DestWind;			// the wind force we are interpolating to
var vector	SeedLocation;		// the center of the storm, optimal
var bool	bCheckBlocks;		// is the system in range of a weather block
var float	WaitCheckBlocks;	// don't update the block list every tick
var() float	MaxLateralVelocity;	// avoid through walls with this
var float   MaxLateralMove;
var float   SpawnRange;			// max distance from center we see particles
var float   DropHeight;			// height above center we drop from
var float	CheckBlockRange;	// in this distance we have to check a weather block
var vector  DropVelocity;		// initial velocity
var bool	bShutDown;			// do we turn off the generator as an optimization
var float	FallRate;			// how fast particles fall
var float   FallRateVariance;	// differences in falling speed
var vector  DestSeedLocation;	// we don't change seedLocation instantly
var rotator CurrentRotation;	// on wind angle
var float	MaxIntensity;		// saves the intensity so we can vary it
var() float   DeltaIntensityRate;	// how fast intensity builds or falls after trigger
var float   DropHeightRange;	// difference in possible heights
var float   AdjustZ;			// if mesh, we need to add some to the height
var float   StartScaleGlow;		// the initial scale glow of the MM  probably 0 

var bool	bPlayerSheltered;	// is the player sheltered
var bool    bCliffZone;			// are we near a cliff
var() bool  bDebugMode;			// do we show debug mode

native (900) final function WeatherTick( float deltaTime );
native (901) final function InitialSetUp();

auto state WeatherState
{
	function Timer()
	{
		local vector x, y, z, p;

		if( ! Level.bHighDetailMode )
			return;

		bCliffZone = false;

		p = WeatherSource();

		GetAxes( Level.Player.Rotation, x, y, z );

		CheckCliff( p + x * 500 );
		CheckCliff( p + x * 250 );
		CheckCliff( p - x * 300 + y * 300 );
		CheckCliff( p - x * 300 - y * 300 );
	}

	begin:
		if( Level.bHighDetailMode && bDirectional == false )
		if( Caps(Level.LevelName) != "M10_SISKOL1B" )
		{
			bDirectional = true; // kludge to avoid engine rebuild - this is to avoid initialsetup repeating right away
			InitialSetUp();	// we need lots of particles right away
		}

		SetTimer( 2.0, true );
}

function vector WeatherSource()
{
	if( CTVE_Hud( Level.Player.myHud ).bLetterBox )
		return Level.Player.OldCameraLocation;
	else 
		return Level.Player.Location;
}

function PostBeginPlay()
{
	Intensity		= FClamp( Intensity, 0.1, 1.0 );

	// block all rain and reduce to 0.1 intensity
	if( DrawType == DT_Mesh )
	{
		if( bInvertWeatherBlockers )
			Intensity = 0.05;
		else
			Intensity = 0.1;
	}
	else // snow
	{
		if( Intensity > 0.1 )
			Intensity = 0.1;
	}

	WindForce		= FClamp( WindForce, 0.0, 1.0 );
	WindActivity	= FClamp( WindActivity, 0.0, 1.0 );
	Chaos			= FClamp( Chaos, 0.0, 1.0 );

	DropVelocity.Z = FallRate;
	DestWind = DropVelocity;
	MaxLateralMove = MaxLateralVelocity * WindForce; // lifespan of mm
	MaxIntensity = Intensity;

	DropHeightRange = WindForce * 1000;
	if( DropHeightRange > 400 )
		DropHeightRange = 400;
	if( DropHeightRange < 200 )
		DropHeightRange = 200;

	DetermineCheckRange();

	if( !bActive )
		Intensity = 0;

	CreateMultiMeshBase();

	ScaleGlow = 0.0;	// make it go away away
	DrawScale = 0.0;    // no really, please go away
}

function CheckCliff( vector v )
{
	local Actor A;

	local vector v1, v2;

	A = Trace( v1, v2, v - Vect( 0,0,100 ), v, false );

	if( A != Level )
		bCliffZone = true;
}

function DetermineCheckRange()
{
	local float time;
	local float dist;
	local float vel;
	local float range;

	dist = DropHeight + DropHeightRange; // max possible dist to fall
	vel = FallRate - FallRateVariance;	 // slowest velocity we can fall
	time = dist / vel;					 // max falling time
	range = MaxLateralMove * time;		 // max distance we can move

	CheckBlockRange = range * -1;
}

function Tick( float deltaTime )
{
	local Vector Y, Z;
	local vector oldPos;

	if( ! Level.bHighDetailMode )
		return;

	oldPos = seedLocation;

	// determine rotation
	Z = Level.Player.OldCameraLocation - Location;
	Y = Z Cross DropVelocity;

	if( DrawType == DT_Mesh )
	{
		if( bCheckBlocks )
			CurrentRotation = OrthoRotation( Vect( 0,0,-100), Y, Z  ); 
		else
			CurrentRotation = OrthoRotation( DropVelocity, Y, Z  );
	}

	if( VSize( WeatherSource() - SeedLocation ) > 2000 ) // did we teleport or something
		WaitCheckBlocks = 0;	// have to check blocks on this tick or we'll have errors

	// these three lines optimize the position of the seed to be most visually beneficial
	DestSeedLocation = WeatherSource() + Level.Player.Velocity;
	DestSeedLocation.X += DropVelocity.X * DropHeight / FallRate; // -neg fallrate works out
	DestSeedLocation.Y += DropVelocity.Y * DropHeight / FallRate;

	SeedLocation = DestSeedLocation;

	if( bCliffZone )
		SetLocation( WeatherSource() - Vect(0,0,1) * ( Level.Player.CollisionHeight + CliffDropZ ) );
	else
		SetLocation( WeatherSource() - Vect(0,0,1) * Level.Player.CollisionHeight ); // at player location

	if( BigMove( oldPos ) )
	{
		bDirectional = true;
		InitialSetUp();
	}
	else 
		bDirectional = false; // kludge to remember if we already inited the snow this camera cut

	WeatherTick( deltaTime );

	
}

function bool BigMove( vector oldPos )
{
	local float d;

	if( CTVE_Hud( Level.Player.myHud ).bLetterBox )
		d = 100;
	else
		d = 500;

	if( VSize( oldPos - seedLocation ) > d && bDirectional == false )
	if( Caps(Level.LevelName) != "M10_SISKOL1B" )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     Trigger   
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	bActive = !bActive;
}

defaultproperties
{
      WindForce=0.300000
      Intensity=0.300000
      WindActivity=0.020000
      Chaos=80.000000
      bActive=True
      bMachineDependent=True
      MaxMachineIntensity=0.500000
      MinMachineIntensity=0.100000
      Size=0.040000
      SizeVariance=0.020000
      MaxScaleGlow=1.000000
      CliffDropZ=400.000000
      MaxLateralVelocity=1000.000000
      SpawnRange=1300.000000
      DropHeight=360.000000
      CheckBlockRange=600.000000
      FallRate=-200.000000
      FallRateVariance=100.000000
      DeltaIntensityRate=0.100000
      Physics=18
      DrawType=1
      bMustNotShutDown=True
}
