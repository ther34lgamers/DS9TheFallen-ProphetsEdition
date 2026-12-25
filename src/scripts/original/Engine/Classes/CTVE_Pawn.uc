//=============================================================================
// CTVE_Pawn
// Collective additions to Pawn class
//=============================================================================
class CTVE_Pawn extends Pawn
	abstract
	native;

// Variables to smooth pawns stepping up / down steps
var vector OriginalPrePivot;	// Original Pre Pivot set by player script
var vector PivotOffset;			// PrePivot Offset that smooth adjusts with time. Smooths player adjusting.

// DEFUNCT
var						float				RecoveryTime;			// the amount of time it takes the object to recover from being hit
var						bool				bNeverJump;				// should be set to true if the pawn is to never jump

// STARTUP Variables
var(AI_StartUp)			bool				bTransportsIn;			// whether or not the object teleports in
var						bool				bTransported;			// whether or not this object teleported
var(AI_StartUp)			bool				bIdleTillPlayer;		// indicate, if this pawn should stay in stasis till triggered or player activated
var(AI_StartUp)			bool				bInterrogates;			// whether or not the pawn can interrogate, before taking action
var						bool				bInited;				// whether or not the object has been initialized
var(AI_StartUp)			Pawn				Hated;					// What type of pawn does this one hate
var(AI_StartUp)			Name				HatedTag;				// A tag of a specific enemy to attack
var(AI_StartUp)			bool				bFriend;				// is pawn a friend of the player
var(AI_StartUp)			Name				DropWhenKilledEvent;	// event to transfer to item when it is spawned
var(AI_Orders)			bool				bLeadPlayer;			// indicates that when the pawn encounters the player, it will lead it somewhere
var(AI_Orders)			bool				bFollowPlayer;			// indicates that the pawn will follow the player around

// AWARENESS Variables
var(AI_Awareness)		float				AwarenessRadius;		// size of area to maintain as pawns instant detection area
var(AI_Awareness)		float				Fov;					// objects field of view
var						float				ScanTime;
var						float				ScanRate;				// frequency the object refreshes his/her actor list
var						bool				bEnemyFound;			

// COMBAT Variables
var(AI_Combat)			float				Aggressiveness; 		// 0.0 ... 0.99 range-> 0<= x < 1.0
var(AI_Combat)			float				Courage;				// the amount of courage an object has, 0<=x<1, 0 = coward, .9 = braveheart
var(AI_Combat)			bool				bCanAttackPlayer;		// determines if the pawn can attack the player
var(AI_Combat)			bool				bCanAttackPawns;		// determines if the pawn can attack other pawns
var(AI_Combat)			bool				bCanAttackCreatures;	// determines if the pawn can attack creatures
var(AI_Combat)			bool				bCanAttackOwnKind;		// determines if the pawn can attack it's own kind

// RANGEDCOMBAT Variables
var(AI_RangedCombat)	float				ProjectileSpeed;		// how fast does the projectile travel?
var(AI_RangedCombat)	float				ProjectileAccuracy;		// modifier to the attack vector, range-> 0<= x < 1.0, low value would indicate that the pawn is a really bad shot
var(AI_RangedCombat)	float				MaxRangedAttackDistance;// maximum distance for a ranged attack
var(AI_RangedCombat)	bool				bLeadTarget;			// lead the target with projectile attack

// Helper/Debug Variables
var						actor				OrderObject;			// object referred to by orders (if applicable)
var						actor				dupMoveTarget;			// temp variable storage, cause StrafeTo fucking sucks! it nulls out MoveTarget
var						Pawn				ptrPlayer;				// pointer to the player
var						bool				bDebug;					// if log statements should print
var						bool				bELog;					// if log statements should print
var						bool				bSLog;					// if log statements should print
var						bool				bDLog;					// if log statements should print
var						bool				bBeenAttacked;			// whether or not the object has been attacked
var						bool				bIsAttacking;			// whether or not the object is attacking
var						bool				bTargeted;				// If a projectile( or other weapon ) is coming to the pawn, and pawn needs to move
var						float				SetGroundSpeed;			// desired, set ground speed
var						float				LastCheckFireTime;		// used by CanFireAtEnemy() to stop unnessecary calls
var						float				ValEnemyListTime;
var						float				AwarenessRadiusTime;	// last time( in seconds ) radius was checked
var						float				AwarenessCheckTime;
var						float				StartFallTime;			// Time when pawn transitioned into PHYS_Falling
var						rotator				StartingRotation;		// rotation the pawn started at
var						vector				StartingLocation;		// location the pawn started at
var						vector				FireVector;				// vector pawn is firing along
var						Name				RaceType;				// What race this creature is
var						Name				FallState;				// state to return to after falling
var						Name				FallLabel;				// label to return to after falling
var						Projectile			MeleeProjectile;		// Melee Projectile
var						Projectile			MeleeProjectile2;		// Melee Projectile( second )
var						bool				bWasDisintigrated;		// was this pawn killed by disintigration					
var						bool				bIsFollowing;			// indicates that the pawn is following
var						bool				bIsLeading;				// indicates that the pawn is leading

// used by the HandleMomentumChange() Code
var						bool				bBigHit;				// designates pawn was knocked on ass from impact
var						bool				bSmallHit;				// designates pawn was hit, and should play take hit single frame anim
var						float				BigHitMomentumModifier;	// When Pawn is knocked off feet, how much momentum to apply
var						float				HitMomentumModifier;	// When Pawn is Hit( but not off feet), how much momentum to apply
var						float				LastMomentumChange;		// indicates the last time a momentum change from a shot occurred


// STIM Variables
var						float				StimLevel;				// indicates what level of stimulas the pawn is at
var						enum				EStimulusType
{
	STIM_Fear,												// pawn encountered a fear point
	STIM_Grenade,											// pawn encountered a grenade
	STIM_Explosion,											// pawn encountered an explosion
	STIM_Projectile,										// pawn encountered a Projectile
	STIM_Sound,												// pawn encountered a Sound
	STIM_Player,											// pawn encountered the player
	STIM_TakenHit,											// pawn was hit by a projectile
	STIM_Hated,												// pawn encountered an enemy pawn
	STIM_Threat,											// pawn encountered a threat
	STIM_Wounded,											// pawn encountered a wounded comrade
	STIM_HitEnemy,											// pawn was able to successfully hit it's target
	STIM_Missed,											// pawn missed it's target
	STIM_Combat												// pawn encountered combat taking place			
}	StimType;


var				enum				EFireLocation
{
	FIRE_Crouch,
	FIRE_Waist,
	FIRE_Shoulder
}FireLocation;


// these are my "pseudo" #defines							// list of valid attack types
const			ATTACK_Ranged		= 0;					// covers all ranged attacks, ie-> shoulder, crouch, etc..
const			ATTACK_Shoulder		= 1;
const			ATTACK_Crouch		= 2;
const			ATTACK_Mid			= 3;
const			ATTACK_Melee		= 4;
const			ATTACK_CoverFire	= 5;
const			ATTACK_Charge		= 6;
const			ATTACK_Grenade		= 7;
const			ATTACK_Roll			= 8;
const			ATTACK_Strafe		= 9;
const			ATTACK_SideStep		= 10;
const			ATTACK_NumOfAttacks	= 11;

const			MOVE_TacticalAdvance= 0;					// list of valid movements, during combat
const			MOVE_TacticalRetreat= 1;
const			MOVE_RunAway		= 2;
const			MOVE_SideStep		= 3;
const			MOVE_Strafe			= 4;
const			MOVE_Roll			= 5;
const			MOVE_TacticalMove	= 6;
const			MOVE_NumOfMoves		= 7;

var				int					ValidAttacks[12];		// indicates which type of attack is valid
var				int					ValidMoves[8];			// indicates which are valid movements in combat

// these are helper variables used by the dialog engine to analyze pawns
var				int					DLG_OldHealth;		// last health of this pawn
var				pawn				DLG_OldEnemy;		// last enemy of this pawn
var				float				DLG_LastAttemptedSpeakTime;	// last time we attempted to speak but may have failed
var				float				DLG_LastSpeakTime;	// last time we spoke
var				name				DLG_OldState;		// last state this pawn was in			
var				string				DLG_Command;		// special type call
var				string				DLG_OldCommand;		// old special type call
var				int					DLG_Flags;			// Flags to indicate whether certain lines have failed, etc.
var				int					DLG_LastSpokenTTP;	// The last TTP line this pawn said
var				int					DLG_LastSpokenLine;	// The last line this pawn said

var				NavigationPoint		LastNavPointChecked;// used by the FindReachableNodeNearActor() to time slice
var				NavigationPoint		TargetNavPoint;		// Nav point that is the result of FindReachableNodeNearActor()
var				int					NavCheckCount;		// total iterations through nav check code
var				int					MaxNavChecks;		// maximum nodes to consider

//**********************************************************
//
//	Dialog Code Function
//
//**********************************************************
function DLG_Event( String Type )
{
	DLG_Command = Type;
}


//**********************************************************
//
//	SETUP CODE
//
//**********************************************************
function PLog( coerce string S, optional name Tag )
{
	if ( bDebug )
		log( S, Tag );
}

function ELog( coerce string S, optional name Tag )
{
	if ( bELog )
		log("ERROR : "$S, Tag );
}

function SLog( coerce string S, optional name Tag )
{
	if ( bSLog )
		log("STATUS : "$S, Tag );
}

