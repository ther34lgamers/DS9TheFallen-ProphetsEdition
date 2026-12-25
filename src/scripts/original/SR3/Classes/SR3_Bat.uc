/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Bat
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

class SR3_Bat expands DS9_Creature;

/*********************
Editable Variables
*********************/
var(SR3_Bat) float HoverDistance;		// how far we hover from player
var(SR3_Bat) float DiveSpeed;			// how fast we dive at player
var(SR3_Bat) float AlarmDistance;		// distance within which bat becomes alarmed and stops being idle
var(SR3_Bat) float AccuracyError;		// how much bats tend to miss
var(SR3_Bat) float Aggressiveness;		// 0-1 how much we like to attack
var(SR3_Bat) float DiveHeight;			// height we attack from
var(SR3_Bat) bool  bShowBlood;
var(SR3_Bat) float ChancePoisonous;
var(SR3_Bat) float AttackRange;			// how far from start we will go

var localized string PoisonedPlayerString;			// what to say

/*********************
Internal Variables
*********************/
var		float		WaitAttack;			// avoid multiple attacks in a row
var		vector		LandNormal;			// the normal to what we landed on
var		int			WaterTime;			// used by get out of water
var		Vector		Use;				// utility
var		rotator		UseRot;				// utility
var		vector		DiveEnd;			// this is the location we swoop through
var		float		AdjustHoverDistance;
var     float       WaitAttackSnd;
var		float		WaitGlideSnd;
var		float		UseDist;
var		float		RecoverTime;
var		float		WaitAttackTime;

/*********************
Movement Data
*********************/
var		vector		OldLocation;
var		rotator		DestRot;
var		vector		deltaVelocity;
var		vector		oldVelocity;
var		float		MovementThreshold;

#exec MESH C3DIMPORT MESH=SR3_Bat C3DFILE=MODELS\SR3_BadAssBat.c3d

//<Simon 00-06-16>var sound Flap1, Flap2, Flap3, Flap4, Flap5;
//<Simon 00-06-16>var sound Attack1, Attack2, Glide1, Glide2, Glide3, Gush1, Gush2, Gush3, Fall;
var sound Fall;
var sound FlapSound[2];
var sound AttackSound[2];
var sound GlideSound[2];
var sound GushSound[2];

#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Flap_1.wav	NAME=SR3_Bat_Flap1Snd	GROUP="SR3_BadBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Flap_2.wav	NAME=SR3_Bat_Flap2Snd	GROUP="SR3_BadBat"
//<Simon 00-06-16>#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Flap_3.wav	NAME=SR3_Bat_Flap3Snd	GROUP="SR3_BadBat"
//<Simon 00-06-16>#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Flap_4.wav	NAME=SR3_Bat_Flap4Snd	GROUP="SR3_BadBat"
//<Simon 00-06-16>#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Flap_5.wav	NAME=SR3_Bat_Flap5Snd	GROUP="SR3_BadBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Attack1.wav	NAME=SR3_Bat_Attack1Snd	GROUP="SR3_BadBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Attack2.wav	NAME=SR3_Bat_Attack2Snd	GROUP="SR3_BadBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Glide1.wav	NAME=SR3_Bat_Glide1Snd	GROUP="SR3_BadBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Glide2.wav	NAME=SR3_Bat_Glide2Snd	GROUP="SR3_BadBat"
//<Simon 00-06-16>#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Glide3.wav	NAME=SR3_Bat_Glide3Snd	GROUP="SR3_BadBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Gush1.wav	NAME=SR3_Bat_Gush1Snd	GROUP="SR3_BadBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Gush2.wav	NAME=SR3_Bat_Gush2Snd	GROUP="SR3_BadBat"
//<Simon 00-06-16>#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Gush3.wav	NAME=SR3_Bat_Gush3Snd	GROUP="SR3_BadBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Fall.wav	NAME=SR3_Bat_Fall   GROUP="SR3_BadBat"

#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap1.wav	NAME=SR3_BadAssBat_Flap1Snd	GROUP="SR3_BadAssBat"
#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Flap2.wav	NAME=SR3_BadAssBat_Flap2Snd	GROUP="SR3_BadAssBat"

event AnimEnd()
{
	PlayFlapSound();
}

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 90;
	theRange = 90;
}

