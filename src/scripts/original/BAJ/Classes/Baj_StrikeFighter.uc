/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_StrikeFighter
*
*  Author        Paul Im - Michel de Messieres
*********************************************************************************/
class Baj_StrikeFighter expands DS9_NoCollisionWeaponKludge;

#exec MESH C3DIMPORT MESH=Baj_StrikeFighter C3DFILE=MODELS\Baj_StrikeFighter.c3d

#exec OBJ LOAD FILE=..\sounds\DS9_Telemetry.uax

var sound FighterWarp, FighterIn;

var( Baj_StrikeFighter ) float HoverDistance;
var( Baj_StrikeFighter ) float SwoopDistance;

var vector		Destination;
var float		AccelRate;
var float		MaxSpeed;
var rotator		DestRot;
var vector		Start;
var float       AwayDist;
var float       Dist;
var float		MinX, MaxX, Y1, Y2, Y3, Y4, ZHeight;
var Actor       Target;
var bool        bRightFire;
var float		FireWait;
var float		ProjSpeed;
var int         Rolling;
var float		RollingTotal;
var bool		bRolling;
var int			OptimizeShutDown;

var int         SpecialTarget, LatentSpecialTarget;
var vector      SpecialTargetLoc;
var actor       SpecialTargetActor;
var bool        bFiredOnSpecialTarget;
var	int			AttemptKill;
var sound		LoopSound;
var bool        bKnockDirection;

var float		WaitKnocked;

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = 120;
	theRange = 5000;
}

function PostBeginPlay()
{
	local vector v;
	local Baj_StrikeFighter_Target theTarget;
	local Baj_StrikeFighter_Trigger theTrigger;

	foreach AllActors( class'Baj_StrikeFighter_Target', theTarget )
		theTarget.theFighter = self;

	foreach AllActors( class'Baj_StrikeFighter_Trigger', theTrigger )
		theTrigger.theFighter = self;

	if( IsInState( 'JerradoSwoopOut' ) == false )
	{
		v.X = MaxX + 10000;
		v.Y = Y3;
		v.Z = ZHeight + 3000;
		SetLocation( v );

		if( IsInState( 'Hovering' ) == true )	// no no no
			GotoState( 'SwoopOut' );	
	}
}

function AttackPoint( Vector Loc )
{
	LatentSpecialTarget = 1;
	SpecialTargetLoc = Loc;
}

function AttackActor( Actor A, int numTries )
{
	AttemptKill = numTries;
	if( AttemptKill < 1 )
		AttemptKill = 1;	// have to try at least once

	LatentSpecialTarget = 2;
	SpecialTargetActor = A;
}

function bool PlayerWeaponHitsFighter()
{
	local actor a;
	local vector v1, v2;

	if( Level.Player.Weapon == None )
		return false;
	if( CTV_Weapon( Level.Player.Weapon ) == None )
		return false;

	a = Trace( v1, v2, Location, CTV_Weapon( Level.Player.Weapon ).WeaponTipLocation, true );

	if( a != None )
		return false;

	return true;
}

function FiredOn( Rotator r )
{
}

function InitialPosition()
{
	local vector v;
	v.X = MaxX + AwayDist;
	v.Y = Y3;
	v.Z = ZHeight;
	Destination = v;
	SetLocation( v );
}

function bool ValidHoverTarget()
{
	local vector v;

	v = Level.Player.Location;

	if( v.Z < ZHeight && v.Z > ZHeight - 500 )
	if( v.X > MinX )
	if( v.X < MaxX )
	if( v.Y > Y1 )
	if( v.Y < Y4 )
		return true;

	return false;
}

function bool ValidSwoopTarget()
{
	local vector v;

	if( SpecialTarget > 0 )
		return true;

	v = Level.Player.Location;

	if( v.Z  > ZHeight )
	if( v.X > MinX )
	if( v.X < MaxX )
	if( v.Y > Y1 )
	if( v.Y < Y4 )
		return true;

	if( v.Y >= Y1 )
	if( v.X > MinX )
		return true;	 // player is exploring shuttle area and can be shot

	return false;
}

