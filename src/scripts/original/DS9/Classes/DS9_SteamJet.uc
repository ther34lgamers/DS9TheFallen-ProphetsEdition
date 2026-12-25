/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SteamJet
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
* 
*********************************************************************************/

/*********************************************************************************
		
	Set Damage for amount of hurt jet causes.

	If Jet is very large, you might increase JetDamageRadius

		The jet does damage along it's trace line and in a sphere at it's end of JetDamageRadius.

	You can change particle type and size through the CTVE_Generator settings;
			 
*********************************************************************************/

class DS9_SteamJet expands CTVE_Generator;

var( DS9_SteamJet ) float  JetPuffTime;		// how far
var( DS9_SteamJet ) int    Damage;			// damage of jet
var( DS9_SteamJet ) float  JetDamageRadius;	// increase to make jet more deadly range of hurt
var( DS9_SteamJet ) Vector InitialColor;
var( DS9_SteamJet ) bool   bSoundFX;
var( DS9_SteamJet ) bool   bTriggerControl;
var( DS9_SteamJet ) float  DelayTime;
var( DS9_SteamJet ) float  StartKill;		// when steam starts to hurt player
var( DS9_SteamJet ) bool   bUseLineOfSight;
var( DS9_SteamJet ) float  VisibleExtension;	// range from source along axis marking point for line of sight trace

var int Counter;
var vector trueEnd;
var vector SpawnPath;
var byte StartSoundVolume;
var int OptimizeTick;
var bool bHarmedPlayer;
var bool bOkToHarm;
var float accel;
var int OptimizeHarm;
var float BurstTime;

#exec AUDIO IMPORT NAME=DS9_SteamJet_Loop FILE=sounds\pressure_lp_1.wav
#exec AUDIO IMPORT NAME=DS9_SteamJet_Single FILE=sounds\pressure_brst_2.wav

var sound SteamLoop, SteamSingle;

function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.SetPhysics( PHYS_SteamJet );
	InitialActor.SetLocation( Location + Vector( Rotation ) * VisibleExtension );
}

function bool InPlayerSight()
{
	local vector a, b;

	if( Trace( a, b, Location + Vector( Rotation ) * VisibleExtension, Level.Player.OldCameraLocation, false ) != Level )
	{
		return true;
	}

	return false;
}

function bool PlayerInRange()
{
	local vector v;
	local float zed;

	if( Level.Player == None )
		return false;

	if( bUseLineOfSight && InPlayerSight() )
		return true;	

	v = Level.Player.Location - Location;
	zed = v.z;
	v.Z = 0;
	if( VSize( v ) < CollisionRadius )
	if( zed < CollisionHeight  && zed > -CollisionHeight )
	{
		return true;
	}

	return false;
}

function PostBeginPlay()
{
	SpawnPath = Vector( Rotation );
	SpawnPath /= VSize( SpawnPath );
	StartSoundVolume = SoundVolume;

	accel = -Speed / JetPuffTime;

	trueEnd = Location + SpawnPath * Speed * JetPuffTime + SpawnPath * 0.5 * accel * JetPuffTime * JetPuffTime;

	MMEventLocation = -SpawnPath;
}

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	local float ran;
	ran = FRand() * 30;

	// adjust to keep particles from overlapping
	MM.Location += SpawnPath * ran;
	MM.LifeSpan = JetPuffTime + 1.0; // when we hit 1.0 we switch to puff phase
	MM.ScaleGlow = MaxScaleGlow;
	MM.ColorFilter = InitialColor;
	MM.bUse = false;
	MM.Acceleration = SpawnPath * accel;

	++Counter;
	if( Counter == MaxGenerated / 2 )
		bOkToHarm = true;
}

function Tick( float deltaTime )
{
	if( BurstTime > StartKill && BurstTime < JetPuffTime + 0.5 && Damage > 0 )
		HarmPlayer();

	BurstTime += deltaTime;
}

function HarmPlayer()
{
	if( Level.Player == None )
		return;

	if( bHarmedPlayer )
		return;

	++OptimizeHarm;

	if( OptimizeHarm > 5 )
		OptimizeHarm = 0;
	else
		return;

	// check end
	if( VSize( trueEnd - Level.Player.Location ) < JetDamageRadius )
	{
		bHarmedPlayer = true;
		Level.Player.TakeDamage( Damage, None, Location, Vect(0,0,0), 'explosion' ); 
	}

	// test along path
	TestHit( trueEnd - SpawnPath * JetDamageRadius, Location );
}

/*****************************************************************************
  STATE:		Sleeping   
*****************************************************************************/
state Sleeping
{
	function UnTrigger( actor Other, pawn EventInstigator )
	{
		if ( bIsTriggeredOff )
			GotoState('Dormant');
	}

	begin:
		Sleep( DelayTime );
		GotoState( 'Generating' );
}

/*****************************************************************************
  STATE:		Dormant   
*****************************************************************************/
state Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if( DelayTime > 0 )
			GotoState( 'Sleeping' );
		else
			GotoState('Generating');	
	}

	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );

		if( !bTriggerControl && bIsRepeatable )
		{
			++OptimizeTick;

			if( OptimizeTick > 40 )
			{
				if( bIsRepeatable )
				{
					if( PlayerInRange() )
						GotoState( 'Repeating' );
				}

				OptimizeTick = Rand(5);	// don't want them in sync
			}	
		}
	}
}

/*****************************************************************************
  STATE:		Generating   
*****************************************************************************/
state Generating
{
	function UnTrigger( actor Other, pawn EventInstigator )
	{
		Super.UnTrigger( Other, EventInstigator );
	}

	function BeginState()
	{
		BurstTime = 0;
		bHarmedPlayer = False;

		if( RepeatRate > 0.01 ) // if we are not doing continuous
			PlaySound( SteamSingle, Slot_None, 0.65, false, 400 , 0.9 + FRand() * 0.1 );

		Super.BeginState();	// start a new generation sequence
	}
}

/*****************************************************************************
  STATE:		Repeating   
*****************************************************************************/
state Repeating
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		Super.Trigger( Other, EventInstigator );
	}

	function Timer()
	{
		Counter = 0;
		SoundVolume = StartSoundVolume;
		GotoState('Generating');
	}

	function Tick( float deltaTime )
	{
		if( !bTriggerControl )
		{
			++OptimizeTick;
			if( OptimizeTick > 40 )
			{
				if( PlayerInRange() == False )
					GotoState( 'Dormant' );
				OptimizeTick = 0;
			}
		}

		Global.Tick( deltaTime );
	}

	function BeginState()
	{
		OptimizeTick = 100;	// make sure we check on first pass
		BurstTime = 0;
		Super.BeginState();
	}
}

function TestHit( Vector a, Vector b )
{
	local actor test;
	local vector HitLocation, HitNormal;

	test = Trace( HitLocation, HitNormal, b, a, TRUE );

	if( Pawn( test ) != None )
		test.TakeDamage( Damage, test, Location, Vect(0,0,0), 'explosion' );
}

function Destroyed()
{
	AmbientSound = None;
	Super.Destroyed();
}	

