
//=============================================================================
//
// DS9_JerradoLion.
//
//=============================================================================

class DS9_JerradoLion expands DS9_CreatureAI;

//ANIMATION
#exec MESH C3DIMPORT MESH=DS9_JerradoLion C3DFILE=MODELS\DS9_JerradoLion.c3d

#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Bite		TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Bite		TIME=0.90	FUNCTION=MissedBiteAtEnemy		

//#exec MESH NOTIFY MESH=DS9_JerradoLion  SEQ=ChargeHit	Time=0.05	FUNCTION=BiteAtEnemy
//#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=ChargeHit	TIME=0.90	FUNCTION=MissedBiteAtEnemy		

#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Walk		TIME=0.25	FUNCTION=PlayFootSteps		
#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Walk		TIME=0.77	FUNCTION=PlayFootSteps		

#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Charge		TIME=0.15	FUNCTION=PlayRunSteps		
#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Charge		TIME=0.60	FUNCTION=PlayRunSteps		

#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Run			TIME=0.15	FUNCTION=PlayRunSteps		
#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Run			TIME=0.77	FUNCTION=PlayRunSteps		

#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Roar		TIME=0.15	FUNCTION=PlayRoars

#exec MESH NOTIFY MESH=DS9_JerradoLion	SEQ=Bite		TIME=0.33	FUNCTION=PlayAttacks


//AUDIO
#exec AUDIO IMPORT NAME=Walk1_JL FILE=sounds\raptor_ft_1.wav
#exec AUDIO IMPORT NAME=Walk2_JL FILE=sounds\raptor_ft_2.wav
#exec AUDIO IMPORT NAME=Walk3_JL FILE=sounds\raptor_ft_3.wav
#exec AUDIO IMPORT NAME=Walk4_JL FILE=sounds\raptor_ft_4.wav

#exec AUDIO IMPORT NAME=Run1_JL FILE=sounds\raptor_Run_1.wav
#exec AUDIO IMPORT NAME=Run2_JL FILE=sounds\raptor_Run_2.wav
#exec AUDIO IMPORT NAME=Run3_JL FILE=sounds\raptor_Run_3.wav
#exec AUDIO IMPORT NAME=Run4_JL FILE=sounds\raptor_Run_4.wav

#exec AUDIO IMPORT NAME=Roar1_JL FILE=sounds\Gator_Roar_1.wav
#exec AUDIO IMPORT NAME=Roar2_JL FILE=sounds\Gator_Roar_2.wav
#exec AUDIO IMPORT NAME=Roar3_JL FILE=sounds\Gator_Roar_3.wav

#exec AUDIO IMPORT NAME=Attack1_JL FILE=sounds\Gator_Attack_1.wav
#exec AUDIO IMPORT NAME=Attack2_JL FILE=sounds\Gator_Attack_2.wav

#exec AUDIO IMPORT NAME=Hit1_JL FILE=sounds\Raptor_Hit_1.wav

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

	
// used by Idle state
Var					bool			bFoundPlayer;
Var					bool			bFoundPrey;
Var					bool			bLayingDown;
Var					float			LayDownTime;
Var					float			StandUpTime;
Var					int				LastIdleAnim;

// used by AcquiredPlayer State
Var					bool			bStraightMoving;
Var					float			AcquirePlayerTime;

// used by Attack State
var					bool			bBegunToAttack;
var					bool			bPursuing;

// used by AttackPrey state
var					bool			bNoDrag;
var					float			DragSpeed;

var					Actor			Prey;

Var					float			AggressionRadiusMax;
Var					float			AggressionRadiusMin;
Var					float			AttackChance;

Var(JerradoLion)	bool			bIdleTillPlayer;
Var(JerradoLion)	bool			bNoDragTillTrigger;
Var(JerradoLion)	float			FirstScowlRange;
Var(JerradoLion)	class<Actor>	PreyCreature;

Var(AI_Combat)		float			TimeToStalkPlayer;

Var					Vector			DestTarget;

Var					SOUND			FSteps[4];
Var					SOUND			RSteps[4];
Var					SOUND			Roars[3];
Var					SOUND			Attacks[2];
Var					SOUND			HitSound;

//=============================================================================
//
//	Functions
//
//=============================================================================
// Tween Anim Functions
function TweenToRunning( float TweenTime )
{
	TweenAnim('Run', TweenTime );
}

function TweenToWalking( float TweenTime )
{
	TweenAnim('Walk', TweenTime );
}

function TweenToAcquire( float TweenTime )
{
	TweenAnim('Idle1', TweenTime );
}

function TweenToRangeAttack( float TweenTime )
{
	//log("Called Dummy JerradoLion Function - TweenToRangeAttack");
	Error("Dummy Function Call");	
}

function TweenToMeleeAttack( float TweenTime )
{
	TweenAnim('Bite', TweenTime );
}

function TweenToFighter( float TweenTime )
{
	TweenAnim('Idle1', TweenTime );
}

function TweenToLunge( float TweenTime )
{
	TweenAnim('Pounce', TweenTime );
}


// Play Anim Functions
function PlayAcquisitionIdle()
{
	PlayScowl();
}

function PlayStandingIdle()
{
	PlayIdle();
}

function PlayIdle()
{
	local float temp;

	temp = FRand();

	if ( temp < 0.95 )
		PlayIdle1();
	else
		PlayScowl();
}

