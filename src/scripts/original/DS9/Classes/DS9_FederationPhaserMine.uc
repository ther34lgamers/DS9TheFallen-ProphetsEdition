/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMine
*
*  Author        Michel de Messieres
*
*  Date          99-11-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/
class DS9_FederationPhaserMine expands Projectile;

#exec OBJ LOAD FILE=Textures\DS9_FedPhseMine.utx PACKAGE=DS9.DS9_FedPhseMine

#exec MESH C3DIMPORT MESH=DS9_FederationPhaserMine C3DFILE=MODELS\FedPhaserMine.c3d
//#exec MESHMAP NEW MESHMAP=DS9_FederationPhaserMine MESH=DS9_FederationPhaserMine
//#exec MESHMAP SETTEXTURE MESHMAP=DS9_FederationPhaserMine NUM=1 TEXTURE=Fed_MineG01
//#exec MESHMAP SETTEXTURE MESHMAP=DS9_FederationPhaserMine NUM=2 TEXTURE=Fed_MineR01

var(DS9_FederationPhaserMine) float  ActivateTimeDelay;		// time between latch to wall and activation
var(DS9_FederationPhaserMine) float  ScanRadius;			// distance which triggers mine
var(DS9_FederationPhaserMine) float  ExploDamage;			// time between latch to wall and activation
var(DS9_FederationPhaserMine) float  ExploRadius;			// distance which triggers mine

var vector StartNormal;
var vector StartLocation;
var float  TotalDist;
var int    ScanWait;
var float  TimerDelay;			// how long between warning and launch
var bool   bLevelMine;			// if spawned from level skip launch
var bool   bLaunched;			// did we launch
var vector BaseOffset;
var bool   bAttached;
var Mover  theBase;
var CTV_TouchZone touchZone;

/************************************
** Sound Data
*************************************/
var sound	TimerSound, StickWallSound, CanisterSound, ServoSound;
#exec AUDIO IMPORT FILE=Sounds\Fed_mine_beep.wav	NAME=DS9_FederationPhaserMine_TimerSound	GROUP="DS9_FederationPhaserMine"
#exec AUDIO IMPORT FILE=Sounds\DS9_GrenadeBounce_1.wav	NAME=DS9_FederationPhaserMine_StickWallSound	GROUP="DS9_FederationPhaserMine"
#exec AUDIO IMPORT FILE=Sounds\Fed_mine_canister.wav	NAME=DS9_FederationPhaserMine_CanisterSound	GROUP="DS9_FederationPhaserMine"
#exec AUDIO IMPORT FILE=Sounds\Fed_mine_servo.wav	NAME=DS9_FederationPhaserMine_ServoSound	GROUP="DS9_FederationPhaserMine"
 

/*****************************************************************************
  FUNCTION:        SpawnTouchZone
*****************************************************************************/
function SpawnTouchZone()
{
	touchZone = Spawn( class'CTV_TouchZone', self, , Location );
	touchZone.SetCollisionSize( ScanRadius, ScanRadius );
}

function PlayTimerSound()
{
	PlaySound( TimerSound, SLOT_Talk, 0.3, false, 1000, 1.0 );
}
 
function PlayServoSound()
{
	PlaySound( ServoSound, SLOT_Talk, 0.5, false, 1000, 1.0 );
}

function PlayCanisterSound()
{
	PlaySound(CanisterSound, SLOT_Talk, 0.4, false, 1000, 1.0 );
}

function PlayStickWallSound()
{
	PlaySound( StickWallSound, SLOT_Talk, 1, false, 256, 0.3 + FRand() * 0.2 );	
}

function PostBeginPlay()
{
	SearchForObjectsToAlert();
}

function ZoneChange( ZoneInfo NewZone )
{
	if( NewZone.IsA( 'DS9_LavaZone' ) )
	{
		SetRotation( Rotator( Vect( 0,0,1 ) ) );
		Destroy();
	}
}

