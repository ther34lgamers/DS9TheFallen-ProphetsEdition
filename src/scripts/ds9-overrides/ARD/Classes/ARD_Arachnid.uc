/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_Arachnid
*
*  Author        Michel de Messieres
*
*  Date          99-11-20
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

/*********************************************************************************

Some notes on proper handling and care of ARD_Arachnids.

ARD_Arachnid is used with the following classes:

Pawn
	DS9_Creature
		ARD_Arachnid

Effects
	ARD_ArachnidPath
	ARD_ArachnidNest



ARD_Arachnid
	
	All the options for the arachnid are under the type Behavior.

	Spider Options:
	______________

		Arachnids are most pleasantly encountered when grouped together in nests.
		There are two types, indicated by Behavior.
			BEHAVIOR_Idle	Does nothing until disturbed or its pals are disturbed. Also does nothing to the cpu speed.
			BEHAVIOR_Scout	Crawls around on floors, walls, and pillars. 
						Monopolizes some cpu time while crawling on walls so should not be used excessively.
						Won't be able to stick around a nest if it's up in a corner of the room since it will fall eventually
						Set ScoutRange for range a scout will go from its original spawning point.

		Regardless of behavior, both spider types can have the following options set. All these options default to acceptable values.

		AttackRange - 
			When the player gets this close, the spider gets upset.

		MaxRange
			After getting angry at the player, the spider will chase it until it gets this far from home.
			The spider will then try to return home.
			If the player moves out of sight, the spider will reset to it's starting location.

		WalkSpeed
		RunSpeed
			This is simply how fast spider moves in it's two movement states.

	Spider Observations:
	___________________
	
		If a spider is hurt, it will alarm all it's pals in the area who will also attack.

		Spiders can jump up steps to chase the player. Max jump height is about 2 - 3  feet I think.

	Spider Placement:
	________________

		An ideal nest has most spiders in a dark black hole/holes close to the floor.
		Note: Nests up in the ceiling are fine except spiders can't find their way home easily.
		A few patrol spiders placed outside the front of the nest look like easy targets crawling around on the walls.
			- zap a spider and the whole group comes rushing out.

ARD_ArachnidNest

	This simple class is used to trigger a bunch of spiders.

	Set TriggerRange so that all spiders are inside that range that need to be triggered.

	When you trigger the nest, it will trigger all spiders.

	Example: Player walks into a corridor and sees a lone spider crawling on the celing.
		   Triggers nest and 20 come rushing out of various holes surrounding the player and eat him/her.

ARD_ArachnidPath

	This class can be a bit painful to set up but looks really cool and can be used for lots of effects.

	*************************************************************************************
	Possible Uses:
	*************************************************************************************

	A nest has a pathed spider crawling around on the ceiling making it look more realistic.

	Player goes by a pillar and sees a spider run up it and disappear into a hole in the wall.

	Player triggers a nest which triggers pathed spiders to run along ceiling to points behind the player.
		When they get to the end of the path they go to attack mode so they drop down surrounding the player.

	I think it would be cool to have occasional individual spiders run a quick path by the player when triggered in various
		parts of any spider appropiate place.

	*************************************************************************************
	
	The nodes are laid out in a sequence.

	bTrigger
		This is only relevant on the first node in a path ( Segment = 0 - see below ).

		If bTrigger  = True the first node in a path, the spider waits until triggered, then runs along path, then goes to attack mode.
		
		if bTrigger = False then the spider travels back and forth along path node.

		You can trigger a pathed spider with a nest, or by setting a trigger event on the first node in the path.

		Pathed spiders also get triggered if a friend spider gets hurt nearbye.

	The annoying part:
		Each ArachnidPath has PathID and Segment
		To set up a path with 6 nodes, you would give each one an identical pathid unique from other paths.
		Number the segments in order from 0 up. So 0, 1, 2, 3, 4, 5
		Each path node will look like a spider It should be orientated properly to point to next node.
		The spider will move exactly along this path regardless of world geometry ( if path node is in the air, spider will go to that point )
		This path has a maximum of 8 Nodes.

	Path Options:

		Speed 
			Sets the speed on the current path.
			This can be used to makes spider look more realistic as it moves along path.
			It looks much better if a spider moves quickly over flat surfaces and more slowly on ceilings or wrapping around pillars.

			For example:
				A spider crawls slowly down the wall and then zips across the floor, then at half speed goes over a box.		

		bDestroy
			Set to true to destroy spider if it finishes path uninteruppted.


	Note on how the path node works in the level:
		When the level launches, each path node with Segment = 0 searches for all nodes with matching PathID.
		A spider is spawned at the starting point and all the node information is copies to the spider.
		So when you run the level, you will not see spider nodes with info on.

************************************************************************************************************************************************/

class ARD_Arachnid expands DS9_Creature;

/************************************
** Editable Variables
*************************************/
 
var(Behavior) enum EBehavior
{
	BEHAVIOR_Idle,		// chill out and wait for an enemy
	BEHAVIOR_Scout,		// patrol the zone
	BEHAVIOR_XXX		// follows a scripted path - do not spawn this type, spawn the path nodes which spawn the spider
} Behavior;

