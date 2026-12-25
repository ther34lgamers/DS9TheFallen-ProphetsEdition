/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoFlyingBugProjectile
*
*  Author        Micheld e Messieres
*
*  Date          99-10-17
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/
class DS9_JerradoFlyingBugProjectile expands Pawn;

#exec MESH C3DIMPORT MESH=DS9_JerradoFlyingBugProjectile C3DFILE=MODELS\JER_FlyingBugFX.c3d
// #exec MESH C3DIMPORT MESH=DS9_JerradoFlyingBugProjectile C3DFILE=MODELS\DS9_JerradoFlyingBug.c3d

var float Damage;
var float MomentumTransfer;
var	float Energy;
var vector LandNormal;
var	rotator DestRot;
var vector HitLocation;
var float ChancePoisonous;

var sound Whoosh, Impact1, Impact2, Impact3, Hit1, Hit2, Hit3;
#exec AUDIO IMPORT FILE=Sounds\SR3_Bat_Glide2.wav	NAME=DS9_JerradoFlyingBugProjectile_WhooshSnd	GROUP="DS9_JerradoFlyingBugProjectile"

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Impact1.wav	NAME=JER_FlyingBugProjectile_Impact1	GROUP="DS9_JerradoFlyingBugProjectile"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Impact2.wav	NAME=JER_FlyingBugProjectile_Impact2	GROUP="DS9_JerradoFlyingBugProjectile"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Impact3.wav	NAME=JER_FlyingBugProjectile_Impact3	GROUP="DS9_JerradoFlyingBugProjectile"

#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Tongue1.wav	NAME=JER_FlyingBugProjectile_Hit1		GROUP="DS9_JerradoFlyingBugProjectile"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Tongue2.wav	NAME=JER_FlyingBugProjectile_Hit2		GROUP="DS9_JerradoFlyingBugProjectile"
#exec AUDIO IMPORT FILE=Sounds\JER_FlyingBug_Tongue3.wav	NAME=JER_FlyingBugProjectile_Hit3		GROUP="DS9_JerradoFlyingBugProjectile"


