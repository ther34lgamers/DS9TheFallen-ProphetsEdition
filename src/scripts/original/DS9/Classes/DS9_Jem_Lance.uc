/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance
*
*  Author        Michel de Messieres
*
*  Date          99-12-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   JoltActor dictates the sparks fx and should always be:	None, Level, or Actor
*				 JoltActor is used to save the old TargetActor and maintain it if appropiate.
*
*********************************************************************************/
class DS9_Jem_Lance expands DS9_Weapon;

/*************************************************
   Import Mesh and Textures
*************************************************/
#exec MESH C3DIMPORT MESH=DS9_Jem_Lance C3DFILE=MODELS\JemTazer.c3d
#exec TEXTURE IMPORT NAME=DS9_JemLanceHudTexture FILE=Textures\W_JemTazer.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF
#exec OBJ LOAD FILE=textures\DS9_JemLance.utx PACKAGE=DS9.DS9_JemLance
#exec OBJ LOAD FILE=textures\ds9weaponfxdisruptor.utx PACKAGE=DS9.ds9weaponfxdisruptor

/*************************************************
   Editable Variables
**************************************************/
var( DS9_Jem_Lance ) float	AmmoUseRate;		// how much ammo is used per second by the alt fire
var( DS9_Jem_Lance ) float	MaxPullDistance;	// is distance to pull target is greater, break the lock
var( DS9_Jem_Lance ) float	BurstTime;			// duration of primary fire burst
var( DS9_Jem_Lance ) float	AttackTime;			// duration of sparks on lance during strike attack
var( DS9_Jem_Lance ) float	DampingConstant;	// damping constant for constraining critters in beam
var( DS9_Jem_Lance ) float	Power;				// strength of beam

/*************************************************
   Internal Variables
**************************************************/
var CTV_Earthquake	shake;				// earthquake to shake view while electrocuting someone
var float			LockDistance;		// when we grab someone, we hold them at that distance as we drag them around
var Actor			JoltActor;			// save last pawn caught in sparks
var float			AmmoUsed;			// since ammo is an int, we save smaller changes as a float until they build up to 1
var DS9_Jem_Lance_Sparks sparks;		// class which manages all the sparks for the weapon
var DS9_Jem_Lance_Sparks oldSparks;		// we have to finalize one set even as we start the next
var DS9_Jem_Lance_Muzzle_Flash flash;	// the muzzle flash on the tip of the weapon
var float MinFireTime;

/*************************************************
   Internal Blade Spark Variables
**************************************************/
const NumBladeSparks = 4;
var DS9_Jem_Lance_Spark    BladeSpark[4];
var vector OldSparkAttach1, OldSparkAttach2;	// interpolate attachments
var bool  bOldSparkAttach;						// are the old attachments good
var float  Phase;								// what phase are we at
var bool   bPhaseUp;							// is the phase increasing
var float  WaitHarm;							// have to time damage according to frame rate
var float  MinPulse;

/*************************************************
   Sounds
**************************************************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

// #exec AUDIO IMPORT NAME=DS9_Jem_Lance_Shing1 FILE=sounds\lance_shing1.wav
// #exec AUDIO IMPORT NAME=DS9_Jem_Lance_Shing2 FILE=sounds\lance_shing2.wav
// #exec AUDIO IMPORT NAME=DS9_Jem_Lance_Shing3 FILE=sounds\lance_shing3.wav
// #exec AUDIO IMPORT NAME=DS9_Jem_Lance_Shing4 FILE=sounds\lance_shing4.wav

var sound ZapSound;
var sound Shing[4];

/*************************************************
   Functions
**************************************************/

/*****************************************************************************
  FUNCTION:     SetSparkData
*****************************************************************************/
function SetSparkData( DS9_Jem_Lance_Sparks sp )
{
	if( sp == None )
		return;

	sp.SetLocation( WeaponTipLocation );
	sp.SetRotation( Rotation );

	if( CTV_Player( Level.Player ).bJemLanceAltFire == false && TargetActor != None )
	{
		sp.TargetActor    = TargetActor;
		sp.TargetNormal   = TargetNormal;
		sp.TargetLocation = TargetLocation;
	}
	else
	{
		sp.TargetActor    = None;
		sp.TargetNormal   = Vector( Rotation ) * -1;
		sp.TargetLocation = WeaponTipLocation + Vector( Rotation ) * CalibrateCrosshairRange;
	}
}

