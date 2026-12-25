class DS9_ObanakWraith expands CTVE_Pawn;

#exec MESH C3DIMPORT	MESH=DS9_ObanakWraith		C3DFILE=MODELS\DS9_ObanakWraith.c3d CHARSCALE=96
#exec MESH C3DALTMESH	MESH=DS9_ObanakWraith		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb1-L H11=0.258820 H12=-0.965927 H13=0.000000 H21=0.965927 H22=0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb1-L R11=-0.058151 R12=-0.144302 R13=-0.987825 R21=-0.997733 R22=-0.025214 R23=0.062417 R31=-0.033913 R32=0.989213 R33=-0.142508 R41=-0.157720 R42=2.568234 R43=2.291958 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb2-L H11=0.984808 H12=-0.173648 H13=0.000000 H21=0.173648 H22=0.984808 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb2-L R11=-0.003938 R12=0.999316 R13=0.036817 R21=-0.927771 R22=0.010086 R23=-0.373019 R31=-0.373136 R32=-0.035626 R33=0.927094 R41=-0.000000 R42=-0.000000 R43=2.511156 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb1-R H11=-0.000000 H12=1.000001 H13=0.000000 H21=-1.000001 H22=-0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb1-R R11=0.978477 R12=-0.090391 R13=0.185601 R21=-0.011232 R22=0.874420 R23=0.485077 R31=-0.206137 R32=-0.476712 R33=0.854569 R41=-2.155308 R42=0.050926 R43=2.854426 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb2-R H11=0.996195 H12=0.087156 H13=0.000000 H21=-0.087156 H22=0.996195 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=DS9_ObanakWraith BONE=Thumb2-R R11=0.058353 R12=-0.884372 R13=0.463126 R21=0.747430 R22=-0.268830 R23=-0.607521 R31=0.661776 R32=0.381605 R33=0.645317 R41=0.000000 R42=-0.000000 R43=2.363244 RFLAG=4

#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkb					TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkb					TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkf					TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkf					TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkl					TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkl					TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkr					TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=walkr					TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runb					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runb					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runf					TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runf					TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runl					TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runl					TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runr					TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=runr					TIME=0.99	FUNCTION=FootStep

#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack1F				TIME=0.48	FUNCTION=AttackTwoHanded
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack2F				TIME=0.48	FUNCTION=AttackTwoHanded
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack1L				TIME=0.35	FUNCTION=AttackLeftHand
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack1R				TIME=0.35	FUNCTION=AttackRightHand

#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack1F				TIME=0.3	FUNCTION=PlayWhoosh
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack2F				TIME=0.4	FUNCTION=PlayWhoosh
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack1L				TIME=0.3	FUNCTION=PlayWhoosh
#exec MESH NOTIFY MESH=DS9_ObanakWraith SEQ=Attack1R				TIME=0.3	FUNCTION=PlayWhoosh

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax


#exec AUDIO IMPORT NAME=ElectricAttackSound FILE=sounds\obi_test1.wav
#exec AUDIO IMPORT NAME=LoopingSound FILE=sounds\obi_float_2.wav

var bool bSeePlayer;
var float PretendTime;
var float LastBegTime;

var bool bFleeingObanak; 
var sound ElectricAttack;

var OB_Corona armLeft, armRight;
var DS9_ObanakEye eyeLeft, eyeRight;

var float Ceiling;
var float Floor;
var float Radius;
var bool bDonePretending;

var() float Stage1AttackRange;
var() float Stage2AttackRange;
var() float Stage3AttackRange;

var() float ThrowDrumHealth;

var() float MeleeAttackRange;
var() byte  MeleeDamage;

var vector CenterVector; 
var float hoverPhase;
var bool bShieldOn;
var float ShieldPhase;
var float AttackRange;
var int turnDirection;
var vector TargetHit;
var float FireScaleGlow;
var float GlowArmR, GlowArmL;
var bool bGlowArmL, bGlowArmR;
var float EscapeTime;
var() int ShieldPower;
var int AttackSequence;
var float pitchModifier;
var float ambientSoundPitch;
var float targetSoundPitch;
var bool bFiddleWithOrb;
var float WaitPainSound;
var float WaitThrowDrum;
var bool bKilled;
var vector EscapeTarget;
var bool bAttackingObanak;
var float FleeingTime;

function PostBeginPlay()
{
	AttackRange = Stage1AttackRange;

	eyeLeft  = Spawn( class'DS9_ObanakEye', self );
	eyeRight = Spawn( class'DS9_ObanakEye', self );

	eyeLeft.attachName = 'LEye';
	eyeRight.attachName = 'REye';
}

