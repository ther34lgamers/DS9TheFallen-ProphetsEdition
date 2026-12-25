//=============================================================================
//
// JER_PrairieDog
//
//=============================================================================

class JER_PrairieDog expands DS9_CreatureAI;


//#exec MESH C3DIMPORT MESH=JER_PrairieDog C3DFILE=MODELS\JER_PrairieDog.c3d

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// order modifiers
var(Orders)		enum			EOrders
{
	Idle,
	Patroling,
	NoOrders
} Orders;

var							PathNode				LastRoamPoint;
var							float					RunAwayTime;
var							float					StartledTime;

var(Movement)				float					WanderMax;
var(Movement)				float					WanderMin;

var(JER_PrairieDog)			bool					bLookOut;
var(JER_PrairieDog)			bool					bIsPrey;
var(JER_PrairieDog)			Name					NestTag;

var							int						LastIdleAnim;
var							bool					bBeingEaten;

var							bool					bPlayLeader;

var							CTV_NestPoint			NestPoint;
var							bool					bGoingToNest;
var							bool					bGotToNest;

var							SOUND					ScareSound;
var							SOUND					AlertSound[2];
var							SOUND					CalmSound;
var							SOUND					FlySound[2];
var							SOUND					PainSound[2];
var							SOUND					FStep[6];

//=============================================================================
//
//	Functions
//
//=============================================================================

////////////////////////////////////////////////////////////////////////////////////
//	Begin Animation Functions
////////////////////////////////////////////////////////////////////////////////////
// Tween Anim Functions
function TweenToRunning( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToRunning");
	Error("Dummy Function Call");	
}

function TweenToWalking( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToWalking");
	Error("Dummy Function Call");	
}

function TweenToAcquire( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToAcquire");
	Error("Dummy Function Call");	
}

function TweenToRangeAttack( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToRangeAttack");
	Error("Dummy Function Call");	
}

function TweenToMeleeAttack( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToMeleeAttack");
	Error("Dummy Function Call");	
}

function TweenToFighter( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToFighter");
	Error("Dummy Function Call");	
}

function TweenToLunge( float TweenTime )
{
	log("Called Dummy Creature AI Function - TweenToLunge");
	Error("Dummy Function Call");	
}


// Play Anim Functions
function PlayIdle()
{
	local float x;

	x = Frand();
	if ( x <= 0.5 )
	{
		if ( LastIdleAnim != 1)
		{
			LastIdleAnim = 1;
			PlayAnim('StandIdle1', 1.5, 0.1);
		}
		else
		{
			LastIdleAnim = 2;
			PlayAnim('StandIdleHappy', 1.5, 0.1);
		}

	}
	else
	{
		if ( LastIdleAnim != 2 )
		{
			LastIdleAnim = 2;
			PlayAnim('StandIdleHappy', 1.5, 0.1);
		}
		else
		{
			LastIdleAnim = 1;
			PlayAnim('StandIdle1', 1.5, 0.1);
		}

	}
}

function PlayAlerted()
{
	PlayAnim('Alerted', 1.5, 0.05);
}

function PlayTurning()
{
	// no anims
}

function PlayTurnLeft()
{
	// no anims
}

function PlayTurnRight()
{
	// no anims
}

function PlayScurrying()
{
	PlayWalking();
}

function PlayLunge()
{
	// no anims
}

function PlayJumpDown()
{
	// no anims
}

function PlayInAir()
{
	// no anims
}

function PlayLanding()
{
	// no anims
}

function PlayWalking()
{
	LoopAnim('Hop', 1.5, 0.05 );
}

function PlayRunning()
{
	LoopAnim('Hop', 1.5, 0.05 );
}

function PlayRangeAttack()
{
	// no anims, no attack
}

function PlayMeleeAttack()
{
	// no anims, no attack
}

function PlayCharging()
{
	PlayRunning();
}

function PlayScowl()
{
	PlayAlerted();
}

function PlayDying(name DamageType, vector HitLoc)
{
	PlayAnim('Dead1', 1.5, 0.05 );
}

function PlayFrontHit()
{
	PlayAnim('Recoil', 1.5, 0.05);
}

function PlayBackHit()
{
	PlayFrontHit();
}

function PlayHitRight()
{
	PlayFrontHit();
}
	
function PlayHitLeft()
{
	PlayFrontHit();
}

function LoopCharging()
{
	PlayRunning();
}

function PlayWatchIdles()
{
	PlayIdle();
}

