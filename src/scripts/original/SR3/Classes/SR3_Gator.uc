
//=============================================================================
//
// SR3_Gator
//
//=============================================================================

class SR3_Gator expands DS9_CreatureAI;


#exec MESH C3DIMPORT MESH=SR3_Gator	C3DFILE=MODELS\SR3_Gator.c3d

#exec MESH NOTIFY MESH=SR3_Gator	SEQ=Attack		TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Gator	SEQ=Attack		TIME=0.90	FUNCTION=MissedBiteAtEnemy		

#exec MESH NOTIFY MESH=SR3_Gator	SEQ=AttackWater	TIME=0.10	FUNCTION=BiteAtEnemy		
#exec MESH NOTIFY MESH=SR3_Gator	SEQ=AttackWater	TIME=0.90	FUNCTION=MissedBiteAtEnemy		

#exec MESH NOTIFY MESH=SR3_Gator	SEQ=Run			TIME=0.25	FUNCTION=PlaySteps
#exec MESH NOTIFY MESH=SR3_Gator	SEQ=Run			TIME=0.75	FUNCTION=PlaySteps

#exec MESH NOTIFY MESH=SR3_Gator	SEQ=Swim		TIME=0.33	FUNCTION=PlaySwim
#exec MESH NOTIFY MESH=SR3_Gator	SEQ=Swim		TIME=0.66	FUNCTION=PlaySwim

//AUDIO
#exec AUDIO IMPORT NAME=Roar1 FILE=sounds\Gator_Pissed_1.Wav
#exec AUDIO IMPORT NAME=Roar2 FILE=sounds\Gator_Pissed_2.Wav
//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Roar3 FILE=sounds\Gator_Pissed_3.Wav

//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Attack1 FILE=sounds\Gat_attck_1.wav
//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Attack2 FILE=sounds\Gat_attck_2.wav
//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Attack3 FILE=sounds\Gat_attck_1.wav
//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Attack4 FILE=sounds\Gat_attck_2.wav
//<Simon 00-06-16>
//<Simon 00-06-16>#exec AUDIO	IMPORT NAME=Attack5	FILE=sounds\SR3_Deepseafish_bite1.wav
//<Simon 00-06-16>#exec AUDIO	IMPORT NAME=Attack6	FILE=sounds\SR3_Deepseafish_bite2.wav
//<Simon 00-06-16>#exec AUDIO	IMPORT NAME=Attack7	FILE=sounds\SR3_Deepseafish_bite3.wav

#exec AUDIO IMPORT NAME=Attack1 FILE=sounds\Gat_attck_1.wav
#exec AUDIO IMPORT NAME=Attack2 FILE=sounds\Gat_attck_2.wav

#exec AUDIO	IMPORT NAME=Attack3	FILE=sounds\SR3_Deepseafish_bite1.wav
#exec AUDIO	IMPORT NAME=Attack4	FILE=sounds\SR3_Deepseafish_bite2.wav

#exec AUDIO IMPORT NAME=URoar FILE=sounds\Gator_Roar_wtr_1.wav

#exec AUDIO IMPORT NAME=Run1 FILE=sounds\Raptor_Run_1.wav
#exec AUDIO IMPORT NAME=Run2 FILE=sounds\Raptor_Run_2.wav
//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Run3 FILE=sounds\Raptor_Run_3.wav
//<Simon 00-06-16>#exec AUDIO IMPORT NAME=Run4 FILE=sounds\Raptor_Run_4.wav

#exec AUDIO IMPORT NAME=GDeath FILE=sounds\Gator_death.wav

#exec OBJ LOAD FILE=..\Sounds\DS9_Underwater.uax

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// order modifiers
//var(Orders)		enum						EOrders
//{
//	Idle,
//	Patroling,
//	NoOrders
//} Orders;

Var()				float					WaterTerritoryRadius;

Var					Vector					LastTicLoc;

// used by Idle state
Var					bool					bFoundPlayer;
Var					bool					bFoundPrey;
Var					bool					bLayingDown;

// used by AcquiredPlayer State
Var					bool					bStraightMoving;
Var					float					AcquirePlayerTime;
Var					float					FirstScowlRange;

// used by Attack State
var					bool					bBegunToAttack;
var					bool					bPursuing;

Var					Vector					WaterSurfaceLocation;

Var					Vector					EnemyWaterEntryLocation;
Var					bool					bGettingToWaterEdge;

// used by SwimAttack State
Var					bool					bGoingToShore;
Var					bool					bDrifting;
Var					bool					bWaterCharging;
Var					bool					bOutOfWater;
Var					float					OutOfWaterTime;
Var					Pawn					tempEnemy;

// used by SwimIdle State
Var					float					SetWaterSpeed;

Var					float					SeeEnemyTime;

Var					SR3_DeepSeaFishBubbles	bubbles;

//<Simon 00-06-16>Var					SOUND					Roar[3];
Var					SOUND					Roar[2];
//<Simon 00-06-16>Var					SOUND					AttackSound[7];
Var					SOUND					AttackSound[4];
//<Simon 00-06-16>Var					SOUND					FStep[4];
Var					SOUND					FStep[2];
Var					SOUND					UnderWater;
Var					SOUND					SwimSound[5];
Var					SOUND					LandDeath;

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
	//log("Called Dummy SR3Raptor Function - TweenToRangeAttack");
	Error("Dummy Function Call");	
}

function TweenToMeleeAttack( float TweenTime )
{
	TweenAnim('Attack', TweenTime );
}

function TweenToFighter( float TweenTime )
{
	TweenAnim('Idle1', TweenTime );
}

function TweenToLunge( float TweenTime )
{
	TweenAnim('Run', TweenTime );
}

function PlayAcquisitionIdle()
{
	PlayIdle1();
}

function PlayIdle()
{
	local float temp;

	if ( Self.Region.Zone.bWaterZone )
		PlaySwimming();
	else
	{
		temp = FRand();

		if ( temp < 0.50 )
			PlayIdle1();
		else
			PlayIdle2();
	}
}

function PlayIdle1()
{
	PlayAnim('Idle1', 1.5, 0.05 );
}

function PlayIdle2()
{
	PlayAnim('Idle2', 1.5, 0.05 );
}

