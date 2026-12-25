/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoFlyingBug
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class DS9_JerradoFlyingBug expands DS9_Creature;

/*********************
Editable Variables
*********************/
var() float HoverDistance;				// how far we hover from player
var() float HuntRadius;					// min dist to be alarmed by player
var() float	SwarmEffectPercent;			// percent chance a bug will respond to another's distress - 0 for no swarm
var() float AttackFromBehindPercent;	// 0-1 desire to attack player from behind

/*********************
Internal Variables
*********************/
var		int		waitAttack;		// avoid multiple attacks in a row
var		vector	LandNormal;		// the normal to what we landed on
var		int		WaterTime;
var		float	AlarmedTime;	// don't land while alarmed
var		bool	bHurtAlarm;		// are we hurt or just buzzed off

var		Texture FragmentTexture;
var		vector	Use;
var		rotator UseRot;
var		vector  ScentLocation;
var		DS9_JerradoFlyingBugProjectile theProj;
var		vector  GrabLoc;
var localized string PoisonedPlayerString;

/*********************
Sounds
*********************/
var sound	Flap1, Flap2, Flap3, Flap4, 
			Voice1, Voice2, Voice3, 
			Scream1, Scream2, Scream3, 
			Wall, Tongue1, Tongue2, Tongue3, Fall;

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Flap1.wav	NAME=JER_FlyingBug_Flap1Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Flap2.wav	NAME=JER_FlyingBug_Flap2Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Flap3.wav	NAME=JER_FlyingBug_Flap3Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Flap4.wav	NAME=JER_FlyingBug_Flap4Snd	GROUP="JER_FlyingBug"

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Voice1.wav	NAME=JER_FlyingBug_Voice1Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Voice2.wav	NAME=JER_FlyingBug_Voice2Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Voice3.wav	NAME=JER_FlyingBug_Voice3Snd	GROUP="JER_FlyingBug"

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Scream1.wav	NAME=JER_FlyingBug_Scream1Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Scream2.wav	NAME=JER_FlyingBug_Scream2Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Scream3.wav	NAME=JER_FlyingBug_Scream3Snd	GROUP="JER_FlyingBug"

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Tongue1.wav	NAME=JER_FlyingBug_Tongue1Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Tongue2.wav	NAME=JER_FlyingBug_Tongue2Snd	GROUP="JER_FlyingBug"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Tongue3.wav	NAME=JER_FlyingBug_Tongue3Snd	GROUP="JER_FlyingBug"

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Wall.wav	NAME=WallSnd	GROUP="JER_FlyingBug"

#exec AUDIO IMPORT FILE=Sounds\SR3_BadAssBat_Fall.wav	NAME=JER_FlyingBug_Fall	GROUP="JER_FlyingBug"

/*********************
Graphics
*********************/

#exec MESH C3DIMPORT MESH=DS9_JerradoFlyingBug C3DFILE=MODELS\DS9_JerradoFlyingBug.c3d

#exec TEXTURE IMPORT NAME=DS9_JerradoFlyingBugFragment FILE=Textures\DS9_JerradoFlyingBug_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

