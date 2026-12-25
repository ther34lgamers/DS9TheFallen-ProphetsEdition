/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_FlockGenerator
*
*  Author        Michel de Messieres
*
*  Date          99-09-30
*
*  Portability   Platform dependent (unreal)
*
*  Description   Friendly fish manager
*
*********************************************************************************/

class CTV_FlockGenerator extends Pawn;

/**********************
Special Variables
**********************/

var class<CTV_FlockPawn> MemberType;	// Flock member type to generate

/**********************
Editable Variables
**********************/

var()		int		FlockSize;			// number in flock
var()		float	FlockRadius;		// max distance from center
var()		float	RoamingRadius;		// how far flock will roam from spawn point
var()		float	DriftSpeed;			// how fast flock drifts about		
var()		float   ShutdownRange;			// max distance we can see fish - used for optimization

var(More)	float	ScatterRadius;		// scatters if pawns enter this range
var(More)	bool	bAggressive;		// to attack or not to attack ( Def: False )
var(More)   bool	bFlatRoaming;		// should flock move about mostly in xy plane or 3d
var(More)	bool	bScatter;			// does flock scatter ( Def: True )
var(More)	bool	bFlockLeader;		// does the flock have a leader

var(Zones)	bool	bSwimOk;			// can we be in water
var(Zones)	bool	bFlyOk;				// can we fly
var(Zones)	bool	bWalkOk;			// can we go on land

/**********************
Internal Variables
**********************/

var		Vector	StartLocation;			// where flock was originally spawned
var		int		FlockActive;			// number spawned from max FlockSize
var		Vector  FlockDrift;				// members follow this drift when they get in flock
var		float	WaitScanScatter;
var		vector	Use;
var		int		ScatterHits;
var     vector  SpawnPoint;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	local CTVE_PlayerPawn A;
	local vector hitLocation, hitNormal;

	// lock to the ground so they don't come popping out of the sky
	if( Trace( hitLocation, hitNormal, Location - Vect( 0, 0, 100 ), Location, False ) == Level )
		SetLocation( hitLocation );

	StartLocation = Location;
	Destination = StartLocation;

	FlockDrift = VRand() * DriftSpeed;
}