var(Behavior)	float		AttackRange;		// spider attacks if enemy within this distance
var(Behavior)	float		MaxRange;			// spider then goes this far to defend nest
var(Behavior)	float		WalkSpeed;			// how fast spider moves when walking
var(Behavior)	float		RunSpeed;			// running speed of spider
var(Behavior)	float		ScoutRange;			// dist scouts go from spawn point while scouting about
var(Behavior)	bool		bTriggered;			// wait for trigger to activate

/************************************
** Internal Variables
*************************************/

var		vector		UseVect;				// utility
var     rotator		UseRot;					// utility
var		rotator		DestRot;				// used to handle rotations
var		bool		bAngry;					// do we want to kill
var		vector      JumpDir;				// when jumping, preserve the vel to climb over steps
var     float		WaitChangeWall;			// wait to change wall
var		bool		bDoneRotating;			// are we all good
var     bool        bDestroy;				// destroy at end of path if not interuppted
var     bool        bWasStomped;

/************************************
** Path Variables
*************************************/

const MaxPathNodes = 8;

struct PathNodeStruct
{
	var vector Pos;
	var rotator Ang;
	var float Speed;
};

struct PathStruct
{
	var PathNodeStruct Node[ 8 ];
	var int NumNodes;
};

var		PathStruct	Path;					// the path we follow
var		int			PathNode;				// what node we are processing
var		bool		bReverse;				// go backwards along path?
var		bool		bPathTrigger;			// do we wait for a trigger to move on paths
var		bool		bSavePathTrigger;		// remember how bPathTrigger was set

/************************************
** Wall Variables
*************************************/

var		vector		wallA, 
					wallB, 
					wallSeed, 
					wallNormal, 
					wallTrace,
					wallTransitionA,
					wallTransitionB;	

/**************************************
Swarm Behavior - where we are latched onto player
***************************************/
var		float		angle;
var     float       height; 
var		bool		bSwarmUp;
var		float		roll;
var		float		minHeight, maxHeight; // depending on water/land set the range of swarming
var     float		heightOffset;
var     bool        bSwarmClockwise;

/************************************
** Sound Data
*************************************/

var sound SquishSnd[3];

#exec AUDIO IMPORT NAME=ARD_Arachnid_Squish1	FILE=sounds\ard_spider_sqsh_1.wav
#exec AUDIO IMPORT NAME=ARD_Arachnid_Squish2	FILE=sounds\ard_spider_sqsh_2.wav
#exec AUDIO IMPORT NAME=ARD_Arachnid_Squish3	FILE=sounds\ard_spider_sqsh_3.wav

var sound BiteSnd[5];

#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite1.wav	NAME=SR3_Eel_Bite1	PACKAGE=ARD GROUP="SR3_Eel"
#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite2.wav	NAME=SR3_Eel_Bite2	PACKAGE=ARD GROUP="SR3_Eel"
#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite3.wav	NAME=SR3_Eel_Bite3	PACKAGE=ARD GROUP="SR3_Eel"
#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite4.wav	NAME=SR3_Eel_Bite4	PACKAGE=ARD GROUP="SR3_Eel"
#exec AUDIO IMPORT FILE=Sounds\SR3_Leech_Bite5.wav	NAME=SR3_Eel_Bite5	PACKAGE=ARD GROUP="SR3_Eel"

/************************************
** Animation Data
*************************************/

#exec MESH C3DIMPORT MESH=ARD_Arachnid C3DFILE=MODELS\ARD_Arachnid.c3d

