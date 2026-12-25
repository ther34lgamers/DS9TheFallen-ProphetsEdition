
//*****************************************************************************
//*****************************************************************************
//
//	DS9_GrigariShockTrooper.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_GrigariShockTrooper expands DS9_Grigari;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=GrigariShockTrooper		C3DFILE=MODELS\DS9_GrigariShockTrooper.c3d

// set to meshmap texture slot 1 ( or any slot )
#exec MESHMAP NEW MESHMAP=GrigariShockTrooper				MESH=GrigariShockTrooper
#exec MESHMAP SETTEXTURE MESHMAP=GrigariShockTrooper		NUM=1 TEXTURE=EyeFlick

#exec MESH PREATTACH MESH=GrigariShockTrooper NAME=FireGunTipLoc	ATTACHPT=GunTip SEQ=Fire		TIME=0.12

// Animation Triggers
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=PunchL		TIME=0.45	FUNCTION=PunchL
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=PunchL		TIME=0.98	FUNCTION=MissedEnemy
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=PunchR		TIME=0.45	FUNCTION=PunchR
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=PunchR		TIME=0.98	FUNCTION=MissedEnemy
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=Pound		TIME=0.45	FUNCTION=Pound
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=Pound		TIME=0.98	FUNCTION=MissedEnemy
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=Fire			TIME=0.12	FUNCTION=FireWeapon

// Sound Triggers
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=WalkF		TIME=0.310  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=WalkF		TIME=0.800  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=RunF			TIME=0.313  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=RunF			TIME=0.821  FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=DodgeR		TIME=0.495	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=DodgeR		TIME=0.598	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=DodgeL		TIME=0.495	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=DodgeL		TIME=0.598	FUNCTION=FootStep
#exec MESH NOTIFY MESH=GrigariShockTrooper SEQ=JumpLand		TIME=0.373	FUNCTION=FootStep


function PostBeginPlay()
{
	Extents.X = 2;
	Extents.Y = 2;
	Extents.Z = 2;

	AltExtents.X = 2;
	AltExtents.Y = 2;
	AltExtents.Z = 2;

	Super.PostBeginPlay();
}

// stub out for Grigari, they don't dodge
function ShotAt( actor TargetedBy )
{
}

//=============================================================================
//	RangedAttack
//=============================================================================
function FireProjectile(vector StartOffset)
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;
	local Actor		Beam;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
	Beam = Spawn(RangedProjectile ,self,'',WeaponTipLocation, Rotator(FireVector));
	if ( Beam != None )
		DS9_EMPulseRifleProj(Beam).NPCSetPower(FRand()*0.10);

}
function FireWeapon()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot firing vector
	if ( !CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents()) )
		return;

	FireProjectile( temp );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineProjectileExtents
//	Purpose:		determine the extents of the projectile which the pawn is firing
//	Parameters:		none
//	Return Val:		Vector, the extents of the projectile
//	Date:			4/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function vector DetermineProjectileExtents()
{
	return(Extents);
}


//*****************************************************************************
//	RangedAttack
//*****************************************************************************
State RangedAttack
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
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
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	RangedAttack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Acceleration = Vect(0,0,0);
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( NextState != 'Constrained' )
			{
				NextState = 'ContinueAttacking';
				NextLabel = 'Done';
			}
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		}
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
		{
			return;
		}
		
		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:DetermineRangedAttackMethod
	//-----------------------------------------------------------------------------
	function DetermineRangedAttackMethod( bool bFirePrimary )
	{
		local bool	bCrouch, bShoulder, bWaist;
		local int 	LoopCounter, ChoiceCounter;
		local bool	bFoundChoice;
		local int	Crouch, Shoulder, Waist;
		local int	Choice, WeightSum;

		LoopCounter =	0;
		ChoiceCounter = 0;
		bCrouch =		FALSE;
		bShoulder =		FALSE;
		bWaist =		FALSE;
		Crouch =		40;		// default weights
		Shoulder =		40;
		Waist =			20;
		WeightSum =		0;
		Choice =		0;

		bWaist = CanFireAtEnemy(FIRE_Waist,, DetermineProjectileExtents());
		bShoulder = FALSE;
		bCrouch = FALSE;

		if ( bWaist )
		{
			WeightSum += Waist;
			ChoiceCounter++;
			ValidAttacks[ATTACK_Mid] = 1;
		}
		else
			ValidAttacks[ATTACK_Mid] = 0;

		if ( bWaist )
		{
			GotoState('RangedAttack','Attack');
			return;
		}

		// no selection was made, assuming no valid ranged attacks
		GotoState('RangedAttack','NoAttacks');
	}


	//-----------------------------------------------------------------------------
	//	RangedAttack:TestSideStepDirection
	//-----------------------------------------------------------------------------
	function Bool TestSideStepDirection(int direction)
	{
		local vector left, right;
		local float distance;
		local vector HitLocation, HitNormal;
		local actor HitActor;
		local bool goRight, goLeft;
		local vector Extents;
		local int StepLength;
		

		Extents.X = CollisionRadius;
		Extents.Y = CollisionRadius;
		Extents.Z = CollisionHeight;
		StepLength = 72;
		HitLocation = vect(0,0,0);
		HitNormal = vect(0,0,0);
		HitActor = None;

		slog("AI-GSD : RangedAttack, TestSideStepDirection()");

		if ( direction == 1 )	// check right
		{
			//	check right
			right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
			HitActor = Trace(HitLocation, HitNormal,location+ right*StepLength, location, , Extents);
			if ( HitActor == None )
			{
				Destination = Location + Right*StepLength;
				if ( PointReachable(Destination) )
					return (TRUE);
			}
		}
		else
		{
			//	check left
			left = vector(self.Rotation) cross vect(0,0,1);
			HitActor = Trace(HitLocation, HitNormal,location+ Left*StepLength, location, , Extents);
			if ( HitActor == None )
			{
				Destination = Location + left*StepLength;
				if ( PointReachable(Destination) )
					return (TRUE);
			}
		}

		return(FALSE);
	}