function InitPlacement()
{
	switch( Level.Player.Speaker_Tag )
	{
		case 'SKO':
			CenterVector.X = 1948.00;
			CenterVector.Y = 1611.00;
			CenterVector.Z = 70.00;
			Ceiling = 460.0;
			Radius = 340.0;
			bFiddleWithOrb = true;
			break;
		case 'KRA':
			CenterVector.X = 15.00;		
			CenterVector.Y = -675.00;
			CenterVector.Z = 601.00;
			Ceiling = 1100.0;
			Radius = 200.0;
			bFiddleWithOrb = false;
			break;
		case 'WRF':
			CenterVector.X = -1465.00;		
			CenterVector.Y = 1147.00;
			CenterVector.Z = 350.00;
			Ceiling = 890.0;
			Radius = 400.0;
			bFiddleWithOrb = false;
			break;
	}
}

function bool DoEscape()
{
	switch( Level.Player.Speaker_Tag )
	{
		case 'SKO':
			return false;
			break;
		case 'KRA':
			return true;
			break;
		case 'WRF':
			return true;
			break;
	}
	return true;
}

function Destroyed()
{
	log( "Obanak was Destroyed " $ bAttackingObanak );

	KillEyes();
	DisArm();

	Super.Destroyed();
}

function FootStep()
{
	if ( GetAnimGroup(AnimSequence) == 'Running' )
		PlayFoleySound( FS_FootStepRun );
	else
		PlayFoleySound( FS_FootStepWalk );
}

function ShotAt( Actor InstigatedBy )
{
	if( FRand() < 0.5 )
		GotoState( 'DodgeRight' );
	else
		GotoState( 'DodgeLeft' );
}

event C3DPreRender()
{
	Super.C3DPreRender();

	PositionEyes();
}

event HitWall( Vector HitNormal, Actor Wall )
{

}

function PositionEye( DS9_ObanakEye eye, name attachPt )
{
	local vector  v;
	local rotator r;
	local vector c, d;
	local float dotP;

	if( eye == None )
		return;

	if( Level.Player.Camera != None )
		c = Level.Player.Camera.Location;

	C3DGetAttachPtCoords( attachPt, v, r );

	d = Vector( Rotator(c - v) );

	dotP = d dot Vector( Rotation );

	v += d * 10;

	eye.SetLocation( v );

	eye.ScaleGlow = dotP;
}

function PositionEyes()
{
	// try having eye handle it
//	PositionEye( eyeLeft,  'LEye' );
//	PositionEye( eyeRight, 'REye' );
}

function Vector RandomDestination()
{
	local vector v;
	v = CenterVector + VRand() * Radius;
	v.z = Floor + CollisionHeight;
	return v;
}

function bool CanSeePlayer( vector source )
{
	local actor A;
	local vector hitnormal, hitlocation;

	if( Level.player.health <= 0 )
		return false;

	A = Trace( hitlocation, hitnormal, Level.Player.Location, source, false );
	if( A == Level )
		return false;
	return true;
}

function bool PlayerInArena()
{
	if( Level.player.health <= 0 )
		return false;

	if( VSize( Level.Player.Location - CenterVector ) < Radius )
		return true;
	else
		return false;
}

function RangeVector( out Vector v, float range, optional vector orig )
{
	local float mag;

	v -= orig;

	mag = VSize( v );

	if( mag > 0 )
		v *= range / mag;
	
	v += orig;
}

function DoLoop( Name theAnim, optional float tween )
{
	if( tween == 0.0 )
		tween = 0.1;

	if( AnimSequence != theAnim )
		LoopAnim( theAnim, , tween );
}

function DoPlay( Name theAnim )
{
	PlayAnim( theAnim, , 0.1 );
}

