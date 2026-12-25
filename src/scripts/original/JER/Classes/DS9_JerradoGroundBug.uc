

//=============================================================================
//
//	DS9_JerradoGroundBug
//
//	Creature
//
//=============================================================================

class DS9_JerradoGroundBug extends DS9_CreatureAI;

//=============================================================================
//
//	Resources
//
//=============================================================================

// Model Date
#exec MESH C3DIMPORT MESH=DS9_JerradoGroundBug C3DFILE=MODELS\DS9_JerradoGroundBug.c3d

// Anim Triggers
#exec MESH NOTIFY MESH=DS9_JerradoGroundBug SEQ=Spit		TIME=0.45	FUNCTION=SpitAtEnemy
#exec MESH NOTIFY MESH=DS9_JerradoGroundBug SEQ=Pounch		TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=DS9_JerradoGroundBug SEQ=Pounch		TIME=0.95	FUNCTION=MissBiteAtEnemy		

#exec MESH NOTIFY MESH=DS9_JerradoGroundBug SEQ=Crawlf		TIME=0.20	FUNCTION=PlayFootSteps
#exec MESH NOTIFY MESH=DS9_JerradoGroundBug SEQ=Crawlf		TIME=0.60	FUNCTION=PlayFootSteps

// PreAttach
#exec MESH PREATTACH MESH=DS9_JerradoGroundBug NAME=FireGunTipLoc	ATTACHPT=BitePoint SEQ=Spit	TIME=0.05

// Audio Resources
#exec AUDIO IMPORT NAME=Hit1 FILE=sounds\Grnd_bug_hit_1.wav
#exec AUDIO IMPORT NAME=Hit2 FILE=sounds\Grnd_bug_hit_2.wav
#exec AUDIO IMPORT NAME=Hit3 FILE=sounds\Grnd_bug_hit_3.wav
#exec AUDIO IMPORT NAME=Hit4 FILE=sounds\Grnd_bug_hit_4.wav

#exec AUDIO IMPORT NAME=Idle1 FILE=sounds\Grnd_bug_idle.wav

#exec AUDIO IMPORT NAME=Spit FILE=sounds\Grnd_bug_spit.wav
#exec AUDIO IMPORT NAME=Bite FILE=sounds\Grnd_bug_bite_1.wav

#exec AUDIO IMPORT NAME=UnravelSound FILE=sounds\Grnd_bug_unravel.wav

#exec AUDIO IMPORT NAME=Foot1 FILE=sounds\Grndbug_ft_1.wav
#exec AUDIO IMPORT NAME=Foot2 FILE=sounds\Grndbug_ft_2.wav
#exec AUDIO IMPORT NAME=Foot3 FILE=sounds\Grndbug_ft_3.wav
#exec AUDIO IMPORT NAME=Foot4 FILE=sounds\Grndbug_ft_4.wav

#exec AUDIO IMPORT NAME=Death FILE=sounds\Grnd_Bug_Death.wav



//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// order modifiers
//var(Orders)		enum			EOrders
//{
//	Wander,
//	Patroling,
//	Idle
//} Orders;

var(JerrardoCreature1)	float	AwarenessRadius;
var(JerrardoCreature1)	float	AttackRadius;
var(AI_MeleeCombat)		int		BiteDamage;
var(AI_MeleeCombat)		float	BiteMomentum;

var Sound HitSound[4];
var Sound DeathSound;
var Sound FootStep[4];
var Sound UnravelSound;
var Sound BiteSound;
var Sound SpitSound;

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
	PlayAnim('CrawlF',,TweenTime);
}

function TweenToWalking( float TweenTime )
{
	PlayAnim('CrawlF',, TweenTime );
}

function TweenToAcquire( float TweenTime )
{
	PlayAnim('Base',, TweenTime);
}

function TweenToMeleeAttack( float TweenTime )
{
	PlayAnim('pounch',,TweenTime);
}

function TweenToFighter( float TweenTime )
{
//	PlayAnim('Idle2',,TweenTime);
	PlayAnim('Base',,TweenTime);
}

