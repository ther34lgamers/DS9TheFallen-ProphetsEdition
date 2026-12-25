/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_BadAssBat
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description   General Explosion Class
*
*********************************************************************************/

class SR3_BadAssBat expands DS9_Creature;

/*********************
Editable Variables
*********************/
var(SR3_BadAssBat) float HoverDistance;		// how far we hover from player
var(SR3_BadAssBat) float DiveSpeed;			// how fast we dive at player
var(SR3_BadAssBat) float AlarmDistance;		// distance within which bat becomes alarmed and stops being idle
var(SR3_BadAssBat) float LockToWallRange;	// bat will lock onto wall for starting position if this close
var(SR3_BadAssBat) float DiveHeight;		// bat will lock onto wall for starting position if this close

/*********************
Internal Variables
*********************/
var		bool		bGroundIdle;		// do we go to ground idle
var		float		WaitAttack;			// avoid multiple attacks in a row
var		vector		LandNormal;			// the normal to what we landed on
var		int			WaterTime;			// used by get out of water
var		Vector		Use;				// utility
var		rotator		UseRot;				// utility
var		vector		DiveEnd;			// this is the location we swoop through
var		float		AdjustHoverDistance;
var     float		LastZ;
var		bool		bDyingHitWall;


/*********************
Movement Data
*********************/
var		vector		OldLocation;
var		rotator		DestRot;
var		vector		deltaVelocity;
var		vector		oldVelocity;
var		float		MovementThreshold;

#exec MESH C3DIMPORT MESH=SR3_BadAssBat C3DFILE=MODELS\SR3_BadAssBat.c3d

var sound Honk1, Honk2, Honk3, Honk4;
var sound Flap1, Flap2, Flap3, Flap4, Flap5, Flap6, Flap7, Fall;

#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Honk1.wav	NAME=SR3_BadAssBat_Honk1Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Honk2.wav	NAME=SR3_BadAssBat_Honk2Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Honk3.wav	NAME=SR3_BadAssBat_Honk3Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Honk4.wav	NAME=SR3_BadAssBat_Honk4Snd	GROUP="SR3_BadAssBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap1.wav	NAME=SR3_BadAssBat_Flap1Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap2.wav	NAME=SR3_BadAssBat_Flap2Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap3.wav	NAME=SR3_BadAssBat_Flap3Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap4.wav	NAME=SR3_BadAssBat_Flap4Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap5.wav	NAME=SR3_BadAssBat_Flap5Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap6.wav	NAME=SR3_BadAssBat_Flap6Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap7.wav	NAME=SR3_BadAssBat_Flap7Snd	GROUP="SR3_BadAssBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Fall.wav	NAME=SR3_BadAssBat_FallSnd	GROUP="SR3_BadAssBat"

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 90;
	theRange = 90;
}

event AnimEnd()
{
	PlayFlapSound();
}