function PlayTurning()
{
	PlayAnim('TurnL', 1.5, 0.05 );
}

function PlayScurrying()
{
	LoopAnim('Run', 1.5, 0.05, );
}

function PlayLunge()
{
	PlayAnim('Run', 1.5, 0.05 );
}

function PlayJumpDown()
{
	PlayAnim('Run', 1.5, 0.05 );
}

function PlayInAir()
{
	PlayAnim('Run', 1.5, 0.05 );
}

function PlayLanding()
{
	PlayAnim('Run', 1.5, 0.05 );
}

function PlaySwimming()
{
	LoopAnim('Swim', 2.5, 0.05 );
}

function PlayWalking()
{
	LoopAnim('Walk', 2.5, 0.05, );
}

function PlayRunning()
{
	LoopAnim('Run', 1.5, 0.05, );
}

function PlayMeleeAttack()
{
	if ( Self.Region.Zone.bWaterZone )
	{
		PlayMeleeBite1();
	}
	else
	{
		PlayMeleeBite2();
	}
}

function PlayMeleePounce()
{
	PlayAnim('Run', 1.5, 0.05);
}

function PlayMeleeBite1()
{
	local int temp;

	PlaySwim();
	
//<Simon 00-06-16>	temp = Rand(3);
//<Simon 00-06-16>	PlaySound(AttackSound[4+temp], SLOT_None, 1.0 );
	PlaySound(AttackSound[2 + Rand(2)], SLOT_None, 1.0 );
	PlayAnim('AttackWater', 1.5, 0.05);
}

function PlayMeleeBite2()
{
//<Simon 00-06-16>	Local float temp;

//<Simon 00-06-16>	temp = FRand();

	if ( Enemy!=None && Self.Region.Zone.bWaterZone && Enemy.Region.Zone.bWaterZone )
	{
//<Simon 00-06-16>		if ( temp < 0.25 )
//<Simon 00-06-16>			PlaySound(AttackSound[0], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else if ( temp < 0.5 )
//<Simon 00-06-16>			PlaySound(AttackSound[1], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else if ( temp < 0.75 )
//<Simon 00-06-16>			PlaySound(AttackSound[2], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else
//<Simon 00-06-16>			PlaySound(AttackSound[3], SLOT_None, 1.0, TRUE);

			PlaySound(AttackSound[Rand(2)], SLOT_None, 1.0, TRUE);

	}

	PlayAnim('Attack', 1.5, 0.05);
}

function PlayCharging()
{
	PlayAnim('Run', 1.5, 0.05);
}

function PlayScowl()
{
	local float temp;

	if ( Enemy!=None && !Self.Region.Zone.bWaterZone && !Enemy.Region.Zone.bWaterZone )
	{
//<Simon 00-06-16>		temp = FRand();

//<Simon 00-06-16>		if ( temp < 0.33 )
//<Simon 00-06-16>			PlaySound(Roar[0], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else if ( temp < 0.66 )
//<Simon 00-06-16>			PlaySound(Roar[1], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else
//<Simon 00-06-16>			PlaySound(Roar[2], SLOT_None, 1.0, TRUE);

			PlaySound(Roar[Rand(2)], SLOT_None, 1.0, TRUE);
	}
	else if ( Enemy!=None && Self.Region.Zone.bWaterZone && Enemy.Region.Zone.bWaterZone )
		PlaySound(UnderWater, SLOT_None, 1.0, TRUE);

	PlayAnim('Roar', 1.5, 0.05);
}

function PlayDying(name DamageType, vector HitLoc)
{
	if ( Self.Region.Zone.bWaterZone )
		PlayWaterDeath();
	else
		PlayDeath();
}

Function PlayDeath()
{
	PlaySound( LandDeath, SLOT_None, 1.0);

	PlayAnim('Death', 1.5, 0.05 );
}

function PlayWaterDeath()
{
	PlayAnim('DeathWater', 1.5, 0.05 );
}

function PlayFrontHit()
{
	if ( self.Region.Zone.bWaterZone )
		PlayAnim('HitWater', 1.5, 0.05);
	else
		PlayAnim('Hit', 1.5, 0.05 );
}

function PlayBackHit()
{
	if ( self.Region.Zone.bWaterZone )
		PlayAnim('HitWater', 1.5, 0.05);
	else
		PlayAnim('Hit', 1.5, 0.05 );
}

function PlayHitRight()
{
	if ( self.Region.Zone.bWaterZone )
		PlayAnim('HitWater', 1.5, 0.05);
	else
		PlayAnim('Hit', 1.5, 0.05 );
}
  	
function PlayHitLeft()
{
	if ( self.Region.Zone.bWaterZone )
		PlayAnim('HitWater', 1.5, 0.05);
	else
		PlayAnim('Hit', 1.5, 0.05 );
}

function LoopCharging()
{
	LoopAnim('Run', 1.5 );
}

function PlayTurnRight()
{
	PlayAnim('TurnR', 1.5, 0.05 );
}

function PlayTurnLeft()
{
	PlayAnim('TurnL', 1.5, 0.05 );
}

function PlayGetOutOfWater()
{
	PlayAnim('WaterLand', 1.5, 0.05 );
}

function PlayGetInWater()
{
	PlayAnim('LandWater', 1.5, 0.05 );
}


//=============================================================================
//	General Functions
//=============================================================================
Function PlaySwim()
{
	local float temp;

	temp = FRand();

	CreateBubbles();

	if ( Enemy == None )
		return;

	if ( Self.Region.Zone.bWaterZone && Enemy.Region.Zone.bWaterZone )
	{
		if ( temp < 0.2 )
			PlaySound(SwimSound[0], SLOT_None, 0.5, TRUE);
		else if ( temp < 0.4 )
			PlaySound(SwimSound[1], SLOT_None, 0.5, TRUE);
		else if ( temp < 0.6 )
			PlaySound(SwimSound[2], SLOT_None, 0.5, TRUE);
		else if ( temp < 0.8 )
			PlaySound(SwimSound[3], SLOT_None, 0.5, TRUE);
		else
			PlaySound(SwimSound[4], SLOT_None, 0.5, TRUE);
	}
}

