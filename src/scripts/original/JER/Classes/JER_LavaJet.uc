/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_LavaJet
*
*  Author        Michel de Messieres
*********************************************************************************/

class JER_LavaJet expands CTVE_Generator;

var() bool bHarmsPlayer;

#exec OBJ LOAD FILE=..\textures\DS9Jerrado.utx

#exec MESH C3DIMPORT MESH=JER_LavaJet C3DFILE=MODELS\JER_LavaJet.c3d

#exec OBJ LOAD FILE=..\sounds\DS9Jerrado_SFX.uax

var float LightOff;

var sound Blorp, Spurt;

function PostBeginPlay()
{
	SetRotation( Rotator( Vect( 0,0,1 ) ) );

	MultiSkins[0] = Texture'DS9Jerrado.FX.LavaBubble';
}

function Trigger( actor Other, pawn EventInstigator )
{
	MaxGenerated = Generated;
}

function bool PlayerInRange()
{
	local vector v;
	local float zed;
	v = Level.Player.Location - Location;
	zed = v.z;
	v.Z = 0;
	if( VSize( v ) < CollisionRadius )
	if( zed < CollisionHeight  && zed > -CollisionHeight )
		return true;
	return false;
}

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	local float ran;
	ran = FRand() * 30;

//	MM.Location += Vect(0,0,1) * ran;	// smooth out spawns

	MM.Location += Vect( 0, 0, 8 );
	MM.Acceleration = Vect( 0, 0, -500 );
	MM.Velocity += VRand() * 15;

	MM.Velocity.Z += FRand() * 150;

	MM.bUse = false;
}

state Repeating
{
	function BeginState()
	{
//		Super.BeginState(); // don't use timer

		LightOff = ActorLifeSpan;

		Speed = 200 + FRand() * 150;

		MaxGenerated = 25 + FRand() * 5;

		Rate = 0.002 + 0.003 * FRand();

		Rate = 0;

		PlayAnim( 'LavaBubble', , 0.1 );
	}	

	function Tick( float deltaTime )
	{
		LightOff -= deltaTime;

		if( LightOff < 0 )
			LightType=LT_None;
		else
		{
			LightRadius = 20 * FRand();
			LightBrightness = 200 * FRand();
		}

		Super.Tick( deltaTime );
	}

	begin:
		PlaySound( Blorp, Slot_None, 1.0, false, 3200, 1.0 );
		PlayAnim( 'LavaBubble', , 0.1 );
		Sleep( 0.6 );
		PlaySound( Spurt, Slot_None, 1.0, false, 3200, 1.0 );
		GotoState( 'Generating' );
}

state DyingOut
{
	function Tick( float deltaTime )
	{
//		if( ScaleGlow > 0 )
//			ScaleGlow -= deltaTime;
	}

	begin:
		Sleep( RepeatRate + RepeatRateVariance * FRand() );
		GotoState( 'FadingUp' );
}

state FadingUp
{
	function Tick( float deltaTime )
	{
//		if( ScaleGlow < 1 )
//		{
//			ScaleGlow += deltaTime;
//			if( ScaleGlow >= 1 )
				GotoState( 'Repeating' );
//		}

//		if( DrawScale < Default.DrawScale )
//		{
//			DrawScale += deltaTime;
//			if( DrawScale >= Default.DrawScale )
//				GotoState( 'Repeating' );
//		}
	}
}

function HarmPlayer()
{
	local actor A;
	local vector HitNormal, HitLocation;

	if( !bHarmsPlayer )
		return;

	A = Trace( HitLocation, HitNormal, Location, Location + Vect( 0, 0, 150 ), true );

	if( A == Level.Player )
		Level.Player.TakeDamage( 5 + FRand() * 10, None, Location, Vect(0,0,0), 'lava' );
}

function SpawnProjectiles()
{
	local int i;
	local vector v;
	for( i = 0; i < 12; ++i )
	{
		v = Location;
		v.Z += i;
		SPawn( class'JER_LavaParticle', self, , v, Rotator( Vect( 0,0,1 ) + VRand() * 0.4 ) );
	}
}

state Generating
{
	function BeginState()
	{
		Super.BeginState();
		LightType=LT_Steady;

		if( bHarmsPlayer )
			SpawnProjectiles();

	//	HarmPlayer();
	}
	
	function Tick( float deltaTime )
	{
		if( InitialActor != None && InitialActor.bForceStasis == True )
			return;

		while ( MaxGenerated == 0 || Generated < MaxGenerated )
		{
			DeltaTime -= TimeToGenerate;
			if ( DeltaTime > 0.0 )
				Generate();
			else
			{
				TimeToGenerate = -DeltaTime;
				break;
			}
		}
		
		if( Generated >= MaxGenerated && MaxGenerated != 0 )	
		{
			if ( bIsRepeatable )
				GotoState('DyingOut');
			else
				GotoState('Destroying');
		}
	}
}

state Dormant
{
	function Tick( float deltaTime )
	{
		if( PlayerInRange() )
			GotoState( 'Generating' );
	}
}

function Tick( float deltaTime )
{
	if( ! PlayerInRange() )
		GotoState( 'Dormant' );

	LightRadius = 20 * FRand();
	LightBrightness = 200 * FRand();

	Super.Tick( deltaTime );
}