/*****************************************************************************
  STATE:		Launch
  DESCRIPTION:  Mine is being tossed out to stick on floor / wall
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state Launch
{
	event Bump( Actor Other )
	{
	//	if( Other == Owner || Pawn( Other ) == None || Pawn( Other ).Health < 1 )
	//		return;

		if( Other == Level.Player )
			return;	// we don't explode if we hit the player

		if( Mover( Other ) != None )
			return;

		SetRotation( Rotator( Vect(1,0,0 ) ) );
		Destroy();
	}

	event HitWall( Vector HitNormal, Actor Other )
	{
		SetOrientation( Location, HitNormal );
		Disable( 'Tick' );

		if( Other.IsA( 'Ds9_ForceField_Mover' ) )
		{
			SetRotation( Rotator( Vect( 0,0,1 ) ) );
			Destroy();
		}

		if( Mover( Other ) != None )
		{
			BaseOffset = Location - Other.Location;
			bAttached = true;
			theBase = Mover( Other );
		}

		GotoState( 'Launch', 'landed' );
	}

	event Landed( Vector HitNormal )
	{
		SetOrientation( Location, HitNormal );
		Enable( 'Tick' );
		GotoState( 'Launch', 'landed' );
	}

	function SetOrientation( Vector HitLocation, Vector HitNormal )
	{
		local float distTraveled;
		local float percent;
		local vector X, Y, Z;

		distTraveled = VSize( Location - StartLocation );

		TotalDist = VSize( HitLocation - StartLocation );

		percent = distTraveled / TotalDist;

		Z = HitNormal * percent + StartNormal * ( 1 - percent );

		X.X = -Z.Z;
		X.Y = -Z.X;
		X.Z =  Z.Y;	

		Y = Z Cross X;
		X = Y Cross Z;
		
		DesiredRotation = OrthoRotation( X, Y, Z );

		SetRotation( DesiredRotation );
	}

	function Tick( float deltaTime )
	{
		local actor result;
		local vector HitLocation, HitNormal;
		local rotator Rot;

		PreRotate.Yaw += (120000*deltaTime);

		result = Trace( HitLocation, HitNormal, Location + Velocity * 5, Location , false, );

		if( result != Level )
			return; // nothing to do here

		SetOrientation( HitLocation, HitNormal );

		Global.Tick( deltaTime );
	}
 
	landed:
		GotoState( 'Alert' );

	begin:
/* // GARY - Velocity is set from DS9_FederationPhaserMines parent
		Velocity = Vector( Rotation );
		Velocity *= Speed / VSize( Velocity );
		Velocity += Owner.Velocity;
		if( Velocity.Z < 20 )
			Velocity.Z = 20; 
		Velocity.Z += 20;
*/
}

/*****************************************************************************
  STATE:		SetUp
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
auto state SetUp
{
	event Bump( Actor Other )
	{
	//	if( Other == Owner || Pawn( Other ) == None || Pawn( Other ).Health < 1 )
	//		return;

		if( Other == Level.Player )
			return;	// we don't explode if we hit the player

		if( Mover( Other ) != None )
			return;

		SetRotation( Rotator( Vect(1,0,0 ) ) );
		Destroy();
	}

	function BeginState()
	{
		local vector X, Y;
		GetAxes( Rotation, X, Y, StartNormal );
	}

	begin:
		Sleep( 0.001 ); // so changes kick in first
//		PlayAnim( 'Base' );
		StartLocation = Location;
		bRotateToDesired = false;

		if( bLevelMine )
			GotoState( 'Alert' );

		SetPhysics( PHYS_Falling );
		GoToState( 'Launch' );
}

function Tick( float deltaTime )
{
	if( bAttached )
		SetLocation( theBase.Location + baseOffset );
}

// does this min blow up in 3 seconds
function Delayed()
{
	SetTimer( 3.0, false );
}

function Timer()
{
	GotoState( 'Alert', 'trigger' );
}

/*****************************************************************************
  STATE:		Alert
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state Alert
{
	event Bump( Actor Other )
	{
		if( Pawn( Other ) == None )
			return;

		GotoState( 'Alert', 'trigger' );
	}

	event Touch( Actor Other )
	{
		if( Pawn( Other ) == None )
			return;

		GotoState( 'Alert', 'trigger' );
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		if( ! bLevelMine )
			GotoState( 'Alert', 'trigger' );
	}

	function bool Scan()
	{
		local Pawn A;

		ForEach RadiusPawns( class 'Pawn', A, ScanRadius )
		{
			if( A.Health > 0 )
				return true;
		}
		return false;
	}

/*
	function Tick( float deltaTime )
	{
		if( VSize( Level.Player.Location - Location ) < ScanRadius )
			GotoState( 'Alert', 'trigger' );
	}
*/
/*
	function BeginState()
	{
		Disable( 'Tick' );
	}
*/

	trigger:
		Disable( 'Trigger' );
		PlayTimerSound();
		Sleep( TimerDelay + FRand() * 0.3 );
		Destroy();

	begin:
		SetPhysics( PHYS_None );
		PlayStickWallSound();
		Sleep( ActivateTimeDelay );
		SetLight( self );
//		PlayAnim( 'Alert', , 1.0 );	// becoming active
		PlayServoSound();
		Sleep( 0.4 );
//		FinishAnim();

		SpawnTouchZone();

		if( Scan() )
			GotoState( 'Alert', 'trigger' );

	// handle by touch zone now			