state Walking
{
	event HitWall( Vector hitNormal, Actor Wall )
	{
		Destination = CenterVector;
	}

	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
		GotoState( 'LiftOff' );
		Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );
	}

	function vector PickOrb()
	{
		local vector v;
		v = CenterVector + VRand() * ( Radius / 2 );
		v.Z = Floor + CollisionHeight;
		return v;
	}

	function vector RandomDestination()
	{
		local vector v;
		v = CenterVector + VRand() * ( Radius / 2 );
		v.Z = Floor + CollisionHeight;
		return v;
	}

	function bool PlayerTooClose()
	{
		if( Level.Player.Health <= 0 )
			return false;

		if( VSize( Level.Player.Location - Location ) < Stage2AttackRange )
			return true;
		return false;
	}

	function Tick( float deltaTime )
	{
	//	if( FRand() < 0.05 )
		Global.Tick( deltaTime );

		if( PlayerTooClose() && ( CanSeePlayer( Location ) || PlayerInArena() ) )
			GotoState( 'LiftOff' );
	}

	function BeginState()
	{
		DoLoop( 'WalkF' );
	}

	begin:
		InitPlacement();
		SetPhysics( PHYS_Walking );

	strokeOrb:
		DoLoop('WalkF' );
		if( bFiddleWithOrb )
		{
			MoveTo( PickOrb(), GroundSpeed );
			DoLoop('IdleFiddle');
		}
		else
		{
			MoveTo( RandomDestination(), GroundSpeed );
		}
		Sleep( 3.0 + FRand() );		
		Goto( 'strokeOrb' );
}

state LiftOff
{
	begin:
		PlayFoleySound(  FS_MaleExertion, , , pitchModifier );
		SetPhysics( PHYS_Newtonian );
		DoPlay( 'LiftOff' );
		Sleep( 0.4 );
		Acceleration = Vect( 0, 0, 50 );
		FinishAnim();
		Sleep( 1.0 );
		GotoState( 'Fly' );
}

state Landing
{
	event Landed( vector HitNormal )
	{
		PlayFoleySound(  FS_MaleExertion, , , pitchModifier );
		GotoState( 'Walking' );
	}

	begin:
		SetPhysics( PHYS_Falling );
	//	DoPlay( 'Land' );
}

state StartUpAI
{
	function BeginState()
	{
	}

	function Falling()
	{
	}

	function Landed( vector HitNormal )
	{
	}

Begin:
	GotoState( 'Fly' );
}

auto state Fly
{
	function Vector PickDestination()
	{
		local vector WantedLocation;
		local vector WayPoint, v, v1, v2;
		local vector x, y, z;
		local float mag;

		if( bSeePlayer )
		{
			WantedLocation = Location - Level.Player.Location;
			RangeVector( WantedLocation, AttackRange );
			WantedLocation += Level.Player.Location;
			
			if( VSize( WantedLocation - CenterVector ) > Radius )	// if getting pinched, circle around player
			{
				v = Location - CenterVector;

				GetAxes( Rotator( v ), X, Y, Z );

				v1 = Location + Y * 100;
				v2 = Location - Y * 100;

				RangeVector( v1, Radius, CenterVector );
				RangeVector( v2, Radius, CenterVector );

				if( VSize( Level.Player.Location - v1 ) > VSize( Level.Player.Location - v2 ) )
					WantedLocation = v1;
				else
					WantedLocation = v2;
			}
		}
		else
		{
			WantedLocation = Level.Player.Location + VRand() * 1000;
			WantedLocation.Z = Level.Player.Location.Z;

			if( VSize( WantedLocation - CenterVector ) > Radius )	// if getting pinched, clip
				RangeVector( WantedLocation, Radius, CenterVector );
		}

		WantedLocation.Z = Level.Player.Location.Z + 50 + 20 * Sin( HoverPhase );
		
		if( FRand() < 0.05 )
			WantedLocation += VRand() * 100;

		return WantedLocation;
	}

	event HitWall( Vector hitNormal, Actor Wall )
	{
		Destination = CenterVector;
	}

	function Tick( float deltaTime )
	{
		// set the velocity based on the dist to destination
		local float mag, dist, velMag, distToPlayer;

		bSeePlayer = CanSeePlayer( Location );

		Global.Tick( deltaTime );

		hoverPhase += deltaTime;
		if( hoverPhase > 3.14 )
			hoverPhase -= 3.14;
		
		Acceleration = ( Destination - Location );

		mag = VSize( Acceleration );
		if( mag > AccelRate )
			Acceleration *= AccelRate / mag;

		if( mag < 20 )
		{
			velMag = VSize( Velocity );
			velMag -= AccelRate * deltaTime;

			if( velMag < 0 )
			{
				Velocity = Vect( 0,0,0 );
				Acceleration = Vect( 0,0,0 );
			}
			else
				Velocity *= velMag / VSize( Velocity );
		}

//		velMag = VSize( Velocity );

//		if( velMag > mag )
//			Velocity *= mag / velMag;

		FacePlayer();

		distToPlayer = VSize( Location - Level.Player.Location );

		if( distToPlayer < MeleeAttackRange && Level.Player.Health > 0 && PretendTime <= 0 )
			Destination = Level.Player.Location;

		if( FRand() < 0.02 && bSeePlayer && Level.Player.Health > 0 && PretendTime <= 0 )
			GotoState( 'Attack' );

//		if( ( ! bSeePlayer && PlayerInArena() == false ) || Level.Player.Health <= 0 )
//			GotoState( 'Hovering' );
	}

	event Bump( Actor Other )
	{	
		if( Other == Level.Player && Level.Player.Health > 0 && PretendTime <= 0 && OnTopPlayer() == false )
			GotoState( 'MeleeAttack' );
	}

	function HoverMove()
	{
		local vector path;
		local float mag, thedot;

		path = Destination - Location;
		mag = VSize( path );

		if( mag == 0.0 )
		{
			DoLoop( 'IdleHover', 0.4 );
			return;
		}

		path /= mag;

		thedot = path DOT ( Vector( Rotation ) );

		if( thedot > 0.5 )
			DoLoop( 'HoverF', 0.5 );
		else if( thedot < -0.5 )
			DoLoop( 'HoverB', 0.5 );
		else
			DoLoop( 'IdleHover', 0.5 );
	}

	begin:
		InitPlacement();
		SetPhysics( PHYS_Newtonian );
		Arm();
		DoLoop( 'IdleHover', 0.5 );

	fly:	
		TurnToward( Level.Player );
		Destination = PickDestination();
		HoverMove();
		MoveTo2( Destination, 5 );

		if( FRand() < 0.3 && Level.Player.Health > 0 && PretendTime <= 0 )
			GotoState( 'Attack' );
		else
			Goto( 'fly' );
}