function DLog( coerce string S, optional name Tag )
{
	if ( bDLog )
		log("DECISION : "$S, Tag );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PreBeginPlay
//	Purpose:		To set up starting conditions for an AI Character prior to play
//	Parameters:		none
//	Return Val:		none
//	Date:			9/6/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PreBeginPlay()
{
	Super.PreBeginPlay();

	// get the pawns starting locations
	StartingLocation = Self.Location;
	StartingRotation = Self.Rotation;
	SetGroundSpeed = GroundSpeed;
	VarGroundSpeed();

	// get the cos of the pawns fov
	// do this at load, no reason to do it during game play
	cosFOV = Cos(0.5*(FOV*PI/180));
	runningCosFOV = Cos(0.25*(FOV*PI/180)); //stop them from taking crazy shots while running

	// Store the original pre-pivot (used to smooth up stairs when in 3rd person) - GP
	OriginalPrePivot = PrePivot;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PostBeginPlay
//	Purpose:		To set up post starting conditions for a pawn after play has begun
//	Parameters:		none
//	Return Val:		none
//	Date:			12/27/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function PostBeginPlay()
{
	local int x;

	Super.PostBeginPlay();

    if(Health > Self.Default.Health)
    {
        elog("CTVE_Pawn with too much Health!  Health for "$Self$" was: "$Health$" has now been capped at "$Self.Default.Health);
        Health = Self.Default.Health;
    }

	//clear the validity flags
	for ( x = 0; x < MOVE_NumOfMoves; x++ )
		ValidMoves[x] = 1;

	for ( x = 0; x < ATTACK_NumOfAttacks; x++ )
		ValidAttacks[x] = 1;

	ptrPlayer = GetPlayer();

	if ( ptrPlayer == None )
		plog("AI : Player Not Found  ----------------");

	if ( bTransportsIn )
		bHidden = TRUE;
	else
		bHidden = FALSE;

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		VarGroundSpeed
//	Purpose:		To slightly alter each pawns movement speed
//	Parameters:		none
//	Return Val:		none
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function VarGroundSpeed()
{
	local float tempGSadjustment;

	TempGSadjustment = (FRand() * 0.1) * SetGroundSpeed;
	if ( FRand() < 0.5 )
		SetGroundSpeed -= TempGSadjustment;
	else
		SetGroundSpeed += TempGSadjustment;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		GetPlayer
//	Purpose:		To get a "pointer" to the player
//	Parameters:		none
//	Return Val:		Pawn,  a "Pointer" to the player
//	Date:			7/18/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function Pawn GetPlayer()
{
	local PlayerPawn A;

	if ( Level != None && Level.Player != None )
		return Level.Player;

//	ForEach AllActors( class'PlayerPawn', A )
	foreach AllPawns( class'PlayerPawn', A )
		return(A);

	return(None);
}

//**********************************************************
//
//	STIM LEVEL CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		AddStimulus
//	Purpose:		To raise the pawns stimulus level
//	Parameters:		StimType ... the type of stimulus
//	Return Val:		none
//	Date:			12/20/99
//	Version:		1.0
//	Note:			this function ups the stimlevel of a pawn based upon the type of
//					stimulus, the stimulas ranges between 1 and -1
//					pawn is aggressive at 1
//					pawn is fearful at -1
////////////////////////////////////////////////////////////////////////////////////
function AddStimulus( EStimulusType Stim )
{
	switch( Stim )
	{
		Case STIM_Fear:
			StimLevel -= 0.5;
			break;
		Case STIM_Grenade:
			StimLevel -= 0.05;
			break;
		Case STIM_Explosion:
			StimLevel += 0.1;
			break;
		Case STIM_Projectile:
			StimLevel += 0.1;
			break;
		Case STIM_Sound:
			StimLevel += 0.05;
			break;
		Case STIM_Player:
			StimLevel += 0.5;
			break;
		Case STIM_Hated:
			StimLevel += 0.5;
			break;
		Case STIM_TakenHit:
			StimLevel -= 0.05;
			break;
		Case STIM_Threat:
			StimLevel += 0.2;
			break;
		Case STIM_Combat:
			StimLevel += 0.5;
			break;
		Case STIM_Wounded:
			StimLevel += 0.3;
			break;
		Case STIM_HitEnemy:
			StimLevel += 0.2;
			break;
		Case STIM_Missed:
			StimLevel -= 0.0025;
			break;
	}

	if ( StimLevel > 1.0 )
		StimLevel = 1.0;
	else if ( StimLevel < -1.0 )
		StimLevel = -1.0;
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ReduceStimulus
//	Purpose:		Lowers the pawns StimLevel over time and lack of stimulus
//	Parameters:		none
//	Return Val:		none
//	Date:			12/20/99
//	Version:		1.0
//	Note:			only reduces stim level to 0, when pawn is in a neutral state
//					based upon the pawns aggressiveness and courage
////////////////////////////////////////////////////////////////////////////////////
function ReduceStimulus()
{
	local float ReductionRate;

	// make sure not to "over-adjust"
	if ( (StimLevel <= 0.01) && (StimLevel >= -0.01) )
		return;

	ReductionRate = (Self.AggressiveNess + Self.Courage)/2000;
	
	if ( StimLevel < 0 )
		StimLevel += ReductionRate;
	else
		StimLevel -= ReductionRate;
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		IncreaseStimulus
//	Purpose:		increases the pawns stimulus over time
//	Parameters:		none
//	Return Val:		none
//	Date:			1/2/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function IncreaseStimulus()
{
	local float IncreaseRate;

	IncreaseRate = (Self.AggressiveNess + Self.Courage)/2000;
	
	StimLevel += IncreaseRate;

	if ( StimLevel > 1.0 )
		StimLevel = 1.0;
}


//**********************************************************
//
//	ENEMY LIST UTILITY CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		RemvoeEnemyFromList
//	Purpose:		Removes an enemy from the enemy list
//	Parameters:		none
//	Return Val:		none
//	Date:			12/27/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function RemoveEnemyFromList( Actor Enemy )
{
	local int x;

	if ( Enemy == None )
		return;

	for ( x = 0; x < 10; x++ )
	{
		if ( Enemy == EnemyList[x].Item )
		{
			EnemyList[x].Item = None;
			EnemyList[x].TimeStamp = 0;
			EnemyList[x].bAttackedMe = 0;
		}
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PrioritizeEnemyList
//	Purpose:		To Prioritize the list of enemies
//	Parameters:		none
//	Return Val:		none
//	Date:			7/27/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PrioritizeEnemyList()
{
	//<NOTE> Priorities range from 0..10
	// straight player = 8
	// player hits me. priority++ <= 10
	// other pawns, 5
	// other pawns hit me, priority++ <= 8
	// other pawns, same race, priority = 3
	// other pawns, same race, hit me, priority++ <=5

	local int x;

	for ( x = 0; x < 10; x++ )
	{
		if ( EnemyList[x].Item != None )
		{
			if ( EnemyList[x].Item.IsA('PlayerPawn') )
			{
				if ( EnemyList[x].numTimesHitMe > 1 )
					EnemyList[x].Priority = 10;
				else if ( EnemyList[x].numTimesHitMe == 1 )
					EnemyList[x].Priority = 9;
				else
					EnemyList[x].Priority = 8;
			}
			else if ( EnemyList[x].Item.class == self.class )
			{
				if ( EnemyList[x].numTimesHitMe > 1 )
					EnemyList[x].Priority = 5;
				else if ( EnemyList[x].numTimesHitMe == 1 )
					EnemyList[x].Priority = 4;
				else
					EnemyList[x].Priority = 3;
			}
			else
			{
				if ( EnemyList[x].numTimesHitMe > 2 )
					EnemyList[x].Priority = 8;
				else if ( EnemyList[x].numTimesHitMe == 2 )
					EnemyList[x].Priority = 7;
				else if ( EnemyList[x].numTimesHitMe == 1 )
					EnemyList[x].Priority = 6;
				else
					EnemyList[x].Priority = 5;
			}
		}
	}
}	

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ValidateEnemyList
//	Purpose:		To clean up the Enemy List, to remove obsolete entries
//	Parameters:		none
//	Return Val:		none
//	Date:			8/09/99
//	Version:		1.0
//	Note:			function only refreshes the list after at least 2 second of real time has passed
////////////////////////////////////////////////////////////////////////////////////
function ValidateEnemyList()
{
	local int	x;
	local bool	bClearEntry;

	// only allow this to happen after 2 seconds of time have passed
	if ( ValEnemyListTime + 2.0 + Frand() < Level.TimeSeconds )
	{
		ValEnemyListTime = Level.TimeSeconds;

		for ( x = 0; x < 10; x++ )
		{
			if ( EnemyList[x].Item != None )
			{
				bClearEntry = FALSE;

				// remove "dead" actors from the list
				if ( EnemyList[x].Item.IsA('Pawn') && Pawn(EnemyList[x].Item).Health <= 0 )
				{
					bClearEntry = TRUE;
				}
			
				// remove actors that are too far away
				if ( VSize(EnemyList[x].Item.Location - Location) > 1000 )
				{
					bClearEntry = TRUE;
				}

				if ( bClearEntry )
				{
					EnemyList[x].Item = None;
					EnemyList[x].bHated = 0;
					EnemyList[x].bAttackedMe = 0;
					EnemyList[x].numTimesHitMe = 0;
					EnemyList[x].Priority = 0;
					EnemyList[x].TimeStamp = 0;
				}
			}
		}
	}
}


//**********************************************************
//
//	ACTOR LIST UTILITY CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		AddToActorList
//	Purpose:		To add an actor to the actor list
//	Parameters:		Actor,  the actor to be added
//	Return Val:		none
//	Date:			7/30/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function AddToActorList( Actor NewActor )
{
	local int x, slot;
	local bool bFoundSlot;
	local int lowestPriority;

	lowestPriority = 10;
	bFoundSlot = FALSE;

	For( x = 0; x < 10; x++ )
	{
		if ( ActorList[x].Item == NewActor )	// enemy is already in list
			return;

		if ( ActorList[x].Item == None )
		{
			ActorList[x].Item = NewActor;
			ActorList[x].bAttackedMe++;
			ActorList[x].TimeStamp = Level.TimeSeconds;
			bfoundSlot = TRUE;
			break;
		}
	}

	if ( !bFoundSlot )
	{
		ActorList[slot].Item = NewActor;
		ActorList[slot].bAttackedMe++;
		ActorList[slot].TimeStamp = Level.TimeSeconds;
	}
}

function AddToActorList2( Actor NewActor, optional bool bAttacked )
{
	local int x, slot;
	local bool bFoundSlot;
	local int lowestPriority;

	lowestPriority = 10;
	bFoundSlot = FALSE;

	if ( bAttacked != FALSE || bAttacked != TRUE )
	{
		bAttacked = FALSE;
	}

	For( x = 0; x < 10; x++ )
	{
		if ( ActorList[x].Item == NewActor )	// enemy is already in list
			return;

		if ( ActorList[x].Item == None )
		{
			ActorList[x].Item = NewActor;
			ActorList[x].bAttackedMe = 0;
			if ( bAttacked )
				ActorList[x].bAttackedMe++;
			ActorList[x].TimeStamp = Level.TimeSeconds;
			bfoundSlot = TRUE;
			break;
		}
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsActorInActorList
//	Purpose:		Determines if an actor is in the ActorList
//	Parameters:		Actor,		- The object to compare against
//	Return Val:		bool,		- T/F if actor is in list
//	Date:			12/28/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsActorInActorList( Actor A )
{
	local int x;

	for ( x = 0; x<10; x++ )
	{
		if ( ActorList[x].Item == A )
			return(TRUE);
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
	local vector OutVect;

//	slog("AI : IsActorAnEnemy()  PotentialEnemy = "$PotentialEnemy$"   :"$Self);

	if ( Self.IsInState('Frozen') )
		return(FALSE);
	
	if ( PotentialEnemy == None || PotentialEnemy == Self || (PotentialEnemy.IsA('Pawn') && Pawn(PotentialEnemy).Health<=0) )
		return(FALSE);

	if ( PotentialEnemy.IsA('DS9_WoundedEnsign') || PotentialEnemy.IsA('DS9_InjuredBajoran') )
		return(FALSE);

	if ( PotentialEnemy.IsA('PlayerPawn') )
	{
		if ( bCanAttackPlayer && !bInterrogates )
		{
			slog("AI : IsActorAnEnemy() - player & bCanAttackPlayer = "$bCanAttackPlayer);
			return(TRUE);
		}
		else if ( bCanAttackPlayer && bInterrogates )
		{
			if ( ( (CheckFOV(self.Location, self.Rotation, PotentialEnemy, SightRadius, cosFOV, outVect) > 0.0) && (PlayerPawn(PotentialEnemy).Weapon != None) ) || (Level.Player.IsConspicuous > 0.1) )
			{
				slog("AI : IsActorAnEnemy() - player, interrogates, and has Gun or is Running   :"$Self);
				return(TRUE);
			}
		}
		else if ( bCanAttackPlayer && ( bFollowPlayer || bLeadPlayer ) && (!bIsFollowing && !bIsLeading) )
		{
			slog("AI : IsActorAnEnemy() - player, Follows or Leads   :"$Self);
			return(TRUE);
		}
		
		slog("AI : IsActorAnEnemy() - Passed all player checks   :"$Self);
		return(FALSE);
	}
	
	if ( PotentialEnemy.IsA('Pawn') )
	{
		if ( PotentialEnemy.Class == Hated )
		{
//			slog("AI : IsActorAnEnemy() - Hated = "$Hated);
			return(TRUE);
		}
		else if ( PotentialEnemy.Tag == Self.HatedTag )
		{
//			slog("AI : IsActorAnEnemy() - HatedTag matches objects tag ("$PotentialEnemy$")  :"$Self);
			return(TRUE);
		}
	}
	
	if ( PotentialEnemy.IsA('DS9_CreatureAI') && bCanAttackCreatures )
	{
		if ( bCanAttackCreatures )
		{
//			slog("AI : IsActorAnEnemy() - creature & bCanAttackCreatures = "$bCanAttackCreatures);
			return(TRUE);
		}
		else
		{
//			slog("AI : IsActorAnEnemy() - creature & !bCanAttackCreatures = "$bCanAttackCreatures);
			return(FALSE);
		}
	}
	
	if ( PotentialEnemy.IsA('CTV_AiPawn') )
	{
		if ( CTVE_Pawn(PotentialEnemy).RaceType != RaceType )
		{
//			slog("AI : IsActorAnEnemy() - RaceType != Self.RaceType  :"$Self );
			return(TRUE);
		}
		else if ( (CTVE_Pawn(PotentialEnemy).RaceType == Self.RaceType) && bCanAttackOwnKind )
		{
//			slog("AI : IsActorAnEnemy() - CTVE_Pawn & RaceType=RaceType & bCanAttackOwnKind = "$bCanAttackOwnKind);
			return(TRUE);
		}
		else if ( bCanAttackPawns && (CTVE_Pawn(PotentialEnemy).RaceType != Self.RaceType)  )
		{
//			slog("AI : IsActorAnEnemy() - CTVE_Pawn & RaceType!=RaceType & bCanAttackPawns = "$bCanAttackPawns);
			return(TRUE);
		}
	}

	return(FALSE);
}


//**********************************************************
//
//	MOVEMENT UTILITY CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineTurnDirection3
//	Purpose:		Determines the direction necessary for a turn, if one is necessary
//	Parameters:		Actor,		- The object to compare against
//	Return Val:		int,		Which direction to turn, 1=right, 2=left, 3=back, 0=none
//	Date:			10/5/99
//	Version:		4.0
//	NOTE:			indicates to strafe backwards as well
////////////////////////////////////////////////////////////////////////////////////
function int DetermineTurnDirection3( Actor Other )
{
	local vector right;
	local float result;
	local vector  OtherVector, DestVector;

	
	OtherVector = Normal(Other.Location - Location);
	DestVector = Normal(Destination - Self.Location);

	result = OtherVector dot DestVector;
	//define "dead zone" where no turn is necessary
	if ( result > 0.75 )
		return( 0 );

	//strafe backwards
	if ( result < -0.75 )
		return( 3 );

	right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
	result = Normal(right) dot DestVector;

	// make this the threshold for when turning animations need to get played
	if ( result > 0 )
	{
//		BroadCastmessage("Turn RIGHT");
		return( 1 );
	}
	else
	{
//		BroadCastMessage("Turn LEFT");
		return( 2 );
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineTurnDirection
//	Purpose:		Determines the direction necessary for a turn, if one is necessary
//	Parameters:		Actor,		- The object to compare against
//	Return Val:		int,		Which direction to turn, 1=right, 2=left, 0=none
//	Date:			10/5/99
//	Version:		4.0
////////////////////////////////////////////////////////////////////////////////////
function int DetermineTurnDirection2(Vector Other )
{
	local vector right;
	local float result;
	local vector  OtherVector;

	
	OtherVector = Normal(Other - Location);

	result = OtherVector dot Vector(Self.Rotation);
	//define "dead zone" where no turn is necessary
	if ( result > 0.85 )
		return( 0 );

	right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
	result = Normal(right) dot OtherVector;

	// make this the threshold for when turning animations need to get played
	if ( result > 0 )
	{
//		BroadCastmessage("Turn RIGHT");
		return( 1 );
	}
	else
	{
//		BroadCastMessage("Turn LEFT");
		return( 2 );
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineTurnDirection
//	Purpose:		Determines the direction necessary for a turn, if one is necessary
//	Parameters:		Actor,		- The object to compare against
//	Return Val:		int,		Which direction to turn, 1=right, 2=left, 0=none
//	Date:			10/5/99
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function int DetermineTurnDirection(Actor Other )
{
	local vector right;
	local float result;
	local vector  OtherVector;

	
	OtherVector = Normal(Other.Location - Location);

	result = OtherVector dot Vector(Self.Rotation);
	//define "dead zone" where no turn is necessary
	if ( result > 0.75 )
		return( 0 );

	right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
	result = Normal(right) dot OtherVector;

	// make this the threshold for when turning animations need to get played
	if ( result > 0 )
	{
//		BroadCastmessage("Turn RIGHT");
		return( 1 );
	}
	else
	{
//		BroadCastMessage("Turn LEFT");
		return( 2 );
	}
}


//**********************************************************
//
//	ENVIRONMENT UTILITY CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineDistanceToEnemy
//	Purpose:		Determines the distance to the enemy
//	Parameters:		none
//	Return Val:		float,	the distance to the enemy
//	Date:			12/27/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function float DetermineDistanceToEnemy()
{
	local vector	t1;
	local float		distance;
	
	t1 = Self.Location - Enemy.Location;
	distance = t1.x*t1.x + t1.y*t1.y + t1.z*t1.z;

	return( distance );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTraceEnemy
//	Purpose:		Determines if a trace can be made to the enemy
//	Parameters:		none
//	Return Val:		bool,	
//	Date:			10/5/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTraceEnemy()
{
	local actor		HitActor;
	local vector	Hitlocation, HitNormal;

	if ( Enemy == None || Enemy.Health < 0 )
		return(FALSE);

	HitActor = Trace(HitLocation, HitNormal, Enemy.Location, Self.Location );
	if ( HitActor == None || HitActor == Enemy )
	{
		LastSeenPos = Enemy.Location;
		return(TRUE);
	}
	else
		return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTracePlayer
//	Purpose:		Determines if a trace can be made to the player
//	Parameters:		none
//	Return Val:		bool,	
//	Date:			1/31/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTracePlayer()
{
	local actor			HitActor;
	local vector		Hitlocation, HitNormal;
	local PlayerPawn	pPawn;

	if ( ptrPlayer == None )
		ptrPlayer = GetPlayer();

	// if no player?  safety check
	if ( ptrPlayer == None )
		return(FALSE);

	HitActor = Trace(HitLocation, HitNormal, ptrPlayer.Location, Self.Location );
	if ( HitActor == None || HitActor == ptrPlayer )
		return(TRUE);
	else
		return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTraceObject
//	Purpose:		Determines if a trace can be made to an Object
//	Parameters:		actor,  object to trace to
//	Return Val:		bool,	
//	Date:			3/21/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTraceObject( actor ObjectToTrace )
{
	local actor			HitActor;
	local vector		HitLocation, HitNormal;

	if ( ObjectToTrace == None )
		return(FALSE);
		
	HitActor = Trace( HitLocation, HitNormal, ObjectToTrace.Location, Self.Location);
	if ( HitActor == None || HitActor == ObjectToTrace )
		return(TRUE);
	else
		return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckAwarenessRadius
//	Purpose:		To find out if objects are within the awareness radius of the creature
//	Parameters:		none
//	Return Val:		bool,		whether or not the player is within the awareness radius of the creature
//	Date:			12/9/99
//	Version:		1.0
//	Note:			Only Checks for the player
////////////////////////////////////////////////////////////////////////////////////
function bool CheckAwarenessRadius()
{
	local Pawn pPawn, Next;
	local bool bIsThereAnEnemy;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return(FALSE);

	bIsThereAnEnemy = FALSE;

	if ( AwarenessRadiusTime + AwarenessCheckTime + FRand() < Level.TimeSeconds )
	{
		AwarenessRadiusTime = Level.TimeSeconds;
		Next = Level.PawnList;
		
		While( Next!= None )
		{
//			slog("AI : CheckAwarenessRadius() - Distance To Object   :"$VSize(Next.Location - Self.Location)$"   :"$Self);
			if ( Next!=Self )
			if ( IsActorAnEnemy(Next) && (VSize(Next.Location - Self.Location) < AwarenessRadius) )
			if ( !Next.IsA('CTVE_PlayerPawn') || CTVE_PlayerPawn(Next).bSneak == 0 ) // Don't notice the player if he's sneaking about
			if ( CanSeeActor(Next) ) // Only add it if there's a line of sight to enemy
			{
				slog("AI : CheckAwarenessRadius() - Found Enemy ="$Next$"    :"$Self);
				bIsThereAnEnemy = TRUE;
				bEnemyFound = TRUE;
				if ( bIsFollowing || bIsLeading )
				{
					NextState = 'Acquisition';
					NextLabel = 'ReadyToAttack';
				}
				else
				{
					NextState = 'Acquisition';
					NextLabel = 'Begin';
				}
				AddToEnemyList(Next);
				Next.AddToEnemyList(Self);
			}
			Next = Next.NextPawn;
		}
	}
	
	if ( bIsThereAnEnemy )
		return(TRUE);
	else
		return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ScanForActors
//	Purpose:		To get a list of all pawns that are visible and in the area
//	Parameters:		optional float, sightradius, the radius of the search
//	Return Val:		none
//	Date:			7/24/99
//	Version:		1.0
//	Note:			function only refreshes the list after at least 1 second of real time has passed
////////////////////////////////////////////////////////////////////////////////////
function ScanForActors( optional float SightRadius )
{
	local pawn next;
	local int x;
	local vector outVect, HeadPos;
	local rotator LookAtDir,BoneRot;

	x = 0;
	if ( Health <= 0 && !IsInState('Dying') )
	{
		GotoState('Dying','Begin');
		return;
	}

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	if ( !(ScanActorsTime + 0.7 + FRand() < Level.TimeSeconds) )
		Return;
	else
		ScanActorsTime = Level.TimeSeconds;

	if ( SightRadius <= 0 )
		SightRadius = Self.SightRadius;

	Next = Level.PawnList;
	
	While( Next!= None )
	{
		if ( !Next.bHiddenFromAI )	// added this check, for when the player is in a "safe spot"
		{
			if ( Next.IsA('PlayerPawn') && VSize(Next.Location-Self.Location) < FMin(SightRadius,2048) )
			{
				if ( Next.Health > 0 )
				{
					if ( Self.C3DIsBoned() && C3DDoesBoneExist('Bip01_Head') )
					{
						C3DGetJointWorldPos( 'Bip01_Head', HeadPos, BoneRot );
						LookAtDir = Rotator(Normal(vect(0,0,-1) >> BoneRot));
					}
					else
						LookAtDir = Self.Rotation;

					if ( CheckFOV(self.Location, LookAtDir, Next, FMin(SightRadius,2048), cosFOV, outVect) > 0.0 )
					{
						if ( x <= 9  &&  Next!=Self )
						{
							ActorList[x].Item = Next;
							ActorList[x].bAttackedMe = 0;
							ActorList[x].TimeStamp = Level.TimeSeconds;
							x++;	
						}
					}
				}
			}
			else if ( VSize(Next.Location - Self.Location) < FMin(SightRadius,1024) )
			{
				if ( Next.Health > 0 )
				{
					if ( Self.C3DIsBoned() && C3DDoesBoneExist('Bip01_Head') )
					{
						C3DGetJointWorldPos( 'Bip01_Head', HeadPos, BoneRot );
						LookAtDir = Rotator(Normal(vect(0,0,-1) >> BoneRot));
					}
					else
						LookAtDir = Self.Rotation;

					if ( CheckFOV(self.Location, LookAtDir, Next, FMin(SightRadius,1024), cosFOV, outVect) > 0.0 )
					{
						if ( x <= 9  &&  Next!=Self )
						{
							ActorList[x].Item = Next;
							ActorList[x].bAttackedMe = 0;
							ActorList[x].TimeStamp = Level.TimeSeconds;
							x++;	
						}
					}
				}
			}
		}
		Next = Next.NextPawn;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		InFOV
//	Purpose:		To determine if an object is within the pawns field of view
//	Parameters:		Actor, the item that is to be checked on, whether or not in FOV
//					byte(bit flag), the conditions on the check,
//					  bits:	
//						1 - check middle of collision cylinder, head height
//						2 - check middle of collision cylinder, midsection height
//						3 - check middle of collision cylinder, feet height
//						4 - check extents of collision cylinder, head height( ie-> top right, top left )
//						5 - check extents of collision cylinder, midsection height( ie-> mid right, mid left )
//						6 - check extents of collision cylinder, feet height( ie-> bottom right, bottom left )
//					
//	Return Val:		bool, true if in FOV, false in not within FOV
//	Date:			7/20/99
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function bool InFOV( Pawn Other, Pawn Viewer, optional byte flag)
{
	local float result, distance;
	local vector t1, t2;
	local actor HitActor;
	local vector HitLocation, HitNormal;
	local vector right, left;
	local float tCosFov;
	local float totalrange, perip;

	if ( Other == None )
		return(FALSE);

	if ( flag > 32 || flag < 1 )
		flag = 0;	// default to let the function "think"

	// calculate the distance
	t1 = Other.Location - Viewer.Location;
	distance = t1.x*t1.x + t1.y*t1.y + t1.z*t1.z;

	if ( distance < (Viewer.SightRadius*Viewer.SightRadius) )
	{
		// pawn is within range
//		//plog("Pawn is within sight radius");

		HitActor = None;

		t1 = Vector(Viewer.Rotation);
		t2 = Normal(Other.Location - Viewer.Location);

		result = t1 dot t2;

		t1 = Viewer.Location;
		t1.Z += Viewer.BaseEyeHeight;

		if ( Viewer.IsInState('RunToObject') || Viewer.IsInState('RunToPoint'))
			tCosFov = RunningCosFOV;
		else
			tCosFov = cosFOV;		

		if ( result > tCosFOV )
		{
//			//plog("Within Field of view");

			t1 = Viewer.Location;
			t1.Z += 0.95 * Viewer.CollisionHeight;

			// it is in the range and in FOV, but is there geom in the way
			if ( (flag & 1) != 0 )
			{
				t2 = Other.Location;
				t2.Z += 0.95*Other.CollisionHeight;
				HitActor = Trace(HitLocation, HitNormal, t2, t1);
				if ( HitActor == Other )
					return(TRUE);
			}

			// user specified flags
			if ( ((flag & 2) != 0) || ((Other.CollisionHeight>20) && (flag==0)) )
			{
				t2 = Other.Location;
				HitActor = Trace(HitLocation, HitNormal, t2, t1);
				if ( HitActor == Other )
					return(TRUE);
			}

			if ( ((flag & 4) != 0) || ((Other.CollisionHeight>10) && (flag==0)) )
			{
				t2 = Other.Location;
				t2.Z -= 0.95*Other.CollisionHeight;
				HitActor = Trace(HitLocation, HitNormal, t2, t1);
				if ( HitActor == Other )
					return(TRUE);
			}

			//////////////////////////////////////////////////////////////////////////////////////////
			// the normal( middle of Collision Cylinder ) checks failed
			if ( flag < 8 && flag > 0 )
				return(FALSE);

			if ( (flag & 8) != 0 )
			{
				t2 = Other.Location - Viewer.Location; // the vector from viewer to other(viewee)
				t2.Z += 0.95 * Other.CollisionHeight;

				// create a T, where the cross of the T is the center of the viewee
				// the base of the T is the vector from the viewer to the viewee
				// and Top of the T stretches across the collision cylinder
				right = vect(0,0,1) cross t2;
				right = Normal(right);
				right *= Other.CollisionRadius;
				left = right * -1;

				HitActor = Trace(HitLocation, HitNormal, left+Other.Location, t1);
				if ( HitActor == Other )
				{
					return(TRUE);
				}

				HitActor = Trace(HitLocation, HitNormal, right+Other.Location, t1);
				if ( HitActor == Other )
				{
					return(TRUE);
				}
			}

			if ( ((flag & 16) != 0) || ((Other.CollisionHeight > 20) && (flag == 0)) )
			{
				t2 = Other.Location - Viewer.Location; // the vector from viewer to other(viewee)

				// create a T, where the cross of the T is the center of the viewee
				// the base of the T is the vector from the viewer to the viewee
				// and Top of the T stretches across the collision cylinder
				right = vect(0,0,1) cross t2;
				right = Normal(right);
				right *= Other.CollisionRadius;
				left = right * -1;

				HitActor = Trace(HitLocation, HitNormal, left+Other.Location, t1);
				if ( HitActor == Other )
				{
					return(TRUE);
				}

				HitActor = Trace(HitLocation, HitNormal, right+Other.Location, t1);
				if ( HitActor == Other )
				{
					return(TRUE);
				}
			}	
				
			if ( ((flag & 32) != 0) || ((Other.CollisionHeight>10) && (flag==0)) )
			{
				t2 = Other.Location - Viewer.Location; // the vector from viewer to other(viewee)
				t2.Z -= 0.95*Other.CollisionHeight;

				// create a T, where the cross of the T is the center of the viewee
				// the base of the T is the vector from the viewer to the viewee
				// and Top of the T stretches across the collision cylinder
				right = vect(0,0,1) cross t2;
				right = Normal(right);
				right *= Other.CollisionRadius;
				left = right * -1;

				HitActor = Trace(HitLocation, HitNormal, left+Other.Location, t1);
				if ( HitActor == Other )
				{
					return(TRUE);
				}

				HitActor = Trace(HitLocation, HitNormal, right+Other.Location, t1);
				if ( HitActor == Other )
				{
					return(TRUE);
				}
			}	
			// all vision checks failed
			return(FALSE);
		}
		else
			return(FALSE);
	}
	else
		return(FALSE);

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineEnemy
//	Purpose:		Determines if thier is an enemy that I can see
//	Parameters:		none
//	Return Val:		bool,	true=an enemy has been found
//	Date:			10/5/99
//	Version:		1.0
//  NOTE:			returns true to indicate that an enemy has been chosen
////////////////////////////////////////////////////////////////////////////////////
function bool DetermineEnemy()
{
	Local Actor A;
	Local ActorListEntry aLE;

	ForEach ListActors( class'Actor', A, aLE, self)
	{
		if ( aLE.Item != None && IsActorAnEnemy(aLE.Item) )
		{
			Enemy = Pawn(aLE.Item);
			NextState = 'Acquisition';
			NextLabel = 'Begin';
			return(TRUE);
		}
	}

	return(FALSE);
}


//**********************************************************
//
//	UTILITY CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		DiscardInventory
//	Purpose:		Drops inventory on NPC's when they die
//	Parameters:		Pawn - The pawn dropping the inventory
//	Return Val:		none		
//	Date:			10/11/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function DiscardInventory( Pawn Other )
{
	local actor dropped;
	local inventory Inv;
	local weapon weap;
	local float Speed;

//	BroadCastMessage(" DiscardInventory  ");

	if( Other.DropWhenKilled != None )
	{
		dropped = Spawn(Other.DropWhenKilled,,,Other.Location);
		Inv = Inventory(dropped);
		if ( Inv != None )
		{ 
			Inv.RespawnTime = 0.0; //don't respawn
			Inv.BecomePickup();		
		}
		if ( dropped != None )
		{
			//<MIA> added in event tag transfer here, don't have to check DropWhenKilledEvent contents, just dumb copy
			if ( Other.IsA('CTVE_Pawn') && DropWhenKilledEvent != '')
				dropped.Event = CTVE_Pawn(Other).DropWhenKilledEvent;
			dropped.RemoteRole = ROLE_DumbProxy;
			dropped.SetPhysics(PHYS_Falling);
			dropped.bCollideWorld = true;
//			dropped.Velocity = Other.Velocity + VRand() * 280;
		}
		if ( Inv != None )
			Inv.GotoState('PickUp', 'Dropped');
	}					

	// destroy anything in this pawns inventory, not likely to have anything since it's a NPC
	for( Inv=Other.Inventory; Inv!=None; Inv=Inv.Inventory )
		Inv.Destroy();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		TakeFallingDamage
//	Purpose:		Calculates Falling Damage for pawns
//	Parameters:		none
//	Return Val:		none		
//	Date:			8/17/00
//	Version:		1.0
//	Note:			
////////////////////////////////////////////////////////////////////////////////////
function TakeFallingDamage()
{
	local float Damage;
	local float FallTime;

//	BroadCastMessage("StartFallTime = "$StartFallTime$"    Time = "$Level.TimeSeconds);
//	Log("StartFallTime = "$StartFallTime$"    Time = "$Level.TimeSeconds);

	if ( StartFallTime + 0.7 > Level.TimeSeconds || StartFallTime <= 0.0 )
		return;

	if ( Level.TimeSeconds - StartFallTime > 10.0 )
	{
		Died(None, 'Falling', Vect(0,0,0));
		GotoState('Dying','Begin');
		return;
	}

	FallTime = Level.TimeSeconds - StartFallTime;
	Damage = FallTime * 10;
	Health -= Damage;
	if ( Health <= 0 )
	{
		Died(None, 'Falling', Vect(0,0,0));
		GotoState('Dying','Begin');
	}

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		TakeFallingDamage
//	Purpose:		Calculates Falling Damage for pawns
//	Parameters:		none
//	Return Val:		none		
//	Date:			8/17/00
//	Version:		1.0
//	Note:			Base change - if new base is pawn or decoration, damage based on relative mass and old velocity
// Also, non-players will jump off pawns immediately
////////////////////////////////////////////////////////////////////////////////////
function JumpOffPawn()
{
	slog("AI : JumpOffPawn()    :"$Self);

	Velocity += 60 * VRand();
	Velocity.Z = 180;
	StartFallTime = Level.TimeSeconds;
	SetPhysics(PHYS_Falling);
}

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
	local name CurrentState;

	Super.BaseChange();
	if ( Physics == PHYS_Falling && Pawn(Base)!=None )
	{
		CurrentState = Self.GetStateName();
		slog("AI : BaseChange() - Self is in state   :"$CurrentState);
		if ( CurrentState != 'TakeHit' && CurrentState != '' && CurrentState != 'Dead' && CurrentState != 'Dying' )
			GotoState( CurrentState, 'Falling' );
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PawnTakeDamage
//	Purpose:		class will override this function
//	Parameters:		none
//	Return Val:		bool,		
//	Date:			02/17/00
//	Version:		1.0
//	Note:			
////////////////////////////////////////////////////////////////////////////////////
function PawnTakeDamage( int Damage, Actor InstigatedBy, Vector hitlocation, Vector momentum, name damageType )
{
	error( "PawnTakeDamage: Dummy Function Call" );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ElectricJolt
//	Purpose:		Accepts Actor base function ElectricJolt
//	Parameters:		none
//	Return Val:		bool,		
//	Date:			02/17/00
//	Version:		1.0
//	Note:			
////////////////////////////////////////////////////////////////////////////////////
function bool ElectricJolt( Vector force, int Damage, Pawn InstigatedBy )
{
	if( Health <= 0 )
		return false;
	AddVelocity( force / mass );
	NextState = 'Constrained';
	NextLabel = 'Begin';
	SetPhysics( PHYS_Falling );
	PawnTakeDamage( Damage, InstigatedBy, Location, Vect(0,0,0), 'electricity' );
	return true;
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeDamage
//	Purpose:		Determines if damage can be done by object and instigator
//	Parameters:		DamageType - what the damage type is
//					InstigatedBy - who is causing the damage
//	Return Val:		bool - if Damage can be taken		
//	Date:			10/31/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeDamage( Name DamageType, Actor InstigatedBy )
{
	elog("dummy function call - CTVE_CanTakeDamage  :"$Self);
	return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PhaserBurn
//	Purpose:		Accepts Actor base function ElectricJolt
//	Parameters:		none
//	Return Val:		bool,		
//	Date:			02/17/00
//	Version:		1.0
//	Note:			
////////////////////////////////////////////////////////////////////////////////////
function bool PhaserBurn( Vector force, int Damage, Pawn InstigatedBy )
{
	if( Health <= 0 )
		return false;
	AddVelocity( force / mass );
	NextState = 'Constrained';
	NextLabel = 'Begin';
	SetPhysics( PHYS_Falling );
	StartFallTime = Level.TimeSeconds;
	if ( CanTakeDamage( 'Disintigrated', InstigatedBy ) )
		PawnTakeDamage( Damage, InstigatedBy, Location, Vect(0,0,0), 'PhaserBurn' );
//	PawnTakeDamage( Damage, InstigatedBy, Location, Vect(0,0,0), 'electricity' );
	return true;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		TricorderFOV
//	Purpose:		General function for all actors which tells the tricorder if it has a fov of view and what to use.
//	Parameters:		none
//	Return Val:		float,		
//	Date:			07/06/00
//	Version:		1.0
//	Note:			Created by Michel
////////////////////////////////////////////////////////////////////////////////////
function GetTricorderFOVData( out float theFov, out float theRange )
{
	if( Health <= 0 )
	{
		theFov = 0;
		theRange = 0;
	}
	else
	{
		theFov = FOV;
		theRange = SightRadius;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		Constrained
//	Purpose:		Used with ElectricJolt
//	Parameters:		none
//	Return Val:		bool,
//	Date:			02/17/00
//	Version:		1.0
//	Note:			
////////////////////////////////////////////////////////////////////////////////////
state Constrained
{
ignores HearNoise,
		Tick,
		Bump,
		HitWall;

	begin:
		SetPhysics( PHYS_Falling );
//		Sleep( 0.2 );
		if ( Health <= 0 )
		{
			Died(Enemy, 'PhaserBurn', Self.Location);
			if ( !Self.IsInState('Dying') )
				GotoState('Dying','Begin');
		}
		else
			GotoState( 'ContinueAttacking', 'Done' );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AmIAtThatNode
//	Purpose:		Determines if the pawn is already at this node
//	Parameters:		actor : NavPoint, Actor to search on
//	Return Val:		bool,	if at point, returns TRUE, else FALSE
//	Date:			10/15/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool AmIAtThatNode( actor NavPoint )
{
	local NavigationPoint NavP;
	local vector NavPointLoc, Loc;

	if ( !NavPoint.IsA('NavigationPoint') )
		return(FALSE);

	NavPointLoc.X = NavPoint.Location.X;
	NavPointLoc.Y = NavPoint.Location.Y;
	NavPointLoc.Z = 0;

	Loc.X = Self.Location.X;
	Loc.Y = Self.Location.Y;
	Loc.Z = 0;

	slog("AI : AmIAtThatNode() - Loc-NavPointLoc="$VSize(Loc-NavPointLoc)$"   ColRad="$Self.CollisionRadius);
	if ( VSize(Loc - NavPointLoc ) < (Self.CollisionRadius * 2 ) )
		return(TRUE);
	else
		return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineGroundPoint
//	Purpose:		finds the first collision downward from a passed in point
//	Parameters:		vector : - starting trace location
//	Return Val:		vector : - where the collision occurred
//	Date:			10/20/00
//	Version:		1.0
//	NOTE:			used for finding the groundpoint
////////////////////////////////////////////////////////////////////////////////////
function vector DetermineGroundPoint( vector Loc )
{
	local vector tempVec;
	local vector HitNormal;
	local vector HitLocation;
	local actor  HitActor;

	tempVec.X = 0;
	tempVec.Y = 0;
	tempVec.Z = -1;

	HitActor = Trace(HitLocation, HitNormal, loc, loc+(TempVec*256));
	return( HitLocation );
}


function vector DetermineTracePoint( vector GroundPoint, vector NavPoint )
{
	local vector TempVec;

//	if ( VSize( NavPoint - GroundPoint ) < Self.CollisionHeight )
//	{
		tempVec.X = 0;
		tempVec.Y = 0;
		tempVec.Z = 1;
		return(GroundPoint+(tempVec*(Self.CollisionHeight+1)));
//	}
//	else
//		return(NavPoint);
}


function bool DoneSearching()
{
	if ( TargetNavPoint != None )
	{
		OrderObject = TargetNavPoint;	// indicates that search was successful
		Destination = TargetNavPoint.Location;
		return(TRUE);	// indicates that search is exhausted
	}
	else if ( (TargetNavPoint == None) && (NavCheckCount >= MaxNavChecks) )
	{
		OrderObject = None;		// indicates that search failed
		TargetNavPoint = None;
		return(TRUE);	// indicates that search is exhausted
	}
	else
		return(FALSE);	// indicates that more searching is necessary
}

function bool SearchForReachableNodes( actor Target )
{
	local bool				bFoundLastNode;
	local bool				bNodeFound;
	local NavigationPoint	NavP;

	bFoundLastNode = FALSE;
	bNodeFound = FALSE;

	foreach RadiusVisiblePathNodes( class'NavigationPoint', NavP, 800, Target.Location )
	{
		slog(" bFoundLastNode ="$bFoundLastNode$"   LastNavPointChecked="$LastNavPointChecked$"  NavCheckCount="$NavCheckCount$"  NavP="$NavP);
		if ( bFoundLastNode || (LastNavPointChecked == None) )
		{
			slog(" checking on "$NavP);
			LastNavPointChecked = NavP;
			if ( !AmIAtThatNode(NavP) )
			{
				if ( !NavP.Region.Zone.bWaterZone )
				{
					OrderObject = NavP;
					if ( GetDestination() )
					{
						slog("AI : SearchForReachableNodes() - Going to "$NavP$"   :"$Self);
						TargetNavPoint = NavP;
						return(TRUE);	// indicates that this node is accessable
					}
				}
				else if ( bCanSwim )
				{
					OrderObject = NavP;
					if ( GetDestination() )
					{
						slog("AI : SearchForReachableNodes() - Going to "$NavP$"   :"$Self);
						TargetNavPoint = NavP;
						return(TRUE);	// indicates that this node is accessable
					}
				}
			}
			break;
		}

		if ( NavP == LastNavPointChecked )
			bFoundLastNode = TRUE;
	}

	slog("exiting SearchForReachableNodes  ");
	LastNavPointChecked = NavP;
	NavCheckCount++;
	return(FALSE);	// false will indicate that searching is to continue
}

function StartSearch( actor Target )
{
	local NavigationPoint NavP;

	MaxNavChecks = 0;
	LastNavPointChecked = None;
	TargetNavPoint = None;
	NavCheckCount = 0;
	// calling this here so that the list is created, 
	// all subsequent calls should be to the cache which is created from this call
	ForEach RadiusVisiblePathNodes( class'NavigationPoint', NavP, 800, Target.Location )
		MaxNavChecks++;
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindReachableNodeNearActor
//	Purpose:		Find the closest node nearest to an Actor that can be reached
//	Parameters:		actor : Target, Actor to search from
//	Return Val:		bool,		whether or not a path node was found
//	Date:			7/24/00
//	Version:		4.0
//	Note:			OrderObject is set WITHIN this function
//					added in new iterator functions
////////////////////////////////////////////////////////////////////////////////////
function bool FindReachableNodeNearActor2(actor Target)
{
	local NavigationPoint	NavP;
	local float				RadiusDist;
	local actor				HitActor;
	local vector			HitNormal;
	local vector			HitLocation;
	local vector			Extents;
	local vector			EndPoint;
	local vector			StartPoint;

	if ( Target == None )
		return(FALSE);

	MoveTarget = None;
	OrderObject = None;
	RadiusDist = 500;
	Extents.X = Self.CollisionRadius;
	Extents.Y = Self.CollisionRadius;
	Extents.Z = Self.CollisionHeight;
	
//	foreach RadiusActors(class'NavigationPoint',NavP, RadiusDist, Target.Location)
	foreach RadiusPathNodes( class'NavigationPoint', NavP, RadiusDist, Target.Location)
	{
		if ( !AmIAtThatNode(NavP) )
		{
			if ( !NavP.Region.Zone.bWaterZone )
			{
				OrderObject = NavP;
				if ( GetDestination() )
				{
					slog("AI : FindReachableNodeNearActor() - can find a path to target  :"$Self);
					EndPoint = DetermineGroundPoint(NavP.Location);
					StartPoint = DetermineGroundPoint(Target.Location);
					log("EndPoint = "$EndPoint$"    NavP.Location="$NavP.Location);
					log("StartPoint = "$StartPoint$"    Target.Location="$Target.Location$"     Self.CollisionHeight="$CollisionHeight);
//					HitActor = Trace(HitLocation, HitNormal, DetermineTracePoint(EndPoint, NavP.Location), DetermineTracePoint(StartPoint,Target.Location),, Extents); 
					HitActor = Trace(HitLocation, HitNormal, DetermineTracePoint(EndPoint, NavP.Location), Target.Location,, Extents); 
					if ( HitActor == None || HitActor == Target )
					{
						slog("AI : FindReachableNodeNearActor() - Going to "$NavP$"   :"$Self);
						OrderObject = NavP;
						Destination = NavP.Location;
						return(TRUE);
					}
				}
			}
			else if ( bCanSwim )
			{
				OrderObject = NavP;
				if ( GetDestination() )
				{
					slog("AI : FindReachableNodeNearActor() - can find a path to target  :"$Self);
					EndPoint = DetermineGroundPoint(NavP.Location);
					StartPoint = DetermineGroundPoint(Target.Location);
					HitActor = Trace(HitLocation, HitNormal, DetermineTracePoint(EndPoint, NavP.Location), Target.Location,, Extents); 
//					HitActor = Trace(HitLocation, HitNormal, DetermineTracePoint(EndPoint, NavP.Location), DetermineTracePoint(StartPoint,Target.Location),, Extents); 
					if ( HitActor == None || HitActor == Target )
					{
						slog("AI : FindReachableNodeNearActor() - Going to "$NavP$"   :"$Self);
						OrderObject = NavP;
						Destination = NavP.Location;
						return(TRUE);
					}
				}
			}
		}
	}

	slog("AI : FindReachableNodeNearActor() - No Node Found :"$Self);
	OrderObject = None;
	return(FALSE);
}

function bool FindReachableNodeNearActor(actor Target)
{
	local NavigationPoint	NavP;
	local float				RadiusDist;

	if ( Target == None )
		return(FALSE);

	MoveTarget = None;
	OrderObject = None;
	RadiusDist = 500;
	
	foreach RadiusVisiblePathNodes( class'NavigationPoint', NavP, RadiusDist, Target.Location)
	{
		if ( !AmIAtThatNode(NavP) )
		{
			if ( !NavP.Region.Zone.bWaterZone )
			{
				OrderObject = NavP;
				if ( GetDestination() )
				{
					slog("AI : FindReachableNodeNearActor() - Going to "$NavP$"   :"$Self);
					OrderObject = NavP;
					Destination = NavP.Location;
					return(TRUE);
				}
			}
			else if ( bCanSwim )
			{
				OrderObject = NavP;
				if ( GetDestination() )
				{
					slog("AI : FindReachableNodeNearActor() - Going to "$NavP$"   :"$Self);
					OrderObject = NavP;
					Destination = NavP.Location;
					return(TRUE);
				}
			}
		}
	}

	slog("AI : FindReachableNodeNearActor() - No Node Found :"$Self);
	OrderObject = None;
	return(FALSE);
}


function bool FindReachableNodeNearActor4( Actor Target )
{
	local NavigationPoint	NavPoints[8], NavP, BestChoice;
	local float				RadiusDist, BestDistance, DistanceToTarget, NavDistances[8];
	local int				x, y, NavChoice, NavCount;

	RadiusDist = 800;
	BestDistance = 800;
	BestChoice = None;
	x = 0;

	// gather up the pathnodes
	foreach RadiusVisiblePathNodes( class'NavigationPoint', NavP, RadiusDist, Target.Location )
	{
		NavDistances[x] = VSize(Target.Location - NavPoints[x].Location);
		if ( NavDistances[x] > Self.CollisionRadius )
		{
			NavPoints[x] = NavP;
			x++;
		}
	}

	if ( x == 0 )
	{
		slog("AI : FindReachableNodeNearActor() - No Nav Points Found   :"$Self);
		return(FALSE);
	}
	else
	{
		NavCount = x;
		slog("AI : FindReachableNodeNearActor() - found "$NavCount$" possible nodes :"$Self);
	}

	// try each node in the list
	for ( y = 0; y < NavCount; y++ )
	{
		BestDistance = 800;
		NavChoice = -1;
		// find the closest node in the list
		for ( x = 0; x < NavCount; x++ )
		{
			if ( NavDistances[x] < BestDistance )
			{
				NavChoice = x;						// indicate that a possible node is found
				BestDistance = NavDistances[x];		// get the distance of this node
			}		
		}
		
		if ( NavChoice != -1 )	// if a node was found try and get a path to it
		{
			OrderObject = NavPoints[NavChoice];
			slog("AI : FindReachableNodeNearActor() - Next Closest is "$OrderObject$" - atempt to path  :"$Self);
			if ( GetDestination() )					// can I get a path to this NavPoint
			{
				slog("AI : FindReachableNodeNearActor() - found a path to "$OrderObject$"  :"$Self);
				// found a valid node to get to
				Destination = OrderObject.Location;	
				return(TRUE);
			}
			else
			{
				slog("AI : FindReachableNodeNearActor() - "$OrderObject$" is not reachable  :"$Self);
				// cant get to node, so remove from list
				NavDistances[NavChoice] = 1000;
			}
		}
		else
		{
			// short circuit break, if NavChoice = -1, means no nodes are with in 500 units of the target
			slog("AI : FindReachableNodeNearActor() - No Nodes Found - short circuit :"$Self);
			OrderObject = None;
			return(FALSE);
		}
	}

	slog("AI : FindReachableNodeNearActor() - No Nodes Found  :"$Self);
	OrderObject = None;
	return(FALSE);
}

function bool FindReachableNodeNearActor3( actor Target )
{
	local navigationpoint	NavP, BestChoice;
	local float				DistanceToTarget, BestDistance, RadiusDist;

	RadiusDist = 500;
	BestDistance = 500;
	BestChoice = None;

	foreach RadiusVisiblePathNodes( class'NavigationPoint', NavP, RadiusDist, Target.Location )
	{
		// don't go to a node that I am already at
		if ( !AmIAtThatNode(NavP) )		
		{
			// is this node underwater?
			if ( !NavP.Region.Zone.bWaterZone )
			{
				// see if I can get to this node
				OrderObject = NavP;
				if ( GetDestination() )
				{
					slog("AI : FindReachableNodeNearActor() - found a path to target  :"$Self);
					// get the closest node to the target
					DistanceToTarget = VSize(Target.Location - NavP.Location);
					if ( DistanceToTarget < BestDistance )
					{
						// got a good one
						BestChoice = NavP;
						BestDistance = DistanceToTarget;
					}
				}
			}
			else if ( bCanSwim )
			{
				// see if I can get to this node
				OrderObject = NavP;
				if ( GetDestination() )
				{
					slog("AI : FindReachableNodeNearActor() - found a path to target  :"$Self);
					// get the closest node to the target
					DistanceToTarget = VSize(Target.Location - NavP.Location);
					if ( DistanceToTarget < BestDistance )
					{
						// got a good one
						BestChoice = NavP;
						BestDistance = DistanceToTarget;
					}
				}
			}
		}
	}

	if ( BestChoice != None )
	{
		slog("AI : FindReachableNodeNearActor() - Going to "$NavP$"   :"$Self);
		OrderObject = BestChoice;
		Destination = BestChoice.Location;
		return(TRUE);
	}
	else
	{
		slog("AI : FindReachableNodeNearActor() - No Node Found :"$Self);
		OrderObject = None;
		Destination = Vect(0,0,0);
		return(FALSE);
	}
	
}

function bool FindReachableNodeNearActor5( actor Target )
{
	local NavigationPoint	NavP;
	local actor				HitActor;
	local vector			Hitlocation, HitNormal;

	foreach RadiusPathNodes( class'NavigationPoint',NavP, 500, Target.Location )
	{
		HitActor = Trace(HitLocation, HitNormal, Target.location, NavP.Location );
		if ( HitActor == None || HitActor == Target || HitActor == NavP )
		{
			OrderObject = NavP;
			if ( GetDestination() )
				return(TRUE);
		}
	}

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindReachableNodeNearMeThatCanSeeActor
//	Purpose:		Find the closest node nearest to the self actor which can see another actor
//	Parameters:		Actor, the target which needs to see the pathnode
//	Return Val:		bool,		whether or not a path node was found
//	Date:			10/14/00
//	Version:		1.0
//	Note:			OrderObject is set WITHIN this function
////////////////////////////////////////////////////////////////////////////////////
function bool FindReachableNodeNearMeThatCanSeeActor( actor Target )
{
	local NavigationPoint	NavP;
	local float				RadiusDist;
	local vector			HitLocation, HitNormal;
	local actor				HitActor;

	if ( Target == None )
		return(FALSE);

	MoveTarget = None;
	OrderObject = None;
	RadiusDist = 500;

	foreach RadiusPathNodes( class'NavigationPoint', NavP, RadiusDist, Self.Location )
	{
		if ( !NavP.Region.Zone.bWaterZone )
		{
			OrderObject = NavP;
			if ( GetDestination() )
			{
				HitActor = Trace( HitLocation, HitNormal, NavP.Location, Target.Location );
				if ( HitActor == None || HitActor == Target || HitActor == NavP )
				{
					slog("AI : FindReachableNodeNearMeThatCanSeeActor() - Going To "$OrderObject$"   :"$Self);
					OrderObject = NavP;
					Destination = NavP.Location;
					return(TRUE);
				}
			}
		}
		else if ( bCanSwim )
		{
			OrderObject = NavP;
			if ( GetDestination() )
			{
				HitActor = Trace( HitLocation, HitNormal, NavP.Location, Target.Location );
				if ( HitActor == None || HitActor == NavP || HitActor == Target )
				{
					slog("AI : FindReachableNodeNearMeThatCanSeeActor() - Going to underwater node "$OrderObject$"   :"$Self);
					OrderObject = NavP;
					Destination = NavP.Location;
					return(TRUE);
				}
			}
		}
	}

	slog("AI : FindReachableNodeNearMeThatCanSeeActor() - No Node Found :"$Self);
	OrderObject = None;
	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindSpecificRunAwayPoint
//	Purpose:		Finds an assigned runaway point, if one exists
//	Parameters:		none
//	Return Val:		bool,		whether or not a path node was found
//	Date:			10/15/99
//	Version:		4.0
//	Note:			Used by all RunAway State code, OrderObject is set WITHIN this function
//					added new pathnode list code
////////////////////////////////////////////////////////////////////////////////////
function bool FindSpecificRunAwayPoint()
{
	local Actor	RunAwayP;

//		foreach AllActors( class'CTV_RunAwayPoint', RunAwayP, Self.Tag )
	foreach AllPathNodes( class'Actor', RunAwayP )
	{
		if ( RunAwayP.IsA('CTV_RunAwayPoint') && Self.Tag == RunAwayP.Tag )
		{
			OrderObject = NavigationPoint(RunAwayP);
			return(TRUE);
		}
	}

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindClosestRunAwayPoint
//	Purpose:		Finds a runaway point that is reachable, but not a specified runaway point
//	Parameters:		none
//	Return Val:		bool,		whether or not a runaway point was found
//	Date:			10/15/99
//	Version:		4.0
//	Note:			Used by all RunAway States, ORDEROBJECT is set within this function
//					added new pathnode list code
////////////////////////////////////////////////////////////////////////////////////
function bool FindClosestRunAwayPoint()
{
	local Actor RunAwayP, bestchoice;
	local float distance, bestdistance;
	local vector HitLocation, HitNormal;
	local actor HitActor;

	bestDistance = 100000;
	BestChoice = None;

//		foreach AllActors( class'CTV_RunAwayPoint', RunAwayP )
	foreach AllPathNodes( class'Actor', RunAwayP )
	{
		if ( RunAwayP.IsA('CTV_RunAwayPoint') )
		{
			// don't go to a runaway point that the enemy can see
			HitActor = Trace(HitLocation, HitNormal, Enemy.Location, RunAwayP.Location);
			if ( HitActor != Enemy )
			{
				distance = VSize(RunAwayP.Location - Self.Location);
				if ( Distance < BestDistance )
				{
					BestChoice = RunAwayP;
					BestDistance = Distance;
				}
			}
		}
	}

	if ( BestChoice != None )
	{
		OrderObject = NavigationPoint(BestChoice);
		return(TRUE);
	}

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindNodeNearActor
//	Purpose:		Find the closest node nearest to an Actor
//	Parameters:		none
//	Return Val:		bool,		whether or not a path node was found
//	Date:			10/15/99
//	Version:		3.0
//	Note:			OrderObject is set WITHIN this function
////////////////////////////////////////////////////////////////////////////////////
function bool FindNodeNearActor(Actor Target)
{
	local NavigationPoint	NavP;
	local vector			tempLoc;
	local float				BestDistance, DistToEnemy, RadiusDist;
	local NavigationPoint	BestChoice;
	local actor				hitActor;
	local vector			Hitlocation, HitNormal;

	if ( Target == None )
		return(FALSE);

	BestDistance = 10000;
	BestChoice = None;
	MoveTarget = None;
	OrderObject = None;

	// get the distance between myself and the target,
	// if distance is less than min threshold(800),
	// use the distance as the radius check
	// this will encourage this to fail if there are no "close" nodes
	RadiusDist = FMin(VSize(Target.Location-Location), 800);
//	BestDistance = RadiusDist;

//	foreach RadiusActors(class'NavigationPoint',NavP, RadiusDist, Target.Location)
	foreach RadiusPathNodes(class'NavigationPoint',NavP, RadiusDist, Target.Location)
	{
		if ( !NavP.Region.Zone.bWaterZone )
		{
			HitActor = Trace(HitLocation, HitNormal, Navp.Location, Target.Location);
			if ( HitActor == None || HitActor == Target || HitActor == NavP )
			{
				plog("FindNodeNearActor - Considering - "$NavP);
				DistToEnemy=VSize(Target.Location-NavP.Location);
				if ( DistToEnemy < BestDistance )
				{
					BestChoice = NavP;
					BestDistance = DistToEnemy;
				}
			}
		}
	}

	if ( BestChoice == None )
	{
		return(FALSE);
	}
	else
	{
		slog("FindNodeNearActor : BestChoice = "$BestChoice);
		OrderObject = BestChoice;
		return(TRUE);
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AdjustHitLocation
//	Purpose:		To Determine if a hit really took place, used when the pawn is ducking
//	Parameters:		out vector ... the location of the hit
//					vector ... trace direction
//	Return Val:		bool ... true if it is really a hit, false if not really a hit
//	Date:			8/15/99
//	Version:		2.0
//	Note:			this is called by the projectile code, basically, if a pawn is ducking
//					it needs to have it's baseeyeheight reduced to the appropriate level
////////////////////////////////////////////////////////////////////////////////////
/* Adjust hit location - adjusts the hit location in for pawns, and returns
true if it was really a hit, and false if not (for ducking, etc.)
*/
function bool AdjustHitLocation(out vector HitLocation, vector TraceDir, optional out vector TrueLocation, optional out float TrueCollisionHeight )
{
	local float adjZ, maxZ;
    local float MaxHeightFactor;

    //
    // <Simon 00-10-08> Old 0.5 value represented half way up the collision cylinder, this proved to be too
    //                  low for detecting head shots when a character is crouched down, using a ruler stuck to
    //                  my monitor (I am not making this up) I determined that the top of a characters head
    //                  when crouched reached 70% up the collision cylinder.
    //
    MaxHeightFactor = 0.73;

	TrueLocation = Location;
	TrueCollisionHeight = CollisionHeight;

	if ( Self.IsInState('Frozen') )
		return(FALSE);

	if ( (GetAnimGroup(AnimSequence) == 'Ducking') /*&& (AnimFrame > -0.03)*/ ) // GARY - Removed the frame time check because it was screwing up the auto-targeting
	{
		TrueCollisionHeight = (CollisionHeight * MaxHeightFactor);
		TrueLocation.Z -= TrueCollisionHeight;

		// tracedir is the velocity, being passed in
		TraceDir = Normal(TraceDir);

		// gets the point on the collision cylinder where the hit took place
		HitLocation = HitLocation + 0.5 * CollisionRadius * TraceDir;		

		maxZ = (Location.Z - (CollisionHeight * 0.5)) + CollisionHeight * MaxHeightFactor;;				// just check if it is above the halfway point
		if ( HitLocation.Z > maxZ )
		{
			if ( TraceDir.Z >= 0 )
			{
				return false;
			}
	
			adjZ = (maxZ - HitLocation.Z)/TraceDir.Z;
			HitLocation.Z = maxZ;
			HitLocation.X = HitLocation.X + TraceDir.X * adjZ;
			HitLocation.Y = HitLocation.Y + TraceDir.Y * adjZ;
			if ( VSize(HitLocation - Location) > CollisionRadius )	
			{
				return false;
			}
		}
	}
	
	return true;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanIShutYouDown
//	Purpose:		To Determine if an actor can be safely shut down
//	Parameters:		none
//	Return Val:		bool ... true to shut it down, false otherwise( to keep it awake )
//	Date:			6/12/00
//	Version:		1.0
//	Note:			this is part of the Actor ShutDown System ( ASS )
////////////////////////////////////////////////////////////////////////////////////
function bool CanIShutYouDown()
{
//	slog("AI : CanIShutYouDown() :"$Self);
	
	if ( bIsAttacking || Self.IsInState('PursueEnemy') || Self.IsInState('Charging') || Self.IsInState('Frozen') || Self.IsInState('Holding') || Physics==PHYS_Falling || (Self.IsInState('Hunting') || Self.Orders==Hunter) )
		return(FALSE);
	else
		return(TRUE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		Disintigrate
//	Purpose:		Called on pawn when disintigration occurs.
//	Parameters:		none
//	Return Val:		none
//	Date:			7/12/00
//	Version:		1.0
//	Note:			Created by michel
////////////////////////////////////////////////////////////////////////////////////
function Disintigrate()
{
	Health=0;
	bWasDisintigrated = True;
	if ( !Self.IsInState('Dying') )
		GotoState( 'Dying','Begin' );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		GetDestination
//	Purpose:		Global way of handling path determination
//	Parameters:		bool,	Whether a path was found
//	Return Val:		none
//	Date:			3/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool GetDestination()
{
	local Actor path;
	local int	x;

	slog("AI : GetDestination() - OrderObject ="$OrderObject$"   :"$Self);

	path = None;

	if (SpecialGoal != None)
		path = FindPathToward(SpecialGoal);
	else if ( OrderObject != None )
		path = FindPathToward(OrderObject);

	if (path != None)
	{
		MoveTarget = path;
		DupMoveTarget = MoveTarget;
		Destination = path.Location;
		return(TRUE);
	}
	else
	{
		slog("AI : GetDestination() - Unable to find a path   :"$Self);
		return(FALSE);
	}
}


//**********************************************************
//
//	TACTICAL COMBAT UTILITY CODE
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ResetAttackandMovement
//	Purpose:		Clear out the flags for determining valid movements and attacks
//	Parameters:		None
//	Return Val:		None
//	Date:			8/3/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function ResetAttackandMovement()
{
	ResetAttacks();
	ResetMovement();
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ResetAttacks
//	Purpose:		Clear out the flags for determining valid Attacks
//	Parameters:		None
//	Return Val:		None
//	Date:			8/3/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function ResetAttacks()
{
	local int x;

	// reset the valid states
	for ( x = 0; x < ATTACK_NumOfAttacks; x++ )
		ValidAttacks[x] = 1;
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ResetMovement
//	Purpose:		Clear out the flags for determining valid movements
//	Parameters:		None
//	Return Val:		None
//	Date:			8/3/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function ResetMovement()
{
	local int x;

	// reset the valid states
	for ( x = 0; x < MOVE_NumOfMoves; x++ )
		ValidMoves[x] = 1;
}


//**********************************************************
//
//	DUMMY FUNCTIONS - function's which must be overloaded
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseNextState
//	Purpose:		Dummy function, must be overriden by each pawn type
//	Parameters:		None
//	Return Val:		None
//	Date:			12/20/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ChooseNextState()
{
	elog("AI : Dummy Function called - ChooseNextState");
	Error("Dummy Function Call");
}



//**********************************************************
//
//	COMBAT UTILITY FUNCTIONS
//
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ValidEnemy
//	Purpose:		To Determine if the current enemy is still valid, ie-> not dead, etc...
//	Parameters:		none
//	Return Val:		Bool, True for yes
//	Date:			7/5/99
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function bool ValidEnemy(optional Actor Other)
{
	if ( Enemy == None )
	{
//		slog("AI : ValidEnemy() - Enemy == None   :"$Self);
		return(FALSE);
	}

	if ( Enemy.Health < 0 )
	{
//		slog("AI : ValidEnemy() - Enemy.Health < 0  :"$Self);
		return(FALSE);
	}

	if ( Enemy == Self )
	{
//		slog("AI : ValidEnemy() - Enemy == Self  :"$Self);
		return(FALSE);
	}

	if ( (Enemy.Class == Self.Class) && (Enemy.Tag != Self.HatedTag) )
	{
//		slog("AI : ValidEnemy() - (Enemy.Class==Self.Class) && (Enemy.Tag != Self.HatedTag)  :"$Self);
		return(FALSE);
	}

	if ( Enemy.IsInState('Dying') || Enemy.IsInState('Dead') )
	{
//		slog("AI : ValidEnemy() - Enemy is in state dying/dead  :"$Self);
		return(FALSE);
	}

//	slog("AI : ValidEnemy() - TRUE - Enemy="$Enemy$"   :"$Self);
		
	if ( Enemy.Class != Self.Class )
		return(TRUE);

	return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		HandleMomentumChangeFromImpact
//	Purpose:		Handles reaction to momentum passed in from impact
//	Parameters:		vector	- Momentum, how much momentum is being transfered in
//					vector	- HitLocation, Location of Hit
//	Date:			4/30/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function HandleMomentumChangeFromImpact(Vector Momentum, Vector HitLocation, Optional Name DamageType )
{
	local float		SizeOfMomentum;
	local float		ReactionChance;
	local float		y;
	local vector	DirectionOfImpact, HitNorm;
	local vector	ImpactMomentum, HitLoc;
	local actor		HitActor;

	if ( Self.Physics == PHYS_Falling )
		return;

	SizeOfMomentum = VSize(Momentum);
	ReactionChance = FRand() * 1000;
	DirectionOfImpact = Self.Location - HitLocation;
//	DirectionOfImpact = HitLocation - Self.Location;
	DirectionOfImpact.Z = 0;
	bBigHit = FALSE;
	bSmallHit = FALSE;

	slog("AI : HandleMomentumChangeFromImpact() - SizeOfMomentum("$SizeOfMomentum$"   :"$Self);

	y = Normal(DirectionOfImpact) dot Vector(Self.Rotation);
	if ( bSlog )
	{
//		y = Vector(self.Rotation) dot Normal(DirectionOfImpact);
		HitActor = Trace(HitLoc, HitNorm, HitLocation, Self.Location);
		if ( y < 0 )
		{
			BroadCastMessage("Hit From Behind");
			Log("Hit From Behind");
		}
		else
		{
			BroadCastMessage("Hit From the Front");
			Log("Hit From the Front");
		}
	}

	if ( SizeOfMomentum < 50.0 )
	{
		bSmallHit = FALSE;
		return;
	}
	else if ( SizeOfMomentum < 350.0 )
	{
		ImpactMomentum = Normal(DirectionOfImpact) * HitMomentumModifier;
		ImpactMomentum.Z = 0.0;
		if ( LastMomentumChange + 0.5 < Level.TimeSeconds )
		{
			LastMomentumChange = Level.TimeSeconds;
//			if ( y < 0 && DamageType != 'Pummelled')
//				ImpactMomentum *= 0.5;
//			else if ( Y > 0.707 && DamageType != 'Pummelled')
//				ImpactMomentum *= 1.5;
			slog("AI : HandleMomentumChangeFromImpact() - Adding "$ImpactMomentum$"  SizeOf="$VSize(ImpactMomentum)$"  :"$Self);
			AddVelocity( ImpactMomentum );
		}
		bSmallHit = TRUE;
		bBigHit = FALSE;
		return;
	}
	else
	{
		if ( ReactionChance < SizeOfMomentum )
		{
			// big hit, NPC knocked on ass
			ImpactMomentum = Normal(DirectionOfImpact) * BigHitMomentumModifier;
			ImpactMomentum.Z += 25;
			if ( LastMomentumChange + 0.5 < Level.TimeSeconds )
			{
				LastMomentumChange = Level.TimeSeconds;
//				if ( y < 0 && DamageType != 'Pummelled')
//					ImpactMomentum *= 0.5;
//				else if ( Y > 0.707 && DamageType != 'Pummelled')
//					ImpactMomentum *= 1.5;
				slog("AI : HandleMomentumChangeFromImpact() - Adding "$ImpactMomentum$"  SizeOf="$VSize(ImpactMomentum)$"  :"$Self);
				AddVelocity( ImpactMomentum );
			}
			bBigHit = TRUE;
			bSmallHit = FALSE;
			return;
		}
		else
		{
			// big hit, but not knocked on ass
			ImpactMomentum = Normal(DirectionOfImpact) * HitMomentumModifier;
			ImpactMomentum.Z = 0.0;
			if ( LastMomentumChange + 0.5 < Level.TimeSeconds )
			{
				LastMomentumChange = Level.TimeSeconds;
//				if ( y < 0 && DamageType != 'Pummelled')
//					ImpactMomentum *= 0.5;
//				else if ( Y > 0.707 && DamageType != 'Pummelled')
//					ImpactMomentum *= 1.5;
				slog("AI : HandleMomentumChangeFromImpact() - Adding "$ImpactMomentum$"  SizeOf="$VSize(ImpactMomentum)$"  :"$Self);
				AddVelocity( ImpactMomentum );
			}
			bSmallHit = TRUE;
			bBigHit = FALSE;
			return;
		}
	}

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FireProjectile
//	Purpose:		spawns the actual projectile
//	Parameters:		vector ...StartOffset - offset to the location of the projectile
//	Return Val:		none
//	Date:			10/19/99
//	Version:		1.0
//	NOTE:			needs to actually call the class specific version of this function
////////////////////////////////////////////////////////////////////////////////////
function FireProjectile(vector StartOffset)
{
	// dummy function
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CutSceneFire
//	Purpose:		creates a projectile for cut scenes, from "Self" to Target, else, straight ahead
//	Parameters:		actor ...	object to fire at, if none then fire straight ahead
//	Return Val:		none
//	Date:			10/19/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CutSceneFire( optional actor Target )
{
	// fire straight ahead
	if ( Target == None )
		FireVector = Vector(Self.Rotation);
	// fire at actor
	else
		FireVector = Target.Location - Self.Location;

	FireProjectile(Vect(0,0,0));
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanFireAtEnemy
//	Purpose:		Function to determine if the Pawn can fire at the enemy, and plots firing vector
//	Parameters:		int ...	FireLocation - Location the ranged projectile will come from
//							1- from eye height (ie-> over a crate)
//							2- from waist, (ie-> normal ranged attack)
//							3- from crouch
//	Return Val:		Bool, True for yes
//	Date:			12/20/99
//	Version:		5.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanFireAtEnemy(optional EFireLocation FireLocation, optional actor other, optional vector Extents )
{
	local float DistToTarget;
	local bool  bDontLead;

	if ( Other == None )
		Other = Enemy;

	// make sure the enemy is valid, before firing
	if ( !ValidEnemy() )
		return( FALSE );

//<NOTE> this was f'ing up NPC"s because the time they can fire, is really anim driven more than time drivenf
	// time slice this, make sure that checks occur no more frequently than 10 times a sec
//	if ( ( LastCheckFireTime + 0.1 ) > Level.TimeSeconds )
//		return(FALSE);
//	else
//		LastCheckFireTime = Level.TimeSeconds;

	// get the distance to the enemy
	DistToTarget = VSize(Other.Location - Self.Location);

	if ( DistToTarget > (MaxRangedAttackDistance+CollisionRadius) || (DistToTarget < (20+Self.CollisionRadius)) )	// is the enemy too far?
		return(FALSE);

	if ( !Other.IsA('Pawn') )
		bDontLead = TRUE;
	else
		bDontLead = FALSE;

	// check on elevated combat...
	if ( Other.Location.Z < Self.Location.Z && (abs(Other.Location.Z-Self.Location.Z) > 100))	// I am above the enemy
	{
		if ( PlotFootShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotMidShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotHeadShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotRightArmShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotLeftArmShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else
			return(FALSE);
	}
	else if ( Other.Location.Z > Self.Location.Z && (abs(Other.Location.Z-Self.Location.Z) > 100) ) // I am below the enemy
	{
		if ( PlotHeadShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotMidShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotFootShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotRightArmShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotLeftArmShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else
			return(FALSE);
	}
	else
	{
		if ( PlotMidShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotRightArmShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotLeftArmShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotHeadShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else if ( PlotFootShot(FireLocation, Extents, bDontLead, Other) )
			return(TRUE);
		else
			return(FALSE);
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		exAdjustAim
//	Purpose:		To vary the pawns aim, based upon it's skill and the enemies location
//	Parameters:		float,   the projectiles speed
//					vector,  the starting location of the projectile
//					float,	 the amount of error
//					bool,    whether to lead the target or not
//	Return Val:		rotator, the firing direction
//	Date:			8/4/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function vector exAdjustAim(float projSpeed, vector projStart, float accuracy, bool leadTarget, vector FireLoc)
{
	local vector AimError;
	local float DistToTarget;

	// Determine the distance to target
	DistToTarget = VSize(FireLoc-ProjStart);

	// Factor in accuracy (depends on distance to target)
	if ( Accuracy < 1.0 && DistToTarget < 800 )
		AimError += VRand() * (1.0-Accuracy) * DistToTarget;
	else if ( Accuracy < 1.0 && DistToTarget >= 800 )
		AimError += VRand() * (FMin(0.03, 1.0-Accuracy) * DistToTarget);	// added in FMin to ensure that accuracy isn't comprimised

	// Factor in leading the enemy
	if ( LeadTarget )
		AimError += Enemy.Velocity * DistToTarget / ProjSpeed;

	// Return the fire normal vector
	return Normal( FireLoc + AimError - ProjStart );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckOnFireVector
//	Purpose:		Determines if there is a clear path along the proposed firevector
//	Parameters:		bool, bDontLead - whether or not to modify the firing vector
//					vector, ShootAtLocation - end location of trace
//					vector, tGunTipLocation - start location of trace
//					vector, extents - dimensions of trace
//	Return Val:		Bool, True for yes
//	Date:			3/20/00
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function bool CheckOnFireVector( bool bDontLead, vector ShootAtLocation, vector tGunTipLocation, vector extents, optional actor Other )
{
	local actor HitActor;
	local vector HitLocation, HitNormal;

	if ( Other == None )
		Other = Enemy;

	HitActor = Trace(HitLocation, HitNormal, ShootAtLocation, tGunTipLocation, ,Extents);
	if ( HitActor == None || HitActor == Self || HitActor == Other )
	{
		// good hit
		FireVector = ShootAtLocation - tGunTipLocation;

		if ( bLeadTarget && !bDontLead )
		{
			FireVector = exAdjustAim(ProjectileSpeed, tGunTipLocation, ProjectileAccuracy, bLeadTarget, ShootAtLocation);
		}
		else
			FireVector = Normal(FireVector);
		return( TRUE );
	}	

	return( FALSE );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		GetGunTipLocation
//	Purpose:		Determines the location of the gun tip
//	Parameters:		EFireLocation,  the pose of the pawn
//	Return Val:		vector, the location of the gun tip in the pawns current pose
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function vector GetGunTipLocation( optional EFireLocation FireLocation )
{
	local vector	tGunTipLocation;
	local Rotator	tRotation;

	// get the location of the gun tip
	if ( FireLocation == FIRE_Crouch )
	{
		C3DGetAttachPtCoordsPrecomputed( 'FireCrchGunTipLoc', tGunTipLocation, tRotation );		
	}
	else if ( FireLocation == FIRE_Shoulder )
	{
		C3DGetAttachPtCoordsPrecomputed( 'FireShldrGunTipLoc', tGunTipLocation, tRotation );		
	}
	else
	{
		C3DGetAttachPtCoordsPrecomputed( 'FireGunTipLoc', tGunTipLocation, tRotation );		
	}

	return(tGunTipLocation);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlotFootShot
//	Purpose:		Plots a firing vector for a foot shot on an enemy
//	Parameters:		EFireLocation,  the pose of the pawn
//					Extents,		the size of the projectile
//					bLead,	     	whether to lead the target
//	Return Val:		bool,			if the shot can be plotted
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool PlotFootShot(optional EFireLocation FireLocation, optional vector Extents, optional bool bLead, optional actor Other )
{
	local vector	ShootAtLocation;
	local vector	tGunTipLoc;

	if ( Other == None )
		Other = Enemy;

	// get the location of the gun tip
	tGunTipLoc = GetGunTipLocation(FireLocation);

	ShootAtLocation = Other.Location;
	ShootAtLocation.Z -= Other.CollisionHeight*0.5;
	if ( CheckOnFireVector(bLead, ShootAtLocation, tGunTipLoc, Extents, Other ) )
		return(TRUE);

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlotMidShot
//	Purpose:		Plots a firing vector for a stomach shot on an enemy
//	Parameters:		EFireLocation,  the pose of the pawn
//					Extents,		the size of the projectile
//					bLead,	     	whether to lead the target
//	Return Val:		bool,			if the shot can be plotted
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool PlotMidShot(optional EFireLocation FireLocation, optional vector Extents, optional bool bLead, optional actor Other )
{
	local vector	tGunTipLoc;
	local Rotator	tRotation;
	local vector	ShootAtLocation;

	if ( Other == None )
		Other = Enemy;

	// get the location of the gun tip
	tGunTipLoc = GetGunTipLocation(FireLocation);

	ShootAtLocation = Other.Location;
	ShootAtLocation.Z += Other.CollisionHeight*0.1;
	if ( CheckOnFireVector(bLead, ShootAtLocation, tGunTipLoc, Extents, Other ) )
		return(TRUE);

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlotHeadShot
//	Purpose:		Plots a firing vector for a head shot on an enemy
//	Parameters:		EFireLocation,  the pose of the pawn
//					Extents,		the size of the projectile
//					bLead,	     	whether to lead the target
//	Return Val:		bool,			if the shot can be plotted
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool PlotHeadShot(optional EFireLocation FireLocation, optional vector Extents, optional bool bLead, optional actor Other )
{
	local vector	tGunTipLocation;
	local Rotator	tRotation;
	local vector	ShootAtLocation;

	if ( Other == None )
		Other = Enemy;

	// get the location of the gun tip
	tGunTipLocation = GetGunTipLocation(FireLocation);

	ShootAtLocation = Other.Location;
	ShootAtLocation.Z += Other.CollisionHeight*0.8;
	if ( CheckOnFireVector(bLead, ShootAtLocation, tGunTipLocation, Extents, Other ) )
		return(TRUE);

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlotLeftArmShot
//	Purpose:		Plots a firing vector for a shot on an enemy's left arm
//	Parameters:		EFireLocation,  the pose of the pawn
//					Extents,		the size of the projectile
//					bLead,	     	whether to lead the target
//	Return Val:		bool,			if the shot can be plotted
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool PlotLeftArmShot(optional EFireLocation FireLocation, optional vector Extents, optional bool bLead, optional actor Other )
{
	local vector	tGunTipLoc;
	local Rotator	tRotation;
	local vector	ShootAtLocation;
	local vector	Right, Left, T2;

	if ( Other == None )
		Other = Enemy;

	// get the location of the gun tip
	tGunTipLoc = GetGunTipLocation(FireLocation);

	t2 = Other.Location - tGunTipLoc;

	// create a T, where the cross of the T is the center of the viewee
	// the base of the T is the vector from the viewer to the viewee
	// and Top of the T stretches across the collision cylinder
//	right = vect(0,0,1) cross t2;
//	right = Normal(right);
//	right *= (Other.CollisionRadius-(Other.CollisionRadius*0.1));
//	right *= (Other.CollisionRadius+5);
//	left = right * -1;

	left = t2 cross vect(0,0,1);
	left = Normal(Left);
	left *= (Other.CollisionRadius+5);

	// try shooting at the right middle of player
	ShootAtLocation = Left+Other.Location;
	ShootAtLocation.Z += Other.CollisionHeight*0.2;
	if ( CheckOnFireVector(bLead, ShootAtLocation, tGunTipLoc, Extents, Other ) )
		return(TRUE);

	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlotRightArmShot
//	Purpose:		Plots a firing vector for a shot on an enemy's right arm
//	Parameters:		EFireLocation,  the pose of the pawn
//					Extents,		the size of the projectile
//					bLead,	     	whether to lead the target
//	Return Val:		bool,			if the shot can be plotted
//	Date:			7/19/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool PlotRightArmShot(optional EFireLocation FireLocation, optional vector Extents, optional bool bLead, optional Actor Other )
{
	local vector	tGunTipLoc;
	local Rotator	tRotation;
	local vector	ShootAtLocation;
	local vector	Right, Left, T2;

	if ( Other == None )
		Other = Enemy;

	// get the location of the gun tip
	tGunTipLoc = GetGunTipLocation(FireLocation);

	t2 = Other.Location - tGunTipLoc;

	// create a T, where the cross of the T is the center of the viewee
	// the base of the T is the vector from the viewer to the viewee
	// and Top of the T stretches across the collision cylinder
	right = vect(0,0,1) cross t2;
	right = Normal(right);
	right *= (Other.CollisionRadius+5);
	left = right * -1;

	// try shooting at the right middle of player
	ShootAtLocation = Right+Other.Location;
	ShootAtLocation.Z += Other.CollisionHeight*0.2;
	if ( CheckOnFireVector(bLead, ShootAtLocation, tGunTipLoc, Extents, Other ) )
		return(TRUE);

	return(FALSE);
}



////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanIEnterMovementConstraint
//	Purpose:		lets a pawn know that it hit a movement boundry
//	Parameters:		none
//	Return Val:		Bool, True for yes
//	Date:			6/12/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
event bool CanIEnterMovementConstraint()
{
	if ( !bKeepInsideCollisionCylinder && !Self.IsInState('PursueEnemy') && !Self.IsInState('GoHome') && !Self.IsInState('RunAway') )
	{
		dlog("AI : CanIEnterMovementConstraint   :"$Self);
		ChooseNextState();
		return(FALSE);
	}
	else
		return(TRUE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ShotAt
//	Purpose:		defined a global for this so that none ctv_aipawns ( like obanak ) can get it
//	Parameters:		none
//	Return Val:		none
//	Date:			7/12/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ShotAt( actor InstigatedBy )
{
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanIExitMovementConstraint
//	Purpose:		lets a pawn know that it hit a movement boundry
//	Parameters:		none
//	Return Val:		Bool, True for yes
//	Date:			6/12/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
event bool CanIExitMovementConstraint()
{

	if ( bKeepInsideCollisionCylinder && !Self.IsInState('PursueEnemy') && !Self.IsInState('GoHome') && !Self.IsInState('RunAway'))
	{
		dlog("AI : CanIExitMovementConstraint   :"$Self);
		ChooseNextState();
		return(FALSE);
	}
	else
		return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ScannedWithTricorder
//	Purpose:		lets a pawn know that it is being scanned
//	Parameters:		none
//	Return Val:		none
//	Date:			7/29/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ScannedWithTricorder()
{
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		AddToHazardList
//	Purpose:		let pawn know of a hazard
//	Parameters:		none
//	Return Val:		none
//	Date:			7/29/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function AddToHazardList( Actor ItemToAdd )
{
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		RemoveFromHazardList
//	Purpose:		let pawn know hazard is gone
//	Parameters:		none
//	Return Val:		none
//	Date:			7/29/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function RemoveFromHazardList( Actor ItemToRemove )
{
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AddVelocity
//	Purpose:		Adds velocity to a pawns movement
//	Parameters:		none
//	Return Val:		none
//	Date:			7/29/00
//	Version:		2.0
//					added back in physics state adjustment, but disabled troublesome
//					events, and based conditional off of current velocity
////////////////////////////////////////////////////////////////////////////////////
function AddVelocity( vector NewVelocity )
{
//	if ( VSize(Velocity) > 150 )
//	{
		Disable('MayFall');
		Disable('Falling');
		Disable('Landed');

		SetPhysics(PHYS_Falling);
		if ( NewVelocity.Z == 0 )
			NewVelocity.Z = 25;
//	}

	Velocity += NewVelocity;
}


//=====================================================================================================
//
//										STATES
//
//=====================================================================================================

/*****************************************************************************
  STATE:        Frozen
  DESCRIPTION:  State we switch to when we want this actor to do absolutely
                nothing for a while, used when we're transporting an object &
                when we're in cinematic camera mode.
  REVISIONS:    00-02-02 Simon  -started-
                00-02-07 Simon  Added more complete list of events to ignore
                                while in this state
				3/29/00 Matt -added here to override the HearNoise event, so the thing
								doesn't act up when beaming in
*****************************************************************************/
state Frozen
{
    ignores	//Tick, - Needed for cut-scene control - Gary
		    HearNoise,
		    Bump,
		    //AnimEnd, - Needed for cut-scene control - Gary
		    Spawned,
//		    Destroyed,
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

	//-----------------------------------------------------------------------------
	//	Frozen:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
	}
	
	//-----------------------------------------------------------------------------
	//	Frozen:HearNoise
	//-----------------------------------------------------------------------------
	function HearNoise( float Loudness, actor Instigator )
	{
	}

	//-----------------------------------------------------------------------------
	//	Frozen:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

}

//*****************************************************************************
//	AboutToBeam
//*****************************************************************************
State AboutToBeam
{
ignores	Tick,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
//		Destroyed,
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

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		SetMovePhysics
//	Purpose:		To set the initial physics state for a Pawn
//	Parameters:		None
//	Return Val:		None
//	Date:			5/3/99
//	Version:		2.0
//	Note:			re-implement SetMovementPhysics() in subclass for flying and swimming creatures
////////////////////////////////////////////////////////////////////////////////////
function SetMovePhysics(optional name lNextState, optional name lNextLabel)
{
	local bool bSetDefault;

	bSetDefault = False;

	// How was I placed in a level? if I started out in the air, I am now falling
	// I'll have to wait till I land before I can carry on.
	if (Physics != PHYS_Falling)
	{
		if ( Self.Region.Zone.bWaterZone )
		{
			if ( bCanSwim )
				SetPhysics(PHYS_Swimming);
			else
			{
				elog("A creature that can not swim has been placed in water  :"$Self);
				SetPhysics(PHYS_Swimming);
			}
		}
		else if ( !Self.Region.Zone.bWaterZone )
		{
			if ( (base == None) && (Physics == PHYS_None) )
			{
				slog("No Base and Phys == None");
				SetPhysics(PHYS_Falling);
			}
			else if ( bCanWalk )
			{
				slog("Passed Base Test");
				SetPhysics(PHYS_Walking);
			}
			else
			{
				slog("A creature that can not walk has been set up to walk  :"$Self);
				SetPhysics(PHYS_Walking);
			}
		}
	}
	else
	{
		if ( bCanFly )
		{
			SetPhysics(PHYS_Flying);
		}
		else
		{
			slog("A creature which can not fly has been set up to fly  :"$Self);
			SetPhysics(PHYS_Falling);
		}
	}
}




//*****************************************************************************
// StartUpAI
//*****************************************************************************
//	This is the default state of the AI
auto State() StartUpAI
{
ignores	Tick,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
//		Destroyed,
		Expired,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		Timer,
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

	function BeginState()
	{
	}

	function Falling()
	{
		GotoState('StartUpAI','Idle');
	}

	function Landed( vector HitNormal )
	{
		SetPhysics(PHYS_Walking);
		GotoState('StartUpAI','Start');
	}

Begin:
	bInited = TRUE;
	bIsAttacking = FALSE;
	bBeenAttacked = FALSE;

	SetMovePhysics();

	if ( Physics == PHYS_Falling )
	{
//		sleep(0.01);
//		WaitForLanding();
		Goto('Idle');
	}

	Goto('Start');

Idle:
	if ( Base != None )
		Goto('Start');
	sleep(0.01);
	Goto('Idle');

Start:
	SetPhysics(PHYS_Walking);
	GotoState('StartupAI2','Begin');
}


//*****************************************************************************
//	ErrorState
//*****************************************************************************
// when an error occurs due to map conditions, pawn will end up in this state
State ErrorState
{
ignores	Tick,
		HearNoise,
		Bump,
		AnimEnd,
		Spawned,
//		Destroyed,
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
	plog("AI : ErrorState, Begin   :"$Self);

	Orders = Waiter;
	GotoState('Waiting','Begin');

SitIdle:
	sleep(0.5);
	Goto('KeepStill');

KeepStill:
	Goto('SitIdle');
}

//=====================================================================================================
//
//										Default
//										Values
//
//=====================================================================================================
