
//=============================================================================
//
// DS9_CreatureAI.
//
//	General Code pertaining to Non-Bipedal AI
//
//=============================================================================

class DS9_CreatureAI expands CTVE_Pawn
	abstract;


//=============================================================================
//
//	Resources
//
//=============================================================================
#exec AUDIO IMPORT NAME=BiteSound1	FILE=sounds\crd_vole_attck_1.wav
#exec AUDIO IMPORT NAME=Die1		FILE=sounds\crd_vole_die_1.wav
#exec AUDIO IMPORT NAME=Die2		FILE=sounds\crd_vole_die_2.wav
#exec AUDIO IMPORT NAME=Hit1		FILE=sounds\crd_vole_hit_1.wav


//=============================================================================
//
//	Global Variables ( Global to this class )
//
//=============================================================================
var( AI_Lunge )			bool			bHasLunge;
var( AI_Lunge )			float			LungeZ;
var( AI_Lunge )			float			LungeRange;
var( AI_Lunge )			float			LungeDamage;
var( AI_Lunge )			float			LungeMomentum;

var( AI_Strafe )		bool			bCanStrafe;
var( AI_Strafe )		float			StrafeMin;
var( AI_Strafe )		float			StrafeMax;

var( AI_Movement )		float			WalkingSpeed;
var( AI_Movement )		float			RunningSpeed;
var( AI_Movement )		float			SwimmingSpeed;
var( AI_Movement )		bool			bNoWater;

var( AI_Combat )		bool			bGrouping;					// teams with own kind to attack, own kind comes to aid
var( AI_Combat )		bool			bHasMeleeAttack; 
var( AI_Combat )		bool			bHasRangedAttack;
var( AI_Combat )		float			RangeAttackDistance;
var( AI_Combat )		float			BiteDamage;
var( AI_Combat )		float			BiteMomentum;

var( AI_Orders )		float			WanderRadius;

var( AI_Startup )		bool			bTerritorial;
var( AI_Startup )		float			TerritoryRadius;
var( AI_Startup )		float			GoHomeTime;
var( AI_Startup )		bool			bFeignsDeath;
var( AI_Startup )		Name			HomePointTag;
var( AI_Startup )		Name			HomeBaseTag;
var( AI_Startup )		Bool			bUseHomeBases;

// used by Dying State
var					bool			bFeignedDeath;

// used by Range Attack State
var					vector			FireSpot;
var					float			LastFireTime;
var					class<actor>	RangedProjectile;
var					Vector			Extents;				// the size of the fired projectile


// used by Patroling State
var					float			PauseTime;
var					bool			bIsWaiting;

// used by Attack State
var					bool			bWaiting;
var					float			WaitTime;
var					bool			bMadeDecision;
var					bool			bNoCharge;
var					bool			bBeingEaten;
var					bool			bPursuing;
var					int				LastStrafe;

// used by the lunge state
var					float			LungeTimer;

// used by Melee State
var					float			MeleeAttackTime;

// used by the TakeHit state
var					bool			bPlayHitAnim;

// general variables
var					int				TurnDirection;
var					vector			TurnDir;
var					float			StartWaitTime;
var					float			StartScowlTime;
var					bool			bAlwaysPlayTakeHit;
var					bool			bScatterCreature;

struct SoundEntry
{
	var float		sVolume;
	var	float		sPitch;
	var float		sRadius;
	var ESoundSlot	sSlot;
	var Sound		sSound;
	var	bool		bNoOverride;
};

var					SoundEntry		FootSteps[4];			// stores the footstep sound
var					SoundEntry		RunSteps[4];
var					SoundEntry		AttackSounds[2];
var					SoundEntry		RoarSounds[3];
var					SoundEntry		HitSounds[4];
var					SoundEntry		IdleSounds[2];

// used by AgitatedWait State
var					NavigationPoint	PrevLastRoamPoint;
var					NavigationPoint LastRoamPoint;
var					Vector			BeginWaitLocation;

//=============================================================================
//
//	Functions
//
//=============================================================================

////////////////////////////////////////////////////////////////////////////////////
//	Function:		KilledBy
//	Purpose:		Handle's all KilledBy events
//	Parameters:		EventInstigator - The actor which caused the kill
//	Return Val:		none
//	Date:			8/22/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
event KilledBy( Actor EventInstigator )
{
}

function Killed( Actor Killer, Pawn Other, Name DamageType )
{
	if ( Self.Health <= 0 )
		return;

	if ( !Self.IsInState('Dying') && !Self.IsInState('Dead') && Other.IsA('PlayerPawn') )
		ChooseNextState();
}

singular event BaseChange()
{
	local float decorMass;

	if ( (base == None) && (Physics == PHYS_None) )
		SetPhysics(PHYS_Falling);
	else if (Pawn(Base) != None)
	{
		Base.TakeDamage( float(int(1-Velocity.Z/400))* Mass/Base.Mass, Self,Location,0.5 * Velocity , 'stomped');	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
		JumpOffPawn();
	}
	else if ( (Decoration(Base) != None) && (Velocity.Z < -400) )
	{
		decorMass = FMax(Decoration(Base).Mass, 1);
		Base.TakeDamage((-2* Mass/decorMass * Velocity.Z/400), Self, Location, 0.5 * Velocity, 'stomped');
	}
}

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
	elog("Called Dummy Creature AI Function - TweenToAcquire");
	Error("Dummy Function Call");	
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
	elog("Called Dummy Creature AI Function - PlayIdle");
	Error("Dummy Function Call");	
}

function PlayStrafeLeft()
{
	elog("Called Dummy Creature AI Function - PlayStrafeLeft");
	Error("Dummy Function Call");	
}

function PlayStrafeRight()
{
	elog("Called Dummy Creature AI Function - PlayStrafeRight");
	Error("Dummy Function Call");	
}

function PlayTurning()
{
	elog("Called Dummy Creature AI Function - PlayTurning");
	Error("Dummy Function Call");	
}

function PlayTurnLeft()
{
	elog("Called Dummy Creature AI Function - PlayTurnLeft");
	Error("Dummy Function Call");	
}

function PlayTurnRight()
{
	elog("Called Dummy Creature AI Function - PlayTurnRight");
	Error("Dummy Function Call");	
}

function PlayScurrying()
{
	elog("Called Dummy Creature AI Function - PlayScurrying");
	Error("Dummy Function Call");	
}

function PlayLunge()
{
	elog("Called Dummy Creature AI Function - PlayLunge");
	Error("Dummy Function Call");	
}

function PlayJumpDown()
{
	elog("Called Dummy Creature AI Function - PlayJumpDown");
	Error("Dummy Function Call");	
}

function PlayInAir()
{
	elog("Called Dummy Creature AI Function - PlayInAir");
	Error("Dummy Function Call");	
}

function PlayLanding()
{
	elog("Called Dummy Creature AI Function - PlayLanding");
	Error("Dummy Function call");
}

function PlayWalking()
{
	elog("Called Dummy Creature AI Function - PlayWalking");
	Error("Dummy Function Call");	
}

function PlayRunning()
{
	elog("Called Dummy Creature AI Function - PlayRunning");
	Error("Dummy Function Call");	
}

function PlaySwimming()
{
	elog("Called Dummy Creature AI Function - PlaySwimming");
	Error("Dummy Function Call");	
}

function PlayRangeAttack()
{
	elog("Called Dummy Creature AI Function - PlayRangeAttack");
	Error("Dummy Function Call");	
}

function PlayMeleeAttack()
{
	elog("Called Dummy Creature AI Function - PlayMeleeAttack");
	Error("Dummy Function Call");	
}

function PlayCharging()
{
	elog("Called Dummy Creature AI Function - PlayCharging");
	Error("Dummy Function Call");	
}

function PlayScowl()
{
	elog("Called Dummy Creature AI Function - PlayScowl");
	Error("Dummy Function Call");	
}

function PlayDying(name DamageType, vector HitLoc)
{
	elog("Called Dummy Creature AI Function - PlayDying");
	Error("Dummy Function Call");	
}

function PlayFrontHit()
{
	elog("Called Dummy Creature AI Function - PlayFrontHit");
	Error("Dummy Function Call");	
}

function PlayBackHit()
{
	elog("Called Dummy Creature AI Function - PlayBackHit");
	Error("Dummy Function Call");	
}

function PlayHitRight()
{
	elog("Called Dummy Creature AI Function - PlayHitRight");
	Error("Dummy Function Call");	
}
	
function PlayHitLeft()
{
	elog("Called Dummy Creature AI Function - PlayHitLeft");
	Error("Dummy Function Call");	
}

function LoopCharging()
{
	elog("Called Dummy Creature AI Function - LoopCharging");
	Error("Dummy Function Call");	
}

function PlayUnCurlUp()
{
	elog("Called Dummy Creature AI Function - PlayUnCurlUp");
	Error("Dummy Function Call");	
}

function PlayCurlUp()
{
	elog("Called Dummy Creature AI Function - PlayCurlUp");
	Error("Dummy Function Call");	
}

function PlayRecover()
{
	elog("Called Dummy Creature AI Function - Recover");
	Error("Dummy Function Call");	
}


////////////////////////////////////////////////////////////////////////////////////
//	End Animation Functions
////////////////////////////////////////////////////////////////////////////////////


////////////////////////////////////////////////////////////////////////////////////
//	Sound Functions
////////////////////////////////////////////////////////////////////////////////////
function PlayFootSteps()
{
	local int temp;

	temp = Rand(4);

	PlaySound(	FootSteps[temp].sSound, 
				FootSteps[temp].sSlot, 
				FootSteps[temp].sVolume,
				FootSteps[temp].bNoOverride,
				FootSteps[temp].sRadius,
				FootSteps[temp].sPitch 
			 );
}

function PlayRunSteps()
{
	local int temp;

	temp = Rand(4);

	PlaySound(	RunSteps[temp].sSound, 
				RunSteps[temp].sSlot, 
				RunSteps[temp].sVolume,
				RunSteps[temp].bNoOverride,
				RunSteps[temp].sRadius,
				RunSteps[temp].sPitch 
			 );
}

function PlayAttacks()
{
	local int temp;

	temp = Rand(2);

	PlaySound(	AttackSounds[temp].sSound,
				AttackSounds[temp].sSlot, 
				AttackSounds[temp].sVolume,
				AttackSounds[temp].bNoOverride,
				AttackSounds[temp].sRadius,
				AttackSounds[temp].sPitch 
			 );
}


function PlayHits()
{
	local int temp;

	temp = Rand(4);

	PlaySound(	HitSounds[temp].sSound, 
				HitSounds[temp].sSlot, 
				HitSounds[temp].sVolume,
				HitSounds[temp].bNoOverride,
				HitSounds[temp].sRadius,
				HitSounds[temp].sPitch 
			 );
}


function PlayRoars()
{
	local int temp;

	temp = Rand(3);

	PlaySound(	RoarSounds[temp].sSound,
				RoarSounds[temp].sSlot, 
				RoarSounds[temp].sVolume,
				RoarSounds[temp].bNoOverride,
				RoarSounds[temp].sRadius,
				RoarSounds[temp].sPitch 
			 );
}