function Trigger( actor Other, pawn EventInstigator )
{
//	Destroy();		// 2nd trigger destroys ship
}

state() Dormant
{
	ignores Tick;

	function BeginState()
	{
		bHidden = True;
	}

	function EndState()
	{
		bHidden = False;
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'SwoopOut' );
	}

	function GetTricorderFOVData( out float theFov, out float theRange )
	{
	}
}

state ShutDown
{
	function BeginState()
	{
		bHidden = True;
	//	BroadCastMessage( "Shutdown" );
	}

	function EndState()
	{
		bHidden = False;
	//	BroadCastMessage( "Activated" );
	}

	function Tick( float deltaTime )
	{
		++OptimizeShutDown;

		if( OptimizeShutDown > 10 )
		{
			if( ValidSwoopTarget() )
			{
				GotoState( 'SwoopOut' );
			}
			if( ValidHoverTarget() )
			{
				InitHover();
				GotoState( 'Hovering' );
			}
			OptimizeShutDown = 0;
		}
	}

	function GetTricorderFOVData( out float theFov, out float theRange )
	{
	}

	begin:
		Velocity = Vect( 0,0,0 );
		Acceleration = Vect( 0,0,0 );
		InitialPosition();
}

event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	BroadCastMessage( " Baj Strike Fighter Took Damage " );
}

state Knocked
{
	function Execute( bool bFirst )
	{
		bMultiTextureOn = true;
		MultiTextureOneStyle = STY_Blended;
		MultiTextureTwoStyle = STY_Translucent;
		MultiTextureOneScaleGlow = 1.0;
		MultiTextureTwoScaleGlow = 1.0;
		MultiTextureTwoFatness = 130;
		bMultiTextureTwoUnlit = True;
		AmbientGlow = 255;		
		MultiTextureTwo = Texture'Proc5';
	
		if( bFirst )
		{
			Velocity.X += 30;
			RotationRate.Roll  = 6000 * FRand();
			RotationRate.Yaw   = 6000 * FRand();		
			RotationRate.Pitch = 6000 * FRand();
		}
	}

	function FiredOn( Rotator r )
	{
		local vector a;
		local vector b;

		if( ! PlayerWeaponHitsFighter() )
			return;

		a = Vector( r );
		b = Location - Level.Player.Location;
		b /= VSize( b );

		if( a Dot b > 0.999 )
		{
			Execute( false );
			WaitKnocked = 2.7;
		}
	}

	function EndState()
	{
		bMultiTextureOn = false;
		RotationRate.Roll  = 6000;
		RotationRate.Yaw   = 6000;		
		RotationRate.Pitch = 6000;
	}

	function BeginState()
	{
		local vector v;

		RotationRate.Roll  = 0;
		RotationRate.Yaw   = 0;		
		RotationRate.Pitch = 0;

		if( FRand() < 0.5 )
			bKnockDirection = True;
		else
			bKnockDirection = False;

		v = Location - Level.Player.Location;
		v /= vsize( v );
		v *= 100;
//		Velocity += v;

		WaitKnocked = 500; // we will reset in a sec
	}

	function Tick( float deltaTime )
	{
//		if( bKnockDirection )
//			SetRotation( Rotation + RotationRate * deltaTime );
//		else
//			SetRotation( Rotation + RotationRate * deltaTime );

		local vector a, b;
		local float mag;
		local float dist;
		local float t;
		local vector hit, off;
		local vector Path;

		Target = Level.Player;

		Destination = Target.Location;
		
		dist = VSize( Destination - Location );

		Path = ( Destination - Location ) / dist;

		t = dist / ProjSpeed + 0.03;	// slight fix to make more accurate

		Destination += Target.Velocity * t;

		DestRot = Rotator( Destination - Location );

		Destination.X += HoverDistance;

		DoRotation( deltaTime );

		Acceleration = Destination - Location;
		Acceleration *= 3;
		Acceleration += VRand() * 50;

		if( Velocity Dot Acceleration > 0 )
		{
			Acceleration *= 0.03;	// slow acceleration if we are in right direction
			Velocity *= 0.999;		// apply some drag to avoid orbital behavior
		}

		if( Location.Y < Y1 + 1800 )
		{
			if( Velocity.Y < 0 )
				Velocity.Y = 0;
			Acceleration.Y = 50;
		}

		if( Location.Y > Y4 - 1800 )
		{
			if( Velocity.Y > 0 )
				Velocity.Y = 0;
			Acceleration.Y = 50 * -1;
		}

		mag = VSize( Velocity );

		if( mag > 300 )
			Velocity *= 300 / VSize( Velocity );
	
		a = Vector( Rotation );
		b = Level.Player.Location - Location;
		b /= VSize( b );

		MultiTextureTwoScaleGlow -= deltaTime * 0.5;
	
		WaitKnocked -= deltaTime;
		if( WaitKnocked <= 0 )
			GotoState( 'Hovering' );
	}
	
	begin:
		Sleep( 0.3 );
		Execute( true );
		WaitKnocked = 2.7;
}