function PlayGetUp()
{
	PlayAnim('StandUp', 1.5, 0.05);
}

function PlayLieDown()
{
	PlayAnim('SitDown', 1.5, 0.05);
}

////////////////////////////////////////////////////////////////////////////////////
//	End Animation Functions
////////////////////////////////////////////////////////////////////////////////////

function PostBeginPlay()
{
	LastIdleAnim = -1;
	
	StartingLocation = Location;
	
	FindNestPoint();

	Super.PostBeginPlay();
}

function ChooseNextState()
{
	bIsAttacking = FALSE;
	bBeenAttacked = FALSE;
	Enemy = None;

	switch ( Orders )
	{
		case Idle:
			GotoState('Idle','Begin');
			return;
		case Patroling:
			GotoState('Patroling','Begin');
			return;
	}

	GotoState('Idle','Begin');
}


// searches for all the nodes in the area of the actor
function Bool PickTheRoamTarget( float radius )
{
	local NavigationPoint	PathN;
	local vector			HitNormal, HitLocation;
	local actor				HitActor;
	local int				i,RoamPathNodeCounter;
	local NavigationPoint	NavPoints[10];

	i =				0;
	PathN=			None;

	for ( i = 0; i < 10; i++ )
		NavPoints[i] = None;

	i = 0;
//	foreach RadiusActors( class'PathNode', PathN, Radius )
	foreach RadiusPathNodes( class'NavigationPoint', PathN, Radius, Self.Location )
	{
		if ( PathN != MoveTarget && PathN != LastRoamPoint ) // Make sure it's not our current location that we want to go to
		{
			if ( abs(PathN.Location.Z - Self.Location.Z ) < CollisionHeight )
			{
				// just get a list of the ten path nodes nearby, within site
				HitActor = Trace(HitLocation, HitNormal, PathN.Location, Self.Location);
				if ( ((HitActor == None)||(HitActor==PathN)) && (i<10) )
				{
					//log("CAI-JDog : PickTheRoamTarget() - added node -"$PathN);
					NavPoints[i] = PathN;
					i++;	
				}
				if ( i >= 10 )
					return( TRUE );	// quick exit if the cache is full of points already	 			
			}
		}
	}

	RoamPathNodeCounter = Rand(i);

	if ( NavPoints[RoamPathNodeCounter] != None )
	{
		OrderObject = NavPoints[RoamPathNodeCounter];
		slog("CAI-JDog : PickTheRoamTarget(), found a node to go to - Node ="$OrderObject$"  self="$self);
		return(TRUE);
	}
	
	// no path node found
	slog("CAI-JDog : PicktheRoamTarget(), Could not find a roam target");
	return(FALSE);		
}


function FindNestPoint()
{
	local	CTV_NestPoint	NPoint;

//	foreach allactors( class'CTV_NestPoint', NPoint, Self.NestTag)
	foreach AllPathNodes( class'CTV_NestPoint', NPoint )
	{
		if ( Self.NestTag == NPoint.Tag )
		{
			NestPoint = NPoint;
			return;
		}
	}

	slog("CAI-PDog : FindNestPoint() - No Nest Was Found");
}

//=============================================================================
//
//	States
//
//=============================================================================
//*******************************************************************************
//	Idle
//*******************************************************************************
State Idle
{
	function EndState()
	{
		bGoingToNest=FALSE;
		bGotToNest=FALSE;
	}

	//-----------------------------------------------------------------------------
	//	Idle:DetermineIdleAction
	//-----------------------------------------------------------------------------
	function DetermineIdleAction()
	{
		local float temp;

		if ( bLookOut )
		{
			GotoState('LookOut','Begin');
			return;
		}

		if ( bIsPrey )
		{
			GotoState('Stray','Begin');
			return;
		}

		temp = FRand();
		if ( DetermineNumberOfFriendlies() > 1 )
		{
			if ( temp <= 0.4 )
			{
				GotoState('Scurry','Begin');
				return;
			}			
			else if ( (temp > 0.4) && (temp <= 0.8) )
			{
				GotoState('PlayNest','Begin');
				return;
			}
			else
			{
				GotoState('ChaseAndPlay','Begin');
				return;
			}
		}
		else
		{
			if ( temp <= 0.5 )
			{
				GotoState('Scurry','Begin');
				return;
			}
			else
			{
				GotoState('PlayNest','Begin');
				return;
			}
		}
	}

Begin:
	log("CAI-PDog : Idle, Begin   :"$Self);

	DetermineIdleAction();
}


