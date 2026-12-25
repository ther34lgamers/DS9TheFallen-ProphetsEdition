/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Has_Teleporter
*
*********************************************************************************/
class Has_Teleporter expands Effects;

var() float ThresholdZ;
var() float SinkSpeed;
var() bool bKillPlayer;

auto state Checking
{
	function Tick( float deltaTime )
	{
		if( Level.Player.Location.Z + Level.Player.Velocity.Z * deltaTime < ThresholdZ )
			Execute();
	}
}

state Sinking
{
	function Tick( float deltaTime )
	{
		Level.Player.Velocity = Vect( 0,0,-1 ) * SinkSpeed;
	}

	function Timer()
	{
		if( bKillPlayer )
			Level.Player.TakeDamage( 25, self, Level.Player.Location, Vect(0,0,0), 'Drowned' );
	}

	event BeginState()
	{
		if( bKillPlayer )
			Level.Player.TakeDamage( 50, self, Level.Player.Location, Vect(0,0,0), 'Drowned' );

		SetTimer( 1.0, true );
	}
}

function Execute()
{
	Level.Player.CameraFlag = 0;
	Level.Player.SetLocation( Location );
	Level.Player.ViewRotation = Rotator( Vect(0,0,-1) );
	Level.Player.AutoHolster();	// put the weapon away 

	GotoState( 'Sinking' );
}