function PlayIdle1()
{
	PlayAnim('Idle1', 1.5, 0.05 );
}

function PlayLyingDownIdle()
{
	local float temp;

	temp = FRand();

	if ( temp < 0.5 )
		PlayLayingIdle1();
	else if ( temp	< 0.10 )
		PlayLayingIdle2();
	else if ( temp < 0.15 )
		PlayLayingIdle3();
	else
		PlayLayingIdle4();
}

function PlayLayingIdle1()
{
	local float temp;

	temp = FRand();
	temp = FMin(temp, 0.4);

	PlayAnim('LyingIdle2', 1.0+temp, 0.05 );
}

function PlayLayingIdle2()
{
	local float temp;

	temp = FRand();
	temp = FMin(temp, 0.4);

	PlayAnim('LyingIdle2a', 1.0+temp, 0.05 );
}

function PlayLayingIdle3()
{
	local float temp;

	temp = FRand();
	temp = FMin(temp, 0.4);

	PlayAnim('LyingIdle2b', 1.0+temp, 0.05 );
}

function PlayLayingIdle4()
{
	local float temp;

	temp = FRand();
	temp = FMin(temp, 0.4);

	PlayAnim('LyingIdle3', 1.0+temp, 0.05 );
}

function PlayLayDown()
{
	PlayAnim('Liedown', 1.5, 0.05 );
}

function PlayGetUp()
{
	PlayAnim('GetUp', 1.5, 0.05 );
}

function PlayTurning()
{
	LoopAnim('TurnL', 1.5, 0.05 );
}

function PlayLunge()
{
	if ( FRand() < 0.30 )
		PlayAttacks();

	PlayAnim('Pounce', 1.5, 0.05 );
}

function PlayJumpDown()
{
	PlayAnim('Pounce', 1.5, 0.05 );
}

function PlayInAir()
{
	PlayAnim('JumpFly', 1.5, 0.05 );
}

function PlayLanding()
{
	PlayAnim('JumpLand', 1.5, 0.05);
}

function PlayWalking()
{
	LoopAnim('Walk', 1.5, 0.05, );
}

function PlayRunning()
{
	LoopAnim('Run', 1.5, 0.05, );
}

function PlayMeleeAttack()
{
	MeleeAttackTime = Level.TimeSeconds;
	PlayAnim('Bite', 1.5, 0.05);
}

function PlayMeleePounce()
{
	MeleeAttackTime = Level.TimeSeconds;
	PlayAnim('Pounce', 1.5, 0.05);
}

function PlayMeleeBite()
{
	MeleeAttackTime = Level.TimeSeconds;
	PlayAnim('Bite', 1.5, 0.05);
}

function PlayCharging()
{
	PlayAnim('Charge', 1.5, 0.05);
}

function PlayScowl()
{

	PlayAnim('Roar', 1.5, 0.05);
}

function PlayDying(name DamageType, vector HitLoc)
{
	local float temp;

	temp = FRand();

	PlayHits();

	if ( temp < 0.50 )
		PlayAnim('Death1', 1.5, 0.05 );
	else
		PlayAnim('Death2', 1.5, 0.05 );
}

function PlayFrontHit()
{
	PlayAnim('Hit1', 1.5, 0.05 );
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
	LoopAnim('Charge', 1.5, 0.05, );
}

function PlayTurnRight()
{
	LoopAnim('TurnR', 1.5, 0.05 );
}

function PlayTurnLeft()
{
	LoopAnim('TurnL', 1.5, 0.05 );
}

function LoopDragPrey()
{
	LoopAnim('DragPrey', 1.2, 0.05);
}

function PlayBitePrey()
{
	PlayAnim('BitePrye', 1.5, 0.05);
}

function PlayFeedPrey()
{
	local float temp;

	temp = Frand();
	temp = FMin(temp, 0.5);

	PlayAnim('FeedPrey', 1.0+temp, 0.05);
}

function PlayRecover()
{
	PlayAnim('Recovery', 1.5, 0.05);
}

//=============================================================================
//	General Functions
//=============================================================================
function PostBeginPlay()
{
	Super.PostBeginPlay();

	SetGroundSpeed = GroundSpeed;

	GetSounds();

	bFoundPlayer = FALSE;
	bFoundPrey = FALSE;

	bBegunToAttack = FALSE;

}

function PreSetMovement()
{
	bCanWalk = TRUE;
	bCanSwim = FALSE;
	bCanFly = FALSE;
	MinHitWall = -0.6;
	bCanOpenDoors = FALSE;
	bCanDoSpecial = FALSE;
}