/*****************************************************************************
  STATE:		PlayImpactSound
  DESCRIPTION:	Hits wall
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayImpactSound()
{
	local float ran, pitch;

	pitch = 1.0;

	ran = FRand();

	if( ran < 0.33 )
		PlaySound( Impact1, SLOT_NONE, 1.0, false, ,pitch  );
	else if( ran < 0.66 )
		PlaySound( Impact2, SLOT_NONE, 1.0, false, ,pitch  );
	else 		
		PlaySound( Impact3, SLOT_NONE, 1.0, false, ,pitch  );
}


/*****************************************************************************
  STATE:		PlayHitSound
  DESCRIPTION:	Hits player
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayHitSound()
{
	local float ran, pitch;

	pitch = 2.0;

	ran = FRand();

	if( ran < 0.33 )
		PlaySound( Hit1, SLOT_NONE, 1.0, false, ,pitch  );
	else if( ran < 0.66 )
		PlaySound( Hit2, SLOT_NONE, 1.0, false, ,pitch  );
	else 		
		PlaySound( Hit3, SLOT_NONE, 1.0, false, ,pitch  );
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	Energy -= deltaTime;
	
	Super.Tick( deltaTime );

	if( VSize( Location - Level.Player.Location ) > 500 || Enemy == None )
		Destroy();
}

/*****************************************************************************
  FUNCTION:     HitWall
  DESCRIPTION:  Stick in wall
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
event HitWall( vector HitNormal, actor Wall )
{
//	BroadCastMessage( "Hit Wall" );
	HitSurface( HitNormal );
}

/*****************************************************************************
  FUNCTION:     Landed
  DESCRIPTION:  Stick in floor
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
event Landed( vector HitNormal )
{
//	BroadCastMessage( "Landed" );
	HitSurface( HitNormal );
}

/*****************************************************************************
  FUNCTION:     HitSurface
  DESCRIPTION:
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
function HitSurface( Vector norm )
{
	if( IsInState( 'wiggle' ) )
		return;

	LandNormal = norm;
	PlayImpactSound();
	if( FRand() < 0.50 )
		GotoState( 'stuck' );
	else
		GotoState( 'stuck' );
}

/*****************************************************************************
  FUNCTION:     Flying
  DESCRIPTION:  shoot towards enemy
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
auto state Flying
{
	begin:
		PlaySound( Whoosh, SLOT_NONE, 1.0, false, , 1.2 + FRand()/2  );

//		BroadCastMessage( "Flying" );
		LoopAnim( 'flap', 3 );
		SetPhysics( PHYS_Falling );
		Velocity = Enemy.Location - Location;
		Velocity.Z += 5;
		Velocity *= AirSpeed / VSize( Velocity );
}

/*****************************************************************************
  FUNCTION:     Stuck
  DESCRIPTION:  Stick in floor
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
state Stuck
{
	function Tick( float deltaTime )
	{
		local vector penetrate;

		Global.Tick( deltaTime );
		DestRot = Rotator( LandNormal * -1 );
		DoRotation( deltaTime );

		DrawScale -= deltaTime;
		if( DrawScale < 0 )
			Destroy();
	}

	begin:
		RotationRate.Yaw = 20000;
		RotationRate.Pitch = 20000;
		RotationRate.Roll = 20000;
//		BroadCastMessage( "Stuck" );
		SetPhysics( PHYS_Flying );
		Velocity = Vect(0,0,0);
		Acceleration = Vect(0,0,0);
		MoveTo( Location, AirSpeed );
		LoopAnim( 'flap', 3 );

	wiggle:
		Sleep( 5.0 );
		Goto( 'wiggle' );
}

/*****************************************************************************
  FUNCTION:     Wiggle
  DESCRIPTION:  wiggle about
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
state Wiggle
{
	function Tick( float deltaTime )
	{
		local vector v;

		if( Energy < 2 && Energy > 0 )
		{
			DesiredRotation.Pitch = 0;
			SetRotation( DesiredRotation );
			Velocity = Vect( 0,0,0 );
			PlayAnim( 'flap',0.2, 0.2 );
			Energy = 0;
		}
		else if( Energy > 0 )
		{
			Global.Tick( deltaTime );
			DesiredRotation = Rotation + RotationRate * deltaTime;
	
			DesiredRotation.Pitch = 0;
			
			SetRotation( DesiredRotation );

			RotationRate *= ( 1 - deltaTime );

			if( RotationRate.Yaw < 65536 / 2 )
				RotationRate.Yaw = 65536 / 2;
			if( RotationRate.Roll < 65536 / 2 )
				RotationRate.Roll = 65536 / 2;

			v = Vector( Rotation );
			v *= 100 * Energy / VSize( v );
			Velocity += v * deltaTime;
		}
	}

	begin:
//		BroadCastMessage( "Wiggle" );
		SetPhysics( PHYS_Falling );
		LoopAnim( 'flap', 20 );
		bRotateToDesired = True;
		RotationRate.Yaw   = 30000 * Energy;
		RotationRate.Pitch = 30000 * Energy;
		RotationRate.Roll  = 30000 * Energy;
	hop:
		Velocity = Enemy.Location - Location;
		Velocity *= Energy * 10 * FRand() / VSize( Velocity );
		Velocity += VRand() * 10 * Energy;
		Velocity.Z = Energy * 5;
	wiggle:
		Sleep( 0.5 + FRand() );
		Goto( 'hop' );
}

/*****************************************************************************
  FUNCTION:     Touch
  DESCRIPTION:
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
event Touch( actor Other )
{
//	BroadCastMessage( "Bump" );

	if( Pawn( Other ) != None && DS9_JerradoFlyingBug( Other ) == None )
	{
		PlayHitSound();

		Other.TakeDamage(	Damage,
						Instigator,
                        Location,
                        Normal( Location - Other.Location ),
                        'bitten');

		if( FRand() < ChancePoisonous )
		if( Enemy == Level.Player && !Level.Player.bPoisoned )
		if( Owner != None )
		if( DS9_JerradoFlyingBug( owner ) != None )
		{
			if( Level.Player.myHud != None )
				Level.Player.myHud.HudMessage( DS9_JerradoFlyingBug( owner ).PoisonedPlayerString );
			Level.Player.bPoisoned = True;
		}

	}
	Destroy();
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

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-17 Michel  -started-
*****************************************************************************/