/*****************************************************************************
  STATE:		PlayHonkSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayHonkSound( float pitch )
{
	local float ran;
	local float volume;

	volume = 1.0;

	ran = FRand();

	if( ran < 0.25 )
		PlaySound( Honk1, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.5 )
		PlaySound( Honk2, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.75 )
		PlaySound( Honk3, SLOT_NONE, volume, false, ,pitch  );
	else 
		PlaySound( Honk4, SLOT_NONE, volume, false, ,pitch  );	
}

/*****************************************************************************
  STATE:		PlayFlapSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayFlapSound()
{
	local float ran, pitch;
	local float volume;

	pitch = 0.8;

	volume = 1.0;

	ran = FRand();

	if( ran < 0.15 )
		PlaySound( Flap1, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.18 )
		PlaySound( Flap2, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.36 )
		PlaySound( Flap3, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.44 )
		PlaySound( Flap4, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.62 )
		PlaySound( Flap5, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.81 )
		PlaySound( Flap6, SLOT_NONE, volume, false, ,pitch  );
	else 
		PlaySound( Flap7, SLOT_NONE, volume, false, ,pitch  );
}

/*****************************************************************************
  STATE:		Activate
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Activate
{
	begin:
		OriginalPosition();
		GotoState( 'Idle' );
}

/*****************************************************************************
  STATE:		Flying
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Flying
{
	event HitWall( vector HitNormal, actor Wall )
	{
		GotoState( 'Flying', 'soar' );
	}

	event Landed( vector HitNormal )
	{
		GotoState( 'Flying', 'soar' );
	}

	function Bump( Actor Other )
	{
		if( Other == Enemy )
			GotoState( 'Hovering' );
		else
			GotoState( 'Flying', 'soar' );
	}

	function ZoneChange( ZoneInfo NewZone )
	{
		if (NewZone.bWaterZone)
			GotoState( 'GetOutOfWater' );
	}

	function PickSoarDestination()
	{
		local int attempt;
		local actor result;
		local vector hitLocation, hitNormal;
		
		attempt = 0;

		while( attempt < 5 )
		{
			if( Enemy != None )
			{
				Destination = VRand() * DiveHeight;
				Destination.Z = 0;
				Destination *= DiveHeight / VSize( Destination );
				Destination += Enemy.Location;
				Destination.Z = Enemy.Location.Z + DiveHeight; // always above enemy
			}
			else
				Destination = Location + VRand() * 1000;

			// check it
			result = Trace( hitLocation, hitNormal, Destination, Location , false, );
	
			if( result != Level )
				break;
			
			++attempt;
		}
	}

	function PickDiveStartingSpot()
	{
		if( Enemy == None || Level.Player.Region.Zone.bWaterZone )
			GotoState( 'Flying' );

		Destination = Enemy.Location - Location;
		Destination /= 1.3;
		Destination += Location;
		Destination.Z = Enemy.Location.Z + DiveHeight; // directly above enemy
	}

	function BeginState()
	{
		LoopAnim( 'Flying', 3 , 0.1 );
	}

	begin:
		SetPhysics( PHYS_Flying );
		AirSpeed = 700;
		AccelRate = 500;
		FinishAnim();
		SetRotationRate( AirSpeed );

		if( Enemy != None )
		if( Enemy.Region.Zone.bWaterZone )
			Enemy = None;


	soar:	// fly up and swoop away from enemy	
		LoopAnim( 'Flying', 3 , 0.1 );
		if( !Visible() )
			GotoState( 'Shutdown' );

		if( Enemy == None )
			SearchForEnemy();

//		BroadCastMessage( "Soar" );
		PickSoarDestination();
		
		while( VSize( Destination - Location ) > 200 )
			MoveTo( Destination, AirSpeed );


	prepare:	// get ready to dive bomb enemy
		PickDiveStartingSpot();
//		BroadCastMessage( "Prepare" );
		MoveTo( Destination, AirSpeed );
		Use = Location - Enemy.Location;
		Use.Z = 0;
//		if( VSize( Use ) > 40 )
			GoToState( 'Dive' );
//		else
//			Goto( 'soar' );
}

/*****************************************************************************
  STATE:		Hovering
  DESCRIPTION:	darting back and forth near player
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Hovering
{
	function Tick( float deltaTime )
	{
		if( Enemy != None )
		{
			RotateToFace( Enemy.Location + Vect( 0,0,95 ) ); // addition to make bat look up		
			TickMovement( deltaTime );

			if( WaitAttack > 0 ) 
				WaitAttack -= deltaTime;
		}
		else
			GotoState( 'Flying' );
	}

	event Landed( Vector HitNormal )
	{
		GotoState( 'Flying' );	// stuck on a ledge
	}

	function PickDestination()
	{
		if( Enemy == none )
		{
			GotoState( 'Flying' );
			return;
		}
		
		if( FRand() < 0.3 && WaitAttack <= 0 )
			AdjustHoverDistance = 30;
		else
			AdjustHoverDistance = HoverDistance;
			
		Destination = Location - Enemy.Location;
		Destination.Z = 0;
		Destination *= AdjustHoverDistance / VSize( Destination );
		Destination += VRand() * (HoverDistance * 0.6);
		Destination *= AdjustHoverDistance / VSize( Destination );
		Destination += Enemy.Location;
		Destination.Z = Enemy.Location.Z + Enemy.CollisionHeight;
	}

	begin:
//		BroadCastMessage( "Hovering" );
		PlayHonkSound( 2.0 );
		SetPhysics( PHYS_Flying );
		AccelRate=2000;
		AirSpeed=2000;
		SetRotationRate( AirSpeed );
		LoopAnim( 'Flying', 5.0, 0.1 );

	hover:
		if( Enemy == None || Enemy.Health < 0 || DistToEnemy() > HoverDistance + 250 )
		{
			Enemy = None;
			GotoState( 'Flying' ); // search
		}

		PickDestination();

		while( !AtDest() )
		{
			MovementNoRotate( Destination, AirSpeed );
			Sleep( 0.001 );
			if( Collided() )
				Goto( 'hover' );

			if( AttackRange() && WaitAttack <= 0 )
			{
				PlayHonkSound( 1.0 + FRand() );
				PlayAnim( 'attack', 3, 0.1 );
				Velocity = Vect(0,0,0);
				OldVelocity = Vect(0,0,0);
				AccelRate = 750;
				MovementNoRotate( Enemy.Location + Vect( 0,0,30 ), AirSpeed );
				AccelRate = 2000;
				Sleep( 0.22 );
				Attack();
				FinishAnim();	
				LoopAnim( 'Flying', 5.0, 0.1 );
				WaitAttack = 2.0;
				Goto( 'hover' );
			}
			if ( Region.Zone.bWaterZone )
				GotoState( 'GetOutOfWater' );
		}

		Goto( 'hover' );	// pick a new point and hover
}

/*****************************************************************************
  STATE:		Dive
  DESCRIPTION:	dive towards enemy
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Dive
{
	function Tick( float deltaTime )
	{
		TickMovement( deltaTime );
	}

	begin:
		LoopAnim( 'flying', 2 ,0.1 );
		AirSpeed = DiveSpeed;
		AccelRate = 3000;
		SetRotationRate( AirSpeed );
		Velocity = Vect( 0,0,0 );
		OldVelocity = Vect( 0,0,0 );
		DiveEnd = Enemy.Location;
//		DiveEnd.Z = Enemy.Location.Z + Enemy.CollisionHeight; // head strike
	
	dive: // parabolic zooming down
		while( !AtDest() )
		{
			if( Enemy == None )
				break;

			Destination = DiveEnd - Location;
			Destination.Z *= 2;
			Destination += Location;
			AirSpeed = 2 * VSize( Location - DiveEnd );
			if( AirSpeed > DiveSpeed/4 )
				AirSpeed = DiveSpeed;
			if( AirSpeed < 5 )
				AirSpeed = 5;

			if( VSize( DiveEnd - Enemy.Location ) > 50 )
				AirSpeed = DiveSpeed;

			Movement( Destination, AirSpeed );

//			Velocity = Destination - Location;
//			Velocity *= AirSpeed / VSize( Velocity );
//			OldVelocity = Velocity;
			Sleep( 0.001 );
			if( Collided() )
			{
//				BroadCastMessage( "Dive exit on Collided() ..." );
				LoopAnim( 'Flying', 3 , 0.1 );
				GotoState( 'Flying' );
			}

			if( AttackRange() )
				Attack();

			if( VSize( Enemy.Location - Location ) < 120 )
			{
//				BroadCastMessage( "Dive exit on 120 range ..." );
				OldVelocity.Z = 0;
				Velocity.Z = 0;
				GotoState( 'hovering' );
			}

			if( Location.Z < DiveEnd.Z || VSize( DiveEnd - Location ) < 30 )
			{
//				BroadCastMessage( "Dive exit on dist check ..." );
				GotoState( 'hovering' );
			}
		}

	recover:
		OldVelocity.Z = 0;
		Velocity.Z = 0;
		Destination = Location + Velocity;
		Movement( Destination, AirSpeed );
		LoopAnim( 'Flying', 3 , 0.1 );
		Sleep( 1.0 );
		GotoState( 'Flying' );
}

/*****************************************************************************
  STATE:		ScanForEnemy
  DESCRIPTION:	check for player
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function ScanForEnemy()
{
	local vector v;

	v = Level.Player.Location - Location;

	if( v.x > AlarmDistance || v.x < -AlarmDistance )
		return;

	if( v.y > AlarmDistance || v.y < -AlarmDistance )
		return;

	if( v.z > AlarmDistance || v.z < -AlarmDistance )
		return;

	if( Level.Player.Region.Zone.bWaterZone )
		return;

	Enemy = Level.Player;
}

/*****************************************************************************
  FUNCTION:     Trigger 
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	Enemy = Level.Player;
}

/*****************************************************************************
  STATE:		SearchForEnemy
  DESCRIPTION:	check for player at longer range
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function SearchForEnemy()
{
	local vector v;
	local float searchDist;
	searchDist = 1500;

	v = Level.Player.Location - Location;

	if( v.x > searchDist || v.x < -searchDist )
		return;

	if( v.y > searchDist || v.y < -searchDist )
		return;

	if( v.z > searchDist || v.z < -searchDist )
		return;

	if( Level.Player.Region.Zone.bWaterZone )
		return;

	Enemy = Level.Player;
}

/*****************************************************************************
  STATE:		Attack
  DESCRIPTION:	Give the enemy some pain
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function Attack()
{
	local vector momentum;
	momentum = Enemy.Location - Location;
	momentum *= 3 / VSize( momentum );
	Enemy.TakeDamage( FRand() * 5 + 5, self, Location, momentum, 'bitten' );
}

/*****************************************************************************
  STATE:		Idle
  DESCRIPTION:	Bat is clinging to ceiling or wall
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
auto state Idle
{
	begin:
		if( AlarmDistance > ShutdownRange )
			AlarmDistance = ShutdownRange;
		Enemy = None;
		SetPhysics( PHYS_None ); // don't move
		Velocity = Vect( 0,0,0 );
		DestRot = Rotation;	
//		LoopAnim( 'Idle1',,0.1 ); // this screws up rotation, @#$%!!!!

	idle:		
		ScanForEnemy();

		if( !Visible() )
			GotoState( 'Shutdown' );

		if( Enemy != None )
			GotoState( 'IdleLaunch' );	
		else
		{
			Sleep( 1.0 + FRand() );	// sleep and check in about 2 second
			Goto( 'idle' );
		}
	takeoff:
		GotoState( 'idlelaunch' );
}

/*****************************************************************************
  STATE:		IdleLaunch
  DESCRIPTION:	Bat is clinging to ceiling or wall
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state IdleLaunch
{
	function Tick( float deltaTime )
	{
		TickMovement( deltaTime );
	}

	function Launch()
	{
		local vector X,Y,Z;
		GetAxes(Rotation,X,Y,Z);
		Destination = Location + Z * 50 + X * 10;
	}

	begin:
		PlayAnim( 'TakeOff', 1.5, 0.1 );
		Sleep( 0.6 );
		SetPhysics( PHYS_Flying );
		AccelRate=1000;
		AirSpeed=1000;

		DestRot = Rotation;
		DestRot.Pitch = 0;
		DestRot.Roll = 0;			

		RotationRate.Pitch = 50000;
		RotationRate.Roll = 50000;
		RotationRate.Yaw = 50000;

		Launch(); // determine destination
		MovementNoRotate( Destination, AirSpeed );
		FinishAnim();
		GotoState( 'Flying' );	
}

/*****************************************************************************
  STATE:		Pain
  DESCRIPTION:	Bat just got whupped
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Pain
{
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
		Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );
		
		if( Health <= 0 )
		{
			GotoState( 'Corpse' );
			return;
		}
	}

	begin:
		FinishAnim();
		PlayAnim( 'Flying', 6, 0.1 );
		FinishAnim();
		GotoState( 'Flying' );
}

/*****************************************************************************
  STATE:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	local float theDot;
	local vector travelDir;

	if( IsInState( 'Corpse' ) )
		return;

	PlayHonkSound( 3.0 );

	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );
	
	if( Health <= 0 )
	{
		GotoState( 'Corpse' );
		return;
	}

	travelDir = Vector( Rotation );
	Use = Location - HitLocation;
	theDot = Use dot travelDir;
		
	if( theDot > 0 ) // hit from behind
	{
		PlayAnim( 'HitBack',2,0.1 );
	}
	else
	{
		PlayAnim( 'HitFront',2,0.1 );
	}

	Destination = Location;

	if( IsInState( 'GroundIdle' ) )
		GotoState( 'GroundIdle', 'takeoff' );
	else if( IsInState( 'Idle' ) )
		GotoState( 'Idle', 'takeoff' );
	else if( !IsInState( 'Constrained' ) )
		GotoState( 'Pain' );	
}


/*****************************************************************************
  FUNCTION:     VisibleToPlayer
  DESCRIPTION:
  REVISIONS:    99-10-12 Michel  -started-
*****************************************************************************/
function bool VisibleToPlayer( float maxDistance )
{
	local float dist, theDot;
	local vector v, cam;
	local actor HitActor;
	local vector HitLocation, HitNormal;

	v = Location - Level.Player.OldCameraLocation;

	// calculate the distance
	dist = v.x*v.x + v.y*v.y + v.z*v.z;

	// is it within the sight radius?
	if ( dist > (maxDistance*maxDistance) )
		return false; // too far away

	cam = Vector( Level.Player.OldCameraRotation );

	theDot = v dot cam; // quick check for 180 degree field of view

	if( theDot < 0 )
		return false;

	return true;
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:	Bat is on ground
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Corpse
{
	event Landed( Vector HitNormal )
	{
		Velocity.X = 0;
		Velocity.Y = 0;
		if( HitNormal.Z > 0.8 )
		{
			PlaySound( Fall, SLOT_NONE, 1.0, false, ,1.0  );
			SetPhysics( PHYS_Rotating );
		}
		bAnimLoop = false;
		GotoState( 'Corpse', 'hitGround' );
	}
	event HitWall( vector HitNormal, actor Wall)
	{
		Velocity.X = 0;
		Velocity.Y = 0;
		bAnimLoop = false;
		if( HitNormal.Z > 0.8 )
			SetPhysics( PHYS_Rotating );
	}

	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
	
		if( bDyingHitWall && LastZ == Location.Z ) // we must be stuck in crack
		{
			bAnimLoop = false;
			GotoState( 'Corpse', 'hitGround' );
		}

		LastZ = Location.Z;
	}

	begin:
		 bBlockActors=false;
		 bBlockPlayers=False;
		SetPhysics( PHYS_Falling );
		LoopAnim( 'Death',,0.1 );
	spiral:
		Sleep(1.0);
		Goto( 'spiral' );

	hitGround:
		SetOwner( Level );	// so creature factory knows we are dead
		PlayAnim( 'DeathImpact',,0.2 );
		DesiredRotation.Pitch = 0;
		bRotateToDesired = True;

	corpse:
		Sleep( 30.0 );

		if( !VisibleToPlayer( 1500 ) )
			Destroy();

		Goto( 'corpse' );
}


