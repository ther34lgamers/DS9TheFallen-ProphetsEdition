/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JER_Vulture
*
*  Author        Michel de Messieres
*
*  Date          99-11-11
*
*  Portability   Platform dependent (unreal)
*
*  Description   Vulture that eats prairie dogs, soars, or perches
*
*********************************************************************************/
 
class JER_Vulture expands DS9_Creature; 

/************************************
** Editable Variables
*************************************/

var(JER_Vulture) const enum EBehavior
{
	BEHAVIOR_Soar,
	BEHAVIOR_Perch,
	BEHAVIOR_Hunt
} Behavior;

var(JER_Vulture)	float	SoarRadius;			// only effective on vultures with BEHAVIOR_Soaring
var(JER_Vulture)	float	HuntRadius;			// max distance vulture will go to get prairie dogs
var(JER_Vulture)    float   DiveHeight;			// 500-1500 - what height do we like to dive from on dogs, leave at negative to default to nest height,
/************************************
** Internal Variables
*************************************/

var	bool	bHasPrey;						// does this vulture have prey
var float	SoarAngle;						// used to maintain a circualar soaring
var bool	bSoarClockWIse;					// do we soar clockwise
var float   AdjustSoarRadius;				// cycle in or out
var float	AdjustSoarHeight;				// rising or falling thermal
var	bool	bRisingThermal;					// is the thermal we are soaring on rising or falling
var float   BloodDrip;						// how much blood is dripping as we eat
var float   LastDiveDist;					// tracks whether we passed target
var	vector	StartDive;						// where we want to start our dive
var vector	StartApproach;					// where we start approach
var rotator	DestRot;						// the desired rotation for DoRotation()
var float	ApproachDist;					// dist from StartApproach to StartDive
var float	DiveFactor;						// controls parabola of dive
var	JER_PrairieDog prey;					// the dog we want to eat

/************************************
** Sound Data
*************************************/

var sound Shriek[3];

#exec AUDIO IMPORT FILE=Sounds\JER_Vulture_1.wav	NAME=JER_Vulture_Shriek1	GROUP="JER_Vulture"
#exec AUDIO IMPORT FILE=Sounds\JER_Vulture_2.wav	NAME=JER_Vulture_Shriek2	GROUP="JER_Vulture"
#exec AUDIO IMPORT FILE=Sounds\JER_Vulture_3.wav	NAME=JER_Vulture_Shriek3	GROUP="JER_Vulture"

var sound Pain[3];

#exec AUDIO IMPORT FILE=Sounds\JER_Vulture_1.wav	NAME=JER_Vulture_Pain1	GROUP="JER_Vulture"
#exec AUDIO IMPORT FILE=Sounds\JER_Vulture_2.wav	NAME=JER_Vulture_Pain2	GROUP="JER_Vulture"
#exec AUDIO IMPORT FILE=Sounds\JER_Vulture_3.wav	NAME=JER_Vulture_Pain3	GROUP="JER_Vulture"

/************************************
** Animation Data
*************************************/

#exec MESH C3DIMPORT MESH=JER_Vulture C3DFILE=MODELS\JER_Vulture.c3d

/******************************************************************************
****************	States		***********************************************
*******************************************************************************/

