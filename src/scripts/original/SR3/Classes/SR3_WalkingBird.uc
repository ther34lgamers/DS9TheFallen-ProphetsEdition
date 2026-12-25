//=============================================================================
//
// SR3_WalkingBird
//
//=============================================================================

class SR3_WalkingBird expands DS9_CreatureAI;


#exec MESH C3DIMPORT MESH=SR3_WalkingBird C3DFILE=MODELS\SR3_WalkingBird.c3d

#exec MESH NOTIFY MESH=SR3_WalkingBird	SEQ=Walk		TIME=0.33	FUNCTION=PlayWalk
#exec MESH NOTIFY MESH=SR3_WalkingBird	SEQ=Walk		TIME=0.66	FUNCTION=PlayWalk


#exec AUDIO IMPORT NAME=BWScared FILE=sounds\WalkBird_Scared_1.wav
#exec AUDIO IMPORT NAME=BWAlert1 FILE=sounds\WalkBird_Alert_1.wav
#exec AUDIO IMPORT NAME=BWAlert2 FILE=sounds\WalkBird_Alert_2.wav
#exec AUDIO IMPORT NAME=BWCalm FILE=sounds\WalkBird_Calm_1.wav
#exec AUDIO IMPORT NAME=BWFly1 FILE=sounds\WalkBird_Fly_1.wav
#exec AUDIO IMPORT NAME=BWFly2 FILE=sounds\WalkBird_Fly_2.wav
#exec AUDIO IMPORT NAME=BWPain1 FILE=sounds\WalkBird_Pain_1.wav
#exec AUDIO IMPORT NAME=BWPain2 FILE=sounds\WalkBird_Pain_2.wav

#exec AUDIO IMPORT NAME=BWWalk1 FILE=sounds\Crustacean_ft_01.wav
#exec AUDIO IMPORT NAME=BWWalk2 FILE=sounds\Crustacean_ft_02.wav
#exec AUDIO IMPORT NAME=BWWalk3 FILE=sounds\Crustacean_ft_03.wav
#exec AUDIO IMPORT NAME=BWWalk4 FILE=sounds\Crustacean_ft_04.wav
#exec AUDIO IMPORT NAME=BWWalk5 FILE=sounds\Crustacean_ft_05.wav
#exec AUDIO IMPORT NAME=BWWalk6 FILE=sounds\Crustacean_ft_06.wav


//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// order modifiers
//var(Orders)		enum			EOrders
//{
//	Idle,
//	Patroling,
//	NoOrders
//} Orders;

var							PathNode				LastRoamPoint;
var							float					RunAwayTime;
var							float					StartledTime;

var(SR3_WalkingBird)		float					FrenzyTime;

var							int						LastIdleAnim;
var							bool					bBeingEaten;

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
	elog("Called Dummy Creature AI Function - TweenToRunning");
	Error("Dummy Function Call");	
}

function TweenToWalking( float TweenTime )
{
	elog("Called Dummy Creature AI Function - TweenToWalking");
	Error("Dummy Function Call");	
}

function TweenToAcquire( float TweenTime )
{
}

function TweenToRangeAttack( float TweenTime )
{
	elog("Called Dummy Creature AI Function - TweenToRangeAttack");
	Error("Dummy Function Call");	
}

function TweenToMeleeAttack( float TweenTime )
{
	elog("Called Dummy Creature AI Function - TweenToMeleeAttack");
	Error("Dummy Function Call");	
}

function TweenToFighter( float TweenTime )
{
	elog("Called Dummy Creature AI Function - TweenToFighter");
	Error("Dummy Function Call");	
}

function TweenToLunge( float TweenTime )
{
	elog("Called Dummy Creature AI Function - TweenToLunge");
	Error("Dummy Function Call");	
}