//*******************************************************************************
//	Scurry
//*******************************************************************************
State Scurry
{
	//-----------------------------------------------------------------------------
	//	Scurry:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Scurry:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Scurry:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'Acquisition';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Scurry:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() )
		{
			GotoState(NextState, Nextlabel);
		}
	}

	//-----------------------------------------------------------------------------
	//	Scurry:DetermineWhatToDo
	//-----------------------------------------------------------------------------
	function DetermineWhatToDo()
	{
		if ( FRand() < 0.4 )
			GotoState('Scurry','Wander');
		else
			GotoState('Scurry','Idle');
	}

	//-----------------------------------------------------------------------------
	//	Scurry:PickDestination
	//-----------------------------------------------------------------------------
	function bool PickDestination()
	{
		local float	temp;

		TurnDir = VRand() * (CollisionRadius*2);
		TurnDir.Z = 0;
		if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
			TurnDir *= -1;
		TurnDir = Normal(TurnDir);

		temp = FRand() * (WanderMax-WanderMin) + WanderMin;
		Destination = Location + (TurnDir*Temp);
		Destination.Z = Location.Z;
		if ( PointReachable(Destination) )
			return(TRUE);
		else
			return(FALSE);
	}

	

Begin:
	log("CAI-PDog : Scurry, Begin   :"$self);

	Goto('WhatToDo');

WhatToDo:
	log("CAI-PDog : Scurry, WhatToDo   :"$self);

	DetermineWhatToDo();

Wander:
	log("CAI-PDog : Scurry, Wander   :"$self);

	if ( !PickDestination() )
		Goto('Turn');
	else
	{
		// make sure this creature will not wander beyond it's max wander radius
		if ( VSize(StartingLocation - Location) > WanderRadius )
			Goto('Turn');
		else
			Goto('Moving');
	}

Turn:
	log("CAI-PDog : Scurry, Turn   :"$self);

	Acceleration = Vect(0,0,0);

	TurnDir = (CollisionRadius+50)*VRand();
	TurnDir.Z = 0;
	if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
		TurnDir *= -1;

	TurnDirection = DetermineTurnDirection2(Location+TurnDir);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();

	TurnTo(Location + TurnDir);

	Goto('WhatToDo');

Moving:
	log("CAI-PDog : Scurry, Moving   :"$self);

	PlayScurrying();
	MoveTo(Destination, GroundSpeed*WalkingSpeed);
	
	Goto('WhatToDo');

Idle:
	log("CAI-PDog : Scurry, Idle   :"$self);

	PlayIdle();
	FinishAnim();

	Goto('Begin');
}


//*******************************************************************************
//	PlayNest
//*******************************************************************************
State PlayNest
{
	

	//-----------------------------------------------------------------------------
	//	PlayNest:DetermineWhatToDo
	//-----------------------------------------------------------------------------
	function DetermineWhatToDo()
	{
		local float temp;

		temp = FRand();

		if ( temp <= 0.25 )
		{
			GotoState('PlayNest','GoToNest');
		}
		else if ( (temp > 0.25) && (temp <= 0.50) )
		{
			GotoState('PlayNest','GoAwayFromNest');
		}
		else if ( (temp > 0.50) && (temp <= 0.75) )
		{
			GotoState('PlayNest','Idle');
		}
		else
		{
			GotoState('PlayNest','CircleNest');
		}
	}

Begin:	
	log("CAI-PDog : PlayNest, Begin   :"$Self);
	
	Goto('WhatToDo');

WhatToDo:
	DetermineWhatToDo();

GetToNest:
GoAwayFromNest:
Idle:
CircleNest:
Done:
	GotoState('Idle','Begin');
}


//*******************************************************************************
//	ChaseAndPlay
//*******************************************************************************
State ChaseAndPlay
{
Begin:
	GotoState('Scurry','Begin');
}


//*******************************************************************************
//	Stray
//*******************************************************************************
State Stray
{
	//-----------------------------------------------------------------------------
	//	Stray:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Stray:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Stray:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'Acquisition';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Stray:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() )
		{
			GotoState(NextState, Nextlabel);
		}
	}

	//-----------------------------------------------------------------------------
	//	Stray:PickDestination
	//-----------------------------------------------------------------------------
	function bool PickDestination()
	{
		local float	temp;

		TurnDir = VRand() * (CollisionRadius*2);
		TurnDir.Z = 0;
		if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
			TurnDir *= -1;
		TurnDir = Normal(TurnDir);

		temp = FRand() * (WanderMax-WanderMin) + WanderMin;
		Destination = Location + (TurnDir*Temp);
		Destination.Z = Location.Z;
		if ( PointReachable(Destination) )
			return(TRUE);
		else
			return(FALSE);
	}

	