function LoopCharging()
{
	LoopAnim('CrawlF', 2.0 );
}

// Play Anim Functions
function PlayTurning()
{
	PlayAnim('Turn', 1.5, 0.05);
}

function PlayStrafeRight()
{
	PlayAnim('CrawlR', 1.5, 0.05);
}

function PlayStrafeLeft()
{
	PlayAnim('CrawlL', 1.5, 0.05);
}

function PlayTurnRight()
{
	PlayTurning();
}

function PlayTurnLeft()
{
	PlayTurning();
}

function PlayCurlUp()
{
	PlaySound(UnravelSound, Slot_Misc, 1.0,,2048);
	PlayAnim('retract', 1.5, 0.05);
}

function PlayUnCurlUp()
{
	PlaySound(UnravelSound, SLOT_Misc, 1.0,,2048);
	PlayAnim('unfurl', 1.5, 0.05);
}

function PlayScurrying()
{
	LoopAnim('CrawlF', 2.0, 0.05);
}

function PlayWalking()
{
	LoopAnim('CrawlF', 2.0, 0.05);
}

function PlayRunning()
{
	LoopAnim('CrawlF', 2.0 ,0.05);
}

function PlayLunge()
{
	PlayAnim('pounch',1.5,0.05);
}

function PlayJumpDown()
{
	PlayAnim('pounch',1.5,0.05);
}

function PlayInAir()
{
	PlayAnim('Base',1.5,0.05);
}

function PlayLanding()
{
	playAnim('CrawlF',,0.05);	
}

function PlayMeleeAttack()
{
	PlayAttack1();
}

function PlayRangeAttack()
{
	PlayAttack2();
}

function PlayAttack1()
{
	PlayAnim('pounch', 1.5, 0.05);
}

function PlayAttack2()
{
	LastFireTime = Level.TimeSeconds;
	PlaySound(SpitSound, Slot_Talk, 1.0);
	PlayAnim('Spit', 1.5, 0.05);
}

function PlayCharging()
{
	LoopAnim('CrawlF',,0.05);
}

function PlayDying(name DamageType, vector HitLoc)
{
	PlaySound(DeathSound, Slot_Talk, 0.9, , );
	PlayAnim('Death',,0.05);
}