function GetSounds()
{
	local int x;

	for ( x = 0; x < 4; x++ )
	{
		if ( FootSteps[x].sSound == None )
		{
			FootSteps[x].sSound = FSteps[x];
			FootSteps[x].sVolume = 1.0;
			FootSteps[x].sRadius = 1024;
			FootSteps[x].sSlot = SLOT_None;
			FootSteps[x].sPitch = 1.0;
			FootSteps[x].bNoOverride = FALSE;
		}

		if ( RunSteps[x].sSound == None )
		{
			RunSteps[x].sSound = RSteps[x];
			RunSteps[x].sVolume = 1.0;
			RunSteps[x].sRadius = 1024;
			RunSteps[x].sSlot = SLOT_None;
			RunSteps[x].sPitch = 1.0;
			RunSteps[x].bNoOverride = FALSE;
		}

		if ( HitSounds[x].sSound == None )
		{
			HitSounds[x].sSound = HitSound;
			HitSounds[x].sVolume = 1.0;
			HitSounds[x].sRadius = 1024;
			HitSounds[x].sSlot = SLOT_None;
			HitSounds[x].sPitch = 1.0;
			HitSounds[x].bNoOverride = FALSE;
		}
	}

	For ( x = 0; x < 2; x++ )
	{

		if ( AttackSounds[x].sSound == None )
		{
			AttackSounds[x].sSound = Attacks[x];
			AttackSounds[x].sVolume = 1.0;
			AttackSounds[x].sRadius = 1024;
			AttackSounds[x].sSlot = SLOT_None;
			AttackSounds[x].sPitch = 1.0;
			AttackSounds[x].bNoOverride = FALSE;
		}
	}

	for ( x = 0; x < 3; x++ )
	{
		if ( RoarSounds[x].sSound == None )
		{
			RoarSounds[x].sSound = Roars[x];
			RoarSounds[x].sVolume = 1.0;
			RoarSounds[x].sRadius = 1024;
			RoarSounds[x].sSlot = SLOT_None;
			RoarSounds[x].sPitch = 1.0;
			RoarSounds[x].bNoOverride = FALSE;
		}
	}
}	

function JumpOffPawn()
{
	Velocity += 60 * VRand();
	Velocity.Z = 20;
	SetPhysics(PHYS_Falling);
}


function BiteAtEnemy()
{
	local vector	projstart;
	local rotator	rotation;

	C3DGetAttachPtCoords( 'BitePoint', ProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'BitePoint';
	CTV_MeleeProjectile(MeleeProjectile).DamType = 'Torn';
	CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = BiteDamage;
	CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = BiteMomentum;
	CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;

}


function MissedBiteAtEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();
}


// reset state, goes back to what this creature was doing
function ChooseNextState()
{
	bIsAttacking = FALSE;
	bBeenAttacked = FALSE;
	Enemy = None;

	if ( VSize(Self.Location - StartingLocation) > 512 )
	{
		GotoState('GoHome','Begin');
		return;
	}
	
	switch ( Orders )
	{
		case Idle:
			GotoState('Idle','Begin');
			return;
		case Patroling:
			GotoState('Patroling','Begin');
			return;
	}

	GotoState('Wait','Begin');

}