function PlayIdleSounds()
{
	local int temp;

	temp = Rand(2);

	PlaySound(	IdleSounds[temp].sSound,
				IdleSounds[temp].sSlot, 
				IdleSounds[temp].sVolume,
				IdleSounds[temp].bNoOverride,
				IdleSounds[temp].sRadius,
				IdleSounds[temp].sPitch 
			 );
}

////////////////////////////////////////////////////////////////////////////////////
//	End Sound Functions
////////////////////////////////////////////////////////////////////////////////////


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PostBeginPlay
//	Purpose:		to set up internal variables, after this object has been created
//	Parameters:		none
//	Return Val:		none
//	Date:			10/5/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PostBeginPlay()
{
	Super.PostBeginPlay();

	Extents.X = 3.0;
	Extents.Y = 3.0;
	Extents.Z = 3.0;

	bNoCharge = FALSE;
}



////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckAwarenessRadius
//	Purpose:		To find out if objects are within the awareness radius of the creature
//	Parameters:		none
//	Return Val:		bool,		whether or not the player is within the awareness radius of the creature
//	Date:			12/9/99
//	Version:		1.0
//	Note:			sets enemy, since super class does not...expects prioritze functions to do so
////////////////////////////////////////////////////////////////////////////////////
function bool CheckAwarenessRadius()
{
	local bool	bIsThereAnEnemy;
	local int	x;

	bIsThereAnEnemy = Super.CheckAwarenessRadius();
	if ( bIsThereAnEnemy )
	{		
		for ( x = 0; x < 10; x++ )
		{
	//		slog("CAI : CheckAwarenessRadius()- Enemy FOund   :"$Self);
			if ( EnemyList[x].Item != None )
			{
				Enemy = Pawn(EnemyList[x].Item);
				return(TRUE);
			}
		}
	}

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsActorAnEnemy
//	Purpose:		Checks to see if it is a valid enemy
//	Parameters:		Actor, the potential enemy
//	Return Val:		bool
//	Date:			1/5/00
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsActorAnEnemy( Actor PotentialEnemy )
{
	if ( PotentialEnemy == None || PotentialEnemy == Self || (PotentialEnemy.IsA('Pawn') && (Pawn(PotentialEnemy).Health<=0 || Pawn(PotentialEnemy).bHiddenFromAI)) )
		return(FALSE);

	if ( PotentialEnemy.IsA('PlayerPawn') && bCanAttackPlayer )
		return(TRUE);
	else if ( PotentialEnemy.IsA('CTV_AiPawn') && bCanAttackPawns )
		return(TRUE);
	else if ( PotentialEnemy.IsA('DS9_CreatureAI') && bCanAttackCreatures )
	{
		if ( PotentialEnemy.Class == Self.Class && bCanAttackOwnKind )
			return(TRUE);
		else 
			return(FALSE);

		return(TRUE);
	}

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindClosestNode
//	Purpose:		Find the closest node to get on the network for movement
//	Parameters:		radius		- Radius of the scanning area
//	Return Val:		bool,		whether or not a path node was found
//	Date:			5/5/99
//	Version:		2.0
//	Note:			Don't set ORDEROBJECT in this function, just use MoveTarget, 
//					since this should be a one hop movement
////////////////////////////////////////////////////////////////////////////////////
function bool FindClosestNode(float radius)
{
	local NavigationPoint	PathN, BestChoice;
	local float				Distance;
	local float				BestDistance;
	local vector			HitLocation;
	local vector			HitNormal;
	local actor				HitActor;

	MoveTarget =	None;
	PathN =			None;
	BestChoice =	None;
	HitActor =		None;
	BestDistance=	1000.0;
	Distance=		0.000001;

	//log("CAI : FindClosestNode(), searching for the closet Node to get on the network");
//	foreach RadiusActors( class'NavigationPoint', PathN, Radius)
	foreach RadiusPathNodes( class'NavigationPoint', PathN, Radius, Self.Location )
	{
		//log("CAI : FindClosestNode(), Found a Path Node");
		HitActor = Trace(HitLocation, HitNormal, PathN.Location, Self.Location);
		if ( HitActor == None || HitActor == PathN )
		{
			Distance = VSize( PathN.Location - Location );
			if ( Distance < BestDistance)
			{
				//log("CAI : FindClosestNode(), Found a Node that I can go to! = "$PathN);
				BestChoice = PathN;
				BestDistance = Distance;
			}
		}
	}
	
	if ( BestChoice != None )
	{
//		log("CAI : FindClosestNode(), found a node to go to ="$BestChoice);
		OrderObject = BestChoice;
		MoveTarget = BestChoice;
		Destination = BestChoice.Location;
		return( TRUE );
	}

	slog("CAI : FindClosestNode(), Could not reach the network");
	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PawnTakeDamage
//	Purpose:		Dummy function wrapper, for enforcer land, making the code a bit easier
//	Parameters:		
//	Return Val:		
//	Date:			2/17/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PawnTakeDamage(	int Damage, 
							Actor instigatedBy, 
							Vector hitlocation,
							Vector momentum, 
							name damageType )
{
	CreatureTakeDamage( Damage, InstigatedBy, HitLocation, Momentum, damageType );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreatureTakeDamage
//	Purpose:		General way of handling damage to an AI creature
//	Parameters:		Damage,			amount of damage caused by hit
//					InstigatedBy,	The pawn which instigated the damage
//					HitLocation,	The location of the hit
//					Momentum,		The amount of momentum induced by the damage
//					DamageType,		The type of damage
//	Return Val:		None
//	Date:			8/25/99
//	Version:		3.0
//	Note:			This function determines the creatures basic response and what to do when
//					it has been hit 
//						will apply damage to the creature
//						creature will choose it's attack response
////////////////////////////////////////////////////////////////////////////////////
function CreatureTakeDamage(	int Damage, 
								Actor instigatedBy, 
								Vector hitlocation,
								Vector momentum, 
								name damageType		)
{
	local int ActualDamage;

	slog("TEST : InstigatedBy ="$InstigatedBy$"   Damage ="$Damage$"   DamageType ="$DamageType);

	//********************************************
	// INITIAL TESTS
	//********************************************
	if ( bTargeted )				// didn't react in time, got hit
		bTargeted = FALSE;

	if ( Health < 0 )				// pawn is already dead, shouldn't be here
		return;

	if ( Physics == PHYS_None )
		SetMovementPhysics();

	if ( InstigatedBy == Self )		// don't let the pawns hurt themselves, for the moment
		return;

	//********************************************
	// HANDLE MOMENTUM CHANGE
	//********************************************
	HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);

	//********************************************
	// HANDLE HEALTH CHANGE
	//********************************************
	if ( InstigatedBy.IsA('Pawn') )
		ActualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));
	else
		ActualDamage = Damage;
	
	if ( (InstigatedBy != None) && (InstigatedBy.IsA(Class.Name) || self.IsA(InstigatedBy.Class.Name)) )
		ActualDamage = ActualDamage * FMin(1 - ReducedDamagePct, 0.35);
	else if ( (ReducedDamageType == 'All') || ((ReducedDamageType != '') && (ReducedDamageType == damageType)) )
		ActualDamage = float(actualDamage) * (1 - ReducedDamagePct);

	Health -= actualDamage;

	//********************************************
	// HANDLE REACTION
	//********************************************
	if ( Health > 0 )
	{
		// if I have never been attacked, I need to remember that I have been attacked already
		if ( !bBeenAttacked )	
			bBeenAttacked = TRUE;

		// if I was ignoring the player and the player just attacked me, that pisses me off, I will now hate the player
		if ( !bCanAttackPlayer && InstigatedBy.IsA('PlayerPawn') && (!bFriend && InstigatedBy.IsA('PlayerPawn')) )
			bCanAttackPlayer = TRUE;

		// I need to add myself to the my enemies list
		if ( InstigatedBy.IsA('Pawn') )
			Pawn(instigatedBy).AddToEnemyList(self);
		
		// I am still alive, it's time to defend myself, determine response after being attacked
		if ( bPlayHitAnim )
			GotoState('TakeHit','Begin');
		else
		{
			PlayHits();
			if ( NextState == 'RunAway' )
				GotoState('RunAway','Begin');
			else if ( Self.IsInState('Idle') && NextState == 'Attack' )
				GotoState(NextState,NextLabel);
			else if ( NextState != '' )
				GotoState(NextState, NextLabel);
			return;
		}
	}
	else
		// the pawn didn't make it.....
		GotoState('Dying','Begin');
}



