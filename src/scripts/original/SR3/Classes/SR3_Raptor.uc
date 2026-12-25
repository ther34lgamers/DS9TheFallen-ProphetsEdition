
//=============================================================================
//
// SR3_Raptor.
//
//=============================================================================

class SR3_Raptor expands DS9_CreatureAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
//MODEL DATA
#exec MESH C3DIMPORT MESH=SR3_Raptor C3DFILE=MODELS\SR3_Raptor.c3d

//ANIMATION TRIGGERS
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Bite1		TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Bite1		TIME=0.90	FUNCTION=MissedBiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Bite2		TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Bite2		TIME=0.90	FUNCTION=MissedBiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Bite3		TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Bite3		TIME=0.90	FUNCTION=MissedBiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=ProwlC		TIME=0.25	FUNCTION=PlayFootSteps		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=ProwlC		TIME=0.75	FUNCTION=PlayFootSteps	
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Charge		TIME=0.25	FUNCTION=PlayRunSteps		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Charge		TIME=0.75	FUNCTION=PlayRunSteps		
#exec MESH NOTIFY MESH=SR3_Raptor	SEQ=Roar		TIME=0.27	FUNCTION=PlayRoars

//AUDIO
#exec AUDIO IMPORT NAME=Hit1		FILE=sounds\Raptor_Hit_1.wav
#exec AUDIO IMPORT NAME=Alert1		FILE=sounds\Raptor_Alert_1.wav
#exec AUDIO IMPORT NAME=Run1		FILE=sounds\Raptor_Run_1.wav
#exec AUDIO IMPORT NAME=Run2		FILE=sounds\Raptor_Run_2.wav
#exec AUDIO IMPORT NAME=Foot1		FILE=sounds\Raptor_Ft_1.wav
#exec AUDIO IMPORT NAME=Foot2		FILE=sounds\Raptor_Ft_2.wav
#exec AUDIO IMPORT NAME=Roar1		FILE=sounds\Raptor_Charge_1.wav
#exec AUDIO IMPORT NAME=Roar2		FILE=sounds\Raptor_Anger_1.wav
#exec AUDIO IMPORT NAME=Death		FILE=sounds\Raptor_Death_1.wav
#exec AUDIO IMPORT NAME=BitePrey	FILE=sounds\Raptor_Bite_Prey.wav
#exec AUDIO IMPORT NAME=Idle		FILE=sounds\Raptor_idle_brthing.wav


//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
var(SR3Raptor)	class<Actor>	PreyCreature;
	
// used by Idle state
Var				bool			bFoundPlayer;
Var				bool			bFoundPrey;
Var				bool			bLayingDown;
Var				float			LayDownTime;
Var				float			StandUpTime;
Var				int				LastIdleAnim;


// used by AcquiredPlayer State
Var				bool			bStraightMoving;
Var				float			AcquirePlayerTime;

// used by Attack State
var				bool			bBegunToAttack;
var				bool			bPursuing;

// used by AttackPrey state
var				float			DragSpeed;
var				bool			bNoDrag;

var				Actor			Prey;

Var(SR3Raptor)	float			AggressionRadiusMax;
Var(SR3Raptor)	float			AggressionRadiusMin;
Var(SR3Raptor)	float			FirstScowlRange;
Var(SR3Raptor)	float			AttackChance;
Var(SR3Raptor)  bool			bNoDragTillTrigger;

Var(AI_Combat)	float			TimeToStalkPlayer;

var				Sound			EatPreySound;
var				Sound			DeathSound;
var				Sound			BitePreySound;
var				Sound			IdleSound;
var				Sound			RoarSound[2];
var				Sound			FootStepSound[2];
var				Sound			RunSound[2];
var				Sound			AlertSound;
var				Sound			HitSound;

var				float			LostLosTime;		// used by agitatedwait state


//=============================================================================
//
//	Functions
//
//=============================================================================
//=============================================================================
//	Animation Functions
//=============================================================================

// Tween Anim Functions
function TweenToRunning( float TweenTime )
{
	TweenAnim('Charge', TweenTime );
}

function TweenToWalking( float TweenTime )
{
	TweenAnim('ProwlC', TweenTime );
}

function TweenToAcquire( float TweenTime )
{
	TweenAnim('Idle3', TweenTime );
}

function TweenToRangeAttack( float TweenTime )
{
	slog("Called Dummy SR3Raptor Function - TweenToRangeAttack");
	Error("Dummy Function Call");	
}

function TweenToMeleeAttack( float TweenTime )
{
	TweenAnim('Bite1', TweenTime );
}

function TweenToFighter( float TweenTime )
{
	TweenAnim('Idle3', TweenTime );
}

function TweenToLunge( float TweenTime )
{
	TweenAnim('Pounce', TweenTime );
}


// Play Anim Functions
function PlayLyingDownIdle()
{
	local float temp;

	// handle laying down idle
	temp = FRand();

	if ( temp < 0.20 )
		PlayIdleSounds();

	if ( temp < 0.45 )
		PlayLayingIdle1();
	else if ( temp < 0.90 )
		PlayLayingIdle2();
	else
		PlayLayingIdle3();
}

function PlaySwimming()
{
	LoopAnim('Swim', 1.5, 0.05);
}

function PlayAcquisitionIdle()
{
	PlayIdle3();
}

function PlayStandingIdle()
{
	PlayIdle();
}

function PlayIdle()
{
	local float temp;

	// handle idle standing only
	temp = FRand();

	if ( temp < 0.20 )
		PlayIdleSounds();

	if ( temp < 0.33 )
	{
		if ( LastIdleAnim != 1 )
		{
			LastIdleAnim = 1;
			PlayIdle1();
		}
		else
		{
			LastIdleAnim = 2;
			PlayIdle2();
		}
	}
	else if ( temp < 0.66 )
	{
		if ( LastIdleAnim != 2 )
		{
			LastIdleAnim = 2;
			PlayIdle2();
		}
		else
		{
			LastIdleAnim = 1;
			PlayIdle1();
		}
	}
	else
		PlayIdle3();
}

function PlayIdle1()
{
	local float temp;

	temp = FRand();
	PlayAnim('Idle1', 1.0+temp, 0.05 );
}

function PlayIdle2()
{
	local float temp;

	temp = FRand();
	PlayAnim('Idle2', 1.0+temp, 0.05 );
}