function InitHover()
{
	local vector p;

	p.X = MaxX + 300;
	p.Y = Y1 + 1600;
	p.Z = ZHeight - 400;

	SetLocation( p );

	Velocity = Vect( 0,0,0 );

	AccelRate = 500;

	RotationRate.Roll  = 60000;
	RotationRate.Yaw   = 60000;		
	RotationRate.Pitch = 60000;

	WarningShot();
}

state TurnAround
{
	function FiredOn( Rotator r )
	{
	}

	function EndState()
	{
		PlaySound( FighterWarp, SLOT_None, 500.0, , 20000 );
	}

	function BeginState()
	{
	}

	function Tick( float deltaTime )
	{
		Acceleration = Location - Level.Player.Location;

		Acceleration *= 200 / VSize( Acceleration );

		Velocity += Acceleration * deltaTime;

		SetLocation( Location + Velocity * deltaTime );

		DestRot = Rotator( Vect(1,0,0) );	// go straight out

		DoRotation( DeltaTime );
	}

begin:
	Sleep( 1.7 );
	GotoState( 'SwoopOut' );
}

state() Hovering
{
	function FiredOn( Rotator r )
	{
		local vector a;
		local vector b;

		if( ! PlayerWeaponHitsFighter() )
			return;

		a = Vector( r );
		b = Location - Level.Player.Location;
		b /= VSize( b );

		if( a Dot b > 0.999 )
			GotoState( 'Knocked' );
	}

	function EndState()
	{
	}

	function BeginState()
	{
		AmbientSound = LoopSound;
	}

	function bool SeePlayer()
	{
		local actor A;

		local vector HitLocation, HitNormal;

		if( Trace( HitLocation, HitNormal, Level.Player.Location, Location, False ) == Level )
			return false;
		return true;
	}

	function Tick( float deltaTime )
	{
		local vector a, b;
		local float mag;
		local float dist;
		local float t;
		local vector hit, off;
		local vector Path;

		Target = Level.Player;

		Destination = Target.Location;
		
		dist = VSize( Destination - Location );

		Path = ( Destination - Location ) / dist;

		t = dist / ProjSpeed + 0.03;	// slight fix to make more accurate

		Destination += Target.Velocity * t;

		DestRot = Rotator( Destination - Location );

		Destination.X += HoverDistance;

		DoRotation( deltaTime );

		Acceleration = Destination - Location;
		Acceleration *= 3;
		Acceleration += VRand() * 50;

		if( Velocity Dot Acceleration > 0 )
		{
			Acceleration *= 0.03;	// slow acceleration if we are in right direction
			Velocity *= 0.999;		// apply some drag to avoid orbital behavior
		}

		if( Location.Y < Y1 + 1800 )
		{
			if( Velocity.Y < 0 )
				Velocity.Y = 0;
			Acceleration.Y = 50;
		}

		if( Location.Y > Y4 - 1800 )
		{
			if( Velocity.Y > 0 )
				Velocity.Y = 0;
			Acceleration.Y = 50 * -1;
		}

		mag = VSize( Velocity );

		if( mag > 300 )
			Velocity *= 300 / VSize( Velocity );
	
		a = Vector( Rotation );
		b = Level.Player.Location - Location;
		b /= VSize( b );

		FireWait -= deltaTime;

		if( FireWait < 0 )
		if( Level.Player.Health > 0 )
		if( ! SeePlayer() )
			FireWait = FRand();

		if( FireWait < 0 )
		{
			if( a Dot b > 0.8 )
				Fire();

			FireWait = 0.1;

			if( FRand() < 0.4 )
				FireWait += FRand() * 0.5;	// break up the monotony

			if( FRand() < 0.1 )
				FireWait = 2.0;
		}

		if( !ValidHoverTarget() )
		{
			GotoState( 'TurnAround' );
		}		
	}
}