function FacePlayer()
{
	local vector rotVect;

	rotVect = Level.Player.Location - Location;
	rotVect.Z = 0;
	DesiredRotation = Rotator( rotVect );
}

function FaceEscapeTarget()
{
	local vector rotVect;

	rotVect = EscapeTarget - Location;
	rotVect.Z = 0;
	DesiredRotation = Rotator( rotVect );
}

state DodgeRight
{
	function ShotAt( Actor InstigatedBy )
	{
	}

	function BeginState()
	{
		local vector X, Y, Z;
		SetPhysics( PHYS_Newtonian );
		GetAxes( Rotation, X, Y, Z );
		SetPhysics( PHYS_Newtonian );
		Velocity += Y * 400;
		DoPlay( 'DodgeR' );
	}
	
begin:
	FinishAnim();

	if( FRand() < 0.33 )
		GotoState( 'Attack' );
	else
		UpdateStage();

}

state DodgeLeft
{
	function ShotAt( Actor InstigatedBy )
	{
	}

	function BeginState()
	{
		local vector X, Y, Z;
		SetPhysics( PHYS_Newtonian );
		GetAxes( Rotation, X, Y, Z );
		SetPhysics( PHYS_Newtonian );
		Velocity -= Y * 400;
		DoPlay( 'DodgeL' );
	}
	
begin:
	FinishAnim();

	if( FRand() < 0.33 )
		GotoState( 'Attack' );
	else
		UpdateStage();
}

state MeleeAttack
{
	function Tick( float deltaTime )
	{
		local vector v;

		FacePlayer();
		Global.Tick( deltaTime );

		if( EscapeTime <= 0 )
			Acceleration = Level.Player.Location - Location;
		else if( EscapeTime > 1 )
		{
			Acceleration = Location - Level.Player.Location; // try to get away from the player
			Acceleration.Z = 500;

			// try not to hover above player
			v = Acceleration;
			v.Z = 0;
			if( VSize( v ) > 0 )
				v /= VSize( v );

			v *= 500;

			Acceleration += v;
		}
		else
			Acceleration = Location - Level.Player.Location; // try to get away from the player
	
	}

	function EndState()
	{
		NoGlowArm();
	}
		
	begin:
		bAttackingObanak = true;
		SetPhysics( PHYS_Newtonian );
		bGlowArmR = true;
		bGlowArmL = true;
		Sleep( 0.3 );

		if( FRand() < 0.5 )
			DoPlay( 'Mel1' );
		else
			DoPlay( 'Mel2' );

		Sleep( 0.3 );

		if( VSize( Location + Vector( Rotation ) * 30 - Level.Player.Location ) < 30 )
			HurtPlayer();
		else
			PlayFoleySound(  FS_MeleeMiss );

		FinishAnim();

		if( OnTopPlayer() )
			GotoState( 'Fly' );
		else
			UpdateStage();
}