function PlayIdle3()
{
	local float temp;

	PlayAnim('Idle3', 1.0, 0.05 );
}

function PlayLayingIdle1()
{
	PlayAnim('LyingIdle1', 1.5, 0.05 );
}

function PlayLayingIdle2()
{
	PlayAnim('LyingIdle2', 1.5, 0.05 );
}

function PlayLayingIdle3()
{
	PlayAnim('LyingIdle3', 1.5, 0.05 );
}

function PlayLayDown()
{
	PlayAnim('LieDown', 1.5, 0.05 );
}

function PlayGetUp()
{
	PlayAnim('GetUp', 1.5, 0.05 );
}

function PlayTurning()
{
//	PlayAnim('TurnL', 1.5, 0.05 );
	LoopAnim('TurnL', 1.5, 0.05 );
}

function PlayScurrying()
{
	LoopAnim('ProwlC', 1.5, 0.05, );
}

function PlayLunge()
{
	local int x;

	x = Rand(2);

	if ( FRand() < 0.60 )
		PlaySound(AlertSound, SLOT_None, 1.0 );

	PlayAnim('Pounce', 1.5, 0.05 );
}

function PlayJump()
{
	PlayAnim('JumpUp', 1.5, 0.05 );
}

function PlayJumpDown()
{
	PlayAnim('JumpUp', 1.5, 0.05 );
}

function PlayInAir()
{
	PlayAnim('JumpFly', 1.5, 0.05 );
}

function PlayLanding()
{
	PlayAnim('JumpDown', 1.5, 0.05 );
}

function PlayWalking()
{
	LoopAnim('ProwlC', 1.0, 0.05, );
}

function PlayRunning()
{
	LoopAnim('Charge', 1.5, 0.05, );
}

function PlayMeleeAttack()
{
	local float	temp;

	temp = FRand();

	if ( temp < 0.10 )
		PlayAttacks();

	if ( temp < 0.33 )
		PlayMeleeBite1();
	else if ((temp >= 0.33) && (temp <= 0.66))
		PlayMeleeBite2();
	else
		PlayMeleeBite3();
}

function PlayMeleePounce()
{
	PlayAnim('Pounce', 1.5, 0.05);
}

function PlayMeleeBite1()
{
	PlayAnim('Bite1', 1.5, 0.05);
}

function PlayMeleeBite2()
{
	PlayAnim('Bite2', 1.5, 0.05);
}

function PlayMeleeBite3()
{
	PlayAnim('Bite3', 1.5, 0.05);
}

function PlayCharging()
{
	PlayAnim('Charge', 1.5, 0.05);
}

function PlayScowl()
{
	local int x;

	x = Rand(2);

	PlayAnim('Roar', 1.5, 0.05);
}

function PlayDying(name DamageType, vector HitLoc)
{
	PlaySound(DeathSound, SLOT_None, 1.0);
	PlayAnim('Death', 1.5, 0.05 );
}

function PlayFrontHit()
{
	PlayAnim('Recoil1', 1.5, 0.05 );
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
	LoopAnim('Charge', 1.5 );
}

function PlayTurnRight()
{
	LoopAnim('TurnR', 4.5, 0.05 );
}

function PlayTurnLeft()
{
	LoopAnim('TurnL', 4.5, 0.05 );
}

function LoopDragPrey()
{
	LoopAnim('DragPrey', 1.2, 0.05);
}

function PlayBitePrey()
{
	PlaySound(BitePreySound, SLOT_None, 1.0);
	PlayAnim('BitePrey', 1.5, 0.05);
}

function PlayFeedPrey()
{
	local float temp;

	temp = Frand();
	temp = FMin(temp, 0.5);

	PlaySound(EatPreySound, SLOT_None, 1.0);
	PlayAnim('FeedPrey', 1.0+temp, 0.05);
}

function PlayRecover()
{	
	PlayAnim('Recovery', 1.5, 0.05);	
}


//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Super.PostBeginPlay();

	SetGroundSpeed = GroundSpeed;
	LastIdleAnim = -1;
	bBegunToAttack = FALSE;
	if ( bNoDragTillTrigger )
		bNoDrag = TRUE;
}


