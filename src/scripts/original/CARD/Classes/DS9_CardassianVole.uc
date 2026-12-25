
//=============================================================================
//
//	DS9_CardassianVole
//
//	Creature
//
//=============================================================================

class DS9_CardassianVole extends DS9_CreatureAI;

//=============================================================================
//
//	Resources
//
//=============================================================================
//MODEL DATA
#exec MESH C3DIMPORT	MESH=DS9_CardassianVole C3DFILE=MODELS\DS9_CardassianVole.c3d

//ANIMATION TRIGGERS
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Attack		TIME=0.20	FUNCTION=AttackEnemy
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Attack		TIME=0.90	FUNCTION=MissedEnemy

#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Runf		TIME=0.283	FUNCTION=PlayFootSteps
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Runf		TIME=0.811	FUNCTION=PlayFootSteps
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Walkf		TIME=0.29	FUNCTION=PlayFootSteps
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Walkf		TIME=0.86	FUNCTION=PlayFootSteps
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Attack		TIME=0.401	FUNCTION=PlayFootSteps
#exec MESH NOTIFY		MESH=DS9_CardassianVole SEQ=Lunge		TIME=0.219	FUNCTION=LookAbout

//AUDIO
#exec AUDIO IMPORT NAME=Step1		FILE=sounds\crd_vole_walk_1.wav
#exec AUDIO IMPORT NAME=Step2		FILE=sounds\crd_vole_walk_2.wav

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// order modifiers
//var(Orders)		enum			EOrders
//{
//	Wait,
//	Scurry,	
//	NoOrders
//} Orders;

var						Vector			TempVector;
var						Vector			PlayersLocAtRunaway;

var						float			HoldTime;	// used by the Wait state

var						SOUND			FootStep1;
var						SOUND			FootStep2;
var						SOUND			Attack1;
var						SOUND			Attack2;
var						SOUND			Death1;
var						SOUND			Death2;
var						SOUND			Hit;

//=============================================================================
//
//	Functions
//
//=============================================================================

//*****************************************************************************
//	Animation Functions
//*****************************************************************************
// Tween Anim Functions
function TweenToRunning( float TweenTime )
{
	PlayAnim('RunF',,TweenTime);
}

function TweenToWalking( float TweenTime )
{
	PlayAnim('WalkF',, TweenTime );
}

function TweenToAcquire( float TweenTime )
{
	PlayAnim('Base',, TweenTime);
}

function TweenToMeleeAttack( float TweenTime )
{
	PlayAnim('Attack',,TweenTime);
}

function TweenToFighter( float TweenTime )
{
	PlayAnim('Base',,TweenTime);
}

function TweenToLunge( float TweenTime )
{
	PlayAnim('Lunge',,TweenTime);
}


// Play Anim Functions
function PlayInAir()
{
	LoopAnim('WalkF', 1.5, 0.05 );
}
function PlayHop()
{
	PlayAnim('Lunge',, 0.05);
}
function LoopCharging()
{
	LoopAnim('RunF', 2.5, 0.05);
}

function PlayScurrying()
{
	LoopAnim('RunF', 2.5, 0.05);
}

function PlayLunge()
{
	PlayAnim('Lunge',,0.05);
}

function PlayWalking()
{
	LoopAnim('Walkf', 1.5, 0.05);
}

function PlayRunning()
{
	LoopAnim('RunF', 2.5, 0.05);
}

function PlayMeleeAttack()
{
	if ( FRand() < 0.3 )
		PlaySound( Attack1, SLOT_None, 1.0 );

	PlayAnim('Attack', 1.5, 0.05);
}

function PlayCharging()
{
	LoopAnim('RunF', 2.5, 0.05);
}

function PlayScowl()
{
	PlayAnim('Lunge',,0.05);
}

function PlayDying(name DamageType, vector HitLoc)
{
	if ( FRand() < 0.5 )
		PlaySound( Death1, SLOT_None, 1.0 );
	else
		PlaySound(	Death2, SLOT_None, 1.0 );

	PlayAnim('Death',,0.05);
}


function PlayHitAnim()
{
	PlaySound( Hit, SLOT_None, 1.0);
	PlayAnim('Hit',,0.05);
}

function PlayFrontHit()
{
	PlayHitAnim();
}

function PlayBackHit()
{
	PlayHitAnim();
}

function PlayHitRight()
{
	PlayHitAnim();
}
	