// Play Anim Functions
function PlayIdle()
{
	local float x;

	x = Frand();
	if ( x <= 0.4 )
	{
		if ( LastIdleAnim != 1)
		{
			LastIdleAnim = 1;
			PlayAnim('Idle1', 1.5, 0.05);
		}
		else
		{
			LastIdleAnim = 2;
			PlayAnim('Idle2Look', 1.5, 0.05);
		}

	}
	else if (( x > 0.4 ) && ( x < 0.8 ))
	{
		if ( LastIdleAnim != 2 )
		{
			LastIdleAnim = 2;
			PlayAnim('Idle2Look', 1.5, 0.05);
		}
		else
		{
			LastIdleAnim = 3;
			PlayAnim('Idle3Drink', 1.5, 0.05);
		}

	}
	else
	{	
		if ( LastIdleAnim != 3 )
		{
			LastIdleAnim = 3;
			PlayAnim('Idle3Drink', 1.5, 0.05);
		}
		else
		{
			LastIdleAnim = 1;
			PlayAnim('Idle1', 1.5, 0.05);
		}
	}
	
	x = FRand();
	if ( x < 0.25 )
		PlaySound(AlertSound[0], SLOT_None, 0.35, TRUE);
	else if ( x < 0.50 )
		PlaySound(AlertSound[1], SLOT_None, 0.35, TRUE);
	else if ( x < 0.75 )
		PlaySound(CalmSound, SLOT_None, 0.35, TRUE);
	else
		PlaySound(ScareSound, SLOT_None, 0.35, TRUE);
}

function PlayStartled()
{
	if ( Frand() < 0.5 )
		PlaySound(FlySound[0], SLOT_None, 0.35, TRUE);
	else
		PlaySound(FlySound[1], SLOT_None, 0.35, TRUE);

	PlayAnim('StartledFlap', 1.5, 0.05);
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
	LoopAnim('Walk', 1.5, 0.05 );
}

function PlayRunning()
{
	LoopAnim('Run', 1.5, 0.05 );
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
	// no anims
}

function PlayDying(name DamageType, vector HitLoc)
{
	local float x;

	x = FRand();

	if ( x < 0.5 )
	{
		PlaySound(PainSound[0], SLOT_None, 0.35, TRUE);
		PlayAnim('Death', 1.5, 0.05 );
	}
	else
	{
		PlaySound(PainSound[1], SLOT_None, 0.35, TRUE);
		PlayAnim('Death1', 1.5, 0.05 );
	}
}