Begin:
	//log("CAI-PDog : Stray, Begin   :"$self);

	Goto('WhatToDo');

WhatToDo:
	//log("CAI-PDog : Stray, WhatToDo   :"$self);

	Goto('Wander');

Wander:
	//log("CAI-PDog : Scurry, Wander   :"$self);

	if ( !PickDestination() )
		Goto('Turn');
	else
	{
		Goto('Moving');
	}

Turn:
	Acceleration = Vect(0,0,0);

	TurnDir = (CollisionRadius+50)*VRand();
	TurnDir.Z = 0;
	if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
		TurnDir *= -1;

	TurnDirection = DetermineTurnDirection2(Location+TurnDir);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();

	TurnTo(Location + TurnDir);

	Goto('Wander');

Moving:
	//log("CAI-PDog : Stray, Moving   :"$self);

	PlayWalking();
	MoveTo(Destination, GroundSpeed*WalkingSpeed);
	
	Goto('WhatToDo');

}


//*******************************************************************************
//	Acquisition
//*******************************************************************************
State Acquisition
{
	//-----------------------------------------------------------------------------
	//	Acquisition:FindLookOut
	//-----------------------------------------------------------------------------
	function bool FindLookOut()
	{
		local Jer_PrairieDog	PDog;
		local bool				bFound;

//		foreach RadiusActors(class'Jer_PrairieDog', PDog, 2048)
		foreach RadiusPawns( class'Jer_PrairieDog', PDog, 2048, self.Location)
		{
			if ( PDog.bLookOut )
			{
				bFound = TRUE;
				break;
			}
		}
		
		if ( !bFound )
			return(FALSE);

		if ( VSize(PDog.Location - Location) < 256 )
		{
			return(TRUE);			
		}
		
		return(FALSE);
	}

Begin:
	log("CAI-PDog : Acquisition, Begin   :"$self);

	if ( bLookOut )
	{
		log("CAI-PDog : Acquisition, Begin  - Going to WarnOthers, am Lookout :"$self);
		GotoState('WarnOthers','Begin');
	}
	else if ( bAlarmRunner )
	{
		log("CAI-PDog : Acquisition, Begin  - Going to Sequence :"$self);
		NextState = 'GetToNest';
		NextLabel = 'Begin';
		GotoState('Sequence','Begin');
	}
	else if ( FindLookOut() )
	{
		log("CAI-PDog : Acquisition, Begin  - Going to WarnOthers  :"$self);
		GotoState('WarnOthers','Begin');
	}
	else
	{
		log("CAI-PDog : Acquisition, Begin  - Going to GetToNest :"$self);
		GotoState('GetToNest','Begin');
	}
		
}


//*******************************************************************************
//	WarnOthers
//*******************************************************************************
State WarnOthers
{
	//-----------------------------------------------------------------------------
	//	WarnOthers:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( VSize(Enemy.Location - Location) < 512 )
		{
			GotoState('GetToNest','Begin');
			return;
		}

		if ( !CanTraceEnemy() )
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	WarnOthers:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'GetToNest';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	WarnOthers:TellOthers
	//-----------------------------------------------------------------------------
	function TellOthers()
	{
		local	Jer_PrairieDog		PDog;

		slog("CAI-PDog : TellOthers()  :"$Self);
//		forEach RadiusActors(class'Jer_PrairieDog', PDog, 2048)
		foreach RadiusPawns( class'Jer_PrairieDog', PDog, 2048, Self.Location )
		{
			log("CAI-PDog : WarnOthers, TellOthers() - found "$PDog$" near by");
			if ( !PDog.bGoingToNest && !PDog.bGotToNest && !PDog.IsInState('WarnOthers') )
				PDog.GotoState('GetToNest','Begin');
		}
	}

Begin:
	log("CAI-PDog : WarnOthers, Begin   :"$self);
	Disable('Tick');

FacePlayer:
	log("CAI-PDog : WarnOthers, FacePlayer   :"$self);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();

	TurnToward(Enemy);

	PlayGetUp();
	FinishAnim();

StartWarning:
	log("CAI-PDog : WarnOthers, StartWarning   :"$self);

	TellOthers();

	PlayAlerted();
	Enable('Tick');

	FinishAnim();
	
	Goto('StartWarning');
}