function PlayHitLeft()
{
	PlayHitAnim();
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

function PlayIdle1()
{
	PlayAnim('Idle',,0.05);
}

function PlayIdle2()
{
	PlayAnim('Idle2',,0.05);
}

function PlayJumpDown()
{
	PlayAnim('Lunge', 1.5, 0.05 );
}

function PlayLanding()
{
	PlayAnim('RunF', 1.5, 0.05 );
}

function PlayTurnRight()
{
	PlayAnim('RunF', 1.5, 0.05 );
}

function PlayTurnLeft()
{
	PlayAnim('RunF', 1.5, 0.05 );

}



//*****************************************************************************
//	Events
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		BaseChange
//	Purpose:		Global BaseChange Event
//	Parameters:		none
//	Return Val:		none,		
//	Date:			09/17/00
//	Version:		1.0
//	Note:			
////////////////////////////////////////////////////////////////////////////////////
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


//*****************************************************************************
//	General Functions
//*****************************************************************************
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

	ClearOutActorlist();

	switch ( Orders )
	{
		case Waiter:
			GotoState('Wait','Begin');
			return;
		Default:
			GotoState('Scurry','Begin');
			return;
	}

	slog("CAI-Vole : Chose Default( Wait ) state as next state");
	GotoState('Scurry','Begin');

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		JumpOffPawn
//	Purpose:		called by the base change event, when pawns land on other pawns
//	Parameters:		None
//	Return Val:		None
//	Date:			5/3/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function JumpOffPawn()
{
	Velocity += 60 * VRand();
	Velocity.Z = 120;			//180
	SetPhysics(PHYS_Falling);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineEnemy
//	Purpose:		General function for determining if there is an enemy that this pawn is aware about
//	Parameters:		None
//	Return Val:		bool - an enemy was found or not
//	Date:			10/13/00
//	Version:		1.0
//  NOTE:			Overwrites the parent class version
////////////////////////////////////////////////////////////////////////////////////
function bool DetermineEnemy()
{
	Local Actor A;
	Local ActorListEntry aLE;

	// since it is a creature checks from the point of view of the creature( not that smart )
	ForEach ListActors(class'Actor', A, aLE, self)
	{
		if ( aLE.Item != None )
		{
			// search out player first
			if ( aLE.Item.IsA('PlayerPawn') )
			{
				// make it so that the creature attacks based upon range
				if ( VSize(aLE.Item.Location - Location) < 512 )
				{
					Enemy = Pawn(aLE.Item);
					NextState = 'Acquisition';
					NextLabel = 'Begin';
					return( TRUE );
				}
			}
		}
	}

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PhaserBurn
//	Purpose:		Called by the phaser
//	Parameters:		Force - amount of force applied
//					Damage - how much damage
//					InstigatedBy - who caused the damage
//	Date:			10/31/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool PhaserBurn( Vector force, int Damage, Pawn InstigatedBy )
{
	if( Health <= 0 )
		return false;
//	AddVelocity( force / mass );
	Acceleration = Vect(0,0,0);
	NextState = 'Constrained';
	NextLabel = 'Begin';
	StartFallTime = Level.TimeSeconds;
	if ( CanTakeDamage( 'Disintigrated', InstigatedBy ) )
		PawnTakeDamage( Damage, InstigatedBy, Location, Vect(0,0,0), 'PhaserBurn' );
	return true;
}


//*****************************************************************************
//	Animation Triggers
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		LookAbout
//	Purpose:		Animation Trigger function, used in Wait State, used to freeze vole in a frame
//	Parameters:		None
//	Return Val:		None
//	Date:			10/18/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function LookAbout()
{
	if ( Self.IsInState('Wait') )
		GotoState('Wait','Pause');
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlayFootSteps
//	Purpose:		Animation Trigger function, used to play foot step sounds
//	Parameters:		None
//	Return Val:		None
//	Date:			10/18/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PlayFootSteps()
{
	if ( Frand() < 0.5 )
		return;
	
	if ( Frand() < 0.5 )
		PlaySound( FootStep1, SLOT_None, 1.0 );
	else
		PlaySound( FootStep2, SLOT_None, 1.0 );
}


//*****************************************************************************
//	Combat Functions
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		AttackEnemy
//	Purpose:		Animation Trigger function, when Vole attempts a bite, this function creates the projectile
//	Parameters:		None
//	Return Val:		None
//	Date:			5/3/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function AttackEnemy()
{
	local Vector	ProjStart;
	local Rotator	Rotation;


	C3DGetAttachPtCoords( 'BitePoint', ProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'BitePoint';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Bite';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = BiteDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = 0;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	else
		elog("CAI-Vole : AttackEnemy() - Unable to create MeleeProjectile 1   :"$Self);
	
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		MissedEnemy
//	Purpose:		Animation Trigger function, when Vole attempted to bite, this function destroys the projectile
//	Parameters:		None
//	Return Val:		None
//	Date:			5/3/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function MissedEnemy()
{
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).Miss();
	}
}



//=============================================================================
//
//	States
//
//=============================================================================
//*******************************************************************************
//	Scurry
//*******************************************************************************
State() Scurry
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
		ZoneChange,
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
	//	Scurry:Bump
	//-----------------------------------------------------------------------------
	function Bump ( Actor Other )
	{
		GotoState('Scurry','Turn');
	}

	//-----------------------------------------------------------------------------
	//	Scurry:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Vole : Scurry, TakeDamage() - "$DamageType$" from "$InstigatedBy$"    :"$Self);
		NextState = 'RunAway';
		NextLabel = 'Begin';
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
			GotoState('Acquisition','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Scurry:PickScurryNode
	//-----------------------------------------------------------------------------
	function bool PickScurryNode()
	{
		local NavigationPoint	NavP;
		local NavigationPoint	NavPoints[10];
		local int				NavCount;

		NavCount = 0;

		foreach RadiusPathNodes( class'NavigationPoint', NavP, 500, Self.Location )
		{
			OrderObject = NavP;
			if ( GetDestination() )
			{
				NavPoints[NavCount] = NavP;
				NavCount++;
				if ( NavCount >= 10 )
					break;
			}
		}

		if ( NavCount == 0 )
			return(FALSE);
		else
		{
			OrderObject = NavPoints[Rand(NavCount)];
			GetDestination();
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	//	Scurry:PickScurryTarget
	//-----------------------------------------------------------------------------
	function PickScurryTarget()
	{
		if ( PickScurryNode() )
			return;
		else if ( !PickDestination() ) 
			GotoState('Scurry','Turn');
	}

	//-----------------------------------------------------------------------------
	//	Scurry:TestDestination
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
	//	Scurry:PickDestination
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
	//	Scurry:TestHop
	//-----------------------------------------------------------------------------
	function bool TestHop()
	{
		local actor		Hitactor;
		local vector	HitLocation, HitNormal;
		local vector	Extents;

		Extents.X = Self.CollisionRadius;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight;

		HitActor = Trace( HitLocation, HitNormal, Self.Location, Self.Location+(Vector(Self.Rotation)*128),,Extents);
		if ( HitActor == None )
			return(TRUE);
		else
			return(FALSE);
	}

Begin:
	dlog("CAI-Vole : Scurry, Begin   :"$self);

	if ( Physics == PHYS_Falling )
		WaitForLanding();

	SetPhysics(PHYS_Walking);

Start:
	dlog("CAI-Vole : Scurry, Start   :"$self);

	Acceleration = Vect(0,0,0);
	Goto('StartScurry');

StartScurry:
	dlog("CAI-Vole : Scurry, StartScurry   :"$self);

	PickScurryTarget();

	if ( bTerritorial )
		if ( VSize(Destination - StartingLocation) > TerritoryRadius )
			Goto('Start');

	PlayScurrying();
	MoveTo(Destination, GroundSpeed*WalkingSpeed);

	Goto('GotToScurryTarget');

Turn:
	dlog("CAI-Vole : Scurry, Turn   :"$self);

	Acceleration = Vect(0,0,0);
	TurnTo(Location + 20*VRand());

	Goto('StartScurry');

GotToScurryTarget:
	dlog("CAI-Vole : Scurry, GotToScurryTarget   :"$self);

	if ( Frand() < 0.4 )
	{
		Goto('Wait');
	}
	else if ( Frand() < 0.5 )
	{
		Goto('Hop');
	}

	Goto('Start');

Wait:
	dlog("CAI-Vole : Scurry, Wait   :"$self);

	Acceleration = Vect(0,0,0);

	PlayIdle();
	FinishAnim();

	if ( FRand() < 0.4 )
	{
		PlayIdle();
		FinishAnim();
	}

	Goto('Start');

Hop:
	dlog("CAI-Vole : Scurry, Hop    :"$Self);

	if ( !TestHop() )
		Goto('Wait');

	PlayHop();
	AddVelocity( 0.5*Velocity ); 
	TempVector = Vect(0,0,0);
	TempVector.Z = JumpZ;
	AddVelocity(TempVector);

	FinishAnim();

	Goto('StartScurry');
	
}



//*******************************************************************************
//	Wait
//*******************************************************************************
State() Wait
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
		ZoneChange,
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
	//	Wait:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI-Vole : Wait, TakeDamage() - "$DamageType$" from "$InstigatedBy$"   :"$Self);
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Wait:Tick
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
	//	Wait:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanJump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Wait:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		GotoState('Wait','Falling');
	}

	//-----------------------------------------------------------------------------
	//	Wait:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Wait','Landed');
	}


Begin:
	dlog("CAI-Vole : Wait, Begin   :"$self);

	Acceleration = Vect(0,0,0);
	
	if ( Frand() < 0.2 )
	{
		PlayLunge();
		FinishAnim();
		Goto('Pause');
	}
	else
		Goto('Wait');
	
Pause:
	dlog("CAI-Vole : Wait, Pause   :"$Self);

	AnimRate = 0.0;
	HoldTime = Level.TimeSeconds;

	Goto('Pausing');

Pausing:
	dlog("CAI-Vole : Wait, Pausing   :"$Self);

	if ( HoldTime + 0.75 + Frand() < Level.TimeSeconds )
		Goto('UnPause');
	else
	{
		sleep(0.01);
		Goto('Pausing');
	}

UnPause:
	dlog("CAI-Vole : Wait, UnPause   :"$Self);

	bAnimReversed = TRUE;
	AnimRate = 1.0;
	sleep(0.12);

	Goto('Wait');

Wait:
	dlog("CAI-Vole : Wait, Wait   :"$self);
	
	Acceleration = Vect(0,0,0);

	PlayIdle();
	FinishAnim();

	Goto('Begin');

Falling:
	dlog("CAI-Vole : Wait, Falling    :"$Self);

	PlayRunning();
	WaitForLanding();

	Goto('Landed');

Landed:
	dlog("CAI-Vole : Wait, Landed    :"$Self);

	Goto('Begin');

}


//*******************************************************************************
//	RunAway
//*******************************************************************************
State RunAway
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
		ZoneChange,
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
	//	RunAway:Bump
	//-----------------------------------------------------------------------------
	function Bump ( Actor Other )
	{
		GotoState('RunAway','Turn');
	}

	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage, DamageType="$DamageType);
		NextState = 'RunAway';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	RunAway:PickScurryTarget
	//-----------------------------------------------------------------------------
	function PickScurryTarget()
	{
		if ( !PickDestination() ) 
			GotoState('RunAway','Turn');
	}

	//-----------------------------------------------------------------------------
	//	RunAway:TestDestination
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
	//	RunAway:PickDestination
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
	//	RunAway:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:ReturnToAttack
	//-----------------------------------------------------------------------------
	function bool ReturnToAttack()
	{
		if ( !ValidEnemy() )
			return(FALSE);

		if ( VSize(PlayersLocAtRunaway - Enemy.Location) < 512 )
			return(TRUE);
		else
			return(FALSE);
	}

Begin:
	dlog("CAI-Vole : RunAway, Begin   :"$self);

	if ( !ValidEnemy() )
		PlayersLocAtRunAway = Self.Location;
	else
		PlayersLocAtRunaway = Enemy.Location;

	SetPhysics(PHYS_Walking);
	Goto('Start');

Start:
	dlog("CAI-Vole : RunAway, Start   :"$self);

	Acceleration = Vect(0,0,0);
	Goto('StartScurry');

StartScurry:
	dlog("CAI-Vole : RunAway, StartScurry   :"$self);

	PickScurryTarget();

	PlayScurrying();
	MoveTo(Destination, GroundSpeed*WalkingSpeed);

	Goto('GotToScurryTarget');

Turn:
	dlog("CAI-Vole : RunAway, Turn   :"$self);

	Acceleration = Vect(0,0,0);
	TurnTo(Location + 20*VRand());

	Goto('StartScurry');

GotToScurryTarget:
	dlog("CAI-Vole : RunAway, GotToScurryTarget   :"$self);

	if ( CanTraceEnemy() )
		Goto('StartScurry');
	else if ( ReturnToAttack() )
		GotoState('Acquisition','Begin');
	else
		ChooseNextState();
}


//*******************************************************************************
//	Idle
//*******************************************************************************
State Idle
{
Begin:
	GotoState('Scurry','Begin');
}




//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