/*****************************************************************************
  STATE:		Activate
  DESCRIPTION:
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
auto state Activate
{
	begin:
//		BroadCastMessage( "State: Activate" );

		OriginalPosition();

		switch( Behavior )
		{
			case BEHAVIOR_Perch:
				GotoState( 'Perching' );
				break;
			case BEHAVIOR_Soar:
				GotoState( 'Soaring' );
				break;
			case BEHAVIOR_Hunt:
				GotoState( 'Hunting' );
				break;
			default:
				BroadCastMessage( "Error: JER_Vulture - Bad Behavior in Activate()" );
				break;
		}
}

/*****************************************************************************
  STATE:		Perching
  DESCRIPTION:
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state Perching
{
	event Landed( vector HitNormal )
	{
		GotoState( 'Perching', 'perch' );
	}

	event Bump( Actor Other )
	{
		GotoState( 'Perching', 'hurt' );
	}

	begin:
//		BroadCastMessage( "State: Perching" );
		LoopAnim( 'Perch', , 0.1 );

	fall:
		SetPhysics( PHYS_Falling );
		Sleep( 1.0 );
		Goto( 'fall' );

	perch:
		Sleep( FRand() * 10.0 + 10.0 );
//		BroadCastMessage( "Shrieked" );
		PlayAnim( 'Shriek',,0.1 );
		Sleep( 0.5 );
		PlayShriekSound();
		FinishAnim();
		LoopAnim( 'Perch',,0.1 );
		if( !Visible() )
			GotoState( 'Shutdown' );
		Goto( 'perch' );

	hurt:
		GotoState( 'hurt' );
}

/*****************************************************************************
  STATE:		Hurt
  DESCRIPTION:  Handles all cases of vulture getting hurt
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state Hurt
{
	begin:
		SetPhysics( PHYS_Newtonian );
		AirSpeed = 500;
		AccelRate = 500;
		bRotateToDesired = True;
		PlayAnim( 'Recoil',,0.1 );
		FinishAnim();
		LoopAnim( 'Fly', , 0.1 );

	flapAround:
		Destination = Location + VRand() * 100;
		MoveTo( Destination, AirSpeed );
		Destination = Location + VRand() * 100;
		MoveTo( Destination, AirSpeed );

	recover:
		switch( Behavior )
		{
			case BEHAVIOR_Perch:
				GotoState( 'GoToNest' );	// return to perch site
				break;
			case BEHAVIOR_Soar:
				GotoState( 'Soaring' );		// start soaring again
				break;
			case BEHAVIOR_Hunt:
				GotoState( 'GoToNest' );	// return to nest
				break;
			default:
				BroadCastMessage( "Error: JER_Vulture - Bad Behavior in Hurt()" );
				break;
		}
}

/*****************************************************************************
  STATE:		Soaring
  DESCRIPTION:
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state Soaring
{
	function Tick( float DeltaTime )
	{
		if( VSize( Destination - Location ) < 80 )
			PickDestination();
		DesiredRotation = Rotator( Velocity );
		SetRotation( DesiredRotation );
	}

	event Bump( Actor Other )
	{
		GotoState( 'Soaring', 'hurt' );
	}

	function PickDestination()
	{
		local float rad;
		rad = SoarRadius + AdjustSoarRadius;

		AdjustSoarRadius += FRand() * 50 - 25;
		if( AdjustSoarRadius > 200 || AdjustSoarRadius < -200 )
			AdjustSoarRadius = 0;

		IncrementSoarAngle();
		Destination.X = StartLocation.X + rad * Sin( SoarAngle );
		Destination.Y = StartLocation.Y + rad * Cos( SoarAngle );
		Destination.Z = StartLocation.Z + AdjustSoarHeight;

		if( bRisingThermal )
		{
			AdjustSoarHeight += FRand() * 50;
			if( AdjustSoarHeight > 300 )
				bRisingThermal = false;
		}
		else
		{
			AdjustSoarHeight -= FRand() * 50;
			if( AdjustSoarHeight < -50 )
				bRisingThermal = true;
		}
	}

	function IncrementSoarAngle()
	{
		if( bSoarClockWise )
			SoarAngle += 0.8;
		else
			SoarAngle -= 0.8;

		while( SoarAngle < 0 )
			SoarAngle += 6.28;
		while( SoarAngle > 6.28 )
			SoarAngle -= 6.28;
	}

	begin:
//		BroadCastMessage( "State: Soaring" );

		if( FRand() < 0.5 )
			bSoarClockWise = true;
		else
			bSoarClockWise = false;

		SetPhysics( PHYS_Newtonian );
		LoopAnim( 'Glide', , 0.2 );
		SetRotationRate( 40000 );
		bRotateToDesired = False;
		AirSpeed = 250;
		AccelRate = 50;
		SoarAngle = FRand() * 6.28;

	soar:
		PickDestination();
		MoveTo( Destination, AirSpeed );
		if( !Visible() )
			GotoState( 'Shutdown' );
		Goto( 'soar' );

	hurt:
		GotoState( 'Hurt' );
}

/*****************************************************************************
  STATE:		Hunting
  DESCRIPTION:	The core state for hunting - vulture should be at nest
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state Hunting
{
	begin:
//		BroadCastMessage( "State: Hunting" );
		LoopAnim( 'Perch', , 0.1 );
		AirSpeed = 500;
		AccelRate = 500;
		Sleep( FRand() * 3 + 3 );	// wait 20-40 seconds
		
	think:
		if( !Visible() )
			GotoState( 'Shutdown' );		// no hunting unless we can be seen

		if( ValidPrey() || ScanForPrey() )	// if we don't have prey do a scan 
			GotoState( 'TakeOff' );

		Sleep( FRand() * 2.0 );				// doze while we wait for player to come closer
			
		Goto( 'think' );					// look for prey again
}

/*****************************************************************************
  STATE:		TakeOff
  DESCRIPTION:	Launch from nest
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state TakeOff
{
	function PickDestination()
	{
		Destination = prey.Location - Location;
		Destination.Z = 0;
		Destination *= 100 / VSize( Destination );
		Destination.Z = 50;
		Destination += Location;
	}

	begin:
//		BroadCastMessage( "State: TakeOff" );

		bRotateToDesired = True;

		SetPhysics( PHYS_Newtonian );
		AirSpeed = 500;
		AccelRate = 500;

	takeOff:
		PlayAnim( 'TakeOff', , 0.1 );
		FinishAnim();
		LoopAnim( 'Fly' );
		PickDestination();
		MoveTo( Destination, AirSpeed );
		GotoState( 'SetUpDive' );
}

/*****************************************************************************
  STATE:		SetUpDive
  DESCRIPTION:	Swoop down on prey and grab
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state SetUpDive
{
	function Tick( float DeltaTime )
	{
		if( VSize( Destination - Location ) < 50 )
			Destination = Location;
	}

	event HitWall( Vector HitNormal, Actor Wall )
	{
//		BroadCastMessage( "Back To Nest: Hit Wall while setting up Dive." );
		GotoState( 'SetUpDive', 'recover' );
	}

	begin:
//		BroadCastMessage( "SetUpDive" );
		AirSpeed = 500;
		AccelRate = 500;
		SetRotationRate( 60000 );
		bRotateToDesired = True;

		FinishAnim();
		LoopAnim( 'Fly', , 0.1 );

		if( !ValidPrey() )
		{
//			BroadCastMessage( "Back To Nest: Prey turns out to be invalid." );
			GotoState( 'GotoNest' );	// return home
		}

		if( !ChooseStartOfDive() )
		{
			ScanForPrey();
			if( !ChooseStartOfDive() )
			{
//				BroadCastMessage( "Back To Nest: Can't Find Clear Dive Path" );
				GotoState( 'GotoNest' );	// can't find a path
			}
		}

	approach:	// first we need to get on a path heading towards startOfDive and Enemy
//		BroadCastMessage( "SetUpDive: Approach" );
		MoveTo( StartApproach, AirSpeed );
		if( VSize( Destination - Location ) > 50 )
		{
			BroadCastMessage( "Error: Did not reach: StartApproach" );
			Goto( 'recover' );
		}

	getReady:
//		BroadCastMessage( "SetUpDive: GetReady" );
		SetRotationRate( 100000 );
		AirSpeed = 500;
		AccelRate = 1500;
		MoveTo( StartDive, AirSpeed );
		if( VSize( StartDive - Location ) > 50 )
		{
			BroadCastMessage( "Error: Did not reach: StartDive" );
			Goto( 'recover' );
		}

		LastDiveDist = 99999;					// so it won't register on first pass
		GotoState( 'Diving' );

	recover:
		GotoState( 'GoToNest' );
}

/*****************************************************************************
  STATE:		Diving
  DESCRIPTION:	Swoop down on prey and grab
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state Diving
{
	function Tick( float DeltaTime )
	{
		local float newDiveDist;

		if( VSize( Destination - Location ) < 80 )
			PickDestination();

		Velocity = Destination - Location;
		Velocity *= AirSpeed / VSize( Velocity );

		DestRot = Rotator( Velocity );

		DoRotation( DeltaTime );

		newDiveDist = VSize( prey.Location - Location );
		
		if( newDiveDist > lastDiveDist && !bHasPrey ) // have we passed prey on a missed dive
		{
//			BroadCastMessage( "Passed Target: Exiting Dive" );
			GotoState( 'Diving', 'recover' );
		}

		lastDiveDist = newDiveDist;

		DripBlood();

		if( !bHasPrey && CanGrabPrey() )
		{
			bHasPrey = true;
			prey.SetPhysics( PHYS_None );
			prey.Velocity = Vect( 0,0,0 );
			prey.Acceleration = Vect( 0,0,0 );
			prey.bBlockActors = false;
			Destination = Location;

//			if( !ValidPrey() )
//				BroadCastMessage( "Prey was grabbed but is NOT valid!!!!!!!!!" );
//			else
//				BroadCastMessage( "Prey was grabbed and is valid." );

prey.TakeDamage( 10000, self, Location, Vect(0,0,0), 'bitten' ); // temp to grab prey

			GotoState( 'Diving', 'toExitDive' );
		}

		CarryPrey();

		if( bAnimLoop && CloseToPrey() )
			GotoState( 'Diving', 'attackPrey' );
	}

	event HitWall( Vector Hitnormal, Actor Wall )
	{
		GotoState( 'Diving', 'recover' );
	}

	function PickDestination()
	{
		local float diveFactor;

		diveFactor = 1.0 + VSize( prey.Location - Location ) / 1500;

		Destination = GrabEnemy() - Location;
		Destination.Z *= diveFactor;
		Destination *= 100 / VSize( Destination );
		Destination += Location;
	}

	begin:
//		BroadCastMessage( "State: Diving" );
		
		LoopAnim( 'Glide', , 0.1 );
		bRotateToDesired = False;
		SetRotationRate( 40000 );
		AirSpeed = 2000;
		AccelRate = 1500;

	diving:
		PickDestination();
		MoveTo( Destination, AirSpeed );
		Goto( 'diving' );

	attackPrey:
//		BroadCastMessage( "JER_Vulture: Begin Swoop - - - - - - - -" );
		PlayAnim( 'swoop', 2.8 , 0.1 );
		FinishAnim(); // if we don't exit before this is done we need to reocver 
		
	recover:
		Destination = Location;
		GotoState( 'GoToNest' );

	toExitDive:
		Destination = Location;
		GotoState( 'exitDive' );
}


/*****************************************************************************
  STATE:		ExitDive
  DESCRIPTION:	do a graceful swoop up and away
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state ExitDive
{
	function Tick( float DeltaTime )
	{
		local float newDiveDist;

		if( VSize( Destination - Location ) < 300 )
			Destination = Location;

		CarryPrey();
	}

	event HitWall( Vector Hitnormal, Actor Wall )
	{
		GotoState( 'ExitDive', 'recover' );
	}

	function PickDestination()
	{
		Destination = StartDive - StartApproach;
		Destination.Z = ApproachDist;
		Destination += Location;
	}
	
	event AnimEnd()
	{
		if( !bAnimLoop )
			LoopAnim( 'Fly', , 0.1 );
	}	

	begin:
//		BroadCastMessage( "State: ExitDive" );
		

		bRotateToDesired = True;
		SetRotationRate( 40000 );
		AirSpeed = 2000;
		AccelRate = 1500;

	doIt:
		PickDestination();
		MoveTo( Destination, AirSpeed );
		
	recover:
		Destination = Location;
		GotoState( 'GoToNest' );
}

/*****************************************************************************
  STATE:		GoToNest
  DESCRIPTION:	return home with prey if we have it
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state GoToNest
{
	event HitWall( Vector HitNormal, Actor Wall )
	{
		GotoState( 'GotoNest', 'hitWall' );
	}

	function PickDestination()
	{
		local float z;
		local float nestDist;

		nestDist = VSize( StartLocation - Location );
		z = 30;

		Destination = StartLocation;
		Destination.Z += z;

		while( ! SeeDestination() )
		{
			Destination = StartLocation;
			Destination.Z += z;
			Destination -= Location;
			Destination *= nestDist / VSize( Destination );
			Destination += Location;
			z += 50;
			if( z > 500 )
			{
				Destination = Location + Vect( 0,0,500 ); // can't find clear - go straight up
				break;	
			}
		}

		Destination.Z += 100; // give the extra clearance since we are not a point object
	}

	function Tick( float deltaTime )
	{
		CarryPrey();
	}

	begin:
//		BroadCastMessage( "State: GoToNest" );

		bRotateToDesired = True;

		if( bHasPrey )
			LoopAnim( 'FlyPrairieDog', , 0.1 );
		else
			LoopAnim( 'Fly', , 0.1 );
		
		AirSpeed = 500;
		AccelRate = 500;

	goToNest:
		PickDestination();
		if( AtDestination() )
			GotoState( 'Landing' );
		MoveTo( Destination, AirSpeed );
		Goto( 'goToNest' );

	hitWall:
		MoveTo( Location + Vect( 0,0,600 ) + VRand() * 800 );
		Goto( 'gotoNest' );
}

/*****************************************************************************
  STATE:		Landing
  DESCRIPTION:	Drop onto Nest
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state Landing
{
	event Landed( Vector HitNormal )
	{
		DesiredRotation.Roll = 0;
		DesiredRotation.Pitch = 0;
		GotoState( 'Landing', 'touchDown' );
	}

	function Tick( float deltaTime )
	{
		CarryPrey();
	}

	begin:
//		BroadCastMessage( "State: Land" );
		AirSpeed = 100;
		AccelRate = 100;
		Velocity = Vect( 0,0,0 );		// come to a stop
		SetPhysics( PHYS_Falling );
		PlayAnim( 'Land', , 0.4 );
		Sleep( 3.0 );		
		GotoState( 'GoToNest' );		// we should have landed by now, it seems our nest is gone

	touchDown:
		switch( Behavior )
		{
			case BEHAVIOR_Hunt:
				if( bHasPrey )
					GotoState( 'EatPrey' );
				else
					GotoState( 'Hunting' );
				break;
			case BEHAVIOR_Perch:
				GotoState( 'Perching' );
				break;
			case BEHAVIOR_Soar:
				GotoState( 'Soaring' );
				break;
		}

}

/*****************************************************************************
  STATE:		EatPrey
  DESCRIPTION:	Kill the Prey and eat it
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
state EatPrey
{
	function Tick( float deltaTime )
	{
		CarryPrey();
	}

	begin:
//		BroadCastMessage( "State: EatPrey" );
		
		AirSpeed = 100;
		AccelRate = 100;
		FinishAnim();
		prey.TakeDamage( 10000, self, Location, Vect(0,0,0), 'bitten' );
		SetPhysics( PHYS_None );

	killPrey:
		PlayAnim( 'attack', , 0.1 ); // play attack anim here
		Sleep( 0.6 );
		bHasPrey = false; // carry to this point so position is perfect for snacking
		prey.SetPhysics( PHYS_Falling );
		BloodyBite();		
		Sleep( 0.3 );
		BloodyBite();
		FinishAnim();
		if( FRand() < 0.8 )
			Goto( 'killPrey' );


	eatPrey:
		Sleep( 1.0 ); // do some damage here

		if( ValidPrey() )
			prey.Destroy();

		prey = None; // ready for a new cycle

		GotoState( 'Hunting' );	// hungry again already
}

/*****************************************************************************
  STATE:		Corpse
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
state Corpse
{
	ignores zoneChange;

	function WallImpact( Vector HitNormal )
	{
		if( HitNormal.Z > 0.8 )
		{
//			BroadCastMessage( "Corpse: Landed - Normal.Z > 0.8" );
			SetPhysics( PHYS_Rotating );
			Velocity.X = 0;
			Velocity.Y = 0;
			GotoState( 'Corpse', 'Impact' );
		}
		else
		{
			Velocity.X = HitNormal.X * 10;
			Velocity.Y = HitNormal.Y * 10;
		}
	}

	event HitWall( vector HitNormal, actor Wall)
	{
		WallImpact( HitNormal );
	}

	event Landed( vector HitNormal )
	{
		WallImpact( HitNormal );
	}

	begin:
		SetOwner( Level );	// so creature factory knows we are dead
		SetCollisionSize( 20, 20 );

		bBlockActors=false;
		bBlockPlayers=False;			
		bRotateToDesired=True;
		DesiredRotation.Yaw = 0;
		DesiredRotation.Pitch = 0;
		DesiredRotation.Roll = 0;
		SetRotationRate( 60000 );
		SetPhysics( PHYS_Falling );

	hit:
//		BroadCastMessage( "Corpse: hit" );
		PlayAnim( 'Death1Hit' );
		FinishAnim();
		LoopAnim( 'Death1Fall' );

	fall:
		Sleep( 0.001 );
		Goto( 'fall' );

	impact:
//		BroadCastMessage( "Corpse: impact" );
		PlayAnim( 'Death1Impact' );
		FinishAnim();
		Sleep( 30.0 );				// corpse always lasts at least 30 seconds

	wait:
		if( !Visible() )
			Destroy();
		Sleep( 1.0 );
		Goto( 'wait' );
}

/*****************************************************************************
  STATE:		GetOutOfWater
  DESCRIPTION:	
  REVISIONS:    99-11-15 Michel  -started-
*****************************************************************************/
state GetOutOfWater
{
	begin:
		LoopAnim( 'Fly', 10 );	
		SetPhysics( PHYS_Newtonian );

		if( Health < 0 )
			GotoState( 'Corpse' );

		AirSpeed = 500;
		AccelRate = 1500;

		MoveTo( Location + Vect( 0,0,200 ), AirSpeed );

		if ( Region.Zone.bWaterZone )
			Destroy();					// we got stuck in water

		switch( Behavior )
		{
			case BEHAVIOR_Perch:
				GotoState( 'GoToNest' );	// return to perch site
				break;
			case BEHAVIOR_Soar:
				GotoState( 'Soaring' );		// start soaring again
				break;
			case BEHAVIOR_Hunt:
				GotoState( 'GoToNest' );	// return to nest
				break;
			default:
				BroadCastMessage( "Error: JER_Vulture - Bad Behavior in GetOutOfWater()" );
				break;
		}
}