/*****************************************************************************
  STATE:		GroundIdle
  DESCRIPTION:	Bat is on ground
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state GroundIdle
{
	begin:
		SetPhysics( PHYS_None );	
//		LoopAnim( 'Idle2',, 0.1 );

	idle:		
		ScanForEnemy();

		if( !Visible() )
			GotoState( 'Shutdown' );

		if( Enemy != None )
		{
	takeoff:
			SetPhysics( PHYS_Flying );
			AccelRate = 1000;
			AirSpeed = 1000;
			Destination = Location + Vect( 0,0,40 ) + Vector( Rotation ) * 40;
			PlayAnim( 'TakeOff', 1.5, 0.1 );
			Sleep( 0.6 );
			MoveTo( Destination, AirSpeed );
			FinishAnim();
			GotoState( 'Flying' );	
		}
		else
		{
			Sleep( 1.0 + FRand() );	// sleep and check in about 2 second
			Goto( 'idle' );
		}
}

/*****************************************************************************
  STATE:		GetOutOfWater
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state GetOutOfWater
{
	begin:
		WaterTime = 0;
		LoopAnim( 'Flying', 4, 0.1 );	
		SetPhysics( PHYS_Flying );
		Velocity = Vect( 0, 0, 0 );

	escapeWater:
		Buoyancy = 10;
		Velocity += Vect( 0, 0, 100 );
		MoveTo( Location + Velocity, 500 );
		Sleep( 0.2 );
		++WaterTime;
		if( WaterTime > 5 )
			Destroy();	// drowned

		if ( !Region.Zone.bWaterZone )
			GotoState( 'Flying' );

		Goto( 'escapeWater' );
}

/*****************************************************************************
  FUNCTION:	    SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function SetRotationRate( float speed )
{
	if( speed > 500 )
		speed = 500;

	RotationRate.Yaw	= 200 * speed; 
	RotationRate.Pitch	= 100 * speed;
	RotationRate.Roll	= 50 * speed;
}

/*****************************************************************************
  FUNCTION:	    AttackRange
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function bool AttackRange()
{
	Use = Enemy.Location;
	Use.Z += Enemy.CollisionHeight;

	if( VSize( Use - Location ) < 60 )
		return true;
	return false;
}

/******************************************************************************
****************	Movement		*******************************************
*******************************************************************************/