// returns true to indicate that an enemy has been chosen
function bool DeterminePrey()
{
	Local int	x;
	Local Actor A;
	Local ActorListEntry aLE;

	if ( !DetermineEnemy() )
	{
		if ( PreyCreature != None )
		{
			ForEach ListActors(class'Actor', A, aLe, self)
			{
				if ( aLE.Item != None )
				{
					if ( aLE.Item.Class == PreyCreature )
					{
						//log("CAI-Lion : DeterminePrey(), Found Prey");
						Prey = ALE.Item;
						NextState = 'AttackPrey';
						Nextlabel = 'Begin';
						return(TRUE);
					}
				}
			}
		}
	}
	else
	{
		//log("CAI-Lion : DeterminePrey(), Found a Player");
		NextState = 'AcquiredPlayer';
		NextLabel = 'Begin';
		return(TRUE);
	}

	//log("CAI-Lion : DeterminePrey(), Did not find any enemies");

	//DEBUG
	//log("CAI-Lion : DeterminePrey ........................................."$self);
//	for ( x = 0; x<10; x++ )
		//log("CAI-Lion : ActorList["$x$"].Item = "$ActorList[x].Item);
	//log("CAI-Lion : DeterminePrey ........................................."$self);

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ZoneChange
//	Purpose:		Global way of handling ZoneChange event
//	Parameters:		NewZone, the newzone which is being entered
//	Return Val:		none
//	Date:			9/13/00
//	Version:		1.0
//	Note:			Non-Agro Tick event
////////////////////////////////////////////////////////////////////////////////////
Event ZoneChange( ZoneInfo NewZone )
{
	local vector DeathLoc;


	if ( NewZone.bWaterZone )
	{
//		if ( NewZone.bPainZone ) // drowning or lava, both result in death
//		{
			if ( NewZone.EntrySound != None )
				PlaySound(NewZone.EntrySound, SLOT_None, 0.7);
			Self.Health = 0;
			DeathLoc = Self.Location;
			DeathLoc = Self.Location + Vector(Self.Rotation * 10);
			PlayDying('Lava', DeathLoc);
			GotoState('Dying','Begin');
			return;
//		}
	}
}


//=====================================================================================================
//
//									   Non-Aggro
//										States
//
//=====================================================================================================
//*******************************************************************************
//	Idle
//*******************************************************************************
State Idle
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Idle:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = 0.15 * SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Idle:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Idle:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Lion : TakeHit, I (" $self $") Took Damage ");
		if ( InstigatedBy.IsA('PlayerPawn') )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Attack';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Idle';	// if it wasn't the player who attacked me, I must reaquire
			Nextlabel = 'Begin';
		}
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Idle:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		if ( Other.Class == PreyCreature && !bIdleTillPlayer )
		{
			Prey = Other;
			GotoState('AttackPrey','Begin');
		}

		if ( Other.IsA('PlayerPawn') )
		{
			Enemy = Pawn(Other);
			GotoState('AcquiredPlayer','Begin');
		}

		// fell through
		GotoState('Idle','Turn');
	}

	//-----------------------------------------------------------------------------
	//	Idle:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DeterminePrey() || CheckAwarenessRadius() )
		{
			GotoState(NextState,NextLabel);
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Idle:PickWanderTarget
	//-----------------------------------------------------------------------------
	function bool PickWanderTarget()
	{
		local NavigationPoint NavP;
		local NavigationPoint NavPoints[10];
		local int			  NavPointCount;
		local int			  NavPointChoice;

		NavPointCount = 0;

		// gather up 10 nav points that the creature can go to
//		foreach RadiusActors( class'NavigationPoint', NavP, WanderRadius )
		foreach RadiusPathNodes( class'NavigationPoint', NavP, WanderRadius, Self.Location )
		{
			if ( ActorReachable(NavP) )
			{
				if ( NavPointCount < 10 )
				{
					NavPoints[NavPointCount] = NavP;
					NavPointCount++;
				}
			}
		}


		// randomly pick one of these nav points, if none were found just pick a rand destination
		if ( NavPointCount > 0 )
		{
			NavPointChoice = Rand(NavPointCount);
			MoveTarget = NavPoints[NavPointChoice];
			Destination = NavPoints[NavPointChoice].Location;
			slog("CAI-Lion : Idle, PickWanderTarget(), picked a node to go to");
			return(TRUE);
		}

		return(FALSE);

//		else if ( !PickDestination() )
//		{
//			// if no random destination was reachable, try changing direction	
//			GotoState('Idle','Turn');
//		}
	}

	function bool PickDestination()
	{
		TurnDir = VRand() * (CollisionRadius*2);
		TurnDir.Z = 0;
		if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
			TurnDir *= -1;
		TurnDir = Normal(TurnDir);

		Destination = Location + (TurnDir*200);
		Destination.Z = Location.Z;
		if ( PointReachable(Destination) )
			return(TRUE);
		else
			return(FALSE);

	}

	//-----------------------------------------------------------------------------
	//	Idle:TestDestination
	//-----------------------------------------------------------------------------
	function bool TestDirection(vector dir, out vector pick)
	{
		local vector HitLocation, HitNormal, dist;
		local float minDist;
		local actor HitActor;

		minDist = FMin(100.0, 4*CollisionRadius);
		pick = dir * (minDist + (250 + 12 * CollisionRadius) * FRand());

		HitActor = Trace(HitLocation, HitNormal, Location + pick + 1.5 * CollisionRadius * dir , Location, FALSE);
		if (HitActor != None)
		{
			pick = HitLocation + (HitNormal - dir) * 2 * CollisionRadius;
			HitActor = Trace(HitLocation, HitNormal, pick , Location, FALSE);
			if (HitActor != None)
				return FALSE;
		}
		else
			pick = Location + pick;

		dist = pick - Location;
		if (Physics == PHYS_Walking)
			dist.Z = 0;

		return (VSize(dist) > minDist);
	}

	//-----------------------------------------------------------------------------
	//	Idle:PickDestination
	//-----------------------------------------------------------------------------
	function bool PickDestination2()
	{
		local vector pick, pickdir;
		local bool success;
		local float XY;

		slog("CAI-Lion : Idle, PickDestination(),   :"$Self);

		//Favor XY alignment
		XY = FRand();
		if (XY < 0.3)
		{
			pickdir.X = 1;
			pickdir.Y = 0;
		}
		else if (XY < 0.6)
		{
			pickdir.X = 0;
			pickdir.Y = 1;
		}
		else
		{
			pickdir.X = 2 * FRand() - 1;
			pickdir.Y = 2 * FRand() - 1;
		}
		if (Physics != PHYS_Walking)
		{
			pickdir.Z = 2 * FRand() - 1;
			pickdir = Normal(pickdir);
		}
		else
		{
			pickdir.Z = 0;
			if (XY >= 0.6)
				pickdir = Normal(pickdir);
		}

		// is our choice good ?
		success = TestDirection(pickdir, pick);

		if (!success)
		{
			// it was bad so try mirroring the direction
			success = TestDirection(-1 * pickdir, pick);
		}

		// did we pick a good destination ?
		if (success)
		{
			// set the new destination
			Destination = pick;
			return(TRUE);
		}
		else
		{
			// failed, go try a turn
			return(FALSE);
		}
	}

	//-----------------------------------------------------------------------------
	//	Idle:IsTherePreyAround
	//-----------------------------------------------------------------------------
	function bool IsTherePreyAround()
	{
		local int				x;
		local ActorListEntry	aLE;
		local Actor				A;
		
		bFoundPrey = FALSE;
		bFoundPlayer = FALSE;
		Prey = None;
		Enemy = None;

		ForEach ListActors( class'Actor', A, aLE, Self )
		{
			// ignore if blank entry
			if ( aLE.Item != None )
			{
				// only interested in things that this creature would attack
				if ( aLE.Item.class == PreyCreature )
				{
					bFoundPrey = TRUE;
					Prey = aLE.Item;
				}

				if ( aLE.Item.IsA('PlayerPawn') )
				{
					bFoundPlayer = TRUE;
					Enemy = Pawn(aLE.Item);
				}
			}
		}

		if ( bFoundPlayer || bFoundPrey )
			return(TRUE);
		else
			return ( FALSE );

	}

	//-----------------------------------------------------------------------------
	//	Idle:DetermineIdleAction
	//-----------------------------------------------------------------------------
	function DetermineIdleAction()
	{

		// there is nothing to attack
		
		// am I laying down or standing up
		if ( bLayingDown || GetAnimGroup(AnimSequence)=='LyingIdle' || (AnimSequence=='LyingIdle1' || AnimSequence=='LyingIdle2')  )
		{
			// I am laying down, now what to do
			// make sure that the creature stays lying down for at least 10 seconds
			if ( FRand() < 0.15 && (LayDownTime+10 < Level.TimeSeconds))
			{
				// stand up
				GotoState('Idle','StandUp');
				return;
			}
			else
			{
				// continue to lay down and idle
				GotoState('Idle','IdleLayingDown');
				return;
			}
			
		}
		else
		{
			// I am standing up, what to do
			if ( Frand() < 0.15 && !bIdleTillPlayer )
			{
				// I think I will wander about a little bit
				GotoState('Idle','Wander');
				return;
			}
			else if ( FRand() < 0.30 && (StandUpTime+10 < Level.TimeSeconds) )
			{
				// I think I will lay down for a bit now
				GotoState('Idle','LayDown');
				return;
			}
			else
			{
				// continue to idle standing up
				GotoState('Idle','IdleStandingUp');
				return;
			}			
		}
	}

Begin:
	dlog("CAI-Lion : Idle, Begin   :"$Self);

	bLayingDown = FALSE;
	
	Goto('DecideWhatToDo');

DecideWhatToDo:
	dlog("CAI-Lion : Idle, DecideWhatToDo   :"$Self);

	DetermineIdleAction();

LayDown:
	dlog("CAI-Lion : Idle, LayDown   :"$Self);

	// find out when the creature lays down
	LayDownTime = Level.TimeSeconds;
	bLayingDown = TRUE;

	PlayLayDown();
	FinishAnim();

	Goto('IdleLayingDown');

IdleLayingDown:
	dlog("CAI-Lion : Idle, IdleLayingDown   :"$Self);
	
	If ( !IsAnimating() )
		PlayLyingDownIdle();
	
	FinishAnim();
	Goto('DecideWhatToDo');

StandUp:
	dlog("CAI-Lion : Idle, StandUp   :"$Self);

	bLayingDown = FALSE;

	PlayGetUp();
	FinishAnim();

	Goto('IdleStandingUp');

IdleStandingUp:
	dlog("CAI-Lion : Idle, IdleStandingUp   :"$Self);
	
	If ( !IsAnimating() )
		PlayStandingIdle();
	
	FinishAnim();
	Goto('DecideWhatToDo');

Wander:
	dlog("CAI-Lion : Idle, Wander   :"$self);

	Acceleration = Vect(0,0,0);
	Goto('StartWander');

StartWander:
	dlog("CAI-Lion : Idle, StartWander   :"$self);

	if ( !PickWanderTarget() )
		Goto('StartWander2');

	if ( VSize(Destination - StartingLocation) > WanderRadius )
		Goto('GotToWanderTarget');

//	BroadCastMessage("Destination ="$Destination$"   Location="$Location);
	sLog("Destination ="$Destination$"   Location="$Location);

	PlayWalking();
	MoveToward(MoveTarget, GroundSpeed*WalkingSpeed);

	Goto('GotToWanderTarget');

StartWander2:
	dlog("CAI-Lion : Idle, StartWander   :"$self);

	if ( !PickDestination() )
		Goto('Turn');

	if ( VSize(Destination - StartingLocation) > WanderRadius )
		Goto('GotToWanderTarget');

//	BroadCastMessage("Destination ="$Destination$"   Location="$Location);
	sLog("Destination ="$Destination$"   Location="$Location);

	DestTarget = Destination;
	PlayWalking();
	MoveTo(DestTarget, GroundSpeed*WalkingSpeed);

	Goto('GotToWanderTarget');

Turn:
	dlog("CAI-Lion : Idle, Turn   :"$self);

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

	Goto('StartWander');

GotToWanderTarget:
	dlog("CAI-Lion : Idle, GotToWanderTarget   :"$self);

	Goto('DecideWhatToDo');

Done:

}