function PlayFrontHit()
{
	PlayAnim('Hit',,0.05);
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


function PlayIdle()
{
	local float temp;

	temp = FRand();

	if ( temp < 0.50 )
		PlayIdle1();
	else
		PlayIdle2();
}

function PlayScowl()
{
	PlayAnim('Idle2',,0.07);
}

function PlayIdle1()
{
	PlayAnim('Idle1', 3.0, 0.1);
}

function PlayIdle2()
{
	PlayAnim('Idle2', 3.0, 0.3);
}

//=============================================================================
//	General Functions
//=============================================================================
function PostBeginPlay()
{
	GetSounds();

	Super.PostBeginPlay();
}

function GetSounds()
{
	local int x;

	for ( x = 0; x < 4; x++ )
	{
		if ( FootSteps[x].sSound == None )
		{
			FootSteps[x].sSound = FootStep[x];
			FootSteps[x].sVolume = 1.0;
			FootSteps[x].sRadius = 1024;
			FootSteps[x].sSlot = SLOT_None;
			FootSteps[x].sPitch = 1.0;
			FootSteps[x].bNoOverride = FALSE;
		}

		if ( RunSteps[x].sSound == None )
		{
			RunSteps[x].sSound = FootStep[x];
			RunSteps[x].sVolume = 1.0;
			RunSteps[x].sRadius = 1024;
			RunSteps[x].sSlot = SLOT_None;
			RunSteps[x].sPitch = 1.0;
			RunSteps[x].bNoOverride = FALSE;
		}

		if ( HitSounds[x].sSound == None )
		{
			HitSounds[x].sSound = HitSound[x];
			HitSounds[x].sVolume = 1.0;
			HitSounds[x].sRadius = 1024;
			HitSounds[x].sSlot = SLOT_None;
			HitSounds[x].sPitch = 1.0;
			HitSounds[x].bNoOverride = FALSE;
		}
	}

}	

// reset state, goes back to what this creature was doing
function ChooseNextState()
{
	bIsAttacking = FALSE;
	bBeenAttacked = FALSE;
	Enemy = None;

	if ( bTerritorial && (VSize(StartingLocation-Location)>256) )
	{
		GotoState('GoHome','Begin');
		return;
	}

	switch ( Orders )
	{
//		case Wander:
//			GotoState('Wander','Begin');
//			return;
		case Patroling:
			GotoState('Patroling','Begin');
			return;
		case Idle:
			GotoState('Idle','Begin');
			return;
	}

	GotoState('Wait','Begin');

}


function SpitAtEnemy()
{
	local Rotator	Rotation;
	local vector	ProjStart;

	slog("CAI-JC1 : SpitAtEnemy");

	C3DGetAttachPtCoords( 'BitePoint', ProjStart, Rotation );

	lastFireTime = Level.TimeSeconds;

	spawn(RangedProjectile ,self,'',projStart,	Self.Rotation);
}


function BiteAtEnemy()
{
	local Rotator	Rotation;
	local vector	ProjStart;

	slog("CAI-JC1 : BiteAtEnemy");

	C3DGetAttachPtCoords( 'BitePoint', ProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'BitePoint';
	CTV_MeleeProjectile(MeleeProjectile).DamType = 'Torn';
	CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = Rand(4)+12;
	CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = BiteMomentum;
	CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	
	PlaySound(BiteSound, Slot_Talk, 0.9, , 500);
}


function MissBiteAtEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();
}


singular event BaseChange()
{
	local float decorMass;

	if ( (base == None) && (Physics == PHYS_None) )
		SetPhysics(PHYS_Falling);
	else if (Pawn(Base) != None)
	{
		//<NOTE> don't take damage, when jumping off of other pawns( most likely other rats in this case )
//		Base.TakeDamage( (1-Velocity.Z/400)* Mass/Base.Mass, Self,Location,0.5 * Velocity , 'stomped');
		JumpOffPawn();
	}
	else if ( (Decoration(Base) != None) && (Velocity.Z < -400) )
	{
		decorMass = FMax(Decoration(Base).Mass, 1);
		Base.TakeDamage((-2* Mass/decorMass * Velocity.Z/400), Self, Location, 0.5 * Velocity, 'stomped');
	}
}


function JumpOffPawn()
{
	Velocity += 60 * VRand();
	Velocity.Z = 120;			//180
	SetPhysics(PHYS_Falling);
}



//=====================================================================================================
//
//										States
//
//=====================================================================================================
//*******************************************************************************
//	Stasis
//*******************************************************************************
State() Stasis
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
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

Begin:
	if ( Self.Class == class'DS9_JerradoGroundBug')
	{
		PlayCurlUp();
		FinishAnim();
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
State() Idle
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
	//	Idle:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//<NOTE> no damage while in a ball
		slog( "CAI-JC1 : TakeHit, I (" $self $") Took Damage, DamageType="$DamageType$"  InstigatedBy="$InstigatedBy);
//		NextState = 'Attack';
//		NextLabel = 'Begin';
//		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Idle:Tick
	//-----------------------------------------------------------------------------
	Function Tick( Float DelatTime )
	{
		Local Pawn		A, Next;
		Local Actor		HitActor;
		Local Vector	HitLocation, HitNormal;
		
		Next = Level.PawnList;
		
		While( Next!= None )
		{
			A = Next;
			if ( VSize(Next.Location - Self.Location) < AwarenessRadius )
			{
				if ( A!=Self && (( bCanAttackOwnKind && A.Class==Self.Class )
					|| (bCanAttackPawns && A.IsA('DS9_PawnAI'))
					|| (bCanAttackPlayer && A.IsA('PlayerPawn'))
					|| (bCanAttackCreatures && A.IsA('DS9_CreatureAI')))
					)
				{
					HitActor = Trace(HitLocation, HitNormal, A.Location, Self.Location);
					if ( HitActor == None || HitActor == A )
					{
						slog("CAI-JC1 : Idle, Tick() - A="$A);
	//					BroadCastMessage("CAI-JC1 : Idle, Tick() - A="$A);
						// something has violated my awarness radius
						Enemy = A;
						if ( ValidEnemy() )
							GotoState('Alerted','Begin');
					}
				}
			}
			Next = Next.NextPawn;
		}
	}

	

Begin:
	dlog("CAI-JC1 : Idle, Begin   :"$Self);

	Enemy = None;

	Acceleration = Vect(0,0,0);

	PlayCurlUp();
	FinishAnim();

	Goto('Idle');

Idle:
	dlog("CAI-JC1 : Idle, Idle   :"$Self);
	
}


//*******************************************************************************
//	Wander
//*******************************************************************************
State() Wander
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
	//	Wander:Bump
	//-----------------------------------------------------------------------------
	function Bump ( Actor Other )
	{
		GotoState('Wander','Turn');
	}

	//-----------------------------------------------------------------------------
	//	Wander:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-JC1 : TakeHit, I (" $self $") Took Damage, DamageType="$DamageType$"  InstigatedBy="$InstigatedBy);
		NextState = 'Acquisition';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Wander:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() )
		{
			GotoState('Acquisition','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Wander:PickWanderTarget
	//-----------------------------------------------------------------------------
	function PickWanderTarget()
	{
		if ( !PickDestination() )
			GotoState('Wander','Turn');
	}

	//-----------------------------------------------------------------------------
	//	Wander:TestDestination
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
	//	Wander:PickDestination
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

Begin:
	dlog("CAI-JC1 : Wander, Begin   :"$self);

	if ( Physics == PHYS_Falling )
		WaitForLanding();

	SetPhysics(PHYS_Walking);

Start:
	dlog("CAI-JC1 : Wander, Start   :"$self);

	Acceleration = Vect(0,0,0);
	Goto('StartWander');

StartWander:
	dlog("CAI-JC1 : Wander, StartWander   :"$self);

	PickWanderTarget();

	PlayScurrying();
	MoveTo(Destination, GroundSpeed*WalkingSpeed);

	Goto('GotToWanderTarget');

Turn:
	dlog("CAI-JC1 : Wander, Turn   :"$self);

	Acceleration = Vect(0,0,0);
	TurnTo(Location + 20*VRand());

	Goto('StartWander');

GotToWanderTarget:
	dlog("CAI-JC1 : Wander, GotToWanderTarget   :"$self);

	if ( Frand() < 0.3 )
	{
		Goto('Wait');
	}

	Goto('Start');

Wait:
	dlog("CAI-JC1 : Wander, Wait   :"$self);

	Acceleration = Vect(0,0,0);

	NextState = 'Wander';
	Nextlabel = 'GotToWanderTarget';

	GotoState('Wait','Wait');
	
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-JC1 : TakeHit, I (" $self $") Took Damage, DamageType="$DamageType);
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() )
		{
			GotoState('Acquisition','Begin');
			return;
		}
	}