/******************************************************************************
****************	States		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		Activate
  DESCRIPTION:	Returning from ShutDown
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
auto state Activate
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bTriggered = False;
		bAngry = True;
		GotoState( 'Decision' );
	}

	begin:	
		if( Health <= 0 )
			Destroy();

		if( bTriggered == False )
		{
			bAngry = False;
			SetPhysics( PHYS_None );	
			GotoState( 'Decision' );
		}
}

/*****************************************************************************
  STATE:		Decision
  DESCRIPTION:	choose destiny
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Decision
{
	begin:
		switch( Behavior )
		{
			case BEHAVIOR_Idle:
				GotoState( 'Idle' );
				break;
			case BEHAVIOR_Scout:
				GotoState( 'Patrol' );
				break;
			case BEHAVIOR_XXX:
				GotoState( 'RunPaths' );
				break;
			default:
				BroadCastMessage( "Error: Bad Behavior - ARD_Arachnid" );
				break;
		}
}

/*****************************************************************************
  STATE:		Idle
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Idle
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		bAngry = true;
	}

	begin:	
		if( !bAngry )
			SetPhysics( PHYS_None );		// whee!, this makes idle spiders have tiny actor time

		Sleep( FRand() );				// we don't want anim's to be in sync
		LoopAnim( 'Idle1', , 0.1 );		// see if looping this affects speed significantly

		if( VSize( Location - StartLocation ) > 15 )
			GotoState( 'FindHome' );

	idle:	
		if( ValidEnemy() )
			GotoState( 'Charge' );

		Sleep( 1.0 + FRand() );

		if( !Visible() )
			GotoState( 'Shutdown' );

		Goto( 'idle' );
}

/*****************************************************************************
  STATE:		Patrol
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Patrol
{
	event HitWall( Vector HitNormal, Actor Wall )
	{
		if( VSize( Location - StartLocation ) < ScoutRange )
		{
			DefineWall( HitNormal );
			GotoState( 'Patrol', 'SpiderWalk' ); // let's do some wall crawlin
		}
		else
		{
			if( StartLocation.Z > Location.Z || FRand() < 0.5 )
				GotoState( 'Patrol', 'Jump' );
			else
				Destination = Location + HitNormal * 50 + VRand() * 50; // try to get around wall
		}
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		bAngry = true;
	}

	event Bump( Actor Other )
	{
		Destination = Location - Other.Location;
		Destination *= 50 / VSize( Destination );
		Destination += VRand() * 50;
		Destination += Location;
	}

	event Landed( Vector hitNormal )
	{
		GotoState( 'Patrol', 'idle' );
	}

	begin:
		Sleep( FRand() / 2 );
		SetRotationRate( 30000 );
		SetPhysics( PHYS_Walking );
		GroundSpeed = WalkSpeed;	
		LoopAnim( 'Walk', 2 , 0.1 );
		AccelRate = 300;

		if( ValidEnemy() )
			GotoState( 'Charge' );

		if( VSize( Location - StartLocation ) > ScoutRange )
			GotoState( 'FindHome' );

	fall:
		SetPhysics( PHYS_Falling );
		Sleep( FRand() + 0.1 );
		Goto( 'fall' );

	idle:
		if( ValidEnemy() )
			GotoState( 'Charge' );

		LoopAnim( 'Walk', 2 , 0.1 );
		MoveTo( StartLocation + VRand() * ScoutRange, WalkSpeed );
		bAnimLoop = false;
		Sleep( FRand() + 0.5 );

		if( !Visible() )
			GotoState( 'Shutdown' );

		Goto( 'idle' );

	spiderWalk:
		GotoState( 'SpiderWalk' );

	jump:
		GotoState( 'Jump' );
}

/*****************************************************************************
  STATE:		RunPaths
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state RunPaths
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		if( bPathTrigger )
			bPathTrigger = false; // if dormant, release
		else
			bAngry = true;
	}

	function Tick( float deltaTime )
	{
		if( !bDoneRotating )
			DoRotation( deltaTime );
	}

	function vector NodeLoc()
	{
		local vector v;

		if( PathNode >= Path.NumNodes )
		{
			BroadCastMessage( "ERROR: Bad NodeLoc() pathNode " );
			return v;
		}

		v = Path.Node[ PathNode ].Pos;
		return v;
	}

	function vector NextNodeLoc()
	{
		local vector v;
		local int nextNode;

		if( bReverse )
			nextNode = PathNode - 1;
		else
			nextNode = PathNode + 1;
		
		if( nextNode >= Path.NumNodes )
		{
			BroadCastMessage( "ERROR: Bad NextNodeLoc() " );
			return v;
		}
			
		v = Path.Node[ nextNode ].Pos;
		return v;
	}

	function rotator NodeAng()
	{
		local rotator r;
		local vector X, Y, Z;
	
		if( bReverse )
		{
			if( PathNode - 1 >= 0 )	// we have to flip while going backwards
			{
				r = Path.Node[ PathNode-1 ].Ang;
				GetAxes( r, X, Y, Z );
				X *= -1;
				Y *= -1;
				r = OrthoRotation( X, Y, Z );
			}
		}
		else
			r = Path.Node[ PathNode ].Ang;
		
		return r;
	}

	function float NodeSpeed()
	{
		if( bReverse && PathNode - 1 >= 0 )
			return( Path.Node[ PathNode-1 ].Speed );
		else
			return( Path.Node[ PathNode ].Speed );
	}

	function MoveOnPath( bool lock )
	{
		bDoneRotating = false;
		AirSpeed = NodeSpeed();
		if( lock )
			SetLocation( NodeLoc() ); // begin at beginning of path
		// SetRotation( NodeAng() ); // get rotation perfect
		DestRot = NodeAng();
		Velocity = NextNodeLoc() - NodeLoc();
		Velocity *= GroundSpeed / VSize( Velocity );
		Destination = NextNodeLoc();
		Acceleration = Vect( 0,0,0 );
	}

	function ContinueOnPath()
	{
		Destination = NextNodeLoc();
		Velocity = Destination - Location;
		Velocity *= GroundSpeed / VSize( Velocity );
	}

	function bool AtEndOfPath()
	{	
		if( PathNode == 0 )
			return true;
		if( PathNode == Path.NumNodes - 1 )
			return true;
		return false;
	}

	begin:
		if( ValidEnemy() )
			GotoState( 'Charge' );

		if( VSize( Location - StartLocation ) > 50 )
			GotoState( 'FindHome' );
	
		SetCollisionSize( 0, 0 );

		bReverse = false;
		PathNode = 0;
		SetPhysics( PHYS_Newtonian );
		bRotateToDesired = False;
		AirSpeed = 150;
		AccelRate = 200;
		Acceleration = Vect( 0,0,0 );
		SetRotationRate( 100000 );
		bAnimLoop = false; // make sure we aren't animating anything while dormant

	dormant:
		if( bPathTrigger )
		{
			Sleep( 0.2 );
			Goto( 'dormant' );
		}

	move:	
		MoveOnPath( true );
		LoopAnim( 'Run', AirSpeed / 50, 0.1 );

	doPath:
		MoveTo2( Destination, GroundSpeed );
		
		if( VSize( Level.Player.Location - Location ) < AttackRange )
		{
			SetCollisionSize( 4, 1 );
			GotoState( 'Charge' ); // get em'
		}

		if( VSize( Destination - Location ) > 10 )
		{
			ContinueOnPath();
			Goto( 'doPath' );
		}

		if( bReverse )
			--PathNode;
		else
			++PathNode;

		if( AtEndOfPath() )
		{
			if( bDestroy )
				Destroy();
			else if( bAngry )
			{
				SetCollisionSize( 4, 1 );
				GotoState( 'Charge' );
			}

			bReverse = !bReverse;
		}

		MoveOnPath( true );
		LoopAnim( 'Run', AirSpeed / 50, 0.1 );

		Goto( 'doPath' );
}


/*****************************************************************************
  STATE:		FindHome
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state FindHome
{
	function Tick( float deltaTime )
	{
		CheckStomp();
	}

	function bool Cheat()
	{
		if( VSize( Level.Player.Location - Location ) > 800 )
			return true;
		return false;
	}

	function Reset()
	{
		bPathTrigger = bSavePathTrigger;
		bAngry = false;
		SetLocation( StartLocation );
	}

	event HitWall( vector HitNormal, actor Wall )
	{
		if( FRand() < 0.5 )
			GotoState( 'FindHome', 'Jump' );
		else
			Destination = Location + HitNormal * 50 + VRand() * 50;
	}

	event Landed( Vector HitNormal )
	{
		GotoState( 'FindHome', 'beginSearch' );
	}

	begin:
		AccelRate = 300;

		if( ValidEnemy() )
			GotoState( 'Charge' );

	fall:
		SetPhysics( Phys_Falling );
		Sleep( 1.0 );
		Goto('fall' );

	beginSearch:
		GroundSpeed = RunSpeed;
		SetPhysics( PHYS_Walking );
		LoopAnim( 'Run', 4, 0.1 );

	search:
		if( Cheat() ) // if player can't really see us let's teleport
		{
			Reset();
			GotoState( 'Activate' );
		}

		MoveTo( StartLocation, RunSpeed );

		if( VSize( StartLocation - Location ) < 50 )
			GotoState( 'Decision' );

		if( AtLedge() )
			GotoState( 'Jump' );

	confused:
		if( Cheat() ) // situation may have improved
		{
			Reset();
			GotoState( 'Activate' );
		}

		MoveTo( StartLocation + VRand() * 300, RunSpeed );
		Sleep( 1.0 );

		Goto( 'begin' ); // start over, player may be around

	jump:
		GotoState( 'Jump' );
}


/*****************************************************************************
  STATE:	    Swarm
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
State Swarm
{
	ignores Falling, ZoneChange, Touch, Bump;

	function Tick( float deltaTime )
	{
		local float deltaAngle;
		local float radius;
		local vector NewLoc;
		local rotator NewRot;
		local vector OldPos;
		local float deltaHeight;


		OldPos = Location;
		deltaAngle	= 3.5 * deltaTime;
		deltaHeight = 60 * deltaTime;

		// sinusoidal helix controls motion of leech
		radius = 5 + 7 * Sin( 6.28 * ( height + heightOffset ) / Level.Player.CollisionHeight );

		if( !bSwarmClockwise )
		{
			angle += deltaAngle;
			if( angle > 6.28 )
				angle -= 6.28;
		}
		else
		{
			angle -= deltaAngle;
			if( angle < 0 )
				angle += 6.28;
		}

		NewLoc.X = Sin( angle ) * radius;
		NewLoc.Y = Cos( angle ) * radius;
		NewLoc.Z = height;
		SetLocation( NewLoc + Level.Player.Location );

		UseVect = Location - Level.Player.Location;
		UseVect.Z = 0;

		SetAxes( Location - OldPos, UseVect );

	//	DoRotation( deltaTime );

		if( bSwarmUp )
		{
			height += deltaHeight;
			if( height > maxHeight )
				bSwarmUp = false;
		}
		else
		{
			height -= deltaHeight;
			if( height < minHeight )
				bSwarmUp = true;
		}
	}

	function SwarmBegin()
	{
		SetCollisionSize( 0, 0 );
	}

	function SwarmEnd()
	{
		SetCollisionSize( 4, 1 );
	}

	begin:					
		SetPhysics( PHYS_None );

		SwarmBegin();

		bBlockActors=false;

		FinishAnim();
	
		maxHeight = Level.Player.CollisionHeight / 4;
		minHeight = -Level.Player.CollisionHeight;		

		angle = FRand() * 6.28;
		height = Location.Z - Level.Player.Location.Z;
		bSwarmUp=true;

		LoopAnim('run' , 2, 0.1 );

	swarm:
		Sleep( 0.001 );

		if( FRand() < 0.01 )
		{
			HurtEnemy();
		}

		UseVect = Level.Player.Velocity;
		UseVect.Z = 0;

		if( VSize( UseVect ) > 3 || Level.Player.Health <= 0 )
			Goto( 'exit' );
		Goto( 'swarm' );

	exit:
		SwarmEnd();
		GotoState( 'Scuttle' );
}

/*****************************************************************************
  STATE:	    SetAxes
  DESCRIPTION:	
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
function SetAxes( Vector Y, Vector Z )
{
//	local vector X;
//	X = Y Cross Z;	
//	DestRot = OrthoRotation( X, Y, Z );

	local rotator DestRot;

	DestRot = Rotator( Y );

	if( !bSwarmClockwise )
		DestRot.Roll += 65535 / 4;
	else
		DestRot.Roll -= 65535 / 4;

	if( DestRot.Roll < 0 )
		DestRot.Roll += 65535;
	if( DestRot.Roll > 65535 )
		DestRot.Roll -= 65535;

	SetRotation( DestRot );
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
state Corpse
{
	ignores takeDamage, zoneChange, bump, touch, hitwall;
	
	function StopMovement()
	{
		local rotator r;
		r = Rotation;
		r.Roll = 0;
		r.Pitch = 0;
		SetRotation( r );
		Velocity = Vect( 0,0,0 );
		Acceleration = Vect( 0,0,0 );
	}

	function SquishMesh()
	{
		AxisScale.Z = 0.1;
		AxisScale.X = 0.5 + FRand() * 0.5;
		AxisScale.Y = 0.5 + FRand() * 0.5;	
	}

	begin:
		if( bWasStomped )
		{
			PlaySound( SquishSnd[Rand( ArrayCount( SquishSnd ) )]   );
			PlayAnim( 'Squashed', 1.0 );
		}
		else
			PlayAnim( 'Death1', 1.0 );

		SetPhysics( PHYS_Falling );
		SetCollision( false, false, false );
		SetLocation( Location - Vect(0,0,1) * CollisionHeight ); 
		SetCollisionSize( 0,0 );
		StopMovement();

	acidPool:
		SpawnDecal( Location, Rotator( Vect( 0,0,1) ), Texture'ARD_ArachnidAcid', 1 ); // New Decal Code

	//	Spawn( class'ARD_ArachnidAcid', Self,, Location, Rotator( Vect( 0,0,1) )  );

	wait:
		Sleep( 6.0 );
		if( VSize( Location - Level.Player.Location ) > 400 )
			Destroy();
		Goto( 'wait' );
}

/*****************************************************************************
  STATE:		Pain
  DESCRIPTION:	
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state Pain
{
	event Landed( Vector HitNormal )
	{
		GotoState( 'Pain', 'exit' );
	}

	begin:
		SetPhysics( Phys_Falling );
		PlayAnim( 'Hit', , 0.1 );
		FinishAnim();
		Sleep( 5.0 ); // falling until we hit ground

	exit:
		GotoState( 'Decision' );
}

/*****************************************************************************
  STATE:		Pounce
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state Pounce
{			
	event HitWall( Vector HitNormal, Actor Wall )
	{
		Destination = Location + HitNormal * 25;
	}

	event Landed( Vector HitNormal )
	{
		GotoState( 'Pounce', 'charge' );
	}

	function Tick( float deltaTime )
	{
		local vector diff;
		diff = Level.Player.Location - Location;

		if( diff.X > -15 && diff.X < 15 )
		if( diff.Y > -15 && diff.Y < 15 )
		if( diff.Z > -Level.Player.CollisionHeight - 10 && diff.Z < Level.Player.CollisionHeight + 10 )
		{
			HurtEnemy();
			if( Velocity.Z > 0 )
				Velocity.Z = 0;
			Velocity.X = 0;
			Velocity.Y = 0;
			Acceleration = Vect( 0,0,0 );
			Destination = Location;
			SetPhysics( PHYS_Falling );
			// BroadCastMessage( "Touched on Pounce" );

			GotoState( 'Swarm' );
		}
	}

	begin:
		AirSpeed = 330;
		GroundSpeed = 330;
		SetPhysics( PHYS_Falling );
		Velocity = Level.Player.Location - Location;
		DesiredRotation = Rotator( Level.Player.Location - Location );
		SetRotation( DesiredRotation );
		Velocity *= 330 / VSize( Velocity );
		Velocity.Z = 200;
		Acceleration = Vect( 0,0,-600 );
		PlayAnim( 'Attack', 2, 0.1 );
		FinishAnim();



	charge:
		GotoState( 'Charge' );

	exit:
		GotoState( 'Decision' );
}

/*****************************************************************************
  STATE:		Jump
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state Jump
{			
	event Landed( Vector HitNormal )
	{
		GotoState( 'Jump', 'exit' );
	}

	function Tick( float deltaTime )
	{
		if( BiteRange() )
		{
			HurtEnemy();
			if( Velocity.Z > 0 )
				Velocity.Z = 0;
			Velocity.X = 0;
			Velocity.Y = 0;
			Acceleration = Vect( 0,0,0 );
			Destination = Location;
			SetPhysics( PHYS_Falling );
			GotoState( 'Jump', 'exit' );
		}

		Velocity.X = JumpDir.X; // maintain the velocity so we can slide over edges as we jump
		Velocity.Y = JumpDir.Y;
	}

	begin:
//		BroadCastMessage( "State: Jump" );

		AirSpeed = 330;
		GroundSpeed = 330;

		PlayAnim( 'Hit', 1, 0.1 );
		FinishAnim();

		SetPhysics( PHYS_Falling );

		if( bAngry )
		{
			Velocity = Level.Player.Location - Location;
			Velocity *= 250 / VSize( Velocity );

			if( Level.Player.Location.Z < Location.Z )
				Velocity.Z = 90;
			else
				Velocity.Z = 180;
		}
		else
		{
			Velocity = Vector( Rotation );
			Velocity *= 50 / VSize( Velocity );
			Velocity.Z = 200;
		}

		JumpDir = Velocity;
		JumpDir.Z = 0;

		Acceleration = Vect( 0,0,-600 );
		PlayAnim( 'Attack', 1, 0.1 );
		FinishAnim();
		Sleep( 20.0 );

	exit:
		GotoState( 'Decision' );
}

function CheckStomp()
{
	local vector v;
	local float footZ;
	v = Location - Level.Player.Location;
	v.Z = 0;

	if( VSize( Level.Player.Velocity ) < 0.01 )
		return; // have to move to stomp

	if( VSize( v ) <= Level.Player.CollisionRadius )
	{
		footZ = Level.Player.Location.Z - Level.Player.CollisionHeight;
		if( Location.Z > footZ - 10 )
		if( Location.Z < footZ + 20 )
		{
			// stomp this little guy
			// don't do 'stomped' type since we ingore that when they crawl over each other
			TakeDamage( 1000, Level.Player, Location, Vect(0,0,0), 'crushed' );
			bWasStomped = True;
		}
	}
}

/*****************************************************************************
  STATE:		Charge
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state Charge
{			
	event HitWall( Vector HitNormal, Actor Wall )
	{
		if( FRand() < 0.5 )
			GotoState( 'Charge', 'Jump' );
		else
		{
			Destination = Location;
			GotoState( 'Charge', 'hitWall' );
		}
	}

	event Touch( Actor Other )
	{
		if( Level.Player == Other )
			GotoState( 'Charge', 'attack' );
	}

	event Bump( Actor Other )
	{
		if( Level.Player == Other )
			GotoState( 'Charge', 'attack' );
	}

	event Tick( float deltaTime )
	{
		CheckStomp();

		if( FRand() < 0.01 )
		if( PounceRange() )
		{
			Destination = Location;
			GotoState( 'Charge', 'Pounce' );
		}
	}

	event Landed( Vector HitNormal )
	{
		GotoState( 'charge', 'doneFalling' );
	}

	begin:
		SetPhysics( PHYS_Falling );
		bRotateToDesired = True;
		AccelRate = 300;

	fall:
		Sleep( 2.0 );
		Goto( 'Fall' );

	doneFalling:
		SetPhysics( PHYS_Walking );
		LoopAnim( 'Run', 4, 0.1 );
		SetRotationRate( 100000 );
		GroundSpeed = RunSpeed;

	charge:
		SetPhysics( PHYS_Walking );

		if( !ValidEnemy() )
			GotoState( 'Decision' );

		if( VSize( Level.Player.Location - Location ) > 100 )
			MoveTo( Level.Player.Location + VRand() * 100 );
		else
			MoveToward( Level.Player, RunSpeed );

		if( BiteRange() )
			GotoState( 'attack' );

		if( NeedJump() )
			GotoState( 'Jump' );
		
		Goto( 'charge' );

	pounce:
		GotoState( 'Pounce' );

	attack:
		// BroadCastMessage( "To Attack" );
		GotoState( 'Attack' );

	jump:
		GotoState( 'Jump' );

	hitWall:
		Destination = Location + VRand() * 100;
		MoveTo( Destination, RunSpeed );
		Goto( 'charge' );
}

/*****************************************************************************
  STATE:		Attack
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state Attack
{		
	begin:
		SetPhysics( PHYS_Falling );
		Velocity = Vect( 0,0,0 );
		Acceleration = Vect( 0,0,0 );
		SetRotationRate( 120000 ); // quick rotate to ensure facing
		PlayAnim( 'Attack', 1.5, 0.1 );
		Sleep( 0.2 );
		HurtEnemy();
		FinishAnim();
		Sleep( 0.1 );

		if( !ValidEnemy() )
			GotoState( 'Decision' );
		else if( PlayerDist() < Level.Player.CollisionRadius + 10 )
			GotoState( 'Swarm' );
		else
			GotoState( 'Scuttle' );
}

function float PlayerDist()
{
		local vector v;
		v = Location - Level.Player.Location;

		if( Abs( v.z ) > Level.Player.CollisionHeight + 10 )
			return 1000;
		else
		{
			v.z = 0;
			return VSize( v );
		}
}

/*****************************************************************************
  STATE:		SpiderWalk
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state SpiderWalk
{	
	function Tick( float deltaTime )
	{
		if( !OnWall() )
		{
			if( FindWall() && WaitChangeWall <= 0 )
				GotoState( 'SpiderWalk', 'changeWall' );
			else	
				GotoState( 'SpiderWalk', 'exit' );
		}

		WaitChangeWall -= deltaTime;
	}

	event HitWall( Vector HitNormal, Actor Wall )
	{
		if( HitNormal.Z > 0.8 ) // yeah a floor
			GotoState( 'SpiderWalk', 'Patrol' );
		
		DefineWall( HitNormal );
	}

	begin:
		AirSpeed = WalkSpeed;
		SetPhysics( PHYS_Newtonian );
		LoopAnim( 'Walk' , 2, 0.1 );
		bRotateToDesired = True;
		SetRotationRate( 80000 );

	walk:
		RandomWallDestination( ScoutRange );
		RotateToWall();	
		Velocity = Vect( 0,0,0 );
		MoveTo2( Destination, WalkSpeed );
		if( ValidEnemy() )
			GotoState( 'Decision' ); // we will fall -> patrol -> charge -> attack
		if( VSize( Location - StartLocation ) > ScoutRange )
			GotoState( 'Decision' ); // fall, run back home
		Sleep( FRand() + 0.5 );
		Goto( 'walk' );

	patrol:
		GotoState( 'Patrol' );

	changeWall:
		GotoState( 'ChangeWall' );

	exit:
		GotoState( 'Decision' );
}

/*****************************************************************************
  STATE:		ChangeWall
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state ChangeWall
{
	begin:
		WaitChangeWall=1.0;
		SetLocation( WallTransitionB );
		RotateToWall();
		GotoState( 'SpiderWalk' );
}

/*****************************************************************************
  STATE:		Scuttle
  DESCRIPTION:
  REVISIONS:    99-11-08 Michel  -started-
*****************************************************************************/
state Scuttle
{		
	event Bump( Actor Other )
	{
		Destination = Location - Other.Location;
		Destination *= 2;
		Destination += Location;
		Destination.Z = Location.Z;
	}

	event Touch( Actor Other )
	{
		if( Other == Level.Player )
		{
			Destination = Location - Level.Player.Location;
			Destination *= 50 / VSize( Destination );
			Destination += Location;
		}
	}

	event HitWall( Vector HitNormal, Actor Wall )
	{
		Destination = Location + HitNormal * 25;
	}

	function Tick( float deltaTime )
	{
		CheckStomp();
	}
	
	begin:
		SetPhysics( PHYS_Walking );
		SetRotationRate( 40000 );
		LoopAnim( 'Run', 2, 0.1 );
		GroundSpeed = RunSpeed;

	scuttle:
		MoveTo( Level.Player.Location + VRand() * 50, RunSpeed );
		if( FRand() < 0.4 )
			GotoState( 'charge' );
		Goto( 'scuttle' );
}