//*******************************************************************************
//	Wait
//*******************************************************************************
State() Wait
{
ignores	Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;


	//-----------------------------------------------------------------------------
	//	Wait:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Lion : TakeHit, I (" $self $") Took Damage ");
		if ( InstigatedBy.IsA('PlayerPawn') )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Attack';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Idle';	// if it wasn't the player who attacked me, I must reaquire
			Nextlabel = 'Begin';
		}
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Wait:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DeterminePrey() || CheckAwarenessRadius() )
		{
			GotoState(NextState,Nextlabel);
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Wait:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		if ( Other.Class == PreyCreature )
		{
			Prey = Other;
			GotoState('AttackPrey','Begin');
		}

		if ( Other.IsA('PlayerPawn') )
		{
			Enemy = Pawn(Other);
			GotoState('AcquiredPlayer','Begin');
		}

		// fell through
		GotoState('Wait','Begin');
	}

Begin:
	dlog("CAI-Lion : Wait, Begin   :"$Self);
	
	if ( !IsAnimating() )
		PlayIdle();
	
	FinishAnim();

	Goto('Begin');
}


//=====================================================================================================
//
//									    Aggro
//										States
//
//=====================================================================================================
//*******************************************************************************
//	AcquiredPlayer
//*******************************************************************************
State AcquiredPlayer
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	AcquiredPlayer:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Lion : TakeHit, I (" $self $") Took Damage ");
		NextState = 'Attack';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	AcquiredPlayer:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		slog("CAI-Lion : AcquiredPlayer, Tick()  :"$Self);
		if ( bStraightMoving )
		{
			slog("CAI-Lion : AcquiredPlayer, Tick()  bStraightMoving  :"$Self);
			if ( !ActorReachable(Enemy) )
			{
				dlog("CAI-Lion : AcquiredPlayer, Tick(),  bStraightMoving & EnemyNotReachable");
				GotoState('AcquiredPlayer','TestAcquisitionTime');
			}

			if ( VSize(Enemy.Location - Location) < AggressionRadiusMin )
			{
				dlog("CAI-Lion : AcquiredPlayer, Tick(),  bStraightMoving & WithinAggressionRadiusMin");
				GotoState('AcquiredPlayer','TestAcquisitionTime');
			}
		}
	}