function PlayFrontHit()
{
	local float x;

	x = FRand();

	if ( x < 0.5 )
	{
		PlaySound(PainSound[0], SLOT_None, 0.35, TRUE);
		PlayAnim('Hit1', 1.5, 0.05);
	}
	else
	{
		PlaySound(PainSound[1], SLOT_None, 0.35, TRUE);
		PlayAnim('Hit2', 1.5, 0.05);
	}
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


////////////////////////////////////////////////////////////////////////////////////
//	End Animation Functions
////////////////////////////////////////////////////////////////////////////////////

function PostBeginPlay()
{
	LastIdleAnim = -1;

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

function PlayWalk()
{
	local float x;

	x = FRand();

	if ( x < 17 )
		PlaySound(FStep[0], SLOT_None, 0.35, TRUE);
	else if ( x < 34 )
		PlaySound(FStep[1], SLOT_None, 0.35, TRUE);
	else if ( x < 51 )
		PlaySound(FStep[2], SLOT_None, 0.35, TRUE);
	else if ( x < 68 )
		PlaySound(FStep[3], SLOT_None, 0.35, TRUE);
	else if ( x < 85 )
		PlaySound(FStep[4], SLOT_None, 0.35, TRUE);
	else
		PlaySound(FStep[5], SLOT_None, 0.35, TRUE);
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
		if ( PathN != MoveTarget && PathN != LastRoamPoint && !PathN.Region.Zone.bWaterZone) // Make sure it's not our current location that we want to go to
		{
			if ( abs(PathN.Location.Z - Self.Location.Z ) < CollisionHeight )
			{
				// just get a list of the ten path nodes nearby, within site
				HitActor = Trace(HitLocation, HitNormal, PathN.Location, Self.Location);
				if ( ((HitActor == None)||(HitActor==PathN)) && (i<10) )
				{
					//log("CAI-BW : PickTheRoamTarget() - added node -"$PathN);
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
		slog("CAI-BW : PickTheRoamTarget(), found a node to go to - Node ="$OrderObject$"  self="$self);
		return(TRUE);
	}
	
	// no path node found
	slog("CAI-BW : PicktheRoamTarget(), Could not find a roam target");
	return(FALSE);		
}


//*****************************************************************************
//	Attack
//*****************************************************************************
State Attack
{
Begin:
	GotoState('RunAway','Begin');
}

//*****************************************************************************
//	Idle
//*****************************************************************************
// This state causes the pawn to "Roam" from pathnode to pathnode randomly
State Idle
{
	//-----------------------------------------------------------------------------
	// Idle:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Enemy == None )
		{
			ScanForObjects();
			if ( DetermineEnemy() )
			{
				StartledTime = Level.TimeSeconds;
				GotoState('Idle','Startled');
			}
		}
	}

	//-----------------------------------------------------------------------------
	// Idle:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
	}


	//-----------------------------------------------------------------------------
	//	Idle:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Rap : TakeHit, I (" $self $") Took Damage ");
		Enemy = Pawn(InstigatedBy);
		NextState = 'RunAway';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Idle:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		SetGroundSpeed=GroundSpeed;
		GroundSpeed = SetGroundSpeed*WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Idle:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed=SetGroundSpeed;
	}


Begin:
	dlog("CAI-BW : Roaming, Begin,   self :"$self);

	Enemy = None;

	//stop the pawn, put him in the fighter position
	Acceleration = Vect(0,0,0);

	Goto('PickNode');

PickNode:
	dlog("CAI-BW : Roaming, PickNode,   self :"$self);

	if ( StartledTime + 20 < Level.TimeSeconds )
		Enemy = None;

	if ( !PickTheRoamTarget(SightRadius) )
		Goto('Idle');
	else
	{
		Goto('MoveToDestination');
	}


MoveToDestination:
	dlog("CAI-BW : Roaming, MoveToDestination,   self :"$self);

	//Check distance
	if ( VSize(OrderObject.Location - StartingLocation) > WanderRadius )
		Goto('Idle');
	else
	{
		PlayWalking();
		MoveToward(OrderObject, WalkingSpeed*GroundSpeed);
	}

Idle:
	dlog("CAI-BW : Roaming, Idle,   self :"$self);

	Acceleration = Vect(0,0,0);

	PlayIdle();
	FinishAnim();

	if ( FRand() < 0.33 )
		Goto('Idle');
	else
		Goto('PickNode');

Startled:
	dlog("CAI-BW : Roaming, Startled,   self :"$self);

	StartledTime = Level.TimeSeconds;

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	PlayStartled();
	FinishAnim();

	if ( bAlarmRunner )
	{
		NextState = '';
		NextLabel = '';
		GotoState('Sequence','Begin');
	}
	else
		Goto('PickNode');
}


//*****************************************************************************
//	RunAway
//*****************************************************************************
State RunAway
{
	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Rap : TakeHit, I (" $self $") Took Damage ");
		NextState = 'RunAway';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	RunAway:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		SetGroundSpeed=GroundSpeed;
		GroundSpeed = SetGroundSpeed*RunningSpeed;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed=SetGroundSpeed;
	}

Begin:
	dlog("CAI-BW : RunAway, Begin,   self :"$self);

	RunAwayTime = Level.TimeSeconds;

	Goto('PickNode');
//	Goto('Idle');

PickNode:
	dlog("CAI-BW : RunAway, PickNode,   self :"$self);
	if ( !PickTheRoamTarget(SightRadius) )
		Goto('Idle');
	else
	{
		Goto('MoveToDestination');
	}


MoveToDestination:
	dlog("CAI-BW : RunAway, MoveToDestination,   self :"$self);

	PlayRunning();
	MoveToward(OrderObject, RunningSpeed*GroundSpeed);

	sleep(0.01);
	Goto('CheckTime');

CheckTime:
	dlog("CAI-BW : RunAway, CheckTime,   self :"$self);
	dlog("RunAwayTime+20="$RunAwayTime+20$"  Time="$Level.TimeSeconds);

	if ( RunAwayTime+FrenzyTime > Level.TimeSeconds )
		Goto('PickNode');
	else
	{
		if ( CanTraceEnemy() )
			Goto('PickNode');
		else
			ChooseNextState();
	}

Idle:
	sleep(0.1);
	Goto('Begin');	
}


//=============================================================================
//
//	DefaultProperties
//
//=============================================================================