/******************************************************************************
****************	Events		***********************************************
*******************************************************************************/

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:	
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();
}

/*****************************************************************************
  EVENT:		TakeDamage
  DESCRIPTION:	
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
event TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	if( Health <= 0 || instigatedBy == Self )
		return;

	PlayPainSound();


	Super.TakeDamage( NDamage, instigatedBy, hitLocation, momentum, damageType );

	DropPrey();

	if( Health <= 0 )
		GotoState( 'Corpse' );
	else if( !IsInState( 'Constrained' ) )
		GotoState( 'Hurt' );
}

/*****************************************************************************
  EVENT:		ZoneChange
  DESCRIPTION:	
  REVISIONS:    99-11-15 Michel  -started-
*****************************************************************************/
function ZoneChange( ZoneInfo NewZone )
{
	if( IsInState( 'Corpse' ) )
	{
		SetPhysics( PHYS_Swimming );
		Velocity = Vect( 0,0,0 );
	}
	else if( NewZone.bWaterZone )
		GotoState( 'GetOutOfWater' );
}

/******************************************************************************
****************	Tools		***********************************************
*******************************************************************************/

/*****************************************************************************
  FUNCTION:		CarryPrey()
  DESCRIPTION:	
  REVISIONS:    99-11-17 Michel  -started-
*****************************************************************************/
function CarryPrey()
{
//	BroadCastMessage( prey );

	if( ValidPrey() && bHasPrey )
	{
//		BroadCastMessage( "Port-A-Prey" );

		prey.SetLocation( GetMouthLocation() + Vect( 0,0,15 ) );
		if( FRand() < 0.1 )
			DripBlood();

//		prey.SetRotation( GetMouthRotation() );
	}
}