Begin:
	dlog("CAI-Lion : AcquiredPlayer, Begin   :"$Self);

	bStraightMoving = FALSE;
	Acceleration = Vect(0,0,0);
	AcquirePlayerTime = Level.TimeSeconds;

StartAcquisition:
	dlog("CAI-Lion : AcquiredPlayer, StartAcquisition   :"$Self);

	if ( GetAnimGroup(AnimSequence)=='LyingIdle' || (AnimSequence=='LyingIdle1' || AnimSequence=='LyingIdle2') )
	{
		PlayGetUp();
		FinishAnim();
	}

	if ( !ValidEnemy() )
		ChooseNextState();

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();

	// only roar if player is far away
	if ( VSize( Enemy.Location - Location ) > FirstScowlRange )
	{
		PlayScowl();
		FinishAnim();
	}

	if ( bAlarmRunner )
	{
		NextState = '';
		NextLabel = '';
		GotoState('Sequence','Begin');
	}

TestAcquisitionTime:
	dlog("CAI-Lion : AcquiredPlayer, TestAcquisitionTime   :"$Self);

//	BroadCastMessage("AcquirePlayerTime ="$AcquirePlayerTime$"   Level.TimeSeconds="$Level.TimeSeconds);
//	//log("AcquirePlayerTime ="$AcquirePlayerTime$"   Level.TimeSeconds="$Level.TimeSeconds);
	
	bStraightMoving = FALSE;
	sleep(0.01);
	
	if ( AcquirePlayerTime + TimeToStalkPlayer < Level.TimeSeconds )
		GotoState('Attack','Begin');
	else
		Goto('DetermineAction');

DetermineAction:
	dlog("CAI-Lion : AcquiredPlayer, DetermineAction   :"$Self);

	Acceleration = Vect(0,0,0);

	// I am within the magic range?
	if ( VSize(Enemy.Location - Location ) > AggressionRadiusMax || !CanTraceEnemy() )
	{
		Goto('GetWithInRange');
	}

	if ( FRand() < 0.70 )
		Goto('Wait');
	else
		Goto('Pace');

Wait:
	dlog("CAI-Lion : AcquiredPlayer, Wait   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();

	if ( !IsAnimating() )
		PlayAcquisitionIdle();

	FinishAnim();

	//loop back
	Goto('TestAcquisitionTime');

Pace:
	dlog("CAI-Lion : AcquiredPlayer, Pace   :"$Self);

	//<NOTE> no pace at the moment, just go to wait

	Goto('Wait');

GetWithInRange:
	dlog("CAI-Lion : AcquiredPlayer, GetWithInRange   :"$Self);

	bStraightMoving = FALSE;

	if ( ActorReachable(Enemy) )
		Goto('StraightMoving');
	else
		Goto('NavigateToPlayer');

StraightMoving:
	dlog("CAI-Lion : AcquiredPlayer, StraightMoving   :"$Self);

	bStraightMoving = TRUE;

	PlayWalking();
	MoveToward(Enemy, GroundSpeed*WalkingSpeed);

	Goto('TestAcquisitionTime');

NavigateToPlayer:
	dlog("CAI-Lion : AcquiredPlayer, NavigateToPlayer   :"$self);

	if ( !FindReachableNodeNearActor(Enemy) )
		Goto('Wait');
	else
		Goto('StartNavigation');

StartNavigation:
	dlog("CAI-Lion : AcquiredPlayer, StartNavigation   :"$self);

	if ( MoveTarget == OrderObject )
	{
		//log("CAI-Lion : AcquiredPlayer, StartNavigation  - Reached Orderobject(MoveTarget=Orderobject)   :"$self);
		Goto('TestAcquisitionTime');
	}

	MoveTarget = FindPathToward(Orderobject);
	if ( MoveTarget == None )
	{
		//log("CAI-Lion : AcquiredPlayer, StartNavigation - NoPath");
		sleep(0.01);
		GotoState('Idle','Begin');
	}
	else
		Goto('Moving');

Moving:
	dlog("CAI-Lion : AcquiredPlayer, Moving   :"$self);
	
	PlayWalking();
	MoveToward(MoveTarget, GroundSpeed*WalkingSpeed );

	Goto('StartNavigation');
}


