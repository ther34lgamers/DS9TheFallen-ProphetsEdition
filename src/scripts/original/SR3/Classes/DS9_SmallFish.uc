/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SmallFish
*
*  Author        Michel de Messieres
*
*  Date          99-10-28
*
*  Portability   Platform dependent (unreal)
*
*  Description   Do not add directly, use DS9_SmallFishSchool
*
*********************************************************************************/

class DS9_SmallFish extends CTV_FlockPawn;

#exec MESH C3DIMPORT MESH=DS9_SmallFishMesh C3DFILE=MODELS\DS9_SR3SmallFish.c3d

var int scatterHits;
var int collideHits;
var float scatterTime;

/*********************
Movement Data
*********************/
var		vector		OldLocation;
var		rotator		DestRot;
var		vector		deltaVelocity;
var		vector		oldVelocity;
var		float		MovementThreshold;

/*********************************************************
 FUNCTION: ElectricJolt
*********************************************************/
function bool ElectricJolt( Vector force, int Damage, Pawn InstigatedBy )
{
	if( Health <= 0 )
		return false;
	AddVelocity( force / mass );
	TakeDamage( Damage, InstigatedBy, Location, Vect(0,0,0), 'electricity' );
	return true;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();
	DrawScale = 2 * FRand() + 1.5;

	if( TricorderName == "Undefined" )
		TricorderName = "";
}

/*****************************************************************************
  FUNCTION:     PickDestination
  DESCRIPTION:
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function PickDestination()
{
	Destination = Flock.Location + FlockOffset;		// get back in formation
		
	FlockOffset += FlockOffsetDrift;

	if( VSize( FlockOffset ) > Flock.FlockRadius || FRand() < 0.1 )
	{
		FlockOffset = VRand() * Flock.FlockRadius;
		FlockOffsetDrift = VRand() * 50;
	}

	// cut the dest in thirds if fish is far away
	if( VSize( Destination - Location ) > Flock.FlockRadius / 2 )
	{
		Destination -= Location;
		Destination *= 0.25;
		Destination += Location;
	}	
}

/*****************************************************************************
  STATE:		ZoneChange
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
singular event ZoneChange( ZoneInfo NewZone )
{
	if ( !NewZone.bWaterZone )
		SetLocation( Flock.Location );
}

/*****************************************************************************
  STATE:	    Scatter
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
state Scatter
{
	function Tick( float deltaTime )
	{
//		TickMovement( deltaTime );
		scatterTime += deltaTime;

		if( VSize( Location - OldLocation ) < 1 )
			GotoState( 'Swimming' );
	}

	function PickScatterDestination()
	{
		if( Flock.Enemy == None )
			return;

		Destination = Location - Flock.Enemy.Location;
		Destination *= 1000 / VSize( Destination );
		Destination += VRand() * 2000;	
		Destination += Flock.Enemy.Location;
		Destination.Z = Location.Z;
	}

	function PickRandomScatterDestination()
	{
		Destination = Location + VRand() * 300;
		Destination.Z = Location.Z;
	}

	function HitWall( Vector HitNormal, Actor Wall )
	{
		Destination = Location + HitNormal * 200;
		Velocity = Vect( 0,0,0 );
		GotoState( 'Scatter', 'DoMove' );
	}

	Begin:	
		if( Health <= 0 )
			GotoState( 'corpse' );

		scatterTime = 0;
		WaterSpeed = 1500;
		AccelRate = 1400;
//		SetRotationRate(); // make sure we get max rotation

		scatterHits = 0;	
		SetPhysics(PHYS_Fish);
		if( !bAnimLoop )
			LoopAnim('sr3_smallfish' , 5 );	

		PickScatterDestination();

	doMove:
		while( !AtDest() )
		{
			Movement( Destination, WaterSpeed );																
			Sleep( 0.5 );
			if( ScatterTime > 2.0 )
				break;
		}

		GotoState( 'Swimming' );
}		
	
/*****************************************************************************
  STATE:	    Swimming
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
Auto State Swimming
{
	function Tick( float deltaTime )
	{
//		TickMovement( deltaTime );
	}

	function HitWall( Vector HitNormal, Actor Wall )
	{
		collideHits++;
		if( collideHits > 100 )
		{
			SetLocation( Flock.Location );
			Destination = Flock.Location;
		}
		else
		{
			Destination = Location + HitNormal * 200;
			Velocity = Vect( 0,0,0 );
		}
		GotoState( 'Swimming', 'DoMove' );
	}

	Begin:
		if( Health <= 0 )
			GotoState( 'corpse' );

		AccelRate = 500;
		SetPhysics(PHYS_Fish);
		collideHits = 0;
	
	Swim:				
		PickDestination();
		SetTheSpeed();

	DoMove:
		MoveTo( Destination, WaterSpeed );
		

	//	SetRotationRate();
		if( !bAnimLoop )
			LoopAnim('sr3_smallfish' , FrameRate, 0.1 );

		Goto( 'swim' );

		/*
	DoMove:
		while( !AtDest() )
		{
			Movement( Destination, WaterSpeed );																
			Sleep( 0.4 );
			if( FRand() < 0.01 )
				PickDestination();
		}
			
		Goto('Swim');
		*/
}