/*****************************************************************************
  FUNCTION:		GrabEnemy
  DESCRIPTION:	
  REVISIONS:    99-11-17 Michel  -started-
*****************************************************************************/
function vector GrabEnemy()
{
	return ( prey.Location + Vect( 0,0,50 ) );
}	

/*****************************************************************************
  FUNCTION:		BloodyBite
  DESCRIPTION:	killing prey
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function BloodyBite()
{
	local DS9_BloodSpurt blood;

	blood = Spawn( class'DS9_BloodSpurt', self,, GetMouthLocation(), Rotator( Location - prey.Location ) );
	blood.DropSize = 0.5;
	blood.DropLife = 0.2;
	blood.DropLifeVariance = 0.1;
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

	DesiredRotation = NewRot;
	SetRotation( NewRot );
}

/*****************************************************************************
  FUNCTION:     ChooseStartOfDive
  DESCRIPTION:	find a good spot to begin the dive
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool ChooseStartOfDive()
{
	local float zHeight;
	local float angle;
	local int count;

	if( ! ValidPrey() )
		return false;

	if( DiveHeight > 500 )
		zHeight = DiveHeight;
	else
		zHeight = 100 + StartLocation.Z - prey.Location.Z;

	if( zHeight > 1400 )
		zHeight = 1400;
	if( zHeight < 500 )
		zHeight = 500;

	while( True )	// search for good dive spots
	{
		angle = FRand() * 65535;
		StartDive.X = zHeight * Sin( angle );
		StartDive.Y = zHeight * Cos( angle );
		StartDive.Z = zHeight;
		StartDive += prey.Location;

		if( OpenPath( StartDive, prey.Location ) )
		{
			// check the approach
			StartApproach = StartDive - prey.Location;
			StartApproach.Z = 0;
			StartApproach *= ApproachDist / VSize( StartApproach );
			StartApproach += StartDive;

			if( OpenPath( StartApproach, StartDive ) )
				return True;
		}

//		if( zHeight > 500 )
//			zHeight -= 75;

		++count;
		if( count > 10 )
			return False;	// we failed
	}
}

/*****************************************************************************
  FUNCTION:     SeeDestination
  DESCRIPTION:	do we have line of sight from location to destination
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool SeeDestination()
{
	local vector	HitNormal, HitLocation;
	local actor		Result;
	result = Trace( hitLocation, hitNormal, Destination, Location , false, );
	if( result == Level )
		return false;
	return true;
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
  FUNCTION:     DripBlood
  DESCRIPTION:	make a blood drop fall from mouth
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function DripBlood()
{
	local DS9_LiquidDrop drop;

	return;

	drop = Spawn( class'DS9_LiquidDrop', self,, GetMouthLocation(), );
	drop.Size = 0.2 * FRand();

	drop.Acceleration = Vect( 0,0,-300 );
	drop.Velocity = Velocity * 0.5;
}

/*****************************************************************************
  FUNCTION:     DropPrey
  DESCRIPTION:	drop the prey and make it fall
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function DropPrey()
{
	if( !ValidPrey() )
		return;

	prey.SetPhysics( PHYS_Falling );
	bHasPrey = false;
	prey = None;
}

/*****************************************************************************
  FUNCTION:     CanGrabPrey
  DESCRIPTION:	is mouth in range of prey
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool CanGrabPrey()
{
	local float dist;
	local vector v;

	if( !ValidPrey() )
		return false;

	v = GetMouthLocation();

	dist = VSize( v - GrabEnemy() );

	if( dist < 70 )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     CloseToPrey
  DESCRIPTION:	are we close enough to begin swoop anim
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool CloseToPrey()
{
	local float dist;
	local vector v;

	if( !ValidPrey() )
		return false;

	v = GetMouthLocation();

	dist = VSize( v - GrabEnemy() );

	if( dist < 800 )
		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     GetMouthLocation
  DESCRIPTION:	center of mouth
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function vector GetMouthLocation()
{
	local vector v, adjust;
	local rotator r;
	C3DGetAttachPtCoords( 'AttackPoint', v, r );
	return ( v );
}

/*****************************************************************************
  FUNCTION:     GetMouthRotation
  DESCRIPTION:	center of mouth
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function rotator GetMouthRotation()
{
	local vector v;
	local rotator r;
	C3DGetAttachPtCoords( 'AttackPoint', v, r );
	return ( r );
}

/*****************************************************************************
  FUNCTION:     ScanForPrey
  DESCRIPTION:	Find prey and set Enemy = Prey
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool ScanForPrey()
{
	local JER_PrairieDog A;	// if you change prey, change ValidPrey() too

	local JER_PrairieDog selectADog[10];
	local int dogCount;

	ForEach RadiusActors( class'JER_PrairieDog', A, HuntRadius )
	{
		selectADog[dogCount] = A;
		++dogCount;
		if( dogCount >= 10 )
			break;
	}
	
	if( dogCount == 0 )			
		return false;

	prey = selectADog[ Rand(dogCount) ];
	return true;
}

/*****************************************************************************
  FUNCTION:     AtDestination
  DESCRIPTION:	Are we close to Destination
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool AtDestination()
{
	if( VSize( Destination - Location ) < 10 )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     ValidPrey
  DESCRIPTION:	Is Enemy PreyType
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function bool ValidPrey()
{
//	if( JER_PrairieDog( prey ) != None )
	if( prey != None )
		return true;
	return false;		
}

/*****************************************************************************
  FUNCTION:     SetRotationRate
  DESCRIPTION:	
  REVISIONS:    99-11-11 Michel  -started-
*****************************************************************************/
function SetRotationRate( float rate )
{
	RotationRate.Yaw	= rate;
	RotationRate.Pitch	= rate;
	RotationRate.Roll	= rate;		
}

/******************************************************************************
****************	Sounds		***********************************************
*******************************************************************************/

function PlayShriekSound()
{
	local float pitch, volume;
	local sound theSound;

	pitch = 1.0;
	volume = 1.0;

	theSound = Shriek[Rand(ArrayCount(Shriek))];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false,  , pitch );
}

function PlayPainSound()
{
	local float pitch, volume;
	local sound theSound;

	pitch = 1.0;
	volume = 1.0;

	theSound = Pain[Rand(ArrayCount(Pain))];

	if ( theSound != None )
		PlaySound( theSound, SLOT_NONE, volume, false,  , pitch );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-26 Michel  -started-
*****************************************************************************/