////////////////////////////////////////////////////////////////////////////////////
//	Function:		ScanForObjects
//	Purpose:		Visibility determination for a creature, scans the environment, 
//					and places any items which it can see, into it's visibility list
//	Parameters:		none
//	Return Val:		none
//	Date:			10/10/00
//	Version:		1.0
//	NOTE:			Wrapper for creatures
////////////////////////////////////////////////////////////////////////////////////
function ScanForObjects()
{
	ScanForActors();
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseNextState
//	Purpose:		Reset Function for each creature
//	Parameters:		none
//	Return Val:		none
//	Date:			10/3/99
//	Version:		1.0
//	NOTE:			should be overriden in substates depending on behavior
////////////////////////////////////////////////////////////////////////////////////
function ChooseNextState()
{
	elog("Called Dummy Creature AI Function - ChooseNextState");
	Error("Dummy Function Call");	
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ScanForObjects
//	Purpose:		Visibility determination for a creature, scans the environment, 
//	Parameters:		none
//	Return Val:		none
//	Date:			10/3/99
//	Version:		1.0
//	NOTE:			replacement to ScanForActors(), specific to creatures
////////////////////////////////////////////////////////////////////////////////////
function bool ValidEnemy(optional Actor Other)
{
	local Actor CheckActor;

	if ( Other != None )
		CheckActor = Other;
	else
		CheckActor = Enemy;
		
	return( 
		CheckActor != None 	&&
		Pawn(CheckActor).Health > 0 &&
		CheckActor != Self
		);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ContinueAttack
//	Purpose:		Determines if the object can still, or wants, to continue attacking
//	Parameters:		none
//	Return Val:		bool,	true=Continue attacking, false=don't attack anymore
//	Date:			10/5/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool ContinueAttack()
{
	local actor		HitActor;
	local vector	HitNormal, HitLocation;

	// is the enemy still valid	
	if ( !ValidEnemy(Enemy) )
	{
		return( FALSE );
	}

	// determine if I want to keep attacking
//	if ( Health < 0.5 * (1-Courage) * default.Health )
//	{
//		// don't keep attacking 
//		GotoState( 'RunAway','Begin' );
//		return(FALSE);
//	}

	// check if the enemy can still be seen
	HitActor = Trace(HitLocation, HitNormal, Enemy.Location, Location );
	if ( HitActor == None || HitActor == Enemy )
		return(TRUE);

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DeterminePrey
//	Purpose:		Determines if there is prey or an enemy around
//	Parameters:		none
//	Return Val:		bool,	true=an enemy or prey has been found
//	Date:			11/5/99
//	Version:		1.0
//  NOTE:			Shoud be overriden in substates....
////////////////////////////////////////////////////////////////////////////////////
function bool DeterminePrey()
{
	return(DetermineEnemy());
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckMeleeRange
//	Purpose:		Determines if the enemy of this object is within melee range
//	Parameters:		optional float, distance to enemy 
//	Return Val:		bool,	true=within melee range
//	Date:			10/5/99
//	Version:		1.0
//  NOTE:			if distance=0, function determines range
////////////////////////////////////////////////////////////////////////////////////
function bool CheckMeleeRange(optional float Distance)
{
	if ( !ValidEnemy(Enemy) )
		return(FALSE);

	// if set to 0, function determines the distance
	if ( Distance == 0 )
		Distance = VSize(Enemy.Location - Location);

	if ( Distance < (MeleeRange + CollisionRadius) )
		return(TRUE);
	else
		return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineNumberOfFriendlies
//	Purpose:		Determines the number of friendly creatures, within the viscinity of this creature
//	Parameters:		optional float, distance to enemy 
//	Return Val:		int,	number of friendly creatures around
//	Date:			10/5/99
//	Version:		1.0
//  NOTE:			can be overridden in substates to reduce #of comparisons
////////////////////////////////////////////////////////////////////////////////////
function int DetermineNumberOfFriendlies()
{
	local DS9_CreatureAI	Friend;
	local int				temp;

	temp = 0;

//	ForEach RadiusActors(class'DS9_CreatureAI' ,Friend, SightRadius)
	foreach RadiusPawns( class'DS9_CreatureAI', Friend, Self.SightRadius, Self.Location )
	{
		if ( Friend.class == Self.Class )
			temp++;
	}

	return(Temp);
}



////////////////////////////////////////////////////////////////////////////////////
//	Function:		AlertMyComrades
//	Purpose:		if a creature is a "Scatter" Type of creature, this function alerts
//					creatures of the same kind to scatter
//	Parameters:		none
//	Return Val:		none	
//	Date:			12/14/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function AlertMyComrades()
{
	local Pawn P;

//	foreach RadiusActors( class'Pawn', P, 512 )
	foreach RadiusPawns( class'Pawn', P, 512, Self.Location )
	{
		if ( P.class == Self.Class )
		{
			GotoState('RunAway','Begin');
		}
	} 
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		HearNoise
//	Purpose:		Global way of handling sound stimulus
//	Parameters:		float,	The loudness of the sound( 0..1 )
//					actor,	The source of that sound
//	Return Val:		none
//	Date:			1/16/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
event HearNoise( float Loudness, actor Instigator )
{
	local bool inView;
	local vector outVect;

	slog("AI : HearNoise() ");

	// If I'm in the process of dying, I can't hear sounds
	if ( Self.IsInState('Dying') )
		return;

//<NOTE> Orig Test, prior to C++ code change
//	if ( InFieldOfView(Instigator, self, SightRadius, cosFOV, ,7)!=0 )
	if ( CheckFOV(self.Location, Self.Rotation, Instigator, SightRadius, cosFOV, outVect) > 0.0 )
		inView = TRUE;
	else 
		inView = FALSE;

	if ( Instigator.IsA('Projectile') )
	{
		if ( !InView )
		{
			slog("AI : HearNoise() - StimProjectile");
			GotoState('Idle','Begin');
			return;
		}
		else
		{
			slog("AI : HearNoise() - StimProjectile, InView");
			Enemy = Pawn(Instigator.Owner);
			GotoState('Acquisition','Begin');
			return;
		}
	}
	else if ( Instigator.IsA('PlayerPawn') )
	{
		if ( !InView )
		{
			slog("AI : HearNoise() - StimPlayer");
			GotoState('Idle','Begin');
			return;
		}
		else
		{
			slog("AI : HearNoise() - StimPlayer, InView");
			Enemy = Pawn(Instigator);
			GotoState('Acquisition','Begin');
			return;
		}
	}
	else
	{
		GotoState('Idle','Begin');
		return;
	}
}


//=============================================================================
//
//	States
//
//=============================================================================
//*******************************************************************************
//	StartUpAI2
//*******************************************************************************
State StartUpAI2
{
ignores	Tick,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
		Destroyed,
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
	if ( bTransportsIn && !bTransported )
	{
		Acceleration = Vect(0,0,0);
		bTransported = TRUE;
		TransporterBeamIn(class'CTV_TransporterBeamIn', self);
		Sleep(4.8);
	}

	if ( bIdleTillPlayer )
		GotoState('Stasis');
	else
		ChooseNextState();

}

//*******************************************************************************
//	Stasis
//*******************************************************************************
// Static state, puts pawns into an inactive state waiting for trigger or the enemy
State Stasis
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

	//-----------------------------------------------------------------------------
	//	Stasis:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() || CheckAwarenessRadius() )
		{
			DetermineEnemy();
			if ( NextState == 'Acquisition' )
				GotoState(NextState,NextLabel);
		}
	}

	//-----------------------------------------------------------------------------
	//	Stasis:Trigger
	//-----------------------------------------------------------------------------
	function Trigger( actor Other, pawn EventInstigator )
	{
		if ( Other.Event == 'Kill' )
		{
			Enemy = EventInstigator;
			GotoState('Acquisition','Begin');
		}
		else 
			GotoState('Idle','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Stasis:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
		{
			enemy = Pawn(other);
			GotoState('Acquisition','Begin');
		}
		else
			GotoState('Idle','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Stasis:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'Acquisition';
		NextLabel = 'Begin';		
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}


Begin:
}
  

//*****************************************************************************
//	TakeHit
//*****************************************************************************
State TakeHit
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
	//	TakeHit:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage, DamageType="$DamageType);
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	TakeHit:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		if ( bPlayHitAnim )
			Acceleration = Vect(0,0,0);

		PlayHits();
	}

Begin:
	Goto('TakeHitFront');

TakeHitFront:
	if ( GetAnimGroup(AnimSequence) == 'TakeHit' || !bPlayHitAnim )
		Goto('Done');

	PlayFrontHit();

	Goto('TakenHit');

TakeHitBack:
	if ( GetAnimGroup(AnimSequence) == 'TakeHit' || !bPlayHitAnim )
		Goto('Done');
	PlayBackHit();

	Goto('TakenHit');

TakeHitRight:
	if ( GetAnimGroup(AnimSequence) == 'TakeHit' || !bPlayHitAnim )
		Goto('Done');
	PlayHitRight();
	
	Goto('TakenHit');

TakeHitLeft:
	if ( GetAnimGroup(AnimSequence) == 'TakeHit' || !bPlayHitAnim )
		Goto('Done');
	PlayHitLeft();

	Goto('TakenHit');

TakenHit:
//	BroadCastMessage(self$" TakenHit, Health ="$Health);
	dlog("CAI : TakeHit, TakenHit");

	FinishAnim();

	sleep(RecoveryTime * Alertness);

Done:
	GotoState(NextState, NextLabel);
}


//*****************************************************************************
//	Dying
//*****************************************************************************
// State used when a Creature dies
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
		Attach,
		Detach,
		TakeDamage,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Dying:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('Timer');
	}

	//-----------------------------------------------------------------------------
	//	Dying:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Dying:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		dlog("AI - Dying, Timer()   :"$Self);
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
		dlog("AI - Dying, RemoveCorpse() :"$Self);
		if ( !bHidden )
			Destroy();
	}

	//-----------------------------------------------------------------------------
	//	Dying:Landed
	//-----------------------------------------------------------------------------
	event Landed(vector HitNormal)
	{
		PositionCorpse();
		SetPhysics(PHYS_Walking);
		PlayDying('Falling',Self.Location);
		GotoState('Dying','FinishedDeath');
	}

Begin:
	dlog("CAI : Dying, Begin   :"$Self);

	Disable('Timer');

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	PlayDying('Death', vect(0,0,0));	
	FinishAnim();

	Goto('FinishedDeath');

FinishedDeath:
	dlog("CAI : Dying, FinishedDeath   :"$Self);

	SetOwner(None);

	PositionCorpse();

//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);

	SetCollision( false, false, false );
	
	if ( bFeignsDeath  && !bFeignedDeath )
	{
		if ( FRand() < 0.25 )
			GotoState('FeignDeath','Begin');
	}

	Goto('Wait');

Wait:
	dlog("CAI : Dying, Wait    :"$Self$" Has DIED");

	sleep(20);
	if ( CanTracePlayer() )	// don't disappear if the player can still see
		Goto('Wait');
	else
	{
		dlog("AI - Dying, Wait - SetTimer   :"$Self);
		RemoveCorpse();
	}
}


//*******************************************************************************
//	FeignDeath
//*******************************************************************************
State FeignDeath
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

Begin:
	bFeignedDeath = TRUE;
	sleep(5+Rand(3));

	Health = 0.5 * Self.Default.Health;
	SetCollision( true, true, true );

	PlayRecover();
	FinishAnim();

	GotoState('Attack','Begin');
}


//*******************************************************************************
//	Patroling
//*******************************************************************************
State Patroling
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
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Patroling:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Patroling:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	Patroling:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Patroling:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('Patroling','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	Patroling:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Patroling','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	Patroling:HearNoise
	//-----------------------------------------------------------------------------
	event HearNoise( float Loudness, actor Instigator )
	{
		local bool inView;
		local vector outVect;

		slog("AI : HearNoise() ");

		// If I'm in the process of dying, I can't hear sounds
		if ( Self.IsInState('Dying') )
			return;

//<NOTE>MIA - Original Test, prior to C++ code change
//		if ( InFieldOfView(Instigator, self, SightRadius, cosFOV, ,7)!=0 )
		if ( CheckFOV(self.Location, Self.Rotation, Instigator, SightRadius, cosFOV, outVect) > 0.0 )
			inView = TRUE;
		else 
			inView = FALSE;

		if ( Instigator.IsA('Projectile') )
		{
			if ( InView )
			{
				slog("AI : HearNoise() - StimProjectile, InView");
				Enemy = Pawn(Instigator.Owner);
				GotoState('Acquisition','Begin');
				return;
			}
		}
		else if ( Instigator.IsA('PlayerPawn') )
		{
			if ( InView )
			{
				slog("AI : HearNoise() - StimPlayer, InView");
				Enemy = Pawn(Instigator);
				GotoState('Acquisition','Begin');
				return;
			}
		}
	}

	//-----------------------------------------------------------------------------
	// Patroling:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DeterminePrey() )
		{
			GotoState(NextState,NextLabel);
			return;
		}
	}

	//-----------------------------------------------------------------------------
	// Patroling:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
			GotoState('Acquisition');
		else
			Super.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	Patroling:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI : TakeHit, I (" $self $") Took Damage ");
		Enemy = Pawn(InstigatedBy);
		NextState = 'Acquisition';
		Nextlabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	// Patroling:FindPatrolPoint
	//-----------------------------------------------------------------------------
	function bool FindPatrolPoint()
	{
		local PatrolPoint NavP;

//		Foreach RadiusActors(class'PatrolPoint', NavP, SightRadius)
		foreach RadiusPathNodes( class'PatrolPoint', NavP, Self.SightRadius, Self.Location )
		{
			if ( NavP.UserTag == Self.Tag )
			{
				slog("CAI : Patroling, FindPatrolPoint() - Matched Tags");
				if ( PointReachable(NavP.Location) )
				{
					slog("CAI : Patroling, FindPatrolPoint() - Matched Tags and NavP is reachable");
					OrderObject = NavP;
					return(TRUE);
				}
			}
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	// Patroling:FindNextPatrolPoint
	//-----------------------------------------------------------------------------
	function bool FindNextPatrolPoint()
	{
		local NavigationPoint temp;

		temp = PatrolPoint(OrderObject).NextPatrolPoint;
		if ( temp == None )
		{
			OrderObject = None;
			return(FALSE);
		}
		else
		{
			OrderObject = Temp;
			return(TRUE);
		}
	}

Begin:
	dlog("CAI : Patroling, Begin   :"$Self);

	bIsAttacking = FALSE;
	Enemy = None;

	Goto('GetToPatrolPoint');

GetToPatrolPoint:
	dlog("CAI : Patroling, GetToPatrolPoint   :"$Self);

	if ( !FindPatrolPoint() )
	{
		elog("CAI : Patroling, GetToPatrolPoint - Unable to find a PatrolPoint to start at   :"$self);
		GotoState('Idle','Begin');
	}
	else
	{
		MoveTarget = FindPathToward(OrderObject);
		if ( MoveTarget == None )
		{
			elog("CAI : Patroling, GetToPatrolPoint - Can't reach PatrolPoint("$OrderObject$")   :"$self);
			GotoState('Idle','Begin');
		}
		else
		{
			Goto('MoveToPatrolPoint');
		}
	}

MoveToPatrolPoint:
	dlog("CAI : Patroling, MoveToPatrolPoint   :"$Self);

	PlayWalking();
	MoveToward(MoveTarget, GroundSpeed*WalkingSpeed);

	if ( OrderObject == MoveTarget )
		Goto('ArrivedAtPatrolPoint');
	else
	{
		MoveTarget = FindPathToward(OrderObject);
		if ( MoveTarget == None )
		{
			elog("CAI : Patroling, GetToPatrolPoint - Can't reach PatrolPoint("$OrderObject$")   :"$self);			
			GotoState('Idle','Begin');
		}
		else
			Goto('MoveToPatrolPoint');
	}

ArrivedAtPatrolPoint:
	dlog("CAI : Patroling, ReachedPatrolPoint   :"$Self);

	Acceleration = Vect(0,0,0);

	sleep(0.01);	// gotta give the engine a chance
	if ( PatrolPoint(MoveTarget).PauseTime > 0 )
	{
		DesiredRotation = MoveTarget.Rotation;
//		TurnTo( Vector(MoveTarget.Rotation) );

		PauseTime = Level.TimeSeconds;

		TweenToFighter(0.07);
		FinishAnim();

		Goto('Pausing');
	}
	else
		Goto('GoToNextPatrolPoint');

GoToNextPatrolPoint:
	dlog("CAI : Patroling, GoToNextPatrolPoint   :"$Self);

	if ( !FindNextPatrolPoint() )
	{
		elog("CAI : Patroling, GoToNextPatrolPoint - broken patrol route    :"$Self);
		GotoState('Idle','Begin');
	}
	else
	{
		MoveTarget = FindPathToward(OrderObject);
		if ( MoveTarget == None )
		{
			elog("CAI : Patroling, GoToPatrolPoint - Can't reach PatrolPoint("$OrderObject$")   :"$self);
			GotoState('Idle','Begin');
		}
		else
		{
			Goto('MoveToPatrolPoint');
		}
	}

Pausing:
	dlog("CAI : Patroling, Pausing   :"$Self);

	bIsWaiting = TRUE;

	sleep(0.01); // gotta give the engine a chance
	// if the level designers want an animation to be played while the pawn
	// is pausing on it's patrol route
	if ( (PatrolPoint(OrderObject).PatrolAnim != '') && (PatrolPoint(OrderObject).numAnims > 0) )
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		PlayAnim(PatrolPoint(OrderObject).PatrolAnim);
		FinishAnim();
		Patrolpoint(OrderObject).AnimCount = Patrolpoint(OrderObject).numAnims;
		While ( Patrolpoint(OrderObject).AnimCount > 0 )
		{
			Patrolpoint(OrderObject).AnimCount--;
			if (Patrolpoint(OrderObject).PatrolSound != None )
				PlaySound( Patrolpoint(OrderObject).PatrolSound ); 
			PlayAnim(Patrolpoint(OrderObject).PatrolAnim);
			FinishAnim();
		}
	}
	else
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		if ( !IsAnimating() ) 
			PlayIdle();
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("CAI : Patroling, CheckPauseTime   :"$Self);

	if ( (PauseTime + PatrolPoint(MoveTarget).PauseTime) < Level.TimeSeconds )
	{
		sleep(0.01);
		Goto('GoToNextPatrolPoint');
	}
	else
	{
		sleep(0.01);
		Goto('Pausing');
	}

Jumped:
	dlog("CAI : Patroling, Jumped   :"$Self);

//	Velocity*=2;
	if ( VSize( Velocity ) < (0.2*GroundSpeed) )
		Velocity = Vector(Rotation)*(0.2*GroundSpeed);
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	PlayInAir();
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("CAI : Patroling, Landed   :"$Self);

	PlayLanding();
	FinishAnim();
	Goto('MoveToPatrolPoint');
}


//*******************************************************************************
//	Sequence
//*******************************************************************************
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
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Sequence:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Sequence:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Sequence:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState = 'Sequence';
		Nextlabel = 'Moving';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('Sequence','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Sequence','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Sequence:DetermineDistanceToEnemy
	//-----------------------------------------------------------------------------
	function float DetermineDistanceToEnemy()
	{
		local vector	t1;
		local float		distance;
		
		t1 = Self.Location - Enemy.Location;
		distance = t1.x*t1.x + t1.y*t1.y + t1.z*t1.z;

		return( distance );
	}

	//-----------------------------------------------------------------------------
	//	Sequence:FindNextAlarmPoint
	//-----------------------------------------------------------------------------
	function bool FindNextAlarmPoint()
	{
		local CTV_AlarmPoint Apoint;

//		foreach AllActors(class'CTV_AlarmPoint', Apoint )
		foreach AllPathNodes( class'CTV_AlarmPoint', Apoint )
		{
			if ( CTV_AlarmPoint(OrderObject).NextAlarmPoint == Apoint.Tag )
			{
				OrderObject = APoint;
				MoveTarget = APoint;
				Destination = APoint.Location;
				
				slog("CAI : Sequence, FindNextAlarmPoint, another alarm point was found  "$OrderObject$"    "$self);
				return(TRUE);
			}
		}

		elog("CAI : Sequence, FindNextAlarmPoint() - No next point was found");
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:FindFirstAlarmPoint
	//-----------------------------------------------------------------------------
	function bool FindFirstAlarmPoint()
	{
		Local CTV_AlarmPoint	Apoint;

//		ForEach AllActors( class'CTV_AlarmPoint', Apoint )
		foreach AllPathNodes( class'CTV_AlarmPoint', Apoint )
		{
			//log("CAI : Sequence, FindAlarmPoint() -"$APoint$"  Tag="$APoint.OwnerTag);
			if ( APoint.OwnerTag == self.AlarmPointTag )
			{
				OrderObject = APoint;
				MoveTarget = APoint;
				Destination = APoint.Location;
				return(TRUE);	// indicate that an alarm point was found
			}
		}

		return(FALSE);
	}

	
Begin:
	dlog("CAI : Sequence, Begin   :"$Self);

	Goto('FindStartingPoint');

FindStartingPoint:
	dlog("CAI : Sequence, FindStartingPoint   :"$Self);

	if ( FindFirstAlarmPoint() )
	{
		//log("CAI : Sequence, GetToAlarm - An Alarm Point was found");
		Goto('GetToAlarmPoint');
	}
	else
	{
		// no alarm point was found, bail out and go back to acquisition
		//log("CAI : Sequence, GetToAlarm - NO Alarm Point was found");
		Goto('Done');
	}

GetToAlarmPoint:
	dlog("CAI : Sequence, GetToAlarmPoint   :"$Self);

	slog("CAI : Sequence, GetToAlarmPoint - OrderObject ="$Orderobject);
	MoveTarget = FindPathToward(OrderObject);
	if ( MoveTarget == None )
	{
		log("CAI : Sequence, GetToAlarmPoint,  Unable to find path toward OrderObject("$OrderObject$")   :"$Self);
		Goto('Done');
	}
	else
		Goto('Moving');

Moving:
	dlog("CAI : Sequence, Moving   :"$Self);

	PlayRunning();
	MoveToward(MoveTarget, GroundSpeed * RunningSpeed);

	Goto('AtNode');

AtNode:
	dlog("CAI : Sequence, AtNode   :"$Self);

	if ( MoveTarget == OrderObject )
		Goto('AtAlarmPoint');
	else
	{
		MoveTarget = FindPathToward(OrderObject);
		if ( MoveTarget == None )
		{
			elog("CAI : Sequence, AtNode, - Broken Path   :"$Self);
			Goto('Done');
		}
		else
			Goto('Moving');
	}

AtAlarmPoint:
	dlog("CAI : Sequence, AtAlarmPoint   :"$Self);

	if ( CTV_AlarmPoint(MoveTarget).PauseTime > 0 )
	{
		Acceleration = Vect(0,0,0);	// make sure he is stopped before he rotates
		TurnTo(Location+vector(OrderObject.Rotation)); 

		PauseTime = Level.TimeSeconds;

		TweenToFighter(0.07);
		FinishAnim();

		Goto('Pausing');
	}
	else
		Goto('FindNextPoint');
	
Pausing:
	dlog("CAI : Sequence, Pausing   "$self);

	bIsWaiting = TRUE;

	// if the level designers want an animation to be played while the pawn
	// is pausing on it's patrol route
	if ( (CTV_AlarmPoint(OrderObject).Anim != '') && (CTV_AlarmPoint(OrderObject).numAnims > 0) )
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		PlayAnim(CTV_AlarmPoint(OrderObject).Anim);
		FinishAnim();

		CTV_AlarmPoint(OrderObject).AnimCount = CTV_AlarmPoint(OrderObject).numAnims;
		While ( CTV_AlarmPoint(OrderObject).AnimCount > 0 )
		{
			CTV_AlarmPoint(OrderObject).AnimCount--;
			if (CTV_AlarmPoint(OrderObject).AlarmSound != None )
				PlaySound( CTV_AlarmPoint(OrderObject).AlarmSound ); 
			PlayAnim(CTV_AlarmPoint(OrderObject).Anim);
			FinishAnim();
		}
	}
	else
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		if ( !IsAnimating() ) 
			PlayIdle();
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("CAI : Sequence, CheckPauseTime   "$Self);

	if ( (PauseTime + CTV_AlarmPoint(OrderObject).PauseTime) < Level.TimeSeconds )
	{
		Goto('FindNextPoint');
	}
	else
	{
		Goto('Pausing');
	}


FindNextPoint:
	dlog("CAI : Sequence, FindNextPoint   :"$Self);

	if ( FindNextAlarmPoint() )
		Goto('Moving');
	else
		Goto('Done');

Done:
	dlog("CAI : Sequence, Done   :"$Self);

	bAlarmRunner = FALSE;

	if ( NextState == '' || NextLabel =='' )
		GotoState('Attack','Begin');
	else
		GotoState(NextState,NextLabel);

Jumped:
	dlog("CAI : Sequence, Jumped   :"$Self);

//	Velocity*=2;
	if ( VSize( Velocity ) < (0.2*GroundSpeed) )
		Velocity = Vector(Rotation)*(0.2*GroundSpeed);
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	PlayInAir();
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("CAI : Sequence, Landed   :"$Self);

	PlayLanding();
	FinishAnim();
	Goto('MoveToPoint');
}


//*******************************************************************************
//	Acquisition
//*******************************************************************************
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
	//	Acquisition:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		if ( bScatterCreature )
		{
			AlertMyComrades();
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Acquisition';
			Nextlabel = 'WhatToDo';
		}
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:DetermineAction
	//-----------------------------------------------------------------------------
	// now that the creature has chosen a potential enemy, 
	// what does the creature want to do about it
	Function DetermineAction()
	{
		if ( (AttitudeToPlayer == ATTITUDE_Hate) && Enemy.IsA('PlayerPawn') )
		{
			GotoState('Acquisition','Attack');
			return;
		}

		// give it a chance to just gleer
		if ( FRand() > Courage )
		{
			GotoState('Acquisition','Scowl');
			return;
		}

		// see if creature wants to do more than scowl
		if ( FRand() < Aggressiveness * Courage )
		{
			// see if creature is willing to attack
			if ( FRand() < AggressiveNess * Courage )
			{
				GotoState('Acquisition','Attack');
				return;
			}

			GotoState('Acquisition','Investigate');
			return;
		}

		GotoState('Acquisition','Scowl');
	}

Begin:
	dlog("CAI : Acquisition, Begin   :"$Self);
//	BroadCastMessage("Acquisition");

	// indicate that the creature is looking at the enemy funny eyed
	Acceleration = Vect(0,0,0);

	if ( !ValidEnemy(Enemy) )
		ChooseNextState();
	
	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnToward(Enemy);

	TweenToAcquire(0.1);
	FinishAnim();

WhatToDo:
	dlog("CAI : Acquisition, WhatToDo   :"$Self);

	if ( !ValidEnemy(Enemy) )
		ChooseNextState();
	
	DetermineAction();

Scowl:
	dlog("CAI : Acquisition, Scowl   :"$Self);

	NextState = '';
	NextLabel = '';

	GotoState('Scowl','Begin');

Investigate:
	dlog("CAI : Acquisition, Investigate   :"$Self);

	NextState = '';
	NextLabel = '';

	GotoState('Investigate','Begin');

ReadyToAttack:
Attack:
	dlog("CAI : Acquisition, Attack   :"$Self);

	NextState = '';
	NextLabel = '';

	GotoState('Attack','Begin');

Done:
	//<NOTE> never actually gets here
	ChooseNextState();
}