/******************************************************************************
****************	Events		***********************************************
*******************************************************************************/

/*****************************************************************************
  EVENT:		ZoneChange
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
event ZoneChange( ZoneInfo NewZone )
{
	if( Region.Zone.bWaterZone )
		GotoState( 'Corpse' );
}

/*****************************************************************************
  EVENT:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	if( damageType == 'stomped' || Health <=0 || instigatedBy == Self )
		return;

	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );

	SendSignal( 1000 ); // the swarm is not pleased

	if( Health <= 0 )
		GotoState( 'Corpse' );
	else
		GotoState( 'Pain' );
}

/******************************************************************************
****************	Sounds		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		PlayBiteSound
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
function PlayBiteSound()
{
	local float pitch, volume, ran;
	local sound theSound;

	pitch = 1.0;
	volume = 1.0;

	theSound = BiteSnd[Rand(ArrayCount(BiteSnd))];

	theSound = BiteSnd[0];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false,  ,pitch );
}

/******************************************************************************
****************	Tools		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		SendSignal
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function SendSignal( float dist )
{
	local ARD_Arachnid scanBug;

	ForEach RadiusActors( class'ARD_Arachnid', scanBug, dist )
	{
		if( !scanBug.IsInState( 'Corpse' ) )
		{
			if( scanBug.bPathTrigger )
				scanBug.bPathTrigger = false; // if dormant, release
			else
				scanBug.bAngry = True;
		}
	}	
}

/*****************************************************************************
  FUNCTION:		AtLedge
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function bool AtLedge()
{
	local vector X, Y, Z;
	local vector endTrace;

	GetAxes( Rotation, X, Y, Z );
	
	endTrace = Location + X * 5 - Z * ( CollisionHeight + 5 );

	if( OpenPath( Location, endTrace ) )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:		PounceRange
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function bool PounceRange()
{
	local float dist;
	dist = VSize( Level.Player.Location - Location );
	if( dist < 200 && dist > 50 )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:		NeedJump
  DESCRIPTION:
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function bool NeedJump()
{
	local vector path;

	path = Vector( Rotation );
	path *= 100 / VSize( path );
	path += Location;

	if( AtLedge() )
		return true;

	if( OpenPath( Location, Path ) )
		return false;	// we should run some more

	if( Location.Z - CollisionHeight > Level.Player.Location.Z - Level.Player.CollisionHeight + MaxStepHeight )
		return true;

	if( Location.Z - CollisionHeight < Level.Player.Location.Z - Level.Player.CollisionHeight - MaxStepHeight )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:		ValidEnemy
  DESCRIPTION:	Is Enemy still a good target
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool ValidEnemy()
{
	if( Level.Player.Region.Zone.bWaterZone )	// don't chase enemy if in water
		return false;

	if( Level.Player.Health <= 0 )
		return false;

	if( bAngry )
	{
		if( VSize( Level.Player.Location - StartLocation ) < MaxRange )	// if within range go after enemy
			return true;
		else
			bAngry = false;
	}

	if( VSize( Level.Player.Location - Location ) < AttackRange )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:		HurtEnemy
  DESCRIPTION:	Cause damage
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function HurtEnemy()
{
	local vector xyDiff;

	xyDiff = Level.Player.Location - Location;
	xyDiff.Z = 0;

	if( VSize( xyDiff ) > CollisionRadius + Level.Player.CollisionRadius + 5 )
		return;

	Level.Player.TakeDamage( Rand( 2 ) + 2, self, Location, Vect(0,0,0), 'bitten' );
	PlayBiteSound();
}

/*****************************************************************************
  FUNCTION:     OpenPath
  DESCRIPTION:	do we have line of sight from src to end
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool OpenPath( Vector start, Vector finish )
{
	local vector	HitNormal, HitLocation;
	local actor		Result;

	result = Trace( hitLocation, hitNormal, finish, start , false, );
	
	if( result == Level )
		return false;
	return true;
}

/*****************************************************************************
  FUNCTION:     OnWall
  DESCRIPTION:	do we have our feet on wall
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool OnWall()
{
	local vector	HitNormal, HitLocation;
	local actor		Result;

	wallTrace = Location - wallNormal * (collisionHeight + 2 );

	result = Trace( hitLocation, hitNormal, wallTrace, Location , false, );
	
	if( result == Level )
	{
		if( hitNormal != wallNormal )
			DefineWall( hitNormal );
		return true;
	}
	return false;
}

/*****************************************************************************
  FUNCTION:     RandomWallDestination
  DESCRIPTION:	find a spot on the wall
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function RandomWallDestination( float range )
{
	local float factA, factB;	// input for the planar equation

	factA = FRand() * range;
	factB = range - factA;

	if( FRand() < 0.5 )
		factA *= -1;
	if( FRand() < 0.5 )
		factB *= -1;

	// the equation of the plane
	Destination = Location + wallA * factA + wallB * factB;
}

/*****************************************************************************
  FUNCTION:     FindWall
  DESCRIPTION:	locate a wall to cling to - preferably not the one we currently have
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool FindWall()
{
	local float		castSize;
	local int		n;
	local vector	HitNormal, HitLocation;
	local actor		Result;
	local vector    endTrace;
	local vector    help;

	castSize = CollisionHeight;

	for( n = 0; n < 30; ++ n )
	{
		endTrace = wallTrace + VRand() * castSize;
	
		result = Trace( hitLocation, hitNormal, endTrace, wallTrace , false, );
	
		if( result == Level )	// we found a  wall
		{
			// try to cast this wall directly from the seedPoint
			endTrace = wallTrace - hitNormal * 8;
			result = Trace( hitLocation, hitNormal, endTrace, wallTrace , false, );
			
			if( result == Level )
			{
				wallTransitionB = HitLocation + HitNormal * CollisionHeight;
				wallTransitionA = Location;
				DefineWall( HitNormal );
				return true;
			}			
		}
	}
	return false;
}

/*****************************************************************************
  FUNCTION:     DefineWall
  DESCRIPTION:	create a planar equation for spider from the wall normal
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function DefineWall( Vector hitNormal )
{
	GetAxes( Rotator( hitNormal ), WallNormal, wallA, wallB );
	wallSeed = Location;
}

/*****************************************************************************
  FUNCTION:     RotateToWall
  DESCRIPTION:	set desiredRotation to the wall, destination tells us direction
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function RotateToWall()
{
	local vector X, Y, Z;

	if( Destination == Location )
		return;	// can't normalize a null vector

	X = Normal( Destination - Location );
	Z = wallNormal;
	Y = Normal( Z Cross X );

	DesiredRotation = OrthoRotation( X, Y, Z );

	SetRotation( DesiredRotation );
}

/*****************************************************************************
  FUNCTION:	    BiteRange
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function bool BiteRange()
{
	local vector diff;

	diff = Level.Player.Location - Location;

	if( diff.X > -15 && diff.X < 15 )
	if( diff.Y > -15 && diff.Y < 15 )
	if( diff.Z > -Level.Player.CollisionHeight && diff.Z < Level.Player.CollisionHeight )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:	    SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function SetRotationRate( float rate )
{
	RotationRate.Yaw	= rate; 
	RotationRate.Pitch	= rate;
	RotationRate.Roll	= rate;
}

/*****************************************************************************
  FUNCTION:		InterpolateAngle
  DESCRIPTION:	
  REVISIONS:    99-11-17 Michel  -started-
*****************************************************************************/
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