/*****************************************************************************
  STATE:		PlayAttackSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayAttackSound()
{
	local float ran, pitch;
	local float volume;

	if( WaitAttackSnd > 0 )
		return;
	WaitAttackSnd = 3.0;

	pitch = 1.0 + 0.5 * FRand();

	volume = FRand() * 0.5 + 0.5;

//<Simon 00-06-16>	ran = FRand();

//<Simon 00-06-16>	if( ran < 0.35 )
//<Simon 00-06-16>		PlaySound( Attack1, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else if( ran < 0.7 )
//<Simon 00-06-16>		PlaySound( Attack2, SLOT_NONE, volume, false, ,pitch  );

	PlaySound( AttackSound[Rand(2)], SLOT_NONE, volume, false, ,pitch  );
}


/*****************************************************************************
  STATE:		PlayGlideSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayGlideSound()
{
	local float ran, pitch;
	local float volume;

	if( WaitGlideSnd > 0 )
		return;
	WaitGlideSnd = 3.0;

	pitch = 1.0;

	volume = 0.6;

//<Simon 00-06-16>	ran = FRand();

//<Simon 00-06-16>	if( ran < 0.33 )
//<Simon 00-06-16>		PlaySound( Glide1, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else if( ran < 0.66 )
//<Simon 00-06-16>		PlaySound( Glide2, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else
//<Simon 00-06-16>		PlaySound( Glide3, SLOT_NONE, volume, false, ,pitch  );

	PlaySound( GlideSound[Rand(2)], SLOT_NONE, volume, false, ,pitch  );
}



/*****************************************************************************
  STATE:		PlayGushSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayGushSound()
{
	local float ran, pitch;
	local float volume;

	pitch = 1.0;

	volume = 0.5;

//<Simon 00-06-16>	ran = FRand();

//<Simon 00-06-16>	if( ran < 0.33 )
//<Simon 00-06-16>		PlaySound( Gush1, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else if( ran < 0.66 )
//<Simon 00-06-16>		PlaySound( Gush2, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else
//<Simon 00-06-16>		PlaySound( Gush3, SLOT_NONE, volume, false, ,pitch  );

	PlaySound( GushSound[Rand(2)], SLOT_NONE, volume, false, ,pitch  );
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

	if( Level.Player.UnderWaterSounds() )
		return;

//	pitch = 0.75;

	pitch = 1.0;	// trying bad ass bat flapping

	volume = 0.16;

//<Simon 00-06-16>	ran = FRand();

//<Simon 00-06-16>	if( ran < 0.2 )
//<Simon 00-06-16>		PlaySound( Flap1, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else if( ran < 0.4 )
//<Simon 00-06-16>		PlaySound( Flap2, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else if( ran < 0.6 )
//<Simon 00-06-16>		PlaySound( Flap3, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else if( ran < 0.8 )
//<Simon 00-06-16>		PlaySound( Flap4, SLOT_NONE, volume, false, ,pitch  );
//<Simon 00-06-16>	else
//<Simon 00-06-16>		PlaySound( Flap5, SLOT_NONE, volume, false, ,pitch  );

	PlaySound( FlapSound[Rand(2)], SLOT_NONE, volume, false, 10000, pitch  );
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
		if( HitNormal.Z < 0 ) // ceiling?
			DiveHeight = Location.Z - Level.Player.Location.Z - 20;
		else
			DiveHeight = Location.Z - Level.Player.Location.Z + 100; // search for ceiling

		if( DiveHeight < 10 )
			DiveHeight = 10;

		if( DiveHeight > 400 )
			DiveHeight = 400;

		Velocity = Vect( 0,0,0 );
		Destination = Location + HitNormal * 100 + VRand() * 80;

		GotoState( 'Flying', 'offWall' );
	}

	event Landed( vector HitNormal )
	{
		Destination = Location;
		GotoState( 'Flying', 'soar' );
	}

	function Bump( Actor Other )
	{
		Destination = Location;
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

		Destination = Location;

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
				Destination = StartLocation + VRand() * AttackRange;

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
		{
			GotoState( 'Flying' );
			return;
		}

		Destination = Enemy.Location - Location;
		Destination /= 2;
		Destination += Location;
		Destination.Z = Enemy.Location.Z + DiveHeight; // directly above enemy
	}

	function Tick( float deltaTime )
	{
		DiveHeight += 20 * deltaTime;
		if( DiveHeight > 400 )
			DiveHeight = 400;
	}

	begin:
		FinishAnim();
		SetPhysics( PHYS_Flying );
		AirSpeed = 700;
		AccelRate = 500;
		SetRotationRate( AirSpeed );
		LoopAnim( 'Flying', 3 , 0.1 );
		Goto( 'soar' );

	offWall:
		Velocity = Vect( 0,0,0 );
		MoveTo( Destination, AirSpeed );

	soar:	// fly up and swoop away from enemy	
		if( !Visible() )
			GotoState( 'Shutdown' );

		if( Region.Zone.bWaterZone )
			GotoState( 'GetOutOfWater' );

		if( VSize( Location - StartLocation ) > AttackRange )
			Enemy = None;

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

		if( FRand() < Aggressiveness )
			GoToState( 'Dive' );
		else
			Goto( 'soar' );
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
  STATE:		Dive
  DESCRIPTION:	dive towards enemy
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Dive
{
	function ZoneChange( ZoneInfo NewZone )
	{
		if (NewZone.bWaterZone)
			GotoState( 'GetOutOfWater' );
	}

	function Tick( float deltaTime )
	{
		TickMovement( deltaTime );
	}

	function HitWall( Vector HitNormal, Actor Wall )
	{
		Destination = Location;
		GotoState( 'Flying' );
	}

	function Timer()
	{
		GotoState( 'Flying' );
	}

	begin:
		LoopAnim( 'flying', ,0.1 );
		AirSpeed = DiveSpeed;
		AccelRate = 3000;
		SetRotationRate( AirSpeed );
		Velocity = Vect( 0,0,0 );
		OldVelocity = Vect( 0,0,0 );
		DiveEnd = Enemy.Location + VRand() * AccuracyError;
		DiveEnd.Z = Enemy.Location.Z + Enemy.CollisionHeight + 5; // head strike
	
	dive: // parabolic zooming down
		SetTimer( 3.0, false );

		while( !AtDest() )
		{
			if( Enemy == None )
				break;

			Destination = DiveEnd - Location;
			Destination.Z *= 2;
			Destination += Location;
			Movement( Destination, AirSpeed );
			Velocity = Destination - Location;
			Velocity *= AirSpeed / VSize( Velocity );

			OldVelocity = Velocity;
			Sleep( 0.001 );
			if( Collided() )
			{
				LoopAnim( 'Flying', 3 , 0.1 );
				GotoState( 'Flying' );
			}

			Use = DiveEnd - Enemy.Location;
			Use.Z = 0;
			UseDist = VSize( DiveEnd - Location );

			if( VSize( Use ) < 20 && UseDist < 250 )
				PlayAttackSound();
		
			if( UseDist < 200 )
				PlayGlideSound();
		
			if( RecoverRange() )
				Goto( 'recover' );
		}

	recover:
		RecoverTime = 0;

	keepRecover:
		OldVelocity.Z = 0;
		Velocity.Z = 0;
		Destination = Location + Velocity;
		Movement( Destination, AirSpeed );
		LoopAnim( 'Flying', 3 , 0.1 );
		Sleep( 0.001 );
		if( Collided() )
			GotoState( 'Flying' );
		if( InsideAttackRange() && Level.Player.Health > 0 )
			Attack();
		RecoverTime += 1;
		if( RecoverTime > 60 )
			GotoState( 'Flying' );
		Goto( 'keepRecover' );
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

	if( VSize( Location - StartLocation ) > AttackRange )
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

	if( VSIze( Location - StartLocation ) > AttackRange )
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

	if( WaitAttackTime > 0 )
		return;
	WaitAttackTime = 2.0;

	momentum = Enemy.Location - Location;
	momentum *= 10 / VSize( momentum );
	Enemy.TakeDamage( Rand( 2 ) + 2, self, Location, momentum, 'bitten' );
	
	if( FRand() < ChancePoisonous )
	if( Enemy == Level.Player && !Level.Player.bPoisoned )
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudMessage( PoisonedPlayerString );
		Level.Player.bPoisoned = True;
	}
	
	
	PlayGushSound();

	if( bShowBlood && Level.bHighDetailMode )
		Spawn( class'DS9_BloodSpurt',,, Location - Vect(0,0,20) , Rotation );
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
  STATE:		TakeDamage
  DESCRIPTION:	Bat is on ground
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	local float theDot;
	local vector travelDir;

	if( IsInState( 'Corpse' ) )
		return;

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
//		BroadCastMessage( "HitBack Anim" );
		PlayAnim( 'HitBack',2,0.1 );
	}
	else
	{
//		BroadCastMessage( "HitFront Anim" );
		PlayAnim( 'HitFront',2,0.1 );
	}

	Destination = Location;

	if( IsInState( 'GroundIdle' ) )
		GotoState( 'GroundIdle', 'takeoff' );
	else if( IsInState( 'Idle' ) )
		GotoState( 'Idle', 'takeoff' );
	else if( !IsInState( 'Constrained' ) )
		GotoState( 'Flying' );	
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
			PlaySound( Fall, SLOT_NONE, 0.5, false, ,1.0  );
			SetPhysics( PHYS_Rotating );
		}
		GotoState( 'Corpse', 'hitGround' );
	}
	event HitWall( vector HitNormal, actor Wall)
	{
		Velocity.X = 0;
		Velocity.Y = 0;
		if( HitNormal.Z > 0.8 )
			SetPhysics( PHYS_Rotating );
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
	event HitWall( vector HitNormal, actor Wall )
	{
		GotoState( 'Flying' );
	}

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
			PlayAnim( 'Flying', 1.5, 0.1 );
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
		LoopAnim( 'Flying', 10, 0.1 );	
		SetPhysics( PHYS_Flying );

	escapeWater:
		Buoyancy = 10;
		MoveTo( Location + Vect( 0,0,100 ), 500 );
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
function bool InsideAttackRange()
{
	if( Enemy == None )
		return false;

	Use = Enemy.Location;
	Use.Z += Enemy.CollisionHeight;

	if( VSize( Use - Location ) < 40 )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:	    RecoverRange
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function bool RecoverRange()
{
	if( Enemy == None )
		return true;

	Use = Enemy.Location;
	Use.Z += Enemy.CollisionHeight;

	if( VSize( Use - Location ) < 40 )
		return true;
	return false;
}

/******************************************************************************
****************	Movement		*******************************************
*******************************************************************************/

function TickMovement( float deltaTime )
{
	WaitAttackSnd -= deltaTime;
	WaitGlideSnd-= deltaTime;
	WaitAttackTime -= deltaTime;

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