//*******************************************************************************
//	Dodge
//*******************************************************************************
State Dodge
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
		TakeDamage,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Dodge:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Dodge:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('Dodge','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	Dodge:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Dodge','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Dodge:DetermineStrafePoint
	//-----------------------------------------------------------------------------
	// bStrafeDir=TRUE for left, FALSE for right
	function bool DetermineStrafePoint( bool bStrafeDir )
	{
		local int x;
		local vector Right, Left, HitLocation, HitNormal;
		local actor HitActor;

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

		HitActor = Trace(HitLocation, HitNormal, Destination, Self.Location);
		if ( HitActor == None )
			return(TRUE);
		else
			return( FALSE );
	}

	//-----------------------------------------------------------------------------
	//	Dodge:Landed
	//-----------------------------------------------------------------------------
	function ChooseDodgeMove()
	{
		local bool bCanStrafeRight, bCanStrafeLeft;

		bCanStrafeRight = FALSE;
		bCanStrafeLeft = FALSE;

		// first see if the creature can get out of the way by strafing
		if ( bCanStrafe )
		{
			if ( DetermineStrafePoint(TRUE) )
				bCanStrafeLeft = TRUE;

			if ( DetermineStrafePoint(FALSE) )
				bCanStrafeRight = TRUE;
		}

		// tried strafing, now 
	}

Begin:
	ChooseDodgeMove();


Jumped:
	dlog("CAI : Dodge, Jumped   :"$self);

//	Velocity*=2;;
	if ( VSize( Velocity ) < (0.20*GroundSpeed) )
		Velocity = Vector(Rotation)*(0.20*GroundSpeed);;
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	WaitForLanding();

Landed:
	dlog("CAI : Dodge, Landed   :"$self);

	PlayLanding();
	FinishAnim();

	Goto('Moving');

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
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bCanJump = TRUE;
		bAvoidLedges = FALSE;
		Disable('Tick');
		Disable('Timer');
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
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		
		if ( bScatterCreature )
		{
			AlertMyComrades();
			NextState = 'RunAway';
			NextLabel = 'Begin';
			CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		}
		else
		{
			NextState='Attack';
			NextLabel='Begin';
		}
	}


	//-----------------------------------------------------------------------------
	//	Attack:ZoneChange
	//-----------------------------------------------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
		{
//			if ( bCanSwim )
				GotoState('Swimming','Begin');
//			else
//				GotoState('Waiting','Begin');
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
				if ( FRand() > AggressiveNess * Courage ) 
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

	function DetermineGroupAction()
	{
		//<NOTE> Hack for now
		GotoState('Attack','MeleeAttack');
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
	dlog("CAI : Attack, Begin   :"$self);

	bMadeDecision = FALSE;
	StartWaitTime = 0;
	bIsAttacking = TRUE;

WhatToDo:
	dlog("CAI : Attack, WhatToDo   :"$self);

	bBeingEaten = FALSE;
	bWaiting = FALSE;
	Goto('WaitWhatToDo');

WaitWhatToDo:		
	dlog("CAI : Attack, WaitWhatToDo   :"$Self);
	
	if ( !ValidEnemy(Enemy) )
	{
		slog("CAI : Attack, WhatToDo, Not A Valid Enemy, going to choose next state");
		Acceleration = Vect(0,0,0);
		ChooseNextState();
	}

	if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
	{
		Goto('TerritorialWait');
	}

	DetermineAttackAction();

RangedAttack:
	dlog("CAI : Attack, RangeAttack   :"$self);

	NextState = '';
	NextLabel = '';
	GotoState( 'RangeAttack','Begin' );

MeleeAttack:
	dlog("CAI : Attack, MeleeAttack   :"$self);

	// first gotta get to the enemy!, the creature wants to melee attack
	if ( ValidEnemy(Enemy) )
		GotoState( 'Charging','Begin');
	else
		Goto('NoAttack');

NoAttack:
	dlog("CAI : Attack, NoAttack   :"$self);

	Goto('NavigateToEnemy');

GroupAttack:
	dlog("CAI : Attack, GroupAttack   :"$self);

	DetermineGroupAction();

GroupCharge:
	dlog("CAI : Attack, GroupCharge   :"$self);
GroupCircle:
	dlog("CAI : Attack, GroupCircle   :"$self);
GroupSingleAttack:
	dlog("CAI : Attack, GroupSingleAttack   :"$self);

NavigateToEnemy:
	dlog("CAI : Attack, NavigateToEnemy   :"$self);
	
	SetPhysics(PHYS_Walking);

	bCanJump = FALSE;
	if ( !FindReachableNodeNearActor(Enemy) )
	{
		bCanJump = TRUE;
		Goto('StartWaiting');
	}
	bCanJump = TRUE;
//	else
//	{
//		if ( MoveTarget == OrderObject )
//			Goto('StartWaiting');
//		else
//			Goto('StartNavigation');
//	}

StartNavigation:
	dlog("CAI : Attack, StartNavigation   :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
	}
	else if ( GetDestination() )
	{
		Enable('Tick');
		Goto('MovingSlow');
	}
	else
		Goto('StartWaiting');

MovingSlow:
	dlog("CAI : Attack, MovingSlow   :"$Self);

//	if ( CanTraceEnemy() || CanTraceFromMoveTarget() )
		Goto('Moving');

	bPursuing = TRUE;
	
	PlayWalking();
	GroundSpeed = SetGroundSpeed * WalkingSpeed;
	MoveToward(MoveTarget);

	Goto('GotThere');

Moving:
	dlog("CAI : Attack, Moving   :"$self);

	bPursuing = TRUE;
	
	PlayRunning();
	GroundSpeed = SetGroundSpeed * RunningSpeed;
	MoveToward(MoveTarget);

	Goto('GotThere');

GotThere:
	dlog("CAI : Attack, GotThere   :"$Self);
	
	Disable('Tick');

	if ( ActorReachable(Enemy) )
	{
		dlog("CAI : Attack, GotThere - Going to Charging");
		GotoState('Charging','Begin');
	}

	if ( MoveTarget == OrderObject )
		Goto('EndNavigation');
	else
		Goto('StartNavigation');

EndNavigation:
	dlog("CAI : Attack, EndNavigation  :"$Self);

	bPursuing = FALSE;
	Disable('Tick');

	Goto('StartWaiting');

GetOntoNetwork:
	dlog("CAI : Attack, GetOntoNetwork  :"$Self);

	if ( !FindClosestNode(800) )
	{
//		BroadCastMessage(self$" Could Not Get onto the Network");
		dlog("CAI : Attack,  GetOnToNetwork - could not find a pathnode close by, going to Wait. "$self);
		Goto('EndNavigation');
	}
	else
	{
		slog("CAI : Attack, GetOnTheNetwork, Going to the Network, "$self);
		Goto('Moving');
	}  

Jumped:
	dlog("CAI : Attack, Jumped   :"$self);

//	Velocity*=2;
	if ( VSize( Velocity ) < (0.20*GroundSpeed) )
		Velocity = Vector(Rotation)*(0.20*GroundSpeed);;
	Velocity.Z += JumpZ;

	PlayJumpDown();
	FinishAnim();

	WaitForLanding();

Landed:
	dlog("CAI : Attack, Landed   :"$self);

	PlayLanding();
	FinishAnim();

	Goto('Moving');

StartWaiting:
	dlog("CAI : Attack, StartWaiting   :"$self);

	StartWaitTime = Level.TimeSeconds;
	bWaiting = TRUE;
	Goto('Wait');

wait:
	GotoState('AgitatedWait','Begin');

TerritorialWait:
	dlog("CAI : Attack, TerrirorialWait   :"$self);

	bPursuing = FALSE;
	bBeingEaten = TRUE;
	StartWaitTime = Level.TimeSeconds;

StartTerritorialWait:
	dlog("CAI : Attack, StartTerrirorialWait   :"$self);

	Acceleration = Vect(0,0,0);

	if ( bHasRangedAttack && VSize(Enemy.Location - Location ) < RangeAttackDistance )
	{
		if (!( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius)) )
			Goto('WhatToDo');
		else if ( FRand() < 0.40 && bCanStrafe )
			Goto('Strafe');			
		else
			Goto('TerritoryRangeAttack');
	}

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
	dlog("CAI : Attack, Strafe   :"$self);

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
	dlog("CAI : Attack, StrafeRight   :"$self);

	if ( !DetermineStrafePoint(FALSE) )
		Goto('StrafeLeft');

	LastStrafe = 1;
	PlayStrafeRight();
	StrafeFacing(Destination, Enemy);

//	TweenToFighter(0.7);
	Goto('StartTerritorialWait');

StrafeLeft:
	dlog("CAI : Attack, StrafeLeft   :"$self);

	if ( !DetermineStrafePoint(TRUE) )
		Goto('StartTerritorialWait');

	LastStrafe = 0;
	PlayStrafeLeft();
	StrafeFacing(Destination, Enemy);

//	TweenToFighter(0.7);
	Goto('StartTerritorialWait');

TerritoryRangeAttack:
	dlog("CAI : Attack, TerritoryRangeAttack   :"$self);

	NextState = 'Attack';
	NextLabel = 'StartTerritorialWait';
	GotoState('RangeAttack','Begin');

Defend:
//	if ( GetAnimGroup(AnimSequence) != 'Defense' )
//		PlayDefensivePose();

TerritorialIdle:
	dlog("CAI : Attack, TerritorialIdle   :"$self);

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
	dlog("CAI : Attack, DoneTerritoryWait   :"$self);

	ChooseNextState();

}