/*****************************************************************************
  FUNCTION:		DoRotation
  DESCRIPTION:	
  REVISIONS:    99-11-17 Michel  -started-
*****************************************************************************/
function DoRotation( float deltaTime )
{
	local rotator NewRot;

	NewRot = Rotation;

	NewRot.Yaw =	InterpolateAngle( Rotation.Yaw,		DestRot.Yaw,	RotationRate.Yaw * deltaTime );
	NewRot.Pitch =	InterpolateAngle( Rotation.Pitch,	DestRot.Pitch,	RotationRate.Pitch * deltaTime );
	NewRot.Roll =	InterpolateAngle( Rotation.Roll,	DestRot.Roll,	RotationRate.Roll * deltaTime );

	if( NewRot == DestRot )
		bDoneRotating = true;

	DesiredRotation = NewRot;
	SetRotation( NewRot );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/

// DS9-on-469e: see ARD_ArachnidPath (the Path struct is too large to be written through a context expression on 469e)
function SetPathNode( int Segment, vector Pos, rotator Ang, float NodeSpeed )
{
	Path.Node[ Segment ].Pos = Pos;
	Path.Node[ Segment ].Ang = Ang;
	Path.Node[ Segment ].Speed = NodeSpeed;
	if( Path.NumNodes <= Segment )
		Path.NumNodes = Segment + 1;
}