/*****************************************************************************
  FUNCTION:     WaterZapFX
*****************************************************************************/
function WaterZapFX()
{
	if( bFiring() == False )
		return;

	if( WaterPoint( Location ) )
		WaterFlash( Location );
	else if( WaterPoint( TargetLocation ) )
		WaterFlash( TargetLocation );
}

/*****************************************************************************
  FUNCTION:     WaterPoint
*****************************************************************************/
function bool WaterPoint( Vector v )
{
	local PointRegion theRegion;
	GetRegion( v, theRegion );
	if( theRegion.Zone.bWaterZone )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     SparksFX
  DECRIPTION:   Turn the sparks off / on as necessary
*****************************************************************************/
function SparksFX()
{
	if( sparks == None )
	{
		sparks = Spawn( class'DS9_Jem_Lance_Sparks', self,, WeaponTipLocation, Rotation );
	}

	if( flash == None )
		flash = Spawn( class'DS9_Jem_Lance_Muzzle_Flash', self,, WeaponTipLocation, Rotation );
}

/*****************************************************************************
  FUNCTION:     GlowFX
  DECRIPTION:   Turn the electricity effect on on the target JoltActor
*****************************************************************************/
function GlowFX()
{
	if( JoltActor == None )
		return;

	JoltActor.bMultiTextureOn = True;
	JoltActor.MultiTextureTwo = Texture'JemLanceForceF_a';
	JoltActor.MultiTextureOneScaleGlow = 1.0;
	JoltActor.MultiTextureTwoScaleGlow = FRand();
	JoltActor.MultiTextureOneStyle = STY_Normal;
	JoltActor.MultiTextureTwoStyle = STY_Translucent;
	JoltActor.MultiTextureTwoFatness = 150;
	JoltActor.bMultiTextureOneUnlit = true;	
	JoltActor.bMultiTextureTwoUnlit = true;	
}

/*****************************************************************************
  FUNCTION:     GlowFXOff
  DECRIPTION:   Turn the electricity effect off on the target JoltActor
*****************************************************************************/
function GlowFXOff()
{
	if( JoltActor == None )
		return;

	JoltActor.bMultiTextureOn = False;
	JoltActor.bMultiTextureOneUnlit = false;	
	JoltActor.bMultiTextureTwoUnlit = false;
}

/*****************************************************************************
  FUNCTION:     ShakeFX
  DESCRIPTION:  Spawn / Delete quake if necessary
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function ShakeFX()
{
	if( Level.Player.bFire == 0 && MinFireTime > MinPulse )
	{
		KillShakeFX();

		// make sure sparks are dead as well
		if( sparks != None )
		{
			sparks.Kill();
			sparks = None;
		}
	}
	else if( JoltActor != None )
	{
		if( shake == None )
		{
			shake = Spawn( class'CTV_Earthquake', self,, Location, );
			shake.Duration = 999999.0; // keep going till we specifically kill it
			shake.Magnitude = 0.4;
			shake.Radius = 50;
		}
	}
	else
		KillShakeFX();
}

/*****************************************************************************
  FUNCTION:     KillShakeFX
*****************************************************************************/
function KillShakeFX()
{
	if( shake != None )
	{
		shake.Destroy();
		shake = None;
	}
}

/*****************************************************************************
  FUNCTION:     RotationFX
  DESCRIPTION:  shake pawn around
*****************************************************************************/
function RotationFX()
{
	local rotator rot;		// apply a random rotational jitter to target

	if( JoltActor == None )
		return;

	rot = JoltActor.Rotation;

	rot.Yaw		+= ( ( FRand() * 2.0 ) - 1.0 ) * 4000;
	rot.Pitch	+= ( ( FRand() * 2.0 ) - 1.0 ) * 4000;
	rot.Roll	+= ( ( FRand() * 2.0 ) - 1.0 ) * 4000;

	JoltActor.SetRotation( rot );
}

/*****************************************************************************
  FUNCTION:     PhysicsFX
  DESCRIPTION:  Pull LastPawn towards weapon center point as distance LockDistance
*****************************************************************************/
function PhysicsFX(  float deltaTime )
{
	if( JoltActor == None )
	{
		return;
	}

	if( Pawn( JoltActor ) != None )
	{
		if( WaitHarm <= 0 )
		{
			if( Pawn( JoltActor ).ElectricJolt( Force(), 5, Pawn(Owner) ) )
				RotationFX();					// give pawn some random rotational jitters from electricity
			else
				ClearJoltActor( False );		// pawn does not accept jolting
			
			WaitHarm = 0.33;
		}
		else
			WaitHarm -= deltaTime;
	}
	else if( FRand() < 0.4 )
	{
		JoltActor.TakeDamage( 5, Owner, JoltActor.Location, Vect( 0,0,0 ), 'electricity' );
	}
}

/*****************************************************************************
  FUNCTION:     Force()
  DESCRIPTION:  calculate force to apply to pawn
*****************************************************************************/
function vector Force()
{
	local vector path;			// normal vector on line from weapon tip to Dest
	local vector force;			// the force we apply through ElectricJolt()
	local vector dampVel;		// the velocity along path of force
	local vector normalPath;	// normal of the path

	if( JoltActor == None || Pawn(JoltActor)==None || JoltActor.Physics == PHYS_None )
		return force;		// null vector

	// apply force field - damped harmonic oscillator
	path = LockDestination() - JoltActor.Location;
	normalPath = path / VSize( path );

	dampVel = normalPath * ( JoltActor.Velocity DOT normalPath );	// velocity along path of force
	
	if( dampVel DOT normalPath < 0 )
	{	
		dampVel = Vect( 0,0,0 );		// we need better damping
		JoltActor.Velocity *= 0.9;
	}

	// force is damped harmonic oscillation around the point LockDestination()
	force = Power * path - dampVel * DampingConstant;
	
	return force;
}

/*****************************************************************************
  FUNCTION:     ClearJoltActor
  DESCRIPTION:  handle release of target pawn
*****************************************************************************/
function ClearJoltActor( bool discharge )
{
	if( JoltActor == None )
		return;

	if( discharge )
		DischargeFX();

	GlowFXOff();

	JoltActor = None;
}

/*****************************************************************************
  FUNCTION:     GetJoltActor
  DESCRIPTION:  read new JoltActor from TargetActor
*****************************************************************************/
function GetJoltActor()
{
	if( JoltActor != None )
		ClearJoltActor( True );

	if( JoltActor == Level || DS9_ForceField_Mover( JoltActor ) != None )
		return;

	if( Pawn( TargetActor ) != None && Pawn( TargetActor ).Health <= 0 )
		return; // don't target corpses

	JoltActor = TargetActor;	

	LockDistance = VSize( TargetLocation - Location );			// save the new lock distance
}

/*****************************************************************************
  FUNCTION:     PreserveJoltActor
  DESCRIPTION:  continue using the current target
*****************************************************************************/
function PreserveJoltActor()
{
	if( JoltActor == None )
		return;

	if( JoltActor == Level )
		return;

	TargetActor = JoltActor;					// we don't change this pawn unless we stop firing
	TargetLocation = TargetActor.Location;		// get location
	TargetNormal = Location - TargetLocation;	// define the new normal path
	TargetNormal /= VSize( TargetNormal );		// normalize it

	// clear if stress maxes out weapon
	if( VSize( LockDestination() - JoltActor.Location ) > MaxPullDistance )
		ClearJoltActor( True );
}

/*****************************************************************************
  FUNCTION:     UpdateJoltActor
  DESCRIPTION:  Determine setting for TargetActor and JoltActor
*****************************************************************************/
function UpdateJoltActor()
{
	if( bFiring() )
	{
		if( JoltActor != None )
			PreserveJoltActor();
		else
			GetJoltActor();
	}
	else	
		ClearJoltActor( True );
}

/*****************************************************************************
  FUNCTION:     LockDestination
  DESCRIPTION:  get point we wish to pull target towards
*****************************************************************************/
function vector LockDestination()
{
	return( Location + WeaponAxesX * LockDistance );
}

/*****************************************************************************
  FUNCTION:     WaterFlash
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function WaterFlash( vector v )
{
//	DischargeFlash( v );

	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;
	Spawn( class'DS9_SparkStatic', Level.Player,, Level.Player.Location, );
	Instigator = Level.Player;
	HurtRadius( 20, 250, 'Exploded', 0, v );
	HurtRadius( 20, 250, 'Exploded', 0, Level.Player.Location );
	BigShakeFX();
	PlaySound( ZapSound, SLOT_NONE, 1.0, false,  ,1.0 );
}

/*****************************************************************************
  FUNCTION:     BigShakeFX
  DESCRIPTION:  Spawn a fat quake for water shock
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function BigShakeFX()
{
	local CTV_Earthquake quake;

//	if( PlyrPwn != Level.Player )
//		return;

	quake = Spawn( class'CTV_Earthquake', self,, Location, );
	quake.Duration = 0.9;
	quake.Magnitude = 3.0;
	quake.Radius = 50;
	quake.Speed = 1500;
}

/*****************************************************************************
  FUNCTION:     DischargeFlash
  DESCRIPTION:  attach flash fx to target
*****************************************************************************/
function DischargeFlash( vector v )
{
	local DS9_Jem_Lance_Discharge discharge;
	local int i;

	for( i = 0; i < 1; ++i )
	{
		discharge = Spawn( class'DS9_Jem_Lance_Discharge', self,, v, );
		discharge.SetRotation( rotator( Level.Player.OldCameraLocation - v ) );
	}
}

/*****************************************************************************
  FUNCTION:     DischargeFX
  DESCRIPTION:  hit target with a pulse and flash fx
*****************************************************************************/
function DischargeFX()
{
	local vector pulse;
	local int i;

	if( JoltActor == None || Pawn(JoltActor)==None )
		return;

	pulse = JoltActor.Location - Location;
	pulse *= 500 / VSize( pulse );
	
	JoltActor.ElectricJolt( pulse, 1, Pawn(Owner) );

//	DischargeFlash( JoltActor.Location );

	// give player a jolt back as well if appropiate	
	if( Owner == Level.Player )
	{
		pulse.Z = 0;
		Level.Player.Velocity -= pulse;
		Level.Player.Velocity.Z += 200;
	}

	PlaySound( ZapSound, SLOT_NONE, 1.0, false,  ,1.0 );
}

/*****************************************************************************
  FUNCTION:     Fire
*****************************************************************************/
function Fire( float Value )
{
	if( AmmoType.AmmoAmount <= 0 )
	{
		PlayNoAmmoSound();
		return;
	}

	if( AmmoCount() > 0 && IsInState( 'idle' ) )
		GotoState( 'NormalFiring' );
}

/*****************************************************************************
  FUNCTION:     AltFire
*****************************************************************************/
function AltFire( float Value )
{
	BroadCastMessage( "AltFiring" );
	GotoState( 'AltFiring' );	// hack n slash
}

/*****************************************************************************
  FUNCTION:     ProjectileFire
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    return None;
}

/*****************************************************************************
  FUNCTION:     SparksFX
  DECRIPTION:   Turn the sparks off / on as necessary
*****************************************************************************/
function SoundFX()
{
	if( bFiring() )
		AmbientSound = Sound'jem_lance_alt2';
	else
		AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     bFiring
  DECRIPTION:   Is the weapon currently being fired - normal or alt
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function bool bFiring()
{	
	if( Level.Player.Weapon != self || AmmoType.AmmoAmount <= 0 )
		return false;
	if( Level.Player.bFire == 0 && Level.Player.bAltFire == 0 )
		return false;
	return true;
}

/*****************************************************************************
  FUNCTION:     bNormalFiring
  DECRIPTION:   Is the weapon currently being normal fired
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function bool bNormalFiring()
{	
	if( bHidden || Level.Player.Health <= 0 || Level.Player.bFire == 0 || Level.Player.Weapon != self || AmmoType.AmmoAmount <= 0 )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     bAltFiring
  DECRIPTION:   Is the alt weapon currently being fired
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function bool bAltFiring()
{	
	if( bHidden || Level.Player.Health <= 0 || Level.Player.bAltFire == 0 || Level.Player.Weapon != self )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     StopFiring
  DECRIPTION:   Cease all firing
  REVISIONS:    00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
function StopFiring()
{	
//	if( PlyrPwn == None )
//		return;
		
	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;

	AmbientSound = None;

	ClearJoltActor( False );

	if( flash != None )
		flash.Destroy();
	if( sparks != None )
		sparks.Kill();
	sparks = None;
	flash  = None;
}

/*****************************************************************************
  FUNCTION:     DepleteAmmo
  DECRIPTION:   Reduce the ammo amount
*****************************************************************************/
function DepleteAmmo( float DeltaTime )
{	
    AmmoUsed += AmmoUseRate * DeltaTime;
	if(AmmoUsed >= 1.0)
    {
		AmmoType.UseAmmo( AmmoUsed );
        AmmoUsed -= int( AmmoUsed );
    }
}

/*****************************************************************************
  STATE:        NormalFiring
  DESCRIPTION:  Fire a burst for time BurstTime or infinite if BurstTime = 0
*****************************************************************************/
state NormalFiring
{
	function Tick( float DeltaTime )
	{
		Global.Tick( DeltaTime );	// determines JoltActor

		GlowFX();					// handle the glowing fx on JoltActor
		SparksFX();					// handle the sparks and muzzle flash
		SoundFX();					// handle the ambient sound fx
		PhysicsFX( deltaTime );		// handle the physics on the target
		WaterZapFX();				// electrocute player if touching water

		UpdateJoltActor();			// determine if we still have a valid JoltActor

		if( Pawn( JoltActor ) == None )	// if we have a pawn, let damage go natural - this is for little bugs and stuff
		{
			Instigator = level.Player;
			HurtRadius( 5, 25, 'Electricity', 0, TargetLocation );
		}

		DepleteAmmo( DeltaTime );

    	if( bNormalFiring() == False && MinFireTime > MinPulse )		// we may be low on ammo so we can kill fx immediately
    	{
			StopFiring();
    		GoToState( 'Waiting' );
    	}

		MinFireTime += deltaTime;
	}

	event bool PutDown()
	{
		StopFiring();
    	GoToState( 'Idle' );
		return true;
	}

	event bool HolsterWeapon()
	{
		StopFiring();
    	GoToState( 'Idle' );
		return true;
	}

	function Fire( float Value )
	{
	}

	function AltFire( float Value )
	{
	}

	function BeginState()
	{
		Instigator = Level.Player;
		Super.BeginState();
		MinFireTime = 0;
	}

	begin:
		RecordFireTime();

		if( BurstTime != 0 )
		{
			Sleep( BurstTime );
			StopFiring();
    		GoToState( 'Idle' );
		}
}

state Waiting
{
	begin:
		Sleep( 0.5 );
		GotoState( 'idle' );
}
/*****************************************************************************
  FUNCTION:        Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	Super.Tick( deltaTime );		
	ShakeFX();					// handle the shaking fx on Camera
}

function UpdateCrosshair()
{
	Super.UpdateCrosshair();

	if( CTV_Player( Level.Player ).bJemLanceAltFire )
	{
			ProjectedCrosshair.AmbientGlow = 0;
			ProjectedCrosshair.ScaleGlow = 0;
	}
}	

function C3DPreRender()
{
	Super.C3DPreRender();
}

/*****************************************************************************
  STATE:        AltFiring
  DESCRIPTION:  when player strikes at another player with lance, we activate the charge fx
*****************************************************************************/
state AltFiring
{
	function UpdateCrosshair()
	{
		Global.UpdateCrosshair();

// uncomment this if we want to hide the crosshair during alt fire
//		if( ProjectedCrosshair != None )
//		{
//			ProjectedCrosshair.AmbientGlow = 0;
//			ProjectedCrosshair.ScaleGlow = 0;
//		}
	}

	event C3DPreRender()
	{
		Global.C3DPreRender();
		PositionBladeSparks();	// keep the sparks positioned on the blade
	}

	function Tick(float DeltaTime)
	{
		local int i;

        Global.Tick( DeltaTime );

		for( i = 0; i < NumBladeSparks; ++i )
		{
			if( BladeSpark[i] != None )
				BladeSpark[i].SetPhysics( PHYS_None ); // must update at prerender
		}

		if( bPhaseUp )
		{
			if( Phase > AttackTime / 2 )
				bPhaseUp = false;

			Phase += DeltaTime;
		}
		else
			Phase -= DeltaTime;
	}

	function MeleeStrike( Vector oldPos, Vector newPos )
	{
		local vector HitLocation, HitNormal;
		local Actor A;

		A = Trace(HitLocation, HitNormal, newPos, oldPos, true );

		if( A != self && A != None )
		{
			if( A == Level )
			{
				// hit wall sound
				PlaySound( Shing[Rand(ArrayCount(Shing))], Slot_NONE, 1.0, false, , 0.75 + FRand() * 0.5 );
			}
			else
				Hurt( A, newPos - oldPos );						
		}	
	}

	function Hurt( Actor Victim, Vector force )
	{
		if( VSize( force ) == 0.0 )
			return;

		force /= VSize( force );
		Victim.TakeDamage( 10, Owner, Location, force * 700, 'electricity' );
	}

	function PositionBladeSparks()
	{
		local int i;
		local vector v1, v2;
		local rotator r1, r2;
		local vector startPath, finishPath;
		local vector path;

		C3DGetAttachPtCoords( 'Spark1', v1, r1 );
		C3DGetAttachPtCoords( 'Spark2', v2, r2 );

		MeleeStrike( OldSparkAttach1, v2 );

		OldSparkAttach1 = v2;
		path = v2 - v1;
		path /= VSize( path );

		startPath = ( v2 - v1 ) * 0.02;
		finishPath = ( v1 - v2 ) * 0.02;

		for( i = 0; i < NumBladeSparks; ++i )
		{
			if( BladeSpark[i] != None )
			{
				BladeSpark[i].StartLoc		= v1 + path * phase * (i+1) * 10 + path * ( FRand() * 4 - 2 );
				BladeSpark[i].FinishLoc		= v2 - path * phase * (i+1) * 10 + path * ( FRand() * 4 - 2 ); 			
				BladeSpark[i].StartPath		= startPath + VRand();
				BladeSpark[i].FinishPath	= finishPath + VRand();
				BladeSpark[i].bUpdate		= True;
				BladeSpark[i].Update();
			}
		}	
	}

	function SpawnBladeSparks()
	{
		local int i;
		for( i = 0; i < NumBladeSparks; ++i )
		{
			if( BladeSpark[i] != None )
				BladeSpark[i].Destroy();

			BladeSpark[i] = Spawn( class'DS9_Jem_Lance_Spark', self,, WeaponTipLocation, Rotation );
			BladeSpark[i].FadeSpeed = 1 / AttackTime;
			BladeSpark[i].Amplitude = 3;
			BladeSpark[i].EndSpikeMag = 1;
			BladeSpark[i].SpikeMag = 2;
		}
	}

	function DestroyBladeSparks()
	{
		local int i;
		for( i = 0; i < NumBladeSparks; ++i )
		{
			if( BladeSpark[i] != None )
			{
				BladeSpark[i].Destroy();
				BladeSpark[i] = None;
			}
		}
	}

	function Fire( float Value )
	{
	}

	function AltFire( float Value )
	{
	}

	function BeginState()
	{
		bOldSparkAttach = false;
		Phase = 0;
		bPhaseUp = True;
		Instigator = Level.Player;
		OldSparkAttach1 = WeaponTipLocation;
	}

	event bool PutDown()
	{
    	GoToState( 'Idle' );
		return true;
	}
	event bool HolsterWeapon()
	{
		GoToState( 'Idle' );
		return true;
	}

	function EndState()
	{
		Level.Player.bAltFire = 0;
		DestroyBladeSparks();
		AmbientSound = None;
	}

	begin:

		if( AmmoCount() > 0 )
		{
			SpawnBladeSparks();
			PositionBladeSparks();
			SoundFX();
		}

		Sleep( AttackTime );

		GotoState( 'Idle' );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