function TickMovement( float deltaTime )
{
	DoRotation( deltaTime );

	Velocity += deltaVelocity * deltaTime;

	if( VSize( Velocity ) > AirSpeed )
		Velocity *= AirSpeed / VSize( Velocity );
}

function bool Collided()
{
	if( Velocity.X != 0 && Location.X == OldLocation.X )
		return true;
	if( Velocity.Y != 0 && Location.Y == OldLocation.Y )
		return true;
	if( Velocity.Z != 0 && Location.Z == OldLocation.Z )
		return true;

	return false;
}

function RotateToFace( Vector dstFacing )
{
	destRot = Rotator( dstFacing - Location );

	while( destRot.Pitch < 0 )
		destRot.Pitch += 65536;
	while( destRot.Yaw < 0 )
		destRot.Yaw += 65536;	
	while( destRot.Roll < 0 )
		destRot.Roll += 65536;
}

function InterpolateVelocity()
{
	local vector wantVelocity;
	wantVelocity = Destination - Location;

	if( VSize( wantVelocity ) > MovementThreshold-1 )
	{
		wantVelocity *= AirSpeed / VSize( wantVelocity );
		deltaVelocity = wantVelocity - oldVelocity;
		
		if( wantVelocity != oldVelocity )
			deltaVelocity *= AccelRate / VSize( deltaVelocity );
	}
	else
		deltaVelocity = Vect( 0,0,0 );

	oldVelocity = Velocity;
}

