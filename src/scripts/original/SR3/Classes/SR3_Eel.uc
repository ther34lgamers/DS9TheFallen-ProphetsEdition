/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Eel
*
*  Author        Michel de Messieres
*
*  Date          99-11-08
*
*********************************************************************************/

class SR3_Eel expands DS9_Creature;

/************************************
** Editable Variables
*************************************/
 
var() float MaxDepthRange;
var() float MaxAttackRange;
var() float RoamingRange;

/************************************
** Internal Variables
*************************************/

var bool bTurned;
var bool bTurnedRight;
var vector OldVel;
var vector OldDest;
var bool bBitPlayer;
var bool bSlowTurn;
var float HitWallWait;

/************************************
** Sound Data
*************************************/

var sound SwimSnd[5];

#exec OBJ LOAD FILE=..\sounds\DS9_Underwater.uax

var sound BiteSnd[5];

// imported in ARD
//#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite1.wav	NAME=SR3_Eel_Bite1	GROUP="SR3_Eel"
//#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite2.wav	NAME=SR3_Eel_Bite2	GROUP="SR3_Eel"
//#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite3.wav	NAME=SR3_Eel_Bite3	GROUP="SR3_Eel"
//#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite4.wav	NAME=SR3_Eel_Bite4	GROUP="SR3_Eel"
//#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite5.wav	NAME=SR3_Eel_Bite5	GROUP="SR3_Eel"

/************************************
** Animation Data
*************************************/

#exec MESH C3DIMPORT MESH=SR3_Eel C3DFILE=MODELS\SR3_Eel.c3d

state test
{
	begin:

		PlayAnim( 'TurnLeft', , 0.2 );
		FinishAnim();
		LoopAnim( 'Swim', , 0.0 );
		FinishTurn();
		FinishAnim();

		Goto( 'begin' );


}

/******************************************************************************
****************	States		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		HitWall
*****************************************************************************/
event HitWall( Vector HitNormal, Actor Wall )
{
	Destination = Location + HitNormal * 500 + VRand() * 400;
	Destination.Z = location.Z;
	Velocity = HitNormal * 10;
	HitWallWait = 0.6 + FRand();
	Acceleration = Vect( 0,0,0 );
	SetDesiredRotation();

	if( !bTurned )
		DoTurn( True );

	GotoState( 'Wander', 'finishTurn' );
}

/*****************************************************************************
  STATE:		Bump
*****************************************************************************/
event Bump( Actor Other )
{
	Destination = Location;
}

/*****************************************************************************
  STATE:		Wander
*****************************************************************************/
auto state Wander
{
	function Tick( float deltaTime )
	{
		if( VSize( Destination - Location ) < 100 )
			Destination = Location;

		if( HitWallWait < 0 )
			Velocity = Vector( Rotation ) * WaterSpeed;
		HitWallWait -= deltaTime;

		DesiredRotation = Rotator( Destination - Location );

		if( bSlowTurn )
		{
			WaterSpeed -= 300 * deltaTime;
			if( WaterSpeed < 200 )
				WaterSpeed = 200;
		}
		else
		{
			WaterSpeed += 200 * deltaTime;
			if( WaterSpeed > 500 )
				WaterSpeed = 500;
		}
	}

	function SetDestination()
	{
		Destination = StartLocation;
		Destination.X += ( FRand() * 2 - 1 ) * RoamingRange;
		Destination.Y += ( FRand() * 2 - 1 ) * RoamingRange;
		Destination.Z = StartLocation.Z;
		if( Abs( StartLocation.Z - Destination.Z ) > MaxDepthRange )
			Destination.Z = StartLocation.Z;
		ClearDestination();
	}

	function BeginState()
	{
		SetRotationRate( 40000 );
		WaterSpeed = 500;
		AccelRate = 600;
		bSlowTurn = False;
	}

	begin:
		SetDestination();
		SetDesiredRotation();
		bSlowTurn = True;
		DoTurn();
		Acceleration = Vect( 0,0,0 );
	
	finishTurn:
		FinishAnim();
		bSlowTurn = False;

		if( bTurned )
		{
			FinishTurn();
			LoopAnim( 'Swim', , 0 );	// need instant interpolation
		}
		else
		{
			LoopAnim( 'Swim', , 0.2 );
		}

		MoveTo( Destination, WaterSpeed );

		if( ValidEnemy() && VSize( Location - Level.Player.Location ) > 250 )	// don't attack if too close
			GotoState( 'Attack' );
			
		Goto( 'begin' );
}