/*****************************************************************************
  FUNCTION:	    SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function SetRotationRate()
{
	local float yawSeed, pitchSeed;
	yawSeed = 250 * WaterSpeed;
	pitchSeed = 130 * WaterSpeed;

	RotationRate.Yaw	= yawSeed + FRand() * yawSeed;
	RotationRate.Pitch	= pitchSeed + FRand() * pitchSeed;
	RotationRate.Roll	= 0;
}

/*****************************************************************************
  FUNCTION:	    SetTheSpeed
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function SetTheSpeed()
{
	local float dist;

	dist = DistanceToFlock();

	WaterSpeed = 0.1 * dist * dist / Flock.FlockRadius;

	if( WaterSpeed > 500 )
		WaterSpeed = 500;

	if( WaterSpeed < Flock.DriftSpeed )
		WaterSpeed = Flock.DriftSpeed;
	WaterSpeed += FRand() * WaterSpeed;


	FrameRate = 2 * WaterSpeed / 500;
	if( FrameRate < 1 )
		FrameRate = 1;
	if( FrameRate > 5 )
		FrameRate = 5;
}

/*****************************************************************************
  FUNCTION:     TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function TakeDamage( int Damage, Actor InstigatedBy, Vector HitLocation,
						Vector Momentum, name DamageType)
{
	Momentum = Momentum/Mass;
	AddVelocity( momentum );

	if( Health <= 0 )
		return; // already dead

	Health -= Damage;

	if( Health <= 0 )
		GotoState( 'Corpse' );
}

/*****************************************************************************
  STATE:	    Corpse
  DESCRIPTION:	Dead fish
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State Corpse
{
	ignores zoneChange;

	Begin:
		bDestroy = true; // don't respawn
		bBlockActors=false;
		bBlockPlayers=False;
		SetPhysics(PHYS_Falling);

		DesiredRotation.Yaw = 0;
		DesiredRotation.Pitch = 0;
		DesiredRotation.Roll = 65535 / 2.0;

		bRotateToDesired = true;

		Buoyancy = Mass * 1.1; // float to surface

	rot:
		Sleep( 2.0 );
		Goto( 'rot' );
}

/******************************************************************************
****************	Movement		*******************************************
*******************************************************************************/

function TickMovement( float deltaTime )
{
	local float speed;

	DoRotation( deltaTime );

	Velocity += deltaVelocity * deltaTime;

	if( Rand(6) == 1 )
	{
		speed = VSize( Velocity );
		if( speed > WaterSpeed )
			Velocity *= WaterSpeed / speed;
	}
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

	DesiredRotation = destRot;

	destRot.Roll = 0;

	while( destRot.Pitch < 0 )
		destRot.Pitch += 65536;
	while( destRot.Yaw < 0 )
		destRot.Yaw += 65536;
}

function InterpolateVelocity()
{
	local vector wantVelocity;
	wantVelocity = Destination - Location;

	if( VSize( wantVelocity ) > MovementThreshold-1 )
	{
		wantVelocity *= WaterSpeed / VSize( wantVelocity );
		deltaVelocity = wantVelocity - oldVelocity;
		deltaVelocity *= AccelRate / VSize( deltaVelocity );

		LastSeenPos = deltaVelocity; // borrowing this var
	}
	else
		deltaVelocity = Vect( 0,0,0 );

	oldVelocity = Velocity;
}

function Movement( Vector dst, float Speed )
{
	MovementNoRotate( dst, Speed );
//	RotateToFace( dst );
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
//	InterpolateVelocity();
}

function DoRotation( float deltaTime )
{
/*
	local rotator NewRot;

	NewRot = Rotation;

	newRot.Yaw = InterpolateAngle( Rotation.Yaw, DestRot.Yaw, RotationRate.Yaw * deltaTime );
	newRot.Pitch = InterpolateAngle( Rotation.Pitch, DestRot.Pitch, RotationRate.Pitch * deltaTime );
	newRot.Roll = InterpolateAngle( Rotation.Roll, DestRot.Roll, RotationRate.Roll * deltaTime );

	DesiredRotation = newRot;

	SetRotation( newRot );
*/
}


function bool AtDest()
{
	if( VSize( Destination - Location ) < MovementThreshold )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:	    DefaultProperties
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/	