function Movement( Vector dst, float Speed )
{
	MovementNoRotate( dst, Speed );
	RotateToFace( dst );
}

function MovementNoRotate( Vector dst, float Speed )
{
	OldLocation=Location;
	bRotateToDesired = false;
	DesiredRotation = Rotation;
	Destination = dst;
	WaterSpeed = Speed;
	AirSpeed = Speed;
	DesiredSpeed = Speed;
	MaxDesiredSpeed = Speed;
	InterpolateVelocity();
}

function float InterpolateAngle( float current, float dest, float rate )
{
	local float diff;

	if( current < dest )
	{
		diff = dest - current;
		if( diff < rate )
			return dest;
		else if( diff > 65536 - rate )
			return dest;
		else if( diff < 65536/2 )
			return (current + rate);
		else 
			return (current - rate);
	}
	else if( current > dest )
	{
		diff = current - dest;
		if( diff < rate )
			return dest;
		else if( diff > 65536 - rate )
			return dest;
		else if( diff < 65536/2 )
			return (current - rate);
		else 
			return (current + rate);
	}	
	else
		return dest;		
}

function DoRotation( float deltaTime )
{
	local rotator NewRot;

	NewRot = Rotation;

		while( DestRot.Pitch < 0 )
			DestRot.Pitch += 65536;
		while( DestRot.Roll < 0 )
			DestRot.Roll += 65536;
		while( DestRot.Yaw < 0 )
			DestRot.Yaw += 65536;


	newRot.Yaw = InterpolateAngle( Rotation.Yaw, DestRot.Yaw, RotationRate.Yaw * deltaTime );
	newRot.Pitch = InterpolateAngle( Rotation.Pitch, DestRot.Pitch, RotationRate.Pitch * deltaTime );
	newRot.Roll = InterpolateAngle( Rotation.Roll, DestRot.Roll, RotationRate.Roll * deltaTime );

	DesiredRotation = newRot;
	SetRotation( newRot );
}


function bool AtDest()
{
	if( VSize( Destination - Location ) < MovementThreshold )
		return true;
	return false;
}
 
function float DistToEnemy()
{
	if( Enemy == None )
		return 0;
	return VSize( Enemy.Location - Location );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