//*******************************************************************************
//	ContinueAttacking
//*******************************************************************************
State ContinueAttacking
{
Begin:
Done:
	// decided not to range attack any more, figure out what to do next
	GotoState('Attack','WhatToDo');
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
	//	AgitatedWait:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAvoidLedges = FALSE;
		bCanJump = TRUE;
		BeginWaitLocation = Self.Location;
		LastRoamPoint = None;
		PrevLastRoamPoint = None;
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		bCanJump = TRUE;
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy && Physics != PHYS_Falling )
		{
			slog("CAI : AgitatedWait, Bump() - Bumped into Enemy");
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
		
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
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

	//-----------------------------------------------------------------------------
	//	AgitatedWait:PlotMove
	//-----------------------------------------------------------------------------
	function bool PickRoamDestination()
	{
		local NavigationPoint	NavP;
		local NavigationPoint	nPoints[10];
		local int				NavCount;
		local int				x;

		NavCount = 0;
//		ForEach RadiusActors( class'NavigationPoint', NavP, Self.SightRadius, BeginWaitLocation)
		foreach RadiusPathNodes( class'NavigationPoint', NavP, Self.SightRadius, BeginWaitLocation )
		{
			if ( ActorReachable(NavP) && (Navp != LastRoamPoint) && (NavP != PrevLastRoamPoint) )
			{
				nPoints[NavCount] = NavP;
				NavCount++;
			}

			if ( NavCount >= 10 )
				break;
		}

		if ( NavCount == 0 )
		{
			slog("CAI : AgitatedWait, PickRoamDestination  :"$Self);
			return( FALSE );
		}
		else
		{
			x = Rand(NavCount);
			PrevlastRoamPoint = LastRoamPoint;
			LastRoamPoint = nPoints[x];
			Destination = nPoints[x].Location;
			return( TRUE );
		}
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:PlotMove
	//-----------------------------------------------------------------------------
	function PlotMove()
	{
		if ( !PickRoamDestination() )
		{
			if ( !PickDestination() )
				GotoState('AgitatedWait','Turn');
		}
	}

	//-----------------------------------------------------------------------------
	//	AgitatedWait:TestDestination
	//-----------------------------------------------------------------------------
	function bool TestDirection(vector dir, out vector pick)
	{
		local vector HitLocation, HitNormal, dist;
		local float minDist;
		local actor HitActor;

		minDist = FMin(150.0, 4*CollisionRadius);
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
	//	AgitatedWait:PickDestination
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
	dlog("CAI : AgitatedWait, Begin  :"$Self);
	
	Acceleration = Vect(0,0,0);
	StartWaitTime = Level.TimeSeconds;
	bIsAttacking = TRUE;

StartFidgeting:
	dlog("CAI : AgitatedWait, StartFidgeting    :"$Self);

	PlotMove();

Fidget:
	dlog("CAI : AgitatedWait, Fidget   :"$Self);

	PlayRunning();
	MoveTo(Destination);

CheckOnEnemy:
	dlog("CAI : AgitatedWait, CheckOnEnemy   :"$Self);

	// can I get to the enemy now?
	OrderObject = Enemy;
	bCanJump = FALSE;
	if ( ActorReachable(Enemy) || GetDestination() )
		GotoState('Attack','Begin');		// go attack, since I can get to him

	Goto('CheckWaitTime');

CheckWaitTime:
	dlog("CAI : AgitatedWait, CheckWaitTime    :"$Self);

	if ( StartWaitTime + GoHomeTime + Frand() < Level.TimeSeconds )
		Goto('Done');
	else
		Goto('StartFidgeting');

Done:
	dlog("CAI : AgitatedWait, Done   :"$Self);

	if ( bUseHomeBases )
		GotoState('GoToBase');
	else
		ChooseNextState();

Turn:
	dlog("CAI : AgitatedWait, Turn   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnTo(Location + 20*VRand());
	Goto('StartFidgeting');
	
}


//*******************************************************************************
//	GoToBase
//*******************************************************************************
State GoToBase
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	GoToBase:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	GoToBase:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	GoToBase:Tick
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
	//	GoToBase:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		Enemy = Pawn(InstigatedBy);
		NextState = 'Acquisition';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	GoToBase:FindHomeBase
	//-----------------------------------------------------------------------------
	function bool FindHomeBase()
	{
		local int			HomeBaseCount;
		local CTV_HomeBase	HomeBases[10];
		local CTV_HomeBase	hBase;
		local int			ChosenIndex;

		HomeBaseCount = 0;
//		foreach AllActors( class'CTV_HomeBase', hBase )
		foreach AllPathNodes( class'CTV_HomeBase', hBase )
		{
			HomeBases[HomeBaseCount] = hBase;
			HomeBaseCount++;
		}

		if ( HomeBaseCount <= 0 )	// no home bases found
			return( FALSE );

		ChosenIndex = Rand(HomeBaseCount);
		OrderObject = HomeBases[ChosenIndex];
		return( TRUE );
	}

Begin:
	dlog("CAI : GoToBase, Begin   :"$Self);

	if ( !FindHomeBase() )
		Goto('Done');
	else
		Goto('StartMoving');

StartMoving:
	dlog("CAI : GoToBase, StartMoving   :"$Self);

	MoveTarget = FindPathToward( OrderObject );
	if ( MoveTarget == None )
	{
		elog("AI : GoToBase, StartMoving - Broken Path   :"$Self);
		ChooseNextState();
	}
	else
		Goto('Moving');

Moving:
	dlog("CAI : GoToBase, Moving   :"$Self);

	PlayWalking();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
		Goto('Done');
	else
		Goto('StartMoving');

Done:
	dlog("CAI : GoToBase, Done   :"$Self);

	ChooseNextState();
}


//*******************************************************************************
//	Defend
//*******************************************************************************
State Defend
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
	//	Defend:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('Tick');
	}


	//-----------------------------------------------------------------------------
	//	Defend:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
	}

	//-----------------------------------------------------------------------------
	//	Defend:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( bHasRangedAttack && ActorReachable(Enemy) && ((AnimSequence == 'Retract') && (AnimFrame > 0.9)) )
		{
			GotoState('Defend','Attack');
		}
	}