function NoGlowArm()
{
	bGlowArmR = False;
	bGlowArmL = False;
}

function HurtPlayer()
{
	local vector m;
	m = Level.Player.Location - Location;
	m /= VSize( m );
	m *= 500;

	Level.Player.TakeDamage( MeleeDamage, None, Location, m, 'pummeled' ); 
	PlayFoleySound(  FS_PunchImpact );
}

function GetTargetHit()
{
	TargetHit = Level.Player.Location + Level.Player.Velocity * 0.4;
}

function bool OnTopPlayer()
{
	local vector z;
	if( Location.Z > Level.Player.Location.Z + 25 )
	{
		z = Location - Level.Player.Location;
		z.z = 0;
		if( VSize( z ) < 50 )
			return true;
	}
	return false;
}

state Attack
{
	function ShotAt( Actor InstigatedBy )
	{
		if( FRand() < 0.5 )
			Global.ShotAt( InstigatedBy );
	}

	function Tick( float deltaTime )
	{
		Global.Tick( deltaTime );
		FacePlayer();
	}

	event EndState()
	{
		NoGlowArm();
//		bIsAttacking = false;
	}

	event BeginState()
	{
		SetPhysics( PHYS_Newtonian );
		Enemy = Level.Player;
	}

	begin:
	if( Level.Player.Health <= 0 || CanSeePlayer( Location ) == false || OnTopPlayer() )
		{
			Sleep( 0.2 );
			GotoState( 'Fly' );
		}

		GetTargetHit();
		if( FRand() < 0.5 )
		{
			switch( AttackSequence )
			{
				case 0:
					bGlowArmR = true;
					break;
				case 1:
					bGlowArmL = true;
					break;
				case 2:
					bGlowArmR = true;
					bGlowArmL = true;
					break;
			}
		}
		else if( FRand() < 0.3 )
		{
			bGlowArmR = true;
			bGlowArmL = true;
		}
		else
		{
			if( FRand() < 0.5 )
				bGlowArmR = true;
			else 
				bGlowArmL = true;
		}

		// launch a barrel
		if( bGlowArmR && bGlowArmL )
		{
			if( FRand() < 0.5 )
				DoPlay( 'Attack1F' );
			else
				DoPlay( 'Attack2F' );
		}
		else if( bGlowArmR )
			DoPlay( 'Attack1R' );
		else if( bGlowArmL )
			DoPlay( 'Attack1L' );

		FinishAnim();

		++AttackSequence;

		if( AttackSequence > 2 )
			AttackSequence = 0;

		if( FRand() < 0.5 )
			Goto( 'begin' );
		else
			UpdateStage();
}

function bool SafeThrowDrum( DS9_Drum d )
{
	local vector plPath;
	local vector obPath;
	local float theDot;

	plPath = Normal( d.Location - Level.Player.Location );
	obPath = Normal( Location - Level.Player.Location );

	theDot = ( plPath dot obPath );

	if( theDot < 0.5 )
		return true;

	return false; // ob might hit himself - ouchie
}

function bool ThrowBarrel()
{
	local DS9_Drum d;
	local int count;
	count = 10;

	if( WaitThrowDrum > 0 )
		return false;

	foreach AllActors( class'DS9_Drum', d )
	{
		if( d.bPossessed == false )
		if( CanSeePlayer( d.Location ) )
		if( SafeThrowDrum( d ) )
		if( VSize( d.Location - Level.Player.Location ) > 200 )
		{
			while( count > 0 )
			{
				d.Contents = None;
				Spawn( class'DS9_DrumSpirit', d, , armLeft.Location );
				Spawn( class'DS9_DrumSpirit', d, , armRight.Location );
				count -= 2;
				WaitThrowDrum = 4.0;
			}
			return true ;
		}
	}
	return false;
}

function PlayWhoosh()
{
	Level.Player.PlayerPlayFoleySound( self, FS_MeleeMiss, 0.2 + FRand()*0.1, 3000 );
}

state AttackWithProp
{
	event BeginState()
	{	
		SetPhysics( PHYS_Newtonian );
	}

begin:
	AttackTwoHanded();
	GotoState( 'Stage3' );


}

function UpdateStage()
{
	if( bDeleteMe )
		return;

	if( Health > 300 ) // stage 1
	{
		AttackRange = Stage1AttackRange;
		if( IsInState( 'Fly' ) == False )
			GotoState( 'Fly' );
	}
	else if( Health > 100 ) // stage 2
	{
		AttackRange = Stage2AttackRange;
		if( IsInState( 'Fly' ) == False )
			GotoState( 'Fly' );
	}
	else 
	{
		AttackRange = Stage3AttackRange;
		if( IsInState( 'Fly' ) == False )
			GotoState( 'Fly' );
	}
}