//*******************************************************************************
//	AttackPrey
//*******************************************************************************
State AttackPrey
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	AttackPrey:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Lion : TakeHit, I (" $self $") Took Damage ");
		if ( InstigatedBy.IsA('PlayerPawn') )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Attack';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Idle';	// if it wasn't the player who attacked me, I must reaquire
			Nextlabel = 'Begin';
		}
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	AttackPrey:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( AnimSequence == 'DragPrey' )
			UpdatePreyLocation();

		if ( AnimSequence == 'FeedPrey' )
		{
			if ( AnimFrame < 0.20 )
			{
				UpdatePreyLocation();
			}
			else
			{
				// drop the prey out of it's mouth
				Prey.SetPhysics(PHYS_Falling);
			}
		}
				
		ScanForObjects();
		if ( DeterminePrey() )
		{
			if ( NextState != 'AttackPrey' )
			{
				GotoState(NextState,NextLabel);
				return;
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	AttackPrey:DetermineDragLocation
	//-----------------------------------------------------------------------------
	function bool DetermineDragLocation()
	{
		local rotator	Back;
		local vector	dragSpot;
		local int		dragDistance, temp;

		Back = Self.Rotation*-1;
		temp = Rand(200);
		dragDistance = Max(temp, 100);
		dragSpot = Location + (Vector(Back)*float(dragDistance));
		if ( PointReachable(dragSpot) )
		{
			Destination = DragSpot;
			return(TRUE);
		}

		return(FALSE);
		
	}

	//-----------------------------------------------------------------------------
	//	AttackPrey:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local float		temp;

		temp = Frand();

		if ( temp <= 0.33 )
		{
			GotoState('AttackPrey','DragPrey');
			return;
		}
		else if ( temp > 0.33 && temp <= 0.66 )
		{
			GotoState('AttackPrey','BitePrey');
			return;
		}
		else if ( temp > 0.66 && temp <= 0.90 )
		{
			GotoState('AttackPrey','FeedPrey');
			return;
		}
		else
			GotoState('AttackPrey','Idle');
	}

	//-----------------------------------------------------------------------------
	//	AttackPrey:AdjustPreyLocation
	//-----------------------------------------------------------------------------
	function vector AdjustPreyLocation()
	{
		local vector temp;

		temp = prey.Location;
		temp.z = self.Location.Z;

		return(temp);
	}

	//-----------------------------------------------------------------------------
	//	AttackPrey:UpdatePreyLocation
	//-----------------------------------------------------------------------------
	function UpdatePreyLocation()
	{
		local Vector	ProjStart;
		local Rotator	Rotation;

		C3DGetAttachPtCoords( 'BitePoint', ProjStart, Rotation );

		Prey.SetLocation( ProjStart );
	}

Begin:
	dlog("CAI-Lion : AttackPrey, Begin    :"$self);

	TurnTo(AdjustPreyLocation());

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.08);

DetermineDistance:
	dlog("CAI-Lion : AttackPrey, DetermineDistance    :"$self);

	if ( ActorReachAble(Prey) )
		Goto('Travel');
	else
		ChooseNextState();		

Travel:
	dlog("CAI-Lion : AttackPrey, Travel    :"$self);

	PlayWalking();
	MoveToward(Prey, GroundSpeed*WalkingSpeed);

	Goto('WhatToDo');

