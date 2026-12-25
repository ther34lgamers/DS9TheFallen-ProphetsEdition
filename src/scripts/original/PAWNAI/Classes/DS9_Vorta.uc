
//=============================================================================
//
//	DS9_Vorta.uc
//
//=============================================================================

class DS9_Vorta expands DS9_PawnAI;

//=============================================================================
//
//	Resources
//
//=============================================================================

var(Vorta)		int						SecCardSearchRadius;

var(Vorta)		float					SurrenderRange;
var(Vorta)		float					CowerRange;


var				DS9_SecurityCard		SecCardOnGround;
var				bool					bDisintegrated;

var				bool					bFireBlast;
var				actor					DropItem;

var				string					HeldItemName;
var localized   string					TricorderSub2b;

/*****************************************************************************
  FUNCTION:     GetHeldItemName
*****************************************************************************/
function string GetHeldItemName()
{
	local inventory temp;
	local string theName;
	if( DropWhenKilled != None )
	{
		temp = Spawn( DropWhenKilled );
		if( temp != None )
		{
			theName = temp.GetTricorderText( 1 );
			temp.Destroy();
			return theName;
		}
		else
			log( "Failed to spawn temp: " $ DropWhenKilled );
	}
	return TricorderSub2b;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	HeldItemName = GetHeldItemName();
	Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			return TricorderBig2;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2 $ " " $ HeldItemName;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

function FirePsychicBlast()
{
	local vector temp;

	temp = Location;
	temp.Z += 20;

    //
    // <Simon 00-03-14> If the enemy that killed us is the player, let the psychic blast lose on their ass
    //
    if(Enemy != None && Enemy == Level.Player)
    {
        Spawn(class'DS9_Vorta_Psychic_Blast', Self,, temp, rotator(Enemy.Location - Location));
    }
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreateCard
//	Purpose:		Handles giving the player self carried inven
//	Parameters:		none
//	Date:			10/03/00
//	Version:		1.0
//	NOTE:			Pawn creates the card at start of anim, and places in hand
////////////////////////////////////////////////////////////////////////////////////
function CreateCard()
{
	local vector CardLoc;
	local rotator CardRot;

	if ( Self.IsInState('Sequence') )
		return;

	if ( DropWhenKilled != None )
	{
		C3DGetAttachPtCoords( 'LPalm', CardLoc, CardRot );
		InvenInHand = Spawn(DropWhenKilled,,,CardLoc);
		if ( InvenInHand != None && InvenInHand.IsA('Inventory') )
		{
			Inventory(InvenInHand).Event = DropWhenKilledEvent;
			Inventory(InvenInHand).GotoState('Sleeping');
			InvenInHand.bHidden = FALSE;
			InvenInHand.SetCollision( FALSE, FALSE, FALSE );
			InvenInHand.C3DAttach( Self, 'LPalm', 'Center' );
		}
		DropWhenKilled = None;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		HoldCard
//	Purpose:		Handles giving the player self carried inven
//	Parameters:		none
//	Date:			10/03/00
//	Version:		1.0
//	NOTE:			Pawns Wait for the player to take the card
////////////////////////////////////////////////////////////////////////////////////
function HoldCard()
{
	if ( Self.IsInState('Sequence') )
		return;

	AnimRate = 0.0;
	WaitForCardGrabTime = Level.TimeSeconds;
	InvenInHand.C3DDetach(Self);
	InvenInHand.GotoState('Pickup');
//	InvenInHand.SetCollision( TRUE, FALSE, FALSE );
	GotoState('Surrender','WaitForCardGrab');
}

//=============================================================================
//
//	Animations
//
//=============================================================================
function PlayCrouchToStand()
{
	PlayAnim('CowerToStand', 2.0, 0.2);
}

function PlayStandToCrouch()
{
//<NOTE> temp taken out due to animation dilema
//	PlayAnim('StandToCower', 2.0, 0.2);

	PlaySurrender();

}

function PlayCowerCrch()
{
//<NOTE> temp taken out due to animation dilema
//	PlayAnim('CowerIdle', 2.0, 0.2);

	PlaySurrenderIdle();
}

function PlayCowerCrchLook()
{
//<NOTE> temp taken out due to animation dilema
//	PlayAnim('CowerIdleLook', 2.0, 0.2);

	PlaySurrenderIdle();
}

function PlaySurrender()
{
	PlayAnim('Surrender', 2.0, 0.2);
}

function PlaySurrenderIdle()
{
	if ( FRand() < 0.3 )
		PlaySurrenderIdleLook();
	else
		PlaySurrenderIdle1();
}

function PlaySurrenderIdle1()
{
	PlayAnim('SurrenderIdle', 2.0, 0.2);
}

function PlaySurrenderIdleLook()
{
	PlayAnim('SurrenderIdleLook', 2.0, 0.2);
}

function PlaySurrenderTurnR()
{
	PlayAnim('SurrenderTurnR', 2.0, 0.2);
}

function PlaySurrenderTurnL()
{
	PlayAnim('SurrenderTurnL', 2.0, 0.2);
}

function PlayGiveCard()
{
	DLG_Event( "GPI" ); // give player item
	PlayAnim('ActivateCard', 2.0, 0.2);
}

function LoopRunning()
{
	LoopAnim('RunF', 1.0, 0.03 );
}

function PlayRunning()
{
	LoopAnim('RunF', 1.0, 0.03 );
}


//=============================================================================
//
//	States
//
//=============================================================================
//*****************************************************************************
//	Acquisition
//*****************************************************************************
State Acquisition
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
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Acquisition:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:ChooseAction
	//-----------------------------------------------------------------------------
	function bool CheckAreaForSecurityCards()
	{
		local DS9_SecurityCard secCard;

		foreach RadiusActors( class'DS9_SecurityCard', secCard, SecCardSearchRadius )
		{
			SecCardOnGround = secCard;			
			return(TRUE);
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:ChooseAction
	//-----------------------------------------------------------------------------
	function ChooseAction()
	{
		if ( bAlarmRunner )
		{
			if ( CheckAreaForSecurityCards() )
			{
				GotoState('GetSecurityCard','Begin');
				return;
			}
			else
			{
				GotoState('Sequence','Begin');
				return;
			}
		}
		else if ( CheckAreaForSecurityCards() )
		{
			GotoState('GetSecurityCard','Begin');
			return;
		}
		else if ( VSize(Enemy.Location - Location) < SurrenderRange )
		{
			GotoState('Surrender','Begin');
			return;
		}
		else
			GotoState('RunAway','Begin');
	}

Begin:
	dlog("AI-Vorta : Acquisition, Begin  :"$Self);

	if ( Enemy == None )
		ChooseNextState();

	bIsAttacking = TRUE;
	AlertMyFriends();

	Acceleration = Vect(0,0,0);
	ChooseAction();
}

//*****************************************************************************
//	Searching
//*****************************************************************************
State Searching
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
	//	Searching:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		SearchTime = Level.TimeSeconds;
	}

	//-----------------------------------------------------------------------------
	//	Searching:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-Vorta : Searching, TakeDamage, I ("$self$") Took Damage ");
		AddToEnemyList( InstigatedBy );
		if ( InstigatedBy == SearchObject )
			Enemy = Pawn(SearchObject);
		else
			Enemy = Pawn(InstigatedBy);
		NextState = 'Acquisition';
		NextLabel = 'Begin';
		bFireBlast = FALSE;
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Searching:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ((Enemy != None) && CanTraceEnemy() && (VSize(Enemy.Location - Location)<1024) )
		{
			dlog("AI-Vorta : Searching, Tick()  -CanTrace & <1024 -Going To Acquisition  "$Self);
			GotoState('Acquisition','Begin');
			return;
		}

		if ( SearchTime + TimeToSearch < Level.TimeSeconds )
		{
			dlog("AI-Vorta : Searching, Tick() -SearchTime has expired  :"$Self);
			ChooseNextState();
		}
	}

	//-----------------------------------------------------------------------------
	//	Searching:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

Begin:
	dlog("AI-Vorta : Searching, Begin  "$Self);

	if ( (SearchObject == None) && (Enemy != None) )
		Goto('Searching');

	if ( (SearchObject == None) && (Enemy == None) )
		ChooseNextState();

	if ( SearchObject != None )
	{
		Enemy = Pawn(SearchObject);
		Goto('Searching');
	}
	
	ChooseNextState();

Searching:
	dlog("AI-Vorta : Searching, Searching  "$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	TweenToFighter(0.2);
	FinishAnim();

	Goto('Searching');
}


//*****************************************************************************
//	GetSecurityCard
//*****************************************************************************
State GetSecurityCard
{
ignores	EncroachingOn,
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport,
		HearNoise;


	//-----------------------------------------------------------------------------
	//	GetSecurityCard:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	GetSecurityCard:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
	}
	
	//-----------------------------------------------------------------------------
	//	GetSecurityCard:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	GetSecurityCard:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	GetSecurityCard:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('GetSecurityCard','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	GetSecurityCard:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('GetSecurityCard','Landed');
	}
	
	//-----------------------------------------------------------------------------
	// GetSecurityCard:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy )
		{
			GotoState('Surrender','Begin');
		}
		else if ( Other.IsA('Pawn') )
		{
			Super.Bump( Other );
		}
		else
			GotoState('GetSecurityCard','Moving');
	}

	//-----------------------------------------------------------------------------
	//	GetSecurityCard:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( SpecialPause > 0 )
				Acceleration = vect(0,0,0);
			GotoState('GetSecurityCard', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	GetSecurityCard:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( VSize(Enemy.Location - Location) < CowerRange )
			GotoState('Cowering','Begin');
	}

	//-----------------------------------------------------------------------------
	//	GetSecurityCard:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-Vorta : TakeHit, I (" $self $") Took Damage ");
		AddToEnemyList( InstigatedBy );
		SearchObject = InstigatedBy;
		NextState = 'GetSecurityCard';
		NextLabel = 'Moving';
		bFireBlast = FALSE;
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("AI-Vorta : GetSecurityCard, Begin  :"$Self);

	OrderObject = SecCardOnGround;

FindMoveTarget:
	dlog("AI-Vorta : GetSecurityCard, FindMoveTarget  "$Self);

	if ( ActorReachable( OrderObject ) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( !GetDestination() )
	{
		Goto('Done');
	}
	else
		Goto('Moving');

Moving:
	dlog("AI-Vorta : GetSecurityCard, Moving   :"$Self);

	if ( SpecialPause > 0.0 )
	{
//		BroadCastMessage("Special Pause");
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	PlayRunning();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
		Goto('GotToCard');
	else
		Goto('FindMoveTarget');

Done:
GotToCard:
	dlog("AI-Vorta : GetSecurityCard, GotToCard   :"$Self);

	TurnToward(SecCardOnGround);
	PlayStandToCrouch();
	
//	DropWhenKilled = Inventory(SecCardOnGround);	
	SecCardOnGround.Destroy();

	FinishAnim();

	if ( bAlarmRunner )
		GotoState('Sequence','Begin');
	else
		GotoState('RunAway','Begin');

Jumped:
	dlog("AI-Vorta : GetSecurityCard, Jumped   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (0.15*GroundSpeed) )
			Velocity = Vector(Rotation)*(0.15*GroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}
	
	PlayInAir();
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI-Vorta : GetSecurityCard, Landed   :"$Self);

	PlayLanding();
	FinishAnim();

	Goto('Moving');
}


//*****************************************************************************
//	RunAway
//*****************************************************************************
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	RunAway:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	RunAway:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor other )
	{
		local vector VelDir, OtherDir;
		local float speed;

		if ( Other == Enemy )
		{
			if ( (VSize(Enemy.Location - Location) < SurrenderRange) && CanTraceEnemy() )
			{
				GotoState('Surrender','Begin');
				return;
			}
		}

		speed = VSize(Velocity);
		if ( speed > 1 )
		{
			VelDir = Velocity/speed;
			VelDir.Z = 0;
			OtherDir = Other.Location - Location;
			OtherDir.Z = 0;
			OtherDir = Normal(OtherDir);
			if ( (VelDir Dot OtherDir) > 0.8 )
			{
				Velocity.X = VelDir.Y;
				Velocity.Y = -1 * VelDir.X;
				Velocity *= FMax(speed, 280);
			}
		} 
//		Disable('Bump');
	}

	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToEnemyList( InstigatedBy );
		NextState = 'Surrender';
		NextLabel = 'Begin';
		bFireBlast = FALSE;
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	RunAway:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( (VSize(Enemy.Location - Location) < SurrenderRange) && CanTraceEnemy() )
			GotoState('Surrender','Begin');
	}

	//-----------------------------------------------------------------------------
	//	RunAway:LoopRunning
	//-----------------------------------------------------------------------------
	function LoopRunning()
	{
		LoopAnim('RunF', 1.0, 0.05, );
	}

Done:
	dlog("AI-Vorta : RunAway, Done   :"$Self);

	Acceleration = Vect(0,0,0);
	bIsAttacking = FALSE;
	bIsMoving = FALSE;
	bIsUnderOrders = FALSE;			// the pawn is no longer under the leaders orders if it is returning to it's normal duties
	StimLevel = 0;					// reset the stim level

	GotoState('Cowering','Begin');

}