//*******************************************************************************
//	GetToNest
//*******************************************************************************
State GetToNest
{
	//-----------------------------------------------------------------------------
	//	GetToNest:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed*RunningSpeed;
	}

	//-----------------------------------------------------------------------------
	//	GetToNest:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	GetToNest:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	GetToNest:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
//		GotoState('GetToNest','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	GetToNest:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
//		GotoState('GetToNest','Landed');
	}

	//-----------------------------------------------------------------------------
	//	GetToNest:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'GetToNest';
		Nextlabel = 'MoveStraightThere';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}


	function Bump( Actor Other )
	{
//		GotoState('GetToNest','Begin');
	}

Begin:
	log("CAI-PDog : GetToNest, Begin    :"$Self);

	bGoingToNest = TRUE;
	bGotToNest = FALSE;

	log("CAI-PDog : GetToNest, Begin - NestPoint="$NestPoint$"   :"$Self);

	Goto('FindRoute');

FindRoute:
	log("CAI-PDog : GetToNest, FindRoute    :"$Self);

	if ( PointReachable(NestPoint.Location) )
	{
		MoveTarget = NestPoint;
		OrderObject = NestPoint;
		Goto('MoveStraightThere');
	}
	else
	{
		MoveTarget = FindPathToward(NestPoint); //OrderObject
		if ( MoveTarget == None )
		{
			Goto('NoPath');
		}
		else
		{
			Goto('MoveStraightThere');
		}
	}

MoveStraightThere:
	log("CAI-PDog : GetToNest, MoveStraightThere    :"$Self);

	PlayRunning();
	MoveToward(MoveTarget, GroundSpeed*RunningSpeed);

	if ( MoveTarget == OrderObject )
		Goto('GotHome');
	else
	{
		MoveTarget = FindPathToward(NestPoint);
		if ( MoveTarget == None )
			Goto('NoPath');
		else
			Goto('MoveStraightThere');
	}

GotHome:
	log("CAI-PDog : GetToNest, GotHome    :"$Self);

	bGotToNest = TRUE;

	TurnTo(Self.Location + (Self.CollisionRadius * Vector(NestPoint.Rotation)) );
//	log("CAI-PDog : GetToNest, GotHome  -Location="$Self.Location$"    Destination="$Self.Location + (NestPoint.DistToHome * Vector(NestPoint.Rotation)));
	MoveTo(Self.Location + (NestPoint.DistToHome * Vector(NestPoint.Rotation)) );

	GotoState('InNest','Begin');

NoPath:
	log("CAI-PDog : GetToNest, NoPath    :"$Self);

	GotoState('RunAway');

Jumped:
	log("CAI-PDog : GetToNest, Jumped    :"$Self);

	PlayJumpDown();
	FinishAnim();

	PlayInAir();
	FinishAnim();

	WaitForLanding();
	
Landed:
	log("CAI-PDog : GetToNest, NoPath    :"$Self);
	
	PlayLanding();
	FinishAnim();

}


//*******************************************************************************
//	LookOut
//*******************************************************************************
State LookOut
{
	//-----------------------------------------------------------------------------
	//	LookOut:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() )
		{
			GotoState(NextState, Nextlabel);
		}
	}

	//-----------------------------------------------------------------------------
	//	LookOut:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
			GotoState('WarnOthers','Begin');
	}

	//-----------------------------------------------------------------------------
	//	LookOut:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'WarnOthers';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	log("CAI-PDog : LookOut, Begin   :"$self);

	Goto('KeepWatch');

KeepWatch:
	log("CAI-PDog : LookOut, KeepWatch   :"$self);

	PlayGetUp();
	FinishAnim();

	Goto('StartWatching');

StartWatching:
	log("CAI-PDog : LookOut, StartWatching   :"$self);

	PlayWatchIdles();
	FinishAnim();

	if ( FRand() < 0.20 )
	{
		PlayLieDown();
		FinishAnim();

		sleep(2.0);
		Goto('KeepWatch');
	}

	if ( FRand() < 0.20 )
	{
		Goto('ChangeDirection');
	}

	Goto('StartWatching');

ChangeDirection:
	log("CAI-PDog : LookOut, ChangeDirection   :"$self);

	Goto('StartWatching');
}


//*******************************************************************************
//	Follow
//*******************************************************************************
State Follow
{
Begin:
}


//*******************************************************************************
//	InNest
//*******************************************************************************
State InNest
{
Begin:
	Sleep(2.0);

	Goto('Begin');

}

//=============================================================================
//
//	DefaultProperties
//
//=============================================================================