Begin:
	dlog("AI : RangedAttack, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);

	Goto('CanIAttack');

CanIAttack:
	dlog("AI : RangedAttack, CanIAttack   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if ( CheckMeleeRange(Enemy) )
		GotoState('MeleeAttack','Begin');

	if ( (LastFireTime + RefireRate + Frand()) > Level.TimeSeconds )
	{
		x = DetermineTurnDirection(Enemy);
		if ( x == 1 )
			PlayTurnRight();
		else if ( x == 2 );
			PlayTurnLeft();

		TurnToward(Enemy);		//keep facing the enemy
		if ( FRand() < 0.50 )
		{
			dlog("AI-GSD : RangedAttack, CanIAttack - Refire Delay, Going to defenesiveStance   :"$Self);
			GotoState('DefensiveStance','DetermineAMove');
		}
		else
			Goto('WaitToAttack');
	}
	else
		Goto('ReadyToAttack');

ReadyToAttack:
	dlog("AI : RangedAttack, ReadyToAttack   :"$Self);

	TurnToward(Enemy);

	DetermineRangedAttackMethod( TRUE );

Attack:
	dlog("AI-GSD : RangedAttack, Attack  :"$Self);
	
	PlayRangedAttack();
	FinishAnim();
	
	Goto('FinishedAttack');

WaitToAttack:
	dlog("AI-GSD : RangedAttack, WaitToAttack   :"$Self);

	TurnToward(Enemy);

	if ( !CanTraceEnemy() )
		Goto('FinishedAttack');
	else
	{
		PlayWaitingAgro();
		FinishAnim();
		Goto('CanIAttack');
	}

NoAttacks:
	dlog("AI-GSD : RangedAttack, NoAttacks   :"$Self);
	
	GotoState('DefensiveStance','DetermineAMove');

FinishedAttack:
	dlog("AI-GSD : RangedAttack, FinishedAttack   :"$Self);

	if ( VSize(Enemy.Location - Location) < 64+CollisionRadius )
	{
		if ( ValidMoves[MOVE_TacticalRetreat] != 0 && TestRetreat())
		{
			GotoState('TacticalRetreat','Begin');
		}
	}

	ResetAttacks();

	GotoState('ContinueAttacking', 'Done');
}


//*****************************************************************************
//	DefensiveStance
//*****************************************************************************
State DefensiveStance
{
ignores	EncroachingOn,
		EncroachedBy,
		HearNoise,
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
	//	DefensiveStance:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( NextState != 'Constrained' )
			{
				NextState = 'DefensiveStance';
				NextLabel = 'Begin';
			}
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		}
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
		{
			return;
		}

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local float AttackChoice;
		local float DistToEnemy;
		local bool	bCanFireAtEnemy;

		bCanFireAtEnemy = CanFireAtEnemy(FIRE_Waist,, DetermineProjectileExtents());

		DistToEnemy = VSize(Enemy.Location - Location);

		AttackChoice = (0.5*FRand()) + ( 0.6 * Aggressiveness * Courage );

		if ( !bCanFireAtEnemy && ActorReachable(Enemy) && ( DistToEnemy > ClosingRange || !CanTraceEnemy() ) )
		{
			dlog("AI-GSD : DefensiveStance, DetermineAction - Going to PursueEnemy  :"$Self);
			GotoState('PursueEnemy','Begin');
			return;
		}

		// first check if still within "Tactical Range"
		if ( DistToEnemy > ClosingRange )
		{
			OrderObject = Enemy;
			if ( GetDestination() )
			{
				slog("AI : DefensiveStance, DetermineAction(), Enemy Out of range, going to charging to close  :"$Self);
				GotoState('DefensiveStance','Charging');
				return;
			}
			else
			{
				if ( !bCanFireAtEnemy )
				{
					slog("AI-GSD : DefensiveStance, DetermineAction() - Enemy Out of Range, but can't get to, and cant shoot   :"$Self);
					GotoState('DefensiveStance','NoAttacks');
					return;
				}
				else
				{
					slog("AI-GSD : DefensiveStance, DetermineAction() - Enemy Out of Range, but can't get to, going to Ranged Attack   :"$Self);
					GotoState('DefensiveStance','RangedAttack');
					return;
				}
			}
		}

		if ( StimLevel < -0.5 || AttackChoice < 0.2 )
		{
			slog("AI : DefensiveStance, DetermineAction() = FallBack   :"$Self);
			GotoState('DefensiveStance','FallBack');
			return;
		}
		else if ( StimLevel < 0 || AttackChoice < 0.9 )
		{	
			if ( bCanFireAtEnemy )
			{
				slog("AI : DefensiveStance, DetermineAction() - RangedAttack  :"$Self);
				GotoState('DefensiveStance','RangedAttack');
				return;
			}
			else
			{
				slog("AI : DefensiveStance, DetermineAction() - Wanted to Range Attack, but can't shoot - going to move  :"$Self);
				GotoState('DefensiveStance','DetermineAMove');
				return;
			}
		}
		else
		{	
			slog("AI : DefensiveStance, DetermineAction() - TacticalMove   :"$Self);
			GotoState('DefensiveStance','DetermineAMove');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineMove()
	{
		local float AttackChoice;

		AttackChoice = (0.5*FRand()) + ( 0.6 * Aggressiveness * Courage );

		if ( AttackChoice < 0.05 )
		{
			slog("AI-GSD : DefensiveStance, DetermineMove() - Tactical Retreat  :"$Self);
			GotoState('DefensiveStance','TacticalRetreat');
			return;
		}
		else if ( AttackChoice < 0.4 )
		{
			slog("AI-GSD : DefensiveStance, DeteremineMove() - TacticalAdvance  :"$Self);
			GotoState('DefensiveStance','TacticalAdvance');
			return;
		}
		else
		{
			slog("AI-GSD : DefensiveStance, DetermineMove() - Charge  :"$Self);
			GotoState('DefensiveStance','Charging');
			return;
		}				
	}


Begin:
	dlog("AI : DefensiveStance, Begin  :"$Self);

	bIsAttacking = TRUE;

	// sanity checks
	if ( !ValidEnemy() )
	{
		dlog("AI : DefensiveStance, Begin - Not Valid Enemy   :"$Self);
		ChooseNextState();
	}

	// check for dangers on the ground
	if ( CheckForHazards() )
		GotoState('AvoidHazard','Begin');

	if ( Orders == HardGuard || bIsGuarding )
		GotoState('DefendSpot','Begin');

	// check, if already under orders
	if ( bIsUnderOrders )
	{
		// carry out those orders
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		bIsUnderOrders = FALSE;
		GotoState(OrdersState, OrdersLabel);
	}

	Goto('DetermineAction');


DetermineAMove:
	dlog("AI : DefensiveStance, DetermineTacticalMove  :"$Self);

	DetermineMove();

	// no atack or move, if here
	GotoState('Holding','Begin');

//====  Attacks  ==============================
RangedAttack:
	dlog("AI : DefensiveStance, RangedAttack   :"$Self);

	Acceleration = Vect(0,0,0);

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('RangedAttack','Begin');
	
//====  Moves  ==============================
RunAway:
	dlog("AI : DefensiveStance, RunAway   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('RunAway','Begin');

FallBack:
SideStep:
TacticalMove:
TacticalAdvance:
	dlog("AI : DefensiveStance, TacticalAdvance   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('TacticalAdvance','Begin');

Charging:
	dlog("AI : DefensiveStance, Charging    :"$Self);

	LastRangeAttack = 0;

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('Charging','Begin');

NoAttacks:
	dlog("AI : DefensiveStance, NoAttacks   :"$Self);

	if ( ActorReachable(Enemy) )
	{
		Goto('Charging');
	}
	else
	{
		GotoState('Holding','Begin');
	}
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