function SendDeathEvent()
{	
	local actor a;

	log( "Obanak is sending death event: " $ Event );

	if( Event != '' )
	{
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( Level.Player, Level.Player );
		foreach GhostActors( class 'Actor', A, Event )
			A.Trigger( Level.Player, Level.Player );
	}
}

state Escape
{
	function AttackTwoHanded()
	{
	}

	function AttackRightHand()
	{
	}

	function AttackLeftHand()
	{
	}

	function UpdateStage()
	{
	}

	function ShotAt( Actor InstigatedBy )
	{
	}

	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
	{
	}

	function Tick( float deltaTime )
	{	
		Acceleration = EscapeTarget - Location;
		FaceEscapeTarget();

		UpdatePositions();
		UpdateShield( deltaTime );
		UpdateGlowArm( deltaTime );
		bIsAttacking = false;

		FleeingTime += deltaTime;

		if( VSize( Velocity ) > 300 )
			Velocity *= 300 / VSize( Velocity );

		if( FleeingTime > 3.0 )
			Destroy();
	}

	function Timer()
	{
		log( "Obanak destroyed himself" );
		Destroy();
	}

	function FindEndLevel()
	{
		local CTVE_EndLevel el;

		EscapeTarget = Location + Vect( 0,0,1000 ); // default

		foreach AllActors( class'CTVE_EndLevel', el )
		{
			EscapeTarget = el.Location;
			EscapeTarget.Z = Location.Z;
			return;
		}
	}

	event EndState()
	{
		log( "ERROR! Obanak left the End State" );
	}

	event BeginState()
	{
		bFleeingObanak = true;
		FindEndLevel();
		bCollideWorld = false;
		SetTimer( 3.0, false );
	}
}

function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	local vector v, path;
	local float dotPath, dotY;
	local vector X, Y, Z;

	local int oldHealth;

	oldHealth = Health;

	if( Health - nDamage <= 0 && ! bKilled )
	{
		bKilled = true;
		PlayDialog( "BAT", , 'WOK' );	// yaaahh!! Die Emissary!
		SendDeathEvent();
		if( DoEscape() )
			GotoState( 'Escape' );
		return;
	}

	if( bKilled )
		return;

	Velocity += momentum / mass;

	if( ( DamageType == 'Disintigrated' || DamageType == 'Energy' )  && ShieldPower > 0 )
	{
		ShieldOn();

		ShieldPower -= NDamage;
		
		if( ShieldPower >= 0 )
		{
			if( WaitPainSound <= 0 )
			{
				PlayFoleySound(  FS_MaleBreath, , 3000 , pitchModifier );
				WaitPainSound = 1.0;
			}
			return;
		}
		else
			nDamage = ShieldPower * -1;

	}

//	if( WaitPainSound <= 0 )
//	{
//		if( Health <= 500 )
//			PlayDialog( "EVT", '', 'WOK' );
//	//	PlayFoleySound(  FS_MalePain, , 3000 , pitchModifier );
//		WaitPainSound = 1.0;
//	}

	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );

	if( Health < 50 )
	{
		bDonePretending = true;
		PretendTime = 0.0; // done with that - go get em
	}

	if( ! bDonePretending && Health < 100 && LastBegTime < 0 )
	{
		LastBegTime = 4.0;
		PlayDialog( "EVT", , 'WOK' );	// pretend to be good
		PretendTime = 8.0;
		DLG_OldHealth = Health; // so we won't do a pain sound this time
	}

	if( EscapeTime < 0 )
		EscapeTime = 0;
	EscapeTime += 1.0; // we are getting hurt
	if( EscapeTime > 3 )
		EscapeTime = 3.0;

	// determine where we were hit
	v = hitLocation - Location;

	path = Vector( Rotation );

	if( VSize( v ) == 0.0 )
		DoPlay( 'Hit1F' );
	else
	{
		v /= VSize( v );
		

		dotPath = v dot path;


		if( dotPath < - 0.7 )
			DoPlay( 'Hit1B' );
		else if( dotPath > 0.7 )
			DoPlay( 'Hit1F' );
		else
		{
			GetAxes( Rotation, X, Y, Z );
			dotY = v dot Y;
			if( dotY > 0 )
				DoPlay( 'Hit1R' );
			else
				DoPlay( 'Hit1L' );
		}
	}

	if( Health <= 0 )	// this should never happen
	{
		Spawn( class'EXPLO.Nuke_Explosion', self, , Location );
		Destroy();
	}

	GotoState( 'Hurt' );
}

