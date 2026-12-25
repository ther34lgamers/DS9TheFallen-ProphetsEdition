/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ExhaustJet
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*	NOTE: DO NOT USE - USE DS9_EXHAUST !! - OBSELETE
*
*********************************************************************************/
class DS9_ExhaustJet expands CTVE_Generator;

var bool bShuttingDown;
var float soundPitchf;

function PostBeginPlay()
{
	local DS9_Exhaust e;

	// we need to convert to the new system
	e = Spawn( class'DS9_Exhaust', Owner, , Location, Rotation );

	e.Texture = texture'Shared.CTV_ExplosionSmoke';
	e.Size = Size;
	e.Speed = Speed;
	e.Event = Event;
	e.Tag = Tag;
	e.Life = ActorLifeSpan;
	e.SaveLife = e.Life;
	e.Rate = 100;
	e.SoundVolume = SoundVolume;
	e.SoundRadius = SoundRadius;
	e.SoundPitch = SoundPitch;
	e.AmbientSound = AmbientSound;
	e.MaxScaleGlow = MaxScaleGlow;

	Destroy();

	SetRotation( Rotator( Vect( 0,0,1 ) ) );
	soundPitchf = SoundPitch;
}

function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.SetPhysics( PHYS_ExhaustJet );
	InitialActor.Velocity.Z = Speed;
}

state Generating
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bShuttingDown = True;
	}
}

function SendMyEvent()
{
	local Actor A;

	if( Event == '' )
		return;

	ForEach AllActors( class 'Actor', A, Event )	// send the event		
		A.Trigger( Self, None );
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
	MM.Location += Vect(0,0,1) * ran;	// smooth out spawns
	MM.ColorFilter.Y  = 0.5;
	MM.ColorFilter.Z  = 0;

	MM.Acceleration = VRand() * 8 + Vect( 200, 0, 0 );
	MM.Velocity += VRand() * 50;

	MM.ScaleGlow = MaxScaleGlow;
}

state Dormant
{
	function Tick( float deltaTime )
	{
		if( PlayerInRange() )
			GotoState( 'Generating' );

		if( bShuttingDown )
			ShutDown( deltaTime );
	}
}

function ShutDown( float deltaTime )
{
	ActorLifeSpan -= 0.1 * deltaTime;

	if( ActorLifeSpan <= 0.1 )
	{
		MaxGenerated = Generated;
		ActorLifeSpan = 0.05;	// don't want any infinite lifespan mm's on last tick
		SendMyEvent();
		Destroy();
	}

	SoundPitchf -= deltaTime * 10;
	if( soundPitchf < 64 )
		soundPitchf = 64;
	SoundPitch = soundPitchf;

	SoundVolume = MaxScaleGlow * Default.SoundVolume;

	MaxScaleGlow -= deltaTime * 0.1;
	if( MaxScaleGlow < 0 )
		MaxScaleGlow = 0;
}

function Tick( float deltaTime )
{
	if( ! PlayerInRange() )
		GotoState( 'Dormant' );

	if( bShuttingDown )
		ShutDown( deltaTime );
}

function Destroyed()
{
	AmbientSound = None;
	Super.Destroyed();
}