/*****************************************************************************
  STATE:		Attacking
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Attacking
{
	begin:
		if( Enemy != None )
			GrabLoc = Location - Enemy.Location;

		NormalMove();
		SetPhysics( PHYS_Flying );

		PlayAnim( 'AttackTongue', 10 );

		PlayTongueSound();

		Sleep( 0.2 );

		if( Enemy != None )
			Enemy.TakeDamage( FRand() * 2 + 2, self, Location, Vect(0,0,0), 'bitten' );

		FinishAnim();

		Velocity = Vect( 0, 0, 0 );

		waitAttack = 1.5 + FRand();

		GotoState( 'Hovering' );
}

/*****************************************************************************
  STATE:		StingerAttack
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state StingerAttack
{
	begin:
		ScanForPlayer();

		if( Enemy == None ) 
			GotoState( 'Flying' );

		NormalMove();
		SetPhysics( PHYS_Flying );

		Velocity = Vect( 0, 0, 0 );

		if( Enemy != None )
		{
			DesiredRotation = Rotator( Enemy.Location - Location ); // always face player while attacking
			SetRotation( DesiredRotation );
		}

		PlayAnim( 'AttackStinger', 1.0 );
	
		Sleep( 0.5 );

		if( Enemy != None )
		{
			Use = Location - Enemy.Location;
			Use *= 800 / VSize( Use );
			Velocity += Use;	// recoil from the fire

			if( VSize( Enemy.Location - Location ) < 80 )
				GotoState( 'Flying' ); // too close

			Use = Enemy.Location - Location;
			Use *= (CollisionRadius + 2) / VSize( Use ); // offset for fire
			Use += Location;
			Use.Z -= 10 * DrawScale;

			UseRot = Rotator( Enemy.Location + VRand() * 50 - Location );
		}
		else
			GotoState( 'Flying' );
		
		if( Enemy != None )
		{	
			theProj = spawn( class'DS9_JerradoFlyingBugProjectile' ,self,'', Use, UseRot );	
			if( theProj != None )
				theProj.Enemy = Enemy;
		}

		FinishAnim();

		waitAttack = 3;

		GotoState( 'Hovering' );
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:	
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();
	ScentLocation = Location;
}

/*****************************************************************************
  FUNCTION:     ZoneChange
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function ZoneChange( ZoneInfo NewZone )
{
	if( IsInState( 'Corpse' ) )
	{
		SetPhysics( PHYS_Swimming );
		Velocity = Vect( 0,0,0 );
		return;
	}

	if (NewZone.bWaterZone)
		GotoState( 'GetOutOfWater' );
}

/*****************************************************************************
  STATE:		DiveBomb
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state DiveBomb
{
	event HitWall( vector HitNormal, actor Wall)
	{
		Enemy = None;
		GotoState( 'Flying' );
	}

	function Bump( Actor Other )
	{
		if( PlayerPawn( Other ) != None )
		{
			Enemy = Pawn( Other );
			GotoState( 'Attacking' );
		}
	}

	begin:
		NormalMove();
		NoRotation();

		LoopAnim( 'Fly', 7.5 );		// we are attacking so fly in towards player
		SetPhysics( PHYS_Flying );

		if( Enemy != None )
			Destination = Enemy.Location;

	seekEnemy:
		if( Health <= 0 )
			GotoState( 'corpse' );


		if( Enemy == None || Enemy.Health <= 0 )
			GotoState( 'Flying' );

		MoveToward( Enemy, AirSpeed );

		Sleep( 0.1 );

		Goto( 'seekEnemy' );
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
		NoRotation();
		LoopAnim( 'Fly', 10 );	
		SetPhysics( PHYS_Flying );

	escapeWater:
		if( Health <= 0 )
			GotoState( 'corpse' );

		Buoyancy = 10;
		Velocity.Z = 20;
		MoveTo( Location + Velocity, AirSpeed * 2 );
		Sleep( 0.2 );
		++WaterTime;
		if( WaterTime > 5 )
			Destroy();	// drowned

		if ( !Region.Zone.bWaterZone )
			GotoState( 'Flying' );

		Goto( 'escapeWater' );
}
/*****************************************************************************
  STATE:		Hovering
  DESCRIPTION:	darting back and forth near player
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Hovering
{
	function PickDestination()
	{
		if( Enemy == None )
			return;

		if( FRand() < AttackFromBehindPercent )
		{
			// try to get behind player - pick best of 2 positions
			Destination = -1 * Vector( Level.Player.Rotation );
			Destination *= (HoverDistance/2) / VSize( Destination );
			Destination += VRand() * ((HoverDistance/2) * 0.9);
			Destination *= (HoverDistance/2) / VSize( Destination );
			Destination += Enemy.Location;
			Destination.Z += FRand() * 50;
		}
		else // random movement
		{
			Destination = Location - Enemy.Location;
			Destination *= HoverDistance / VSize( Destination );
			Destination += VRand() * (HoverDistance * 0.9);
			Destination *= HoverDistance / VSize( Destination );
			Destination += Enemy.Location;
			Destination.Z += FRand() * 50;
		}
		Destination.Z = Enemy.Location.Z + 30 + FRand() * 10; // favor high angle of attack
	}

	function Bump( Actor Other )
	{
		if( waitAttack < 1 && Pawn( Other ) == Enemy )
			GotoState( 'Attacking' );
	}

	event HitWall( vector HitNormal, Actor Wall )
	{
		GotoState( 'Hovering', 'exit' );
	}

	begin:
		NormalMove();
		NoRotation();
		RotationRate.Roll = 500;
		LoopAnim( 'Fly', 6 );
		SetPhysics( PHYS_Flying );

		if( Enemy != None )
			Destination = Enemy.Location;

	hover:
		// never optimize hover state

		if( Health <= 0 )
			GotoState( 'corpse' );

		if( Enemy == None || Enemy.Health <= 0 )
		{
			Enemy = None;
			GotoState( 'Flying' );
		}
		else
		{
			if( VSize( Location - Enemy.Location ) > HoverDistance + 100 ) // out of range for hover
			{
				Enemy = None;
				GotoState( 'Flying' );
			}

			PickDestination();

			// set the rotation to always face the player
			DesiredRotation = Rotator( Enemy.Location - Location ); // always face player while attacking
			SetRotation( DesiredRotation );

			// set the velocity directly
			// this is better than MoveTo since it gives us a good jerky movement like an insect
			Velocity = Destination - Location;
			Velocity *= 2 * AirSpeed / VSize( Velocity );

			Sleep( 0.1 );	// have to sleep or we are infinite looped
			DesiredRotation = Rotator( Enemy.Location - Location ); // always face player while attacking
			SetRotation( DesiredRotation );
			Sleep( 0.1 );	
			DesiredRotation = Rotator( Enemy.Location - Location ); // always face player while attacking
			SetRotation( DesiredRotation );
			Sleep( 0.1 );
			DesiredRotation = Rotator( Enemy.Location - Location ); // always face player while attacking
			SetRotation( DesiredRotation );
			Sleep( 0.1 );	
			DesiredRotation = Rotator( Enemy.Location - Location ); // always face player while attacking
			SetRotation( DesiredRotation );

			if( FRand() < 0.3 )
				PlayVoiceSound();

			if( waitAttack > 0 )
				--waitAttack;

			if( FRand() < 0.7 && waitAttack <= 0 )	
			{
				if( BehindPlayer() || FRand() < 0.25 ) // are we behind
			 		GotoState( 'DiveBomb' );	// every so often dart in for a strike
				 else
					GotoState( 'StingerAttack' );
			}

			if ( Region.Zone.bWaterZone )
				GotoState( 'GetOutOfWater' );
		}

		Goto( 'hover' );	// pick a new point and hover

	exit:
		MoveTo( Location + VRand() * 50 );
		Goto( 'begin' );
}

/*****************************************************************************
  STATE:		NoRotation
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function NoRotation()
{
	DesiredRotation.Yaw = 0;
	DesiredRotation.Pitch = 0;
	DesiredRotation.Roll = 0;
	bRotateToDesired = False;
}

/*****************************************************************************
  STATE:		PlayFlapSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayFlapSound()
{
	local float ran, pitch;

	pitch = 1.0;

	ran = FRand();

	if( ran < 0.25 )
		PlaySound( Flap1, SLOT_NONE, FRand()/2.5, false, ,pitch  );
	else if( ran < 0.5 )
		PlaySound( Flap2, SLOT_NONE, FRand()/2.5, false, ,pitch  );
	else if( ran < 0.75 )
		PlaySound( Flap3, SLOT_NONE, FRand()/2.5, false, ,pitch  );
	else 
		PlaySound( Flap4, SLOT_NONE, FRand()/2.5, false, ,pitch  );
}

/*****************************************************************************
  STATE:		PlayScreamSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayScreamSound()
{
	local float ran, pitch;

	pitch = 1.0;

	ran = FRand();

	if( ran < 0.33 )
		PlaySound( Scream1, SLOT_NONE, 1.0, false, ,pitch  );
	else if( ran < 0.66 )
		PlaySound( Scream2, SLOT_NONE, 1.0, false, ,pitch  );
	else 		
		PlaySound( Scream3, SLOT_NONE, 1.0, false, ,pitch  );
}

/*****************************************************************************
  STATE:		PlayTongueSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayTongueSound()
{
	local float ran, pitch;

	pitch = 1.0;

	ran = FRand();

	if( ran < 0.33 )
		PlaySound( Tongue1, SLOT_NONE, 1.0, false, ,pitch  );
	else if( ran < 0.66 )
		PlaySound( Tongue2, SLOT_NONE, 1.0, false, ,pitch  );
	else 		
		PlaySound( Tongue3, SLOT_NONE, 1.0, false, ,pitch  );
}

/*****************************************************************************
  STATE:		PlayVoiceSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayVoiceSound()
{
	return;
	
	local float ran, pitch;

	pitch = 1.0;

	ran = FRand();

	if( ran < 0.33 )
		PlaySound( Voice1, SLOT_NONE, FRand()/4 + 0.25, false, ,0.6  );
	else if( ran < 0.66 )
		PlaySound( Voice2, SLOT_NONE, FRand()/4 + 0.25, false, ,0.6  );
	else 
		PlaySound( Voice3, SLOT_NONE, FRand()/4 + 0.25, false, ,0.6  );
}

/*****************************************************************************
  EVENT:		AnimEnd
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
event AnimEnd()
{
	if( IsInState( 'Clinging' ) || IsInState( 'Crawling' ) )
	{

	}
	else
		PlayFlapSound();
}

/*****************************************************************************
  STATE:		Flying
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
auto state Flying
{
	event HitWall( vector HitNormal, actor Wall)
	{
		LandNormal = HitNormal;

		if( AlarmedTime <= 0 )
		{
			if( LandNormal.Z > 0.8 )
				GotoState( 'Crawling' );
			else
				GotoState( 'Clinging' );
		}
		else
			GotoState( 'Flying' );
	}

	event Landed( vector HitNormal )
	{
		if( AlarmedTime <= 0 )
		{
			LandNormal = HitNormal;
			GotoState( 'Crawling' );
		}
	}

	begin:
		RotationRate.Roll = 50000;
		RotationRate.Pitch = 50000;
		RotationRate.Yaw = 120000;

		if( Health <= 0 )
			GotoState( 'corpse' );
		LoopAnim( 'Fly', 5 );
		SetPhysics( PHYS_Flying );

	pickTarget:
		if( !Visible() )
			GotoState( 'Shutdown' );

		if( Optimize( 1500 ) )
			Sleep( 1.0 );

		if( Health <= 0 )
			GotoState( 'corpse' );
	
		if( Enemy != None )
		{
			if( VSize( Location - Enemy.Location ) > HuntRadius )
				Enemy = None;
			else
			{
				MoveToward( Enemy, AirSpeed );
		
				if( VSize( Location - Enemy.Location ) < HoverDistance )
					GotoState( 'Hovering' );
			}
		}
		else
		{		
			if( AlarmedTime <= 0 )
			{
				NormalMove();
				Destination = Location + VRand() * 500 + LandNormal * 300;
				Destination.Z = Location.Z + FRand() * 50 - 25;

				if( VSize( Location - ScentLocation ) > 1000 )
				{
					Destination = ScentLocation + VRand() * 200;
					PlayScreamSound(); // we are pissed
				}

				if( FRand() < 0.1 )
					ScentLocation = StartLocation;

				MoveTo( Destination, AirSpeed );	

			}
			else
			{
				if( bHurtAlarm )
				{
					AlarmedMove();
					Destination = Location + VRand() * 30;
					Destination.Z -= FRand() * 40; // flop around towards ground
					Velocity = Vect( 0,0,0 );
					if( VSize( Velocity ) > AirSpeed )
						Velocity *= AirSpeed / VSize( Velocity );
					MoveTo( Destination, AirSpeed );
				}
				else
				{
					NormalMove();
					AirSpeed *= 2;
					Destination = Location + VRand() * 400;
					MoveTo( Destination, AirSpeed );			
				}
			}
		}

		if ( Region.Zone.bWaterZone )
			GotoState( 'GetOutOfWater' );
		
		if( FRand() < 0.5 )
			PlayScreamSound();

		Goto( 'pickTarget' );
}

/*****************************************************************************
  STATE:		NormalMove
  DESCRIPTION:	how we usually move
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function NormalMove()
{
	RotationRate.Yaw = 200000;
	RotationRate.Pitch = 200000;
	RotationRate.Roll = 100;
	AccelRate = 600;
	AirSpeed = 300;
}

/*****************************************************************************
  STATE:		AlarmedMove
  DESCRIPTION:	if alarmed from hurt we zip about
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function AlarmedMove()
{
	RotationRate.Yaw = 400000;
	RotationRate.Pitch = 400000;
	RotationRate.Roll = 100;
	AccelRate = 3000;
	AirSpeed = 3000;
}

/*****************************************************************************
  STATE:		CheckIfOnWall
  DESCRIPTION:	check if both feet are on ground
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function bool CheckIfOnWall()
{
		local vector hitLocation, hitNormal;

		local actor result;
		local vector traceEnd;
		local rotator theRot;
		local vector feet, tail;
		local vector offset;
		local vector theTrace;
		local vector X, Y, Z;


		offset = Vector( theRot );
		offset *= 30 / VSize( offset );  // offset to front feet or back feet

		feet = Location + offset;
		tail = Location - offset;

		GetAxes( Rotation, X, Y, Z );

		theTrace = Z * -50;

		traceEnd = theTrace + feet;
		result = Trace( hitLocation, hitNormal, traceEnd, feet , false, );

		if( result != Level )
			return false;

		traceEnd = theTrace + tail;
		result = Trace( hitLocation, hitNormal, traceEnd, tail , false, );
	
		if( result != Level )
			return false;

		DesiredRotation = Rotator( hitNormal );
		DesiredRotation.Pitch -= 65536/4;
		SetRotation( DesiredRotation ); // stay on the wall surface

		return true;
}

/*****************************************************************************
  STATE:		ScanForPlayer
  DESCRIPTION:	search for player and attack if close
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/	
function ScanForPlayer()
{
	local float dist;
	local vector v;
	local Pawn TempEnemy;

	if( IsInState( 'Corpse' ) )
		return;

	if( AlarmedTime > 0 )
		return; // don't attack while alarmed from hurt

	if( !Level.Player.Region.Zone.bWaterZone ) // don't chase player if in water
	{
		v = Level.Player.Location - Location;
		dist = v.x*v.x + v.y*v.y + v.z*v.z;
		if( dist < HuntRadius*HuntRadius )
		{
			TempEnemy = Level.Player;
		}
	}

	if( TempEnemy == None )
		Enemy = None;
	else if( TempEnemy != None && Enemy == None )
	{
		Enemy = TempEnemy;
		Destination = Location;
		GotoState( 'Flying' );
	}
}

/*****************************************************************************
  STATE:		Clinging
  DESCRIPTION:	Bug is clinging to wall or ceiling
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Clinging
{
	ignores HitWall;

	function Bump( Actor Other )
	{
		if( PlayerPawn( Other ) != None )
		{
			Enemy = Pawn( Other );
			GotoState( 'Attacking' ); // go after right away
		}
	}

	begin:
		PlaySound( Wall, SLOT_Pain, 0.1, false, 2000 ,1.0  );

		DesiredRotation = Rotator( LandNormal );
		DesiredRotation.Pitch -= 65536/4;
		SetRotation( DesiredRotation );

		Velocity = Vect(0,0,0);
		Acceleration = Vect(0,0,0);
		SetPhysics( PHYS_None );	// on ground;
		Enemy = None;
		Velocity = Vect(0,0,0); 
		FinishAnim();
		LoopAnim( 'Idle1',, 0.4 ); 

		if( !CheckIfOnWall() )
		{
			GotoState( 'Flying' );
			AlarmedTime = 2.0;
		}

	cling:
		if( Enemy != None || AlarmedTime > 0 )
		{
			GotoState( 'Flying' );
			AlarmedTime=2.0;
		}

		if( Health <= 0 )
			GotoState( 'corpse' );

		if( Optimize( 1000 ) )
			Sleep( 4.0 );	// we got plenty of time to sit around

		Sleep( 0.5 );

		if( FRand() < 0.08 )
		{
			Velocity = LandNormal * AirSpeed; // take off
			GotoState( 'Flying' );
		}

		if ( Region.Zone.bWaterZone )
			GotoState( 'GetOutOfWater' );

		Goto( 'cling' );

		GotoState( 'Flying' ); // we should never get here
} 


/*****************************************************************************
  STATE:		Crawling
  DESCRIPTION:	Bug is walking about
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Crawling
{
	event HitWall( vector HitNormal, actor Wall)
	{
		Destination = Location + HitNormal * 50;
//		BroadCastMessage( "HitWall" );
		GotoState( 'crawling', 'rebound' );
	}

	function Bump( Actor Other )
	{
		if( PlayerPawn( Other ) != None )
		{
			Enemy = Pawn( Other );
			GotoState( 'Attacking' ); // go after right away
		}
	}

	function PickDestination()
	{
		local Actor result;
		local Vector hitLocation, hitNormal;
		Destination = VRand() * 150 * DrawScale;
		result = Trace( hitLocation, hitNormal, Destination, Location , false, );
		if( result == Level )
			Destination = Location;
	}

	begin:	
		PlaySound( Wall, SLOT_Pain, 0.1, false, ,1.0  );

//		DesiredRotation = Rotator( LandNormal );
		DesiredRotation = Rotation;
		DesiredRotation.Pitch = 0;
		Velocity = Vect(0,0,0);
		Acceleration = Vect(0,0,0);	
		SetPhysics( PHYS_Rotating );
		FinishAnim();
		LoopAnim( 'Idle1' ,,0.4 ); 
		SetRotation( DesiredRotation );
		SetPhysics( PHYS_Walking );	// on ground;
		Enemy = None;
		Velocity = Vect(0,0,0); 

		FinishAnim(); // settle down
		RotationRate.Yaw = 40000;

		if( !CheckIfOnWall() )
		{
			AlarmedTime=2.0;
			GotoState( 'Flying' );
		}

	crawl:
		if( Enemy != None || AlarmedTime > 0 )
		{
			AlarmedTime=2.0;
			GotoState( 'Flying' );
		}

		if( Optimize( 600 ) )
			Sleep( 3.0 );	// we got plenty of time to sit around

		if( Health <= 0 )
			GotoState( 'crawling', 'die' );

		if( FRand() < 0.1 )
		{
			Velocity = LandNormal * AirSpeed; // take off
			GotoState( 'Flying' );
		}

		GroundSpeed = FRand() * 300 * DrawScale;

		if( GroundSpeed < 100 )
			GroundSpeed = 100;
		if( GroundSpeed > 500 )
			GroundSpeed = 500;
		

		LoopAnim( 'CrawlForward', 6 * GroundSpeed / 500  );
		AccelRate = 1500; // bug's get going fast

		PickDestination();
		MoveTo( Destination, GroundSpeed );	

		LoopAnim( 'idle1' );

		if ( Region.Zone.bWaterZone )
			GotoState( 'GetOutOfWater' );

		Goto( 'crawl' );
	rebound:
		MoveTo( Destination, GroundSpeed );
		Goto( 'crawl' );
}


/*****************************************************************************
  FUNCTION:		TakeDamage
  DESCRIPTION:	Bug becomes hostile
  REVISIONS:    99-10-04 Michel  -started-
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	if( IsInState( 'Corpse' ) )
		return;

	if( instigatedBy == Self )
		return;

	if( IsInState( 'Crawling' ) )
		PlayAnim( 'RecoilGround' );
	else
		PlayAnim( 'RecoilAir' );

	AlarmedTime = 1 + FRand() * 1;
	bHurtAlarm = true;

	SendSignal( 1000 ); // bring other bugs to help

	Enemy = Pawn(instigatedBy);

	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );

	Destination = Location;

	Enemy = None; // so it can be agitated for a bit

	PlayScreamSound();

	if( Health <= 0 )
		GotoState( 'Corpse' );
	else
	if( !IsInState( 'Constrained' ) )
		GotoState( 'Flying' );
}

/*****************************************************************************
  STATE:		Tick
  DESCRIPTION:	
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	if( AlarmedTime > 0 )
	{
		AlarmedTime -= deltaTime;

		if( AlarmedTime <= 0 && bHurtAlarm )
		{
			bHurtAlarm = false;
			AlarmedTime = 2.0;
		}
	}

	ScanForPlayer();
}


/*****************************************************************************
  STATE:		SendSignal
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function SendSignal( float dist )
{
	local DS9_JerradoFlyingBug scanBug;

	ForEach RadiusActors( class'DS9_JerradoFlyingBug', scanBug, dist )
	{
		if( FRand() < SwarmEffectPercent && !scanBug.IsInState( 'corpse' ) )
		{
			scanBug.ScentLocation = Location + VRand() * 300;
			scanBug.ScentLocation.Z = Location.Z + FRand() * 200;
			scanBug.GotoState( 'Flying' );
			scanBug.Destination = Location;
			PlayScreamSound();
		}
	}	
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
		GotoState( 'Flying' );
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:	
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Corpse
{
	ignores tick;

	event HitWall( vector HitNormal, actor Wall)
	{
		Velocity.X = 0;
		Velocity.Y = 0;
		if( HitNormal.Z > 0.8 )
			SetPhysics( PHYS_Rotating );
	}

	event Landed( vector HitNormal )
	{
		Acceleration = Vect( 0,0,0 );
		Velocity.X = 0;
		Velocity.Y = 0;
		if( HitNormal.Z > 0.8 )
		{
			PlaySound( Fall, SLOT_NONE, 0.3, false, ,1.0  );
			SetPhysics( PHYS_Rotating );
		}

		SetCollision( false, false, false );

		bAnimLoop = false;

		SetOwner( Level );	// so creature factory knows we are dead

	}

	event AnimEnd()
	{
		if( Velocity.Z == 0 || Region.Zone.bWaterZone )
			bAnimLoop = false; // stop the animation
	}

	begin:
		PlaySound( Scream1, SLOT_Pain, 0.2, false, ,1.0  ); // to stop idle sound
		bBlockActors=false;
		bBlockPlayers=False;

		SendSignal( 2500 ); // bring other bugs
			
		bRotateToDesired=True;
		DesiredRotation.Yaw = 0;
		DesiredRotation.Pitch = 0;
		DesiredRotation.Roll = 0;

		if( IsInState( 'Crawling' )  )
			PlayAnim( 'DeathGround', , 0.1);
		else
			PlayAnim( 'DeathAir', 3 , 0.1 );
		
		SetPhysics( PHYS_Falling );
		Acceleration = Vect( 0,0,0 );
		Sleep( 30.0 );
	
	wait:
		if( !Visible() )
			Destroy();
		Sleep( 1.0 );
		Goto( 'wait' );
}

/*****************************************************************************
  FUNCTION:     Optimize
  DESCRIPTION:  Random check - return true if should sleep
  REVISIONS:    99-10-12 Michel  -started-
*****************************************************************************/
function bool Optimize( float dist )
{
	if( !VisibleToPlayer( dist ) )
		return true;

	return false;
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
  FUNCTION:     BehindPlayer
  DESCRIPTION:
  REVISIONS:    99-10-12 Michel  -started-
*****************************************************************************/
function bool BehindPlayer()
{
	local float dist, theDot;
	local vector v, r;

	v = Location - Level.Player.Location;

	r = Vector( Level.Player.Rotation );

	theDot = v dot r; // quick check for 180 degree field of view

	if( theDot < 0 )
		return true;

	return false;
}

/*****************************************************************************
  STATE:		Died
  DESCRIPTION:	
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function Died( Actor instigatedBy, name damageType, Vector HitLocation )
{
	//	Super.Died(instigatedBy, damageType, HitLocation);

		GotoState( 'Corpse' );
}

/*****************************************************************************
  FUNCTION      skinnedFrag
  DESCRIPTION:  bugs bits
  REVISIONS:    99-10-04 Michel  -started-
*****************************************************************************/
simulated function skinnedFrag(class<fragment> FragType, texture FragSkin, vector Momentum, float DSize, int NumFrags) 
{
	local int i;
	local Fragment s;

	for( i = 0; i < NumFrags; i++ ) 
	{
		s = Spawn( FragType, Owner);
		s.CalcVelocity( Momentum/100,0 );
		s.Skin = FragSkin;
		s.DrawScale = DSize/2 + DSize*FRand();
		s.LifeSpan = 1.0 + FRand();
		s.ImpactSound = None;
	}
}	

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
