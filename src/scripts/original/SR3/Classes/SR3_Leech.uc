/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Leech
*
*  Author        Michel de Messieres
*
*  Date          99-10-28
*
*  Portability   Platform dependent (unreal)
*
*  Description   Do not add directly, use SR3_LeechSchool
*
*********************************************************************************/

class SR3_Leech extends CTV_FlockPawn; 

#exec MESH C3DIMPORT MESH=SR3_Leech C3DFILE=MODELS\SR3_Leech.c3d

/*********************
Movement Data
*********************/
var		vector		OldLocation;
var		rotator		DestRot;
var		vector		deltaVelocity;
var		vector		oldVelocity;
var		float		MovementThreshold;
var     float       OptimizeTick;

/*********************
Swarm Behavior - where we are latched onto player
*********************/
var		float		angle;
var     float       height; 
var		bool		bSwarmUp;
var		float		roll;
var		float		minHeight, maxHeight; // depending on water/land set the range of swarming
var     float		heightOffset;
var     bool        bSwarmClockwise;

var		SR3_LeechSchool theSchool;
var		vector		Use;

/*********************
Sound Variables
*********************/
var sound MaggotSound[6];

#exec AUDIO IMPORT FILE=Sounds\maggot_1.wav	NAME=Maggot1	GROUP="SR3_Leech"
#exec AUDIO IMPORT FILE=Sounds\maggot_2.wav	NAME=Maggot2	GROUP="SR3_Leech"
#exec AUDIO IMPORT FILE=Sounds\maggot_3.wav	NAME=Maggot3	GROUP="SR3_Leech"
#exec AUDIO IMPORT FILE=Sounds\maggot_4.wav	NAME=Maggot4	GROUP="SR3_Leech"
#exec AUDIO IMPORT FILE=Sounds\maggot_5.wav	NAME=Maggot5	GROUP="SR3_Leech"
#exec AUDIO IMPORT FILE=Sounds\maggot_6.wav	NAME=Maggot6	GROUP="SR3_Leech"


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

	theSchool = SR3_LeechSchool(Flock); 

	DrawScale = 0.04 + FRand() * 0.01;
	heightOffset = FRand() * Level.Player.CollisionHeight / 2;

	if( FRand() < 0.5 )
		bSwarmClockwise = true;
	else
		bSwarmClockwise = false;
}

