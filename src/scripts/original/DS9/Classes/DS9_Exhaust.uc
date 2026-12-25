/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Exhaust
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/
class DS9_Exhaust expands DS9_Steam;

var float soundPitchf;

var() vector wind;

function SendMyEvent()
{
	local Actor A;

	if( Event == '' )
		return;

	ForEach AllActors( class 'Actor', A, Event )	// send the event		
		A.Trigger( Self, None );
}

function Generate2( float adjust)
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = 3;		// translucent
	MM.Texture = Texture'DS9_Steam';
	MM.DrawScale = Size;
	MM.LifeSpan = Life;
	MM.ScaleGlow = MaxScaleGlow;
	MM.Location = Location + Vect(0,0,1) * adjust;
	MM.ColorFilter.X  = 1.0;
	MM.ColorFilter.Y  = 0.5;
	MM.ColorFilter.Z  = 0;
	MM.Acceleration = VRand() * 8 + wind;
	MM.Velocity = Vect(0,0,1) * Speed + VRand() * 50;
}

function Produce( float deltaTime )
{
	local float adjust;
	local float dist;
	local int numToGenerate;

	dist = deltaTime * Speed; // we have to cover this much distance

	numToGenerate = rate * deltaTime;

	if( numToGenerate < 1 )
		numToGenerate = 1;

	dist /= numToGenerate; // the steps we need

	while( numToGenerate > 0 )
	{
		Generate2( adjust );
		--numToGenerate;
		adjust += dist;
	}
}

auto state() Generating
{
	function Tick( float deltaTime )
	{
		Produce( deltaTime );
	}
}

state ShuttingDown
{
	function BeginEvent()
	{
		SendMyEvent();
		Super.BeginEvent();
	}

	function Tick( float deltaTime )
	{
		SoundPitchf -= deltaTime * 10;
		if( soundPitchf < 64 )
			soundPitchf = 64;
		SoundPitch = soundPitchf;
		SoundVolume = MaxScaleGlow * Default.SoundVolume;

		Produce( DeltaTime );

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

		Produce( DeltaTime );
	}
}

state Dormant
{
	function BeginEvent()
	{
		SendMyEvent();
		Destroy();
	}
}