/*****************************************************************************
  STATE:		Attack
*****************************************************************************/
state Attack
{
	function Tick( float deltaTime )
	{
		if( VSize( Location - Level.Player.Location ) < 250 && !bSlowTurn )
			GotoState( 'Bite' );

		Destination = Level.Player.Location;
		Destination.Z = Location.Z;

		if( ! bSlowTurn )
			DesiredRotation = Rotator( Level.Player.Location - Location );

		HitWallWait -= deltaTime;
		
		if( HitWallWait < 0 )
		{	
			Velocity = Level.Player.Location - Location;
			Velocity *= WaterSpeed / VSize( Velocity );
		}

		if( ! bSlowTurn )
		{
			WaterSpeed += 250 * deltaTime;
			if( WaterSpeed < 800 )
				WaterSpeed = 800;
		}

		if( ValidEnemy() == False && ( !bSlowTurn || !bTurned ) )
			GotoState( 'Wander' );
	}

	function SetDestination()
	{
		Destination = Level.Player.Location;

		if( Destination.Z > StartLocation.Z )
			Destination.Z = StartLocation.Z;

		if( Abs( StartLocation.Z - Destination.Z ) > MaxDepthRange )
			GotoState( 'Wander' );
	}

	function BeginState()
	{
		SetRotationRate( 60000 );
		AccelRate = 400;
		WaterSpeed = 10;
		Acceleration = Vect( 0,0,0 );
	}

	function Timer()
	{
		if( bTurned )
			FinishTurn();
		GotoState( 'Wander' );
	}

	begin:
		SetTimer( 4, false );
		bSlowTurn = True;
		SetDestination();
		SetDesiredRotation();
		DoTurn();
		FinishAnim();
		bSlowTurn = False;
		
		if( bTurned )
		{
			FinishTurn();
			LoopAnim( 'Swim', 3 , 0 );	// need instant interpolation
		}
		else
			LoopAnim( 'Swim', 3 , 0.2 );
}

/*****************************************************************************
  STATE:		Corpse
*****************************************************************************/
state Corpse
{
	ignores takeDamage, zoneChange, bump, touch, hitwall;

	function Tick( float deltaTime )
	{
		Velocity = Vect( 0,0,-30 );
	}

	begin:
		SetOwner( Level );	// so creature factory knows we are dead
		PlayAnim( 'Death', , 0.1 );
		FinishAnim();
		LoopAnim( 'DeathIdle', , 0.1 );

	check:
		if( !Visible() )
			Destroy();
		Sleep( 10.0 );
		Goto( 'check' );
}

/*****************************************************************************
  STATE:		Bite
*****************************************************************************/
state Bite
{
	function Tick( float deltaTime )
	{
		local float dist;

		if( bBitPlayer )
			return;

		Destination = Level.Player.Location;
		Destination.Z = Location.Z;

		if( !bBitPlayer )
			DesiredRotation = Rotator( Level.Player.Location - Location );

		if( VSize( Location - Level.Player.Location ) > 80 )
		if( HitWallWait < 0 )
		{
			Velocity = Level.Player.Location - Location;
			Velocity *= WaterSpeed / VSize( Velocity );
		}

		HitWallWait -= deltaTime;
		
		dist = VSize( HeadLocation() - Level.Player.Location );

		if( dist < 40 )
		{	
			HurtPlayer();
			bBitPlayer = True;
			GotoState( 'Bite', 'FinishBite' );
			Velocity *= 0.1;
			Acceleration = Vect( 0,0,0 );
		}	
	}

	begin:
		if( WaterSpeed < 300 )
			WaterSpeed = 300;
		bBitPlayer = False;
		PlayAnim( 'Attack', , 0.05 );
		FinishAnim();

	finishBite:
		bBitPlayer = True;
		DesiredRotation = Rotator( Vector( Rotation ) * -1 );
		DoTurn();
		Destination = Location + Vector( DesiredRotation ) * 500;
		FinishAnim();

		if( bTurned )
		{
			FinishTurn();
			LoopAnim( 'Swim', , 0 );	// need instant interpolation
		}
		else
			LoopAnim( 'Swim', , 0.2 );

		Destination = Location + Vector( DesiredRotation ) * 500;
		Destination.Z = Location.Z;
		AccelRate = 600;
		WaterSpeed = 1000;
		MoveTo( Destination, WaterSpeed );

		GotoState( 'Wander' );
}

