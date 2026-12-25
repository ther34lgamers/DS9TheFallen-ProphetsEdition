/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaStreamProjectile
*
*  Author        Michel de Messieres 
*
*  Date          99-09-30
*********************************************************************************/

class DS9_PlasmaStreamProjectile expands Projectile;

#exec OBJ LOAD FILE=textures\DS9_PlasmaStreamFX.utx PACKAGE=DS9.DS9_PlasmaStreamFX

#exec TEXTURE IMPORT NAME=DS9_PlasmaStreamDecal FILE=Textures\DS9_PlasmaStreamDecal.PCX


#exec OBJ LOAD FILE=..\sounds\explodebris.uax

// sound
#exec AUDIO IMPORT FILE=Sounds\plsma_lp_1.wav		NAME=DS9_PlasmaThrower_Loop	GROUP="DS9_PlasmaThrower"

#exec AUDIO IMPORT FILE=Sounds\plsma_throw_1.wav	NAME=DS9_PlasmaThrower_A	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_2.wav	NAME=DS9_PlasmaThrower_B	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_3.wav	NAME=DS9_PlasmaThrower_C	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_4.wav	NAME=DS9_PlasmaThrower_D	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_5.wav	NAME=DS9_PlasmaThrower_E	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_on.wav	NAME=DS9_PlasmaThrower_On	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_off.wav	NAME=DS9_PlasmaThrower_Off	GROUP="DS9_PlasmaThrower"

var DS9_PlasmaStreamprojectileDummy dummy;

var sound ExploSound;

enum EMMType
{
	Heavy,
	Light,
	Burst
};

var float Size;
var float MaxSize;
var float LightBrightnessf;

var sound Loop;
var sound Overlay[5];	// played with directional changes
var sound PlasmaOn;
var sound PlasmaOff;

var float LiveTime;

/*****************************************************************************
  FUNCTION:     SoundFX
*****************************************************************************/
function SoundFX()
{	
	if( FRand() < 0.3 )
		PlaySound( Overlay[ Rand( ArrayCount(Overlay) ) ], SLOT_NONE, 1.0, false, 1024 ,0.9 + FRand() * 0.2  );	
}

/*****************************************************************************
  FUNCTION:     SpawnSoundFX
*****************************************************************************/
function SpawnSoundFX()
{
	AmbientSound = Loop;
	PlaySound( PlasmaOn, SLOT_NONE, 1.0, false, 1024 ,1.0  ); 
}

/*****************************************************************************
  FUNCTION:     KillSoundFX
*****************************************************************************/
function KillSoundFX()
{
	AmbientSound = None;
	PlaySound( PlasmaOff, SLOT_NONE, 1.0, false, 1024,1.0  ); 
} 

function SpawnDummy()
{
	if( dummy != None || Owner.IsA( 'DS9_PlasmaThrower' ) == false )
		return;

	dummy = Spawn( class'DS9_PlasmaStreamProjectileDummy', self, , Location, Rotation );

	dummy.Velocity = Velocity;
	dummy.Acceleration = Acceleration;
	dummy.Speed = Speed;
}

function PostBeginPlay()
{
	SpawnSoundFX();

	CreateMultiMeshBase();

	Velocity = Vector( Rotation ) * Speed;

	Acceleration = Vect( 0,0,-400 );

	SpawnDummy();

	if( ! Level.bHighDetailMode )
		LightType = LT_None;
}

function Tick( float deltaTime )
{
	LiveTime += deltaTime;

	SoundFX();

	Size += deltaTime * 3.0;
	if( Size > MaxSize )
		Size = MaxSize;

	Generate( Heavy );
	Generate( Light );
	Generate( Light );

//	Droplet();
}

function Droplet()
{
	local DS9_PlasmaStreamProjectile proj;

	proj = Spawn( class'DS9_PlasmaStreamProjectile', self, , Location );

	proj.SetRotation( Rotator( Vector( Rotation ) * -1 + VRand() ) );
	proj.Speed = 200;
	proj.Velocity = Vector( proj.Rotation ) * Speed;
	proj.Size = FRand();
	proj.MaxSize = proj.Size;
	proj.LightRadius = 3;
	proj.Acceleration = Vect( 0,0,-500 );

}