function Disintigrate()
{
	// i think not
}

state Hurt
{
	function ShotAt( Actor InstigatedBy )
	{
		if( FRand() < 0.4 )
			Super.ShotAt( InstigatedBy );
	}

	function BeginState()
	{
		SetPhysics( PHYS_Newtonian );
	}

	begin:
		SetPhysics( PHYS_Newtonian );
		Acceleration = Location - Level.Player.Location;
		Acceleration *= 400 / VSize( Acceleration );
		Acceleration += VRand() * 400;
		Acceleration.Z += 400 * FRand();
		NoGlowArm();
		FinishAnim();
		UpdateStage();
}

function float DistToPlayer()
{
	return VSize( Level.Player.Location - Location );
}

function ShieldOn()
{	
	bShieldOn = True;

	if( FRand() < 0.5 )
		PlaySound( sound'shield_hit1', Slot_None, 1.0 );
	else
		PlaySound( sound'shield_hit2', Slot_None, 1.0 );
}

function UpdateShield( float deltaTime )
{
	if( bShieldOn )
	{
		if( ShieldPhase <= 0 )
		{
			bMultiTextureOn = true;
			MultiTextureOneStyle = STY_Normal;
			MultiTextureTwoStyle = STY_Translucent;
			MultiTextureOneScaleGlow = 1.0;
			MultiTextureTwoScaleGlow = 0;
			MultiTextureTwoFatness = 160;
			bMultiTextureTwoUnlit = True;
			AmbientGlow = 254;		
			MultiTextureTwo = Texture'DS9.FedShieldFx';
		}

		ShieldPhase += deltaTime;
		if( ShieldPhase > 1 )
			bShieldOn = false;
	}
	else if( ShieldPhase > 0 )
	{
		ShieldPhase -= deltaTime;
		if( ShieldPhase <= 0 )
		{
			AmbientGlow = 8;
			ShieldPhase = 0;
			bMultiTextureOn = false;	
		}
	}

	MultiTextureTwoScaleGlow = ShieldPhase;
}

function Arm()
{
	local vector  v1, v2;
	local rotator r1, r2;

	C3DGetAttachPtCoords( 'LHand', v1, r1 );
	C3DGetAttachPtCoords( 'RHandx', v2, r2 );

	if( armLeft == None )
		armLeft = Spawn( class'OB_Corona', self, , v1 );
	if( armRight == None )
		armRight = Spawn( class'OB_Corona', self, , v2 );

	armLeft.OtherPair  = armRight;
	armRight.OtherPair = armLeft;
}

function UpdateGlowArm( float deltaTime )
{
	if( armLeft != None )
		armLeft.ScaleGlow = GlowArmL;
	if( armRight != None )
		armRight.ScaleGlow = GlowArmR;

	if( bGlowArmL )
		GlowArmL += deltaTime;
	else
		GlowArmL -= deltaTime;		

	if( bGlowArmR )
		GlowArmR += deltaTime;
	else
		GlowArmR -= deltaTime;	

	if( GlowArmL > 1 )	GlowArmL = 1;
	if( GlowArmL < 0 )	GlowArmL = 0;
	if( GlowArmR > 1 )	GlowArmR = 1;
	if( GlowArmR < 0 )	GlowArmR = 0;

	if( bGlowArmL || bGlowArmR )
		SoundVolume = 255 * FMax( GlowArmR, GlowArmL );
	else
		SoundVolume = 0;

//	if( GlowArmR == 0 && GlowArmL == 0 )
//		AmbientSound = None;
//	else
		AmbientSound = Sound'LoopingSound';
	SoundVolume = 255;
}

function DisArm()
{
	if( armLeft != None )
		armLeft.Destroy();
	if( armRight != None )
		armRight.Destroy();
	armLeft = None;
	armRight = None;
}

function KillEyes()
{
	if( eyeRight != none )
		eyeRight.Destroy();
	if( eyeLeft != None )
		eyeLeft.Destroy();
	eyeRight = None;
	eyeLeft = None;
}