//=============================================================================
//	General Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		PreSetMovement
//	Purpose:		Sets the pawns movement flags, specific for SR3 Raptor
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PreSetMovement()
{
	bCanWalk = TRUE;
	bCanSwim = FALSE;
	bCanFly = FALSE;
	MinHitWall = -0.6;
	bCanOpenDoors = FALSE;
	bCanDoSpecial = FALSE;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseNextState
//	Purpose:		General way of choosing the AI's next state, causes
//					the AI to go to that state
//	Parameters:		None
//	Return Val:		None
//	Date:			5/3/99
//	Version:		1.0
//	Note:			reset state, goes back to what this creature was doing
////////////////////////////////////////////////////////////////////////////////////
function ChooseNextState()
{
	bIsAttacking = FALSE;
	bBeenAttacked = FALSE;
	Enemy = None;
	Prey = None;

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
		case Waiter:
			GotoState('Wait','Begin');
			return;
	}

	slog("CAI-Rap : ChooseNextState - Fell through to default - Idle    :"$Self);
	GotoState('Idle','Begin');

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DeterminePrey
//	Purpose:		General function for determining if there is an enemy that this pawn is aware about
//	Parameters:		None
//	Return Val:		bool - an enemy was found or not
//	Date:			10/13/00
//	Version:		1.0
//  NOTE:			returns true to indicate that an enemy has been chosen
////////////////////////////////////////////////////////////////////////////////////
function bool DeterminePrey()
{
	Local int	x;
	Local Actor A;
	Local ActorListEntry aLE;

	ForEach ListActors(class'Actor', A, aLe, self)
	{
		if ( aLE.Item != None )
		{
			if ( IsActorAnEnemy(aLE.Item) )
			{
				if ( aLE.Item.Class == PreyCreature )
				{
					slog("CAI-Rap : DeterminePrey() - Prey found ("$aLE.Item$")    :"$Self);
					NextState = 'AttackPrey';
					NextLabel = 'Begin';
					Prey = aLE.Item;
					Enemy = pawn(aLE.Item);
					return(TRUE);
				}
				else
				{
					slog("CAI-Rap : DeterminePrey() - Enemy found ("$aLE.Item$")    :"$Self);
					NextState = 'Attack';
					NextLabel = 'Begin';
					Enemy = Pawn(aLE.Item);
					return(TRUE);
				}
			}
		}
	}

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AdjustEnemyLocation
//	Purpose:		sets the enemies height to be even with own height
//	Parameters:		vector - returns the enemie's location
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function vector AdjustEnemyLocation()
{
	local vector temp;

	temp = Enemy.Location;
	temp.z = self.Location.Z;

	return(temp);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsActorAnEnemy
//	Purpose:		Determines if an actor is an enemy
//	Parameters:		bool - returns success or failure
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsActorAnEnemy( Actor PotentialEnemy )
{
	// auto failure checks
	if ( PotentialEnemy == None )
		return(FALSE);

	if ( PotentialEnemy.IsInState('Dying') || PotentialEnemy.IsInState('Dead') || PotentialEnemy.IsInState('Frozen') )
		return(FALSE);

	if ( PotentialEnemy.IsA('Pawn') && Pawn(PotentialEnemy).Health < 0 )
		return(FALSE);

	// now check on the potential enemy
	if ( PotentialEnemy.IsA('PlayerPawn') && bCanAttackPlayer )
	{
		slog("CAI-Rap : IsActorAnEnemy() - Player found and bCanAttackPlayer   :"$Self);
		return(TRUE);
	}

	if ( PotentialEnemy.IsA('CTV_AiPawn') && bCanAttackPawns )
	{
		slog("CAI-Rap : IsActorAnEnemy() - Pawn found ("$PotentialEnemy$") and bCanAttackPawns    :"$Self);
		return(TRUE);
	}

	if ( PotentialEnemy.IsA('DS9_CreatureAI') && bCanAttackCreatures )
	{
		if ( PotentialEnemy.class == PreyCreature )
		{
			slog("CAI-Rap : Creature found ("$PotentialEnemy$") and it's the PreyCreature   :"$Self);
			return(TRUE);
		}

		if ( PotentialEnemy.class == Self.class && bCanAttackOwnKind )
		{
			slog("CAI-Rap : Creature found ("$PotentialEnemy$") and bCanAttackOwnKind  :"$Self);
			return(TRUE);
		}
		else 
		{
			slog("CAI-Rap : Creature found ("$PotentialEnemy$") and !bCanAttackOwnKind  :"$Self);
			return(FALSE);
		}

		return(TRUE);

	}

	return(FALSE);
}



//=============================================================================
//	Trigger Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		BiteAtEnemy
//	Purpose:		Animation Trigger, called when raptor attempts to bite an enemy
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function BiteAtEnemy()
{
	local vector	projstart;
	local rotator	rotation;

	C3DGetAttachPtCoords( 'BitePoint', ProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'BitePoint';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Torn';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = BiteDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = BiteMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		MissedBiteAtEnemy
//	Purpose:		Animation Trigger, called when raptor missed a bite at an enemy
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function MissedBiteAtEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlayFootSteps
//	Purpose:		Animation Trigger, Plays foot step sounds
//	Parameters:		None
//	Return Val:		None
//	Date:			10/27/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PlayFootSteps()
{
	PlaySound(FootStepSound[Rand(1)], SLOT_None, 1.0 );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlayRunSteps
//	Purpose:		Animation Trigger, Plays foot step sounds
//	Parameters:		None
//	Return Val:		None
//	Date:			10/27/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PlayRunSteps()
{
	PlaySound(RunSound[Rand(1)], SLOT_None, 1.0 );
}



//=============================================================================
//
//	States
//
//=============================================================================
// Non-Combat States
//*******************************************************************************
//	Idle
//*******************************************************************************
State() Idle
{
ignores	EncroachingOn,
		EncroachedBy,
		Trigger,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		UnTouch,
		BaseChange,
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
		slog( "CAI-Rap : TakeHit, I (" $self $") Took Damage ");
		if ( InstigatedBy.class == PreyCreature )
		{
			slog("CAI-Rap : Wait, TakeDamage() - :"$Self);
			NextState = 'AttackPrey';
			NextLabel = 'Begin';
			Prey = InstigatedBy;
			Enemy = pawn(InstigatedBy);
		}
		else if ( IsActorAnEnemy(InstigatedBy) )
		{
			slog("CAI-Rap : Wait, TakeDamage() - :"$Self);
			NextState = 'Attack';
			NextLabel = 'Begin';
			Enemy = Pawn(InstigatedBy);
		}
		else
		{
			NextState = 'Idle';	// something that's not an enemy caused damage to me
			Nextlabel = 'Begin';
		}

		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Idle:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		slog("CAI-Rap : Idle, Bump()    :"$Self);

		if ( Other.Class == PreyCreature && !bIdleTillPlayer )
		{
			slog("CAI-Rap : Idle, Bump() - bumped into prey creature   :"$Self);
			Prey = Other;
			GotoState('AttackPrey','Begin');
			return;
		}

		if ( IsActorAnEnemy(Other) )
		{
			slog("CAI-Rap : Idle, Bump() - bumped into an enemy   :"$Self);
			Enemy = Pawn(Other);
			GotoState('AcquiredPlayer','Begin');
			return;
		}

		// fell through
		slog("CAI-Rap : Idle, Bump() - Hit something, but not a threat   :"$Self);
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
	function PickWanderTarget()
	{
		local NavigationPoint NavP;
		local NavigationPoint NavPoints[8];
		local int			  NavPointCount;
		local int			  NavPointChoice;

		NavPointCount = 0;

		// gather up 10 nav points that the creature can go to
		foreach RadiusPathNodes( class'NavigationPoint', NavP, WanderRadius, Self.Location )
		{
			if ( ActorReachable(NavP) )
				if ( NavPointCount < 8 )
				{
					NavPoints[NavPointCount] = NavP;
					NavPointCount++;
				}
		}

		// randomly pick one of these nav points, if none were found just pick a rand destination
		if ( NavPointCount > 0 )
		{
			NavPointChoice = Rand(NavPointCount);
			MoveTarget = NavPoints[NavPointChoice];
			Destination = NavPoints[NavPointChoice].Location;
			return;
		}
		else if ( !PickDestination() )
		{
			// if no random destination was reachable, try changing direction	
			GotoState('Idle','Turn');
		}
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
	function bool PickDestination()
	{
		local vector pick, pickdir;
		local bool success;
		local float XY;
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
	//	Idle:DetermineIdleAction
	//-----------------------------------------------------------------------------
	function DetermineIdleAction()
	{
		slog("CAI-Rap : DetermineIdleAction()  :"$Self);
		
		// am I laying down or standing up
		if ( bLayingDown || GetAnimGroup(AnimSequence)=='LyingIdle' || (AnimSequence=='LyingIdle1' || AnimSequence=='LyingIdle2')  )
		{
			// I am laying down, now what to do
			// make sure that the creature stays lying down for at least 10 seconds
			if ( FRand() < 0.15 && (LayDownTime+10 < Level.TimeSeconds))
			{
				// stand up
				slog("CAI-Rap : Idle, DetermineIdleAction()  - Stand Up  :"$Self);
				GotoState('Idle','StandUp');
				return;
			}
			else
			{
				// continue to lay down and idle
				slog("CAI-Rap : Idle, DetermineIdleAction()  - Stay laying down :"$Self);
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
				slog("CAI-Rap : Idle, DetermineIdleAction()  - Standing, gonna wander a bit  :"$Self);
				GotoState('Idle','Wander');
				return;
			}
			else if ( FRand() < 0.30 && (StandUpTime+10 < Level.TimeSeconds))
			{
				// I think I will lay down for a bit now
				slog("CAI-Rap : Idle, DetermineIdleAction()  - Standing, gonna lay down  :"$Self);
				GotoState('Idle','LayDown');
				return;
			}
			else
			{
				// continue to idle standing up
				slog("CAI-Rap : Idle, DetermineIdleAction()  - Standing, gonna Idle  :"$Self);
				GotoState('Idle','IdleStandingUp');
				return;
			}			
		}
	}

	//-----------------------------------------------------------------------------
	//	Idle:ZoneChange
	//-----------------------------------------------------------------------------
	Function ZoneChange( ZoneInfo NewZone )
	{
		slog("Zone Change Called - NewZone.bWaterZone ="$NewZone.BWaterZone);
		if (NewZone.bWaterZone )
		{
			Acceleration = Vect(0,0,0);
			GotoState('Idle','Turn');
		}
	}

Begin:
	dlog("AI-Rap : Idle, Begin   :"$Self);

	bLayingDown = FALSE;
	Goto('DecideWhatToDo');

DecideWhatToDo:
	dlog("AI-Rap : Idle, DecideWhatToDo   :"$Self);

	DetermineIdleAction();

LayDown:
	dlog("AI-Rap : Idle, LayDown   :"$Self);

	// find out when the creature lays down
	LayDownTime = Level.TimeSeconds;
	bLayingDown = TRUE;

	PlayLayDown();
	FinishAnim();

	Goto('IdleLayingDown');

IdleLayingDown:
	dlog("AI-Rap : Idle, IdleLayingDown   :"$Self);

	If ( !IsAnimating() )
		PlayLyingDownIdle();
	
	FinishAnim();
	Goto('DecideWhatToDo');

StandUp:
	dlog("AI-Rap : Idle, StandUp   :"$Self);

	bLayingDown = FALSE;

	StandUpTime = Level.TimeSeconds;

	PlayGetUp();
	FinishAnim();

	Goto('IdleStandingUp');

IdleStandingUp:
	dlog("AI-Rap : Idle, IdleStandingUp   :"$Self);

	If ( !IsAnimating() )
		PlayStandingIdle();
	
	FinishAnim();
	Goto('DecideWhatToDo');

Wander:
	dlog("CAI-Rap : Idle, Wander   :"$self);

	Acceleration = Vect(0,0,0);
	Goto('StartWander');

StartWander:
	dlog("CAI-Rap : Idle, StartWander   :"$self);

	PickWanderTarget();

	if ( VSize(Destination - StartingLocation) > WanderRadius )
		Goto('GotToWanderTarget');

	PlayWalking();
	MoveTo(Destination, GroundSpeed*WalkingSpeed);

	Goto('GotToWanderTarget');

Turn:
	dlog("CAI-Rap : Idle, Turn   :"$self);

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
	dlog("CAI-Rap : Idle, GotToWanderTarget   :"$self);

	Goto('DecideWhatToDo');

Done:

}


//*******************************************************************************
//	Wait
//*******************************************************************************
State() Wait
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
		BaseChange,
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
		slog( "CAI-Rap : TakeHit, I (" $self $") Took Damage ");
		if ( InstigatedBy.class == PreyCreature )
		{
			slog("CAI-Rap : Wait, TakeDamage() - :"$Self);
			NextState = 'AttackPrey';
			NextLabel = 'Begin';
			Prey = InstigatedBy;
			Enemy = pawn(InstigatedBy);
		}
		else if ( IsActorAnEnemy(InstigatedBy) )
		{
			slog("CAI-Rap : Wait, TakeDamage() - :"$Self);
			NextState = 'Attack';
			NextLabel = 'Begin';
			Enemy = Pawn(InstigatedBy);
		}
		else
		{
			NextState = 'Idle';	// something that's not an enemy caused damage to me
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
		slog("CAI-Rap : Wait, Bump()    :"$Self);

		if ( Other.Class == PreyCreature && !bIdleTillPlayer )
		{
			slog("CAI-Rap : Wait, Bump() - bumped into prey creature   :"$Self);
			Prey = Other;
			GotoState('AttackPrey','Begin');
			return;
		}

		if ( IsActorAnEnemy(Other) )
		{
			slog("CAI-Rap : Wait, Bump() - bumped into an enemy   :"$Self);
			Enemy = Pawn(Other);
			GotoState('AcquiredPlayer','Begin');
			return;
		}

		// fell through
		slog("CAI-Rap : Wait, Bump() - Hit something, but not a threat   :"$Self);
	}


Begin:
	dlog("CAI-Rap : Wait, Begin   :"$Self);

	PlayIdle();
	FinishAnim();

	Goto('Begin');
}


//*******************************************************************************
//	Attack
//*******************************************************************************
State Attack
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
	//	Attack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('Tick');
		Disable('Timer');

		GroundSpeed = SetGroundSpeed * RunningSpeed;

		StartWaitTime = 0;

		bCanJump		= TRUE;
		bIsAttacking	= TRUE;
		bAvoidLedges	= FALSE;
		bMadeDecision	= FALSE;
		bBeingEaten		= FALSE;
		bWaiting		= FALSE;
	
	}

	//-----------------------------------------------------------------------------
	//	Attack:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Attack:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Attack:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('Attack','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	Attack:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Attack','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Attack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Rap : Attack, TakeHit   :"$Self);
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}


	//-----------------------------------------------------------------------------
	//	Attack:ZoneChange
	//-----------------------------------------------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	{
		slog("CAI-Rap : Attack, ZoneChange()    :"$Self);
		if ( NewZone.bWaterZone )
		{
			if ( NewZone.bPainZone )
			{
				slog("CAI-Rap : Attack, ZoneChange() - PainZone   :"$Self);
				bFeignsDeath = FALSE;
				GotoState('Dying','Begin');
				return;
			}

			slog("CAI-Rap : Attack, ZoneChange() - WaterZone  :"$Self);
			GotoState('Swimming','Begin');
			return;
		}
		else if ( NewZone.bPainZone )
		{
			slog("CAI-Rap : Attack, ZoneChange() 2- PainZone  :"$Self); 
			bFeignsDeath = FALSE;
			GotoState('Dying','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Attack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( !ValidEnemy(Enemy) )
		{
			ChooseNextState();
			return;
		}

		if ( Self.Region.Zone.bWaterZone && bCanSwim )
		{
			GotoState('Swimming','Begin');
			return;
		}

		if ( bPursuing )
		{
			if ( !bNoWater )	// can go in water
			{
				if ( Enemy.Region.Zone.bWaterZone )
				{
					GotoState('PlayerInWater','Begin');
					return;
				}
			}

		}

	}

	//-----------------------------------------------------------------------------
	//	Attack:SetMoveTarget
	//-----------------------------------------------------------------------------
	function bool SetMoveTarget()
	{
		local int x;
		local NavigationPoint LastPoint;

		for ( x = 0; x<16; x++ )
		{
			if ( RouteCache[x] != None )
				LastPoint = RouteCache[x];
			else if ( RouteCache[x] == None || x == 15 )
			{
				OrderObject = LastPoint;
				DupMoveTarget = OrderObject;
				return( TRUE );
			}
		}
		slog("CAI-Rap : Attack, SetMoveTarget() - Unable to find anything in the routecache  :"$Self);
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Attack:DetermineAttackAction
	//-----------------------------------------------------------------------------
	function DetermineAttackAction()
	{
		local bool	bReachable;
		local bool	bCanFire;
		local bool	bRangeAttackRange;
		local float	fDistToEnemy;
		local int	iNumOfFriends;


		if ( !ValidEnemy() )
		{
			ChooseNextState();
			return;
		}
		
		fDistToEnemy = VSize(Enemy.Location - Location);

		// situational modifiers
		// check the distance between the enemy and myself
		if ( CheckMeleeRange(fDistToEnemy) ) 
		{
			slog("CAI-Rap : Attack, DetermineAction() - Enemy is within MeleeRange  :"$Self);
			NextState = 'Attack';
			NextLabel = 'WhatToDo';
			GotoState('Melee','Begin');
			return;
		}

		bCanJump = FALSE;
		if ( ActorReachable(Enemy) )
		{
			slog("CAI-Rap : Attack, DetermineAction() - Enemy is Directly Reachable   :"$Self);
			bCanJump = TRUE;
			GotoState('Attack','MeleeAttack');
			return;
		}
		bCanJump = TRUE;

		OrderObject = Enemy;
		if ( !CanTraceEnemy() && GetDestination() )
		{
			slog("CAI-Rap : Attack, DetermineAction() - Can Navigate to enemy   :"$Self);
			SetMoveTarget();
			GotoState('Attack','NavigateToEnemy');
			return;
		}

		slog("CAI-Rap : Attack, DetermineAction() - No Attacks   :"$Self);
		GotoState('Attack','NoAttack');
	}

	//-----------------------------------------------------------------------------
	//	Attack:DetermineStrafePoint
	//-----------------------------------------------------------------------------
	// bStrafeDir=TRUE for left, FALSE for right
	function bool DetermineStrafePoint( bool bStrafeDir )
	{
		local int x;
		local vector Right, Left;

		x = Rand(StrafeMax-StrafeMin);
		x += StrafeMin;

		if ( bStrafeDir )
		{
			Left = Vect(0,0,1) cross Vector(self.Rotation); 
			Destination = Location + (Normal(Left)*x);
		}
		else
		{
			Right = Vector(self.Rotation) cross Vect(0,0,1);
			Destination = Location + (Normal(Right)*x);
		}

		return( TRUE );
	}

	//-----------------------------------------------------------------------------
	//	Attack:CanTraceFromMoveTarget
	//-----------------------------------------------------------------------------
	function bool CanTraceFromMoveTarget()
	{
		local actor HitActor;
		local vector HitNormal, HitLocation;
		
		HitActor = Trace(HitLocation, HitNormal, MoveTarget.Location, Enemy.Location );
		if ( HitActor == None || HitActor == MoveTarget || HitActor == Enemy )
			return(TRUE);
		else
			return(FALSE);
	}

Begin:
	dlog("CAI-Rap : Attack, Begin   :"$self);

	if ( !ValidEnemy() )
		ChooseNextState();

	Goto('WhatToDo');

WhatToDo:
	dlog("CAI-Rap : Attack, WhatToDo   :"$self);

	if ( bTerritorial )
	if ( VSize(StartingLocation-Self.Location) > TerritoryRadius )
	if ( VSize(Enemy.Location-StartingLocation) > TerritoryRadius )
		Goto('TerritorialWait');

	Goto('WaitWhatToDo');

WaitWhatToDo:		
	dlog("CAI-Rap : Attack, WaitWhatToDo   :"$Self);
	
	if ( !ValidEnemy(Enemy) )
	{
		slog("CAI : Attack, WhatToDo, Not A Valid Enemy, going to choose next state");
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		ChooseNextState();
	}

	DetermineAttackAction();

MeleeAttack:
	dlog("CAI-Rap : Attack, MeleeAttack   :"$self);

	sleep(0.01);	// give the engine a chance

	// first gotta get to the enemy!, the creature wants to melee attack
	if ( ValidEnemy(Enemy) )
		GotoState( 'Charging','Begin');
	else
		Goto('NoAttack');

NoAttack:
	dlog("CAI-Rap : Attack, NoAttack   :"$self);

	sleep(0.01);
	if ( FindReachableNodeNearActor(Enemy) )
	{
		if ( !AmIAtThatNode( OrderObject ) )
			Goto('NavigateToEnemy');
		else
			GotoState('AgitatedWait','Begin');
	}
	else
		GotoState('AgitatedWait','Begin');

NavigateToEnemy:
	dlog("CAI-Rap : Attack, NavigateToEnemy   :"$self);
		
	bCanJump = TRUE;
	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		DupmoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
	{
		Destination = MoveTarget.Location;
		DupMoveTarget = MoveTarget;
		Goto('Moving');
	}
	else
	{
		slog("CAI-Rap :: Attack, NavigateToEnemy - Unable to get a route near enemy   :"$Self);
		GotoState('AgitatedWait','Begin');
	}


Moving:
	dlog("CAI-Rap : Attack, Moving   :"$self);

	bPursuing = TRUE;
	
	PlayRunning();
	GroundSpeed = SetGroundSpeed * RunningSpeed;
	MoveToward(MoveTarget);

	Goto('AtNavPoint');

AtNavPoint:
	dlog("CAI-Rap : Attack, AtNavPoint   :"$Self);

	bPursuing = FALSE;

	if ( MoveTarget == OrderObject )
		Goto('GotThere');
	else
		Goto('NavigateToEnemy');

GotThere:
	dlog("CAI-Rap : Attack, GotThere   :"$Self);

	Goto('Begin');

Jumped:
	dlog("CAI-Rap : Attack, Jumped   :"$self);

	if ( VSize( Velocity ) < (0.20*SetGroundSpeed) )
		Velocity = Vector(Rotation)*(0.20*SetGroundSpeed);;
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	WaitForLanding();

Landed:
	dlog("CAI-Rap : Attack, Landed   :"$self);

	PlayLanding();
	FinishAnim();

	Goto('Moving');

TerritorialWait:
	dlog("CAI-Rap : Attack, TerrirorialWait   :"$self);

	bPursuing = FALSE;
	bBeingEaten = TRUE;
	StartWaitTime = Level.TimeSeconds;

StartTerritorialWait:
	dlog("CAI-Rap : Attack, StartTerrirorialWait   :"$self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);
	TweenToFighter(0.1);
	FinishAnim();

	if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
	{
		TurnDirection = DetermineTurnDirection(Enemy);
		if ( TurnDirection == 1 )
			PlayTurnRight();
		else if ( TurnDirection == 2 )
			PlayTurnLeft();
		TurnToward(Enemy);
		FinishAnim();

		if ( StartWaitTime + GoHomeTime < Level.TimeSeconds && !CanTraceEnemy() )
			Goto('DoneTerritoryWait');
		else if ( bCanStrafe )
			Goto('Strafe');
		else
			Goto('TerritorialIdle');
	}
	else
		Goto('WhatToDo');

Strafe:
	dlog("CAI-Rap : Attack, Strafe   :"$self);

	if ( LastStrafe == 0 )
	{
		if ( FRand() < 0.70 )
			Goto('StrafeRight');
		else
			Goto('StrafeLeft');
	}
	else
	{
		if ( FRand() < 0.30 )
			Goto('StrafeRight');
		else
			Goto('StrafeLeft');
			
	}

StrafeRight:
	dlog("CAI-Rap : Attack, StrafeRight   :"$self);

	if ( !DetermineStrafePoint(FALSE) )
		Goto('StrafeLeft');

	LastStrafe = 1;
	PlayStrafeRight();
	StrafeFacing(Destination, Enemy);

//	TweenToFighter(0.7);
	Goto('StartTerritorialWait');

StrafeLeft:
	dlog("CAI-Rap : Attack, StrafeLeft   :"$self);

	if ( !DetermineStrafePoint(TRUE) )
		Goto('StartTerritorialWait');

	LastStrafe = 0;
	PlayStrafeLeft();
	StrafeFacing(Destination, Enemy);

//	TweenToFighter(0.7);
	Goto('StartTerritorialWait');

TerritoryRangeAttack:
	dlog("CAI-Rap : Attack, TerritoryRangeAttack   :"$self);

	NextState = 'Attack';
	NextLabel = 'StartTerritorialWait';
	GotoState('RangeAttack','Begin');

Defend:
//	if ( GetAnimGroup(AnimSequence) != 'Defense' )
//		PlayDefensivePose();

TerritorialIdle:
	dlog("CAI-Rap : Attack, TerritorialIdle   :"$self);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();

	PlayScowl();
	FinishAnim();	

	Goto('StartTerritorialWait');	

DoneTerritoryWait:
	dlog("CAI-Rap : Attack, DoneTerritoryWait   :"$self);

	ChooseNextState();

}


//*******************************************************************************
//	Dying
//*******************************************************************************
State Dying
{
ignores	HearNoise,
		Bump,
		TakeDamage,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		Falling,
		ZoneChange,
		Touch,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		KillCredit,
		SpecialHandling,
		EncroachingOn,
		EncroachedBy,
		KilledBy,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Dying:Bump
	//-----------------------------------------------------------------------------
	function PlayHitDown()
	{
		PlayAnim('HitDown', 1.0, 0.1);
	}

Begin:
	dlog("CAI-Rap : Dying, Begin    :"$Self$" Has DIED");

	Disable('Timer');

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	PlayHitDown();
	FinishAnim();

	PlayDying('Death', vect(0,0,0));	
	FinishAnim();

FinishedDeath:
	dlog("CAI-Rap : Dying, FinishedDeath   :"$Self);

	SetOwner(None);

	// set up the corpse
	PositionCorpse();

	SetCollision( false, false, false );

//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);
	
	if ( bFeignsDeath  && !bFeignedDeath && !bWasDisintigrated )
	{
		if ( FRand() < 0.25 )
			GotoState('FeignDeath','Begin');
	}

	Goto('Wait');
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
		BaseChange,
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
		bAvoidLedges = FALSE;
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
		if ( Other == Enemy && Physics != PHYS_Falling )
		{
			slog("CAI-Rap : Charging, Bump() - Bumped into Enemy");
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
		slog("CAI-Rap : Charging, MayFall()   :"$Self);
		if ( ActorReachable(Enemy) )
			bCanjump = TRUE;
		else
		{
			bCanJump = FALSE;
			GotoState('Attack','NoAttack');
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
			if ( !ActorReachable(Enemy) )
				GotoState('AgitatedWait','Begin');
			return;
		}
	}


	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float DistToEnemy;
		local bool	bReachable;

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

		bReachable = ActorReachable(Enemy);
		if ( bHasLunge )
		{
			if ( (DistToEnemy < LungeRange) && (DistToEnemy > (0.40*LungeRange)) && bReachable )
			{
				if ( VSize(Self.Velocity) > (0.35*SetGroundSpeed) )
				{
					GotoState('Lunge','Begin');
					return;
				}
			}
		}

		if ( !bReachable )
		{
			GotoState('Attack','NoAttack');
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
			GotoState('Attack','NoAttack');
			return;
		}

	}

	//-----------------------------------------------------------------------------
	//	Charging:ZoneChange
	//-----------------------------------------------------------------------------
	Function ZoneChange( ZoneInfo NewZone )
	{
		//log("Zone Change Called - NewZone.bWaterZone ="$NewZone.BWaterZone);
		if (NewZone.bWaterZone )
		{
			Acceleration = Vect(0,0,0);
			GotoState('Swimming','Begin');
		}
	}


Begin:
	dlog("CAI-Rap : Charging, Begin   :"$self);

	if ( !ValidEnemy() )
		ChooseNextState();
	
	Acceleration = Vect(0,0,0);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);

	SetTimer(0.3, TRUE);

	Goto('Moving');

Moving:
	dlog("CAI-Rap : Charging, Moving   :"$self);

	bCanJump = FALSE;
	if ( !ActorReachable(Enemy) )
	{
		bCanJump = TRUE;
		GotoState('Attack','NoAtacks');
	}

	bCanJump = TRUE;
	LoopCharging();

ChargeMove:
	dlog("CAI-Rap : Charging, ChargeMove   :"$self);

	MoveToward(Enemy);

	Goto('Moving');

Jumped:
	dlog("CAI-Rap : Charging, Jumped   :"$self);

	if ( VSize( Velocity ) < (0.2*SetGroundSpeed) )
		Velocity = Vector(Rotation)*(0.2*SetGroundSpeed);
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	WaitForLanding();

Landed:
	dlog("CAI-Rap : Charging, Landed   :"$self);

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
		UnTouch,
		BaseChange,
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
		//log( "CAI-Rap : TakeHit, I (" $self $") Took Damage ");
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
		{
			GotoState('Attack','Begin');
			return;
		}
		if ( Self.Region.Zone.bWaterZone )
		{
			GotoState('Swimming','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	PlayerInWater:DecideWhatToDo
	//-----------------------------------------------------------------------------
	Function DecideWhatToDo()
	{
		if ( FRand() < 0.20 )
			GotoState('PlayerInWater','Roar');
		else
			GotoState('PlayerInWater','Idle');
	}
	
Begin:
	//log("CAI-Rap : PlayerInWater, Begin");
//	BroadCastMessage("PlayerInWater");

	Acceleration = Vect(0,0,0);
	
	Goto('DetermineWhatToDo');

DetermineWhatToDo:
	DecideWhatToDo();

Idle:
	Acceleration = Vect(0,0,0);
	
	PlayIdle();
	FinishAnim();

	Goto('DetermineWhatToDo');

PaceLeft:

PaceRight:

Roar:

	PlayAcquisitionIdle();
	FinishAnim();

	Goto('DetermineWhatToDo');

}


//*******************************************************************************
//	AttackPrey
//*******************************************************************************
State AttackPrey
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
		BaseChange,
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
		slog( "CAI-Rap : TakeHit, I (" $self $") Took Damage ");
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
				dlog("CAI-Rap : AttackPrey, Tick(), Going to "$NextState);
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

		if ( temp <= 0.33 && !bNoDrag)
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

		C3DGetAttachPtCoords( 'DragPoint', ProjStart, Rotation );

		Prey.SetLocation( ProjStart );
	}

	//-----------------------------------------------------------------------------
	//	AttackPrey:Trigger
	//-----------------------------------------------------------------------------
//	function Trigger(actor Other, pawn EventInstigator)
//	{
//		if ( bNoDragTillTrigger && bNoDrag )
//			bNoDrag = FALSE;
//	}

Begin:
	dlog("CAI-Rap : AttackPrey, Begin    :"$self);

	TurnTo(AdjustPreyLocation());

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.08);

DetermineDistance:
	dlog("CAI-Rap : AttackPrey, DetermineDistance    :"$self);

	if ( ActorReachAble(Prey) )
		Goto('Travel');
	else
		ChooseNextState();		

Travel:
	dlog("CAI-Rap : AttackPrey, Travel    :"$self);

	PlayWalking();
	MoveToward(Prey, GroundSpeed*WalkingSpeed);

	Goto('WhatToDo');

WhatToDo:
	dlog("CAI-Rap : AttackPrey, WhatToDo    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	DetermineAction();

DragPrey:
	dlog("CAI-Rap : AttackPrey, DragPrey    :"$self);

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
	dlog("CAI-Rap : AttackPrey, BitePrey    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	PlayBitePrey();
	FinishAnim();

	Goto('FeedPrey');

FeedPrey:
	dlog("CAI-Rap : AttackPrey, FeedPrey    :"$self);

	Acceleration = Vect(0,0,0);

	// move the prey
	UpdatePreyLocation();

	TurnTo(AdjustPreyLocation());

	PlayFeedPrey();
	FinishAnim();

	Goto('WhatToDo');

Idle:
	dlog("CAI-Rap : AttackPrey, Idle    :"$self);

	Acceleration = Vect(0,0,0);

	TurnTo(AdjustPreyLocation());

	PlayIdle();
	FinishAnim();

	Goto('WhatToDo');
}

//*******************************************************************************
//	PlayWithKill
//*******************************************************************************
State PlayWithKill
{
Begin:
}



//*******************************************************************************
//	RunAway
//*******************************************************************************
State RunAway
{
ignores HearNoise,
		Tick,
		AnimEnd,
		EncroachingOn,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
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
	//	RunAway:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('AnimEnd');
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		SpecialPause = 0.0;
		SpecialGoal = None;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, TRUE );
		NextState = 'RunAway';
		NextLabel = 'GetToRunAwayPoint';
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("CAI-Rap : RunAway, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	WaitForLanding();

	if ( !ValidEnemy() )
		GotoState('Idle','Begin');

	if ( FindSpecificRunAwayPoint() )
		Goto('GetToRunAwayPoint');
	else if ( FindClosestRunAwayPoint() )
		Goto('GetToRunAwayPoint');	
	else
		Goto('Done');

GetToRunAwayPoint:
	dlog("CAI-Rap : RunAway, FindRunAwayPoint  :"$Self);

	bCanJump = TRUE;
	if ( ActorReachable(OrderObject) )
	{
		slog("CAI-Rap : GetToRunAwayPoint, ActorReachable  :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
		Goto('Moving');
	else
	{
		slog("CAI-Rap : RunAway, GetToRunAwayPoint - Could Not Find A Path -"$Self);
		ChooseNextState();
	}

Moving:
	dlog("CAI-Rap : RunAway, Moving  :"$Self);

	if (SpecialPause > 0.0)
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	Destination = MoveTarget.Location;
	PlayRunning();	
	MoveToward(MoveTarget);

	Goto('Moved');

Moved:
	dlog("CAI-Rap : RunAway, Moved   :"$Self);

	if ( MoveTarget == OrderObject || (VSize(OrderObject.Location - Self.Location) < 256) )
		Goto('Done');
	else
		Goto('GetToRunAwayPoint');

Done:
	dlog("CAI-Rap : RunAway, Done   :"$Self);

	GotoState('Idle','Begin');
}

//*******************************************************************************
//	AgitatedWait
//*******************************************************************************
State AgitatedWait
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	AgitatedWait:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAvoidLedges = FALSE;
		bCanJump = TRUE;
		BeginWaitLocation = Self.Location;
		StartWaitTime = Level.TimeSeconds;
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy && Physics != PHYS_Falling )
		{
			slog("CAI-Rap : AgitatedWait, Bump() - Bumped into Enemy");
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('Melee','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( StartWaitTime + 10 < Level.TimeSeconds )
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog("CAI-Rap : AgitatedWait, TakeDamage  :"$Self);
		NextState = 'RunAway';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:Falling
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanJump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
	}

Begin:
	dlog("CAI-Rap : AgitatedWait, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);
	PlayAcquisitionIdle();
	FinishAnim();

	StartWaitTime = Level.TimeSeconds;
	bIsAttacking = TRUE;

StartFidgeting:
	dlog("CAI-Rap : AgitatedWait, StartFidgeting  :"$Self);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);

	Goto('Fidget');

Fidget:
	dlog("CAI-Rap : AgitatedWait, Fidgeting  :"$Self);

	bCanJump = FALSE;
	if ( ActorReachable(Enemy) )
	{
		bCanJump = TRUE;
		NextState = 'Attack';
		NextLabel = 'Begin';
		GotoState('Charging','Begin');
	}
	bCanJump = TRUE;

	// can I get to the enemy now?
	if ( FindReachableNodeNearActor(Enemy) && GetDestination() )
	{
		sleep(0.01);
		if ( !AmIatThatNode(OrderObject) )
			GotoState('Attack','NoAttack');		// go attack, since I can get to him
	}

	Acceleration = Vect(0,0,0);
	PlayIdle();
	FinishAnim();

	if ( CanTraceEnemy() )
		Goto('StartFidgeting');
	else
	{
		LostLosTime = Level.TimeSeconds;
		Goto('LostLos');
	}

Done:
	dlog("CAI-Rap : AgitatedWait, Done  :"$Self);

	if ( bUseHomeBases )
		GotoState('GoToBase');
	else
		ChooseNextState();

LostLos:
	dlog("CAI-Rap : AgitatedWait, LostLos  :"$Self);

	if ( LostLosTime + 10 < Level.TimeSeconds )
		Goto('LieDown');
	else
	{
		PlayIdle();
		FinishAnim();
		if ( !CanTraceEnemy() )
			Goto('LostLos');
		else
			Goto('StartFidgeting');
	}

LieDown:
	dlog("CAI-Rap : AgitatedWait, LieDown  :"$Self);

	Acceleration = Vect(0,0,0);

	PlayLayDown();
	FinishAnim();

LieingDown:
	dlog("CAI-Rap : AgitatedWait, LieingDown   :"$Self);

	PlayLyingDownIdle();
	FinishAnim();
	
	// can I get to the enemy now?
	if ( ActorReachable(Enemy) )
		GotoState('Attack','Begin');

	sleep(0.01);

	OrderObject = Enemy;
	if ( GetDestination() && !AmIAtThatNode(OrderObject) )
	{
		PlayGetUp();
		FinishAnim();
		GotoState('Attack','Begin');		// go attack, since I can get to him
	}

	Goto('LieingDown');

Turn:
	dlog("CAI-Rap : AgitatedWait, Turn  :"$Self);

	Acceleration = Vect(0,0,0);
	TurnTo(Location + 20*VRand());
	Goto('StartFidgeting');
	
}


//*******************************************************************************
//	Melee
//*******************************************************************************
State Melee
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
	//	Melee:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
	}


	//-----------------------------------------------------------------------------
	//	Melee:DetermineFacingLocation
	//-----------------------------------------------------------------------------
	function Vector DetermineFacingLocation()
	{
		local vector temp;

		temp = Enemy.Location;
		Temp.z = Self.Location.Z;

		return(temp);
	}

Begin:
	dlog("CAI-Rap : Melee, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	if ( !ValidEnemy(Enemy) )
		ChooseNextState();

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);

	PlayMeleeAttack();
	FinishAnim();
	MeleeAttackTime = Level.TimeSeconds;

	Goto('Done');

Done:
	dlog("CAI-Rap : Melee, Done   :"$Self);

	if ( CheckMeleeRange(0) )
	{
		if ( MeleeAttackTime + 2 + Frand() > Level.TimeSeconds )
			Goto('PlayerRecovering');
		else
			Goto('Begin');
	}
	else
		GotoState('Attack','Begin');

PlayerRecovering:
	dlog("CAI-Rap : Nelee, PlayerRecovering  :"$Self);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnTo( DetermineFacingLocation() );
	
	Acceleration = Vect(0,0,0);
	if ( Frand() < 0.4 )
		PlayIdle();
	else
		PlayScowl();
	FinishAnim();
	Goto('Done');

}





//=============================================================================
//
//	DefaultProperties
//
//=============================================================================