state DropBelowBridge
{
	function Tick( float deltaTime )
	{
		ScaleSize();

		SetRotation( Rotator( Vect(-1,0,0) ) );

		Acceleration = Destination - Location;

		Velocity = VSize( Acceleration ) * Normal( Destination - Location );
	}

	function BeginState()
	{
		Destination.X = MaxX + 40;
		Destination.Y = Y3 + 300;
		Destination.Z = ZHeight - 1800;
	}

	function EndState()
	{
		if( Level.Player != None )
			SetRotation( Rotator( Level.Player.Location - Location ) );
	}
}

function ClipStart()
{
	if( Start.Y < Y1 + 1000 )
		Start.Y = 1000;
	if( Start.Y > Y4 - 1000 )
		Start.Y = Y4 - 1000;

}

function GetFlightPlan()
{
	local vector v;
	local Pawn A;

	if( SpecialTarget > 0 )
	{
		if( SpecialTarget == 1 )
		{
			Start = SpecialTargetLoc;
			Target = None; // use the SpecialTargetLoc
			return;
		}
		if( SpecialTarget == 2 )
		{
			Start = SpecialTargetActor.Location;
			Target = None; // use the SpecialTargetActor
			return;
		}
	}

	if( Level != None && Level.Player != None )
	{
		v = Level.Player.Location;
		if( v.x > MinX && v.x < MaxX && v.y > Y1 && v.y < Y4 && v.z > ZHeight )
		{
			Start = v;
			ClipStart();
			Target = Level.Player;
			return;
		}
	}
	
	if( Target != None )
	{
		v = Target.Location;
		if( v.x > MinX && v.x < MaxX && v.y > Y1 && v.y < Y4 && v.z > ZHeight )
		{
			Start = v;
			ClipStart();
			return;
		}
	}

	Target = None;


	ForEach AllPawns( class'Pawn', A )
	{
		v = A.Location;
		if( A.Health > 0 )	// why kill corspes
		if( FRand() < 0.3 )	// don't always go after the same one
		if( v.x > MinX && v.x < MaxX && v.y > Y1 && v.y < Y4 && v.z > ZHeight )
		if( A.IsA( 'DS9_Bajoran_Fanatic' ) == false )
		if( A.IsA( 'DS9_Bajoran_Fanatic_Leader' ) == false )
		{
			Start = v;
			ClipStart();
			Target = A;
			return;
		}
	}

	Start.X = MaxX;
	Start.Y = Y1 + ( Y4 - Y1 ) * FRand();
	Start.Z = ZHeight;
}

event HitWall( Vector HitNormal, Actor Wall )
{
	Velocity += -1.6 * ( Velocity dot HitNormal ) * HitNormal;	// reflect off wall with dampening
}

function ScaleSize()
{
	local float dist;
	dist = VSize( Location - Level.Player.Location );

	DrawScale = Default.DrawScale * 3000 / dist;

	if( DrawScale > 1 )
		DrawScale = 1;
}

function TestLatentSpecialEvent()
{
	if( LatentSpecialTarget != 0 )
		SpecialTarget = LatentSpecialTarget;
	LatentSpecialTarget = 0;
}