//*****************************************************************************
//	Surrender
//*****************************************************************************
State Surrender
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
	//	Surrender:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( FRand() < 0.15 )
			CowerCallForHelp();
	}

	//-----------------------------------------------------------------------------
	//	Surrender:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Surrender:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToEnemyList( InstigatedBy );
		NextState = 'Surrender';
		NextLabel = 'Begin';
		bFireBlast = TRUE;
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("AI-Vorta : Surrender, Begin  "$Self);

	Acceleration = Vect(0,0,0);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	Goto('Surrender');

Surrender:
	dlog("AI-Vorta : Surrender, Surrender  "$Self);

	PlaySurrender();
	FinishAnim();

FacePlayer:
	dlog("AI-Vorta : Surrender, FacePlayer   "$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlaySurrenderTurnR();
	else if ( x == 2 );
		PlaySurrenderTurnL();

	TurnToward(Enemy);

	PlaySurrenderIdle();
	FinishAnim();

	if ( (Enemy != None) && (VSize(Enemy.Location-Location)<192) && (DropWhenKilled!=None) )
		Goto('GiveUpCard');
	else if ( (VSize(Enemy.Location - Location) > 512) && !CanTraceEnemy() && bIsAttacking )
		GotoState('RunAway','Begin');
	else if ( (VSize(Enemy.Location - Location) > 512) && !CanTraceEnemy() && !bIsAttacking )
		GotoState('Cowering','Begin');
	else
		Goto('FacePlayer');

GiveUpCard:
	dlog("AI-Vorta : Surrender, GiveUpCard   "$Self);

	PlayGiveCard();
	FinishAnim();

//	if ( DropWhenKilled != None )
//	{
//		DropItem = Spawn(DropWhenKilled,,,Location+Vector(Rotation)*(10+CollisionRadius));
//		if ( DropItem != None && DropItem.IsA('Inventory') )
//		{
//			Inventory(DropItem).Event = DropWhenKilledEvent;
//			Inventory(DropItem).GiveTo( Level.Player );
//		}
//		DropWhenKilled = None;
//	}

//	Goto('StaySurrendered');

WaitForCardGrab:
	dlog("AI-Vorta : Surrender, WaitForCardGrab  :"$Self);

	if ( WaitForCardGrabTime + 5.0 < Level.TimeSeconds )
	{
		AnimRate = 1.0;
		InvenInHand.SetPhysics(PHYS_Falling);
		FinishAnim();
		Goto('StaySurrendered');
	}
	else if ( InvenInHand.bHidden )
	{
		Goto('StaySurrendered');
	}
	else
	{
		sleep(0.01);
		Goto('WaitForCardGrab');
	}


StaySurrendered:
	dlog("AI-Vorta : Surrender, StaySurrendered   "$Self);

	PlaySurrender();
	FinishAnim();

AlreadySurrendered:	
	dlog("AI-Vorta : Surrender, AlreadySurrendered   "$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlaySurrenderTurnR();
	else if ( x == 2 );
		PlaySurrenderTurnL();

	TurnToward(Enemy);

	PlaySurrenderIdle();
	FinishAnim();

	if ( (VSize(Enemy.Location - Location) > 512) && !CanTraceEnemy() && bIsAttacking )
		GotoState('RunAway','Begin');
	if ( (VSize(Enemy.Location - Location) > 512) && !CanTraceEnemy() )
		GotoState('Cowering','Begin');
	else
		Goto('AlreadySurrendered');
}


//*****************************************************************************
//	Sequence
//*****************************************************************************
State Sequence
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Sequence:LoopRunning
	//-----------------------------------------------------------------------------
	function LoopRunning()
	{
		LoopAnim('RunF', 1.0, 0.05, );
	}

	//-----------------------------------------------------------------------------
	//	Sequence:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( (VSize(Enemy.Location - Location) < SurrenderRange) && CanTraceEnemy() )
			GotoState('Surrender','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor other )
	{
		local vector VelDir, OtherDir;
		local float speed;

		speed = VSize(Velocity);
		if ( speed > 1 )
		{
			VelDir = Velocity/speed;
			VelDir.Z = 0;
			OtherDir = Other.Location - Location;
			OtherDir.Z = 0;
			OtherDir = Normal(OtherDir);
			if ( (VelDir Dot OtherDir) > 0.8 )
			{
				Velocity.X = VelDir.Y;
				Velocity.Y = -1 * VelDir.X;
				Velocity *= FMax(speed, 280);
			}
		} 
//		Disable('Bump');
	}

Done:
	dlog("AI-Vorta-Vorta : Sequence, Done  "$Self);

	bAlarmRunner = FALSE;

	GotoState('RunAway','Begin');

}


//*****************************************************************************
//	Cowering
//*****************************************************************************
State Cowering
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
	//	Cowering:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Cowering:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float DistanceToEnemy;

		if ( Enemy == None )
			Enemy = GetPlayer();

		DistanceToEnemy = VSize(Enemy.Location - Location);

		if ( DistanceToEnemy < SurrenderRange )
			GotoState('Surrender','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Cowering:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToEnemyList( InstigatedBy );
		if ( VSize(InstigatedBy.Location - Location) < SurrenderRange )
		{
			NextState = 'Surrender';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Cowering';
			NextLabel = 'Begin';
		}
		bFireBlast = FALSE;
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}


Begin:
	dlog("AI-Vorta : Cowering, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	if ( GetAnimGroup(AnimSequence) != 'Ducking' )
	{
		PlayStandToCrouch();
		FinishAnim();
	}

	Goto('CrouchCower');

CrouchCower:
	dlog("AI-Vorta : Cowering, CrouchCower  "$Self);

	PlayCowerCrch();
	FinishAnim();

CrouchCowerIdle:
	dlog("AI-Vorta : Cowering, CrouchCowerIdle  "$Self);

	PlayCowerCrchLook();
	FinishAnim();

	if ( Frand() < 0.3 )
		Goto('CrouchCower');
	else
		Goto('CrouchCowerIdle');
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		Died
//	Purpose:		To handle the death of a Pawn
//	Parameters:		Killer		- the Pawn whom was responsible for the death
//					DamageType	- Type of Damage, ie->'Decapitated'
//					HitLoc		- Location of Hit
//	Date:			3/3/00
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function Died(Actor Killer, name damageType, vector HitLocation)
{
	local pawn OtherPawn;
	local actor A;

	if ( bDeleteMe )
		return; //already destroyed

	bProjTarget = FALSE;

	if ( DamageType == 'Disintigrated' )
		bDisintegrated = TRUE;
	else
		bDisintegrated = FALSE;

	Health = Min(0, Health);
	OtherPawn = Level.PawnList;
	while ( OtherPawn != None )
	{
		OtherPawn.Killed(Killer, self, damageType);
		OtherPawn = OtherPawn.nextPawn;
	}
	if ( CarriedDecoration != None )
		DropDecoration();

	level.game.Killed(Killer, self, damageType);
	if ( Killer.IsA('Pawn') )
	{
		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Self, Pawn(Killer) );
	}

	DiscardInventory(self);
	Velocity.Z *= 1.3;

	if ( RemoteRole == ROLE_AutonomousProxy )
		ClientDying(DamageType, HitLocation);

	GotoState('Dying','Begin');
}


//*****************************************************************************
//	Dying
//*****************************************************************************
State Dying
{
ignores	HearNoise,
		Tick,
		Timer,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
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
		TakeDamage,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Dying:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Dying:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		dlog("AI-Vorta - Dying, Timer()   :"$Self);
		if ( !bHidden )
		{
			Destroy();
		}
	}

	//-----------------------------------------------------------------------------
	//	Dying:RemoveCorpse
	//-----------------------------------------------------------------------------
	function RemoveCorpse()
	{
		dlog("AI-Vorta - Dying, RemoveCorpse() :"$Self);
		if ( !bHidden )
			Destroy();
	}

	//-----------------------------------------------------------------------------
	//	Dying:Landed
	//-----------------------------------------------------------------------------
	event Landed(vector HitNormal)
	{
		PositionCorpse();
		SetPhysics(PHYS_None);
	}

	//-----------------------------------------------------------------------------
	//	Dying:PlayDeath
	//-----------------------------------------------------------------------------
	function PlayDeath()
	{
		if ( GetAnimGroup(AnimSequence) == 'Cowering' )
			PlayAnim('CowerDeath');
		else if ( GetAnimGroup(AnimSequence) == 'Surrendering' )
			PlayAnim('SurrenderDeath');
		else
		{
			if ( FRand() < 0.5 )
				PlayAnim('Death1');
			else
				PlayAnim('Death1');
		}
	}

	//-----------------------------------------------------------------------------
	//	Dying:PlayTurnRight
	//-----------------------------------------------------------------------------
	function PlayTurnRight()
	{
		PlayAnim('turnr', 2.0, 0.2);
	}

	//-----------------------------------------------------------------------------
	//	Dying:PlayTurnLeft
	//-----------------------------------------------------------------------------
	function PlayTurnLeft()
	{
		PlayAnim('turnl', 2.0, 0.2);
	}

	//-----------------------------------------------------------------------------
	//	Dying:PsychicBlast
	//-----------------------------------------------------------------------------
	function PsychicBlast()
	{
		PlayAnim('Fire',1.0, 0.1);
	}

Begin:
	dlog("AI-Vorta : Dying, Begin    :"$Self$" Has DIED");

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	if ( bFireBlast )
	{
		SetPhysics(PHYS_Walking);
		if ( Enemy != None )
		{
			x = DetermineTurnDirection(Enemy);
			if ( x == 1 )
				PlayTurnRight();
			else if ( x == 2 );
				PlayTurnLeft();
			
			TurnToward(Enemy);
		}

		Acceleration = Vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
	}

	if ( !bDisintegrated && bFireBlast )
	{
		PsychicBlast();
		FinishAnim();
	}

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);
	PlayDeath();
	FinishAnim();

FinishedDeath:
	dlog("AI-Vorta : Dying, FinishedDeath   :"$Self);

	SetOwner(None);

	// Position The Corpse
	PositionCorpse();

	SetCollision( false, false, false );

//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);

	Goto('Wait');

Wait:
	dlog("AI-Vorta : Dying, Wait    :"$Self$" Has DIED");

	sleep(20);
	if ( CanTracePlayer() )	// don't disappear if the player can still see
		Goto('Wait');
	else
	{
		dlog("AI-Vorta - Dying, Wait - SetTimer   :"$Self);
		RemoveCorpse();
	}
}


//=============================================================================
//
//	DefaultProperties
//
//=============================================================================
