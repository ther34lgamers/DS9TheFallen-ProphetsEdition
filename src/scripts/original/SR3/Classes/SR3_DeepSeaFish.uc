/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_DeepSeaFish
*
*  Author        Michel de Messieres
*
*  Date          99-10-11
*
*  Portability   Platform dependent (unreal)
*
*  Description   Badical Toothy Fish of the deep: Pirhana motif
*
*********************************************************************************/

class SR3_DeepSeaFish expands DS9_Creature;

/*********************
Editable Variables
*********************/
var(SR3_DeepSeaFish)		float		HuntRadius;     // how far to scan for food / player
var(SR3_DeepSeaFish)		float		FlankDegree;	// 0-1 arc in flank attack
var(SR3_DeepSeaFish)		float		LockRadius;		// within this radius fish finds target
var(SR3_DeepSeaFish)		float		MotionSensorTriggerSpeed; // speed that triggers fish motion sensor
var(SR3_DeepSeaFish)		float       WanderRadius;	// range of wandering
var(SR3_DeepSeaFish)		int			BiteDamage;		// how much hurt we can do

/*********************
Internal Variables
*********************/
var		Vector		StartLocation;	// where we were spawned
var		Vector		Use;			// utility
var		int			CorpseDamage;	// corpse can be destroyed
var     rotator		UseRotator;
var		float		BiteTime;		// don't bite in a row
var		rotator		DeathRot;
var		float		ConfusedTime;		// let him be confused a bit
var		Vector		WallNormal;		// if hit wall
var		SR3_DeepSeaFishBubbles deathbubbles;
var		vector		FlankPoint;	// used for flanking move
var		float		DistToEnemy;
var		float		LockTime;		// time to continue current chasing
var		float		CorpseTime;
var		float		WaterSurface;

/*********************
Movement Data
*********************/
var		vector		OldLocation;
var		rotator		DestRot;
var		vector		deltaVelocity;
var		vector		oldVelocity;
var		float		MovementThreshold;
var		float		WaitToScan;

/*********************
Swim Variables
*********************/

#exec OBJ LOAD FILE=..\sounds\DS9_Underwater.uax

var sound Swim1, Swim2, Swim3, Swim4, Swim5, liqAmbience;
var sound Bite1, Bite2, Bite3;

#exec AUDIO IMPORT FILE=Sounds\SR3_DeepSeaFish_Bite1.wav	NAME=SR3_DeepSeaFish_Bite1Snd	GROUP="SR3_DeepSeaFish"
#exec AUDIO IMPORT FILE=Sounds\SR3_DeepSeaFish_Bite2.wav	NAME=SR3_DeepSeaFish_Bite2Snd	GROUP="SR3_DeepSeaFish"
#exec AUDIO IMPORT FILE=Sounds\SR3_DeepSeaFish_Bite3.wav	NAME=SR3_DeepSeaFish_Bite3Snd	GROUP="SR3_DeepSeaFish"

#exec MESH C3DIMPORT MESH=SR3_DeepSeaFish C3DFILE=MODELS\SR3_DeepSeaFish.c3d

/******************************************************************************
****************	States		***********************************************
*******************************************************************************/

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 90;
	theRange = 90;
}

function bool CheckPath( vector v )
{
	local actor A;
	local vector v1, v2;

	A = Trace( v1, v2, v, Location, false );

	if( A == Level )
		return false;

	return true;
}	