function Generate( EMMType type )
{
	local CTVE_MultiMesh MM;
	MM = MultiMesh.NewUninitialized();
	MM.Style = 3;		// translucent
	MM.ColorFilter = ColorFilter;
	MM.LifeSpan = 1.0;
	MM.ScaleGlow = 1.0;
	MM.bUse = true;
	MM.Location = Location;

	switch( type )
	{
		case Light:
			MM.Texture = Texture'DS9_GriPThrower.AltFireBall02';
			MM.DrawScale = Size * FRand();
			MM.Velocity = VRand() * 100;
			MM.Acceleration = Vect(0,0,-500) + VRand() * 200;
			break;
		case Heavy:
			MM.Texture = Texture;
			MM.DrawScale = Size;
			MM.Velocity = VRand() * 50;
			MM.Acceleration = Vect(0,0,-500) + VRand() * 50;
			break;
		case Burst:
			MM.Texture = Texture'DS9_GriPThrower.AltFireBall02';
			MM.DrawScale = Size * 0.3;
			MM.Velocity = VRand() * 150;
			MM.Acceleration = Vect( 0,0,-500 );
			break;
	}
}

event HitWall( vector HitNormal, actor Wall )
{
	DoSplat( HitNormal );
}

function GotDummyHit( Actor Other, Vector HitLocation )
{
	ProcessTouch( Other, HitLocation );
}

function DestroyDummy()
{
	if( dummy != None )
		dummy.Destroy();
	dummy = none;
}

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
	local DS9_PlasmaDisintigrationFX fx;

	if( Owner.IsA( 'DS9_PlasmaThrower' ) )
	{
		if( Other == Level.Player && LiveTime < 1.0 )
			return;	// don't bump player if player running forward
	}
	else if( Other == Owner && LiveTime < 1.0 )
		return;

	DestroyDummy();

	if( Owner.IsA( 'DS9_PlasmaThrower' ) )
		Other.TakeDamage( Damage, Level.Player, Location, Vect(0,0,0), myDamageType );
	else
		Other.TakeDamage( Damage, Owner, Location, Vect(0,0,0), myDamageType );


	if( Pawn( other ) != None && Pawn( Other ).Health <= 0 )
		Spawn( class'DS9_FireOnAi', Other );

	if( Pawn( Other ) != None && Pawn( Other ).Health <= 0 )
	{
		fx = Spawn( class'DS9_PlasmaDisintigrationFX', Other );
		fx.SetDisintigrateTime( 6.0 );
	}

	Spawn( class'DS9_PlasmaStreamFX', Other );
	GotoState( 'Splat' );
}

event Landed( Vector HitNormal )
{
	DoSplat( HitNormal );
}

function DoSplat( Vector HitNormal )
{
	local DS9_FirePlasma plasma;
	local actor a;
	local vector hitLocation;

	DestroyDummy();

	a = Trace( hitLocation, hitNormal, Location - HitNormal * CollisionRadius * 2, Location, false );

	if( a != Level )
		hitLocation = Location;

	plasma = Spawn( class'DS9_FirePlasma', self, , Location );
	plasma.FireThick = 10;
	plasma.bFireDieOut = true;
	plasma.lifespaned = 1.0;
	plasma.FireParticleSize = 15.0;
	
	Spawn( class'DS9_PlasmaStreamImpact', self, , Location, Rotator( HitNormal ) );
	SpawnDecal( hitLocation, Rotator( HitNormal ), Texture'DS9_PlasmaStreamDecal', 1 ); // New Decal Code

	GotoState( 'Splat' );
}

state Splat
{
	function Tick( float deltaTime )
	{
		LightBrightnessf -= deltaTime * 255;

		LightBrightness = LightBrightnessf;

		if( LightBrightnessf < 0 )
			Destroy();
	}

	function BeginState()
	{
		local int i;
		for( i = 0; i < 20; ++i )
			Generate( Burst );
 
		Spawn( class'Plasma_Explosion', self, , Location, Rotator( Vect(0,0,1) ) );

		KillSoundFX();
		DestroyDummy();
		bBlockPlayers = false;
		bBlockActors  = false;
		SetPhysics(PHYS_Particle);
		Velocity = Vect(0,0,0);
		Acceleration = Vect(0,0,0);
 		PlaySound( ExploSound, Slot_None, 500.0, false , 20000, 1.0 );
	}
}

function Destroyed()
{
	DestroyDummy();
}