Begin:
	dlog("CAI-JC1 : Wait, Begin   :"$self);

	NextState = 'Wait';
	NextLabel = 'Begin';

	GotoState('Waiting','Begin');

Wait:
	dlog("CAI-JC1 : Scurry, Wait   :"$self);

	if ( FRand() < 0.20 )
	{
		PlayCurlUp();
		FinishAnim();

		sleep(Rand(3)+2);

		PlayUnCurlUp();
		FinishAnim();
	}
	else
	{
		PlayIdle();
		FinishAnim();

		Sleep(Rand(2));
	}

	GotoState(NextState,NextLabel);
}


//=====================================================================================================
//
//										Aggro
//										States
//
//=====================================================================================================
//*******************************************************************************
//	Alerted
//*******************************************************************************
State Alerted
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
	//	Alerted:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('Tick');
	}

	//-----------------------------------------------------------------------------
	//	Alerted:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-JC1 : TakeHit, I (" $self $") Took Damage, DamageType="$DamageType$"  InstigatedBy="$InstigatedBy);
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Alerted:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DelatTime )
	{
		OrderObject = Enemy;
		if ( ActorReachable(Enemy) || GetDestination() )
			GotoState('Attack','Begin');
	}


Begin:
	dlog("CAI-JC1 : Alerted, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayUnCurlUp();
	FinishAnim();

	if ( bAlarmRunner )
	{
		NextState = '';
		NextLabel = '';
		GotoState('Sequence','Begin');
	}
	
	PlayTurning();
	TurnToward(Enemy);
	FinishInterpolation();
	Enable('Tick');

	Goto('Wait');

Wait:
	dlog("CAI-JC1 : Alerted, Wait   :"$Self);
	
	if ( !IsAnimating() )  // play an idle anim
		PlayIdle2();

	TurnToward(Enemy);
	FinishAnim();

	if ( !CanTraceEnemy() )
		GotoState('Idle','Begin');
	else
		Goto('Wait');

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
		HitWall,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	AgitatedWait:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'Defend';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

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
	//	Attack:DetermineAttackAction
	//-----------------------------------------------------------------------------
	function DetermineAttackAction()
	{
		local bool	bReachable;
		local bool	bCanFire;
		local bool	bRangeAttackRange;
		local float	fDistToEnemy;
		local int	iNumOfFriends;

		fDistToEnemy = VSize(Enemy.Location - Location);

		// situational modifiers
		// check the distance between the enemy and myself
		if ( CheckMeleeRange(fDistToEnemy) ) 
		{
			NextState = 'Attack';
			NextLabel = 'WhatToDo';
			GotoState('Melee','Begin');
			return;
		}

		if ( bGrouping )
		{
			iNumOfFriends = DetermineNumberOfFriendlies();
			if ( iNumOfFriends > 0 )
				GotoState('Attack','GroupAttack');
		}

		if ( !CanTraceEnemy() )
		{
			GotoState('Attack','NavigateToEnemy');
			return;
		}

		// free choice
		if ( bHasRangedAttack && bHasMeleeAttack )	
		{
			bCanJump = FALSE;
			bReachable = ActorReachable(Enemy);
			bCanJump = TRUE;
			bCanFire = CanFireAtEnemy(FIRE_Waist ,Enemy, Extents);
			if ( fDistToEnemy > RangeAttackDistance )
				bCanFire = FALSE;

			slog("CAI : Attack, DetermineAttackAction() - bCanFire="$bCanFire);
	
			if ( bCanFire && bReachAble )
			{
				if ( FRand() < AggressiveNess * Courage ) // switched this to make it more favorable to spit
				{
					bMadeDecision = TRUE;
					GotoState('Attack','RangedAttack');
					return;
				}
				else
				{
					// we already know he is not within melee range, go get to the enemy
					bMadeDecision = TRUE;
					GotoState('Attack','MeleeAttack');
					return;
				}
			}
			else if ( bCanFire && !bReachable )
			{
				bMadeDecision = TRUE;
				GotoState('Attack','RangedAttack');
				return;
			}
			else if ( !bCanFire && bReachable )
			{
				// we already know he is not within melee range, go get to the enemy
				bMadeDecision = TRUE;
				GotoState('Attack','MeleeAttack');
				return;
			}
			else
			{
				// can't fire, can't get to 
				bMadeDecision = TRUE;
				GotoState('Attack','NoAttack');
				return;
			}
		}
		else if ( bHasRangedAttack && !bHasMeleeAttack )
		{
			bCanFire = CanFireAtEnemy( FIRE_Waist, Enemy, Extents);
			if ( fDistToEnemy > RangeAttackDistance )
				bCanFire = FALSE;

			if ( bCanFire )
			{
				bMadeDecision = TRUE;
				GotoState('Attack','RangedAttack');
			}
			else
			{
				bMadeDecision = TRUE;
				GotoState('Attack','NoAttack');
			}
			return;
		}
		else if ( !bHasRangedAttack && bHasMeleeAttack )
		{
			bReachable = ActorReachable(Enemy);
			if ( bReachable )
			{
				bMadeDecision = TRUE;
				GotoState('Attack','MeleeAttack');
			}
			else
			{
				bMadeDecision = TRUE;
				GotoState('Attack','NoAttack');
			}
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Attack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-JC1 : TakeHit, I (" $self $") Took Damage ");
		if ( bBeingEaten && self.Class==class'DS9_JerradoGroundBug')
		{
			NextState='Defend';
			NextLabel='Begin';
			CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		}
		else if ( bScatterCreature )
		{
			AlertMyComrades();
			NextState = 'RunAway';
			NextLabel = 'Begin';
			CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		}
		else
		{
			NextState='Defend';
			NextLabel='Begin';
			CreatureTakeDamage( Damage, InstigatedBy, HitLocation, Momentum, DamageType);
		}
	}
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
	dlog("CAI-JC1 : RunAway, Begin   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( FindSpecificRunAwayPoint() )
		Goto('GetToRunAwayPoint');
	else if ( FindClosestRunAwayPoint() )
		Goto('GetToRunAwayPoint');	
	else
		GotoState('Defend','Begin');

GetToRunAwayPoint:
	dlog("CAI-JC1 : RunAway, FindRunAwayPoint  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		slog("CAI-JC1 : GetToRunAwayPoint, ActorReachable  :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
		Goto('Moving');
	else
	{
		slog("CAI-JC1 : RunAway, GetToRunAwayPoint - Could Not Find A Path -"$Self);
		GotoState('AgitatedWait','Done');
	}

Moving:
	dlog("CAI-JC1 : RunAway, Moving  :"$Self);

	if (SpecialPause > 0.0)
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	Destination = MoveTarget.Location;
	if ( Self.Region.Zone.bWaterZone )
		PlaySwimming();
	else
		PlayRunning();	
	MoveToward(MoveTarget);

	Goto('Moved');

Moved:
	dlog("CAI-JC1 : RunAway, Moved   :"$Self);

	if ( MoveTarget == OrderObject || (VSize(OrderObject.Location - Self.Location) < 256) )
		Goto('Done');
	else
		Goto('GetToRunAwayPoint');

Done:
	dlog("CAI-JC1 : RunAway, Done   :"$Self);

	GotoState('Idle','Begin');
}


//*******************************************************************************
//	Dying
//*******************************************************************************
State Dying
{
ignores	HearNoise,
		Tick,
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
		BaseChange,
		Attach,
		Detach,
		TakeDamage,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Dying:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		slog("CAI-JC1 : Dying, Timer()   :"$Self);
		if ( !bHidden )
		{
			Destroy();
		}
	}

	//-----------------------------------------------------------------------------
	//	Dying:Landed
	//-----------------------------------------------------------------------------
	event Landed(vector HitNormal)
	{
		SetPhysics(PHYS_None);
	}

Begin:
	dlog("CAI-JC1 : Dying, Begin    :"$Self$" Has DIED");

	Disable('Timer');

	SetOwner(None);

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	PlayDying('Death', vect(0,0,0));	
	FinishAnim();

FinishedDeath:
	dlog("AI-JC1 : Dying, FinishedAttack   :"$Self);

	// adjust collision height, so that the player can step over
	ResizeActor( 40, 15 );

	// position the corpse
	PositionCorpse();
	
//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);

Wait:
	dlog("AI-JC1 : Dying, Wait   :"$Self);

	sleep(20);
	if ( CanTraceEnemy() )	// don't disappear if the player can still see
		Goto('Wait');
	else
	{
		Enable('Timer');
		slog("CAI - Dying, Wait - SetTimer   :"$Self);
		SetTimer(20,FALSE);
	}
}

//=====================================================================================================
//
//										Default
//										Values
//
//=====================================================================================================