/*****************************************************************************
  STATE:		Born
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
auto state Born
{
	begin:
	if( bLeader )
	{
		DrawScale *= 1.2;
		GroundSpeed *= 1.1;
	}

	if( Region.Zone.bWaterZone )
		GotoState( 'swimming' );
	else
		GotoState( 'crawling' );
}

/*****************************************************************************
  FUNCTION:     PickDestination
  DESCRIPTION:
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function PickDestination()
{
//	SetTheSpeed();
	SetRotationRate();

	if( Flock == None )
	{
		BroadCastMessage( "Leech flock = None" );
		return;
	}

	if( theSchool == None )
	{
		BroadCastMessage( "Leech theSchool = None" );
		return;
	}

	if( Flock.Enemy != None )
	{
		if( theSchool.bSwarming || VSize(Level.Player.Location - theSchool.StartLocation ) < theSchool.RoamingRadius )
		{
			// go for ankles if player is standing in water or on the ground
			if( IsInState( 'Swimming' ) && Flock.Enemy.HeadRegion.Zone.bWaterZone == False )
				Destination.Z = Flock.Enemy.Location.Z - Flock.Enemy.CollisionHeight + 5;
			else
				Destination.Z = Flock.Enemy.Location.Z - Flock.Enemy.CollisionHeight + Flock.Enemy.CollisionHeight * FRand() * 2;

				Destination = Flock.Enemy.Location + VRand() * 30;
		}
		else
			Destination = Flock.Location + FlockOffset;
	}
	else
		Destination = Flock.Location + FlockOffset;			// get back in formation

	FlockOffset += FlockOffsetDrift;

	if( VSize( FlockOffset ) > Flock.FlockRadius || FRand() < 0.3 )
	{
		FlockOffset = VRand() * Flock.FlockRadius;
		FlockOffsetDrift = VRand() * 3;
	}

	// cut the dest in thirds if fish is far away
	if( VSize( Destination - Location ) > Flock.FlockRadius / 2 )
	{
		Destination -= Location;
		Destination *= 0.25;
		Destination += Location;
	}
	
	// make sure destination exceeds Unreal's unfortunate threshold of movement which is about 15
	if( VSize( Destination - Location ) < 30 )	// too little
	{
		Destination -= Location;
		Destination *= 30 / VSize( Destination );
		Destination +=	Location;
	}	
}

/*****************************************************************************
  STATE:		ZoneChange
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
event ZoneChange( ZoneInfo NewZone )
{
	if ( NewZone.bWaterZone )
		GotoState( 'Swimming' );
	else
		GotoState( 'Crawling' );
}

/*****************************************************************************
  FUNCTION:		HurtPlayer
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function HurtPlayer()
{
	if( bLeader )
		Level.Player.TakeDamage( Rand(2) + 2, self, Location, Vect(0,0,0), 'bitten' );
	else
		Level.Player.TakeDamage( Rand(2) + 2, self, Location, Vect(0,0,0), 'bitten' );

//	PlayBiteSound();
}

/*****************************************************************************
  FUNCTION:		Attack
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function Attack()
{
	if( IsInState( 'swimming' ) )
		GotoState( 'SwimAttack' );
	else if( IsInState( 'crawling' ) )
		GotoState( 'LandAttack' );		
}

/*****************************************************************************
  STATE:	    SwimAttack
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State SwimAttack
{
	ignores Touch, ZoneChange;

	begin:
		FinishAnim();
		PlayAnim('attackwater' , 1, 0.1 );

		if( Flock != None && Flock.Enemy != None )
			DestRot = Rotator( Flock.Enemy.Location - Location );
		else
			GotoState( 'swimming' );

		Sleep( 0.2 );
		HurtPlayer();
		FinishAnim();

		theSchool.Swarm();
		if( theSchool.bSwarming )
			GotoState( 'swarm' );
		else
			GotoState( 'swimming' );
}

/*****************************************************************************
  STATE:	    SetAxes
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function SetAxes( Vector Y, Vector Z )
{
	DestRot = Rotator( Y );

	if( !bSwarmClockwise )
		DestRot.Roll += 65535 / 4;
	else
		DestRot.Roll -= 65535 / 4;

	if( DestRot.Roll < 0 )
		DestRot.Roll += 65535;
	if( DestRot.Roll > 65535 )
		DestRot.Roll -= 65535;

	SetRotation( DestRot );
}

/*****************************************************************************
  STATE:	    Swarm
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State Swarm
{
	ignores Falling, ZoneChange, Touch, Bump;

	function Timer()
	{
		PlayMaggotSound();
		SetTimer( FRand() / 3 + 0.3, false );
	}

	function Tick( float deltaTime )
	{
		local float deltaAngle;
		local float radius;
		local vector NewLoc;
		local rotator NewRot;
		local vector OldPos;
		local float deltaHeight;

		if( Flock == None || Flock.Enemy == None )
			return;

		OldPos = Location;
		deltaAngle	= 10	* theSchool.SwarmSpeed * deltaTime;
		deltaHeight = 100	* theSchool.SwarmSpeed * deltaTime;

		// sinusoidal helix controls motion of leech
		radius = 5 + 7 * Sin( 6.28 * ( height + heightOffset ) / Flock.Enemy.CollisionHeight );

		if( !bSwarmClockwise )
		{
			angle += deltaAngle;
			if( angle > 6.28 )
				angle -= 6.28;
		}
		else
		{
			angle -= deltaAngle;
			if( angle < 0 )
				angle += 6.28;
		}

		NewLoc.X = Sin( angle ) * radius;
		NewLoc.Y = Cos( angle ) * radius;
		NewLoc.Z = height;
		SetLocation( NewLoc + Flock.Enemy.Location );

		Use = Location - Flock.Enemy.Location;
		Use.Z = 0;

		SetAxes( Location - OldPos, Use );

	//	DoRotation( deltaTime );

		if( bSwarmUp )
		{
			height += deltaHeight;
			if( height > maxHeight )
				bSwarmUp = false;
		}
		else
		{
			height -= deltaHeight;
			if( height < minHeight )
				bSwarmUp = true;
		}
	}

	function BeginState()
	{
		SetPhysics( PHYS_None );
		SetTimer( FRand() / 3 + 0.3, false );
	}

	function bool ShouldStop()
	{
		Use = Level.Player.Velocity;
		Use.Z = 0;

		if( Flock.Enemy == None )
		{
//			log( "Stop Swarm: Flock.Enemy = None" );
			return true;
		}

		if( Level.Player.Health <= 0 )
		{
//			log( "Stop Swarm: Level.Player.Health < 0" );
			return true;
		}

		if( VSize( Use ) > 3 && FRand() < 1.0 / theSchool.Grip  )
		{
//			log( "Stop Swarm: Player moving too fast" );
			return true;
		}
//		else
//			log( "PLAYER IS MOVING SLOWLY AT " $VSize( Use ) );

		if( VSize( Location - Flock.StartLocation ) > Flock.RoamingRadius )
		{
//			log( "Stop Swarm: Player too far from start spot" );
			return true;
		}

		return false;
	}

	begin:					
		bBlockActors=false;

		FinishAnim();
	
		if ( Region.Zone.bWaterZone )
		{
			maxHeight = Flock.Enemy.CollisionHeight / 2;
			minHeight = -Flock.Enemy.CollisionHeight;
		}
		else
		{
			maxHeight = Flock.Enemy.CollisionHeight / 3;
			minHeight = -Flock.Enemy.CollisionHeight;
		}		

		angle = FRand() * 6.28;
		height = Location.Z - theSchool.Enemy.Location.Z;
		bSwarmUp=true;

		LoopAnim('swim' , 2, 0.1 );

	swarm:
		Sleep( 0.2 );

		if( FRand() < 0.01 )
			HurtPlayer();

		if( ShouldStop()  )
			Goto( 'exit' );

		Goto( 'swarm' );

	exit:
		GotoState( 'Crawling' );
}
	
/*****************************************************************************
  STATE:	    Swimming
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State Swimming
{
	Begin:
		AccelRate = 400;
		WaterSpeed = GroundSpeed;
		SetPhysics( PHYS_Fish );
		FinishAnim();

		if( !bAnimLoop )
			LoopAnim('swim' , 2 + FRand() / 2, 0.1 );
		SetRotationRate();
	
	Swim:		
		PickDestination();
		MoveTo( Destination, WaterSpeed );

		if ( !Region.Zone.bWaterZone )
		{
			GotoState( 'Crawling' );
		}

		Goto( 'Swim' );
}

/*****************************************************************************
  STATE:		PlayMaggotSound
*****************************************************************************/
function PlayMaggotSound()
{
	local float pitch, volume, ran;
	local sound theSound;

	pitch = 1.0;
	volume = FRand() * 0.5 + 0.1;

	theSound = MaggotSound[Rand(ArrayCount(MaggotSound))];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false,  ,pitch );
}