/*****************************************************************************
  STATE:		Wandering
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
auto state Wandering
{
	function PickTheTarget()
	{
		Enemy=None;
		ScanForPlayer();
		if( Enemy == None )
		{
			SearchForFish();
			if( Enemy != None )
				GotoState( 'ChaseFish' );
		}
		else
			GotoState( 'TackTowardsPlayer' );
	}

	function Tick( float deltaTime )
	{
		WaitToScan += deltaTime;

		Global.Tick( deltaTime );
	}

	event HitWall( Vector HitNormal, Actor Other )
	{
		BroadCastMessage( "HtWALL" );
	}

	function vector GetWanderPoint()
	{
		local vector v;
		local int i;

		if( VSize( Location - StartLocation ) > WanderRadius )
		{
			v = StartLocation + VRand() * 200;
			v.Z = Location.Z;
			if( v.Z > WaterSurface - 5 )
				v.Z = WaterSurface - 5;
			if( CheckPath( v ) )
				return v;
		}

		for( i = 0; i < 5; ++i )
		{
			v = Location + VRand() * 300;
			v.Z *= 0.5;
			if( v.Z > WaterSurface - 5 )
				v.Z = WaterSurface - 5;
			if( CheckPath( v ) )
				return v;
		}
		
		v = Location + VRand() * 300;	
		v.Z = Location.Z;
		if( v.Z > WaterSurface - 5 )
			v.Z = WaterSurface - 5;
		return v;
	}

	begin:	
	//	BroadCastMessage( "STATE Wandering" );
		Enemy = None;
		WaterSpeed=500;
		AccelRate=300;
		WaitToScan = 0;
		SetRotationRate( WaterSpeed/3 );
		FinishAnim();
		LoopAnim( 'Swim',,0.1 );

	pickTarget:
		if( WaitToScan > 1.7 )
			PickTheTarget();

	wander:
		if( !Visible() )
			GotoState( 'Shutdown' );

		Destination = GetWanderPoint();

//		while( !AtDest() )
//		{
			Movement( Destination, WaterSpeed );
//			Sleep( 0.001 );
	Sleep( 1.0 + FRand() );

//			if( Collided() )
//				Goto( 'pickTarget' );

			if( WaitToScan > 1.7 )
			{
				if( FRand() < 0.05 )
					PickTheTarget();
				if( Enemy == None )
				{
					ScanForPlayer();
					if( Enemy != None )
						GotoState( 'chasePlayer' );
				}
			}

			if( Health <= 0 )
				GotoState( 'corpse' );
//		}
		Goto( 'pickTarget' );
}

/*****************************************************************************
  STATE:		PlaySwimSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlaySwimSound()
{
	local float ran, pitch;
	local float volume;

	if( Level.Player.Region.Zone.bWaterZone == False )
		return;

	pitch = 1.0;

	volume = VSize( Velocity ) / 600;

	ran = FRand();

	if( volume > 0.5 )
		volume = 0.5;

	if( ran < 0.2 )
		PlaySound( Swim1, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.4 )
		PlaySound( Swim2, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.6 )
		PlaySound( Swim3, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.8 )
		PlaySound( Swim4, SLOT_NONE, volume, false, ,pitch  );	
	else 
		PlaySound( Swim5, SLOT_NONE, volume, false, ,pitch  );

	if( Level.bHighDetailMode )
		Spawn( class'DS9_BigBubbleBurst', self,, Location, Rotation );
}


/*****************************************************************************
  STATE:		PlayBiteSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayBiteSound()
{
	local float ran, pitch;
	local float volume;

	pitch = 1.0;

	volume = 1.0;

	ran = FRand();

	if( ran < 0.33 )
		PlaySound( Bite1, SLOT_NONE, volume, false, ,pitch  );
	else if( ran < 0.66 )
		PlaySound( Bite2, SLOT_NONE, volume, false, ,pitch  );
	else 
		PlaySound( Bite3, SLOT_NONE, volume, false, ,pitch  );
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
		SetPhysics( PHYS_Flying );
		GotoState( 'Wandering' );
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state Corpse
{
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
		CorpseDamage += NDamage;
		if( CorpseDamage > 1000 )
		{
			if( Level.bHighDetailMode )
				Spawn( class'DS9_BloodSpurt', self,, Location, );
		//	BroadCastMessage( "Corpse Destroy" );
			Destroy();
		}
	}

	function Tick( float deltaTime )
	{
		TickMovement( deltaTime );
		SetRotation( Rotation + ( DeathRot * deltaTime ) );
		DesiredRotation = Rotation;
		C3DGetAttachPtCoords( 'AttackPoint', Use, UseRotator );

		if( deathbubbles != None )
			deathbubbles.SetLocation( Use );
			
		CorpseTime += deltaTime;

		Velocity = Vect( 0,0,-40 );
	}

	function CreateBubbles()
	{
		deathbubbles = Spawn( class'SR3_DeepSeaFishBubbles', self, , Location, );
		deathbubbles.SpawnRange = 8;
		if( WaterSurface != 99999.0 )
			deathBubbles.surfaceHeight = WaterSurface;
		else
			deathBubbles.surfaceHeight = Location.Z;
	}

	begin:
		SetOwner( Level );	// so creature factory knows we are dead
		CorpseTime = 0;
		CreateBubbles();
		PlayAnim( 'Death' ,,0.2);
		Velocity = Vect( 0, 0, 0 );
		Acceleration = Vect( 0, 0, 0 );
		DeathRot.Yaw = FRand() * 10000 - 5000;
		DeathRot.Pitch = FRand() * 10000 - 5000;
		DeathRot.Roll = FRand() * 10000 - 5000;
		Mass = 5;
		Buoyancy = 4.85; // float down to bottom
		FinishAnim();
//		LoopAnim( 'DeathIdle', , 0.1 );

	bob: // float to bottom and bob bob bob
		Sleep( 0.01 );
		DeathRot *= 0.999;
		if( CorpseTime > 25.0 )
		{
			if( !VisibleToPlayer( 2000 ) )
			{
			//	BroadCastMessage( "Destroying non visible SR3_DeepSeaFish Corpse" );
				Destroy();
			}
			else
				CorpseTime = 0;
		}
		Goto( 'bob' );
}

/*****************************************************************************
  STATE:		BackAway
  DESCRIPTION:	After an attack we want to jerk away backwards
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state BackAway
{
	function Timer()
	{
		GotoState( 'chaseplayer' );
	}

	begin:
		WaterSpeed = 400;
		AccelRate = 800;
		SetRotationRate( WaterSpeed );

		SetTimer( 1.5, false );
		
	backup:
		if( Enemy == None )
		{
		//	BroadCastMessage( " **** Lost Enemy **** " );
			GotoState( 'Wandering' );
		}
		else
		{
			Destination = Normal( Location - Enemy.Location );
			Destination *= 200;
			Destination += Location;
			Destination.Z = Enemy.Location.Z;

			RotateToFace( Enemy.Location );

			while( !AtDest() )
			{
				MovementNoRotate( Destination, WaterSpeed );
				Sleep( 0.001 );
				if( Collided() )
					GotoState( 'wandering' );

				if( Health <= 0 )
					GotoState( 'corpse' );
			}	
			AccelRate = 10;
			Movement( Enemy.Location + Vect(0,0,30), WaterSpeed );
			FinishAnim();
			LoopAnim( 'Swim', , 0.15 );
		}

		GotoState( 'ChasePlayer' );
}

/*****************************************************************************
  STATE:		Attacking
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state Attacking
{
	event AnimEnd()
	{		
		local vector v;
		if( Enemy != None )
		{
			v = Enemy.Location;
			v.Z = Location.Z;

			if( CheckPath( v ) == False )
				GotoState( 'ChasePlayer' );
		}
	}

	function Timer()
	{
		GotoState( 'BackAway' );
	}

	function vector GetDest()
	{
		local vector v;
		if( Enemy == none )
			return Location;

		v = Enemy.Location + Vect( 0,0,30 );
		if( v.Z > WaterSurface - 5 )
			v.Z = WaterSurface - 5;
		return v;
	}

	begin:
	//	BroadCastMessage( "STATE Attacking" );
		LoopAnim( 'Attack' ,, 0.1);

		WaterSpeed = 1700;
		AccelRate = 600;			

		if( Level.bHighDetailMode )
			Spawn( class'DS9_BigBubbleBurst', self,, Location,Rotation);
		SetRotationRate( WaterSpeed );
		BiteTime = 0;

		SetTimer( 1.5, false );


	attack:
		if( Health <= 0 )
			GotoState( 'corpse' );

		if( Enemy == None )
			GotoState( 'Wandering' );
		else
		{
			Movement( GetDest(), WaterSpeed );
			Sleep( 0.1 );
			if ( PlayerPawn( Enemy ) != None && BiteTime <= 0 )
			{
				C3DGetAttachPtCoords( 'AttackPoint', Use, UseRotator );
				Use -= Enemy.Location;
				Use.Z = 0;
				if( VSize( Use ) < Enemy.CollisionRadius - 10 )
				{
					Enemy.TakeDamage( 8 + FRand() * 6, self, Location, Vect(0,0,0), 'bitten' );
					PlayBiteSound();
					BloodyBite( Use );
					BiteTime = 1;
					GotoState( 'BackAway' );
				}
			}

//			if( Collided() )	
//				GotoState( 'Wandering' );

//			if( FRand() < 0.1 && CheckPath( Location + Vector( Rotation ) * 50 ) == false )
//				GotoState( 'Wandering' );
		}


		if( PlayerPawn( Enemy ) == None )
		{
			ScanForPlayer();
			if( PlayerPawn( Enemy ) != None )
				GotoState( 'TackTowardsPlayer' );
		}

		if( VSize( Location - Enemy.Location ) > 250 )
		{
			if( PlayerPawn(Enemy) != None )
				GotoState( 'ChasePlayer' );
			else
				GotoState( 'ChaseFish' );
		}

		if( FRand() < 0.01 && Level.bHighDetailMode )
			Spawn( class'DS9_BubbleBurst', self,, Location, Rotation );

		Goto( 'attack' );
}

/*****************************************************************************
  STATE:		Charging
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state Charging
{
	begin:
	//	BroadCastMessage( "STATE Charging" );
		LoopAnim( 'Swim',3.0,0.1 );
		
		if( Level.bHighDetailMode )
			Spawn( class'DS9_BigBubbleBurst', self,, Location,Rotation );
		WaterSpeed = 1700;
		AccelRate = 2500;
		SetRotationRate( WaterSpeed );

	charge:
		if( Enemy == None )
			GotoState( 'Wandering' );
		else
			Movement( Enemy.Location + Vect(0,0,30), WaterSpeed );

		if( VSize( Location - Enemy.Location ) > 500 )
		{
			if( PlayerPawn(Enemy) != None )
				GotoState( 'ChasePlayer' );
			else
				GotoState( 'ChaseFish' );
		}

		if( VSize( Location - Enemy.Location - Vect( 0,0,30) ) < 200 )
			GotoState( 'Attacking' );

		if( FRand() < 0.01 && Level.bHighDetailMode)
			Spawn( class'DS9_BubbleBurst', self,, Location, Rotation );

		Sleep( 0.001 );
		if( Collided() )
			GotoState( 'wandering' );

		if( FRand() < 0.1 && CheckPath( Location + Vector( Rotation ) * 50 ) == false )
			GotoState( 'Wandering' );

		if( PlayerPawn( Enemy ) == None )
		{
			ScanForPlayer();
			if( PlayerPawn( Enemy ) != None )
				GotoState( 'TackTowardsPlayer' );
		}

		if( Health <= 0 )
			GotoState( 'corpse' );

		Goto( 'charge' );
}

/*****************************************************************************
  STATE:		ChaseFish
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state ChaseFish
{
	function Timer()
	{		
		if( DS9_SmallFishSchool( Enemy ) == None || CheckPath( Enemy.Location ) == false )
			GotoState( 'Wandering' );
	}

	begin:
	//	BroadCastMessage( "STATE ChaseFish" );
		AccelRate = 250;
		FinishAnim();
		LoopAnim( 'Swim' ,1.2,0.05);
		WaterSpeed = 130;
		SetRotationRate( WaterSpeed );
		SetTimer( 1.5, false );

	chasingFish:
		if( Enemy == None )
			GotoState( 'Wandering' );
		else if( DS9_SmallFishSchool( Enemy ) != None ) // are we chasing the school
		{
			Destination = Enemy.Location + VRand() * 200;
			while( !AtDest() )
			{
				Movement( Destination, WaterSpeed );
				Sleep( 0.001 );
				ScanForPlayer();
				if( PlayerPawn( Enemy ) != None )
					GotoState( 'TackTowardsPlayer' );
				if( Collided() )
					GotoState( 'Wandering' );
			}
			GotoState( 'wandering' );
		}
		else if( DS9_SmallFish( Enemy ) != None )
			Movement( Enemy.Location, WaterSpeed );
		else
			GotoState( 'wandering' );

		if( VSize( Location - Enemy.Location ) < 500 )
			GotoState( 'Charging' );

		Sleep( 0.001 );
		if( Collided() )
			GotoState( 'wandering' );

		ScanForPlayer();
		if( PlayerPawn( Enemy ) != None )
			GotoState( 'TackTowardsPlayer' );

		if( FRand() < 0.01 )
			GotoState( 'wandering' ); // look for player again or chase a new fish
		else
			Goto( 'chasingFish' );

		if( Health <= 0 )
			GotoState( 'corpse' );
}

/*****************************************************************************
  STATE:		TackTowardsPlayer
  DESCRIPTION:	swim near player but don't find player
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state TackTowardsPlayer
{
	begin:
	//	BroadCastMessage( "STATE TackTowardsPlayer" );

		// we need instant motion to player
		
		WaterSpeed = 300;
		AccelRate = 300;
		SetRotationRate( WaterSpeed );
			
		Movement( Enemy.Location + Vect( 0,0,30 ), WaterSpeed );

		FinishAnim();
		LoopAnim( 'Swim',1.0,0.1 );

		LockTime = 2.0;

	pickDest:
		use = Enemy.Velocity;
		use.Z = 0; // don't register bobbing
		if( VSize( use ) < MotionSensorTriggerSpeed && LockTime <= 0 )
			GotoState( 'wandering' );

		Destination = Enemy.Location - Location;
		Destination *= 0.3;
		Destination += VRand() * 100;
		Destination += Location;
		Destination.Z -= ( Destination.Z - Enemy.Location.Z ) / 3 + 30;

	tack:
		if( Enemy == None || DistToEnemy > HuntRadius || !Enemy.Region.Zone.bWaterZone )
		{
			Sleep( 0.001 );
			GotoState( 'Wandering' );
		}

		Movement( Destination, WaterSpeed );
		Sleep( 0.001 );
		if( Collided() )
			GotoState( 'wandering' );

		use = Enemy.Velocity;
		use.Z = 0; // don't register bobbing
		if( VSize( use ) > MotionSensorTriggerSpeed )
			GotoState( 'ChasePlayer' );
	

		if( DistToEnemy < LockRadius )
			GotoState( 'ChasePlayer' );
			
		if( AtDest() )
			Goto( 'pickDest' );

		if( Health <= 0 )
			GotoState( 'corpse' );

		Goto( 'tack' );
}

/*****************************************************************************
  STATE:		Confused
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state Confused
{
	begin:

	ConfusedTime = 1.6 + FRand() / 2;

	if( Health <= 0 )
		GotoState( 'corpse' );

	MovementNoRotate( Location, WaterSpeed );
	FinishAnim();
	if( FRand() < 0.5 )
		LoopAnim( 'Attack', 3.0 );	// shake and gnash teeth
	else
		LoopAnim( 'Swim', 4.0 );	// shake a bit

	if( Level.bHighDetailMode )
		Spawn( class'DS9_BigBubbleBurst', self,, Location,Rotation );
	Sleep( ConfusedTime );

	Enemy = Level.Player;
	LockTime = 2.0;
	GotoState( 'chasePlayer' );
}

/*****************************************************************************
  STATE:		ChasePlayer
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state ChasePlayer
{
	begin:
	//	BroadCastMessage( "STATE ChasePlayer" );
		WaterSpeed = 1000;
		AccelRate = 1000;
		Movement( Enemy.Location + Vect( 0,0,30 ), WaterSpeed );
		LoopAnim( 'Swim',2.5,0.1 );
		FlankPoint = Location - Enemy.Location;
		FlankPoint *= 300 / VSize( FlankPoint );
		FlankPoint += VRand() * 300;
		FlankPoint.Z = Enemy.Location.Z + 30;

		if( CheckPath( FlankPoint ) == False )
		{
			FlankPoint = ( Location + Enemy.Location ) * 0.5;	
			
			if( CheckPath( FlankPoint ) == False )
				GotoState( 'Wandering' );
		}

		SetRotationRate( WaterSpeed );
		LockTime=3.0;

	chasingPlayer:
		if( DistToEnemy > LockRadius && LockTime <= 0 )
			GotoState( 'TackTowardsPlayer' );
		if( Enemy == None || !Enemy.Region.Zone.bWaterZone )
			GotoState( 'Wandering' );
		
		Use = Location - Enemy.Location;
		Destination = FlankPoint - Enemy.Location;
		Destination *= FlankDegree * VSize( Use ) / VSize( Destination );
		Destination += Enemy.Location;
		Movement( Destination, WaterSpeed );
		Sleep( 0.001 );
		if( Collided() )
			GotoState( 'wandering' );

		if( FRand() < 0.1 && CheckPath( Location + Vector( Rotation ) * 50 ) == false )
			GotoState( 'Wandering' );

		if( DistToEnemy < 150 ) // we got em
			GotoState( 'Charging' );

		if( Health <= 0 )
			GotoState( 'corpse' );

		Goto( 'chasingPlayer' );
}

/*****************************************************************************
  STATE:		StayInWater
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state StayInWater
{
	begin:
	//	BroadCastMessage( "STATE: Stay In Water" );

		WaterSpeed = 1000;
		AccelRate = 1000;
		Destination = Location + Vect( 0,0,-200 );
	sink:
		Movement( Destination, WaterSpeed );
		Sleep( 0.001 );			
		if( Collided() )
			GotoState( 'wandering' );

		if( Health <= 0 )
			GotoState( 'corpse' );

		Goto( 'sink' );
}



/******************************************************************************
****************	Tools		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		SearchForFish
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function SearchForFish()
{
	// on the menu today is DS9_SmallFish ( soon to be renamed to SR3_SmallFish )	
	local Pawn A;
	local DS9_SmallFishSchool school;

	ForEach RadiusActors( class'Pawn', A, 5000 )
	{
		if( DS9_SmallFish( A ) != None && FRand() < 0.1 ) // if we have multiple deep sea fish we want them to go after multiple guys
		if( CheckPath( A.Location ) )
		{
			Enemy = A;
			return;
		}
	}

	if( school != None )
		Enemy = school;
	else
		Enemy = None;
}

/*****************************************************************************
  FUNCTION:		BloodyBite
  DESCRIPTION:	Fish has bitten, spawn some blood
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function BloodyBite( Vector loc )
{
	local DS9_BloodSpurt blood;

	if( ! Level.bHighDetailMode )
		return;

	blood = Spawn( class'DS9_BloodSpurt', self,, loc, Rotator( Enemy.Location - Location ) );
	blood.DropSize = 0.5;
	blood.DropLife = 0.2;
	blood.DropLifeVariance = 0.1;
	Spawn( class'DS9_BubbleBurst', self,, loc, -1 * Rotation );
}

/*****************************************************************************
  FUNCTION:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	if( damageType == 'stomped' )
		return;

	if( Health <= 0 )
		return;

	if( instigatedBy == Self )
		return;

	Health -= NDamage;

	if( Health <= 0 )
	{
	//	BroadCastMessage( "Trying To Die!!" );
		GotoState( 'Corpse' );
		Destination = Location;
	}

	PlayAnim( 'Recoil',,0.1 );

	if( !IsInState( 'Constrained' ) )
		GotoState( 'Confused' );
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
  FUNCTION:		AnimEnd
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
event AnimEnd()
{
	PlaySwimSound();
}

function GetBackInWater()
{
/*
	local Actor A;
	local vector hitLocation, hitNormal;

	A = Trace( hitLocation, hitNormal, Location - Vect( 0,0,100 ), Location, false );

	if( A == Level )
	{
		hitNormal.Z = 0;
		Velocity = Vect( 0,0,-40 ) + hitNormal * 100;
		Velocity = hitNormal * 10000;
	}
	else

*/
	Velocity = Vect( 0,0,-40 );

}