/*
		Enable( 'Tick' );

	scan:
		if( Scan() )
			GotoState( 'Alert', 'trigger' );
		Sleep( ScanWait );
		Goto( 'scan' );
	*/
 }

/*****************************************************************************
  STATE:		Exploding
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state Exploding
{
	delayed:
//		Sleep( FRand()/2 ); // random delay so all don't go off at once
//		Goto( 'begin' );

	begin:
		GotoState( 'Eject' );
}

/*****************************************************************************
  STATE:		Eject
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state Eject
{
	function LaunchCanister()
	{
		local vector X, Y, Z;
		local DS9_FederationPhaserMineCanister canister;

		if( bLaunched )
			return;

		BlowUp();

		bLaunched = True;

return;
		GetAxes( Rotation, X, Y, Z );

		canister = Spawn(class'DS9_FederationPhaserMineCanister', Self,, Location + Z * 10, Rotator(Z) );
		canister.Velocity = Z * 250;
		canister.ExploRadius = ExploRadius;
		canister.ExploDamage = ExploDamage;

		if( Z.Z > 0.8 )
		{
			canister.LifeSpan = 0.4 + FRand() / 2;
			canister.Velocity.Z *= ( 1.8 + FRand() * 0.4 );
		}
		
		SetLight( canister );

		LifeSpan = 0.5; // make sure we die
	}

	begin:
		Sleep( 0.4 );
		LightOff();
		LaunchCanister();
		GotoState( 'Dormant' );
}

/*****************************************************************************
  STATE:		Dormant
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
state Dormant
{
	ignores Bump, Touch;

	event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
		Destroy();
	}

	begin:
//		PlayAnim( 'Trigger' );
}

/*****************************************************************************
  EVENT:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	if( damageType == 'Crushed' )
	{
		Destroy();
		return;
	}

	if( LifeSpan == 0.0 )
	{
		if( damageType == 'Exploded' )
			GotoState( 'Exploding', 'delayed' );
		else
		{
			Destroy();
		}
	}
}


/*****************************************************************************
  EVENT:		Spawned
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Spawned()
{
	bLevelMine = False;
}

/*****************************************************************************
  FUNCTION:		SetLight
  DESCRIPTION:	Do it like this so we can pass info on to the canister
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event SetLight( Actor who)
{
	who.LightBrightness=200;
	who.LightHue=90;
	who.LightSaturation=116;
	who.LightPeriod=0;
	who.LightRadius=1;
	who.LightEffect=LE_NonIncidence;
	who.LightType=LT_Steady;
}

/*****************************************************************************
  FUNCTION:		LightOff
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event LightOff()
{
	LightEffect=LE_None;
	LightType=LT_None;
}

/*****************************************************************************
  EVENT:		Destroyed
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event Destroyed()
{
	if( touchZone != None )
		touchZone.Destroy();

	BlowUp();

	SearchForObjectsToNotify();
}

function MineHurtRadius( float DamageAmount, float DamageRadius, name DamageName, float Momentum, vector HitLocation )
{
	local actor Victims;
	local float damageScale, dist;
	local vector dir;
	local int hitDamage;
	
	if( bHurtEntry )
		return;

	bHurtEntry = true;
	foreach VisibleCollidingActors( class 'Actor', Victims, DamageRadius, HitLocation )
	{
		if( Victims != self )
		{
			dir = Victims.Location - HitLocation;
			dist = FMax(1,VSize(dir));
			dir = dir/dist;
			damageScale = 1 - FMax(0,(dist - Victims.CollisionRadius)/DamageRadius);

			hitDamage = damageScale * DamageAmount;

			if( hitDamage > DamageAmount )
				hitDamage = DamageAmount;

			if( hitDamage < 40 )
				hitDamage = 40;

			// ok, if pawn is within anything but outer perimeter, waste him
			if( VSize( Victims.Location - HitLocation ) < ScanRadius - 50 )
				hitDamage = DamageAmount;

			Victims.TakeDamage
			(
				hitDamage,
				Instigator,
				Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * dir,
				(damageScale * Momentum * dir),
				DamageName
			);
		}
	}
	bHurtEntry = false;
}

/*****************************************************************************
  EVENT:		BlowUp
  DESCRIPTION:	
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
event BlowUp()
{
	local vector x, y, z;
	GetAxes( Rotation, x, y, z );
	
	Instigator = Level.Player;

	MineHurtRadius( 75, ScanRadius, 'Exploded', 850, Location );

	TriggerDamageMovers();

	Spawn(class'Explo.PhotonMine_Explosion', Self,, Location, Rotator( z ) );
}

function TriggerDamageMovers()
{
	local Mover M;
	foreach RadiusActors( class'Mover', M, 350 )
		M.TakeDamage( 20, self, Location, Vect(0,0,0), 'Exploded' );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:  
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