/*****************************************************************************
  STATE:		PlayBiteSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
/*
function PlayBiteSound()
{
	local float ran, pitch;
	local float volume;

	return;

	pitch = 1.0;

	volume = 1.0;

	ran = FRand();

	if( ran < 0.2 )
		PlaySound( Bite1, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.4 )
		PlaySound( Bite2, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.6 )
		PlaySound( Bite3, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.8 )
		PlaySound( Bite4, SLOT_NONE, volume, false, ,pitch  );	
	else 
		PlaySound( Bite5, SLOT_NONE, volume, false, ,pitch  );
}
*/

event Touch( Actor Other )
{
	if( Other == Level.Player )
		Attack();
}

/*****************************************************************************
  STATE:	    LandAttack
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State LandAttack
{
	begin:
		FinishAnim();
		PlayAnim('attackwater' , 1, 0.1 );

		if( Flock != None && Flock.Enemy != None )
			DesiredRotation = Rotator( Flock.Enemy.Location - Vect(0,0,40) - Location );
		else
			GotoState( 'crawling' );
		Sleep( 0.2 );
		HurtPlayer();
		FinishAnim();

		theSchool.Swarm();
		if( theSchool.bSwarming )
			GotoState( 'swarm' );
		else
			GotoState( 'crawling' );
}

/*****************************************************************************
  STATE:	    Crawling
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
state Crawling
{
	event Landed( Vector HitNormal )
	{
		SetPhysics( PHYS_SimpleWalking );
		Destination = Location;
		Velocity = Vect(0,0,0);
		Acceleration = Vect(0,0,0);
		GotoState( 'Crawling', 'Crawl' );
	}

	event Falling(  )
	{
		GotoState( 'Crawling', 'Fall' );
	}

	event HitWall( vector HitNormal, actor Wall)
	{
		Destination = Location + HitNormal * 20 + VRand() * 20;
		GotoState( 'Crawling', 'bump' ); // pick a new dest
	}

	function BeginState()
	{
		AccelRate = 40;
	}

	Begin:

		if ( Region.Zone.bWaterZone )
			GotoState( 'Swimming' );

		if( !bAnimLoop )
			LoopAnim( 'swim', , 0.1 );
	
	Fall:
		SetPhysics(PHYS_Falling);
		FinishAnim();

		if( !bAnimLoop )
			LoopAnim('swim' , , 0.1 );

		Sleep( 1.0 );
		Goto( 'Fall' );

	bump:
		MoveTo( Destination, GroundSpeed );

	Crawl:	
		if( !bAnimLoop )
			LoopAnim( 'swim', , 0.1 );
			
		PickDestination();

		Destination.Z = Location.Z;

		if ( Region.Zone.bWaterZone )
			GotoState( 'Swimming' );

		MoveTo( Destination, GroundSpeed );		

		Goto('Crawl');
}

/*****************************************************************************
  STATE:	    Corpse
  DESCRIPTION:	Dead leech
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State Corpse
{
	ignores zoneChange;

	event HitWall( vector HitNormal, actor Wall)
	{
		Velocity = HitNormal * VSize( Velocity );
		if( HitNormal.Z > 0.8 )
			SetPhysics( PHYS_Rotating );	
	}
	event Landed( vector HitNormal )
	{
		Velocity.X = 0;
		Velocity.Y = 0;
		if( HitNormal.Z > 0.8 )
			SetPhysics( PHYS_Rotating );

		SetPhysics( PHYS_None ); // done
	}

	Begin:
		bBlockActors=false;
		bBlockPlayers=False;

		bDestroy = true; // don't respawn

		SetPhysics(PHYS_Falling);

		if( Region.Zone.bWaterZone )
			PlayAnim( 'DeathWater' );
		else
			PlayAnim( 'DeathLand' );

		Buoyancy = Mass / 1.8;

	rot:
		Sleep( 2.0 );
		if( VSize( level.Player.Location - Location ) > 500 )
			Destroy();
		Goto( 'rot' );
}

/*****************************************************************************
  FUNCTION:	    PushLeech
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function PushLeech()
{
	return;

	Velocity = Location - Flock.Enemy.Location;
	Velocity *= 10000 / VSize( Velocity );
	Destination = Location + Velocity;
}

/*****************************************************************************
  FUNCTION:     TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function TakeDamage( int Damage, Actor InstigatedBy, Vector HitLocation, 
						Vector Momentum, name DamageType)
{
	if( DamageType == 'Stomped' )
		return;

	theSchool.bSwarming = false;

	Momentum = Momentum/Mass;
	AddVelocity( momentum ); 

	if( Health <= 0 )
	{
		SetPhysics(PHYS_Falling); // may have been set to none
		return; // already dead
	}

	Health -= Damage;

	if( Health <= 0 )
		GotoState( 'Corpse' );

	FrameRate = FRand() + 0.5;

	if( IsInState( 'swimming' ) || IsInState( 'SwimAttack' )  )
	{
		PlayAnim( 'HitWater', FrameRate );
		GotoState( 'swimming' );
	}
	if( IsInState( 'crawling' ) || IsInState( 'LandAttack' ) )
	{
		PlayAnim( 'HitLand', FrameRate );
		GotoState( 'crawling' );
	}
}

/*****************************************************************************
  FUNCTION:	    SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function SetRotationRate()
{

	local float yawSeed, pitchSeed, rollSeed;
	yawSeed = 50000;
	pitchSeed = 50000;
	rollSeed = 50000;

	RotationRate.Yaw	= yawSeed + FRand() * yawSeed; 
	RotationRate.Pitch	= pitchSeed + FRand() * pitchSeed;

	if( IsInState( 'Swimming' ) )
		RotationRate.Roll	= rollSeed + FRand() * pitchSeed;
	else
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

	WaterSpeed = 4.0 * dist * dist / Flock.FlockRadius;

	if( WaterSpeed > 1000 )
		WaterSpeed = 1000;

	if( dist < Flock.FlockRadius * 2.5 )
	{
		if( WaterSpeed > Flock.DriftSpeed )
			WaterSpeed = Flock.DriftSpeed;
		WaterSpeed += FRand() * 5;
	}

	FrameRate = 2 * WaterSpeed / 500;
	if( FrameRate < 1 )
		FrameRate = 1;
	if( FrameRate > 5 )
		FrameRate = 5;

	if( bLeader )
		WaterSpeed *= 2;

	AirSpeed = WaterSpeed;
}


/******************************************************************************
****************	Movement		*******************************************
*******************************************************************************/

function TickMovement( float deltaTime )
{
	DoRotation( deltaTime );

	Velocity += deltaVelocity * deltaTime;

	if( VSize( Velocity ) > WaterSpeed )
		Velocity *= WaterSpeed / VSize( Velocity );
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

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 90;
	theRange = 50;
}

/*****************************************************************************
  FUNCTION:	    DefaultProperties
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/	