Function PlaySteps()
{
//<Simon 00-06-16>	local float temp;

//<Simon 00-06-16>	temp = FRand();
	
	if ( Enemy == None )
		return;

	if ( !Self.Region.Zone.bWaterZone && !Enemy.Region.Zone.bWaterZone )
	{
			PlaySound(FStep[Rand(2)], SLOT_None, 1.0, TRUE);

//<Simon 00-06-16>		if ( temp < 0.25 )
//<Simon 00-06-16>			PlaySound(FStep[0], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else if ( temp < 0.5 )
//<Simon 00-06-16>			PlaySound(FStep[1], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else if ( temp < 0.75 )
//<Simon 00-06-16>			PlaySound(FStep[2], SLOT_None, 1.0, TRUE);
//<Simon 00-06-16>		else
//<Simon 00-06-16>			PlaySound(FStep[3], SLOT_None, 1.0, TRUE);
	}
}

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

function MissedBiteAtEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();
}

function CreateBubbles()
{
	if( Level.bHighDetailMode == false )
		return;

	if ( FRand() < 0.3 )
	{
		if ( Self.Region.Zone.bWaterZone )
			Spawn( class'DS9_BubbleBurst', self,, Location, Rotation );
	}
}


// reset state, goes back to what this creature was doing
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

function PostBeginPlay()
{
	Super.PostBeginPlay();

	bBegunToAttack = FALSE;
	SetWaterSpeed = WaterSpeed;
}

function PreSetMovement()
{
	bCanJump = TRUE;
	bCanWalk = TRUE;
	bCanSwim = TRUE;
	bCanFly = FALSE;
	MinHitWall = -0.6;
	bCanOpenDoors = FALSE;
	bCanDoSpecial = FALSE;
}

function bool CheckMeleeRange(optional float Distance)
{
	local actor HitActor;
	local vector HitLocation, HitNormal;

	// if set to 0, function determines the distance
	if ( Distance == 0 )
		Distance = VSize(Enemy.Location - Location);

	if ( Distance > (MeleeRange + CollisionRadius) )
		return(FALSE);

	if ( Distance < MeleeRange*0.8 )
		return(FALSE);

	HitActor = Trace(HitLocation, HitNormal, Enemy.Location, Self.Location );
	if ( HitActor == None || HitActor == Enemy || HitActor == Self )
		return(TRUE);
	else
		return(FALSE);
	
}


//*******************************************************************************
//	Idle
//*******************************************************************************
State Idle
{
ignores	HearNoise,
		Bump,
		Tick,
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
		Timer,
		HitWall,
		Falling,
		Landed,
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

Begin:
	if ( Self.Region.Zone.bWaterZone )
		GotoState('SwimIdle','Begin');
	else
		GotoState('LandIdle','Begin');
}