/******************************************************************************
****************	Events		***********************************************
*******************************************************************************/

/*****************************************************************************
  EVENT:	AnimEnd
*****************************************************************************/
event AnimEnd()
{
	PlaySwimSound();
}

/******************************************************************************
****************	Sounds		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		PlaySwimSound
*****************************************************************************/
function PlaySwimSound()
{
	local float pitch, volume;
	local sound theSound;

	pitch = 1.0;
	volume = VSize( Velocity ) / 700;

	theSound = SwimSnd[Rand(ArrayCount(SwimSnd))];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false,  , pitch );
}

/*****************************************************************************
  STATE:		PlayBiteSound
*****************************************************************************/
function PlayBiteSound()
{
	local float pitch, volume, ran;
	local sound theSound;

	pitch = 1.0;
	volume = 1.0;

	theSound = BiteSnd[Rand(ArrayCount(BiteSnd))];

	// sound array was failing? why why why
	// theSound = BiteSnd[0];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false,  ,pitch );
}

/******************************************************************************
****************	Tools		***********************************************
*******************************************************************************/

/*****************************************************************************
  FUNCTION:		FinishTurn
*****************************************************************************/
function FinishTurn()
{
	local vector X, Y, Z;

	oldDest = Destination;
	oldVel = Velocity;

	DesiredRotation.Yaw += 65536 / 2;			// yaw always flips by 180
	if( DesiredRotation.Yaw > 65535 )
		DesiredRotation.Yaw -= 65535;
	SetRotation( DesiredRotation);				// rotation is applied instantly

	GetAxes( Rotation, X, Y, Z );
	SetLocation( Location + (X * -14) ); 			// apply the offsets to fix little bugs in the animation
	
	Velocity = OldVel;
	Velocity += X * 380;

	Destination = oldDest;

	bTurned = False;
}

/*****************************************************************************
  FUNCTION:		TakeDamage
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	if( damageType == 'stomped' || Health <= 0 || instigatedBy == Self )
		return;

	if( VSize( instigatedBy.Location - Location ) > RoamingRange )
		RoamingRange = VSize( instigatedBy.Location - Location ) + 100;

	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );

	if( Health <= 0 )
		GotoState( 'Corpse' );
	else
		GotoState( 'Pain' );
}

/*****************************************************************************
  STATE:		Pain
*****************************************************************************/
state Pain
{
	begin:
		PlayAnim( 'Hit1', , 0.1 );
		FinishAnim();
		GotoState( 'Wander' );
}