Begin:
	dlog("CAI : Defend, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayCurlUp();
	FinishAnim();

	Goto('Wait');

Wait:
	dlog("CAI : Defend, Wait   :"$Self);

	if ( !CanTraceEnemy() )
	{
		StartWaitTime = Level.TimeSeconds;
		Goto('LeftArea');
	}

	Sleep(0.3);
	Tick(0.0);
	Enable('Tick');
	Goto('Wait');

LeftArea:
	dlog("CAI : Defend, LeftArea   :"$Self);
	
	Disable('Tick');

	if ( StartWaitTime + 10 + FRand() < Level.TimeSeconds )
	{
		Acceleration = Vect(0,0,0);
		PlayUnCurlUp();
		FinishAnim();
		ChooseNextState();
	}
	else if ( CanTraceEnemy() )
	{
		Goto('Wait');		
	}

	Sleep(0.3);
	Goto('LeftArea');
	
Attack:
	dlog("CAI : Defend, Attack   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayUnCurlUp();
	FinishAnim();

	PlayTurning();

	GotoState('Attack','Begin');
	
	
}

//*******************************************************************************
//	RangeAttack
//*******************************************************************************
State RangeAttack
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
	//	RangeAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState='Attack';
		NextLabel='WhatToDo';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("CAI : RangeAttack, Begin   :"$Self);

	if ( VSize(Enemy.Location - Location) > RangeAttackDistance ) 
		Goto('Exit');

	if ( LastFireTime + 1.5 + Frand() < Level.TimeSeconds )
		Goto('Idle');
	else
		Goto('Attack');

Attack:
	dlog("CAI : RangeAttack, Attack   :"$Self);

	if ( !CanFireAtEnemy(FIRE_Waist,Enemy, Extents) )
		Goto('Done');

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	PlayRangeAttack();
	FinishAnim();

	Goto('Done');

Idle:
	dlog("CAI : RangeAttack, Idle   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);
	PlayIdle();
	FinishAnim();

	Goto('IdleCheckTime');

IdleCheckTime:
	dlog("CAI : RangeAttack, IdleCheckTime   :"$Self);	

	if ( LastFireTime + Frand() + 1.5 < Level.TimeSeconds )
		Goto('Attack');
	else
		Goto('Idle');

Done:
	dlog("CAI : RangeAttack, Done   :"$Self);

	sleep(0.01);

	if ( FRand() < (1.0-AggressiveNess) ) 
	{
		if ( CanTraceEnemy() && (VSize(Enemy.Location - Self.Location) < RangeAttackDistance) )
			Goto('IdleCheckTime');
	}

	if ( ContinueAttack() )
	{
		if ( NextState == '' && NextLabel == '' )
			GotoState('Attack','WhatToDo');
		else
			GotoState(NextState, NextLabel);
	}
	else
Exit:
		// decided not to range attack any more, figure out what to do next
		GotoState('Attack','WhatToDo');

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
	//	Melee:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		// make sure, since the state is being exited, that the projectile is gone
		if ( MeleeProjectile != None )
			CTV_MeleeProjectile(MeleeProjectile).Miss();
	}

	//-----------------------------------------------------------------------------
	//	Melee:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState = 'Melee';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Melee:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( !CheckMeleeRange(0) )
		{
			AnimFrame=1.0;
			TweenToFighter(0.05);
			GotoState('Attack','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Melee:Hit
	//-----------------------------------------------------------------------------
	function Hit()
	{
//		AnimFrame = 1.0;
		if ( AnimFrame > 0.50 )
		{
			bAnimReversed = TRUE;
			GotoState('Melee','Recoil');
		}
//		else
//		{
//			TweenToFighter(0.20);
//			GotoState('Melee','Recoil');
//		}
	}

	//-----------------------------------------------------------------------------
	//	Melee:LostChild
	//-----------------------------------------------------------------------------
	function LostChild( actor other )
	{
		Hit();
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
	{
		PlayScowl();
		FinishAnim();
		GotoState('Attack','Begin');
	}	

PlayerRecovering:
	dlog("CAI-Rap : Nelee, PlayerRecovering  :"$Self);

	TurnDirection = DetermineTurnDirection(Enemy);
	if ( TurnDirection == 1 )
		PlayTurnRight();
	else if ( TurnDirection == 2 )
		PlayTurnLeft();
	TurnTo( DetermineFacingLocation() );
	
	Acceleration = Vect(0,0,0);
	PlayIdle();
	FinishAnim();
	Goto('Done');

Recoil:
	FinishAnim();

	sleep(0.1);
	if ( NextState == 'Attack' || NextState == 'Melee' )
		GotoState('Attack','WhatToDo');
	else
		GotoState(NextState, NextLabel);

//	Goto('Begin');

}


//*******************************************************************************
//	LostEnemy
//*******************************************************************************
State LostEnemy
{
ignores	Tick,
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
	//	LostEnemy:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("CAI : LostEnemy, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	TweenToFighter(0.15);
	FinishAnim();

	Goto('WhatToDo');

WhatToDo:
	dlog("CAI : LostEnemy, WhatToDo   :"$Self);

	if ( bTerritorial && (VSize(StartingLocation-Location)>TerritoryRadius) && (VSize(StartingLocation-Enemy.Location)>TerritoryRadius) )
	{
		NextState = '';
		NextLabel = '';
		GotoState('Waiting','Begin');
	}

	// am I a hunter or just really pissed off?
	if ( FRand() < AggressiveNess * Courage * 0.5 )
	{
		GotoState('HuntEnemy','Begin');
	}

	if ( FRand() < Courage )
	{
		Goto('Scowler');
	}

	ChooseNextState();

Scowler:
	dlog("CAI : LostEnemy, Scowler   :"$Self);

	NextState = 'LostEnemy';
	NextLabel = 'Scowled';

	StartScowlTime = Level.TimeSeconds;
	GotoState('Scowl','Begin');

Scowled:
	dlog("CAI : LostEnemy, Scowled   :"$Self);
	
	// can I get to the enemy now?
	if ( ActorReachable(Enemy) ) //<WIP>|| (InFOV(Enemy, Self) && bHasRangeAttack) )
	{
		// I can get to him, go attack
		GotoState('Attack');
	}

	// have I waited enough?
	if ( StartScowlTime + 6 < Level.TimeSeconds )
	{
		ChooseNextState();
	}

	// wait some more or scowl?
	if ( FRand() < 0.3 )
		// think I will scowl some more
		Goto('Scowler');
	else
		// think I will wait a bit
		Goto('Wait');

Wait:
	dlog("CAI : LostEnemy, Wait   :"$Self);

	NextState = 'LostEnemy';
	Nextlabel = 'Scowled';

	GotoState('Waiting','Begin');

}


//*******************************************************************************
//	HuntEnemy
//*******************************************************************************
State HuntEnemy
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
	//	HuntEnemy:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState = 'HuntEnemy';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	HuntEnemy:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		Local Actor HitActor;
		Local Vector HitLocation, HitNormal;

		// just do a trace to the enemy here
		HitActor = Trace(HitLocation, HitNormal, Enemy.Location, Location);
		if ( HitActor == Enemy )
		{
			GotoState('Attack', 'Begin');
			return;
		}
	}

Begin:
	dlog("CAI : HuntEnemy, Begin   :"$Self);

	Goto('FindDestination');

FindDestination:
	if ( !FindNodeNearActor(Enemy) )
		GotoState('LostEnemy','Begin');

GetToDestination:
	dlog("CAI : HuntEnemy, GetToDestination   :"$Self);

	MoveTarget = FindPathToward(OrderObject);
	if ( MoveTarget == None )
	{
		GotoState('LostEnemy','Begin');
	}

	Goto('Moving');

Moving:
	dlog("CAI : HuntEnemy, Moving   :"$Self);

	PlayRunning();
	MoveToward(MoveTarget);

	Goto('GotToDestination');

GotToDestination:
	dlog("CAI : HuntEnemy, GotToDestination    :"$Self);

	If ( MoveTarget == OrderObject )
	{
		GotoState('LostEnemy','Begin');
	}
	else
	{
		MoveTarget = FindPathToward(OrderObject);
		if ( MoveTarget == None )
			GotoState('LostEnemy','Begin');
		else
			Goto('Moving');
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
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("CAI : RunAway, Begin   :"$Self);

	if ( !ValidEnemy(Enemy) )
		ChooseNextState();

	if ( FindSpecificRunAwayPoint() )
		Goto('GetToRunAwayPoint');
	else if ( FindClosestRunAwayPoint() )
		Goto('GetToRunAwayPoint');	
	else
		Goto('Done');

GetToRunAwayPoint:
	dlog("CAI : RunAway, FindRunAwayPoint  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		slog("CAI : GetToRunAwayPoint, ActorReachable  :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
		Goto('Moving');
	else
	{
		slog("CAI : RunAway, GetToRunAwayPoint - Could Not Find A Path -"$Self);
		GotoState('AgitatedWait','Done');
	}

Moving:
	dlog("CAI : RunAway, Moving  :"$Self);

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
	dlog("CAI : RunAway, Moved   :"$Self);

	if ( MoveTarget == OrderObject || (VSize(OrderObject.Location - Self.Location) < 256) )
		Goto('Done');
	else
		Goto('GetToRunAwayPoint');

Done:
	dlog("CAI : RunAway, Done   :"$Self);

	GotoState('Idle','Begin');
}



//*******************************************************************************
//	Waiting
//*******************************************************************************
State Waiting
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Waiting:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		Enemy = Pawn(InstigatedBy);
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Waiting:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local actor		HitActor;
		local vector	HitLocation;
		local vector	HitNormal;

		if ( bIsAttacking && enemy!=None)
		{
			HitActor = Trace(HitLocation, HitNormal, Enemy.Location, Location );
			if ( HitActor == None || HitActor == Enemy )
			{
				if ( bTerritorial && (VSize(StartingLocation - Location) >= TerritoryRadius) )
				{
					if ( bHasRangedAttack )
					{
						GotoState('RangeAttack','Begin');
						return;
					}
				}
				else
					GotoState('Attack','Begin');
			}
		}

	}

Begin:
	dlog("CAI : Waiting, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
  
//	TweenToFighter(0.05);
//	FinishAnim();

StartWait:
	dlog("CAI : Waiting, StartWait   :"$Self);

	StartWaitTime = Level.TimeSeconds;

	sleep(0.05);
	Goto('Waiting');

Waiting:
	dlog("CAI : Waiting, Waiting   :"$Self);

//	if ( GetAnimGroup(AnimSequence) != 'Idle' || (animFrame > 0.95))
	PlayIdle();
	FinishAnim();

	if ( StartWaitTime + 3 < Level.TimeSeconds )
	{
		Goto('DoneWaiting');
	}
	else
	{
		Sleep(0.01);
		Goto('Waiting');
	}

DoneWaiting:
	dlog("CAI : Waiting, DoneWaiting   :"$Self);

	if ( NextState == '' || NextLabel == '' )
		ChooseNextState();
	else
		GotoState(NextState,NextLabel);	
}

//*******************************************************************************
//	Investigate
//*******************************************************************************
State Investigate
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Investigate:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Investigate:Timer
	//-----------------------------------------------------------------------------
	Function Timer()
	{
		local float distToEnemy;

		// see if I can still get to the enemy
		if ( !ActorReachable(Enemy) )
		{
			GotoState('LostEnemy','Begin');
			return;
		}

		// have I gotten close enough to the enemy
		DistToEnemy = VSize(Enemy.Location - Location);
		if ( DistToEnemy < MeleeRange + CollisionRadius )
		{
			GotoState('Acquisition','WhatToDo');
			return;
		}

		GotoState('Investigate','Moving');
	}


	//-----------------------------------------------------------------------------
	//	Investigate:HitWall
	//-----------------------------------------------------------------------------
	Function HitWall(vector HitNormal, actor Wall)
	{
		GotoState('Acquisition','WhatToDo');		
	}


	//-----------------------------------------------------------------------------
	//	Investigate:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
//		BroadCastMessage("CAI - Charging, Tick() distToStart = "$VSize(StartingLocation - Location));
		if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
		{
			GotoState('Waiting','Begin');
		}
	}


Begin:
	dlog("CAI : Investigate, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	SetTimer(0.3, TRUE);

Moving:
	dlog("CAI : Investigate, Moving   :"$Self);

	PlayWalking();
	MoveToward(Enemy);
}

//*******************************************************************************
//	Scowl
//*******************************************************************************
State Scowl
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
	//	Scowl:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("CAI : Scowl, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	PlayScowl();
	FinishAnim();

Done:
	dlog("CAI : Scowl, Done   :"$Self);

	if ( NextState == '' || NextLabel == '' )
		ChooseNextState();
	else
		GotoState(NextState,NextLabel);
}