state() Jerrado
{
	event BeginState()
	{
		bHidden = true;
	}

	event Tick( float deltaTime )
	{
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		AttackActor( Level.Player, 1 );	
	}

	function AttackActor( Actor A, int numTries )
	{
		Target = None;
		SpecialTarget = 2;
		SpecialTargetActor = A;
		Destination = A.Location;
		GotoState( 'JerradoSwoopIn' );
	}
	
	function AttackPoint( vector v )
	{
		Target = None;
		SpecialTarget = 1;
		SpecialTargetActor = None;
		SpecialTargetLoc = v;
		Destination = v;
		GotoState( 'JerradoSwoopIn' );
	}

}

state JerradoSwoopIn
{
	event Tick( float deltaTime )
	{
		local float dist;

		if( SpecialTargetActor != None )
			Destination = SpecialTargetActor.Location;

		// scale the size
		ScaleSize();

		Acceleration = Destination - Location;
		Acceleration *= AccelRate / VSize( Acceleration );

		DestRot = Rotator( Velocity );

		DoRotation( deltaTime );

		if( VSize( Velocity ) > MaxSpeed )
			Velocity *= MaxSpeed / VSize( Velocity );

		dist = VSize( Destination - Location );
		if( dist < 5000 )
			GotoState( 'JerradoSwoopOut' );
		else if( dist < 8000 )
		{
			FireWait -= deltaTime;

			if( FireWait < 0 )
			{
				FireWait = 0.1;
				Fire();
			}
		}
	}

	event BeginState()
	{
		bHidden = false;

		MaxSpeed = 3000;
		AccelRate = 3000;
		SetLocation( Destination - Vect( 1,0,0 ) * 5000 + Vect( 0,0,8000 ) );
		SetRotation( Rotator( Destination - Location ) );
		Velocity = MaxSpeed * Vector( Rotation );
	}

	
	function AttackActor( Actor A, int numTries ){}
	function AttackPoint( vector v ){}
}

state JerradoSwoopOut
{
	event Tick( float deltaTime )
	{
		// scale the size
		ScaleSize();

		Acceleration = Destination - Location;
		Acceleration *= AccelRate / VSize( Acceleration );

		DestRot = Rotator( Velocity );

		DoRotation( deltaTime );

		if( VSize( Velocity ) > MaxSpeed )
			Velocity *= MaxSpeed / VSize( Velocity );
	}

	event Timer()
	{
		GotoState( 'Jerrado' );
	}

	event BeginState()
	{
		AccelRate = 8000;
		Destination = Location + Vect( 1,0,0 ) * 50000 + Vect( 0,0,50000 );
		SetTimer( 4.0, false );
	}

	function AttackActor( Actor A, int numTries ){}
	function AttackPoint( vector v ){}
}

state() SwoopOut
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
	
//		if( ! ValidSwoopTarget() && ! ValidHoverTarget() )
//			GotoState( 'ShutDown' );
		
		if( VSize( Location - Start ) > AwayDist )
			GotoState( 'Approach' );

		Velocity = Vector( Rotation ) * MaxSpeed;
	}

	function BeginState()
	{
		AmbientSound = LoopSound;

		TestLatentSpecialEvent();

		RotationRate.Roll  = 10000;
		RotationRate.Yaw   = 10000;
		RotationRate.Pitch = 10000;

		GetFlightPlan();

		Destination.X = MaxX + AwayDist;
		Destination.Y = Y1 + 3000 + ( Y4 - Y1 ) * FRand();
		Destination.Z = ZHeight + 2000 + FRand() * 2000;

		if( SpecialTarget == 2 && SpecialTargetActor != None && SPecialTargetActor.Location.Y < Y1 )
			Destination.Z += 2000;	// got to have some height so we can hit balcony at a down angle

		AccelRate = 5000;

		Start = Destination;
		Start.X -= AwayDist;
	}
}

