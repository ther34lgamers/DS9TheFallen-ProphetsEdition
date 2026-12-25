/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Creature
*
*  Author        Michel de Messieres
*
*  Date          99-10-26
*
*  Portability   Platform dependent (unreal)
*
*  Description   An ambient bird
* 
*********************************************************************************/

class DS9_Creature expands Pawn;

var() float ShutdownRange;	// at this distance stop processing

var	vector	StartLocation;	// where we were spawned
var	rotator StartRotation;	// our original rotation

singular event BaseChange()
{
	// don't do the damage and jumping thing
}

/*****************************************************************************
  STATE:		Shutdown
  DESCRIPTION:	
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Shutdown
{
	ignores 

		EnemyNotVisible,	Touch,			HearNoise,		KilledBy, 
		Trigger,			Untrigger,		zoneChange,		HeadZoneChange, 
		FootZoneChange,		Landed,			Falling,		WarnTarget, 
		Died,				LongFall,		PainTimer,		SpeechTimer,
		HitWall,			BaseChange,		PlayerTimeOut,  Bump,
		EncroachedBy,		EncroachingOn,  ClientMessage,	TeamMessage,
		MayFall,			GainedChild,	Untouch,		AlterDestination,
		LostChild,			Tick,			Timer,			ReceiveLocalizedMessage,
		Attach,				Detach,			KillCredit,		SpecialHandling,	
		UpdateEyeHeight,	EndedRotation,	PostTouch,		SeePlayer,
		TakeDamage;

	begin:
		OriginalPosition(); // try to recover original location

		Velocity = Vect( 0,0,0 );
		bUnlit = true;
		bHidden = true;
		Destination = Location;
		bForceStasis = true;
		bProjTarget = false;
		bAnimLoop = false;
		bBlockPlayers = false;
		bBlockActors = false;
		SetPhysics( PHYS_None );
		AmbientSound = None;

	cycle:
		if( Visible() )
			Goto( 'exit' );
		Sleep( FRand() * 0.5 + 1.0 );
		Goto( 'cycle' );

	exit:
		bHidden = false;
		bBlockPlayers = true;
		bBlockActors = true;
		bUnlit = false;
		bForceStasis = false;
//		bProjTarget = true;
		GotoState( 'Activate' );
}

//--------------------------
function UpdateHeadPosition( optional bool bForceUseBone )
//--------------------------
{
}

/*****************************************************************************
  FUNCTION:		PathClear
  DESCRIPTION:	
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function bool PathClear( vector dest )
{
	local Actor result;
	local Vector hitLocation, hitNormal;
	result = Trace( hitLocation, hitNormal, dest, Location , false, );
	if( result == Level )
		return false;
	return true;
}


/*****************************************************************************
  STATE:		Activate
  DESCRIPTION:	
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Activate
{
	begin:
		BroadCastMessage( "Activate state empty." );
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	StartLocation = Location;
	StartRotation = Rotation;
}

/*****************************************************************************
  FUNCTION:     OriginalPosition
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function OriginalPosition()
{
	if( OriginalPositionVisible() )
		return;

	SetLocation( StartLocation );
	SetRotation( StartRotation );
}

/*****************************************************************************
  FUNCTION:     OriginalPositionVisible
  DESCRIPTION:
  REVISIONS:    99-10-12 Michel  -started-
*****************************************************************************/
function bool OriginalPositionVisible()
{
	local vector v;

	v = Level.Player.Location - StartLocation;

	if( v.x > ShutdownRange || v.x < -ShutdownRange )
		return false;

	if( v.y > ShutdownRange || v.y < -ShutdownRange )
		return false;

	if( v.z > ShutdownRange || v.z < -ShutdownRange )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     Visible
  DESCRIPTION:
  REVISIONS:    99-10-12 Michel  -started-
*****************************************************************************/
function bool Visible()
{
	local vector v;

	v = Level.Player.Location - Location;

	if( v.x > ShutdownRange || v.x < -ShutdownRange )
		return false;

	if( v.y > ShutdownRange || v.y < -ShutdownRange )
		return false;

	if( v.z > ShutdownRange || v.z < -ShutdownRange )
		return false;

	return true;
}

/*********************************************************
 FUNCTION: ElectricJolt
*********************************************************/
function bool ElectricJolt( Vector force, int Damage, Pawn InstigatedBy )
{
	if( Health <= 0 )
		return false;
	AddVelocity( force / mass );
	GotoState( 'Constrained' );
	TakeDamage( Damage, InstigatedBy, Location, Vect(0,0,0), 'electricity' );
	return true;
}

/*********************************************************
 FUNCTION: Constrained
*********************************************************/
state Constrained
{
	function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
	{
		Global.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );
		GotoState( 'Constrained' );
	}

	event Landed( Vector HitNormal )
	{
		GotoState( 'activate' );
	}

	begin:
		SetPhysics( PHYS_Falling );
		Sleep( 0.1 );
}

event EncroachedBy( actor Other )
{
	// don't do da gibbedby() event	
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