//*******************************************************************************
//	Charging
//*******************************************************************************
State Charging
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Charging:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Charging', 'Moving');
			return;
		}
		else
		{
			Focus = Enemy.Location;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('Charging', 'AdjustFromWall');
			}
			else
			{
				bNoCharge = TRUE;
				GotoState('Attack','Begin');
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		if ( bScatterCreature )
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Attack';
			Nextlabel = 'Begin';
		}
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}


	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
//		BroadCastMessage("CAI - Charging, Tick() distToStart = "$VSize(StartingLocation - Location));
		if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
		{
			GotoState('Attack','TerritorialWait');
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
			bNoCharge = TRUE;
			if ( bIsAttacking )
				GotoState('Attack','Begin');
			else
				GotoState('Acquisition','Begin');
			return;
		}

		DistToEnemy = VSize(Enemy.Location - Location);
		if ( DistToEnemy < MeleeRange + CollisionRadius )
		{
			NextState = 'Attack';
			NextLabel = 'WhatToDo';
			GotoState('Melee','Begin');
			return;
		}

		if ( (DistToEnemy < (LungeRange+CollisionRadius)) && bHasLunge )
		{
			GotoState('Lunge','Begin');
			return;
		}

		GotoState('Charging','Moving');
	}

Begin:
	dlog("CAI : Charging, Begin   :"$self);

	// initial check, validity
	if ( bTerritorial && (VSize(StartingLocation - Location) > TerritoryRadius) && (VSize(StartingLocation-Enemy.Location) > TerritoryRadius) )
	{
		GotoState('Attack','TerritorialWait');
	}

	bNoCharge = FALSE;

	TurnToward(Enemy);

	SetTimer(0.2, TRUE);

	PlayCharging();

Moving:
	dlog("CAI : Charging, Moving   :"$Self);

	LoopCharging();
	MoveToward(Enemy);

	Goto('Moving');

AdjustFromWall:
	dlog("CAI : Charging, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('Moving');
}


