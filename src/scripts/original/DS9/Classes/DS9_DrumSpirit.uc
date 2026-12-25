/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_DrumSpirit
*
*  Author        Michel de Messieres
*********************************************************************************/
class DS9_DrumSpirit expands Effects;

var()	float	Rate;			// particles per second
var()	float	Size;			// size of particles initially
var()	float	Life;			// life span of particles

var		float	timer;
var		float   PossessTime;
var		vector  Offset;

function PostBeginPlay()
{
	CreateMultiMeshBase();
	Velocity = VRand() * 500;
	Offset = VRand() * 20;

	if( DS9_Drum( Owner ) != None )
		DS9_Drum( Owner ).bPossessed = true;
}

function Generate()
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = 3;		// translucent
	MM.Texture = Texture'Firep01';
	MM.ColorFilter = Vect(1,1,1);
	MM.DrawScale = Size;
	MM.LifeSpan = Life;
	MM.ScaleGlow = ScaleGlow;
	MM.Location = Location;
	MM.Velocity = Vect( 0,0,0 );
	MM.Acceleration = Vect( 0,0,0 );
}

function Tick( float deltaTime )
{
	timer -= deltaTime;
	if( timer < 0 )
	{
		Generate();
		timer += 1.0 / Rate;
	}

	Velocity += Acceleration * deltaTime;

	SetLocation( Location + Velocity * deltaTime );
}

function PossessDrum( float deltaTime )
{
	local float d, m;

	if( DS9_Drum( Owner ) == none )
		GotoState( 'Finish' );
	else
	{
		Acceleration = ( Owner.Location + Offset - Location ) * 15;
		
		Offset = VRand() * 150;
		d = VSize( Location - Owner.Location );

		m = VSize( Velocity );

		if( m < 100 )
			Velocity *= 100 / VSize( Velocity );
		else if( m > 100 && m > d * 0.5 )
			Velocity *= d * 0.5 / VSize( Velocity );

		if( possessTime >= 0 )
		{
			if( VSize( Location - Owner.Location ) < 200 )
				PossessTime += deltaTime;

			if( possessTime > 3.0 )
			{
				possessTime = -1.0; // don't repeat while floating up
				DS9_Drum( Owner ).AttackPlayer();
			}
		}
		else 
		{
			possessTime += deltaTime;
			if( possessTime >= 0 ) // done floating drum up
				GotoState( 'Finish' );
		}
	}
}

auto state Possess
{
	function Tick( float deltaTime )
	{
		PossessDrum( deltaTime );
		Global.Tick( deltaTime );
	}
}

state Finish
{
	function Tick( float deltaTime )
	{
		ScaleGlow -= deltaTime;
		Global.Tick( deltaTime );
		if( ScaleGlow <= 0 )
			Destroy();
	}
}

