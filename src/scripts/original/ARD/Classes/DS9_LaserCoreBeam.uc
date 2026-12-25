/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_LaserCoreBeam
*
*  Author        Michel de Messieres
*
*********************************************************************************/

class DS9_LaserCoreBeam expands Effects;

#exec MESH C3DIMPORT MESH=DS9_LaserCoreBeamFX C3DFILE=MODELS\DS9_FederationPhaserRifleBeamFX03.c3d

#exec OBJ LOAD FILE=..\textures\DS9Arduria.utx

const MeshLength = 128;

var Vector Path;			// direction we travel
var Vector Target;			// point we wish to reach
var Vector BeamStart;		// where the beam tip is currently
var int OptimizeTick;
var DS9_LaserCoreBeam beam;	
var bool bReflects;
var float flowRate;

var float movePercent;	// percent we moved

function Tick( float deltaTime )
{
	movePercent += flowRate * deltaTime;
	while( movePercent > 1 )
		movePercent -= 1;
	
	MMPosition();
}

function HarmPlayer()
{
	local Actor A;
	local Vector HitLocation, HitNormal;
	local Vector Momentum;

	++OptimizeTick;

	if( OptimizeTick > 5 )
		OptimizeTick = 0;
	else
		return;

	A = Trace( HitLocation, HitNormal, Location, BeamStart + Path, True );	// + path so we are sure to be out of geometry

	if( A == Level.Player )
	{
		// player is annihilated 
		Momentum = Level.Player.Location - HitLocation;
		Momentum *= 100 / VSize( Momentum );
		Spawn( class'DS9.DS9_DisintigrationFX', Level.Player );
		Level.Player.TakeDamage( 10000, Level.Player, HitLocation, Momentum, 'laserCore' );	
	}
}

function PostBeginPlay()
{
	Path = Vector( Rotation );
	BeamStart = Location;
	Target = Location + Path * 1000;	// temp and will be overridden by spawner
}

function ShutDown()
{
	if( beam != None )
		beam.ShutDown();

	GotoState( 'Dying' );
}

function MMSetScaleGlow( float newScaleGlow )
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.GetFirst();
	while( MM != None )
	{
		MM.ScaleGlow = newScaleGlow;	
		MM = MultiMesh.GetNext();
	}

	LightBrightness = newScaleGlow * 255;
}

function MMPosition()
{
	local CTVE_MultiMesh MM;
	local vector v;
	local vector dv;

	if( MultiMesh == None )
		return;

	dv = path * meshLength;

	v = BeamStart - dv * ( 1 - movePercent );

	MM = MultiMesh.GetFirst();

	if( MM == None )
		return;

	// position first
	MM.Location = v;
	MM.Rotation = Rotator( path );

	v += dv;

	MM = MultiMesh.GetNext();

	while( MM != None )
	{
		MM.Location = v;
		MM.Rotation = Rotation;
		v += dv;
		MM = MultiMesh.GetNext();
	}
}

auto state Growing
{
	function AddBeamSection()
	{
		local CTVE_MultiMesh MM;
		local float maxDist;

		maxDist = VSize( Target - BeamStart ) + MeshLength;

		if( bReflects )
			maxDist -= MeshLength;

		if( VSize( Location - BeamStart ) > maxDist )
		{
			SetLocation( Target - Path * 40 );

			if( bReflects )
			if( Path.Z < 0.5 && DS9_LaserCore( Owner ) != None ) // spawn reflection beam
			{
				beam = Spawn( class'DS9_LaserCoreBeam', self, , Target, Rotator( Vect( 0, 0, 1 ) ) );
				beam.Target = Target + Vect( 0, 0, 100 );
			}

			GotoState( 'Idle' );
		}
		else
		{
			MM = NewMultiMesh();
			MM.Location = Location;
			MM.Rotation = Rotation;
			MM.ColorFilter = Vect( 0.2, 0.2, 1 );
			SetLocation( Location + Path * MeshLength );	
		}
	}

	function Timer()
	{
		AddBeamSection();
	}

	function BeginState()
	{
		SetTimer( 0.01, True );
	}

	function Tick( float deltaTime )
	{
		HarmPlayer();
		Global.Tick( deltaTime );
	}

	begin:
}

state Idle
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );

		HarmPlayer();

		if( LifeSpan < 1.0 && LifeSpan != 0.0 )
		{
			LifeSpan = 0.0;
			ShutDown();
		}
	}
}

state Burning
{
	begin:	
		GotoState( 'Dying' );
}

state Dying
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
		ScaleGlow -= deltaTime;
		MMSetScaleGlow( ScaleGlow );
		if( ScaleGlow < 0 )
			Destroy();
	}

	function BeginState()
	{
		ScaleGlow = 1.0;
	}
}