//*******************************************************************************
//	Lunge
//*******************************************************************************
State Lunge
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
	//	Lunge:ZoneChange
	//-----------------------------------------------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	{
		if ( NewZone.bWaterZone )
			GotoState('Swimming','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Lunge:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "CAI : TakeHit, I (" $self $") Took Damage ");
		if ( InstigatedBy == Enemy && Physics == PHYS_Falling )
		{
			NextState = 'Lunge';
			NextLabel = 'Landed';
		}
		else
		{
			NextState = 'Attack';
			NextLabel = 'Begin';
		}
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Lunge:ApplyJump
	//-----------------------------------------------------------------------------
	function ApplyJump()
	{
		
	}

	//-----------------------------------------------------------------------------
	//	Lunge:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Lunge:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		// do nothing here, purposely going into falling state
	}

	//-----------------------------------------------------------------------------
	//	Lunge:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Lunge','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Lunge:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )	
	{
		local vector MomentumTransfer;

		MomentumTransfer = Vector(Self.Rotation) * LungeMomentum;
		
		if ( Other == Enemy && (Physics == PHYS_Falling || AnimSequence == 'Pounce') )
		{
			Other.TakeDamage(LungeDamage, Self, Location+(Vector(Rotation)*CollisionRadius), MomentumTransfer, 'Pounce');
			slog("CAI : Lunge, Bump() - Bumped into Enemy while in air");
			GotoState('Lunge','Landed');
		}

		if ( (Other == Enemy) && (Physics != PHYS_Falling) )
		{
			slog("CAI : Lunge, Bump() - Bumped into Enemy - Going to melee");
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('Melee','Begin');
		}

	}

	//-----------------------------------------------------------------------------
	//	Lunge:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DelatTime )
	{
		local vector temp;

		if ( Physics != PHYS_Falling )
		{
			temp = Vector(Rotation)*(0.10*VSize(Velocity));
			temp.Z = 0;
			Velocity += temp;
		}

		if ( LungeTimer + 1.5 < Level.TimeSeconds )
		{
			dlog("Times up - Going to charging");
			GotoState('Charging','Begin');
		}
	}

Begin:
	dlog("CAI : Lunge, Begin   :"$Self);
	
	LungeTimer = Level.TimeSeconds;

	Goto('Jumped');

Jumped:
	dlog("CAI : Lunge, Jumped   :"$self);

	if ( VSize( Velocity ) < (0.35*SetGroundSpeed))
		Velocity = Vector(Rotation)*(0.35*SetGroundSpeed);
	Velocity.Z += LungeZ;

	PlayLunge();
	FinishAnim();

InAir:
	dlog("CAI : Lunge, InAir   :"$Self);

	PlayInAir();
	WaitForLanding();

	Goto('Landed');

Landed:
	dlog("CAI : Lunge, Landed   :"$self);

	PlayLanding();

	if ( CheckMeleeRange(0) )
	{
		NextState = 'Attack';
		NextLabel = 'WhatToDo';
		GotoState('Melee','Begin');
	}

	if ( ActorReachable( Enemy ) )
	{
		PlayRunning();
		Goto('CircleBack');
	}
	else
		GotoState('Attack','Begin');

CircleBack:
	dlog("CAI : Lunge, Circleback  :"$Self);
 
	MoveToward(Enemy, RunningSpeed*SetGroundSpeed);
}


//*******************************************************************************
//	GoHome
//*******************************************************************************
State GoHome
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
	//	GoHome:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	GoHome:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	GoHome:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		ScanForObjects();
		if ( DetermineEnemy() || CheckAwarenessRadius() )
		{
			DetermineEnemy();
			if ( NextState == 'Acquisition' )
				GotoState(NextState,NextLabel);
		}
	}

	//-----------------------------------------------------------------------------
	//	GoHome:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI : GoHome, I (" $self $") Took Damage ");
		NextState = 'Attack';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	GoHome:CheckForNavPointsNearStartLocation
	//-----------------------------------------------------------------------------
	function NavigationPoint CheckForNavPointsNearStartLocation()
	{
		Local NavigationPoint	NavP, BestChoice;
		Local Float				BestDistance, Distance;

		BestDistance = 10000;
		Distance = 0;
		NavP = None;
		BestChoice = None;

//		ForEach RadiusActors(class'NavigationPoint',NavP, 1000, StartingLocation)
		foreach RadiusPathNodes( class'NavigationPoint', NavP, 1000, StartingLocation )
		{
			Distance = VSize ( StartingLocation - NavP.Location );
			if ( Distance < BestDistance )
			{
				BestDistance = Distance;
				BestChoice = NavP;
				//log("CAI : GoHome, CheckForNavPointsNearStartLocation() - New BestChoice ="$NavP$"  for-"$self);
			}
		}

		if ( BestChoice == None )
		{
			//log("CAI : GoHome, CheckForNavPointsNearStartLocation(), no points near start location - Self="$Self);
			Return(None);
		}
		
		//log("CAI : GoHome, CheckForNavPointsNearStartLocation(), found a point to go to");
		return( BestChoice );
	}

Begin:
	dlog("CAI : GoHome, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	
	PlayScowl();
	FinishAnim();

	Goto('CheckForPointsToGoTo');

CheckForPointsToGoTo: 
	dlog("CAI : GoHome, CheckForPointsToGoTo,  :"$Self);

	if ( PointReachable(StartingLocation) )
		Goto('GoStraightHome');

	OrderObject = CheckForNavPointsNearStartLocation();
	if ( OrderObject == None )
	{
		slog("CAI : GoHome, CheckForPointsToGoTo, No points near starting location, going to waiting, "$self);
		GotoState('Waiting','Begin');
	}
	else
		Goto('GetOnToNetwork');

GetOnToNetwork:
	dlog("CAI : GoHome, GetOnToNetwork  :"$Self);
		
	MoveTarget = FindPathToward(OrderObject);
	if ( MoveTarget == None )
		GotoState('Waiting','Begin');
	else
		Goto('Moving');
  
Moving:
	dlog("CAI : GoHome, Moving  :"$Self);

	PlayWalking();
	MoveToward(MoveTarget);	

	Goto('GoingHome');

GoingHome:
	dlog("CAI : GoHome, GoingHome : MoveTarget="$MoveTarget$"  OrderObject="$OrderObject);

	if ( MoveTarget == OrderObject )
		Goto('GotToHomeTarget');
	else
	{
		Goto('GetOnToNetwork');
	}

GoStraightHome:
	dlog("CAI : GoHome, GoStraightHome   :"$Self); 

	PlayWalking();
	MoveTo(StartingLocation, GroundSpeed*WalkingSpeed);

	Goto('GotToHomeTarget');

GotToHomeTarget:
	dlog("CAI : GoHome, GotToHomeTarget   :"$Self);

	if ( PointReachable(StartingLocation) )
	{
		MoveTo(StartingLocation);
	}
	//log("CAI : GoHome, GotToHomeTarget, reached home area -"$self);
	ChooseNextState();
}


//*******************************************************************************
//	Swimming
//*******************************************************************************
State Swimming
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Swimming:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//log( "CAI : GoHome, I (" $self $") Took Damage ");
		NextState = 'Swimming';
		NextLabel = 'Begin';
		CreatureTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Swimming:ZoneChange
	//-----------------------------------------------------------------------------
	function ZoneChange( ZoneInfo NewZone )
	{
		if ( !NewZone.bWaterZone )
		{
			SetPhysics(PHYS_Walking);
//			Acceleration = Vect(0,0,0);
//			ChooseNextState();
			GotoState('Swimming','GetOnLand');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Swimming:FindExitPoint
	//-----------------------------------------------------------------------------
	function bool FindExitPoint()
	{
		local NavigationPoint NavP;

//		foreach allactors( class'NavigationPoint', NavP )
		foreach AllPathNodes( class'NavigationPoint', NavP )
		{
			if ( NavP.bWaterExitPoint )
			{
				Orderobject = NavP;
				Destination = NavP.Location;
				return(TRUE);
			}
		}
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Swimming:FindLandPoint
	//-----------------------------------------------------------------------------
	function bool FindLandPoint()
	{
		local NavigationPoint	NavP, BestChoice;
		local float				Distance, BestDistance;

		BestDistance = 10000;
		Distance = 0;
		BestChoice = None;
		NavP = None;

		// find the closest node which is out of the water
//		foreach RadiusActors( class'NavigationPoint', NavP, SightRadius)
		foreach RadiusPathNodes( class'NavigationPoint', NavP, SightRadius, Self.Location )
		{
			if ( !NavP.Region.Zone.bWaterZone )
			{
				distance = VSize(NavP.Location - Self.Location);
				if ( Distance < BestDistance )
				{
					BestChoice = NavP;
					BestDistance = Distance;
				}
			}
		}
		if ( BestChoice == None )
			return(FALSE);
		else
		{
			OrderObject = BestChoice;
			Destination = BestChoice.Location;
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	//	Swimming:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		SetPhysics(PHYS_Walking);
		Acceleration = Vect(0,0,0);
	}

	//-----------------------------------------------------------------------------
	//	Swimming:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		SetPhysics(PHYS_Swimming);
	}


Begin:
	dLog("CAI : Swimming, Begin :"$Self);

	SetPhysics(PHYS_Swimming);

	if ( bNoWater )
	{
		if ( FindExitPoint() )
			Goto('GetOutOfWater');
		else
		{
//			GotoState('Waiting','Begin');
			TakeDamage( 150, self, Self.Location, Vect(0,0,0), 'Drowned' );
		}
	}

GetOutOfWater:
	dLog("CAI : Swimming, GetOutOfWater :"$Self);

	MoveTarget = FindPathToward(Orderobject);
	slog("CAI : Swimming, GetOutOfWater ...MoveTarget="$MoveTarget$"  OrderObject="$OrderObject);
	if ( MoveTarget == None )
	{
		dlog("CAI : Unable To Get Out of Water");
		GotoState('Waiting');
	}
	else
		Goto('Moving');

Moving:
	dLog("CAI : Swimming, Moving :"$Self);

	PlaySwimming();
	MoveToward(MoveTarget);

	Acceleration = Vect(0,0,0);
	if ( MoveTarget == OrderObject && !Self.Region.Zone.bWaterZone )
	{
		slog("CAI : Swimming, Moving, MoveTarget == OrderObject, && !in water  -"$self);
		Goto('GetOnLand');
	}
	else if ( MoveTarget == OrderObject )
	{
		slog("CAI : Swimming, Moving, MoveTarget == OrderObject  -"$self);
		Goto('GetOnLand');
	}
	else
	{
		slog("CAI : Swimming, Moving,  -"$self);
		Goto('GetOutOfWater');
	}

GetOnLand:
	dlog("CAI : Swimming, GetOnLand,  -"$self);

	if ( FindLandPoint() )
		Goto('LandMoving');
	else
		GotoState('PlayerInWater','Begin');

LandMoving:
	dlog("CAI : Swimming, LandMoving,  -"$self);

	MoveTarget = FindPathToward(OrderObject);
	if ( MoveTarget == None )
	{
		slog("CAI : Unable To Get to Land");
		GotoState('Waiting');
	}
	else
		Goto('MoveOutOfWater');

MoveOutOfWater:
	dlog("CAI : Swimming, MoveOutOfWater,  -"$self);

	if ( Physics != PHYS_Walking )
		SetPhysics(PHYS_Walking);

	PlayWalking();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
		GotoState('Waiting');
	else
		Goto('LandMoving');


}


//=====================================================================================================
//
//										Default
//										Values
//
//=====================================================================================================