/*****************************************************************************
  FUNCTION:     FlockVisible
  DESCRIPTION:
  REVISIONS:    99-10-12 Michel  -started-
*****************************************************************************/
function bool FlockVisible()
{
	local vector v;

	return true;	// temp - we don't shut down since auto shut down does it

	if( ! PlayerCanSeeMe() )
		return false;

	v = Level.Player.Location - Location;

	if( v.x > ShutdownRange || v.x < -ShutdownRange )
		return false;

	if( v.y > ShutdownRange || v.y < -ShutdownRange )
		return false;

	if( v.z > ShutdownRange || v.z < -ShutdownRange )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:		Scatter
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function Scatter()
{
	local CTV_FlockPawn FlockMember;
	local Pawn aPawn;

	aPawn = Level.PawnList;
	While ( aPawn != None )
	{
		FlockMember = CTV_FlockPawn( aPawn );
		if ( (FlockMember != None) && (FlockMember.Flock == self) )
		{
			if( !FlockMember.IsInState( 'Scatter' ) )
				FlockMember.GotoState('Scatter');
		}
		aPawn = aPawn.NextPawn;
	}
}

/*****************************************************************************
  STATE:		RespondToPawn
  DESCRIPTION:	Decide if actor is worth running from
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function RespondToPawn( Pawn A )
{
	if( CTV_FlockPawn(A) != None || CTV_FlockGenerator(A) != None )
	{
		// no reaction against other flocking things
	}
	else if( bScatter )
	{
		Enemy = A;
		Scatter();
		Destination = Location;
		GotoState( 'Scattering' );
	}
}

/*****************************************************************************
  STATE:		Scattering
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
state Scattering
{
	event HitWall( vector HitNormal, actor Wall)
	{
		Destination = Location;
		++ ScatterHits;

		if( ScatterHits > 2 )
			GotoState( 'Scattering', 'exit' );
		else
			GotoState( 'Scattering', 'randomDest' ); // start a new dest
	}

	begin:
		ScatterHits = 0;
		AirSpeed = 3000;
		AccelRate = 3000;

	pickDest:
		Destination = Location - Enemy.Location;
		Destination += VRand() * 2000;
		Destination += Enemy.Location;
		Destination.Z = Location.Z;

	run:
		MoveTo( Destination, AirSpeed );

	exit:
		Sleep( 3.0 ); // give flock members a chance to rejoin
		GotoState( 'wandering' );

	randomDest:
		Destination = Location + VRand() * 300;
		Destination.Z = Location.Z;
		Goto( 'run' );
}

/*****************************************************************************
  STATE:		Dormant
  DESCRIPTION:
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
auto state Dormant
{
	ignores Tick, Touch, Bump, ZoneChange;

	begin:
		if( FlockVisible() )
			GotoState( 'Wandering' );

		RemoveFlock();	
		SetPhysics( PHYS_None );
		Destination = Location;
		Velocity = Vect( 0,0,0 );
		bForceStasis = True;

	cycle:
		if( FlockVisible() )
		{
			bForceStasis = false;
			SetPhysics( PHYS_Flying );
			GotoState( 'Wandering' );
		}
		Sleep( FRand() * 0.5 + 0.5 );
		Goto( 'cycle' );
}

/*****************************************************************************
  STATE:		Wandering
  DESCRIPTION:
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
state Wandering
{
	event HitWall( vector HitNormal, actor Wall)
	{
		Destination = Location;
		GotoState( 'wandering' ); // start a new dest
	}

	function Tick( float deltaTime )
	{
		local Pawn A;
		local float EnemyDist;
		local bool bCloseEnemy;

		Global.Tick( deltaTime );

		if( ! bAggressive )
		{
			EnemyDist = VSize( Level.Player.Location - Location );
			if( EnemyDist < ScatterRadius )
				bCloseEnemy = true;
		}
		else
		{
			EnemyDist = VSize( Level.Player.Location - StartLocation );
			if( EnemyDist < RoamingRadius )
				bCloseEnemy = True;
		}

		if( bCloseEnemy )
		{
			Enemy = Level.Player;
			Destination = Location;
			if( bScatter && !bAggressive )
			{
				Scatter();
				GotoState( 'Scattering' );
			}
		}
	
		// check for pawns
		if( bScatter )
		{
			if( WaitScanScatter <= 0 )
			{
				ForEach RadiusActors( class'Pawn', A, ScatterRadius )
					RespondToPawn( A );
				WaitScanScatter = 0.5;
			}
			
			if( WaitScanScatter > 0 )
				WaitScanScatter -= deltaTime;
		}
	}

	function PickDestination()
	{
		if( bFlatRoaming )
			FlockDrift.Z = 0;	// always make tendency towards flat movement

		AccelRate = 1000;	

		if( VSize( Location - StartLocation ) > RoamingRadius )
			Destination = StartLocation + VRand() * RoamingRadius/2; // head for home
		else
		{
			Destination =  FlockDrift; // drift along
			Destination *= FRand() * RoamingRadius / VSize( Destination );
			Destination += Location;
		}

		if( FRand() < 0.5 )
			FlockDrift = VRand() * DriftSpeed;	// start a new direction
	}

	Begin:
		SpawnFlock();
		AirSpeed = DriftSpeed;

	Wander:
		if( bAggressive && Enemy != None && VSize( Enemy.Location - StartLocation ) < RoamingRadius )
		{
			MoveToward( Enemy );
			Sleep( 0.1 );
			if( VSize( Enemy.Location - StartLocation ) > RoamingRadius )
				Enemy = None; // give it up
		}
		else
		{
			PickDestination();
			MoveTo( Destination, DriftSpeed );
		}

		if( FRand() < 0.1 && !FlockVisible() )
			GotoState( 'Dormant' );

		Goto('Wander');
}

/*****************************************************************************
  FUNCTION:		SpawnFlock
  DESCRIPTION:	Create all the flock members
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function SpawnFlock()
{
	local Actor A;
	local vector HitLocation, HitNormal;

	A = Trace( SpawnPoint, HitNormal, Location - Vect(0,0,200), Location, False );

	if( A != Level )
	{
		SpawnPoint = Location;
		SpawnPoint.Z -= CollisionHeight;
	}

	while( FlockSize > 0 )
		SpawnFlockMember();
}

function vector GetSpawnPoint( Vector loc )
{
	return loc;
}

/*****************************************************************************
  FUNCTION:     SpawnFlockMember
  DESCRIPTION:	Add one flock member to school
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function SpawnFlockMember()
{
	local CTV_FlockPawn FlockMember;

//	FlockMember = spawn( MemberType, self,'', GetSpawnPoint( Location + VRand() * FlockRadius ) );

	FlockMember = spawn( MemberType, self,'', SpawnPoint );


	if( FlockMember == None )
	{
//		BroadCastMessage( "Spawn FlockMember returned None." );
		return;
	}

	if( FlockActive == 0 && bFlockLeader )
		FlockMember.bLeader = true;

	if( FlockMember != None )
		EditFlockMember( FlockMember );

	FlockSize--;
	FlockActive++;
}

function EditFlockMember( CTV_FlockPawn FlockMember )
{
	
}

/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:	Remove all the flock members first
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function Destroyed()
{
	RemoveFlock();
	Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     RemoveFlock
  DESCRIPTION:	Remove all the flock members
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function RemoveFlock()
{
	local CTV_FlockPawn FlockMember;
	local Pawn A;

	ForEach  ChildActors( class'Pawn', A  )
	{
		FlockMember = CTV_FlockPawn( A );
		if ( FlockMember != None && FlockMember.Flock == self )
			RemoveFlockMember( FlockMember );
		else if( A != self )
			BroadCastMessage( A );	
	}

	if( FlockActive > 0 )
		BroadCastMessage( "Bad Remove Flock!!!!!!!!!!" );
}

/*****************************************************************************
  FUNCTION:     RemoveFlockMember
  DESCRIPTION:	Remove a specific flock member
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function RemoveFlockMember( CTV_FlockPawn FlockMember )
{
	if( FlockMember.bDeleteMe )
		return; // already gone
	
	if( !FlockMember.bDestroy ) // do we respawn this one
		FlockSize++; // offset the loss recorder by destroy

	if( !FlockMember.bDying )
		FlockMember.Destroy(); // this will call FlockMemberDied
}

/*****************************************************************************
  FUNCTION:     FlockMemberDied
  DESCRIPTION:	Check if flock is gone and destroy if so.
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
function FlockMemberDied()
{
	FlockActive--;
	if( FlockActive <= 0 && FlockSize <= 0 && !bDeleteMe )
		Destroy();
}

/*****************************************************************************
  FUNCTION:     ZoneChange
  DESCRIPTION:	Check to escape bad zones
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
singular function ZoneChange( ZoneInfo NewZone )
{
	if( NewZone.bWaterZone && !bSwimOk )
		SetLocation( StartLocation );

	if( !NewZone.bWaterZone && (!bWalkOk&&!bFlyOk) )
		SetLocation( StartLocation );

	GotoState( 'Wandering' );
}

/*****************************************************************************
  FUNCTION:     DefaultProperties
  DESCRIPTION:	
  REVISIONS:    99-09-30 Michel  -started-
*****************************************************************************/