//*******************************************************************************
//	LandIdle
//*******************************************************************************
State LandIdle
{
ignores	AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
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
	//	LandIdle:ZoneChange
	//-----------------------------------------------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
			GotoState('SwimIdle','GetInWater');
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('LandIdle','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('LandIdle','Landed');
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Gat : TakeHit, I (" $self $") Took Damage ");
		Enemy = Pawn(InstigatedBy);
		NextState = 'Acquisition';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
		{
			Enemy = Pawn(Other);
			GotoState('Acquisition','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() || CheckAwarenessRadius() )
		{
			DetermineEnemy();
			if ( bAlarmRunner )
			{
				NextState = '';
				NextLabel = '';
				GotoState('Sequence','Begin');
			}
			else
				GotoState('Acquisition','Begin');
			return;
		}

		if ( Self.Region.Zone.bWaterZone )
			GotoState('SwimIdle','GetInWater');
	}

	//-----------------------------------------------------------------------------
	//	LandIdle:AdjustLocation
	//-----------------------------------------------------------------------------
	function vector AdjustLocation()
	{
		local vector temp;
		local vector GroundNormal;
		local vector DirVect;
		local vector NormalComp;
		local vector HitLocation;
		local actor	 HitActor;

		Temp = Location;
		Temp.Z -= 50;
		
		HitActor = Trace(HitLocation, GroundNormal, Temp );

		DirVect = vector( Rotation );

		NormalComp = ( DirVect dot GroundNormal ) * GroundNormal;

		DirVect -= NormalComp;

//		BroadCastMessage("DirVect ="$DirVect);
		slog("DirVect ="$DirVect);

		return( DirVect + Location );
	}

GetOutofWater:
	dlog("CAI-Gat : LandAttack, GetOutOfWater   :"$Self);

	PlayGetOutOfWater();
	FinishAnim();

	Acceleration = Vect(0,0,0);

	SetPhysics(PHYS_Walking);
	TurnTo(AdjustLocation());

	Goto('Begin');

Begin:
	dlog("CAI-Gat : LandIdle, Begin   :"$self);

	Acceleration = Vect(0,0,0);

	Goto('Idle');

Idle:
	dlog("CAI-Gat : LandIdle, Idle   :"$self);

	PlayIdle();
	FinishAnim();

	Goto('Idle');

Jumped:
	Goto('Idle');

Landed:
	Goto('Idle');

}

//*******************************************************************************
//	SwimIdle
//*******************************************************************************
State SwimIdle
{
ignores	AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		Falling,
		Landed,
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
	//	SwimIdle:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Gat : TakeHit, I (" $self $") Took Damage ");

		Enemy = Pawn(InstigatedBy);
		NextState = 'Acquisition';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
		{
			Enemy = Pawn(Other);
			GotoState('Acquisition');
		}
		else if ( Other.IsA('Pawn') )
			Super.Bump(Other);

	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() || CheckAwarenessRadius() )
		{
			DetermineEnemy();
			if ( bAlarmRunner )
				GotoState('Sequence','Begin');
			else
			{
				MoveTarget = FindPathToward(Enemy);
				if ( MoveTarget != None )
					GotoState('Acquisition','Begin');
			}
			return;
		}
		if ( !Self.FootRegion.Zone.bWaterZone )
			GotoState('LandIdle','GetOutOfWater');
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:HitWall
	//-----------------------------------------------------------------------------
	function HitWall( vector HitNormal, actor Wall )
	{
		GotoState('SwimIdle','StartWander');
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:TestDestination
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
	//	SwimIdle:PickDestination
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

		pickdir.Z = 0;
		if (XY >= 0.6)
			pickdir = Normal(pickdir);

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
	//	SwimIdle:ZoneChange
	//-----------------------------------------------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	{
		if ( !NewZone.bWaterZone )
			GotoState('LandIdle','GetOutOfWater');
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:HeadZoneChange
	//-----------------------------------------------------------------------------
	function HeadZoneChange( ZoneInfo NewZone )
	{
		local vector DownVect;

		DownVect.X = 0;
		DownVect.Y = 0;
		DownVect.Z = -0.57;

		// only leave this state when feet are out of the water
		if ( !NewZone.bWaterZone )
		{
			AddVelocity(DownVect*50);
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:PickANode
	//-----------------------------------------------------------------------------
	function bool PickANode()
	{
		local NavigationPoint	NavP;
		local NavigationPoint	Points[10];
		local int				x, Choice;

		x = 0;

//		foreach RadiusActors( class'NavigationPoint', NavP, 1200 )
		foreach RadiusPathNodes( class'NavigationPoint', NavP, 1200, Self.Location )
		{
			if ( x < 10 )
			{
				if ( ActorReachable(NavP) )
				{
					Points[x] = NavP;
					x++;

					if ( x == 10 )
						break;
				}
			}
		}

		if ( x > 0 )
		{
			Choice = Rand(x);
			OrderObject = Points[Choice];
			Destination = Points[Choice].Location;
			return( TRUE );
		}
		else
		{
			OrderObject = None;
			return( FALSE );
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		WaterSpeed = 0.3 * SetWaterSpeed;
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		WaterSpeed = SetWaterSpeed;
	}

	//-----------------------------------------------------------------------------
	//	SwimIdle:PlaySlowSwimming
	//-----------------------------------------------------------------------------
	function PlaySlowSwimming()
	{
		LoopAnim('Swim', 0.5, 0.05 );
	}

GetInWater:
	dlog("CAI-Gat : SwimIdle, GetinWater   :"$self);

	PlayGetInWater();
	FinishAnim();

	Goto('Begin');

Begin:
	dlog("CAI-Gat : SwimIdle, Begin    :"$Self);

	SetPhysics(PHYS_Swimming);

SwimAround:
	dlog("CAI-Gat : SwimIdle, SwimAround   :"$Self);

	if ( PickANode() )
		Goto('GetThere');
	else
		Goto('StartWander');

StartWander:
	dlog("CAI-Gat : SwimIdle, StartWander   :"$Self);

	if ( !PickDestination() )
		Goto('GetToNetwork');
	else
	{
		PlaySwimming();
		MoveTo(Destination, WaterSpeed);
	
		Goto('SwimAround');
	}

GetToNetwork:
	dlog("CAI-Gat : SwimIdle, GetToNetwork   :"$Self);

	if ( !FindNodeNearActor(Self) )
		Goto('SitIdle');
	else
		Goto('GetThere');

GetThere:
	dlog("CAI-Gat : SwimIdle, GetThere  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
	{
		Goto('Moving');
	}
	else
		Goto('StartWander');

Moving:
	dlog("CAI-Gat : SwimIdle, Moving    :"$Self);

	PlaySwimming();
	MoveToward(MoveTarget, WaterSpeed);

	Goto('GotThere');

GotThere:
	dlog("CAI-Gat : SwimIdle, GotThere   :"$Self);

	if ( MoveTarget == OrderObject )
		Goto('SwimAround');
	else
		Goto('GetThere');

Turn:
	dlog("CAI-Gat : SwimIdle, Turn   :"$Self);

	Acceleration = Vect(0,0,0);

	TurnDir = (CollisionRadius+50)*VRand();
	TurnDir.Z = 0;
	if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
		TurnDir *= -1;
	TurnTo(Location + TurnDir);

	Goto('StartWander');

FloatToSurface:

IdleAtSurface:


SitIdle:
	dlog("CAI-Gat : SwimIdle, SitIdle   :"$Self);

	Acceleration = Vect(0,0,0);
	PlaySlowSwimming();

}


//*******************************************************************************
//	Attack
//*******************************************************************************
State Attack
{
ignores	HearNoise,
		Bump,
		Tick,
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
		Timer,
		HitWall,
		Falling,
		Landed,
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

Begin:
	Goto('WhatToDo');

WhatToDo:
	bIsAttacking = TRUE;

	if ( Self.Region.Zone.bWaterZone )
		GotoState('SwimAttack','Begin');
	else
		GotoState('LandAttack','Begin');
}

//*******************************************************************************
//	KillFish
//*******************************************************************************
State KillFish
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
		Timer,
		HitWall,
		Falling,
		Landed,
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
	//	KillFish:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( CheckMeleeRange(0) )
		{
			NextState = 'KillFish';
			NextLabel = 'Done';
			GotoState('Melee','Begin');
			return;
		}
	}

Begin:
	dlog("CAI-Gat : KillFish, Begin   :"$self);

	if ( !ValidEnemy(Enemy) )
		Goto('Done');

	PlaySwimming();	
	MoveToward(Enemy, WaterSpeed*SwimmingSpeed );

Done:
	dlog("CAI-Gat : KillFish, Done   :"$self);

	Enemy = tempEnemy;
	GotoState('Acquisition','Begin');
}


//*******************************************************************************
//	SwimAttack
//*******************************************************************************
State SwimAttack
{
	//-----------------------------------------------------------------------------
	//	SwimAttack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		if ( (Self.Region.Zone.bWaterZone ) && (Physics != PHYS_Swimming) )
		{
			SetPhysics(PHYS_Swimming);
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( PickWallAdjust() )
		{
			Disable('HitWall');
			GotoState('SwimAttack','WallAdjust');
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
//		if ( Other!=Enemy )
//			GotoState('SwimAttack','Turn');
		
		if ( Other.IsA('SR3_DeepSeaFish') )
		{
			if ( FRand() < 0.20 )
			{
				tempEnemy = Enemy;
				Enemy = pawn(Other);
				GotoState('KillFish','Begin');
				return;
			}
		}
		else if ( Other.IsA('Pawn') )
			Super.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'SwimAttack';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( CheckMeleeRange(0) )
		{
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('Melee','Begin');
			return;
		}

		if ( bWaterCharging )
		{
			if ( !ActorReachable(Enemy) )
			{
				GotoState('SwimAttack','DetermineAction');
				return;
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:HeadZoneChange
	//-----------------------------------------------------------------------------
	function HeadZoneChange( ZoneInfo NewZone )
	{
		local vector DownVect;

		DownVect.X = 0;
		DownVect.Y = 0;
		DownVect.Z = -0.57;

		// only leave this state when feet are out of the water
		if ( !NewZone.bWaterZone )
		{
			AddVelocity(DownVect*50);
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:FootZoneChange
	//-----------------------------------------------------------------------------
	function FootZoneChange( ZoneInfo NewZone )
	{
		// only leave this state when feet are out of the water
		if ( !NewZone.bWaterZone )
		{
			WaterSurfaceLocation = Location;
			GotoState('LandAttack','GetOutofWater');
		}
	}



Begin:
	dlog("CAI-Gat : SwimAttack, Begin   :"$Self);

	bWaterCharging = FALSE;

DetermineAction:
	dlog("CAI-Gat : SwimAttack, DetermineAction   :"$Self);

	if ( ActorReachable(Enemy) )
		Goto('WaterCharge');
	else
	{
		if ( FindNodeNearActor(Enemy) )
		{
			MoveTarget = FindPathToward(OrderObject);
			if ( MoveTarget == None )
				Goto('CantMove');
			else
				Goto('GetToPlayer');
		}
		else
			Goto('CantMove');
	}

GetToPlayer:
	dlog("CAI-Gat : SwimAttack, GetToPlayer  :"$Self);

	bWaterCharging = FALSE;

	PlaySwimming();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
		Goto('GotThere');
	else
		Goto('DetermineAction');

GotThere:
	dlog("CAI-Gat : SwimAttack, GotThere  :"$Self);

	Goto('DetermineAction');

WaterCharge:
	dlog("CAI-Gat : SwimAttack, WaterCharge  :"$Self);
	
	bWaterCharging = TRUE;

	PlaySwimming();
	MoveToward(Enemy);

	bWaterCharging = FALSE;

	Goto('GotThere');

CantMove:
	dlog("CAI-Gat : SwimAttack, CantMove  :"$Self);

	GotoState('AgitatedWait','Begin');

WallAdjust:
	dlog("CAI-Gat : SwimAttack, WallAdjust   :"$Self);

	PlaySwimming();
	MoveTo(Destination);

	Enable('HitWall');
	Goto('DetermineAction');

WaterIdle:
	dlog("CAI-Gat : SwimAttack, WaterIdle   :"$self);

	bWaterCharging = FALSE;
	Acceleration = Vect(0,0,0);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();
	
	PlayIdle();
	FinishAnim();

	Goto('DetermineAction');

GetInWater:
	dlog("CAI-Gat : SwimAttack, GetinWater   :"$self);

	bWaterCharging = FALSE;

	PlayGetInWater();
	FinishAnim();

	SetPhysics(PHYS_Swimming);

	Goto('DetermineAction');

GetToShore:
	dlog("CAI-Gat : SwimAttack, GetToShore   :"$self);

	bWaterCharging = FALSE;
	bGoingToShore = TRUE;

	PlaySwimming();
	MoveTo(EnemyWaterEntryLocation, WaterSpeed*SwimmingSpeed);

	if ( ActorReachable( Enemy ) )
	{
		bGoingToShore = FALSE;
		GotoState('LandAttack','GetOutofWater');
	}
	else
		GotoState('Idle','Begin');

}

//*******************************************************************************
//	SwimAttack
//*******************************************************************************
State SwimAttack2
{
ignores	HearNoise,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Touch,
		UnTouch,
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
	//	SwimAttack:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( PickWallAdjust() )
		{
			Disable('HitWall');
			GotoState('SwimAttack','WallAdjust');
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other!=Enemy )
			GotoState('SwimAttack','Turn');
		
		if ( Other.IsA('SR3_DeepSeaFish') )
		{
			if ( FRand() < 0.20 )
			{
				tempEnemy = Enemy;
				Enemy = pawn(Other);
				GotoState('KillFish','Begin');
				return;
			}
		}
		else if ( Other.IsA('Pawn') )
			Super.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Gat : TakeHit, I (" $self $") Took Damage ");

		Enemy = Pawn(InstigatedBy);
		NextState = 'SwimAttack';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( bTerritorial && (VSize(StartingLocation - Location) > WaterTerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > WaterTerritoryRadius) )
		{
			bGettingToWaterEdge = FALSE;
			GotoState('SwimAttack','WaterIdle');
			return;
		}
		
		if ( CheckMeleeRange(0) )
		{
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('Melee','Begin');
			return;
		}

		// if the enemy is not in the water, move toward it's location,
		// since this is a tick, we should know the relative position from which
		// it exited the water, go to that location
		// in doing so, creature continues towards the enemy and has a very
		// good chance that it is a good place to exit the water
		if ( Enemy != None && (Enemy.Physics == PHYS_Walking) && !bGoingToShore)
		{
			if ( ActorReachable(Enemy) )
			{
				EnemyWaterEntryLocation = Enemy.Location;
				GotoState('SwimAttack','GetToShore');
			}
			else
				GotoState('AgitatedWait','Begin');
			return;
		}

		if ( (abs(Enemy.Location.Z - Self.Location.Z) > (3*Self.CollisionHeight)) && !bDrifting && (VSize(Enemy.Location-Self.Location)<(500+CollisionRadius)) && !bGoingToShore )
		{
			// enemy is too far below or above to get too
			GotoState('SwimAttack','Drift');
			return;
		}
		
		if ( !bWaterCharging && !bDrifting && (VSize(Enemy.Location-Location)< 512) )
			GotoState('SwimAttack','WaterCharge');

		if ( !Self.Region.Zone.bWaterZone )
		{
			bOutOfWater = TRUE;
			OutOfWaterTime += DeltaTime;
			if ( OutOfWaterTime + 100 < Level.TimeSeconds )
				GotoState('LandAttack','Begin');
		}
		else
		{
			bOutOfWater = FALSE;
			OutOfWaterTime = Level.TimeSeconds;
		}

	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:FootZoneChange
	//-----------------------------------------------------------------------------
	function FootZoneChange( ZoneInfo NewZone )
	{
		// only leave this state when feet are out of the water
		if ( !NewZone.bWaterZone )
		{
			WaterSurfaceLocation = Location;
			GotoState('LandAttack','GetOutofWater');
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		if ( Self.Region.Zone.bWaterZone && (Physics != PHYS_Swimming) )
		{
			SetPhysics(PHYS_Swimming);
		}
	}

	//-----------------------------------------------------------------------------
	//	SwimAttack:GetDriftVector
	//-----------------------------------------------------------------------------
	function Vector GetDriftVector()
	{
		local vector temp;

		temp = Vector(Rotation);
//		temp.Z = 0;
		
		temp = Normal(Temp);

		return(Temp);
	}


	//-----------------------------------------------------------------------------
	//	SwimAttack:DetermineAttackAction
	//-----------------------------------------------------------------------------
	function DetermineAttackAction()
	{
		local float temp;

		//DEBUG
		GotoState('SwimAttack','WaterCharge');
		return;

		temp = FRand();

		if ( temp <= 0.25 )
		{
			GotoState('SwimAttack','WaterChargeRight');
			return;
		}
		else if ( (temp > 0.25) && (temp <= 0.75) )
		{
			GotoState('SwimAttack','WaterCharge');
			return;
		}
		else
		{
			GotoState('SwimAttack','WaterChargeLeft');
			return;
		}
	}


	//-----------------------------------------------------------------------------
	//	SwimAttack:FindAdjustedTarget
	//-----------------------------------------------------------------------------
	// 1 for left, 2 for right
	function Vector FindAdjustedTarget( int side )
	{
		local vector left, right, destination;

		if ( side == 1 )
		{
			Left = Vect(0,0,1) cross Vector(Enemy.Rotation);
			Destination = Left*128;
			return(Destination);
		}
		else if ( side == 2 )
		{
			Right = Vect(0,0,1) cross Vector(Enemy.Rotation);
			Destination = Left*128;
			return( Destination );
		}
	}

GetInWater:
	dlog("CAI-Gat : SwimAttack, GetinWater   :"$self);

	bWaterCharging = FALSE;

	PlayGetInWater();
	FinishAnim();

	SetPhysics(PHYS_Swimming);

	Goto('WhatToDo');

Begin:
	dlog("CAI-Gat : SwimAttack, Begin   :"$self);

	bWaterCharging = FALSE;
//	Acceleration = Vect(0,0,0);

DecideAction:
	if ( ActorReachable(Enemy) )
		Goto('WhatToDo');
	else
	{
		MoveTarget = FindPathToward(Enemy);
		if ( MoveTarget == None )
//			Goto('WhatToDo');
			GotoState('SwimIdle','Begin');
		else
			Goto('NavigateToEnemy');
	}

NavigateToEnemy:
	PlaySwimming();
	MoveToward(MoveTarget);

	Goto('DecideAction');

WhatToDo:
	dlog("CAI-Gat : SwimAttack, WhatToDo   :"$self);

	bWaterCharging = FALSE;
	bDrifting = FALSE;
	bGoingToShore = FALSE;

	DetermineAttackAction();

WallAdjust:
	dlog("CAI-Gat : SwimAttack, WallAdjust   :"$Self);

	PlaySwimming();
	MoveTo(Destination);

	Enable('HitWall');
	Goto('WhatToDo');
	
WaterChargeLeft:
	dlog("CAI-Gat : SwimAttack, WaterChargeLeft   :"$self);

	PlaySwimming();	
	AddVelocity(Vector(Rotation)*Velocity*1.5);

	MoveTo(Location+FindAdjustedTarget(1));
//	StrafeTo(FindAdjustedTarget(1), FindAdjustedTarget(1));

	Goto('WaterCharge');

WaterChargeRight:
	dlog("CAI-Gat : SwimAttack, WaterChargeRight   :"$self);

//	StrafeTo(FindAdjustedTarget(2),FindAdjustedTarget(2));
	PlaySwimming();	
	AddVelocity(Vector(Rotation)*Velocity*1.5);
	MoveTo(Location+FindAdjustedTarget(2));

	Goto('WaterCharge');

WaterCharge:
	dlog("CAI-Gat : SwimAttack, WaterCharge   :"$self);

	bWaterCharging = TRUE;
	PlaySwimming();
//	MoveToward(Enemy, WaterSpeed * SwimmingSpeed );
	MoveToward( Enemy );

	Goto('WaterCharge');

WaterIdle:
	dlog("CAI-Gat : SwimAttack, WaterIdle   :"$self);

	bWaterCharging = FALSE;
	Acceleration = Vect(0,0,0);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();
	
	PlayIdle();
	FinishAnim();

	Goto('WhatToDo');

GetToShore:
	dlog("CAI-Gat : SwimAttack, GetToShore   :"$self);

	bWaterCharging = FALSE;
	bGoingToShore = TRUE;

	PlaySwimming();
	MoveTo(EnemyWaterEntryLocation, WaterSpeed*SwimmingSpeed);

	if ( ActorReachable( Enemy ) )
	{
		bGoingToShore = FALSE;
		GotoState('LandAttack','GetOutofWater');
	}
	else
		GotoState('Idle','Begin');

Drift:
	dlog("CAI-Gat : SwimAttack, Drift   :"$self);

	bDrifting = TRUE;
	bWaterCharging = FALSE;

	Destination = GetDriftVector();
	if (VSize(Velocity) < (0.33*WaterSpeed))
		Velocity = Destination*(0.33*WaterSpeed);
	PlaySwimming();
	Destination = Location + (GetDriftVector()*(200+CollisionRadius));
	MoveTo(Destination, WaterSpeed*SwimmingSpeed);

	bDrifting = FALSE;
	Goto('WhatToDo');

Turn:
	TurnDir = (CollisionRadius+50)*VRand();
	TurnDir.Z = 0;
	if ( (Vector(Self.Rotation) dot TurnDir) < 0 )
		TurnDir *= -1;
	TurnTo(Location + TurnDir);

	Goto('WhatToDo');
}


//*******************************************************************************
//	LandAttack
//*******************************************************************************
State LandAttack
{
ignores	HearNoise,
		Bump,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
		Falling,
		Landed,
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
	//	LandAttack:ZoneChange
	//-----------------------------------------------------------------------------
	function HeadZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
			GotoState('SwimAttack','GetInWater');
	}

	//-----------------------------------------------------------------------------
	//	LandAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Gat : TakeHit, I (" $self $") Took Damage ");

		Enemy = Pawn(InstigatedBy);
		NextState = 'LandAttack';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	LandAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
//		if ( Enemy.Region.Zone.bWaterZone )
//		{
//			log("CAI-Gat : Charging, Tick()  - Enemy is in the water");
//			bGettingToWaterEdge = TRUE;
//			EnemyWaterEntryLocation = Enemy.Location;
//			GotoState('Charging','GetToTheWater');
//		}
	}


GetOutofWater:
	dlog("CAI-Gat : LandAttack, GetOutOfWater   :"$Self);
	
	Velocity.X += Velocity.X;
	Velocity.Y += Velocity.Y;
	Velocity.Z += JumpZ;
	
	PlayGetOutOfWater();
	FinishAnim();

	SetPhysics(PHYS_Walking);
	Goto('WhatToDo');

Begin:
	dlog("CAI-Gat : LandAttack, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

WhatToDo:
	dlog("CAI-Gat : LandAttack, WhatToDo   :"$Self);

	// can I get to the enemy?
	if ( ActorReachable(Enemy) )
		GotoState('Charging','Begin');
	MoveTarget = FindPathToward( Enemy );
	if ( MoveTarget != None )
		GotoState('Charging','Begin');
	else
		GotoState('AgitatedWait','Begin');

Idle:
	dlog("CAI-Gat : LandAttack, Idle   :"$Self);

	Acceleration = Vect(0,0,0);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();
	
	PlayIdle();
	FinishAnim();

	Goto('WhatToDo');
}


//*******************************************************************************
//	Acquisition
//*******************************************************************************
State Acquisition
{
ignores	HearNoise,
		Bump,
		Tick,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
		Falling,
		Landed,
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
	//	Acquisition:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI-Gat : TakeHit, I (" $self $") Took Damage ");

		Enemy = Pawn(InstigatedBy);
		NextState = 'Acquisition';
		Nextlabel = 'WhatToDo';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	//dlog("CAI-Gat : Acquisition, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();

	// only scowl sometimes
	if ( VSize(Enemy.Location - Location)>FirstScowlRange )
	{
		PlayScowl();
		FinishAnim();
	}

	GotoState('Attack','Begin');

WhatToDo:
idle:
	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);
	FinishAnim();

	PlayAcquisitionIdle();
	FinishAnim();

	Goto('Idle');
}


//*******************************************************************************
//	AgitatedWait
//*******************************************************************************
State AgitatedWait
{
ignores	Tick,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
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
	//	AgitatedWait:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Gat : AgitatedWait, TakeHit, I (" $self $") Took Damage ");
		Enemy = Pawn(InstigatedBy);
		NextState = 'RunAway';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		StartWaitTime = Level.TimeSeconds;
		Acceleration = Vect(0,0,0);
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:HeadZoneChange
	//-----------------------------------------------------------------------------
	function HeadZoneChange( ZoneInfo NewZone )
	{
		local vector DownVect;

		DownVect.X = 0;
		DownVect.Y = 0;
//		DownVect.Z = -0.57;
		DownVect.Z = -1.0;

		// only leave this state when feet are out of the water
		if ( !NewZone.bWaterZone )
		{
			AddVelocity(DownVect*50);
		}
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:HitWall
	//-----------------------------------------------------------------------------
	function HitWall( vector HitNormal, actor Wall )
	{
		GotoState('AgitatedWait','Done');
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:PlaySwimming
	//-----------------------------------------------------------------------------
	function PlaySwimming()
	{
		LoopAnim('Swim', 0.5, 0.05 );	
	}

Begin:
	dlog("CAI-Gat : AgitatedWait, Begin   :"$Self);

	Goto('Idle');

Idle:
	dlog("CAI-Gat : AgitatedWait, Idle   :"$Self);

//	if ( Self.Region.Zone.bWaterZone )
//		GotoState('SwimIdle','Begin');

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);
	
	PlaySwimming();
	FinishAnim();	

CheckForARoute:
	dlog("CAI-Gat : AgitatedWait, CheckForARoute   :"$Self);

	MoveTarget = FindPathToward(Enemy);
	if ( ActorReachable(Enemy) && (MoveTarget != None) )
	{
		if ( Enemy.Region.Zone.bWaterZone == Self.Region.Zone.bWaterZone )
			GotoState('Attack','Begin');
	}

	if ( StartWaitTime + 2 + Frand() < Level.TimeSeconds )
		Goto('Done');
	else
		Goto('Idle');

Done:
	dlog("CAI-Gat : AgitatedWait, Done   :"$Self);

	Acceleration = Vect(0,0,0);
	GotoState('RunAway','Begin');

}

//*******************************************************************************
//	Charging
//*******************************************************************************
State Charging
{
ignores	HearNoise,
		AnimEnd,
		Spawned,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
		HitWall,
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
	//	Charging:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy )
		{
			slog("CAI-Gat : Charging, Bump() - Bumped into Enemy");
			bGettingToWaterEdge = FALSE;
			NextState = 'Attack';
			NextState = 'WhatToDo';
			GotoState('Melee','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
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
		//slog( "CAI-Gat : TakeHit, I (" $self $") Took Damage ");
		NextState = 'LandAttack';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}


	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float DistToEnemy;

//		BroadCastMessage("CAI-Gat - Charging, Tick() distToStart = "$VSize(StartingLocation - Location));
		slog("CAI-Gat : Charging, Tick()   :"$self);

		if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
		{
			bGettingToWaterEdge = FALSE;
			GotoState('Waiting','Begin');
			return;
		}
		
		if ( CheckMeleeRange(0) )
		{
			bGettingToWaterEdge = FALSE;
			NextState = 'Attack';
			NextLabel = 'WhatToDo';
			GotoState('Melee','Begin');
			return;
		}

//		if ( (Enemy.Physics != PHYS_Walking) && !bGettingToWaterEdge )
//		{
//			log("CAI-Gat : Charging, Tick()  - Enemy is in the water");
//			bGettingToWaterEdge = TRUE;
//			EnemyWaterEntryLocation = Enemy.Location;
//			GotoState('Charging','GetToTheWater');
//			return;
//		}		

		if ( Self.Region.Zone.bWaterZone )
		{
			slog("CAI-Gat : Charging, Tick() - going back in water, not the norm route, must have jumped out of the water");
			GotoState('SwimAttack','Begin');
		}

//		if ( !CanTraceEnemy() && FRand()<0.3 )
//		{
//			SeeEnemyTime += DeltaTime;
//			if ( SeeEnemyTime + 100 < Level.TimeSeconds )
//				GotoState('Idle','Begin');
//		}
//		else
//		{
//			SeeEnemyTime = Level.TimeSeconds;
//		}
//
	}

	//-----------------------------------------------------------------------------
	//	Charging:ZoneChange
	//-----------------------------------------------------------------------------
	Function HeadZoneChange( ZoneInfo NewZone )
	{
		//log("Zone Change Called - NewZone.bWaterZone ="$NewZone.BWaterZone);
		if (NewZone.bWaterZone )
		{
			WaterSurfaceLocation = Location;
			GotoState('SwimAttack','GetInWater');
		}
	}


	//-----------------------------------------------------------------------------
	//	Charging:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		if ( Physics==PHYS_Swimming )
			SetPhysics(PHYS_Walking);
	}

Begin:
	dlog("CAI-Gat : Charging, Begin   :"$self);

	SeeEnemyTime = 0;
	bGettingToWaterEdge=FALSE;
	
	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);

DetermineAction:
	// can I get straight to the enemy?
	if ( ActorReachable( Enemy ) )
	{
		Goto('Moving');
	}
	else
	{
		// no straight route
		MoveTarget = FindPathToward(Enemy);
		if ( MoveTarget == None )
		{
			// no route at all
			GotoState('AgitatedWait','Begin');
		}
		else
			Goto('NavigateNetwork');
	}
	
NavigateNetwork:
	dlog("CAI-Gat : Charging, NavigateNetwork   :"$self);

	LoopCharging();
	MoveToward(MoveTarget);

	Goto('DetermineAction');

Moving:
	dlog("CAI-Gat : Charging, Moving   :"$self);

	LoopCharging();
	MoveToward(Enemy, GroundSpeed*RunningSpeed);

	Goto('DetermineAction');

Jumped:
	dlog("CAI-Gat : Charging, Jumped   :"$self);

//<NOTE>	no jumping for gators, level designer request
//	Velocity*=2;
	if ( VSize( Velocity ) < (0.2*GroundSpeed) )
		Velocity = Vector(Rotation)*(0.2*GroundSpeed);
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	WaitForLanding();

Landed:
	dlog("CAI-Gat : Charging, Landed   :"$self);

	PlayLanding();
	FinishAnim();

	Goto('Moving');

GetToTheWater:
	dlog("CAI-Gat : Charging, GetToTheWater   :"$self);

	bGettingToWaterEdge = TRUE;

MovingToWater:
	LoopCharging();
	MoveTo(EnemyWaterEntryLocation, GroundSpeed*RunningSpeed);

	if ( Enemy.Region.Zone.bWaterZone )
		GotoState('SwimAttack','GetInWater');
	else
	{
		if ( ActorReachable(Enemy) )
			Goto('Begin');
		else
			GotoState('Attack','WhatToDo');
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
	dlog("CAI-Gat : RunAway, Begin   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( FindSpecificRunAwayPoint() )
		Goto('GetToRunAwayPoint');
	else if ( FindClosestRunAwayPoint() )
		Goto('GetToRunAwayPoint');	
	else
		Goto('Done');

GetToRunAwayPoint:
	dlog("CAI-Gat : RunAway, FindRunAwayPoint  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		slog("CAI-Gat : GetToRunAwayPoint, ActorReachable  :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
		Goto('Moving');
	else
	{
		slog("CAI-Gat : RunAway, GetToRunAwayPoint - Could Not Find A Path -"$Self);
		GotoState('AgitatedWait','Done');
	}

Moving:
	dlog("CAI-Gat : RunAway, Moving  :"$Self);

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
	dlog("CAI-Gat : RunAway, Moved   :"$Self);

	if ( MoveTarget == OrderObject || (VSize(OrderObject.Location - Self.Location) < 256) )
		Goto('Done');
	else
		Goto('GetToRunAwayPoint');

Done:
	dlog("CAI-Gat : RunAway, Done   :"$Self);

	GotoState('Idle','Begin');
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

Done:
	dlog("CAI-Gat : Melee, Done   :"$Self);

	if ( VSize(Enemy.Location - Self.Location) < MeleeRange )
		GotoState('Attack','Begin');

	if ( ContinueAttack() )
	{
		if ( CheckMeleeRange(0) )
		{
			// the enemy is still within melee range, continue the attack
			Goto('Begin');
		}
		
		dlog("CAI : Melee, Done - Going to Attack   :"$Self);
		// the enemy is not within melee range, so I must get closer
		GotoState('Attack','Begin');

	}
//	log("CAI : Melee, Done - Going to LostEnemy   :"$Self);

	// The enemy is not reachable or don't continue attack, decide what to do
	GotoState('LostEnemy','Begin');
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
	//	Dying:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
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
		GotoState('Dying','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Dying:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		// have the corpse drift to the bottom
		if ( Buoyancy > 0 )
			Buoyancy *= 0.99;
	}

Begin:
	dlog("CAI-Gat : Dying, Begin    :"$Self$" Has DIED");

	Disable('Timer');

	SetOwner(None);

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	PlayDying('Death', vect(0,0,0));	
	FinishAnim();

FinishedDeath:
	dlog("CAI-Gat : Dying, FinishedDeath   :"$Self);

	// set up the corpse
	if ( !Self.Region.Zone.bWaterZone )
		PositionCorpse();

	// disable Collision
	SetCollision( false, false, false );

//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);

	if ( bFeignsDeath  && !bFeignedDeath )
	{
		if ( FRand() < 0.25 )
			GotoState('FeignDeath','Begin');
	}

	Goto('Wait');

Wait:
	dlog("CAI-Gat : Dying, Wait  :"$Self);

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



//=============================================================================
//
//	DefaultProperties
//
//=============================================================================