/*****************************************************************************
  FUNCTION:		ValidEnemy
*****************************************************************************/
function bool ValidEnemy()
{
	if( ! Level.Player.Region.Zone.bWaterZone ) // don't chase enemy if on land
		return false;

	if( VSize( Level.Player.Location - Location ) > MaxAttackRange )
		return false;

	if( Level.Player.Location.Z < StartLocation.Z - MaxDepthRange )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:		HurtPlayer
*****************************************************************************/
function HurtPlayer()
{
	Level.Player.TakeDamage( FRand() * 8 + 6, self, Location, Vect(0,0,0), 'bitten' );
	PlayBiteSound();
	BloodyBite();

	if( Level.bHighDetailMode )
		Spawn( class'DS9_BubbleBurst', self,, HeadLocation(), -1 * Rotation );
}

/*****************************************************************************
  FUNCTION:		BloodyBite
*****************************************************************************/
function BloodyBite()
{
	local DS9_BloodSpurt blood;

	if( Level.bHighDetailMode == false )
		return;

	blood = Spawn( class'DS9_BloodSpurt', self,, HeadLocation(), Rotator( Level.Player.Location - Location ) );
	blood.DropSize = 0.5;
	blood.DropLife = 0.2;
	blood.DropLifeVariance = 0.1;
}

/*****************************************************************************
  FUNCTION:		SplatterBlood
*****************************************************************************/
function SplatterBlood( float intensity )
{
	local DS9_BloodSpurt blood;

	if( intensity < 0.1 )
		intensity = 0.1;
	blood = Spawn( class'DS9_BloodSpurt', self,, Location, Rotation );
	blood.DropSize = 0.2 * intensity;
	blood.DropLife = 0.2 * intensity;
	blood.DropLifeVariance = 0.05;
	blood.Speed = 150 * intensity;
}

/*****************************************************************************
  FUNCTION:	    SetRotationRate
*****************************************************************************/
function SetRotationRate( float rate )
{
	RotationRate.Yaw	= rate;
	RotationRate.Pitch = 20000; 
}

/*****************************************************************************
  FUNCTION:	    HeadLocation
*****************************************************************************/
function Vector HeadLocation()
{
	local vector v;
	local rotator r;

	v = Location + Vector( Rotation ) * 50;

//	C3DGetAttachPtCoords( 'Attack', v, r );

	return v;
}

/*****************************************************************************
  FUNCTION:     FlipDirection
*****************************************************************************/
function FlipDirection()
{
	DesiredRotation = Rotator( Vector( DesiredRotation ) * - 1 );

	if( bTurned )
	{
		if( FRand() < 0.5 )
		{
			PlayAnim( 'TurnRight', , 0 );
			bTurnedRight = True;
		}
		else
		{
			PlayAnim( 'TurnLeft', , 0 );
			bTurnedRight = False;
		}
	}
	else
	{
		if( FRand() < 0.5 )
		{
			PlayAnim( 'TurnRight', , 0.2 );
			bTurnedRight = True;
		}
		else
		{
			PlayAnim( 'TurnLeft', , 0.2 );
			bTurnedRight = False;
		}
	}


	bTurned = True;
}

/*****************************************************************************
  FUNCTION:     DoTurn
*****************************************************************************/
function DoTurn( optional bool bForceHalfTurn)
{
	local vector a, b, x, y, z;
	local float thedot;

	GetAxes( Rotation, x, y, z );

	a = Vector( DesiredRotation );
	b = Vector( Rotation );

	thedot = a Dot b;

	if( thedot < - 0.9 && ! bForceHalfTurn )
	{
		FlipDirection();
	}
	else if( thedot < 0.9 )
	{
		if( bTurned )
		{
			if( ( y Dot a ) > 0 )
				PlayAnim( 'Turn90R', 0.5 , 0 );
			else
				PlayAnim( 'Turn90L', 0.5 , 0 );
		}
		else
		{
			if( ( y Dot a ) > 0 )
				PlayAnim( 'Turn90R', 0.5 , 0.2 );
			else
				PlayAnim( 'Turn90L', 0.5 , 0.2 );
		}
	}
}

/*****************************************************************************
  FUNCTION:     SetDesiredRotation
*****************************************************************************/
function SetDesiredRotation()
{
	local vector v;
	v = Destination - Location;
	v.Z = 0;
	DesiredRotation = Rotator( v );
}

/*****************************************************************************
  FUNCTION:     DestinationClear
*****************************************************************************/
function ClearDestination()
{
	local actor a;
	local float dist;
	local vector HitLocation, HitNormal, Path;
	a = Trace( HitLocation, HitNormal, Destination, Location, False );
	if( a == Level )
	{
		Path = Destination - Location;
		Path /= VSize( Path );
		dist = VSize( HitLocation - Location ) - 300;
		if( dist < 0 )
			dist = 0;
		Destination = Location + Path * dist;
	}
}

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 90;
	theRange = 500;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