function UpdatePositions()
{
	local vector  v1, v2;
	local rotator r1, r2;
	local vector path;


	if( armLeft != None )
	{
		C3DGetAttachPtCoords( 'LHand', v1, r1 );
		path = Level.Player.Camera.Location - v1;
		path /= VSize( path );

		armLeft.SetLocation( v1 + path * 15 );
	}

	if( armRight != None )
	{
		C3DGetAttachPtCoords( 'RHandx', v2, r2 );
		path = Level.Player.Camera.Location - v2;
		path /= VSize( path );
		armRight.SetLocation( v2 + path * 15 );		
	}
}

function Tick( float deltaTime )
{
	UpdatePositions();
	UpdateShield( deltaTime );
	UpdateGlowArm( deltaTime );
	EscapeTime -= deltaTime;
	ConstrainToArena();
	HandleDronePitch( deltaTime );
	WaitPainSound -= deltaTime;
	WaitThrowDrum -= deltaTime;
	LastBegTime -= deltaTime;

	if( PretendTime > 0 )
	{
		bIsAttacking = false;
		PretendTime -= deltaTime;
		if( PretendTime <= 0 )
		{
			PlayDialog( "BAT", , 'WOK' );	// yaaahh!! Die Emissary!
			bDonePretending = true;
		}
	}
	else
		bIsAttacking = true;

	if( bFleeingObanak )
		Destroy();
}

state Frozen
{
	function Tick( float deltaTime )
	{
		UpdatePositions();
		UpdateGlowArm( deltaTime );
		Super.Tick( deltaTime );
	}
}

function HandleDronePitch( float deltaTime )
{	
/*
	if( ambientSoundPitch < targetSoundPitch )
	{
		ambientSoundPitch += deltaTime * 5;
		if( ambientSoundPitch > targetSoundPitch )
			targetSoundPitch = 64.0;
	}

	if( ambientSoundPitch > targetSoundPitch )
		ambientSoundPitch -= deltaTime * 5;
*/
	SoundPitch = ambientSoundPitch;
}

function ConstrainToArena()
{
	local vector path;
	local float dotp;
	if( VSize( Location - CenterVector ) > Radius ) // too far
	{
		path = CenterVector - Location;
		Acceleration = path;
	}
}

function MultiMeshFX()
{
	local CTVE_MultiMesh MM;
	MM = NewMultiMesh();
	MM.Lifespan = 1.0;
}

function bool UsePrimary()
{
	local vector path;
	local float dotP;

	if( Health > 300 )
		return true;

	path = Location - Level.Player.Location;

	path /= VSize( path );

	dotP = path dot Vect( 0,0,1 );
	
	if( dotP > 0.8 )
		return true; // don't use fireball if right above player - hit self a lot

	return false;
}

function AttackTwoHanded()
{
	local vector shift;

	if( Level.Player.myHud != None )
	if( DS9_Hud( Level.Player.myHud ).bLetterBox )
		return;

	shift = Level.Player.Velocity * FRand() * 0.5;
	TargetHit += shift;
	AttackRightHand();
	TargetHit -= shift * 2;
	AttackLeftHand();
}

function AttackRightHand()
{	
	if( Level.Player.myHud != None )
	if( DS9_Hud( Level.Player.myHud ).bLetterBox )
		return;	

	if( armRight == None )
		return;

	if( Health < ThrowDrumHealth && ThrowBarrel() )
		return;

	targetSoundPitch = 74;

	if( UsePrimary() )
	{
		PlaySound( ElectricAttack, Slot_NONE, 1.0 );
		armRight.FireZap( TargetHit );
	}
	else
		armRight.FireAlt( TargetHit );
}

function AttackLeftHand()
{
	if( Level.Player.myHud != None )
	if( DS9_Hud( Level.Player.myHud ).bLetterBox )
		return;	

	if( armLeft == None )
		return;

	if( Health < ThrowDrumHealth && ThrowBarrel() )
		return;

	targetSoundPitch = 74.0;

	if( UsePrimary() )
	{
		PlaySound( ElectricAttack, Slot_NONE, 1.0 );
		armLeft.FireZap( TargetHit );
	}
	else
		armLeft.FireAlt( TargetHit );
}

function CIN_AttackRight( vector loc, bool bPrimary )
{
	if( armRight == None )
		return;

	if( bPrimary )
	{
		PlaySound( ElectricAttack, Slot_NONE, 1.0 );
		armRight.FireZap( loc );
	}
	else
		armRight.FireAlt( loc );
}

function CIN_AttackLeft( vector loc, bool bPrimary )
{
	if( armLeft == None )
		return;

	if( bPrimary )
	{
		PlaySound( ElectricAttack, Slot_NONE, 1.0 );
		armLeft.FireZap( loc );
	}
	else
		armLeft.FireAlt( loc );
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