state Approach
{
	function BeginState()
	{
		bHidden = False;
		GetFlightPlan();
		Destination = Start;
		Destination.Z += FRand() * 2000;
		AccelRate = 5000;
		RotationRate.Roll = 20000;
		RotationRate.Yaw = 20000;
		RotationRate.Pitch = 20000;

		Velocity = Vector( Rotation ) * MaxSpeed;

//		if( ! ValidSwoopTarget() && ! ValidHoverTarget() )
//			GotoState( 'ShutDown' );
	}

	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );

		if( Dist < AwayDist - 1000 )
			GotoState( 'FlatDive' );
	}		
}

state FlatDive
{
	function Tick( float deltaTime )
	{
		local float t;
		local vector v, hit, dest, a, b;

		GetFlightPlan();

		if( Target != None )
		{
			if( Target != None )
				Start = Target.Location;
			else if( SpecialTarget == 1 )
				Start = SpecialTargetLoc;
			else if( SpecialTarget == 2 )
					Start = SpecialTargetActor.Location;
			v = Vector( Rotation ) * ProjSpeed;	//
			t = dist / VSize(v);// time to impact
		
			if( target != None )
				dest = Target.Location + Target.Velocity * t;	// where the target will be
			else if( SpecialTarget == 1 )
				dest = SpecialTargetLoc;
			else if( SpecialTarget == 2 )
				dest = SpecialTargetActor.Location + SpecialTargetActor.Velocity * t;
	
		//	hit = Location + v * t;							// where our shot will actually go if we fire now			
		//	v = hit - dest;									// the error correction we need
		//	v.x = 0;										// only z and y are relevant
		//	dest -= v * 3;									// head here to strafe target
			Destination = dest;
		}

	// global tick

	Acceleration = Destination - Location;
	Acceleration *= AccelRate / VSize( Acceleration );

	DestRot = Rotator( Destination - Location );

	DoRotation( deltaTime );

	if( VSize( Velocity ) > MaxSpeed )
		Velocity *= MaxSpeed / VSize( Velocity );

	Dist = VSize( Location - Start );
	
	//////////////////////////////////////////////////////////

		if( Dist < SwoopDistance || Location.X < MaxX + 1000 )
			GotoState( 'Recover' );
	
		a = Vector( Rotation );
		b = Destination - Location;
		b /= VSize( b );

		FireWait -= deltaTime;

		if( FireWait < 0 )
		{
			if( a Dot b > 0.8 )
				Fire();

			FireWait = 0.1;
		}
	}	

	function BeginState()
	{
		GetFlightPlan();

		
		if( FRand() < 0.5 )
			bRolling = True;
		RollingTotal = 0;
	}

	begin:
		Destination = Start;

}

function float RollingAmount( float deltaTime )
{
	if( bRolling )
	{
		RollingTotal += 40000 * deltaTime;

		if( RollingTotal < 65536 )
			return 40000 * deltaTime;
		else
			bRolling = False;
	}

	return 0;
}

state Recover
{
	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );

		Velocity = Vector( Rotation ) * MaxSpeed;
	}

	function SetRecoverPoint()
	{
		local float f;

		Destination = Location;
		f = FRand() * 7000;

		Destination.Z += f;

		if( Location.Y < Y1 + 3000 )
			Destination.Y += 5000;
		else if( Location.Y > Y4 - 2000 )
			Destination.Y -= 5000;
		else if( FRand() < 0.5 )
			Destination.Y += 7000 - f;
		else
			Destination.Y -= 7000 - f;
	}

	event EndState()
	{
		if( FRand() < 0.5 )
			PlaySound( FighterWarp, SLOT_None, 500.0, , 20000 );
	}

	begin:
		TestLatentSpecialEvent();

		if( bFiredOnSpecialTarget )
		{
			// if we are shooting at a pawn make sure it's dead
			if( Pawn( SpecialTargetActor ) == None || Pawn( SpecialTargetActor ).Health <= 0 || AttemptKill <= 0 )
			{	
				SpecialTarget = 0;
				bFiredOnSpecialTarget = false;
				AttemptKill = 1;
			}
			else
				--AttemptKill;
		}

		PlaySound( FighterIn, SLOT_None, 500.0, , 20000 );

		SetRecoverPoint();

		Sleep( 2.0 );