/*****************************************************************************
  FUNCTION:		Tick
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	if( !IsInState( 'Corpse' ) )
		TickMovement( deltaTime );

	if( ConfusedTime > 0 )
		ConfusedTime -= deltaTime;

	if( LockTime > 0 )
		LockTime -= deltaTime;

	if( !Region.Zone.bWaterZone )
	{
		getBackInWater();
	}

	if( Enemy != None )
		DistToEnemy = VSize( Enemy.Location - Location );

	if( bubbles != None )
		bubbles.MinRate = 0.1;
}

/*****************************************************************************
  FUNCTION:		ScanForPlayer
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function ScanForPlayer()
{
	local float dist;
	local vector v;
		
	if( Level.Player.Region.Zone.bWaterZone ) // don't chase player if on land
	{
		use = Level.Player.Velocity;
		use.Z = 0; // don't register bobbing
		if( VSize( use ) > MotionSensorTriggerSpeed || VSize( Level.Player.Location - Location ) < LockRadius )
		{
			v = Level.Player.Location - Location;
			dist = v.x*v.x + v.y*v.y + v.z*v.z;
			if( dist < HuntRadius*HuntRadius )
			if( Level.Player.Location.Z < WaterSurface )
			{
				Enemy = Level.Player;
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:	    SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function SetRotationRate( float speed )
{
	local float theSpeed;
	theSpeed = speed;

	if( theSpeed < 100 )
		theSpeed = 100;

	if( theSpeed > 200 )
		theSpeed = 200;

	RotationRate.Yaw	= 200 * theSpeed; 
	RotationRate.Pitch	= 100 * theSpeed;
	RotationRate.Roll	= 0 * theSpeed;
}

/*****************************************************************************
  STATE:		ZoneChange
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function ZoneChange( ZoneInfo NewZone )
{
	WaterSurface = Location.Z;
}

/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function Destroyed()
{
//	BroadCastMessage( "Destroyed" );

	if( bubbles != None )
		bubbles.Destroy();

	Super.Destroyed();	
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

	SetPhysics( PHYS_Flying );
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

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
