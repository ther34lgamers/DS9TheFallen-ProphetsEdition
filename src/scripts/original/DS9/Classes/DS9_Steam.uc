/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_Steam
*
*  Author        Michel de Messieres
*********************************************************************************/
class DS9_Steam expands Effects;

var()	float	Rate;			// particles per second
var()	float	Size;			// size of particles initially
var()	float	GrowthRate;		// growth of particles per second
var()	float	Life;			// life span of particles
var()	float	MaxScaleGlow;	// max scale glow of particles
var()	float	Speed;			// speed of particles
var()	vector	Color;			// color of particles
var()   float	Radius;			// radius of the turbulence

var(DS9_Steam_More)   float	ShutDownTime;	// time it takes to shut down
var(DS9_Steam_More)   float	StartUpTime;	// time it takes to warm up

var		float	timer;
var		float   saveLife;

#exec TEXTURE IMPORT NAME=DS9_Steam FILE=Textures\DS9_Steam.pcx

#exec TEXTURE IMPORT NAME=DS9_Steam_Icon FILE=Textures\EI_Steam.pcx GROUP=Skins Mips=Off Mask=Off Flags=2


function PostBeginPlay()
{
	if( ! Level.bHighDetailMode )
	{
		Destroy();
		return;
	}

	ColorFilter = Color;

	CreateMultiMeshBase();

	MultiMesh.Use1  = GrowthRate;
	MultiMesh.Use2  = MaxScaleGlow;
	MultiMesh.Use3  = Speed;
	MultiMesh.Phase = Radius;

	GetAxes( Rotation, MultiMesh.Velocity, MultiMesh.Vect1, MultiMesh.Vect2 ); 

	saveLife = Life;

	ScaleGlow = 0.0;	// make sure initial particle is invisible
}

function Generate()
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = 3;		// translucent
	MM.Texture = Texture'DS9_Steam';
	MM.ColorFilter = ColorFilter;
	MM.DrawScale = Size;
	MM.LifeSpan = Life;
	MM.ScaleGlow = MaxScaleGlow;
	MM.Location = Location;
	MM.Phase = 0;	// distance traveled
	MM.Angle = FRand() * 6.28;
}

auto state() Generating
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if( ShutDownTime > 0 )
			GotoState( 'ShuttingDown' );
		else
			GotoState( 'Dormant' );
	}

	function Tick( float deltaTime )
	{
		timer -= deltaTime;
		if( timer < 0 )
		{
			Generate();
			timer += 1.0 / Rate;
		}
	}

	begin:
		Life = saveLife;
}

state ShuttingDown
{
	function Tick( float deltaTime )
	{
		timer -= deltaTime;
		if( timer < 0 )
		{
			Generate();
			timer += 1.0 / Rate;
		}

		Life -= saveLife / ShutDownTime * deltaTime;

		if( Life <= 0 )
			GotoState( 'Dormant' );
	}
}

state StartingUp
{
	function Tick( float deltaTime )
	{
		Life += saveLife / ShutDownTime * deltaTime;

		if( Life >= saveLife )
		{
			Life = saveLife;
			GotoState( 'Generating' );
		}

		timer -= deltaTime;
		if( timer < 0 )
		{
			Generate();
			timer += 1.0 / Rate;
		}
	}
}

state() Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if( StartUpTime > 0 )
			GotoState( 'StartingUp' );
		else
			GotoState( 'Generating' );
	}

	begin:
		Life = 0;
}