//
//		if( ValidHoverTarget() )
//		{
//			InitHover();
//			GotoState( 'Hovering' );
//		}
//		else
			GotoState( 'SwoopOut' );
}

state() Frozen
{
	function AttackPoint( Vector Loc )
	{
		FirePoint( Loc );
	}

	function AttackActor( Actor A, int numTries )
	{
		FirePoint( A.Location );
	}

	function FirePoint( vector loc )
	{
		local vector v;
		local rotator r;
		local Baj_StrikeFighter_Proj p;
		local vector strikePoint; 
		local float time;

		if( bRightFire )
			C3DGetAttachPtCoords( 'Right', v, r );
		else
			C3DGetAttachPtCoords( 'Left', v, r );

		bRightFire = !bRightFire;

		if( PointCheck( v ) == false )
			return;

		p = Spawn( class'Baj_StrikeFighter_Proj', self, , v, Rotator( loc - v ) );
		if( p != None )
			ProjSpeed = p.Speed;
	}

	event EndState()
	{
		Super.EndState();
		SetPhysics( PHYS_Particle );
	}

	event BeginState()
	{
		Super.BeginState();
		AmbientSound = LoopSound;
	}
}

function Fire()
{
	local vector v;
	local rotator r;
	local Baj_StrikeFighter_Proj p;
	local vector strikePoint; 
	local float time;

	if( Pawn( Target ) != None  && Pawn( Target ).Health <= 0 )
		return;

	if( bRightFire )
		C3DGetAttachPtCoords( 'Right', v, r );
	else
		C3DGetAttachPtCoords( 'Left', v, r );

	bRightFire = !bRightFire;

	if( Target != None )
		strikePoint = Location + Vector( Rotation ) * VSize( Target.Location - Location );
	else if( SpecialTarget == 1 ) // shooting a specific spot
		strikePoint = SpecialTargetLoc;
	else if( SpecialTarget == 2 )	// shooting pawn
	{
		// go for a perfect hit
		time = VSize( SpecialTargetActor.Location - Location ) / ProjSpeed;
		strikePoint = SpecialTargetActor.Location + SpecialTargetActor.Velocity * time;
	}

	if( PointCheck( v ) == false )
		return;

	p = Spawn( class'Baj_StrikeFighter_Proj', self, , v, Rotator( strikePoint - v ) );

	if( SpecialTarget == 1 && Target == None )
	{
		bFiredOnSpecialTarget = True;
	}

	if( SpecialTarget == 2 && Target == None )
	{
		bFiredOnSpecialTarget = True;
	}

	if( p != None )
		ProjSpeed = p.Speed;
}

function WarningShot()
{
	local vector v;
	local Baj_StrikeFighter_Proj p;
	v.X = -743;
	v.Y = -3005;
	v.Z = -320;
	p = Spawn( class'Baj_StrikeFighter_Proj', self, , Location, Rotator( v - Location ) );
	if( p != None )
		ProjSpeed = p.Speed;
}

function Tick( float deltaTime )
{
	ScaleSize();

	Acceleration = Destination - Location;
	Acceleration *= AccelRate / VSize( Acceleration );

	DestRot = Rotator( Velocity );

	DoRotation( deltaTime );

	if( VSize( Velocity ) > MaxSpeed )
		Velocity *= MaxSpeed / VSize( Velocity );

	Dist = VSize( Location - Start );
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
	local rotator r;
	local rotator x;

	x = Rotation;
	x.Roll -= Rolling;

	r.Yaw   = InterpolateAngle( x.Yaw,		DestRot.Yaw,	RotationRate.Yaw	* deltaTime );
	r.Pitch = InterpolateAngle( x.Pitch,	DestRot.Pitch,	RotationRate.Pitch	* deltaTime );
	r.Roll  = InterpolateAngle( x.Roll,		DestRot.Roll,	RotationRate.Roll	* deltaTime );

	Rolling += RollingAmount( deltaTime );
	if( !bRolling )
		Rolling = 0;

	r.Roll += Rolling;

	SetRotation( r );
}