WhatToDo:
	dlog("CAI-Lion : AttackPrey, WhatToDo    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	DetermineAction();

DragPrey:
	dlog("CAI-Lion : AttackPrey, DragPrey    :"$self);

	// determine where to drag
	if ( !DetermineDragLocation() )
		Goto('Idle');
	
	// start the anim
	LoopDragPrey();

	// move the prey
	UpdatePreyLocation();

	// move the Raptor
	StrafeFacing(Destination, Prey);

	// drop the prey out of it's mouth
	Prey.SetPhysics(PHYS_Falling);

	Goto('BitePrey');

BitePrey:
	dlog("CAI-Lion : AttackPrey, BitePrey    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	PlayBitePrey();
	FinishAnim();

	Goto('FeedPrey');

FeedPrey:
	dlog("CAI-Lion : AttackPrey, FeedPrey    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	// move the prey
	UpdatePreyLocation();

	PlayFeedPrey();
	FinishAnim();

	Goto('WhatToDo');

Idle:
	dlog("CAI-Lion : AttackPrey, Idle    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	PlayIdle();
	FinishAnim();

	Goto('WhatToDo');
}


//*******************************************************************************
//	Charging
//*******************************************************************************
State Charging
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Charging:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bCanJump = TRUE;
		bAvoidLedges = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Charging:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		bCanJump = TRUE;
		Disable('Timer');
	}

	//-----------------------------------------------------------------------------
	//	Charging:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy && Physics == PHYS_Falling )
		{
			slog("CAI-Lion : Charging, Bump() - Bumped into Enemy");
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('Melee','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		slog("CAI-Lion : Charging, MayFall()   :"$Self);
		if ( ActorReachable(Enemy) )
			bCanjump = TRUE;
		else
		{
			bCanJump = FALSE;
			GotoState('Attack','NavigateToEnemy');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('Charging','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	Charging:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Charging','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Charging:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		local bool bAlreadyDead;
		local int actualDamage;

		if (InstigatedBy == Self )	
			return;

		//log(self@"take damage in state"@GetStateName());	
		bAlreadyDead = (Health <= 0);

		if (Physics == PHYS_None)
			SetMovementPhysics();

		momentum = momentum/Mass;
		momentum.Z = 0;
//		AddVelocity( momentum );

		// if it's already dead, we shouldn't be in this state
		if ( bAlreadyDead )
		{
			GotoState('Dying');
			return;
		}

		if ( InstigatedBy.IsA('Pawn') )
			actualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));
		
		Health -= actualDamage;

		if ( bAlreadyDead || Health < 0)
		{
			// the creature didn't make it.....
			GotoState('Dying','Begin');
			return;
		}
		if ( VSize(Momentum) > 500 )
		{
			NextState = 'Attack';
			NextLabel = 'WhatToDo';
			GotoState('TakeHit','Begin');
			return;
		}
		else
		{
			PlayHits();
			return;
		}
	}


	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float DistToEnemy;

		if ( !ValidEnemy() )
		{
			ChooseNextState();
			return;
		}
		
		if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
		{
			GotoState('Waiting','Begin');
			return;
		}
		
		if ( Enemy.Region.Zone.bWaterZone )
		{
			//log("The player entered the water");
			GotoState('PlayerInWater','Begin');
			return;
		}

		DistToEnemy = VSize(Enemy.Location - Location);
		if ( CheckMeleeRange(DistToEnemy) )
		{
			NextState = 'Attack';
			NextLabel = 'WhatToDo';
			GotoState('Melee','Begin');
			return;
		}

		if ( bHasLunge )
		{
			if ( (DistToEnemy < LungeRange) && (DistToEnemy > (0.40*LungeRange)) )
			{
				if ( VSize(Self.Velocity) > (0.35*GroundSpeed) )
				{
					GotoState('Lunge','Begin');
					return;
				}
			}
		}

		if ( !ActorReachable(Enemy) )
		{
			GotoState('Attack','NavigateToEnemy');
			return;
		}
	}


	//-----------------------------------------------------------------------------
	//	Charging:Timer
	//-----------------------------------------------------------------------------
	Function Timer( )
	{
		local float distToEnemy;

		// see if I can still get to the enemy
		if ( !ActorReachable(Enemy) )
		{
			if ( bIsAttacking )
				GotoState('Attack','Begin');
			else
				GotoState('Acquisition','Begin');
			return;
		}

		GotoState('Charging','Moving');
	}


Begin:
	dlog("CAI-Lion : Charging, Begin   :"$self);

	if ( !ValidEnemy() )
		ChooseNextState();
	
	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);

	SetTimer(0.3, TRUE);


Moving:
	dlog("CAI-Lion : Charging, Moving   :"$self);

	bCanJump = FALSE;
	if ( !ActorReachable(Enemy) )
	{
		bCanJump = TRUE;
		GotoState('Attack','NavigateToEnemy');
	}

	LoopCharging();

ChargeMove:
	dlog("CAI-Lion : Charging, ChargeMove  :"$Self);
	
	MoveToward(Enemy);

	Goto('Moving');

Jumped:
	dlog("CAI-Lion : Charging, Jumped   :"$self);

	if ( VSize( Velocity ) < (0.2*SetGroundSpeed) )
		Velocity = Vector(Rotation)*(0.2*SetGroundSpeed);
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	WaitForLanding();

Landed:
	dlog("CAI-Lion : Charging, Landed   :"$self);

	PlayLanding();
	FinishAnim();

	Goto('Moving');
}




//*******************************************************************************
//	PlayerInWater
//*******************************************************************************
State PlayerInWater
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	PlayerInWater:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Lion : TakeHit, I (" $self $") Took Damage ");
		NextState = 'PlayerInWater';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	PlayerInWater:Tick
	//-----------------------------------------------------------------------------
	Function Tick( float DeltaTime )
	{
		if ( !Enemy.Region.Zone.bWaterZone )
			GotoState('Attack','Begin');
	}

	//-----------------------------------------------------------------------------
	//	PlayerInWater:DecideWhatToDo
	//-----------------------------------------------------------------------------
	Function DecideWhatToDo()
	{
		GotoState('PlayerInWater','Roar');
	}
	
Begin:
	dlog("CAI-Lion : PlayerInWater, Begin  :"$Self);
//	BroadCastMessage("PlayerInWater");

	Acceleration = Vect(0,0,0);
	
	PlayAcquisitionIdle();
	FinishAnim();

	Goto('DetermineWhatToDo');

DetermineWhatToDo:
	dlog("CAI-Lion : PlayerInWater, DetermineWhatToDo   :"$Self);

	DecideWhatToDo();

PaceLeft:
	dlog("CAI-Lion : PlayerInWater, FaceLeft   :"$Self);

PaceRight:
	dlog("CAI-Lion : PlayerInWater, FaceRight   :"$Self);

Roar:
	dlog("CAI-Lion : DetermineWhatToDo   :"$Self);

	PlayAcquisitionIdle();
	FinishAnim();

	Goto('DetermineWhatToDo');

}




//*******************************************************************************
//	PlayWithKill
//*******************************************************************************
State PlayWithKill
{
Begin:
}



//=====================================================================================================
//
//										Default
//										Values
//
//=====================================================================================================
