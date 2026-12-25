//=============================================================================
// CTV_AiPawn.
//=============================================================================

class CTV_AiPawn expands CTVE_Pawn
	abstract;

//=============================================================================
//
//	Resources
//
//=============================================================================
//#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Punches_SFX.uax	PACKAGE=Shared.DS9_Punches_SFX
//#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Screams3_SFX.uax	PACKAGE=Shared.DS9_Screams3_SFX

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================

// DEFUNCT
var				float			TimeBetweenAttacks; 	// seconds - modified by difficulty
var				name			TeamTag;				// DEFUNCT
var				enum			EAttackMind				// DEFUNCT
{
	ATTACKMIND_Defensive,								// pawn will take a defensive stance
	ATTACKMIND_Aggressive,								// pawn will take an aggressive stance
	ATTACKMIND_Suicidal,								// pawn is out if its mind, foolishly brave
	ATTACKMIND_Elusive,									// pawn will try and get out of there. guerilla tactics
	ATTACKMIND_Balanced									// pawn will try to best handle the situation
} AttackMinded;
var				enum			EMeleeAttackType
{
	MELEE_Punch,										// pawn will punch
	MELEE_Knife,										// pawn will knife you, ow .. ow .. blood .. ow
	MELEE_Kick,											// pawn will kick
	MELEE_Club,											// pawn will use a club
	MELEE_Batlath,										// pawn will use the Klingon Bat'Lath
	MELEE_Sword,										// pawn will use a sword
	MELEE_Bite,											// pawn will attempt to bite
	MELEE_Axe,											// pawn will attempt to axe you ( I'm coming to you )
	MELEE_GunButt										// pawn will use the butt of it's gun as a melee weapon
}	MeleeAttackType;

// animation modifiers
var 		class<carcass>	CarcassType;

// doubled Variable, attempt to remove
//var 			name				NextAnim;				// used in states with multiple, sequenced animations
//var			name				FallState;				// state to return to after transitioning into falling state
//var			name				FallLabel;				// label to return to after transition into falling state


// AI
var(AI)					float				TimeToSearch;

// TEAMWORK Variables
var(AI_TeamWork)		float				CallForHelpDistance;	// how far to call for help
var(AI_TeamWork)		bool				bRespondsToHelp;		// whether or not the pawn responds to help

// STARTUP Variables
var(AI_StartUp)			Name				StallAnim;				// anim to play while stalled waiting for player
var(AI_StartUp)			bool				bStallTillPlayer;		// whether or not to stall until player is in view

// COMBAT Variables
var(AI_Combat)			float				RunAwayHealth;			// the level of health which will trigger the pawns to runaway
var(AI_Combat)			float				ClosingRange;			// the range the pawn will use to determine if it is too far away from the enemy
var(AI_Combat)			float				PursuitTime;			// amount of time the pawn will pursue the player( defensive minded pawns )
var(AI_Combat)			float				DodgeSkill;				// how good the pawn is at dodging // 0..1, 1=best dodging ability
var(AI_Combat)			float				AbandonSniperRange;		// distance the pawn abondons being a sniper
var(AI_Combat)			bool				bResolute;				// if a pawn is hell bent on killing it's current target
var(AI_Combat)			float				AbandonGrenadierRange;	// distance the pawn abandons being a grenadier 

// GRENADECOMBAT Variables
var(AI_GrenadeCombat)	bool				bHasGrenadeAttack;		// Pawn can attack with a grenade
var(AI_GrenadeCombat)	float				GrenadeRefireRate;		// how long in between grenade attacks
var(AI_GrenadeCombat)	int					numGrenades;			// how many grenades the pawn has
var(AI_GrenadeCombat)	int					maxGrenadeRange;		// how far the grenade will travel
var(AI_GrenadeCombat)	int					minGrenadeRange;		// how far the grenade will travel
var(AI_GrenadeCombat)	float				GrenadeRate;			// how often the pawn will throw grenades

// MELEECOMBAT Variables
var(AI_MeleeCombat)		float				MeleeAttackRate;		// how much time must elapse between melee attacks

// RANGEDCOMBAT Variables
var(AI_RangedCombat)	class<actor>		RangedProjectile;		// what type of projectile weapon does this pawn have?
var(AI_RangedCombat)	class<weapon>		CurrentWeapon;			// determines what kind of weapon the AI Pawn has
var(AI_RangedCombat)	bool				bHasRangedAttack;		// can attack from beyond melee range
var(AI_RangedCombat)	bool				bMovingRangedAttack; 	// can perform ranged attack while moving
var(AI_RangedCombat)	float				ReFireRate;				// chance of shooting multiple times in one attack
var(AI_RangedCombat)	bool				bHasMatchingPhaseModulation;	// if the pawn can penetrate the Grigari Shields

// ORDERS Variables
var(AI_Orders)			float				GuardTime;				// used to determine how much time to spend in guard mode
var(AI_Orders)			bool				bUseCoverSpotTag;		// indicates whether a pawn should use it's cover spot tag
var(AI_Orders)			name				CoverSpotTag;			// indicates which coverspot to run to, must match the corresponding tag on a coverspot
var(AI_Orders)			name				PatrolPointTag;			// indicates the tag of the first patrolpoint, NavP.UserTag==Self.PatrolPointTag for determineing first patrol point
var(AI_Orders)			EOrders				AfterLeadOrders;		// orders after leading player
var(AI_Orders)			Name				PlayDeadAnim;			// animation to play in PlayDead state
var(AI_Orders)			Name				LeadPointTag;			// indicates first lead point to go to
var(AI_Orders)			float				LagDistance;			// distance, when the pawn is too close, when in following state
var(AI_Orders)			bool				bStayPut;				// pawns don't move when player bumps into them, primarily for ops and promenade

// MOVEMENT Variables
var(AI_Movement)		float				WalkingSpeed;			// walking speed of the pawn
var(AI_Movement)		float				RunningSpeed;			// running speed of the pawn
var(AI_Movement)		float				CrawlingSpeed;			// crawling speed of the pawn
var(AI_Movement)		float				SwimmingSpeed;			// swimming speed of the pawn
var(AI_Movement)		float				FlyingSpeed;			// flying speed of the pawn
var(AI_Movement)		float				JumpDifference;			// the height difference for leaping vs falling

// CLOAKING Variables
var(AI_Cloaking)		bool				bCloaks;				// whether or not the pawn can cloak
var						bool				bIsCloaked;				// whether or not the pawn is currently cloaked
var						Actor				CloakDevice;
var						class<Actor>		CloakDeviceClass;
var(AI_Cloaking)		float				MinCloakRange;			// the closest that a pawn will cloak
var						float				LastCloakTime;			// time that the cloaking effect was engaged
var						float				LastDeCloakTime;		// time that the cloaking effect was disengaged
var						float				MinCloakRate;			// frequency at which the actor can cloak
var						float				MaxCloakRange;			// closest distance a pawn will be cloaked


// Internal Helper/Debug Variables
var					name				OldNextState;			// utility variable for hoping between states
var					name				OldNextLabel;			// utility variable for hoping between states
var					name				LastState;				// utility variable to determine what the last state was
var					name				LastLabel;				// used internally to track where the code has been executing
var					int					x;						// temp loop counter
var					int					numCoverFireVec;		// which vector of the cover fire is to be used
var					int					LastRangeAttack;		// last type of ranged attack which took place
var					int					RoamPathNodeCounter;	// keeps track of which pathnodes have been tested
var					int					BadRoamCount;			// indicates the number of times a pawn failed to find a pathnode while roaming

var					CTV_CoverSpot		CoverSpotObject;		// CoverSpot object, the point the pawn is trying to get to
var					CTV_RunAwayPoint	RunAwayObject;			// RunAway Point, the point the pawn is trying to get to
var					CTV_GuardPoint		GuardPObject;			// the point the pawn is guarding

var					Actor				TempEnemy;				// Temp for special firing
var					Actor				SpecialTarget;			// special target

var					int					HitType;				// used by TakeHit State
const				HT_Normal			= 0;
const				HT_BigBack			= 1;
const				HT_BigForward		= 2;
const				HT_BigLeft			= 3;
const				HT_BigRight			= 4;
var					vector				CoverFireVectors[3];	// used by the cover fire state, holds the ahead, direct, and behind vectors
var					float				InitialPathNodeDistance;// default minimum distance a pawn has to be placed near a path node
var					float				numAttacks;				// number of times pawn has attacked without moving
var					NavigationPoint		NavPoints[10];			// temp array to store nav points
var					NavigationPoint		LastRoamPoint;			// last nav point that the pawn roamed to
var					int					LastRoamCount;			// how many times pawn went to last node
var					Actor				TargetedBy;				// the object which is targeted on me
var					Actor				StimObject;				// the object which is causing stimulus to the pawn
var					Actor				SearchObject;			// used by Searching
var					int					MeleeAttackCount;		// avoid "over-meleeing", only 1 or 2 melee attacks, then do something else

var					bool				bThreatening;			// causes the fire anim to be played but no projectile is launched when set
var					bool				bAtCoverSpot;			// whether or not the player is at the cover spot, used by defensivestance
var					bool				bTakenBigHit;			// if the pawn has taken a big hit and needs to get up afterwards
var					bool				bElectrocuted;			// if the pawn was electrocuted
var					bool				bSpecialGoal;			// used for lifts and movers
var					bool				bIsFalling;				// used by tact move
var					bool				bIsMoving;
var					bool				bDirectCharge;
var					bool				bCanCrouch;				// whether or not the pawn can crouch
var					bool				bInformed;				// used to stop chaining of help calls on npcs
var					bool				bIsGuarding;			// indicates that the pawn is set up to guard
var					bool				bHunted;				// indicates whether or not this pawn hunted
var					bool				bCompletedLeadSequence;	// whether or not the object finished it's lead sequence
var					CTV_LeadPoint		LastLeadPointReached;	// Last lead point in sequence that was reached

var					Vector				Extents;				// the size of the fired projectile
var					Vector				AltExtents;				// the size of the Alternative Fire projectile
var					Vector				AltProjectileSpeed;		// speed of the alternative projectile
var					bool				bAltFire;				// indicates whether to fire alt or not

var					float				PauseTime;				// time pawn started pausing
var					float				StartPursuitTime;		// time pursuit started
var					float				HuntStartTime;			// when the Pawn started to hunt
var					float				LastFireTime;			// Time when last projectile was fired
var					float				LastGrenadeTime;		// Time when last grenade was thrown
var					float				ScanPlayerTime;			// time the last scan for the player took place
var					float				ScanActorsTime;			// time when the last scan for actors took place
var					float				SearchTime;
var					float				LastDodgeTime;			// last time the pawn attempted to dodge
var					float				WaitTime;				// temp variable to keep track of how long a pawn is waiting
var					float				LastMeleeAttack;		// temp variable to keep track of when the last melee attack occurred

// Beam in Variables
var					actor				BeamInDevice;
var					class<actor>		BeamInDeviceClass;

// Hazard check variables
var					Actor				HazardObject;			// used by hazard checking states
var					float				HazardSearchRate;
var					float				HazardCheckTime;		// last time a hazard check occured
var					actor				HazardList[10];			// list of hazard objects...ie-> grenades, Mines, etc

// jumping variable
var					float				minJumpVelocityMod;		// modifier to set ground speed, to adjust jump velocity

// walking into forcefield handling variables
var					bool				bBlockedByForceField;	// The ForceField blocking me
var					Actor				BlockingField;			// ForceField impeding my progress

// card grabing variables
var					Actor				InvenInHand;			// pointer to the inven item when the pawn is holding the item in hand
var					float				WaitForCardGrabTime;

// begin teamwork -variables
var					bool				bIsLeader;				// if this pawn is the designated leader
var					bool				bIsUnderOrders;			// if the pawn is to carry out the orders of the leader
var					bool				bLeaderChosen;			// if a leader has been chosen
var					actor				Leader;					// the leader actor
var					actor				TroopsToCommand[10];	// an array holding pointers to the forces under this pawns command
var					name				OrdersState;			// state to go to when under orders from a leader
var					name				OrdersLabel;			// label to go to when under orders from a leader
// end teamwork

// used by the friendly AI
var					Actor				Phaser;				

var					float				CheckFriendlyTime;		// last time pawn checked on it's friends

// Sounds
//var				Sound				PainSounds[16];
//var				Sound				DeathSound;
//var				Sound				BodyFallSound;
var(SOUND)			float				PainSoundRadius;	// playback radius of sounds

//*****************************************************************************
//	Replication Information
//*****************************************************************************
replication
{
//<NOTE> will have to handle this in the future
}


//*****************************************************************************************************
//*****************************************************************************************************
//
//	Function Definitions
//
//*****************************************************************************************************
//*****************************************************************************************************

//*****************************************************************************
//	Dummy Functions
//*****************************************************************************
// All these need to be overwritten in the subclasses

//
//	General
//

//=============================================================================
// Animation Transition Functions
//=============================================================================
function TweenToCrouch( float tweentime )
{
	TweenAnim('Crouch', tweentime);
}

function TweenToCrouchTakeHit( float tweentime )
{
	TweenAnim('HitCrF1', tweentime );
}

function TweenToFighter(float tweentime)
{
	if ( AnimSequence == 'IdleReady1' || AnimSequence == 'IdleReadyLookR' || AnimSequence == 'IdleReadyLookL' || AnimSequence=='FireShldr')
	{
		return;
	}
	else if ( AnimSequence == 'BaseReady')
		return;
	else
		TweenAnim('BaseReady', tweentime);
}

function TweenToWaiting(float tweentime)
{
	TweenAnim('BaseRelax', tweentime);
}

function TweenToRunning(float tweentime)
{
	LoopAnim('RunF', -1.5/GroundSpeed,, 0.5);
}

function TweenToWalking(float tweentime)
{
	TweenAnim('WalkF', tweentime);
}

function TweenToStrafe(float tweentime)
{
	TweenAnim('RunL', tweentime);
}

function TweenToTurning( float tweentime )
{
	TweenAnim('TurnL', tweentime );
}

function TweenToTurnR( float tweentime )
{
	TweenAnim('TurnR', tweentime );
}

function TweenToTurnL( float tweentime )
{
	TweenAnim('TurnL', tweentime );
}

function TweenToShoulderAttack( float tweentime )
{
	TweenAnim('FireShldr', tweentime );
}

function TweenToTakeHit( float tweentime )
{
	TweenAnim('HitF1', tweentime );
}

function TweenToFalling()
{
	TweenAnim('Jump', 0.2);
}

function TweenToInAir( float Tweentime )
{
	TweenAnim('FallD', TweenTime );
}

function TweenToLanded( float Tweentime )
{
	TweenAnim('JumpLand', TweenTime );
}

function TweenToRunningAndFiring( float TweenTime )
{
	TweenAnim('FireRunF', TweenTime );
}

function TweenToPatrolStop( float TweenTime )
{
	TweenAnim('BaseRelax', TweenTime );	
}

//=============================================================================
//	Action Animation Functions
//=============================================================================
//******* Busy Anims
function PlayWorkingOnWall()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('ActivateWall', pRate, 0.08);
}

function PlayWorkingOnWallMulti()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('ActivateWallMulti', pRate, 0.08);
}

function PlayWorkingOnConsole()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('ActivateCon', pRate, 0.08);
}

function PlayWorkingOnConsoleMulti()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('ActivateConMulti', pRate, 0.08);
}

//******* Signaling Anims
function PlaySignal()
{
	if ( FRand() < 0.5 )
		PlaySignal1();
	else
		PlaySignal2();
}
function PlaySignal1()
{
	PlayAnim('Signal1', 1.8, 0.07);
}
function PlaySignal2()
{
	PlayAnim('Signal2', 1.8, 0.07);
}

//******* Personality Anims
function PlayConvNormal1()
{
	PlayAnim('CnvNormal1',1.0, 0.7);
}
function PlayConvNormal2()
{
	PlayAnim('CnvNormal2',1.0, 0.7);
}
function PlayConvUnsure()
{
	PlayAnim('CnvUnsure', 1.0, 0.7);
}
function PlayConvWTF1()
{
	PlayAnim('CnvWTF1', 1.0, 0.7);
}
function PlayConvPoint()
{
	PlayAnim('CnvPoint1', 1.0, 0.7);
}
function PlayConvNoWay()
{
	PlayAnim('CnvNoWay', 1.0, 0.7);
}
function PlayConvMad()
{
	PlayAnim('CnvMad1', 1.0, 0.7);
}

function PlayAlertedAnim()
{
//	local int Choice;
//
//	Choice = Rand(3);
//	
//	if ( Choice == 0 )
		PlayAnim('BaseReady',1.0, 0.05);
//	else if ( Choice == 1 )
//		PlayConvMad();
//	else
//		PlayConvWTF1();
}

//=============================================================================
//	Idle Animation Functions
//=============================================================================
function PlayPatrolStop()
{
	PlayAnim('BaseRelax', 2.0, 0.2);
}


//******* Idle Anims
function PlayWaiting()
{
	PlayIdleAnim();
}
function PlayIdleAnim()
{
	local float temp;

	temp = FRand();

	if ( temp <= 0.3 )
		PlayIdle1();
	else if ( temp <= 0.6 )
		PlayIdle2();
	else if ( temp <= 0.75)
		PlayIdleLook1();
	else
		PlayIdleLook2();
}
function PlayIdle1()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('Idle1', pRate, 0.1 );
}
function PlayIdle2()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('Idle1', pRate, 0.1 );
}
function PlayIdleLook1()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('IdleLookL', pRate, 0.1);
}
function PlayIdleLook2()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('IdleLookR', pRate, 0.1);
}


//******* Idle Agro Anims
function PlayWaitingAgro()
{
//	log("AnimSequnce =="$AnimSequence);
	if (( AnimSequence == 'FireShldr' ) || ( AnimSequence=='TurnLShldr' ) || ( AnimSequence =='TurnRShldr' ))
		return;
	PlayIdleAgro1();
}
function PlayIdleAgro()
{
	local float temp;

	temp = FRand();

	if ( Temp < 0.4 )
		PlayIdleAgro1();
	else if ( Temp < 0.8 )
		PlayIdleAgro2();
	else if ( Temp < 0.9 )
		PlayIdleAgroLook1();
	else
		PlayIdleAgroLook2();
}
function PlayIdleAgro1()
{
	PlayAnim('IdleReady1', 1.5, 0.1);
}
function PlayIdleAgro2()
{
	PlayAnim('IdleReady1', 1.5, 0.1);
}
function PlayIdleAgroLook1()
{
	PlayAnim('IdleReadyLookR', 1.5, 0.1);
}
function PlayIdleAgroLook2()
{
	PlayAnim('IdleReadyLookL', 1.5, 0.1);
}


//=============================================================================
//	Movement Animation Functions
//=============================================================================
//******* Turning Anims
function PlayTurnRight()
{
	if ( AnimSequence != 'FireShldr' )
		LoopAnim('TurnR', 1.0, 0.5);
	else
		LoopAnim('TurnRShldr', 1.0, 0.5);
}
function PlayTurnLeft()
{
	if ( AnimSequence != 'FireShldr' )
		LoopAnim('TurnL', 1.0, 0.5);
	else
		LoopAnim('TurnLShldr', 1.0, 0.5);
}


//******* Running Anims
function PlayRunning()
{
	local float speed;

	speed = StrafeAdjust();

	PlayAnim('RunF', Speed, 0.1 );
}
function LoopRunning()
{
	LoopAnim('RunF', 1.0, 0.1 );
}
function PlayFastStrafeleft()
{
	local float speed;

	Speed = StrafeAdjust();

//	if ( Speed > (-0.0001) )
//		TweenToFighter(0.1);
//	else
		PlayAnim('RunR', Speed, 0.1 );

//	LoopAnim('RunR', 1.0, 0.05, );
}
function PlayFastStraferight()
{
	local float speed;

	speed = StrafeAdjust();

//	if ( speed > (-0.0001) )
//		TweenToFighter(0.1);
//	else
		PlayAnim('RunL', StrafeAdjust(), 0.1 );

//	LoopAnim('RunL', 1.0, 0.05, );
}
function PlayRunningBackwards()
{
	LoopAnim('RunB', StrafeAdjust(), 0.1, );
}
function PlayStepRight()
{
	PlayAnim('RunL', StrafeAdjust(), 0.1 );
}
function PlayStepLeft()
{
	PlayAnim('RunR', StrafeAdjust(), 0.1 );
}


//******* Walking Anims
function LoopAgroWalk()
{
	LoopAnim('SneakF', 1.5, 0.1, );
}
function PlayWalking()
{
	LoopAnim('WalkF', 1.2, 0.1, 0.8);
}
function PlayWalkingBackwards()
{
	LoopAnim('WalkB', 1.2, 0.1, );
}


//******* Dodgeing Anims
function Playrollleft()
{
	PlayAnim('DodgeL', 1.3, 0.1);
//	PlayAnim('RollL', 1.0, 0.1);
}
function Playrollright()
{
	PlayAnim('DodgeR', 1.3, 0.1);
//	PlayAnim('RollR', 1.0, 0.1);
}
function PlayJumpLeft()
{
}
function PlayJumpRight()
{
}

//******* Jumping Anims
function PlayJumpForward()
{
	PlayLeap();
}
function PlayJumpDown()
{
	PlayAnim('Jump', 1.7, 0.1);
}
function PlayJumpUp()
{
	PlayAnim('Jump', 1.7, 0.1);
}
function PlayInAir()
{
	LoopAnim('FallD', 1.2, 0.1, 0.03);
}
function PlayLanding()
{
//	PlayAnim('JumpLand', 1.7, 0.05);
	PlayAnim('JumpLand', 1.0, 0.1);
}
function PlayLeap()
{
	PlayAnim('Leap', 1.2, 0.1);
}


//=============================================================================
//	Combat Animations
//=============================================================================
function PlayCrouch()
{
	PlayAnim('Crch', 1.0, 0.1);
}

function PlayrollrightFire()
{
	PlayAnim('DodgeR', 1.0, 0.1);
}
function PlayrollleftFire()
{
	PlayAnim('DodgeL', 1.0, 0.1);
}

//******* Ranged Attack Anims
function PlayRangedAttack()
{
 	PlayAnim('Fire', 1.3, 0.1);
}
function PlayCrouchRangedAttack()
{
	PlayAnim('FireCrch', 1.5, 0.09);
}
function PlayRunningAndFiring()
{
	PlayAnim('FireRunF', 1.3, 0.1);
}
function Playsidestepfireright()
{
	PlayAnim('FireRunL', 1.3, 0.1);
}
function PlaysidestepFireleft()
{
	PlayAnim('FireRunR', 1.3 ,0.1);
}
function PlayWalkBackAndFire()
{
	PlayAnim('FireRunB', 1.3, 0.1);
}
function PlayShoulderRangedAttack()
{
 	PlayAnim('FireShldr', 1.1, 0.1);
}



function PlayKick()
{
	PlayAnim('MelKickR', 1.7, 0.1);
}
function PlayMeleeKick()
{
	PlayAnim('MelKickR', 1.9, 0.1);
}

function PlayMeleeGunButt()
{
	PlayAnim('MelPnchR', 1.0, 0.1);
}


function PlayMeleeAttack(optional int AttackType)
{
	elog("AI : Dummy Function Call - PlayMeleeAttack");
//
// <Simon 00-05-09> Commented following line out because it was causing the Vorta to dissapear on occasion, rather
//                  than call ERROR() which destroys this actor immediately we should figure out how / why the vorta
//                  get here in the first place (obviously Vorta have no melee attack).
//
	ERROR("DUMMY FUNCTION CALL");
}

//******* Grenade Toss Anim
function PlayGrenadeThrowing()
{
	PlayAnim('Throw', 1.3, 0.1);
}

//=============================================================================
//	Get Hit Animations
//=============================================================================
//******* Big Hit Get Up Anims
function PlayBigHitBackUp()
{
//	PlayAnim('BlownUB', 1.35, 0.05);
	PlayAnim('BlownUF', 1.35, 0.05);
}

function PlayBigHitLeftUp()
{
	PlayAnim('BlownUL', 1.35, 0.05);
}

function PlayBigHitRightUp()
{
	PlayAnim('BlownUR', 1.35, 0.05);
}

function PlayBigHitForwardUp()
{
//	PlayAnim('BlownUF', 1.35, 0.05);
	PlayAnim('BlownUB', 1.35, 0.05);
}



//******* Big Hit Anims
function PlayBlownLeft()
{
	PlayAnim('BlownL', 1.3, 0.05);
}
function PlayBlownRight()
{
	PlayAnim('BlownR', 1.3, 0.05);
}
function PlayBlownBack()
{
//	PlayAnim('BlownB', 1.3, 0.05);
	PlayAnim('BlownF', 1.3, 0.05);
}
function PlayBlownForward()
{
//	PlayAnim('BlownF', 1.3, 0.05);
	PlayAnim('BlownB', 1.3, 0.05);
}



//******* Stomach Hits
function PlayGutHit(float tweentime)
{
	if ( FRand() < 0.5 )
		PlayGutHit1();
	else
		PlayGutHit2();
}
function PlayGutHit1()
{
	PlayAnim('HitStomach1',,0.05);
}
function PlayGutHit2()
{
	PlayAnim('HitStomach2',,0.05);
}


//******* Front Hits
function PlayFrontHit()
{
	if ( FRand() < 0.5 )
		PlayFrontHit1();
	else
		PlayFrontHit2();
}
function PlayFrontHit1()
{
	PlayAnim('Hit1F',, 0.05);
}
function PlayFrontHit2()
{
	PlayAnim('Hit2F',, 0.05);
}


//******* Back Hits
function PlayBackHit()
{
	if ( FRand() < 0.5 )
		PlayBackHit1();
	else
		PlayBackHit2();
}
function PlayBackHit1()
{
	PlayAnim('Hit2F',, 0.05);
}
function PlayBackHit2()
{
	PlayAnim('Hit2F',, 0.05);
}



//******* Left Hits
function PlayHitLeft()
{
	if ( FRand() < 0.5 )
		PlayHitLeft1();
	else
		PlayHitLeft2();
}
function PlayHitLeft1()
{
	PlayAnim('Hit1L',,0.05);
}
function PlayHitLeft2()
{
	PlayAnim('Hit2L',,0.05);
}



//******* Right Hits
function PlayHitRight()
{
	if ( FRand() < 0.5 )
		PlayHitRight1();
	else
		PlayHitRight2();
}
function PlayHitRight1()
{
	PlayAnim('Hit1R',,0.05);
}
function PlayHitRight2()
{
	PlayAnim('Hit2R',,0.05);
}



//******* Head Front Hits
function PlayHeadHitFront()
{
	if ( FRand() < 0.5 )
		PlayHeadHitFront1();
	else
		PlayHeadHitFront2();
}
function PlayHeadHitFront1()
{
	PlayAnim('HitHead1F',,0.05);
}
function PlayHeadHitFront2()
{
	PlayAnim('HitHead2F',,0.05);
}


//******* Head Back Hits
function PlayHeadHitBack()
{
	if ( FRand() < 0.5 )
		PlayHeadHitBack1();
	else
		PlayHeadHitBack2();
}
function PlayHeadHitBack1()
{
	PlayAnim('HitHead2B',,0.05);
}
function PlayHeadHitBack2()
{
	PlayAnim('HitHead1B',,0.05);
}


//******* Head Left Hits
function PlayHeadHitLeft()
{
	if ( FRand() < 0.5 )
		PlayHeadHitLeft1();
	else
		PlayHeadHitLeft2();
}
function PlayHeadHitLeft1()
{
	PlayAnim('HitHead2L',,0.05);
}
function PlayHeadHitLeft2()
{
	PlayAnim('HitHead1L',,0.05);
}


//******* Head Right Hits
function PlayHeadHitRight()
{
	if ( FRand() < 0.5 )
		PlayHeadHitRight1();
	else
		PlayHeadHitRight2();
}
function PlayHeadHitRight1()
{
	PlayAnim('HitHead2R',,0.05);
}
function PlayHeadHitRight2()
{
	PlayAnim('HitHead1R',,0.05);
}


//******* Crouch Hits
function PlayCrouchHit()
{
	if ( FRand() < 0.5 )
		PlayCrouchHit1();
	else
		PlayCrouchHit2();
}
function PlayCrouchHit1()
{
	PlayAnim('CrchHit1',,0.05);
}
function PlayCrouchHit2()
{
	PlayAnim('CrchHit2',,0.05);
}

function PlayCrouchHitFront()
{
	PlayCrouchHit();
}
function PlayCrouchHitBack()
{
	PlayCrouchHit();
}
function PlayCrouchHitLeft()
{
	PlayCrouchHit();
}
function PlayCrouchHitRight()
{
	PlayCrouchHit();
}


//******* Electrocution
function PlayElectrocutedFront()
{
	PlayAnim('ElecIdle', 2.2,0.05);
}
function PlayElectrocutedBack()
{
	PlayElectrocutedFront();
}
function PlayElectrocutedRight()
{
	PlayElectrocutedFront();
}
function PlayElectrocutedLeft()
{
	PlayElectrocutedFront();
}
function PlayElecrocutionCrouch()
{
	PlayAnim('ElecCrchIdle', 2.2,0.50);
}


//=============================================================================
// Death Animations
//=============================================================================

//******* Standing Deaths
function PlayBigDeath(name DamageType)
{
	PlayDeath();
}
function PlayHeadDeath(name DamageType)
{
	PlayDeath2();
}
function PlayLeftDeath(name DamageType)
{
	PlayDeath();
}
function PlayRightDeath(name DamageType)
{
	PlayDeath();
}
function PlayGutDeath(name DamageType)
{
	PlayDeath();
}
function PlayDeath()
{
	if ( GetAnimGroup(AnimSequence) == 'Ducking' )
		PlayCrouchDeath('Killed');
	else if ( !bBigHit && (FRand() < 0.5) )
		PlayDeath1();
	else
		PlayDeath2();
}
function PlayDeath1()
{
	PlayAnim('Death1',,0.1);
}
function PlayDeath2()
{
	PlayAnim('Death2',,0.1);
}


//******* Crouch Deaths
function PlayCrouchDeath(name DamageType)
{
		PlayCrouchDeath1();
}
function PlayCrouchDeath1()
{
	PlayAnim('CrchDeath1',,0.1);
}
//=============================================================================
//	General Dummy Functions
//=============================================================================
function ChooseLeader( float radius )
{
	elog("AI : Dummy Function Call - ChooseLeader");
//
// <Simon 00-05-09> Commented following line out because forcing actors to destroy themselves in this was isn't an
//                  appropriate solution to actors calling functions they shouldn't be & destroying themselves as a
//                  result, we really need to find the underlying problem that got us here in the first place &
//                  resolve it rather than have the character suddenly dissappear from the world.
// <Matt 09-27-00>  This IS the "Red Flag"  DO NOT REMOVE THIS!
//
	ERROR("DUMMY FUNCTION CALL");
}

//*****************************************************************************
//	Common Functions
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		PreBeginPlay
//	Purpose:		To set up starting conditions for a pawn prior to play
//	Parameters:		none
//	Return Val:		none
//	Date:			6/25/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PreBeginPlay()
{
	local int x;

	Super.PreBeginPlay();

	// get the cos of the pawns fov
	// do this at load, no reason to do it during game play
	peripCosFOV = Cos(( 0.5*( FOV*0.95 )*PI )/180);		// cosine of FOV withOUT peripheral vision

	// determine the point the pawn should runaway, based upon health
	if ( RunAwayHealth < 0 )
		RunAwayHealth = 0.3 * Self.Default.Health * FRand();

	bIsLeader = FALSE;
	bIsUnderOrders = FALSE;
	bTargeted = FALSE;
	LastMeleeAttack=0.0;
	WaitTime=0.0;

	ClearOutHazardList();
	ClearOutEnvironmentLists();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PostBeginPlay
//	Purpose:		To set up starting conditions for a pawn after begin play has been called
//	Parameters:		none
//	Return Val:		none
//	Date:			3/25/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PostBeginPlay()
{
	Super.PostBeginPlay();
	SpawnFloorShadow();
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckFalling
//	Purpose:		Crude, quick way to double check fall event
//	Parameters:		bool,	Whether a real fall or not
//	Return Val:		none
//	Date:			7/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CheckFalling()
{
	local vector HitLocation, HitNormal, bottomPoint, MaxFallPoint;
	local actor  HitActor;

	bottomPoint = Self.Location;
	bottomPoint.Z -=CollisionHeight;
	MaxFallPoint = BottomPoint;
	MaxFallPoint.Z -= 512;

	HitActor = Trace(HitLocation, HitNormal, bottomPoint, MaxFallPoint);

	if ( HitActor == None )
		return(TRUE);
	
	if ( HitActor.IsA('LevelInfo') )
	{
		if ( VSize(HitLocation - bottomPoint) < 50 )
			return(FALSE);
		else
			return(TRUE);
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		HandeCloakDevice
//	Purpose:		Global way of handling cloaking effects
//	Parameters:		bool,	Whether to cloak or not
//	Return Val:		none
//	Date:			3/20/00
//	Version:		1.0
//  NOTE:			if cloak==true, actor want to use the cloak device
//					if cloak==false, actor wants to decloak
////////////////////////////////////////////////////////////////////////////////////
function bool HandleCloakingDevice( bool Cloak )
{
	
	slog("AI : HandleCloakingDevice( "$Cloak$" )   :"$Self);

	if ( !bCloaks )
		return(TRUE);

	if ( Cloak )
	{
		if ( !bIsCloaked && (VSize(Enemy.Location - Location) > MinCloakRange) && (LastDeCloakTime+MinCloakRate<Level.TimeSeconds))
		{
			LastCloakTime = Level.TimeSeconds;
			CloakDevice.Cloak();
			bIsCloaked = TRUE;
			return(TRUE);				// successful
		}
	}
	else
	{
		if ( bIsCloaked && (LastCloakTime+2.0 < Level.TimeSeconds) )
		{
			LastDeCloakTime = Level.TimeSeconds;
			CloakDevice.UnCloak();
			bIsCloaked = FALSE;
			return(TRUE);				// successful
		}
	}

	slog("AI : HandleCloakingDevice() - returned false   :"$Self);
	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineProjectileExtents
//	Purpose:		Global way of handling which type of firing the NPC will do (ie-> alt fire or reg)
//	Parameters:		none
//	Return Val:		Vector, the extents of the projectile
//	Date:			4/20/00
//	Version:		1.0
//	NOTE:			This must be overridden in each of the subclasses, it is class dependent
////////////////////////////////////////////////////////////////////////////////////
function vector DetermineProjectileExtents()
{
	elog("AI : DetermineProjectileExtents - Dummy Function Call ");

	return( Extents );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanIAltFire
//	Purpose:		Global way of handling which type of firing the NPC will do (ie-> alt fire or reg)
//	Parameters:		none
//	Return Val:		bool, T/F
//	Date:			7/19/00
//	Version:		1.0
//	NOTE:			This must be overridden in each of the subclasses, it is class dependent
////////////////////////////////////////////////////////////////////////////////////
function bool CanIAltFire()
{
	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanFirePrimary
//	Purpose:		Determines if pawn should fire primary, when determining ranged attack method
//	Parameters:		none
//	Return Val:		bool, if can use Primary
//	Date:			10/29/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanFirePrimary()
{
	return(TRUE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanRunAndFire
//	Purpose:		Global way of handling whether or not a NPC can run and fire
//	Parameters:		bool,	Whether to fire or not
//	Return Val:		none
//	Date:			3/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanRunAndFire()
{
	local float angle;

	// least expensive tests to most expensive tests
	
	// still valid enemy?
	if ( !ValidEnemy() )
		return(FALSE);

	// has to have a moving attack
	if ( !bMovingRangedAttack )
		return(FALSE);

	// can I fire?
	if ( (LastFireTime + RefireRate + Frand() ) > Level.TimeSeconds )
		return(FALSE);

	// is the enemy within the correct angle - make sure enemy is in front and almost directly ahead
	angle = Vector(Self.Rotation) dot Normal( Enemy.Location - Self.Location);
//	if ( angle < 0.85 && angle > 0.0 )
	if ( angle < 0.85 )
		return(FALSE);

	// do I have a shot?
	if ( !CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents()) )
		return(FALSE);

	// do I cloak?  if so, gotta uncloak
	if ( bCloaks && bIsCloaked )
	{
		HandleCloakingDevice(FALSE);
		return(FALSE);
	}

	// all good
	return(TRUE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ClearAhead
//	Purpose:		Global way of determining if the pawn can move forward
//	Parameters:		none,	
//	Return Val:		bool,	true to indicate "ok to move forward"
//	Date:			5/17/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool ClearAhead()
{
	local Actor		HitActor;
	local Vector	HitLocation, HitNormal, Extents;

	if ( MoveTarget == None )
		return(TRUE);

	Extents.X = Self.CollisionRadius;
	Extents.Y = Self.CollisionRadius;
	Extents.Z = Self.CollisionHeight;
	HitActor = Trace(HitLocation, HitNormal, MoveTarget.Location, Self.Location,, Extents);
	if ( HitActor != None )
	{
//			if ( ( HitActor.IsA('Pawn') || HitActor.IsA('LevelInfo') ) && (VSize(HitLocation - Self.Location) < 96) )
		if ( HitActor.IsA('Pawn') && (VSize(HitLocation - Self.Location) < 96) )
		{
			return( FALSE );
		}				
	}
	return( TRUE );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		TestRetreat
//	Purpose:		Global way of determining if the pawn can move back
//	Parameters:		none,	
//	Return Val:		bool,	true to indicate "ok to back up"
//	Date:			5/17/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool TestRetreat()
{
	local Actor		HitActor;
	local vector	HitLocation, HitNormal;
	local vector	Extents;

	Extents.X = Self.CollisionRadius;
	Extents.Y = Self.CollisionRadius;
	Extents.Z = Self.CollisionHeight;
	HitActor  = Trace(HitLocation, HitNormal, Location+Vector(Rotation)*-96, Location, ,Extents);	//96 = 6feet
	if ( HitActor == None )
	{
		if ( PointReachable(Location+Vector(Rotation)*-96) )
			Return(TRUE);
		else
			Return(FALSE);
	}
	else
		Return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		BumpDirection
//	Purpose:		Global way of determining if the pawn can move forward
//	Parameters:		none,	
//	Return Val:		bool,	returns TRUE if bumped into, FALSE if other bumped into
//	Date:			7/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool BumpDirection( Actor Other )
{
	local vector CheckPoint;

	CheckPoint = Self.Location + Vector( Self.Rotation * 92 );
	if ( VSize(CheckPoint - Self.Location) < VSize(CheckPoint - Other.Location) )
		return(TRUE);
	else
		return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineJumpType
//	Purpose:		Global way of handling which type of jump to make
//	Parameters:		none,	
//	Return Val:		bool,	true for a leap, false for a fall
//	Date:			3/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool DetermineJumpType()
{
	if ( Destination.Z >= (Self.Location.Z-JumpDifference) )
		return(TRUE);
	else
		return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineRunType
//	Purpose:		Global way of handling which run anim to play
//	Parameters:		actor,	the object to face
//					vector, the location this object is moving
//	Return Val:		bool,	Whether to strafe or not
//	Date:			3/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool DetermineRunType(Actor LookingAt, Vector DestObj)
{
	local Vector	T1, T2;
	local float		result;
	local float		DistToEnemy;
	
	// adjust run type based upon distance as well, cuts down on strafing
	DistToEnemy = VSize(Enemy.Location - Location);
	if ( DistToEnemy > 512 )
		return( TRUE );

	T1 = Location - Location;
	T2 = LookingAt.Location - Location;

	result = Normal(T1) dot Normal(T2);

	if ( result < RunningCosFOV )
		return(FALSE);
	else
		return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		SetMoveTarget
//	Purpose:		Searches RouteCache for final entry and sets that as OrderObject
//	Parameters:		none
//	Return Val:		bool, T if found a node in RouteCache, false otherwise
//	Date:			10/15/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool SetMoveTarget()
{
	local int x;
	local NavigationPoint LastPoint;

	for ( x = 0; x<16; x++ )
	{
		if ( RouteCache[x] != None )
			LastPoint = RouteCache[x];
		
		if ( RouteCache[x] == None || x == 15 )
		{
			MoveTarget = RouteCache[0];	// set move target here so that findpathToward already has a start and end anchor
			Destination = MoveTarget.Location;
			OrderObject = LastPoint;
			DupMoveTarget = OrderObject;
			return( TRUE );
		}
	}
	slog("AI : SetMoveTarget() - Unable to find anything in the routecache  :"$Self);
	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		FootStep
//	Purpose:		Global way of playing back footsteps for all pawns
//	Parameters:		none
//	Return Val:		none
//	Date:			4/21/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function FootStep()
{
	if ( GetAnimGroup(AnimSequence) == 'Running' )
		PlayFoleySound( FS_FootStepRun, 1.2 + Frand() * 0.2 );
	else
		PlayFoleySound( FS_FootStepWalk, 1.2 + Frand() * 0.2 );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlayBodyFall
//	Purpose:		Global way of playing back bodyfalls for all pawns
//	Parameters:		none
//	Return Val:		none
//	Date:			9/18/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PlayBodyFall()
{
	if ( !bWasDisintigrated)
		PlayFoleySound( FS_BodyFall, 1.0 );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		StrafeAdjust
//	Purpose:		Global way of handling animation playback rate for running
//	Parameters:		none
//	Return Val:		float,	speed animation should be played back
//	Date:			3/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function float StrafeAdjust()
{
	local vector Focus2D, Loc2D, Dest2D;
	local float strafemag;

//	Focus2D = Focus;
//	Focus2D = Enemy.Location;
//	Focus2D.Z = 0;
//	Loc2D = Location;
//	Loc2D.Z = 0;
//	Dest2D = Destination;
//	Dest2D.Z = 0;
//	strafeMag = Abs( Normal(Focus2D - Loc2D) dot Normal(Dest2D - Loc2D) );

//	return ((strafeMag - 2.0)/GroundSpeed);

	strafeMag = VSize(Velocity)/GroundSpeed;
	if ( StrafeMag < 0.7 )
		StrafeMag = 0.7;

	return( StrafeMag );
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreateCard
//	Purpose:		Handles giving the player self carried inven
//	Parameters:		none
//	Date:			10/03/00
//	Version:		1.0
//	NOTE:			Dummy function, should be overriden in classes that perform this action
////////////////////////////////////////////////////////////////////////////////////
function CreateCard()
{
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		HoldCard
//	Purpose:		Handles giving the player self carried inven
//	Parameters:		none
//	Date:			10/03/00
//	Version:		1.0
//	NOTE:			Dummy function, should be overriden in classes that perform this action
////////////////////////////////////////////////////////////////////////////////////
function HoldCard()
{
}


//*****************************************************************************
//	Events
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ForceFieldDown
//	Purpose:		Called by ForceField when it comes down
//	Parameters:		actor,  the forcefield coming down
//	Return Val:		none
//	Date:			8/3/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ForceFieldDown( Actor FF )
{
	slog("ForceFieldDown :"$FF$"   "$BlockingField$"  :"$Self);

	// make sure it's my forcefield
	if ( FF == BlockingField )
		bBlockedByForceField = FALSE;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ShotAt
//	Purpose:		Global way of handling incoming projectiles
//	Parameters:		actor,  the instigator of the shot
//	Return Val:		none
//	Date:			4/12/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ShotAt( actor TargetedBy )
{
	local float DistToTargetedBy;

	if ( Health <= 0 )
		return;

	if ( TargetedBy == None )
		return;

	if ( LastDodgeTime + 2 > Level.TimeSeconds )
		return;

	DistToTargetedBy = VSize(TargetedBy.Location - Location);

	// the projectile is pretty far away, or not too close
	if ( DistToTargetedBy > 2048 || DistToTargetedBy < 256 )
		return;

	// modify behavior based upon skill
	if ( FRand() < DodgeSkill )
		GotoState('Dodge','Begin');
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

	slog("AI : HearNoise() - Instigator="$Instigator$"   Instigator.Owner="$Instigator.Owner);

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;
	
	if ( Instigator.IsA('Hud') ||
		 Instigator.Owner.IsA('Hud') ||
		 Instigator.Owner.IsA('DS9_TurretGunController') ||
		 Instigator.IsA('DS9_TurretGunController')
	   )
		return;

	// If I'm in the process of dying, I can't hear sounds
	if ( Self.IsInState('Dying') || !bInited || Self.Health <= 0)
		return;

	if ( CheckFOV(self.Location, Self.Rotation, Instigator, SightRadius, cosFOV, outVect) > 0.0 )
		inView = TRUE;
	else
		inView = FALSE;

	if ( Instigator.IsA('Weapon') )
	{
		if ( Instigator.Owner == None )
			return;
		AddStimulus(STIM_Projectile);                       // <Simon 00-09-13> Should there be a STIM_Weapon ?
		if ( !InView )
		{
			slog("AI : HearNoise() - StimWeapon");
    	    SearchObject = Instigator.Owner;
			GotoState('Searching','Begin');
			return;
		}
		else
		{
			slog("AI : HearNoise() - StimWeapon, InView");
   			AddToActorList2(Instigator.Owner, FALSE);
			CheckEnvironment();
			return;
		}
	}
	else if ( Instigator.IsA('Projectile') )
	{
		if ( Instigator.Owner == None )
			return;
		AddStimulus(STIM_Projectile);
		if ( !InView )
		{
			slog("AI : HearNoise() - StimProjectile");

            if(Instigator.Owner.IsA('DS9_Weapon') && Instigator.Owner.Owner != None)
    			SearchObject = Instigator.Owner.Owner;
            else
	    		SearchObject = Instigator.Owner;

			GotoState('Searching','Begin');
			return;
		}
		else
		{
			slog("AI : HearNoise() - StimProjectile, InView");

            if(Instigator.Owner.IsA('DS9_Weapon') && Instigator.Owner.Owner != None)
	    		AddToActorList2(Instigator.Owner.Owner, FALSE);
            else
    			AddToActorList2(Instigator.Owner, FALSE);
			CheckEnvironment();
			return;
		}
	}
	else if ( Instigator.IsA('PlayerPawn') )
	{
		AddStimulus(STIM_Player);
		if ( !InView )
		{
			slog("AI : HearNoise() - StimPlayer");
			SearchObject = Instigator;
			GotoState('Searching','Begin');
			return;
		}
		else
		{
			slog("AI : HearNoise() - StimPlayer, InView");
			AddToActorList2(Instigator, FALSE);
			CheckEnvironment();
			return;
		}
	}
	else if ( Instigator.IsA('Effect') )
	{
		if ( Instigator.Owner == None )
			return;
		slog("AI : HearNoise() - StimExplosion");
		AddStimulus(STIM_Explosion);
		SearchObject = Instigator.Owner;
		GotoState('Searching','Begin');
		return;
	}
	else
	{
		slog("AI : HearNoise() - UnKnown");
		AddStimulus(STIM_Sound);
//		SearchObject = Instigator.Owner;
//		GotoState('Searching','Begin');
		return;
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		LostChild
//	Purpose:		Global way of handling losing children objects, when children are
//					destroyed or set to a new owner
//	Parameters:		Actor,	The object that was just lost
//	Return Val:		none
//	Date:			1/16/00
//	Version:		1.0
//	Note:			Being used as a stimulus check for projectiles, to determine
//					if they hit thier target or not
////////////////////////////////////////////////////////////////////////////////////
Event LostChild( Actor Other )
{
	if ( Other.IsA('Projectile') )
	{
		slog("AI : LostChild() - HitActor ="$Projectile(Other).HitActor$"  StimLevel ="$StimLevel$"  Projecilte ="$Other);
		if ( Projectile(Other).HitActor == Enemy )
			AddStimulus(STIM_HitEnemy);
		else
			AddStimulus(STIM_Missed);
	}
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

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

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


////////////////////////////////////////////////////////////////////////////////////
//	Function:		Tick
//	Purpose:		Global way of handling Tick event
//	Parameters:		Float,	the amount of time passing since the last tick call
//	Return Val:		none
//	Date:			3/22/00
//	Version:		1.0
//	Note:			Non-Agro Tick event
////////////////////////////////////////////////////////////////////////////////////
Event Tick( float DeltaTime )
{
	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	if ( Physics==PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping' )
		return;

	ScanForActors();
	if ( FRand() < Alertness )
		CheckEnvironment();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		MayFall
//	Purpose:		Allows a pawn to determine if it would like to junp prior to jump
//	Parameters:		none
//	Return Val:		none
//	Date:			8/05/00
//	Version:		1.0
//	Note			MayFall() called by engine physics if walking and bCanJump, and
//					is about to go off a ledge.  Pawn has opportunity (by setting
//					bCanJump to false) to avoid fall
////////////////////////////////////////////////////////////////////////////////////
function MayFall()
{
	bCanJump = TRUE;
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		Bump
//	Purpose:		Global way of handling Bump event
//	Parameters:		Actor,	the actor which bumped into
//	Return Val:		none
//	Date:			7/12/00
//	Version:		1.0
//	Note:			Non-Agro Bump Event
////////////////////////////////////////////////////////////////////////////////////
Function Bump( Actor Other )
{
	local vector VelDir, OtherDir;
	local float speed;

	if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
		return;

	if ( IsActorAnEnemy(Other) && !IsInState('Sequence') )
	{
		AddToEnemyList(Other);
		Enemy = Pawn(Other);
		GotoState('Acquisition','Begin');
	}
	else if ( Other.IsA('Pawn') )
	{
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
		Disable('Bump');
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ClearOutHazardList
//	Purpose:		Clears the Hazard List
//	Parameters:		None
//	Return Val:		None
//	Date:			10/01/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ClearOutHazardList()
{
	local int x;
	
	for ( x = 0; x < 10; x++ )
		HazardList[x] = None;
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AddToHazardList
//	Purpose:		Add's hazard objects to pawns list of things to avoid, ie=> grenades, etc
//	Parameters:		Actor, ItemToAdd - What to add to the hazard list
//	Return Val:		none
//	Date:			10/01/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function AddToHazardList( Actor ItemToAdd )
{
	local int x;
	
	for ( x = 0; x < 10; x++ )
	{
		if ( HazardList[x] == ItemToAdd )
		{
			slog("AI : AddToHazardList() - Object already exits on list "$ItemToAdd$"   :"$Self);
			return;
		}
		if ( HazardList[x] == None )
		{
			slog("AI : AddToHazardList() - added "$ItemToAdd$" to position "$x$"   :"$Self);
			HazardList[x] = ItemToAdd;
			return;
		}
	}

	slog("AI : AddToHazardList() - No Room in list -"$ItemToAdd$"   :"$Self);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		RemoveFromHazardList
//	Purpose:		Remove's hazard objects from pawns list of things to avoid, ie=> grenades, etc
//	Parameters:		Actor, ItemToRemove - What to remove from the hazard list
//	Return Val:		none
//	Date:			10/01/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function RemoveFromHazardList( Actor ItemToRemove )
{
	local int x;

	for ( x = 0; x < 10; x++ )
	{
		if ( HazardList[x] == ItemToRemove )
		{
			slog("AI : RemoveFromHazardList() - Removed "$ItemToRemove$" to position "$x$"   :"$Self);
			HazardList[x] = None;
			return;
		}
	}

//	elog("AI : RemoveFromHazardList() - Item not found in list -"$ItemToRemove$"   :"$Self);
//	for ( x = 0; x < 10; x++ )
//		elog("AI : RemoveFromHazardList() - HazardList["$x$"] = "$HazardList[x]);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeDamage
//	Purpose:		Determines if this damage type can damage this pawn type
//	Parameters:		Name - DamageType,   the type of damage potentially taken
//	Return Val:		Bool,  if this pawn can be damaged by this type of damage
//	Date:			7/28/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeDamage( Name DamageType, Actor InstigatedBy )
{
	return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeMomentumChange
//	Purpose:		Determines if this damage type can cause a momentum change
//	Parameters:		Name - DamageType,   the type of damage potentially taken
//	Return Val:		Bool,  if this pawn's momentum can be affected by this damage type
//	Date:			7/28/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeMomentumChange( Name DamageType )
{
	return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		TakeDamage
//	Purpose:		Non-Agro Damage Handler
//	Parameters:		Damage - The amount of damage taken
//					Pawn - The Instigator of the damage
//					HitLocation - Where the damage occurred
//					Momentum - the amount of momentum incurred by the damage
//					DamageType - what caused the damage
//	Return Val:		none
//	Date:			8/01/00
//	Version:		1.0
//	Note:			Non-Agro TakeDamage Event
////////////////////////////////////////////////////////////////////////////////////
function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
						Vector momentum, name damageType)
{
	slog("AI : TakeDamage : InstigatedBy = "$InstigatedBy);


	SearchObject = InstigatedBy;
	if ( IsActorAnEnemy(InstigatedBy) )
	{
		NextState = 'Searching';
		NextLabel = 'Begin';
	}
	else if ( InstigatedBy.IsA('PlayerPawn') && bInterrogates )
	{
		bInterrogates = FALSE;
		NextState = 'Searching';
		NextLabel = 'Begin';
	}
	else
	{
		NextState = 'Searching';
		NextLabel = 'SeekCover';				
	}

	// if this damage type can't hurt, don't take damage, but react
	if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		Damage = 0;

	PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
}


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
	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	if ( Self.Health <= 0 )
		return;

	if ( (Other != None) && Other.IsA('PlayerPawn') && (!Self.IsInState('Dying') && !Self.IsInState('Dead')) )
		GotoState('KilledPlayer','Begin');
}

//*****************************************************************************
//	Helper Functions
//*****************************************************************************


//*****************************************************************************
//	Team Combat Functions
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsThisFriendlyFightingSameEnemyAsMe
//	Purpose:		To Determine if a friendly( same class, etc ) is fighting the same
//					thing that I am
//	Parameters:		Pawn, the pawn to be checked on
//	Return Val:		bool,  whether or not it is fighting what I am fighting
//	Date:			8/3/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsThisFriendlyFightingSameEnemyAsMe( Pawn Friend )
{
	if ( Friend.Enemy == Enemy )
		return( TRUE );
	else
		return( FALSE );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AreThereFriendliesNearby
//	Purpose:		To determine the number of friendlies in my vicinity( at least visible to me )
//	Parameters:		no
//	Return Val:		int,  the number of friendlies nearby
//	Date:			8/3/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function int AreThereFriendliesNearby()
{
	local int numFriendlies;
	local actor A;
	local ActorListEntry aLE;

	numFriendlies = 0;

	ForEach ListActors( class'Actor', A, aLE, self )
	{
		if ( CTV_AiPawn(aLE.Item).RaceType == Self.RaceType )
			numFriendlies++;
	}

	return( numFriendlies );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		AlertMyFriendsToSearch
//	Purpose:		To alert any friendlies, nearby to start searching
//	Parameters:		none
//	Return Val:		none
//	Date:			7/21/00
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function AlertMyFriendsToSearch()
{
	local pawn Next;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	Next = Level.PawnList;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') && (CTV_AiPawn(Next).RaceType == Self.RaceType) && (Next!=Self) && (Next.Health>0) && !Next.IsInState('ShutDown') )	// is it a buddy of mine and not myself
		{
			if ( VSize(Next.Location - Location) < CallForHelpDistance )	// are they in range to hear my pleas
			{
				if ( !CTV_AiPawn(Next).bIsAttacking && CTV_AiPawn(Next).bRespondsToHelp )
				{
					slog("AI : AlertMyFriends() - Telling "$Next$"  to search   :"$Self);
					CTV_AiPawn(Next).bInformed = TRUE;				// stop chaining
					CTV_AiPawn(Next).SearchObject = SearchObject;					// set my enemy as thier enemy, work together to kill
					Next.GotoState('Searching','Begin');
				}
			}
		}
		Next = Next.NextPawn;
	}

}

function AlertAIPawns( float CallForHelpDistance )
{
	local pawn Next;

	Next = Level.PawnList;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') )
		if ( Next.Health > 0 )
		if ( Next != Self ) 
		if ( !Next.IsInState('ShutDown') )
		if ( !Next.IsA('DS9_ObsidianOrderScientist') )
		if ( !Next.IsA('DS9_Vorta') )
		if ( CTV_AiPawn(Next).bRespondsToHelp )
		if ( !CTV_AiPawn(Next).bIsAttacking )
		if ( VSize(Next.Location - Self.Location) < CallForHelpDistance )
		{
			CTV_AiPawn(Next).bInformed = TRUE;				// stop chaining
			CTV_AiPawn(Next).Orders = Hunter;					// set my enemy as thier enemy, work together to kill
			Next.GotoState('Hunting','Begin');
		}
		Next = Next.NextPawn;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		AlertMyFriends
//	Purpose:		To alert any friendly NPC's to come to my aid, my being the pawn
//	Parameters:		none
//	Return Val:		none
//	Date:			8/6/99
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function AlertMyFriends()
{
	local pawn Next;

	Next = Level.PawnList;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') && (CTV_AiPawn(Next).RaceType == Self.RaceType) && (Next!=Self) && (Next.Health>0) && !Next.IsInState('ShutDown') )	// is it a buddy of mine and not myself
		{
			if ( VSize(Next.Location - Location) < CallForHelpDistance )	// are they in range to hear my pleas
			{
				if ( !CTV_AiPawn(Next).bIsAttacking && CTV_AiPawn(Next).bRespondsToHelp )
				{
					if ( ( CTV_AiPawn(Next).bInterrogates && CTV_AiPawn(Next).bCanAttackPlayer && Self.Enemy.IsA('PlayerPawn') ) || CTV_AiPawn(Next).IsActorAnEnemy(Enemy) )
					{
						slog("AI : AlertMyFriends() - Telling "$Next$"  to attack   :"$Self);
						CTV_AiPawn(Next).bInformed = TRUE;	// stop chaining
						Next.Enemy = Enemy;					// set my enemy as thier enemy, work together to kill
						Next.AddToEnemyList( Self.Enemy );	// add my enemy to thier list
						Next.GotoState('Acquisition','Begin');
					}
				}
			}
		}
		Next = Next.NextPawn;
	}

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CowerCallForHelp
//	Purpose:		When Pawns which cower, are cowering, they need to send out a 
//					message to any other pawns which should take notice and assist
//	Parameters:		none
//	Return Val:		none
//	Date:			11/4/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CowerCallForHelp()
{
	local pawn Next;

	Next = Level.PawnList;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	While ( Next != None )
	{
		if ( Next != Self && Next.IsA('CTV_AiPawn') && CTV_AiPawn(Next).bRespondsToHelp )
		if ( CTV_AiPawn(Next).RaceType == Self.RaceType )
		if ( Next.Health > 0 )
		if ( VSize(Next.Location - Self.Location) < CallForHelpDistance )
		if ( !CTV_AiPawn(Next).bIsAttacking )
		if ( !Next.IsInState('Frozen') && !Next.IsInState('ShutDown') && !Next.IsInState('Cowering') && !Next.IsInState('Surrender') )
		if ( !Next.IsInState('GiveInventory') && !Next.IsInState('FacePlayer') && !Next.IsInState('Sequence') && !Next.IsInState('LeadPlayer') )
		if ( !Next.IsInState('FollowPlayer') && ( Enemy.IsA('PlayerPawn') || CTV_AiPawn(Next).IsActorAnEnemy(Enemy) ) )
		{
			slog("AI : CowerCallForHelp() - Telling "$Next$" to attack   :"$Self);
			CTV_AiPawn(Next).bInformed = TRUE;	// stop chaining
			Next.Enemy = Enemy;
			Next.AddToEnemyList( Enemy );
			Next.GotoState('Acquisition','Begin');
		}
		Next = Next.NextPawn;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsThereALeader
//	Purpose:		Determines who should be the leader
//	Parameters:		none
//	Return Val:		bool,  whether or not a leader is around or
//	Date:			8/4/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsThereALeader()
{
	return ( bIsLeader || bLeaderChosen );
}



// removes obsolete actors from list
// indicates whether or not space was cleared
function bool PurgeTroopsList()
{
}

// adds to the list of troops under the pawns command
function bool AddToTroopsList( actor newGrunt )
{
	local int x;

	for ( x = 0; x < 10; x++ )
	{
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DistributeOrders
//	Purpose:		Gives the pawns under the leadership of this pawn instructions
//	Parameters:		none
//	Return Val:		none
//	Date:			8/12/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool DistributeOrders()
{
	Local Actor A;
	Local EnemyListEntry eLE;
	Local int EnemyCount;
	Local int ChoosenAlly;
	Local int NumEntries;
	Local int x;

	if ( !ValidEnemy() )	// make sure there is a valid enemy
		return(FALSE);

	EnemyCount = 0;
	ChoosenAlly = 0;
	NumEntries = 0;

	// only give orders occasionally
	if ( FRand() < 0.30 )	
	{
		//BroadCastMessage("Decided to give an order");
		foreach EnemyActors( class'Actor', A, eLE, Enemy )
		{
			EnemyCount++;
			if ( eLE.Item != None && eLE.Item.IsA('DS9_PawnAI') && eLE.Item!=Self)
			{
				// make sure that the pawn is attacking and not already under orders
				if ( (CTV_AiPawn(eLE.Item).bIsAttacking) && (!CTV_AiPawn(eLE.Item).bIsUnderOrders) && (bRespondsToHelp) )
				{
					CTV_AiPawn(eLE.Item).OrdersState = 'Charging';
					CTV_AiPawn(eLE.Item).OrdersLabel = 'Begin';
					CTV_AiPawn(eLE.Item).bIsUnderOrders = TRUE;

					//BroadCastMessage("Decided that "$eLE.Item$" will Charge");
					//plog("Decided that "$Enemy.EnemyList[EnemyCount].Item$" will Charge");

					return(TRUE);
				}
			}
		}
	}

	return(FALSE);
}


//**********************************************************
//		AWARNESS FUNCTIONS
//**********************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsThereAnEnemy
//	Purpose:		Places objects into the Enemies List if there are enemies
//	Parameters:		none
//	Return Val:		bool,  whether or not an enemy was set
//	Date:			8/4/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsThereAnEnemy()
{
	local actor				A;
	local ActorListEntry	aLE;
	local EnemyListEntry	eLE;
	local bool				bAlreadyInList;
	local bool				bIsThereAnEnemy;
	local bool				bInterrogate;

	bInterrogate = FALSE;

	foreach ListActors( class'actor', A, aLE, self )
	{
//		slog("AI : IsThereAnEnemy() - ActorList[x] ="$aLE.Item);

		bIsThereAnEnemy = FALSE;
		
		if ( aLE.Item != None )
		{
			if ( IsActorAnEnemy(aLE.Item) )
			{
				AddToEnemyList(aLE.Item);
				if ( aLE.Item.IsA('PlayerPawn') )
				{
					AddStimulus(STIM_Player);
				}
				else if ( aLE.Item.Class == Hated )
				{
					AddStimulus(STIM_Hated);
				}
				else
					AddStimulus(STIM_Threat);

				bEnemyFound = TRUE;
				bIsThereAnEnemy = TRUE;
			}

			if ( bIsThereAnEnemy && (aLE.Item!=None) )
			{
				NextState = 'Acquisition';
				NextLabel = 'Begin';
				AddToEnemyList(aLE.Item);					// add enemy to my enemy list
				Pawn(aLE.Item).AddToEnemyList(Self);		// add myself to enemies enemy list
			}
		}
	}
	
	return(bEnemyFound);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseEnemy
//	Purpose:		Chooses an enemy out of the Actor List
//	Parameters:		none
//	Return Val:		bool,  whether or not an enemy was set
//	Date:			12/27/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool ChooseEnemy()
{
	local int x, HighestPriority, slot;
	
	slot = -1;
	HighestPriority = 0;

	for ( x = 0; x < 10; x++ )
	{
//		slog("AI : ChooseEnemy() : EnemyList["$x$"].Item == "$EnemyList[x].Item$"  priority ="$EnemyList[x].Priority$"   :"$Self);
		if ( EnemyList[x].Item != None )
		{
			if ( EnemyList[x].Priority > HighestPriority )
			{
				slot = x;
				HighestPriority = EnemyList[x].Priority;
			}
		}
	}
	
	if ( slot < 0 )
	{
		// no enemy was chosen
//		slog("AI : ChooseEnemy(), could not find an enemy in the enemy list");
		return(FALSE);
	}
	else
	{
		Enemy = Pawn(EnemyList[slot].Item);
		slog("AI : ChooseEnemy(), set "$Enemy$" as the enemy  :"$Self);
		return(TRUE);
	}
		
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckOnFriendlies
//	Purpose:		Checks the status of friendlies within the area
//	Parameters:		none
//	Return Val:		none
//	Date:			12/27/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CheckOnFriendlies()
{
	local CTV_AiPawn	pPawn;
	local pawn			Next;

	if ( CheckFriendlyTime + 0.7 + FRand() < Level.TimeSeconds )
		return(FALSE);
	else
	{
		CheckFriendlyTime = Level.TimeSeconds;
	}
	
	Next = Level.PawnList;

	while( Next != None )
	{
		if ( Next.IsA('DS9_PawnAI') && ( VSize(Next.Location - Self.Location) < 1024 ) && (CTV_AiPawn(Next).RaceType == Self.RaceType) && (Next != Self))
		{
			if ( CTV_AiPawn(Next).bIsAttacking && CTV_AiPawn(Next).Enemy != None && CanTraceObject(Next))
			{
				AddStimulus(STIM_Combat);
				if ( Next.Enemy.IsA('PlayerPawn') && !bCanAttackPlayer )
				{	
					bCanAttackPlayer = TRUE;
				}
				else if ( Next.Enemy.IsA('Pawn') && !bCanAttackPawns )
				{
					bCanAttackPawns = TRUE;
				}
				AddToEnemyList( Next.Enemy );
				SearchObject = Next.Enemy;
				NextState = 'Searching';
				NextLabel = 'Begin';
//				bEnemyFound = TRUE;
				return(TRUE);
			}
			
			if ( Next.Health < Next.Default.Health )
			{
				AddStimulus(STIM_Wounded);
			}
		}
		Next = Next.NextPawn;
	}

	return(FALSE);
	
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckEnvironment
//	Purpose:		Checks for enemies, hazards, and the state of comrades
//	Parameters:		none
//	Return Val:		none
//	Date:			12/27/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CheckEnvironment()
{
	local int x;

	bEnemyFound = FALSE;

	// check for enemies
	if ( IsThereAnEnemy() || CheckAwarenessRadius() || CheckOnFriendlies() )
	{
		if ( bEnemyFound )
		{
			bEnemyFound = FALSE;
			//prioritize enemy list, incase there are more than one enemy
			PrioritizeEnemyList();
			
			// choose the best enemy
			if ( !ChooseEnemy() )
			{
				// something went wrong, ChooseEnemy cannot find an enemy in the Enemy List
				elog("AI : CheckEnvironment(),  Choose Enemy Cannot find an Enemy in the enemy list  :"$Self);
				for ( x = 0; x < 10; x++ )
				{
					elog("AI : CheckEnvironment(), EnemyList[x].Item = "$EnemyList[x].Item);
				}
				return;
			}
			GotoState( NextState, NextLabel );
		}
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsObjectAHazard
//	Purpose:		Filter to determine if an object is a Hazard
//	Parameters:		Actor, ObjectToCheck - The object to check on
//	Return Val:		bool, whether or not it is a hazard
//	Date:			10/01/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsObjectAHazard( actor ObjectToCheck )
{
	if ( ObjectToCheck == None )
		return(FALSE);

	if ( ObjectToCheck.IsA('DS9_FederationPhaserMine') )
		return(TRUE);
	if ( ObjectToCheck.IsA('DS9_PhaseGrenade') )
		return(TRUE);
	if ( ObjectToCheck.IsA('DS9_FederationPhotonGrenade') )
		return(TRUE);

	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckForHazards
//	Purpose:		Checks the environment, around the actor, for hazards( ie-> grenades,mines, etc..)
//	Parameters:		none
//	Return Val:		bool, whether or not there is a hazard
//	Date:			10/01/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CheckForHazards()
{
	local Projectile	DangerObject;
	local Actor			HitActor;
	local Vector		HitLocation, HitNormal;
	local float			Distance, BestDistance;
	local int			x;		

	if ( HazardSearchRate + HazardCheckTime + FRand() < Level.TimeSeconds )
	{
		BestDistance = 10000.0;
		HazardCheckTime = Level.TimeSeconds;
		for ( x = 0; x < 10; x++ )
		{
			if ( IsObjectAHazard(HazardList[x]) )
			{
				slog("AI : CheckForHazards() - Found a hazard object in list  :"$HazardList[x]$"   :"$Self);
				HitActor = Trace( HitLocation, HitNormal, HazardList[x].Location, Self.Location);
				if ( HitActor == None || HitActor == HazardList[x] || HitActor == Self )
				{
					slog("AI : CheckForHazards() - I can see the hazard  :"$Self);
					Distance = VSize(HazardList[x].Location - Self.Location);
					if ( Distance < 512 )
					{
						slog("AI : CheckForHazards() - I am close the the hazard   :"$Self);
						if ( Distance < BestDistance )
						{
							slog("AI : CheckForHazards() - "$HazardList[x]$" is the closest  :"$Self);
							BestDistance = Distance;
							HazardObject = HazardList[x];
							return(TRUE);
						}
					}
				}
			}
		}
	}
	
	slog("AI : CheckForHazards() - Passed All Checks, No Hazards   :"$Self);
	HazardObject = None;
	return(FALSE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckMeleeRange
//	Purpose:		Determines if an Actor is within melee range
//	Parameters:		Actor,	the actor to check on
//	Return Val:		bool,	whether or not the player is within melee range
//	Date:			12/9/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CheckMeleeRange( Actor A )
{
	local vector	t1;
	local float		distance;
	
	// only melee if the enemy is not moving much, or only moving negligably
	if ( VSize(A.Velocity) > 2 )
		return( FALSE );

	t1 = Self.Location - A.Location;
	distance = t1.x*t1.x + t1.y*t1.y + t1.z*t1.z;

	if ( distance < ((MeleeRange+CollisionRadius)*(MeleeRange+CollisionRadius)) )
		return( TRUE );

	return( FALSE );

}




//*****************************************************************************
//	State Control Functions
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseNextState
//	Purpose:		General way of choosing the AI's next state, causes
//					the AI to go to that state
//	Parameters:		None
//	Return Val:		None
//	Date:			5/3/99
//	Version:		2.0
//	Note:			Consider this a reset
////////////////////////////////////////////////////////////////////////////////////
function ChooseNextState()
{

	local name toState, toLabel;

	if ( Health <= 0 && !IsInState('Dying') )
	{
		GotoState('Dying','Begin');
		return;
	}

	if ( bHidden )
		bHidden = FALSE;

	if ( Enemy != None )
		RemoveFromEnemyList(Enemy);
	bIsAttacking = FALSE;			// the pawn is not attacking if it is here
	bIsUnderOrders = FALSE;			// the pawn is no longer under the leaders orders if it is returning to it's normal duties
	Enemy = None;					// there is no longer an enemy
	StimLevel = 0;					// reset the stim level
	bInformed = FALSE;				// reset help calls

	ClearOutHazardList();
	ClearOutEnvironmentLists();		// take a look at what is around me, now

	dlog("ChooseNextState -"$self);

	// first check where the pawn is, if it's too far away from home.....
	if ( VSize(Location - StartingLocation) > 500 && Orders!=Hunter)
	{
		// pawn needs to find it's way home first
		GotoState('GoHome','Begin');
	}
	else
	{
		//<NOTE> zero out the state control variables, consider this a reset
		NextState = '';
		NextLabel = '';

		ClearOutEnvironmentLists();	//wipe out the environment lists

		toLabel = 'Begin';

		switch( Orders )
		{
			Case Worker:
				toState = 'Work';
				break;
			Case Roamer:
				toState = 'Roaming';
				break;
			Case HardGuard:
				toState = 'Guarding';
				break;
			Case HardPatrol:
				toState = 'PatrolRoute';
				break;
			Case RandPatroling:
				toState = 'RandPatrolRoute';
				break;
			Case Waiter:
				toState = 'Waiting';
				break;
			Case Wanderer:
				toState = 'Wandering';
				break;
			Case Ambushing:
				toState = 'Ambushing';
				toLabel = 'Begin';
				break;
			Case Hunter:
				if ( bHunted )
					toState = 'Roaming';
				else
					toState = 'Hunting';
				break;
			Case Grenadier:
				toState = 'Grenadier';
				break;
			Case Sniper:
				toState = 'Sniper';
				break;
			Case PlayDead:
				toState = 'PlayDead';
				break;
			Case HuntPawn:
				if ( bHunted )
					toState = 'Roaming';
				else
					toState = 'HuntPawn';
				break;
			Case NoOrders:
			default :
				toState = 'Roaming';
		}

		GotoState(toState, toLabel);
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseAttackStyle
//	Purpose:		To determine the type of attack the pawn will take based upon
//					the pawns mental attitude towards aggression
//	Parameters:		none
//	Return Val:		none
//	Date:			6/3/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ChooseAttackStyle()
{
	local name NextState, NextLabel;

	if ( Health <= 0 && !IsInState('Dying') )
		GotoState('Dying','Begin');

	bIsAttacking = TRUE;
	bAtCoverSpot = FALSE;

	NextLabel = 'Begin';			// defaults
	NextState = 'DefensiveStance';

	if ( bIsGuarding || Orders==HardGuard )
	{
		NextState = 'DefendSpot';
		NextLabel = 'Begin';
	}
	else
	{
		NextState = 'DefensiveStance';
	}

	GotoState(NextState,NextLabel);
}		


//*****************************************************************************
//*****************************************************************************
//
//	Death and Damage
//
//*****************************************************************************
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		HandleStimulusAdjustment
//	Purpose:		Handles the amount of stimulas to add to the pawn, based on damage
//	Parameters:		Damage	- amount of damage
//	Date:			4/30/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function HandleStimulusAdjustment( int Damage )
{
	if ( Damage < (0.05 * Self.Default.Health) )
		AddStimulus(STIM_TakenHit);
	else if ( Damage < (0.12 * Self.Default.Health) )
	{
		AddStimulus(STIM_TakenHit);
		AddStimulus(STIM_TakenHit);
	}
	else
	{
		AddStimulus(STIM_TakenHit);
		AddStimulus(STIM_TakenHit);
		AddStimulus(STIM_TakenHit);
	}
}



////////////////////////////////////////////////////////////////////////////////////
//	Function:		PawnTakeDamage
//	Purpose:		General way of handling damage to an AI Pawn
//	Parameters:		Damage,			amount of damage caused by hit
//					InstigatedBy,	The pawn which instigated the damage
//					HitLocation,	The location of the hit
//					Momentum,		The amount of momentum induced by the damage
//					DamageType,		The type of damage
//	Return Val:		None
//	Date:			8/25/99
//	Version:		4.0
//	Note:			This function determines the pawns basic response and what to do when
//					it has been hit
//						1) will apply damage to the pawn
//						2) if the pawn is attacked by the player and it's attitude is ignore, it's
//							attitude will be adjusted
//						3) the pawn will alert it's friendlies in the area
//						4) pawn will choose it's attack response
////////////////////////////////////////////////////////////////////////////////////
function PawnTakeDamage(	int Damage,
							Actor instigatedBy,
							Vector hitlocation,
							Vector momentum,
							name damageType		)
{
	local int ActualDamage;

	slog("AI : InstigatedBy ="$InstigatedBy$"   Damage ="$Damage$"   DamageType ="$DamageType);

	//********************************************
	// INITIAL TESTS
	//********************************************
	if ( bTargeted )				// didn't react in time, got hit
		bTargeted = FALSE;

	if ( Health <= 0 )				// pawn is already dead, shouldn't be here
		return;

	if ( Physics == PHYS_None )
		SetMovementPhysics();

	if ( DamageType == 'Electricity' || DamageType == 'PhaserBurn' )
	{
		if ( DamageType == 'PhaserBurn' )
			DamageType = 'Disintigrated';
		bElectrocuted = TRUE;
	}
	else
	{
		if ( DamageType == 'PhaserBurn' )
			DamageType = 'Disintigrated';
		bElectrocuted = FALSE;
	}

	if ( InstigatedBy.IsA('DS9_ForceField_Mover') || DamageType=='ForceField')
	{
		BlockingField = InstigatedBy;
		bBlockedByForceField = TRUE;
		GotoState('WaitOnForceField','Begin');
		return;
	}

	if ( InstigatedBy == Self )		// don't let the pawns hurt themselves, for the moment
		return;

	//********************************************
	// HANDLE MOMENTUM CHANGE
	//********************************************
	if ( CanTakeMomentumChange( DamageType ) )
	{
		Disable('Falling');
		Disable('Landed');
		HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
	}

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

//	if ( ( InstigatedBy.IsA('PlayerPawn') && !Self.bFriend ) && CanTakeDamage(DamageType, InstigatedBy) )
	if ( CanTakeDamage(DamageType, InstigatedBy) )
	{
		slog("AI : PawnTakeDamage()  - non-friendly...Applying Damage   :"$Self);
		Health -= actualDamage;
	}

	//********************************************
	// HANDLE STIMULUS CHANGE
	//********************************************
	HandleStimulusAdjustment( ActualDamage );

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
		CommonTakeDamage(Damage, InstigatedBy, HitLocation, Momentum, DamageType, NextState, NextLabel);
	}
	else
		// the pawn didn't make it.....
		Died(instigatedBy, damageType, HitLocation);

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CommonTakeDamage
//	Purpose:		Global way for AI pawns to take damage
//					allows for a state change after a pawn has taken damage
//	Parameters:		Damage			- amount of damage to take
//					InstigatedBy	- Which character caused the damage
//					HitLocation		- Where the hit occurred
//					Momentum		- how much momentum was behind the hit
//					DamageType		- The type of damage?
//					NxtState		- What state should the Pawn go to after being hit
//					NxtLabel		- What label within the state
//	Return Val:		none
//	Date:			5/3/99
//	Version:		2.0
//	Note:			This function determines what to do when the pawn has been hit, but nothing beyond that
//					basically, it just determines what anim to play and if a state change is necessary
//						1) determine where the pawn was hit and play appropriate anim
////////////////////////////////////////////////////////////////////////////////////
function CommonTakeDamage(	int					Damage,
							Actor				InstigatedBy,
							Vector				HitLocation,
							Vector				Momentum,
							name				DamageType,
							name				NxtState,
							name				NxtLabel )
{
	local float		dotProd;
	local vector	right;
	local float		x,y, HeadHeight;	
	local vector	p;		//incoming projectile orientation vector

	// if not dead carry on...
	if ( health > 0 )
	{
		// we want them to continue running away when they have been attacked
		if ( NextState != 'RunAway')
		{
			NextState = NxtState;
			NextLabel = NxtLabel;
		}

		// determine where the hit took place
		right = Normal(vect(0,0,1) cross vector(self.Rotation));	// assuming up vector is straight up
		p = Normal(self.Location - HitLocation);
		
		x = right dot p;
		y = Vector(self.Rotation) dot p;
		HeadHeight = Location.Z + 0.33 * CollisionHeight;

		if ( abs(x) > abs(y) )
		{
			if ( x > 0 )
			{
				if ( (Self.Location.Z + Self.CollisionHeight) - HitLocation.Z < (Self.Location.Z + Self.CollisionHeight)-HeadHeight )
				{
					GotoState('TakeHit','TakeHitRightHead');
					return;
				}
				else
				{
					GotoState('TakeHit','TakeHitRight');
					return;
				}
			}
			else
			{
				if ( (Self.Location.Z + Self.CollisionHeight) - HitLocation.Z < (Self.Location.Z + Self.CollisionHeight)-HeadHeight )
				{
					GotoState('TakeHit','TakeHitLeftHead');
					return;
				}
				else
				{
					GotoState('TakeHit','TakeHitLeft');
					return;
				}
			}
		}
		else
		{
			if ( y > 0 )
			{
				if ( (Self.Location.Z + Self.CollisionHeight) - HitLocation.Z < (Self.Location.Z + Self.CollisionHeight)-HeadHeight )
				{
					GotoState('TakeHit','TakeHitBackHead');
					return;
				}
				else
				{
					GotoState('TakeHit','TakeHitBack');
					return;
				}
			}
			else
			{
				if ( (Self.Location.Z + Self.CollisionHeight) - HitLocation.Z < (Self.Location.Z + Self.CollisionHeight)-HeadHeight )
				{
					GotoState('TakeHit','TakeHitFrontHead');
					return;
				}
				else if ( abs(HitLocation.Z-Location.Z) < 15 )
				{
					GotoState('TakeHit','TakeHitStomach');
				}
				else
				{
					GotoState('TakeHit','TakeHitFront');
					return;
				}
			}
		}
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlayDying
//	Purpose:		To handle the proper response to the death of a pawn
//	Parameters:		DamageType	- Type of Damage, ie->'Decapitated'
//					HitLoc		- Location of Hit
//	Date:			5/6/99
//	Version:		3.0
////////////////////////////////////////////////////////////////////////////////////
function PlayDying(name DamageType, vector HitLoc)
{
	local vector X,Y,Z, HitVec, HitVec2D;
	local float dotp;

//	log("DamageType ="$DamageType);

	GetAxes(Rotation,X,Y,Z);
	X.Z = 0;
	HitVec = Normal(HitLoc - Location);
	HitVec2D= HitVec;
	HitVec2D.Z = 0;
	dotp = HitVec2D dot X;

	if ( GetAnimGroup(AnimSequence) == 'Ducking' )
	{
		PlayCrouchDeath( DamageType );
		if ( !Self.IsInState('Dying') )
			GotoState('Dying');
	}
	else if ( DamageType == 'Disintigrated' || DamageType == 'PhaserBurn' || DamageType == 'Falling' )
	{
		PlayDeath1();
		if ( !Self.IsInState('Dying') )
			GotoState('Dying');
	}
	else
	{
		if (dotp > 0.71) //hit in front
		{
			if ( GetAnimGroup(AnimSequence) == 'Ducking' )
				PlayCrouchDeath( DamageType );
			else if ( HitLoc.Z - Location.Z > 0.5 * CollisionHeight )
				PlayHeadDeath( DamageType );
			else
				PlayDeath2();
			if ( !Self.IsInState('Dying') )
				GotoState('Dying');
		}
		else	
		{
			dotp = HitVec dot Y;
			if (dotp > 0.0)
			{
				if ( bBigHit )
					PlayBlownLeft();
				else
					PlayLeftDeath(DamageType);
				if ( !Self.IsInState('Dying') )
					GotoState('Dying');
			}
			else
			{
				if ( bBigHit )
					PlayBlownRight();
				else
					PlayRightDeath(DamageType);
				if ( !Self.IsInState('Dying') )
					GotoState('Dying');
			}
		}
	}
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		Died
//	Purpose:		To handle the death of a Pawn
//	Parameters:		Killer		- the Pawn whom was responsible for the death
//					DamageType	- Type of Damage, ie->'Decapitated'
//					HitLoc		- Location of Hit
//	Date:			5/6/99
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function Died(Actor Killer, name damageType, vector HitLocation)
{
	local pawn OtherPawn;
	local actor A;

	if ( bDeleteMe )
		return; //already destroyed
	
	bProjTarget = FALSE;
	
	if ( Killer == None )
		Killer = Self;

	Health = Min(0, Health);
	OtherPawn = Level.PawnList;
	while ( OtherPawn != None )
	{
		OtherPawn.Killed(Killer, self, damageType);
		OtherPawn = OtherPawn.nextPawn;
	}
	if ( CarriedDecoration != None )
		DropDecoration();

	if ( Killer != None && Killer.IsA('Pawn') )
	{
		level.game.Killed(Killer, self, damageType);
		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Self, Pawn(Killer) );
	}

//	Level.Game.DiscardInventory(self);
	DiscardInventory(self);
	Velocity.Z *= 1.3;

	if ( RemoteRole == ROLE_AutonomousProxy )
		ClientDying(DamageType, HitLocation);

	PlayDying(DamageType, HitLocation);
//	GotoState('Dying','Begin');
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

	//-----------------------------------------------------------------------------
	//	AboutToBeam:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'RunAway';
		NextLabel = 'Begin';
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("AI : AboutToBeam, Begin   :"$Self);

	if ( ptrPlayer == None )
		ptrPlayer = GetPlayer();

	Acceleration = Vect(0,0,0);
	if ( AnimSequence == 'BlownF'		||
		 AnimSequence == 'BlownR'		||
		 AnimSequence == 'BlownL'		||
		 AnimSequence == 'BlownB'		||
		 AnimSequence == 'BlownUF'		||
		 AnimSequence == 'BlownUB'		||
		 AnimSequence == 'BlownUR'		||
		 AnimSequence == 'BlownUL'		||
		 Self.IsA('DS9_WoundedEnsign')  ||
		 Self.IsA('DS9_InjuredBajoran') )
	{
		sleep(0.1);
	}
	else
	{
		TweenToPatrolStop(0.1);
		FinishAnim();
		TurnToward(ptrPlayer);
		FinishInterpolation();
	}

Idle:
	dlog("AI : AboutToBeam, Idle   :"$Self);

	Acceleration = Vect(0,0,0);
	if ( AnimSequence == 'BlownF'		||
		 AnimSequence == 'BlownR'		||
		 AnimSequence == 'BlownL'		||
		 AnimSequence == 'BlownB'		||
		 AnimSequence == 'BlownUF'		||
		 AnimSequence == 'BlownUB'		||
		 AnimSequence == 'BlownUR'		||
		 AnimSequence == 'BlownUL'		||
		 Self.IsA('DS9_WoundedEnsign')  ||
		 Self.IsA('DS9_InjuredBajoran') )
	{
		sleep(0.1);
	}
	else
	{
		TurnToward(ptrPlayer);
		FinishInterpolation();
		PlayIdleAnim();
	}
	Goto('Idle');

Falling:
	dlog("AI : AboutTobeam, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}

//*****************************************************************************
//	TakeHit
//*****************************************************************************
//	This state handles playing animations for damage done to pawns
//	Begin Label is never executed
State TakeHit
{
ignores	Tick,
		Bump,
		HearNoise,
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
		local int ActualDamage;

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			return;
		else
		{			
			if ( InstigatedBy.IsA('Pawn') )
				ActualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));
			else
				ActualDamage = Damage;
			
			if ( (InstigatedBy != None) && (InstigatedBy.IsA(Class.Name) || self.IsA(InstigatedBy.Class.Name)) )
				ActualDamage = ActualDamage * FMin(1 - ReducedDamagePct, 0.35);
			else if ( (ReducedDamageType == 'All') || ((ReducedDamageType != '') && (ReducedDamageType == damageType)) )
				ActualDamage = float(actualDamage) * (1 - ReducedDamagePct);

			if ( !(InstigatedBy.IsA('PlayerPawn') && Self.bFriend) && CanTakeDamage(DamageType, InstigatedBy) )
			{
				slog("AI : PawnTakeDamage()  - non-friendly...Applying Damage   :"$Self);
				Health -= actualDamage;
			}

			if ( Health <= 0 )
			{
				Died(instigatedBy, damageType, HitLocation);
				if ( !IsInState('Dying') )
					GotoState('Dying','Begin');
			}
		}
	}


	//-----------------------------------------------------------------------------
	//	TakeHit:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bBeenAttacked = TRUE;
		bTargeted = FALSE;
		if ( Physics == PHYS_Falling )
		{
			StartFallTime = Level.TimeSeconds;
		}
	}	

	//-----------------------------------------------------------------------------
	//	TakeHit:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	TakeHit:PlayHitSoundEffect
	//-----------------------------------------------------------------------------
	function PlayHitSoundEffect()
	{
		// replaced by dialog system
	}

	//-----------------------------------------------------------------------------
	//	TakeHit:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('TakeHit','Falling');
	}

	//-----------------------------------------------------------------------------
	//	TakeHit:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('TakeHit','Landed');
	}

Begin:
	Goto('TakenHit');

TakeHitStomach:
	dlog("AI : TakenHit, TakeHitStomach   :"$Self);

	HitType = HT_Normal;
	PlayHitSoundEffect();
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit && !bElectrocuted) )
	{
		dlog("Skipping TakeHit Anim");
		Goto('TakenHit');
	}
	else if ( bElectrocuted )
	{
		slog("AI : TakeHit, TakeHitStomach - bElectrocuted   :"$Self);
		PlayElectrocutedFront();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && !bElectrocuted)
	{
		PlayCrouchHitFront();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && bElectrocuted)
	{
		PlayElecrocutionCrouch();
	}
	else if ( bBigHit )
	{
		bTakenBigHit = TRUE;
		HitType = HT_BigForward;
		PlayBlownForward();
	}
	else if ( bSmallHit )
	{
		PlayGutHit(0.1);	
	}

	Goto('TakenHit');

TakeHitFront:
	dlog("AI : TakenHit, TakeHitFront");

	dlog("bElectrocuted ="$bElectrocuted);

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit && !bElectrocuted) )
	{
		dlog("Skipping TakeHit Anim");
		Goto('TakenHit');
	}
	else if ( bElectrocuted )
	{
		PlayElectrocutedFront();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && !bElectrocuted)
	{
		PlayCrouchHitFront();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && bElectrocuted)
	{
		PlayElecrocutionCrouch();
	}
	else if ( bBigHit )
	{
		bTakenBigHit = TRUE;
		HitType = HT_BigForward;
		PlayBlownForward();
	}
	else if ( bSmallHit )
	{
		PlayFrontHit();
	}

	Goto('TakenHit');

TakeHitBack:
	dlog("AI : TakenHit, TakeHitBack");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit && !bElectrocuted) )
	{
		Goto('TakenHit');
	}
	else if ( bElectrocuted )
	{
		PlayElectrocutedBack();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && !bElectrocuted)
	{
		PlayCrouchHitBack();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && bElectrocuted)
	{
		PlayElecrocutionCrouch();
	}
	else if ( bBigHit )
	{
		bTakenBigHit = TRUE;
		HitType = HT_BigBack;
		PlayBlownBack();
	}
	else if ( bSmallHit )
	{
		PlayBackHit();
	}

	Goto('TakenHit');

TakeHitRight:
	dlog("AI : TakenHit, TakeHitRight");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit && !bElectrocuted) )
	{
		Goto('TakenHit');
	}
	else if ( bElectrocuted )
	{
		PlayElectrocutedRight();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && !bElectrocuted)
	{
		PlayCrouchHitRight();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && bElectrocuted)
	{
		PlayElecrocutionCrouch();
	}
	else if ( bBigHit )
	{
		bTakenBigHit = TRUE;
		HitType = HT_BigRight;
		PlayBlownRight();
	}
	else if ( bSmallHit )
	{
		PlayHitRight();
	}

	Goto('TakenHit');

TakeHitLeft:
	dlog("AI : TakenHit, TakeHitLeft");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit && !bElectrocuted) )
	{
		Goto('TakenHit');
	}
	else if ( bElectrocuted )
	{
		PlayElectrocutedLeft();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && !bElectrocuted)
	{
		Acceleration = Vect(0,0,0);
		PlayCrouchHitLeft();
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit && bElectrocuted)
	{
		Acceleration = Vect(0,0,0);
		PlayElecrocutionCrouch();
	}
	else if ( bBigHit )
	{
		bTakenBigHit = TRUE;
		HitType = HT_BigLeft;
		PlayBlownLeft();
	}
	else if ( bSmallHit )
	{
		PlayHitLeft();
	}

	Goto('TakenHit');

TakeHitLeftHead:
	dlog("AI : TakenHit, TakeHitLeftHead");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit ) )
	{
		Goto('TakenHit');
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit )
	{
		Acceleration = Vect(0,0,0);
		PlayCrouchHitLeft();
	}
	else if ( bSmallHit || bBigHit)
	{
//		Acceleration = Vect(0,0,0);
		PlayHeadHitLeft();
	}

	Goto('TakenHit');

TakeHitRightHead:
	dlog("AI : TakenHit, TakeHitRightHead");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit ) )
	{
		Goto('TakenHit');
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit )
	{
		Acceleration = Vect(0,0,0);
		PlayCrouchHitRight();
	}
	else if ( bSmallHit || bBigHit)
	{
//		Acceleration = Vect(0,0,0);
		PlayHeadHitRight();
	}

	Goto('TakenHit');

TakeHitBackHead:
	dlog("AI : TakenHit, TakeHitBackHead");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit ) )
	{
		Goto('TakenHit');
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit )
	{
		Acceleration = Vect(0,0,0);
		PlayCrouchHitBack();
	}
	else if ( bSmallHit || bBigHit)
	{
//		Acceleration = Vect(0,0,0);
		PlayHeadHitBack();
	}

	Goto('TakenHit');

TakeHitFrontHead:
	dlog("AI : TakenHit, TakeHitFrontHead");

	PlayHitSoundEffect();
	HitType = HT_Normal;
	if ( GetAnimGroup(AnimSequence)=='TakeHit' || GetAnimGroup(AnimSequence)=='Dodge' || ( !bBigHit && !bSmallHit && !bElectrocuted) )
	{
		Goto('TakenHit');
	}
	else if ( GetAnimGroup(AnimSequence)=='Ducking' && bSmallHit )
	{
		Acceleration = Vect(0,0,0);
		PlayCrouchHitFront();
	}
	else if ( bSmallHit || bBigHit )
	{
//		Acceleration = Vect(0,0,0);
		PlayHeadHitFront();
	}

	Goto('TakenHit');

TakenHit:
	dlog("AI : TakenHit, TakenHit");

	if ( Physics == PHYS_Falling )
		Goto('Falling');

	FinishAnim();

	if ( bTakenBigHit )
	{
		WaitForLanding();
		Acceleration = Vect(0,0,0);
		if ( Health <= 0 )
		{
			Level.Game.DiscardInventory(self);
			GotoState('Dying','FinishedDeath');
		}
		switch( HitType )
		{
			case HT_BigBack:
				PlayBigHitBackUp();
				break;
			case HT_BigLeft:
				PlayBigHitLeftUp();
				break;
			case HT_BigRight:
				PlayBigHitRightUp();
				break;
			case HT_BigForward:
				PlayBigHitForwardUp();
				break;
		}
		bTakenBigHit = FALSE;
		FinishAnim();

		Acceleration = Vect(0,0,0);
		TweenToFighter(0.25);
		FinishAnim();
	}

	if ( Health <= 0 )
	{
		PlayDeath();
		Level.Game.DiscardInventory(self);
		GotoState('Dying','Begin');
	}

	if ( bElectrocuted )
	{
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.25);
		FinishAnim();
	}

//	sleep(RecoveryTime * Alertness);

	if ( Self.Health < Self.RunAwayHealth )
	{
		Self.RunAwayHealth = 0;
		NextState = 'RunAway';
		NextLabel = 'Begin';
	}

	GotoState(NextState, NextLabel);

Falling:
	dlog("AI : TakeHit, Falling  :"$Self);

	sleep(0.01);
	WaitForLanding();
	Goto('Landed');

Landed:
	dlog("AI : TakeHit, Landed  :"$Self);

	TakeFallingDamage();

	sleep(0.01);
	Acceleration = Vect(0,0,0);
//	GotoState(NextState,NextLabel);
	Goto('TakenHit');
}



//*****************************************************************************
//	Dying
//*****************************************************************************
// State used when a Pawn dies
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
		if ( !bInformed )
			AlertMyFriends();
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
		SetPhysics(PHYS_Walking);
		PlayDying('Falling',Self.Location);
		GotoState('Dying','FinishedDeath');
	}

Begin:
	dlog("AI : Dying, Begin    :"$Self$" Has DIED");
	Disable('Timer');

	if ( Physics == PHYS_Falling )
	{
		WaitForLanding();
		if ( AnimSequence != 'Death1' && AnimSequence != 'Death2' )
			PlayDying('Falling',Self.Location);
		FinishAnim();
	}
	else if ( GetAnimGroup(AnimSequence) == 'Falling' )
	{
		WaitForLanding();
		if ( AnimSequence != 'Death1' && AnimSequence != 'Death2' )
			PlayDying('Falling',Self.Location);
		FinishAnim();
	}
	else if ( AnimSequence != 'Death1' && AnimSequence != 'Death2' && AnimSequence !='BlownL' && AnimSequence != 'BlownR' )
	{
		if ( AnimSequence != 'Death1' && AnimSequence != 'Death2' )
			PlayDying('Falling',Self.Location);
		FinishAnim();
	}

	if ( ( AnimSequence != 'BlownL' ) && ( AnimSequence != 'BlownR' ) )
		Acceleration = Vect(0,0,0);
	FinishAnim();

FinishedDeath:
	dlog("AI : Dying, FinishedDeath   :"$Self);

	SetOwner(None);

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	PositionCorpse();

	if ( bIsCloaked )
	{
		LastDeCloakTime = Level.TimeSeconds;
		CloakDevice.UnCloak();
		bIsCloaked = FALSE;
	}

//	SetPhysics(PHYS_None);
//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);
	SetCollision( false, false, false );
	
	Goto('Wait');

Wait:
	dlog("AI : Dying, Wait    :"$Self$" Has DIED");

	sleep(20);
	if ( CanTracePlayer() )	// don't disappear if the player can still see
		Goto('Wait');
	else
	{
		dlog("AI - Dying, Wait - SetTimer   :"$Self);
		RemoveCorpse();
	}
}



//*****************************************************************************
//*****************************************************************************
//
//	Navigation Functions
//
//*****************************************************************************
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		PickWallAdjustment
//	Purpose:		the PickWallAdjust() func is not reliable, hence this
//					function serves to handle this unreliableness by trying
//					to find a position that the pawn can strafe to when encountering
//					a wall or an unpassable object
//	Parameters:		none
//	Return Val:		int,	0 - no strafe location, 1 - strafe right, 2 - strafe left
//	Date:			5/23/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function int PickWallAdjustment2()
{
	local vector left, right;
	local float distance, StepDistance;
	local vector HitLocation, HitNormal;
	local actor HitActor;
	local bool goRight, goLeft, tryRight, tryLeft;

	HitLocation = vect(0,0,0);
	HitNormal = vect(0,0,0);
	HitActor = None;

	StepDistance = 48;

	goRight = FALSE;
	goLeft = FALSE;
	tryRight = FALSE;
	tryLeft = FALSE;

	slog("AI : PickWallAdjustment()");


	if ( FRand() < 0.50 )
	{
		//	check right
		tryRight = TRUE;
		right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
		HitActor = Trace(HitLocation, HitNormal,location+ right*StepDistance, location);
		if ( HitActor == None )
		{
			if ( PointReachable(Location + Right*StepDistance) )
			{
				goRight = TRUE;
				Destination = Location + Right*StepDistance;
				return (1);
			}
		}
	}
	else
	{
		//	check left
		tryLeft = TRUE;
		left = vector(self.Rotation) cross vect(0,0,1);
		HitActor = Trace(HitLocation, HitNormal,location+ Left*StepDistance, location);
		if ( HitActor == None )
		{
			if ( PointReachable(Location + Left*StepDistance) )
			{
				goLeft = TRUE;
				Destination = Location + left*StepDistance;
				return (2);
			}
		}
	}

	// initial direction attempt failed, try the other direction
	if ( tryRight )
	{
		//	check left
		tryLeft = TRUE;
		left = vector(self.Rotation) cross vect(0,0,1);
//		BroadCastMessage("left vector = "$left);
		HitActor = Trace(HitLocation, HitNormal,location+ Left*StepDistance, location);
//		BroadCastMessage("Left hit = "$HitActor);
		if ( HitActor == None )
		{
			if ( PointReachable(Location + Left*StepDistance) )
			{
				goLeft = TRUE;
				Destination = Location + left*StepDistance;
				return (2);
			}
		}
	}
	else
	{
		//	check right
		tryRight = TRUE;
		right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
//		BroadCastMessage("right vector = "$right);
		HitActor = Trace(HitLocation, HitNormal,location+ right*StepDistance, location);
//		BroadCastMessage("right hit = "$HitActor);
		if ( HitActor == None )
		{
			if ( PointReachable(Location+Right*StepDistance) )
			{
				goRight = TRUE;
				Destination = Location + Right*StepDistance;
				return (1);
			}
		}
	}

//	BroadCastMessage("Location = "$self.Location$" Rotation ="$Vector(self.Rotation));
	return(0);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		PickBumpAdjustment
//	Purpose:		This functions determines a place to which the pawn can step
//					around the object it is bumping into
//	Parameters:		none
//	Return Val:		int,	0 - no strafe location, 1 - strafe right, 2 - strafe left
//	Date:			6/24/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function int PickBumpAdjustment()
{
	local vector left, right;
	local float distance, StepDistance;
	local vector HitLocation, HitNormal;
	local actor HitActor;
	local bool goRight, goLeft, tryRight, tryLeft;

	HitLocation = vect(0,0,0);
	HitNormal = vect(0,0,0);
	HitActor = None;

	StepDistance = 32;

	goRight = FALSE;
	goLeft = FALSE;
	tryRight = FALSE;
	tryLeft = FALSE;

	slog("AI : PickBumpAdjustment()");

	// always try to pass on the right first
	//	check right
	tryRight = TRUE;
	right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
	HitActor = Trace(HitLocation, HitNormal,location+ right*StepDistance, location);
	if ( HitActor == None )
	{
		goRight = TRUE;
		Destination = Location + Right*StepDistance;
		return (1);
	}

	//	check left
	tryLeft = TRUE;
	left = vector(self.Rotation) cross vect(0,0,1);
	HitActor = Trace(HitLocation, HitNormal,location+ Left*StepDistance, location);
	if ( HitActor == None )
	{
		goLeft = TRUE;
		Destination = Location + left*StepDistance;
		return (2);
	}

	return(0);
}


//*****************************************************************************
//*****************************************************************************
//
//	Math Utility Functions
//
//*****************************************************************************
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		CalcDotProd
//	Purpose:		
//	Parameters:		Dest		- Destination Vector
//					Src			- Source Vector
//					Rot			- Orientation
//	Return Val:		float, cosine of the angle between the two vectors
//	Date:			5/3/99
//	Version:		1.0
//	Note:			Returns the cosine of the angle between the two vectors
//					Src->Dest and Src->vector(Rot)
////////////////////////////////////////////////////////////////////////////////////
function float CalcDotProd( vector Dest, vector Src, rotator Rot  )
{
	local vector Look2D, Src2D, Dest2D;

	// Don't consider Z
	Look2D = vector(Rot);
	Look2D.Z = 0;
	Src2D = Src;
	Src2D.Z = 0;
	Dest2D = Dest;
	Dest2D.Z = 0;

//	slog( self$" Src2D X " $Src2D.X );
//	slog( self$" Src2D Y " $Src2D.Y );
//
//	slog( self$" Look2D X " $Look2D.X );
//	slog( self$" Look2D Y " $Look2D.Y );
//
//	slog( self$" Dest2D X " $Dest2D.X );
//	slog( self$" Dest2D Y " $Dest2D.Y );

	return Look2D dot Normal(Dest2D - Src2D) ;
}


//*****************************************************************************
//*****************************************************************************
//
//	State Helper Functions
//
//*****************************************************************************
//*****************************************************************************
////////////////////////////////////////////////////////////////////////////////////
//	Function:		InFOVofCoverSpot
//	Purpose:		To determine if an object is within the coverspots field of view
//	Parameters:		Actor, the item that is to be checked on, whether or not in FOV
//					CTV_CoverSpot,  the spot which is being check on
//	Return Val:		bool, true if in FOV, false in not within FOV
//	Date:			7/5/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool InFOVofCoverSpot(CTV_CoverSpot CoverP, Actor Other)
{
	local float			result;
	local vector		t1, t2;
	local actor			HitActor;
	local vector		HitLocation, HitNormal;
	local vector		CPObject;

	HitActor = None;
	
	t1 = Vector(CoverP.Rotation);
	t2 = Normal(Other.Location - CoverP.Location);

	result = t1 dot t2;

	CPObject = CoverP.Location;

	CPObject.Z = Other.Location.Z;	// set the Z values to be even, so that the cover item is not in the way

	if ( result > 0.866 )	// give the coverspots a 60degree field of view
	{
		slog("AI : InFOVofCoverSpot(), "$Other$" is within view of "$CoverP);
		HitActor = Trace(HitLocation, HitNormal, Other.Location, CPObject);
		if ( HitActor == None || HitActor == Other )
		{
			slog("AI : InFOVofCoverSpot(), trace succeeded");
			return(TRUE);
		}
	}

	slog("AI : InFOVofCoverSpot(), "$Other$" is NOT within view of "$CoverP);
	return(FALSE);

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		FindCoverSpot
//	Purpose:		To Find the closest Cover Spot
//	Parameters:		radius		- Radius of the scanning area
//	Return Val:		bool,		whether or not a CoverSpot was found
//	Date:			7/5/99
//	Version:		3.0
//	Note:			Sets the MoveTarget to the best CoverSpot Point
////////////////////////////////////////////////////////////////////////////////////
function bool FindCoverSpot( optional float radius )
{	
	local CTV_CoverSpot	CoverP;
	local float			BestDistance, Distance;

	BestDistance = 10000;
	MoveTarget = None;

	if ( !ValidEnemy() )
		return(FALSE);

	if ( Radius <= 0 || radius > 1000 )	// must find a cover spot within 1000 units
		Radius = 1000;

	//<NOTE> radius vs RadiusVis -- I may not be able to trace to this coverspot, intended use of CP is for concealment
	// concern is that the coverspot can see the enemy..hence InFovCoverSpot()

	// find one that is not occupied
	// then get the closest one
	// get the one that can see the enemy
	foreach RadiusPathNodes( class'CTV_CoverSpot', CoverP, radius, Self.Location)
	{
		// make sure this spot is not occupied
		if ( !CoverP.bOccupied )
		{
			//who is closer to the coverspot, the enemy or me
			if ( VSize( CoverP.Location - Enemy.Location) > VSize( CoverP.Location - Location ) )
			{
				slog("AI : FindCoverSpot(), I am closer than the enemy -self="$self$"  enemy="$enemy);
				// I am closer to the cover spot than the enemy, it could be a valid choice
				if ( InFOVofCoverSpot(CoverP, Enemy) )
				{
					slog("AI : FindCoverSpot(), "$Enemy$" is within the FOV of "$CoverP);
					// Enemy is within the correct FOV for the CoverSpot
					Distance = VSize( CoverP.Location - Location );
					if (  Distance < BestDistance )
					{
						// get the closest one
						CoverSpotObject = CoverP;
						MoveTarget = CoverP;
						Destination = CoverP.Location;
						BestDistance = Distance;				
					}
				}
			}
		}
	}

	if ( MoveTarget != None )
	{
		dlog("AI : FindCoverSpot() - CoverSpot was found -"$CoverSpotObject);
		// mark the cover spot as occupied
		CoverSpotObject.bOccupied = TRUE;
		return( TRUE );
	}
	else
	{
		dlog("AI : FindCoverSpot() - CoverSpot was NOT found   :"$Self);
		return( FALSE );
	}
	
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

	MoveTarget =	None;
	PathN =			None;
	BestChoice =	None;
	BestDistance=	1000.0;
	Distance=		0.000001;

	slog("AI : FindClosestNode(), searching for the closet Node to get on the network");
	foreach RadiusVisiblePathNodes( class'NavigationPoint', PathN, Radius, self.Location )
	{
		slog("AI : FindClosestNode(), Found a Path Node");
		if ( MoveTarget != PathN )	// make sure this is not the path node we were just at
		{
			Distance = VSize( PathN.Location - Self.Location);
			if ( Distance < BestDistance)
			{
//				slog("AI : FindClosestNode(), Found a Node that I can go to! = "$PathN);
				BestChoice = PathN;
				BestDistance = Distance;
			}
		}
	}
	
	if ( BestChoice != None )
	{
//		slog("AI : FindClosestNode(), found a node to go to ="$BestChoice);
		MoveTarget = BestChoice;
		Destination = BestChoice.Location;
		return( TRUE );
	}

	elog("AI : FindClosestNode(), Could not reach the network");
	return(FALSE);
}


//*****************************************************************************************************
//*****************************************************************************************************
//
//	STATES
//
//*****************************************************************************************************
//*****************************************************************************************************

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
	dlog("AI : StartupAI2, Begin  :"$Self);

	TweenToFighter(0.01);

//	SetMovePhysics();
//	if ( Physics == PHYS_Falling )
//	{
//		WaitForLanding();
//		SetPhysics(PHYS_Walking);
//	}

	if ( bTransported )
		bHidden = FALSE;

	if ( bCloaks )
		CloakDevice = Spawn( CloakDeviceClass, Self,, Self.Location, Self.Rotation);

	if ( CloakDevice == None )
	{
		bCloaks = FALSE;
		bIsCloaked = FALSE;
	}
	else
		bIsCloaked = FALSE;

	if ( bTransportsIn && !bTransported )
	{
		bHidden = FALSE;
		Acceleration = Vect(0,0,0);
		bTransported = TRUE;
//		BroadCastMessage("BeamInDeviceClass ="$BeamInDeviceClass);
		TransporterBeamIn(BeamInDeviceClass, self);
		Sleep(4.8);
	}

	if ( bIdleTillPlayer )
		GotoState('Stasis');
	else if ( bStallTillPlayer )
		GotoState('StallTillPlayer','Begin');
	else
		ChooseNextState();

}

//*****************************************************************************
//*****************************************************************************
//
//		-------		Initial Behavior States		 -------		
//
//*****************************************************************************
//*****************************************************************************

//*******************************************************************************
//	StallTillPlayer
//*******************************************************************************
State StallTillPlayer
//	State to wait to begin normal action until player is within view
//	Pawn will idle in this state, idle designated by LD or normal Idle if none designated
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
	//	StallTillPlayer:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Enable('HearNoise');
	}

	//-----------------------------------------------------------------------------
	//	StallTillPlayer:HearNoise
	//-----------------------------------------------------------------------------
	function HearNoise( float Loudness, actor Instigator )
	{
	}

	//-----------------------------------------------------------------------------
	//	StallTillPlayer:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
		ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	StallTillPlayer:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( CanTracePlayer() )
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	StallTillPlayer:Trigger
	//-----------------------------------------------------------------------------
	function Trigger( actor Other, pawn EventInstigator )
	{
		ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	StallTillPlayer:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		ChooseNextState();
	}

Begin:
	dlog("AI : StallTillPlayer, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	if ( StallAnim == '' )
		PlayIdleAnim();
	else
		PlayAnim( StallAnim, 1.0, 0.1);

	FinishAnim();

	Goto('Begin');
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
	//	Stasis:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Enable('HearNoise');
		Enable('Tick');
	}

	//-----------------------------------------------------------------------------
	//	Stasis:HearNoise
	//-----------------------------------------------------------------------------
	event HearNoise( float Loudness, actor Instigator )
	{
		ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	Stasis:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
		ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	Stasis:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( BreakStasis() )
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	Stasis:BreakStasis
	//-----------------------------------------------------------------------------
	function bool BreakStasis()
	{
		if ( ptrPlayer == None )
			ptrPlayer = GetPlayer();

		if ( VSize(ptrPlayer.Location - Location) < 1024 )
			return(TRUE);
		else
			return(FALSE);		
	}

	//-----------------------------------------------------------------------------
	//	Stasis:Trigger
	//-----------------------------------------------------------------------------
	function Trigger( actor Other, pawn EventInstigator )
	{
		ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	Stasis:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	Stasis:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		ChooseNextState();
	}


Begin:
}


//*****************************************************************************
// Ambushing
//*****************************************************************************
//	This state is designed to add some randomness to game play
//	The idea is that pawns within this state will appear at an ambushpoint
//	or at thier initial placement within the world, determined randomly
//	Pawns must have thier "Orders - OrderTag" variable set to match the
//	"NavigationPoint - OwnerTeam" variable in order to be associated with a
//	set of ambush points.  Once at thier destination, pawns will wait for an
//	enemy to come within view.
State() Ambushing
{
ignores	Tick,
		HearNoise,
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
	// Ambushing:FindAmbushPoints
	//-----------------------------------------------------------------------------
	// will find the first 10 ambush points with matching tags and pick one randomly
	// could also choose to pick none, if so pawn starts at it's placement within the level
	function AmbushPoint FindAmbushPoints()
	{
		local int			x,temp;
		local AmbushPoint	AmbushP;
		local AmbushPoint	APoints[10];
		local bool			NoPoint;

		for ( x = 0; x < 10; x++ )
			APoints[x] = None;
		AmbushP = None;
		x = 0;
		NoPoint = FALSE;
		
		foreach AllPathNodes( class'AmbushPoint', AmbushP )
		{
			if ( x < 10 )
			{
				if ( AmbushP.OwnerTeam == Self.OrderTag )
				{
					APoints[x] = AmbushP;
					x++;
				}
			}
		}

		while ( !NoPoint )
		{
			temp = Rand(x+1);

			if ( temp == x )			// give starting in placement spot an equal chance of happening
				return(None);
			if ( APoints[temp] != None )
				NoPoint = TRUE;
		}

		return( APoints[temp] );
	}

	//-----------------------------------------------------------------------------
	// Ambushing:GoToAmbushPoint
	//-----------------------------------------------------------------------------
	// moves the pawn to the correct location
	function GoToAmbushPoint()
	{
		local AmbushPoint APoint;

		APoint = FindAmbushPoints();
		dlog("AI : Ambushing, GoToAmbushPoint() - going to "$APoint$"   :"$Self);
		if (APoint != None)
		{
			SetLocation(APoint.Location);
			SetRotation(APoint.Rotation);
		}
	}

Begin:
	LastState = 'Ambushing';
	
	// make sure the pawn is not moving
	Acceleration = vect(0,0,0);		

	// pick an ambush point to go to
	GoToAmbushPoint();
	// should be at ambush point. now I'll guard

	Goto('Ambushing');

Ambushing:
	GotoState('Waiting','Begin');
}
	



//=====================================================================================================
//				**********************************************************
//									GENERAL STATES
//				**********************************************************
//=====================================================================================================
//*****************************************************************************
//	Work
//*****************************************************************************
State Work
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Work:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Work:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Enemy = None;
		bIsAttacking = FALSE;
		bStasis = FALSE;
		Acceleration = vect(0,0,0);
		Enable('HearNoise');
		Enable('Tick');
		Enable('Bump');
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('Work','Pause');

		}
	}


Begin:
	dlog("AI : Work, Begin  :"$Self);

	Goto('Waiting');

Waiting:
	dlog("AI : Work, Waiting   :"$Self);

	PlayWorkingOnWall();
	FinishAnim();

	Goto('KeepWaiting');

KeepWaiting:
	dlog("AI : Work, KeepWaiting  :"$Self);

	PlayWaiting();
	FinishAnim();

	goto('Waiting');

Pause:
	dlog("AI : Work, Pause   :"$Self);

	sleep(2);
	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');

Falling:
	dlog("AI : Work, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}



//*******************************************************************************
//	PatrolRoute
//*******************************************************************************
//	This state is designed to move a pawn along a patrol route
//	The pawn will ONLY traverse a patrol route
//  ie-> such as a soldier patroling a base
State PatrolRoute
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
		Touch,
		BeginEvent,
		EndEvent,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;


	//-----------------------------------------------------------------------------
	//	PatrolRoute:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		Enable('HearNoise');
		bCanJump = TRUE;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('PatrolRoute','Pause');
		}
	}

	//-----------------------------------------------------------------------------
	//	PatrolRoute:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	PatrolRoute:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	PatrolRoute:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('PatrolRoute','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	PatrolRoute:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('PatrolRoute','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	PatrolRoute:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('PatrolRoute', 'MoveToPatrolPoint');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	// PatrolRoute:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		local vector VelDir, OtherDir;
		local float speed;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( IsActorAnEnemy(Other) && !IsInState('Sequence') )
		{
			AddToEnemyList(Other);
			Enemy = Pawn(Other);
			GotoState('Acquisition','Begin');
		}
		else if ( Other.IsA('PlayerPawn') )
		{
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.01);
			GotoState('PatrolRoute','PauseForPlayer');
		}
		else if ( Other.IsA('Pawn') )
		{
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
			Disable('Bump');
		}
	}

	//-----------------------------------------------------------------------------
	// PatrolRoute:FindPatrolPoint
	//-----------------------------------------------------------------------------
	function bool FindPatrolPoint()
	{
		local PatrolPoint NavP;

		// this assumes the pawn was placed at least 800 units to the first patrolpoint
//<NOTE> same as alarm runners, was breaking patrol routes, RadiusPathNodes is failing..Reason-UNKNOWN
		foreach AllPathNodes( class'PatrolPoint', NavP)
//		foreach RadiusPathNodes( class'PatrolPoint', NavP, 800, Self.Location )
		{
			if ( (NavP.UserTag == Self.PatrolPointTag) || (NavP.UserTag == Self.Tag) )
			{
				OrderObject = NavP;
				dlog("AI : PatrolRoute, FindPatrolPoint() - Matched Tags");
				OrderObject = NavP;
				return(TRUE);
			}
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	// PatrolRoute:FindNextPatrolPoint
	//-----------------------------------------------------------------------------
	function bool FindNextPatrolPoint()
	{
		local NavigationPoint	temp;

		temp = PatrolPoint(OrderObject).NextPatrolPoint;
		slog("AI : FindNextPatrolPoint()  - temp="$Temp$"   OrderObject="$OrderObject$"  Next="$PatrolPoint(OrderObject).NextPatrolPoint);
		if ( temp == None )
		{
			elog("AI : PatrolRoute, FindNextPatrolPoint() - NextPatrolPoint=None   :"$Self);
			OrderObject = None;
			return(FALSE);
		}
		else
		{
			dlog("AI : PatrolRoute, FindNextPatrolPoint() - NextPatrolPoint="$Temp$"   :"$Self);
			OrderObject = Temp;
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	// PatrolRoute:SendPatrolEvent
	//-----------------------------------------------------------------------------
	function SendPatrolEvent()
	{
		local actor A;

		if( PatrolPoint(MoveTarget).Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Self, Self );
	}

Begin:
	dlog("AI : PatrolRoute, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();

	bIsAttacking = FALSE;
	Enemy = None;

	Goto('GetToPatrolPoint');

GetToPatrolPoint:
	dlog("AI : PatrolRoute, GetToPatrolPoint   :"$Self);

	if ( !FindPatrolPoint() )
	{
		elog("AI : PatrolRoute, GetToPatrolPoint - Unable to find a PatrolPoint to start at   :"$self);
		GotoState('ErrorState','Begin');
	}
	else
		Goto('PathToPatrolPoint');

PathToPatrolPoint:
	dlog("AI : PatrolRoute, PathToPatrolPoint  :"$Self);

	if ( ActorReachable( OrderObject ) )
	{
		slog("AI : PatrolRoute, GetToPatrolPoint - OrderObject directly reachable  :"$Self);
		MoveTarget = OrderObject;
		Goto('MoveToPatrolPoint');
	}
	else 
	{
		sleep(0.01);
		if ( !GetDestination() )
		{
			elog("AI : PatrolRoute, GetToPatrolPoint - Unable to get a path");
			GotoState('ErrorState','Begin');
		}
		else
			Goto('MoveToPatrolPoint');
	}

MoveToPatrolPoint:
	dlog("AI : PatrolRoute, MoveToPatrolPoint   :"$Self);

	slog("OrderObject="$OrderObject$"  MoveTarget="$MoveTarget);
	if ( SpecialPause > 0.0 )
	{
		slog("AI : PatrolRoute, MoveToPatrolPoint - SpecialPause  :"$Self);
		Acceleration = vect(0,0,0);
		TweenToPatrolStop(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	PlayWalking();
	MoveToward(MoveTarget);

	if ( bSpecialGoal )
	{
		bSpecialGoal = FALSE;
	}

	Goto('AfterMove');

AfterMove:
	dlog("AI : PatrolRoute, AfterMove   :"$Self);

	if ( OrderObject == MoveTarget )
		Goto('ArrivedAtPatrolPoint');
	else
	{
		if ( ActorReachable(OrderObject) )
		{
			MoveTarget = OrderObject;
			Goto('MoveToPatrolPoint');
		}
		else
		{
			sleep(0.01);
			if ( !GetDestination() )
			{
				elog("AI : PatrolRoute, MoveToPatrolPoint - Unable to get a path to "$MoveTarget$"  broken Patrol Path  :"$Self);
				GotoState('ErrorState','Begin');
			}
			else
				Goto('MoveToPatrolPoint');
		}
	}

ArrivedAtPatrolPoint:
	dlog("AI : PatrolRoute, ReachedPatrolPoint   :"$Self);

	SendPatrolEvent();

	if ( PatrolPoint(MoveTarget).PauseTime > 0 )
	{
		Acceleration = Vect(0,0,0);
		TweenToPatrolStop(0.1);
		FinishAnim();

		TurnTo(Location + (Patrolpoint(OrderObject)).lookdir);

		FinishInterpolation();

		PauseTime = Level.TimeSeconds;

		Goto('Pausing');
	}
	else
		Goto('GoToNextPatrolPoint');

GoToNextPatrolPoint:
	dlog("AI : PatrolRoute, GoToNextPatrolPoint   :"$Self);

	if ( !FindNextPatrolPoint() )
	{
		elog("AI : PatrolRoute, GoToNextPatrolPoint - Unable to Find Next Patrol Point    :"$Self);
		Sleep(0.01);		// sleep here a sec, in case LD messes up and doesn't set a next patrolpoint
							// should go home, but if withinrange then it will kick back to this immediately
		ChooseNextState();
	}
	else
	{
		if ( ActorReachable(OrderObject) )
		{
			MoveTarget = OrderObject;
			Goto('MoveToPatrolPoint');
		}
		else
		{
			if ( !GetDestination() )
			{
				elog("AI : PatrolRoute, MoveToPatrolPoint - Unable to get a path to "$MoveTarget$"  broken Patrol Path  :"$Self);
				GotoState('ErrorState','Begin');
			}
			else
				Goto('MoveToPatrolPoint');
		}
	}

Pausing:
	dlog("AI : PatrolRoute, Pausing   :"$Self);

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
				PlaySound( Patrolpoint(OrderObject).PatrolSound, SLOT_None, PatrolPoint(OrderObject).PatrolSoundVol, , PatrolPoint(OrderObject).PatrolSoundRad );
			PlayAnim(Patrolpoint(OrderObject).PatrolAnim);
			FinishAnim();
		}
	}
	else
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		PlayWaiting();
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("AI : PatrolRoute, CheckPauseTime   :"$Self);

	if ( (PauseTime + PatrolPoint(OrderObject).PauseTime) < Level.TimeSeconds )
		Goto('GoToNextPatrolPoint');
	else
		Goto('Pausing');

PauseForPlayer:
	dlog("AI : PatrolRoute, PauseForPlayer   :"$Self);

	FinishAnim();
	Acceleration = Vect(0,0,0);
	PlayIdleAnim();
	FinishAnim();

	Goto('MoveToPatrolPoint');

StartJump:
	dlog("AI : PatrolRoute, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : PatrolRoute, Jumped   :"$Self);

	PlayInAir();
	FinishAnim();
Falling:
	WaitForLanding();
	
	Goto('Jumped');

Landed:
	dlog("AI : PatrolRoute, Landed   :"$Self);
	
	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('MoveToPatrolPoint');

Pause:
	dlog("AI : PatrolRoute, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');
}


//*******************************************************************************
//	RandPatrolRoute
//*******************************************************************************
//	This state is designed to move a pawn along a patrol route
//	Pawns in this state move to assigned patrol points but ignore the nextpatrol field
State RandPatrolRoute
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		Enable('HearNoise');
		bCanJump = TRUE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('RandPatrolRoute','Pause');
		}
	}

	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('RandPatrolRoute','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('RandPatrolRoute','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('RandPatrolRoute', 'MoveToPatrolPoint');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	// RandPatrolRoute:FindPatrolPoint
	//-----------------------------------------------------------------------------
	function bool FindPatrolPoint()
	{
		local PatrolPoint NavP;

		foreach RadiusPathNodes(class'PatrolPoint', NavP, SightRadius, Self.Location)
		{
			if ( (NavP.UserTag == Self.Tag) || (NavP.UserTag == Self.PatrolPointTag) )
			{
				dlog("AI : RandPatrolRoute, FindPatrolPoint() - Matched Tags");
				OrderObject = NavP;
				return(TRUE);
			}
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	// RandPatrolRoute:AltFindNextPatrolPoint
	//-----------------------------------------------------------------------------
	function bool AltFindNextPatrolPoint()
	{
		local PatrolPoint		NavP;
		local PatrolPoint		PatrolPoints[10];
		local int				PatrolPointCount;
		local int				Choice;

		PatrolPointCount = 0;

		//<NOTE> this is a secondary test.  first test failed...
		// LD's placed PatrolPoints greater than 800 units apart
		foreach AllPathNodes( class'PatrolPoint', NavP )
		{
			if ( ((NavP.UserTag == Self.Tag) || (NavP.UserTag == Self.PatrolPointTag)) && (NavP != OrderObject) )
			{
				slog("AI : RandPatrolRoute, FindPatrolPoint() - Matched Tags");
				PatrolPoints[PatrolPointCount] = NavP;
				PatrolPointCount++;
				if ( PatrolPointCount >= 10 )
					break;
			}
		}

		if ( PatrolPointCount == 0 )
		{
			slog("AI : RandPatrolRoute, FindNextPatrolPoint - Could not find any patrol points to go to   :"$Self);
			OrderObject = None;
			return(FALSE);
		}
		else
		{
			Choice = Rand(PatrolPointCount);
			OrderObject = PatrolPoints[Choice];
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	// RandPatrolRoute:FindNextPatrolPoint
	//-----------------------------------------------------------------------------
	function bool FindNextPatrolPoint()
	{
		local PatrolPoint		NavP;
		local PatrolPoint		PatrolPoints[10];
		local int				PatrolPointCount;
		local int				Choice;

		PatrolPointCount = 0;

		//<NOTE> Radius vs All -- All favors a wider variety when searching through, will encourage pawn to search a wider area
		//		 Radius vs RadiusVis -- Patrol Points may not be within view of each other
//		foreach AllPathNodes( class'PatrolPoint', NavP )
		foreach RadiusPathNodes( class'PatrolPoint', NavP, 800 )
		{
			if ( ((NavP.UserTag == Self.Tag) || (NavP.UserTag == Self.PatrolPointTag)) && (NavP != OrderObject) )
			{
				slog("AI : RandPatrolRoute, FindPatrolPoint() - Matched Tags");
				PatrolPoints[PatrolPointCount] = NavP;
				PatrolPointCount++;
				if ( PatrolPointCount >= 10 )
					break;
			}
		}

		if ( PatrolPointCount == 0 )
		{
			slog("AI : RandPatrolRoute, FindNextPatrolPoint - Could not find any patrol points to go to   :"$Self);
			OrderObject = None;
			return(FALSE);
		}
		else
		{
			Choice = Rand(PatrolPointCount);
			OrderObject = PatrolPoints[Choice];
			return(TRUE);
		}
	}

Begin:
	dlog("AI : RandPatrolRoute, Begin   :"$Self);

	bIsAttacking = FALSE;
	Enemy = None;

	Goto('GetToPatrolPoint');

GetToPatrolPoint:
	dlog("AI : RandPatrolRoute, GetToPatrolPoint   :"$Self);

	if ( !FindPatrolPoint() )
	{
		elog("AI : RandPatrolRoute, GetToPatrolPoint - Unable to find a PatrolPoint to start at   :"$self);
		Orders=Waiter;
		ChooseNextState();
	}

	Goto('FindRouteToPoint');

FindRouteToPoint:
	dlog("AI : RandPatrolRoute, FindRouteToPoint   :"$Self);

	if ( ActorReachable( OrderObject ) )
	{
		slog("AI : RandPatrolRoute, GetToPatrolPoint - OrderObject directly reachable  :"$Self);
		MoveTarget = OrderObject;
		Goto('MoveToPatrolPoint');
	}
	else if ( !GetDestination() )
	{
		elog("AI : RandPatrolRoute, GetToPatrolPoint - Can't reach PatrolPoint("$OrderObject$")   :"$self);
		Orders=Waiter;
		ChooseNextState();
	}
	else
	{
		Goto('MoveToPatrolPoint');
	}


MoveToPatrolPoint:
	dlog("AI : RandPatrolRoute, MoveToPatrolPoint   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	PlayWalking();
	MoveToward(MoveTarget);

	if ( bSpecialGoal )
	{
		bSpecialGoal = FALSE;
	}

	Goto('GotToNode');

GotToNode:
	dlog("AI : RandPatrolRoute, GotToNode   :"$Self);

	if ( OrderObject == MoveTarget )
		Goto('ArrivedAtPatrolPoint');
	else
		Goto('FindRouteToPoint');

ArrivedAtPatrolPoint:
	dlog("AI : RandPatrolRoute, ReachedPatrolPoint   :"$Self);


	if ( PatrolPoint(MoveTarget).PauseTime > 0 )
	{
		Acceleration = Vect(0,0,0);

		TweenToPatrolStop(0.1);
		FinishAnim();

		TurnTo(Location + (Patrolpoint(OrderObject)).lookdir);
		
		FinishInterpolation();

		PauseTime = Level.TimeSeconds;

		Goto('Pausing');
	}
	else
		Goto('GoToNextPatrolPoint');

GoToNextPatrolPoint:
	dlog("AI : RandPatrolRoute, GoToNextPatrolPoint   :"$Self);

	if ( !FindNextPatrolPoint() )
	{
		elog("AI : RandPatrolRoute, GoToNextPatrolPoint - Unable to Find Next Patrol Point    :"$Self);
		Orders=Waiter;
		ChooseNextState();
	}
	else if ( !AltFindNextPatrolPoint() )
	{
		sleep(0.01);
		elog("AI : RandPatrolRoute, GoToNextPatrolPoint - Unable to Find Next Patrol Point-Alt Method    :"$Self);
		Orders=Waiter;
		ChooseNextState();
	}
	else
		Goto('FindRouteToPoint');

Pausing:
	dlog("AI : RandPatrolRoute, Pausing   :"$Self);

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
			PlayWaiting();
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("AI : RandPatrolRoute, CheckPauseTime   :"$Self);

	if ( (PauseTime + PatrolPoint(OrderObject).PauseTime) < Level.TimeSeconds )
	{
		Goto('GoToNextPatrolPoint');
	}
	else
	{
		Goto('Pausing');
	}

StartJump:
	dlog("AI : RandPatrolRoute, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : RandPatrolRoute, Jumped   :"$Self);


	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : RandPatrolRoute, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('MoveToPatrolPoint');

Pause:
	dlog("AI : PatrolRoute, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');
}


//*****************************************************************************
//	Roaming
//*****************************************************************************
// This state causes the pawn to "Roam" from pathnode to pathnode randomly
State Roaming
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Roaming:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		Enable('HearNoise');
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		bCanJump = FALSE;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('Roaming','Pause');
		}
		OrderObject = None;
		LastRoamPoint = None;
		MoveTarget = None;
	}

	//-----------------------------------------------------------------------------
	//	Roaming:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Roaming:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Roaming:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
	}

	//-----------------------------------------------------------------------------
	//	Roaming:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('Roaming','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Roaming:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Roaming','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	Roaming:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Roaming','Roaming');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Roaming:PickTheRoamTarget
	//-----------------------------------------------------------------------------
	function Bool PickTheRoamTarget()
	{
		local actor				temp;
		local int				i, choice;
		local NavigationPoint	NavP;

		// clear out the nav point list
		for ( i = 0; i < 10; i++ )
			NavPoints[i] = None;

		//<NOTE> Radius vs Radius Vis --- Rule of Roaming is that last pathnode can not be returned to
		//	in the case of short hallways, small rooms, etc...there may only be 2 visible nodes.  
		//  |-P-| - the pawn ( P ) is in the middle of a hallway where only 2 visible pathnodes can be seen
		//	doors and movers hamper visibility as well, ie-> defiant missions
		i = 0;
		foreach RadiusPathNodes( class'NavigationPoint', NavP, 800, Self.Location )
		{
			if ( i == 10 )	// break out if the buffer is full
				break;

			if ((NavP != OrderObject) && (NavP != LastRoamPoint) )	// filter out current spot and last spot
			{
				// use actor reachable here, since already on the network( in theory ) rather than findpathtoward()
				// assumed straight line between navigation points
				// assumed that started out in a position where a navigation point can be reached directly
				if ( ActorReachable(NavP) )
				{
					slog("AI : Roaming, PickTheRoamTarget(), added node -"$NavP);
					NavPoints[i] = NavP;
					i++;
				}
			}
		}
		
		if ( i == 0 )
		{
			if ( SetLastNode() && (LastRoamCount < 1) )	// couldn't find any new nodes to go to, set targets and note that
				return( TRUE );
			else
			{
				dlog("AI : Roaming, PickTheRoamTarget - Unable to go to last node, and no new ones found  :"$Self);
				return( FALSE );
			}
		}
		else
		{
			ResetLastNode();
			Choice = Rand(i);
			LastRoamPoint = NavigationPoint(OrderObject);
			OrderObject = NavPoints[Choice];
			Destination = OrderObject.Location;
			dlog("AI : Roaming, PickTheRoamTarget - Found a node to go to -"$OrderObject$"  :"$Self);
			return( TRUE );
		}
	}

	//-----------------------------------------------------------------------------
	//	Roaming:SetLastNode
	//-----------------------------------------------------------------------------
	function bool SetLastNode()
	{
		if ( lastRoamPoint == None )
		{
			dlog("AI : Roaming, SetLastNode() - No Last Node  :"$Self);
			return( FALSE );
		}

		OrderObject = LastRoamPoint;
		Destination = OrderObject.Location;
		LastRoamCount++;
		slog("AI : Roaming, SetLastNode() - Set OrderObject == LastRoamPoint  :"$Self);
		return( TRUE );
	}

	//-----------------------------------------------------------------------------
	//	Roaming:ResetLastNode
	//-----------------------------------------------------------------------------
	function ResetLastNode()
	{
		slog("AI : Roaming, ResetLastNode() - Reset last roam count   :"$Self);
		LastRoamCount = 0;
	}


Begin:
	dlog("AI : Roaming, Begin  :"$self);

	BadRoamCount = 0;

	//stop the pawn
	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();

	Goto('GetPossibleNodes');

GetPossibleNodes:
	dlog("AI : Roaming, GetPossibleNodes  :"$self);

	if ( !PickTheRoamTarget() )	
		GotoState('Waiting','Begin');
	else
		Goto('MoveToDestination');

MoveToDestination:
	dlog("AI : Roaming, MoveToDestination  :"$self);
	
	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Roaming');
	}
	else if ( !GetDestination() )
	{
		elog("AI : Roaming, MoveToDestination, Unable to find path to "$OrderObject$"    :"$Self);
		GotoState('Waiting','Begin');
	}
	else
		Goto('Roaming');

Roaming:
	dlog("AI : Roaming, Roaming  :"$self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	PlayWalking();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
		Goto('GotToRoamTarget');
	else
		Goto('MoveToDestination');

GotToRoamTarget:
	dlog("AI : Roaming, GotToRoamTarget  :"$self);

	if ( Orders == Waiter )
		ChooseNextState();
	
	if ( FRand() < 0.2 )
	{
		Acceleration = Vect(0,0,0);

		PlayIdleAnim();
		FinishAnim();

		PlayIdleAnim();
		FinishAnim();
	}
	BadRoamCount = 0;
	Goto('GetPossibleNodes');

StartJump:
	dlog("AI : Roaming, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : Roaming, Jumped   :"$Self);


	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : Roaming, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	OrderObject = None;
	MoveTarget = None;
	Goto('Begin');

Pause:
	dlog("AI : Roaming, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');
}


//*****************************************************************************
//	Wandering
//*****************************************************************************
//	This state is designed to have the Pawn wander from
//	one location to the next, with no purpose behind the movement
State Wandering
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Wandering:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		Enable('HearNoise');
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		bCanJump = TRUE;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('Wandering','CloakPause');
		}
	}

	//-----------------------------------------------------------------------------
	//	Wandering:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Wandering:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Wandering:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('Wandering','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Wandering:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Wandering','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	Wandering:TestDestination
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
	//	Wandering:PickDestination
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
	//	Wandering:TestChoice
	//-----------------------------------------------------------------------------
	function bool TestChoice(vector choice )
	{
		Local actor HitActor;
		Local vector HitLocation, HitNormal;

		HitActor = Trace(HitLocation, HitNormal, Choice, Location);
		if ( HitActor == None )
			return(TRUE);
		else
			return(FALSE);
	}


Begin:
	dlog("AI : Wandering, Begin   :"$Self);

	Goto('StartWandering');

StartWandering:
	dlog("AI : Wandering, StartWandering   :"$Self);

	if ( PickDestination() )
	{
		if ( TestChoice(Destination) )
		{
			FinishAnim();
			Goto('WanderLoop');
		}
	}

	FinishAnim();
	Goto('Turn');

WanderLoop:
	dlog("AI : Wandering, Wanderloop   :"$Self);

	PlayWalking();
	MoveTo(Destination);

	if ( Frand() < 0.2 )
		Goto('Pause');
	else
		Goto('StartWandering');

Pause:
	dlog("AI : Wandering, Pause   :"$Self);

	Acceleration = vect(0,0,0);			// stop moving

	PlayIdleAnim();
	FinishAnim();


	Goto( 'StartWandering' );

Turn:
	dlog("AI : Wandering, Turn   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnTo(Location + 20*VRand());
	Goto('StartWandering');

CloakPause:
	dlog("AI : Wandering, CloakPause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');

StartJump:
	dlog("AI : Wandering, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : Wandering, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : Wandering, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('Begin');
}


//*****************************************************************************
//	Waiting
//*****************************************************************************
State Waiting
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Waiting:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		if ( Health <= 0 && !IsInState('Dying') )
		{
			GotoState('Dying','Begin');
			return;
		}
		Acceleration = vect(0,0,0);
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		Enable('HearNoise');
		Enable('Tick');
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		bCanJump = TRUE;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('Waiting','Pause');
		}
	}

	//-----------------------------------------------------------------------------
	//	Waiting:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Waiting:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	
Begin:
	dlog("AI : Waiting, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	Goto('Waiting');

Waiting:
	dlog("AI : Waiting, Waiting   :"$Self);

	sleep(0.1);
	Goto('KeepWaiting');

KeepWaiting:
	dlog("AI : Waiting, KeepWaiting   :"$Self);

	PlayWaiting();
	FinishAnim();

	goto('Waiting');

Pause:
	dlog("AI : Waiting, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');

Falling:
	dlog("AI : Waiting, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}



//*****************************************************************************
//	PlayDead
//*****************************************************************************
State PlayDead
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Tick,
		TakeDamage,
		Bump,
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
	//	PlayDead:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}


Begin:
	dlog("AI : PlayDead, Begin    :"$Self);

	Acceleration = Vect(0,0,0);

	LoopAnim( PlayDeadAnim, 1.0, 0.1);
	
}







//=====================================================================================================
//				**********************************************************
//									AGGRO STATES
//				**********************************************************
//=====================================================================================================
//*****************************************************************************
//	Guarding
//*****************************************************************************
State Guarding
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//----------------------------------------------------------------------------
	//	Guarding:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Enable('HearNoise');
		bIsGuarding = TRUE;
		bCanJump = TRUE;
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('Guarding','Pause');
		}
	}
	
	//----------------------------------------------------------------------------
	//	Guarding:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	Guarding:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Guarding:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('Guarding','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Guarding:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Guarding','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Guarding:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( SpecialPause > 0 )
				Acceleration = vect(0,0,0);
			GotoState('Guarding', 'MoveToGuardPoint');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Guarding:FindAssignedGuardPoint
	//-----------------------------------------------------------------------------
	function bool FindAssignedGuardPoint()
	{
		local CTV_GuardPoint	GuardP;

//		ForEach AllPathNodes( class'CTV_GuardPoint', GuardP )
		foreach RadiusPathNodes( class'CTV_GuardPoint', GuardP, 800 )
		{
//<NOTE> add in additional tag, ie-> GuardPointTag
			if ( GuardP.Tag == Self.Tag )
			{
				OrderObject = GuardP;
				GuardPObject = GuardP;
				slog("AI : Guarding, FindAssignedGuardPoint - GuardPoint Found   :"$Self);
				return(TRUE);
			}
		}

		// no specific guard point was found
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Guarding:FindRandomGuardPoint
	//-----------------------------------------------------------------------------
	function bool FindRandomGuardPoint()
	{
		local CTV_GuardPoint	GuardP;

		foreach RadiusPathNodes( class'CTV_GuardPoint', GuardP, 800, Self.Location )
		{
			OrderObject = GuardP;
			GuardPObject = GuardP;
			slog("AI : Guarding, FindRandomGuardPoint - GuardPoint Found   :"$Self);
			return( TRUE );
		}

		// no guard points on level
		return(FALSE);
	}

Begin:
	dlog("AI : Guarding, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	bIsAttacking = FALSE;
	
FindGuardPoint:
	dlog("AI : Guarding, FindGuardPoint  :"$Self);

	if ( FindAssignedGuardPoint() )
	{
		Goto('GetToGuardPoint');
	}
	else if ( FindRandomGuardPoint() )
	{
		Goto('GetToGuardPoint');
	}
	
	Goto('NoGuardPoint');


NoGuardPoint:
	dlog("AI : Guarding, NoGuardPoint   :"$Self);

	slog("AI : Guarding, FindGuardPoint - Unable to find a guard point, going to waiting  :"$Self);
	Orders = Waiter;
	GotoState('Waiting','Begin');

GetToGuardPoint:
	dlog("AI ; Guarding, GetToGuardPoint  :"$Self);

	if ( ActorReachable( OrderObject ) )
	{
		slog("AI : Guarding, GetToGuardPoint - OrderObject directly reachable  :"$Self);
		MoveTarget = OrderObject;
		Goto('MoveToGuardPoint');
	}
	else
	{
		if ( !GetDestination() )
		{
			elog("AI : Guarding, GetToGuardPoint - Unable to get a path");
			GotoState('ErrorState','Begin');
		}
		else
			Goto('MoveToGuardPoint');
	}

MoveToGuardPoint:
	dlog("AI : Guarding, MoveToGuardPoint   :"$Self);

	if ( SpecialPause > 0.0 )
	{
//		BroadCastMessage("Special Pause");
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	LoopRunning();
	MoveToward(MoveTarget, GroundSpeed);

	if ( MoveTarget == OrderObject )
		Goto('StartGuarding');

	Goto('GetToGuardPoint');

StartGuarding:
	dlog("AI : Guarding, StartGuarding   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayWaiting();
	FinishAnim();

	Goto('StartGuarding');

StartJump:
	dlog("AI : Guarding, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : Guarding, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : Guarding, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('MoveToGuardPoint');

Pause:
	dlog("AI : Guarding, Pause   :"$Self);

	Sleep(2);
	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');

}


//*****************************************************************************
//	Grenadier
//*****************************************************************************
State Grenadier
{
ignores	HearNoise,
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//----------------------------------------------------------------------------
	//	Grenadier:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		LastGrenadeTime = 0.0; 
		if ( !bHasGrenadeAttack || numGrenades <= 0 )
		{
			elog("AI : Grenadier, BeginState() - Pawn setup as Grenadier, but can't throw grenades   :"$Self);
			Orders = Waiter;
			ChooseNextState();
		}
	}

	//----------------------------------------------------------------------------
	//	Grenadier:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
	}

	//----------------------------------------------------------------------------
	//	Grenadier:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
	}

	//----------------------------------------------------------------------------
	//	Grenadier:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
		if ( Enemy != None )
		{
			NextState = 'Grenadier';
			NextLabel = 'Attack';
			Global.ShotAt( InstigatedBy );
		}
	}

	//-----------------------------------------------------------------------------
	//	Grenadier:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Acquisition, I (" $self $") Took Damage ");
		AddToActorList2( InstigatedBy, FALSE );
		
		// whatever attacked me is an enemy
		if ( IsActorAnEnemy( InstigatedBy ) )
		{
			// am I already attacking?
			if ( Enemy != None )
			{
				// I was fighting, what attacked me is an enemy, I am not resolute, 
				// and what attacked me is not my current target eneny, going to switch targets
				if ( !bResolute && Enemy != InstigatedBy )
					Enemy = Pawn(InstigatedBy);
				NextState = 'Grenadier';
				NextLabel = 'Attack';
			}
			else // I wasn't already attacking
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
		}
		// what attacked me isn't an enemy but, I already am fighting
		else if ( Enemy != None )
		{
			NextState = 'Grenadier';
			NextLabel = 'Attack';
		}
		// what attacked me was not an enemy and I am not already fighting
		else
		{
			NextState = 'Grenadier';
			NextLabel = 'Begin';
		}
		
		// can I take damage?
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//----------------------------------------------------------------------------
	//	Grenadier:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Enemy != None  )
		{
			if ( !ValidEnemy() )
				ChooseNextState();
			else if ( VSize(Enemy.Location - Location) < AbandonGrenadierRange )
				GotoState('Grenadier','Done');
			return;
		}
		else
		{
			ScanForActors();
			CheckEnvironment();
		}
	}

	//----------------------------------------------------------------------------
	//	Grenadier:CheckEnvironment
	//-----------------------------------------------------------------------------
	function CheckEnvironment()
	{
		local int x;

		// check for enemies
		if ( IsThereAnEnemy() || CheckAwarenessRadius() || CheckOnFriendlies() )
		{
			if ( bEnemyFound )
			{
				bEnemyFound = FALSE;
				//prioritize enemy list, incase there are more than one enemy
				PrioritizeEnemyList();
				
				// choose the best enemy
				if ( !ChooseEnemy() )
				{
					// something went wrong, ChooseEnemy cannot find an enemy in the Enemy List
					elog("AI : CheckEnvironment(),  Choose Enemy Cannot find an Enemy in the enemy list  :"$Self);
					for ( x = 0; x < 10; x++ )
					{
						elog("AI : CheckEnvironment(), EnemyList[x].Item = "$EnemyList[x].Item);
					}
					return;
				}
				GotoState('Acquisition','Begin');
			}
		}
	}

	
	//-----------------------------------------------------------------------------
	//	Grenadier:MeasureDistance
	//-----------------------------------------------------------------------------
	function bool MeasureDistance()
	{
		local float DistToEnemy;

		DistToEnemy = VSize(Enemy.Location - Self.Location);

		if ( (DistToEnemy > maxGrenadeRange) || (DistToEnemy < minGrenadeRange) )
			return(FALSE);
		else
			return(TRUE);
	}

	//-----------------------------------------------------------------------------
	//	Grenadier:CheckOnThrowSafety
	//-----------------------------------------------------------------------------
	function bool CheckOnThrowSafety()
	{
		local CTV_AiPawn OtherPawn;
		local pawn Next;

		Next = Level.PawnList;

		// if there is a pawn near the enemy don't throw the grenade
		While ( Next != None )
		{
			if ( Next != Self )
			if ( Next != Enemy )
			if ( Next.Health > 0 )
			if ( Next.IsA('CTV_AiPawn') )
			if ( VSize(Enemy.Location - Next.Location) < 384 )
			{
				slog("AI : Grenadier, CheckOnThrowSafety() - Pawn within range   :"$Self);
				return(FALSE);
			}
			Next = Next.NextPawn;
		}

		return(TRUE);
	}

	//-----------------------------------------------------------------------------
	//	Grenadier:CheckOnThrowingWindow
	//-----------------------------------------------------------------------------
	function bool CheckOnThrowingWindow()
	{
		local actor		HitActor;
		local vector	HitLocation, HitNormal, extents, HandLocation;
		local rotator	hRotation;

		Extents.X = Self.CollisionRadius * 2;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight * 0.5;

		C3DGetAttachPtCoords( 'GrenadePoint', HandLocation, hRotation );

		// just do a rough trace
		HitActor = Trace(HitLocation, HitNormal, Enemy.Location, HandLocation, ,Extents); 
		if ( HitActor == None || HitActor == Enemy )
			return(TRUE);
		else
			return(FALSE);
	}

	//----------------------------------------------------------------------------
	//	Grenadier:ClearToThrowGrenade
	//-----------------------------------------------------------------------------
	function bool ClearToThrowGrenade()
	{
		if ( !MeasureDistance() )
		{
			slog("AI : Grenadier, CheckGrenadeDistance - Enemy too close or too far   :"$Self);
			return(FALSE);
		}
		else if ( !CheckOnThrowSafety() )
		{
			slog("AI : Grenadier, CheckGrenadeDistance - Another Pawn was too close to enemy to throw grenade   :"$Self);
			return(FALSE);
		}
		else if ( !CheckOnThrowingWindow() )
		{
			slog("AI : Grenadier, CheckGrenadeDistance - Something is in the way of the throw   :"$Self);
			return(FALSE);
		}
		else if ( LastGrenadeTime + GrenadeRefireRate + FRand() > Level.TimeSeconds )
		{
			slog("AI : Grenadier, CheckGrenadeDistance - Passed Checks,  RefireRate Delay   :"$Self);
			return(FALSE);
		}
		else
			return(TRUE);
	}


Begin:
	dlog("AI : Grenadier, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	PlayWaitingAgro();
	FinishAnim();

	Goto('Begin');

Attack:
	dlog("AI : Grenadier, Attack  :"$Self);

	Acceleration = Vect(0,0,0);

	if ( !ValidEnemy() )
		ChooseNextState();

	TurnToward(Enemy);		//keep facing the enemy
	
	if ( ClearToThrowGrenade() )
	{
		PlayGrenadeThrowing();
		numGrenades--;
		FinishAnim();
		if ( numGrenades <= 0 )
		{
			Orders = Waiter;
			bHasGrenadeAttack = FALSE;
			Goto('Done');
		}
	}
	else if ( !CanTraceEnemy() )
	{	
		Goto('StartWaiting');
	}

	Goto('CanIAttack');

CanIAttack:
	dlog("AI : Grenadier, CanIAttack   :"$Self);

	sleep(0.01);
	if ( !bHasRangedAttack )
		Goto('WaitToAttack');

	if ( CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents()) )
	{
		if ( LastFireTime + ReFireRate + FRand() < Level.TimeSeconds )
		{
			TurnToward(Enemy);
			PlayRangedAttack();
			FinishAnim();
		}
	}
	else
	{
		sleep(0.01);
		if ( CanFireAtEnemy(FIRE_Shoulder, Enemy, DetermineProjectileExtents()) )
		{
			if ( LastFireTime + ReFireRate + FRand() < Level.TimeSeconds )
			{
				TurnToward(Enemy);
				PlayShoulderRangedAttack();
				FinishAnim();
			}
		}
	}

	Goto('WaitToAttack');
	
WaitToAttack:
	dlog("AI : Grenadier, WaitToAttack   :"$Self);
	
	sleep(0.01);
	TurnToward(Enemy);
	PlayIdleAgro();
	FinishAnim();

	Goto('Attack');

StartWaiting:
	dlog("AI : Grenadier, StartWaiting   :"$Self);
	
	WaitTime = Level.TimeSeconds;

	Goto('Wait');

Wait:
	dlog("AI : Grenadier, Wait   :"$Self);

	if ( WaitTime + 10 + Frand() < Level.TimeSeconds )
	{
		ChooseNextState();
	}
	else
	{
		if ( CanTraceEnemy() )
			Goto('Attack');
		else
		{
			PlayIdleAgro();
			FinishAnim();
			TurnToward(Enemy);
			Goto('Wait');
		}
	}

Idle:
	dlog("AI : Grenadier, Idle   :"$Self);

	PlayIdleAgro();
	FinishAnim();
	Sleep(0.01);

	Goto('Attack');

Done:
	dlog("AI : Grenadier, Done   :"$Self);

	ChooseAttackStyle();

Falling:
	dlog("AI : Grenadier, Falling   :"$Self);
	
	WaitForLanding();
	ChooseNextState();

}


//*****************************************************************************
//	Sniper
//*****************************************************************************
State Sniper
{
ignores	HearNoise,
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//----------------------------------------------------------------------------
	//	Sniper:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
	}

	//----------------------------------------------------------------------------
	//	Sniper:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
	}

	//----------------------------------------------------------------------------
	//	Sniper:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
	}

	//----------------------------------------------------------------------------
	//	Sniper:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Sniper:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Acquisition, I (" $self $") Took Damage ");
		AddToActorList2( InstigatedBy, FALSE );
		NextState = 'Sniper';
		NextLabel = 'Attack';
		
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//----------------------------------------------------------------------------
	//	Sniper:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Enemy != None )
		{
			if ( VSize(Enemy.Location - Location) < AbandonSniperRange )
				GotoState('Sniper','Done');
			return;
		}
		else
		{
			ScanForActors();
			CheckEnvironment();
		}
	}

	//----------------------------------------------------------------------------
	//	Sniper:CheckEnvironment
	//-----------------------------------------------------------------------------
	function CheckEnvironment()
	{
		local int x;

		// check for enemies
		if ( IsThereAnEnemy() || CheckAwarenessRadius() || CheckOnFriendlies() )
		{
			if ( bEnemyFound )
			{
				bEnemyFound = FALSE;
				//prioritize enemy list, incase there are more than one enemy
				PrioritizeEnemyList();
				
				// choose the best enemy
				if ( !ChooseEnemy() )
				{
					// something went wrong, ChooseEnemy cannot find an enemy in the Enemy List
					elog("AI : CheckEnvironment(),  Choose Enemy Cannot find an Enemy in the enemy list  :"$Self);
					for ( x = 0; x < 10; x++ )
					{
						elog("AI : CheckEnvironment(), EnemyList[x].Item = "$EnemyList[x].Item);
					}
					return;
				}
				GotoState('Acquisition','Begin');
			}
		}
	}

Begin:
	dlog("AI : Sniper, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	if ( AnimSequence != 'Crch' )
		PlayCrouch();
	FinishAnim();

	sleep(0.1);
	Goto('Begin');

Attack:
	dlog("AI : Sniper, Attack  :"$Self);

	Acceleration = Vect(0,0,0);

	TurnToward(Enemy);		//keep facing the enemy
	
	if ( CanFireAtEnemy(FIRE_Crouch, Enemy, DetermineProjectileExtents()) )
	{
		PlayCrouchRangedAttack();
		FinishAnim();
	}
	else if ( !CanTraceEnemy() )
	{	
		Goto('StartWaiting');
	}

	Goto('CanIAttack');

CanIAttack:
	dlog("AI : Sniper, CanIAttack   :"$Self);

	sleep(0.1);	
	if ( LastFireTime + ReFireRate + Frand() < Level.TimeSeconds )
		Goto('Attack');
	else
		Goto('Idle');

StartWaiting:
	dlog("AI : Sniper, StartWaiting   :"$Self);
	
	WaitTime = Level.TimeSeconds;

	Goto('Wait');

Wait:
	dlog("AI : Sniper, Wait   :"$Self);

	if ( WaitTime + 10 < Level.TimeSeconds )
	{
		ChooseNextState();
	}
	else
	{
		if ( CanTraceEnemy() )
			Goto('CanIAttack');
		else
		{
			sleep(0.01);
			PlayCrouch();
			FinishAnim();
			Goto('Wait');
		}
	}

Idle:
	dlog("AI : Sniper, Idle   :"$Self);

	PlayCrouch();
	FinishAnim();
	Sleep(0.01);

	Goto('CanIAttack');

Done:
	dlog("AI : Sniper, Done   :"$Self);

	ChooseAttackStyle();

Falling:
	dlog("AI : Sniper, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');

}


//*****************************************************************************
//	HuntPawn
//*****************************************************************************
State HuntPawn
{
ignores HearNoise,
		EncroachingOn,
		EncroachedBy,
		AnimEnd,
		Touch,
		Spawned,
		GainedChild,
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
	//	HuntPawn:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bHunted = TRUE;
		bCanJump = TRUE;
		bIsAttacking = TRUE;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAtCoverSpot = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
		if ( !FindTarget() )
		{
			elog("AI : HuntPawn, BeginState() - Can't Find the Hunt Target...Going to Roaming   :"$Self);
			GotoState('HuntPawn','Done');
		}

		if ( Physics != PHYS_Walking )
			SetPhysics(PHYS_Walking);
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bIsMoving = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('HuntPawn', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Disable('Tick');
			Enable('Landed');
			GotoState('HuntPawn','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('HuntPawn','Landed');
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
			return;
		
		if ( CanTraceEnemy() )
		{
			bHunted = TRUE;
			ChooseAttackStyle();
		}
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( ValidEnemy() && (Other == Enemy) )
		{
			bHunted = TRUE;
			ChooseAttackStyle();
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
		}
		Global.Bump(Other);

	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : HuntPawn, I (" $self $") Took Damage ");
		if ( InstigatedBy == Enemy )
		{
			bHunted = TRUE;
			NextState = 'Acquisition';
			NextLabel = 'Begin';
		}
		else if ( IsActorAnEnemy(InstigatedBy) )
		{
			bHunted = TRUE;
			NextState = 'Acquisition';
			NextLabel = 'Begin';
			Enemy = Pawn(InstigatedBy);
		}
		else
		{
			AddToActorList2( InstigatedBy, TRUE );
			NextState = 'HuntPawn';
			NextLabel = 'Begin';
		}

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	HuntPawn:FindTarget
	//-----------------------------------------------------------------------------
	function bool FindTarget()
	{
		local Pawn	HateTarget;

		if ( HatedTag == '' )
		{
			elog("AI : HuntPawn, FindTarget() - HatedTag not set   :"$Self);
			return(FALSE);
		}

		HateTarget = None;

		foreach AllPawns( class'Pawn', HateTarget, Self.HatedTag )
		{
			break;
		}

		if ( HateTarget == None )
		{
			elog("AI : HuntPawn, FindTarget() - Can't Find HuntTarget  :"$Self);
			return(FALSE);
		}

		Enemy = HateTarget;
		return(TRUE);
	}

Begin:
	dlog("AI : HuntPawn, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('GetToTarget');

GetToTarget:
	dlog("AI : HuntPawn, GetToTarget   :"$Self);

	OrderObject = Enemy;

	Goto('NavigateToTarget');

NavigateToTarget:
	dlog("AI : HuntPawn, NavigateToTarget   :"$Self);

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
	{
		Goto('NoRoute');
	}

Moving:
	dlog("AI : HuntPawn, Moving   :"$Self);

	// handle doors/lifts
	if ( SpecialPause > 0.0 )
	{
		Disable('AnimEnd');
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		Enable('AnimEnd');
		SpecialPause = 0.0;
	}

	LoopRunning();
	MoveToward(MoveTarget);

	Goto('GotToNode');

GotToNode:
	dlog("AI : HuntPawn, GotToNode    :"$Self);

	if ( MoveTarget == OrderObject )
		Goto('Begin');
	else
		Goto('NavigateToTarget');

NoRoute:
	dlog("AI : HuntPawn, NoRoute   :"$Self);

	elog("AI : HuntPawn, NoRoute - Can't Find a route to the Target   :"$Self);

	Goto('Done');

Done:
	dlog("AI : HuntPawn, Done    :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	bHunted = TRUE;

	ChooseNextState();

StartJump:
	dlog("AI : Hunting, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : HuntPawn, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	FinishAnim();
	
	Goto('Jumped');

Landed:
	dlog("AI : HuntPawn, Landed   :"$Self);

	TakeFallingDamage();

	SetPhysics(PHYS_Walking);
	PlayLanding();
	Acceleration = Vect(0,0,0);
	FinishAnim();

	Enable('Tick');	

	Goto('GotToNode');

}

//*****************************************************************************
//	Hunting
//*****************************************************************************
//	This state will cause the pawn to "Hunt" down the player on the level
//	The pawn will be seeking the player out and will attack when it does see
//	the player
State Hunting
{
ignores HearNoise,
		EncroachingOn,
		EncroachedBy,
		AnimEnd,
		Touch,
		Spawned,
		GainedChild,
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
	//	Hunting:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bHunted = TRUE;
		bCanJump = TRUE;
		bIsAttacking = TRUE;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAtCoverSpot = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;

		if ( Physics != PHYS_Walking )
			SetPhysics(PHYS_Walking);
	}

	//-----------------------------------------------------------------------------
	//	Hunting:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bIsMoving = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	Hunting:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Hunting:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Disable('Tick');
			Enable('Landed');
			GotoState('Hunting','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Hunting:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Hunting','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Hunting:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
			return;

		if ( CanTraceEnemy() )
		{
			bHunted=TRUE;		
			ChooseAttackStyle();
		}

	}

	//-----------------------------------------------------------------------------
	//	Hunting:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
		}
		Global.Bump(Other);

	}

	//-----------------------------------------------------------------------------
	//	Hunting:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Hunting', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Hunting:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Hunting, I (" $self $") Took Damage ");
		
		if ( InstigatedBy == Enemy )
		{
			bHunted = TRUE;
			NextState = 'Acquisition';
			NextLabel = 'Begin';
		}
		else if ( IsActorAnEnemy(InstigatedBy) )
		{
			bHunted = TRUE;
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextState = 'Begin';
		}
		else
		{
			AddToActorList2( InstigatedBy, TRUE );
			NextState = 'Hunting';
			NextLabel = 'Begin';
		}

		// if can't take damage, still react
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Hunting:GetAlternativePursuitAction
	//-----------------------------------------------------------------------------
	function bool GetAlternativePursuitAction()
	{
		local Actor				HitObject;
		local NavigationPoint	NavP, BestNavP;
		local Vector			NavLoc, HitLocation, HitNormal;

		foreach RadiusVisiblePathNodes( class'NavigationPoint', NavP, 800, Enemy.Location )
		{
			NavLoc = NavP.Location;
			NavLoc.Z += Self.CollisionHeight;

			OrderObject = NavP;
			if ( GetDestination() )
				return(TRUE);
		}

		OrderObject = None;
		return(FALSE);
	}

Begin:
	dlog("AI : Hunting, Begin   :"$Self);

	if ( ptrPlayer == None )
		ptrPlayer = GetPlayer();

	Enemy = ptrPlayer;

	if ( !ValidEnemy() )
	{
		dlog("AI : Hunting, Begin - Non-Valid Enemy - Going to Wait State  :"$Self);
		bHunted = TRUE;
		ChooseNextState();
	}

	Goto('StartSearchForNode');

StartSearchForNode:
	dlog("AI : Hunting, StartSearchForNode    :"$Self);

	sleep(0.01);
	StartSearch(Enemy);

KeepSearching:
	dlog("AI : Hunting, KeepSearching   :"$Self);

	SearchForReachableNodes(Enemy);
	if ( !DoneSearching() )
	{
		sleep(0.01);
		Goto('KeepSearching');
	}
	else
		Goto('DoneSearching');

DoneSearching:
	dlog("AI : Hunting, DoneSearching    :"$Self);

	sleep(0.01);
	if ( OrderObject == None )
		Goto('FindRouteToPlayer');
	else
		Goto('AlternativeMove');

FindRouteToPlayer:
	dlog("AI : Hunting, FindRouteToPlayer   :"$Self);

	// do the dreaded test, all fast checks have failed
	sleep(0.01);
	OrderObject = ptrPlayer;
	if ( GetDestination() )
	{
		sleep(0.01);
		Destination = MoveTarget.Location;
		DupMoveTarget = MoveTarget;
		SetMoveTarget();
		Goto('Moving');
	}
	else
		Goto('CheckForAlternativeAction');

CheckForAlternativeAction:
	dlog("AI : Hunting, CheckForAlternativeAction   :"$Self);

	sleep(0.01);
	if ( !bHasRangedAttack )
	{
		dlog("AI : Hunting, CheckForAlternativeAction - No Ranged Attack, going to wait  :"$Self);
		Goto('Wait');
	}
	else if ( FindReachableNodeNearMeThatCanSeeActor(Enemy) )
	{
		sleep(0.01);
		Goto('AlternativeMove');
	}
	else
	{
		dlog("AI : Hunting, CheckForAlternativeAction - No Alternative Action, going to wait  :"$Self);
		Goto('Wait');
	}

AlternativeMove:
	dlog("AI : Hunting, AlternativeMove   :"$Self);
	
	sleep(0.01);
	if ( ActorReachable(OrderObject) )
	{
		slog("AI : Hunting, AlternativeMove  - OrderObject("$OrderObject$") is directly reachable  :"$Self);
		sleep(0.01);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else
	{
		sleep(0.01);
		if ( GetDestination() )
		{
			sleep(0.01);
			slog("AI : Hunting, AlternativeMove  - Got a path to alternative object("$OrderObject$")  :"$Self);
			Goto('Moving');
		}
		else
		{
			slog("AI : Hunting, AlternativeMove - Unable to do anything, going to wait  :"$Self);
			Goto('Wait');
		}
	}

Moving:
	dlog("AI : Hunting, Moving   MoveTarget="$MoveTarget$"   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	Destination = MoveTarget.Location;
	LoopRunning();
	MoveToward(MoveTarget);	// move to the target
	if ( bSpecialGoal )
	{
		bSpecialGoal = FALSE;
		bIsMoving = FALSE;
		Goto('SpecialNavigate');
	}

	Goto('AlternativeMove');

SpecialNavigate:
	dlog("AI : Hunting, SpecialNavigate   :"$Self);

	if (SpecialPause > 0.0)
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	Goto('FindRouteToPlayer');
	
Wait:
	dlog("AI : Hunting, Wait   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();
	PlayWaitingAgro();
	FinishAnim();

	Goto('Begin');


StartJump:
	dlog("AI : Hunting, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : Hunting, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	FinishAnim();
	
	Goto('Jumped');

Landed:
	dlog("AI : Hunting, Landed   :"$Self);

	TakeFallingDamage();

	SetPhysics(PHYS_Walking);
	PlayLanding();
	Acceleration = Vect(0,0,0);
	FinishAnim();

	Enable('Tick');	

	Goto('FindRouteToPlayer');
}



//*****************************************************************************
//*****************************************************************************
//
//	------	Initial Reaction States   ------
//
//*****************************************************************************
//*****************************************************************************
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Acquisition:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Acquisition, I (" $self $") Took Damage ");
		AddToActorList2( InstigatedBy, FALSE );
		NextState = 'Acquisition';
		NextLabel = 'WhatToDo';
		
		if ( !CanTakeDamage(DamageType, InstigatedBy) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("AI : Acquisition, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	if ( Self.Health < 0 )
	{
		elog("AI : Acquisition, Begin - Pawn detected with <0 health");
		GotoState('ErrorState','Begin');
	}

	if ( bIsAttacking )
		Goto('Attack');

	Acceleration = Vect(0,0,0);

	if ( Orders != Sniper )
	{
		x = DetermineTurnDirection(Enemy);
		if ( x == 1 )
			PlayTurnRight();
		else if ( x == 2 );
			PlayTurnLeft();

		TurnToward(Enemy);

		PlayAlertedAnim();		
		FinishAnim();
	}

	Goto('WhatToDo');

WhatToDo:
	dlog("AI : Acquisition, WhatToDo   :"$Self);

	// calculate the distance, am I too far to figure out what it is
	if( DetermineDistanceToEnemy() > ((Self.SightRadius*Self.SightRadius)*0.75) && (Orders!=Sniper && Orders!=Grenadier))
	{
		GotoState('Investigate','Begin');
	}

	Goto('LeadPlayer');

LeadPlayer:
	dlog("AI : Acquisition, LeadPlayer    :"$Self);

	if ( bLeadPlayer && !bCompletedLeadSequence )
	{
		GotoState('LeadPlayer','Begin');
	}
	
	Goto('FollowPlayer');

FollowPlayer:
	dlog("AI : Acquisition, FollowPlayer  :"$Self);

	if ( bFollowPlayer )
	{
		GotoState('FollowPlayer','Begin');
	}

	Goto('AlarmRunner');

AlarmRunner:
	dlog("AI : Acquisition, AlarmRunner   :"$Self);

	// am I supposed to trigger the alarm?
	if ( bAlarmRunner )
	{
		if ( !bInformed )
			AlertMyFriends();
		bAlarmRunner = FALSE;
		GotoState('Sequence','Begin');
	}

	Goto('ReadyToAttack');

ReadyToAttack:
	dlog("AI : Acquisition, ReadyToAttack   :"$Self);

	if ( !bInformed )
		AlertMyFriends();
	Goto('Attack');

Attack:
	dlog("AI : Acquisition, Attack   :"$Self);

	if ( Orders == Sniper )
	{
		GotoState('Sniper','Attack');
	}
	else if ( Orders == Grenadier )
	{
		GotoState('Grenadier','Attack');
	}
	else if ( FRand() > Aggressiveness && bHasRangedAttack )
	{
		NextState = 'DefensiveStance';
		NextLabel = 'Begin';
		GotoState('CoverSpotAttack','Begin');
	}
	else
		ChooseAttackStyle();		

Falling:
	dlog("AI : Acquisition, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}

//*****************************************************************************
//	FollowPlayer
//*****************************************************************************
State FollowPlayer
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	FollowPlayer:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bCanJump = TRUE;
		bIsFollowing = TRUE;
		bAtCoverSpot = FALSE;
		bIsMoving = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
	}

	//-----------------------------------------------------------------------------
	//	FollowPlayer:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		bIsFollowing = FALSE;
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	FollowPlayer:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{

		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;
		
		if ( bHasRangedAttack )
		{
			if ( IsActorAnEnemy(InstigatedBy) )
			{
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'ReadyToAttack';
			}						
			else
			{
				NextState = 'FollowPlayer';
				NextLabel = 'Begin';
			}
		}
		else
		{
			NextState = 'FollowPlayer';
			NextLabel = 'Begin';
		}

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	FollowPlayer:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics==PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping' )
			return;

		ScanForActors();
		if ( FRand() < Alertness )
			CheckEnvironment();

		if( (VSize(Enemy.Location - Self.Location) < (LagDistance*0.7)) && bIsMoving )
		{
			bIsMoving = FALSE;
			GotoState('FollowPlayer','Waiting');
		}
		
	}

	//-----------------------------------------------------------------------------
	//	FollowPlayer:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('FollowPlayer', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	FollowPlayer:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('FollowPlayer','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	FollowPlayer:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('FollowPlayer','Landed');
	}

Begin:
	dlog("AI : FollowPlayer, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('StartFollowing');

StartFollowing:
	dlog("AI : FollowPlayer, StartFollowing   :"$Self);

	if ( FindNodeNearActor(Enemy) )
		Goto('PlotCourse');
	else
		Goto('CantMove');

PlotCourse:
	dlog("AI : FollowPlayer, PlotCourse   :"$Self);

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
		Goto('CantMove');

Moving:
	dlog("AI : FollowPlayer, Moving   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToPatrolStop(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	if ( (Enemy.GetAnimGroup(Enemy.AnimSequence) == 'Running') || (VSize(Enemy.Location - Self.Location) > 2*LagDistance) )
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		LoopRunning();
	}
	else
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
		PlayWalking();
	}
	bIsMoving = TRUE;
	MoveToward(MoveTarget);

	Goto('GotThere');

GotThere:
	dlog("AI : FollowPlayer, GotThere   :"$Self);

	if ( OrderObject == MoveTarget )
		Goto('There');
	else
		Goto('PlotCourse');

There:
	dlog("AI : FollowPlayer, There   :"$Self);

	if ( VSize(Enemy.Location - Self.Location) > LagDistance )
		Goto('StartFollowing');
	else
	{
		bIsMoving = FALSE;
	
		Acceleration = Vect(0,0,0);

		PlayWaiting();
		FinishAnim();
	}

	Goto('There');

CantMove:
	dlog("AI : FollowPlayer, CantMove   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();

	elog("AI : FollowPlayer, CantMove - Going back to default orders, can't move  :"$Self);
	ChooseNextState();

Waiting:
	dlog("AI : FollowPlayer, Waiting   :"$Self);

	bIsMoving = FALSE;

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);
	TweenToPatrolStop(0.1);
	FinishAnim();

	Goto('Wait');

Wait:
	dlog("AI : FollowPlayer, Wait   :"$Self);

	if ( VSize(Enemy.Location - Self.Location) > LagDistance )
		Goto('Begin');
	else
	{
		TurnToward(Enemy);
		PlayIdleAnim();
		FinishAnim();
	}

	Goto('Wait');

StartJump:
	dlog("AI : FollowPlayer, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : FollowPlayer, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : FollowPlayer, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('Begin');
}

//*****************************************************************************
//	LeadPlayer
//*****************************************************************************
State LeadPlayer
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
	//	LeadPlayer:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bCanJump = TRUE;
		bIsLeading = TRUE;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAtCoverSpot = FALSE;
		bIsMoving = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
		Disable('Tick');
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		bIsLeading = FALSE;
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('LeadPlayer', 'Moving');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('LeadPlayer', 'AdjustFromWall');
			}
			else
				GotoState('LeadPlayer','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DeltaTime )
	{
		if ( Physics==PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping' )
			return;

		ScanForActors();
		if ( FRand() < Alertness )
			CheckEnvironment();

		if (( VSize(Enemy.Location - Self.Location) > (LagDistance+Self.CollisionRadius*2) ) && ( GetAnimGroup(AnimSequence) != 'Waiting' ) && (bIsMoving) && !CanTracePlayer() )
		{
			dlog("AI : LeadPlayer, Tick() - Going To WaitForPlayer  :"$Self);
			Disable('Tick');
			bIsMoving = FALSE;
			GotoState('LeadPlayer','WaitForPlayer');
		}
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('LeadPlayer','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('LeadPlayer','Landed');
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, FALSE );
		
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'AlarmRunner';
		}
		else
		{
//			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'ReadyToAttack';
		}
		if ( !CanTakeDamage(DamageType, InstigatedBy) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:FindNextLeadPoint
	//-----------------------------------------------------------------------------
	function bool FindNextLeadPoint()
	{
		local NavigationPoint	temp;

		temp = CTV_LeadPoint(OrderObject).NextLeadPoint;
		slog("AI : FindNextLeadPoint()  - temp="$Temp$"   OrderObject="$OrderObject$"  Next="$CTV_LeadPoint(OrderObject).NextLeadPoint);
		if ( temp == None )
		{
			dlog("AI : LeadPlayer, FindNextLeadPoint() - NextLeadPoint=None   :"$Self);
			OrderObject = None;
			return(FALSE);
		}
		else
		{
			dlog("AI : LeadPlayer, FindNextLeadPoint() - NextLeadPoint="$Temp$"   :"$Self);
			OrderObject = Temp;
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	//	LeadPlayer:FindStartLeadPoint
	//-----------------------------------------------------------------------------
	function bool FindStartLeadPoint()
	{
		local CTV_LeadPoint		LPoint, NextPoint;

		if ( LastLeadPointReached != None && !bCompletedLeadSequence )
		{
			NextPoint = LastLeadPointReached.NextLeadPoint;
			if ( NextPoint != None )
			{
				OrderObject = NextPoint;
				return(TRUE);
			}	
			else
				return(FALSE);
		}
		else
		{
			//<NOTE> trusting LD's on this.  Hopefully they will place pawns near thier begining lead point
			foreach AllPathNodes( class'CTV_LeadPoint', LPoint )
// can't trust LD's =)
//			foreach RadiusPathNodes( class'CTV_LeadPoint', LPoint, 800 )
			{
				if ( (LPoint.Tag == Self.Tag) || (LPoint.UserTag == Self.LeadPointTag) )
					break;
			}

			if ( LPoint == None )
			{
				slog("AI : LeadPlayer, FindStartLeadPoint() - No point found  :"$Self);
				return(FALSE);
			}
			else
			{
				slog("AI : LeadPlayer, FindStartLeadPoint() - Point Found ("$LPoint$")   :"$Self);
				OrderObject = LPoint;
				return(TRUE);
			}
		}
	}


	//-----------------------------------------------------------------------------
	//	LeadPlayer:PlayFollowMe
	//-----------------------------------------------------------------------------
	function PlayFollowMe()
	{
		PlayConvPoint();
	}

Begin:
	dlog("AI : LeadPlayer, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	PlayFollowMe();
	FinishAnim();

FindStartPoint:
	dlog("AI : LeadPlayer, FindStartPoint   :"$Self);

	if ( FindStartLeadPoint() )
		Goto('GetToPoint');
	else
	{
		elog("AI : LeadPlayer, FindStartPoint - Unable to locate starting point  :"$Self);
		Goto('Done');
	}

GetToPoint:
	dlog("AI : LeadPlayer, GetToPoint   :"$Self);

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
	{
		elog("AI : LeadPlayer, GetToPoint  - Could NOT find a path to "$OrderObject$"   :"$Self);
		Goto('Done');
	}

Moving:
	dlog("AI : LeadPlayer, Moving   :"$Self);

	Enable('Tick');
	bIsMoving = TRUE;

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	LoopRunning();
	MoveToward(MoveTarget);

	Goto('GotToPoint');

GotToPoint:
	dlog("AI : LeadPlayer, GotToPoint   :"$Self);

	if ( MoveTarget == OrderObject )
	{
		slog("AI : LeadPlayer, GoToPoint    :"$Self);
		LastLeadPointReached = CTV_LeadPoint(OrderObject);
		Goto('AtLeadPoint');
	}
	else
		Goto('GetToPoint');

AtLeadPoint:
	dlog("AI : LeadPlayer, AtLeadPoint   :"$Self);

	bIsMoving = FALSE;
	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);

	if ( CTV_LeadPoint(MoveTarget).PauseTime > 0 )
	{
		Disable('Tick');

		TurnTo(Location + (CTV_LeadPoint(OrderObject)).lookdir);

		FinishInterpolation();

		PauseTime = Level.TimeSeconds;

		Goto('Pausing');
	}
	else
		Goto('GoToNextLeadPoint');

Pausing:
	dlog("AI : LeadPlayer, Pausing    :"$Self);

	if ( (CTV_LeadPoint(OrderObject).LeadAnim != '') && (CTV_LeadPoint(OrderObject).numAnims > 0) )
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		PlayAnim(CTV_LeadPoint(OrderObject).LeadAnim);
		FinishAnim();
		CTV_LeadPoint(OrderObject).AnimCount = CTV_LeadPoint(OrderObject).numAnims;
		While ( CTV_LeadPoint(OrderObject).AnimCount > 0 )
		{
			CTV_LeadPoint(OrderObject).AnimCount--;
			if (CTV_LeadPoint(OrderObject).LeadSound != None )
				PlaySound( CTV_LeadPoint(OrderObject).LeadSound );
			PlayAnim(CTV_LeadPoint(OrderObject).LeadAnim);
			FinishAnim();
		}
	}
	else
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		if ( !IsAnimating() || GetAnimGroup(AnimSequence) != 'Waiting' )
			PlayWaiting();
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("AI : LeadPoint, CheckPauseTime   :"$Self);

	if ( (PauseTime + CTV_LeadPoint(OrderObject).PauseTime) < Level.TimeSeconds )
	{
		Goto('GoToNextLeadPoint');
	}
	else
	{
		Goto('Pausing');
	}

GoToNextLeadPoint:
	dlog("AI : LeadPlayer, GoToNextLeadPoint   :"$Self);

	if ( FindNextLeadPoint() )
		Goto('GetToPoint');
	else
	{
		slog("AI : LeadPlayer, GoToNextLeadPoint - Unable to get to next lead point or no next lead point  :"$Self);
		Goto('Done');
	}

WaitForPlayer:
	dlog("AI : LeadPlayer, WaitForPlayer  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	TurnToward(Enemy);
	FinishInterpolation();

	PlayFollowMe();
	FinishAnim();

CheckIt:
	dlog("AI : LeadPlayer, CheckIt  :"$Self);

	if ( VSize(Enemy.Location - Self.Location) < 224 )
	{
		Enable('Tick');
		Goto('GetToPoint');
	}

	PlayWaiting();
	TurnToward(Enemy);
	FinishAnim();

	Goto('CheckIt');

Done:
	dlog("AI : LeadPlayer, Done   :"$Self);

	bCompletedLeadSequence = TRUE;

	if ( AfterLeadOrders == NoOrders )
		ChooseNextState();
	else
	{
		Orders = AfterLeadOrders;
		ChooseNextState();
	}

StartJump:
	dlog("AI : LeadPlayer, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : LeadPlayer, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : LeadPlayer, Landed   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('GetToPoint');

AdjustFromWall:
	dlog("AI : LeadPlayer, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('GetToPoint');
}

//*****************************************************************************
//	Interrogate
//*****************************************************************************
State Interrogate
{
	//-----------------------------------------------------------------------------
	//	Interrogate:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
	}

	//-----------------------------------------------------------------------------
	//	Interrogate:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
	}

	//-----------------------------------------------------------------------------
	//	Interrogate:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
	}

Begin:
	dlog("AI : Interrogate, Begin   :"$Self);
//	BroadCastMessage("Interrogate");

	GotoState('Acquisition','Begin');
	
}

//*****************************************************************************
//	Investigate
//*****************************************************************************
State Investigate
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
	//	Investigate:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bCanJump = TRUE;
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		SearchTime = Level.TimeSeconds;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('Investigate','Pause');
		}
	}

	//-----------------------------------------------------------------------------
	//	Investigate:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Investigate:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Investigate', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Investigate:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Investigate:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('Investigate','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Investigate:Landed
	//-----------------------------------------------------------------------------
	function Landed( Vector HitNormal )
	{
		GotoState('Investigate','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Investigate:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float distance;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
			return;

		distance = DetermineDistanceToEnemy();
		if ( distance < ((Self.SightRadius*Self.SightRadius)*0.75) && CanTraceEnemy() )
		{
			slog("AI : Investigate, Tick()  - Closed Range, Going to Acquisition:WhatToDo   :"$Self);
			GotoState('Acquisition','LeadPlayer');
			return;
		}
		else if ( SearchTime + TimeToSearch < Level.TimeSeconds )
		{
			ChooseNextState();
		}
	}

	//-----------------------------------------------------------------------------
	//	Investigate:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, FALSE );
		if ( bAlarmRunner )
		{
			NextState = 'Sequence';
			NextLabel = 'Begin';
		}
		else if ( InstigatedBy == Enemy || IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'ReadyToAttack';
		}
		else
		{
			NextState = 'Investigate';
			NextLabel = 'Begin';
		}
		
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, Nextlabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("AI : Investigate, Begin :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	TurnToward(Enemy);
	FinishAnim();

	if ( !FindNodeNearActor( Enemy ) )
	{
		dlog("AI : Investigate, Begin - Can't seem to get to object");
		// not sure what it is, and can't seem to get there
		GotoState('Acquisition','LeadPlayer');
	}
	slog("AI : Investigate, Begin - Moving to OrderObject ="$OrderObject);
	Goto('Investigating');

Investigating:
	dlog("AI : Investigate, Investigate :"$Self);

	if ( OrderObject == None )	// did we find an object to go to
	{
		dlog("AI : Investigate, Investigate - OrderObject = None   :"$Self);
		Goto('GotToTarget');
	}

	if ( ActorReachable( OrderObject ) )
	{
		slog("AI : Investigate, Investigating - OrderObject("$OrderObject$") directly reachable  :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( GetDestination() )
	{
		slog("AI : Investigate, Investigating - Found a Path to OrderObject :"$Self);
		Goto('Moving');
	}
	else
	{
		dlog("AI : Investigate, Investigate - Unable to find a path   :"$Self);
		Goto('GotToTarget');
	}

Moving:
	dlog("AI : Investigate, Moving   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	LoopAgroWalk();
	MoveToward(MoveTarget);

	if ( DetermineDistanceToEnemy() < ((Self.SightRadius*Self.SightRadius)*0.5) )
	{
		slog("AI : Investigate, Moving - Closed the range, can tell what it is now, going to Acquistion:WhatToDo   :"$Self);
		GotoState('Acquisition','LeadPlayer');
	}
	else if ( OrderObject == MoveTarget )
	{
		slog("AI : Investigate, Moving - MoveTarget==OrderObject  :"$Self);
		Goto('GotToTarget');
	}
	else
		Goto('GotToNode');

GotToNode:
	dlog("AI : Investigate, GotToNode :"$Self);

	Goto('Investigating');

GotToTarget:
	dlog("AI : Investigate, GotToTarget ");

	if ( (SearchObject != None && CanTraceObject( SearchObject )) || (ValidEnemy() && CanTraceEnemy()) && bHasRangedAttack )
		GotoState('Acquisition','LeadPlayer');

	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();

	ChooseNextState();

StartJump:
	dlog("AI : Investigate, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : Investigate, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Begin');

Landed:
	dlog("AI : Investigate, Landed   :"$Self);

	TakeFallingDamage();
	
	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('Begin');

Pause:
	dlog("AI : Investigate, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');


}



//*****************************************************************************
//	AggroSearch
//*****************************************************************************
State AgroSearch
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
	//	AgroSearch:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('HearNoise');
		GroundSpeed		= SetGroundSpeed * (WalkingSpeed * 0.7);
		SearchTime		= Level.TimeSeconds;
		SpecialPause	= 0.0;
		bSpecialGoal	= FALSE;
		bCanJump		= TRUE;
		SpecialGoal		= None;
		OrderObject		= None;
		
		if ( !ValidEnemy() )
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		SearchTime = 0.0;
		SearchObject = None;
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'DefensiveStance';
			NextLabel = 'Begin';
		}
		else if ( InstigatedBy == Enemy )
		{
			NextState = 'DefensiveStance';
			NextLabel = 'Begin';
		}
		else
		{	
			NextState = 'AgroSearch';
			NextLabel = 'Delay';
		}
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('AgroSearch', 'MoveThere');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('AgroSearch', 'AdjustFromWall');
			}
			else
				GotoState('AgroSearch','DoneWithRoute');
		}
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Disable('Tick');
			Enable('Landed');
			GotoState('AgroSearch','Startjump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('AgroSearch','Landed');
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local vector outVect;

		if ( !ValidEnemy() )
			return;

		if ( CheckFov( Self.Location, Self.Rotation, Enemy, SightRadius*0.7, CosFOV, outVect, FALSE, TRUE) > 0.5 )
		{
			if ( bIsGuarding || Orders==HardGuard )
				GotoState('DefendSpot','Begin');
			else
			{
				GotoState('DefensiveStance','Begin');
			}
			return;		
		}

		if ( SearchTime + TimeToSearch + Frand() < Level.TimeSeconds )
		{
			Disable('Bump');
			GotoState('AgroSearch','DoneWithRoute');
		}		
	}

	//-----------------------------------------------------------------------------
	//	AgroSearch:GetAlternativeSearchAction
	//-----------------------------------------------------------------------------
	// determines a pathnode that the pawn can go to to attack the enemy
	// exits out on first found node which the pawn can attack the enemy from
	function bool GetAlternativePursuitAction()
	{

		if ( !bHasRangedAttack )
			return(FALSE);

		if ( FindReachableNodeNearActor(Self) )
			return(TRUE);
		else
			return(FALSE);
	}


Begin:
	dlog("AI : AgroSearch, Begin  :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

DeterminePath:
	dlog("AI : AgroSearch, DeterminePath   :"$Self);

	if ( FindReachableNodeNearActor(Enemy) )
		Goto('GetThere');
	else if ( GetAlternativePursuitAction() )
		Goto('GetThere');
	else
		Goto('Delay');

GetThere:
	dlog("AI : AgroSearch, GetThere   :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('MoveThere');
	}
	else if ( GetDestination() )
	{
		Goto('MoveThere');
	}
	else
		Goto('Delay');

MoveThere:
	dlog("AI : AgroSearch, MoveThere   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	LoopAgroWalk();
	MoveToward(MoveTarget);

	Goto('GotToNode');
	
GotToNode:
	dlog("AI : AgroSearch, GotToNode   :"$Self);

	if ( MoveTarget == OrderObject )
		Goto('DoneWithRoute');
	else
		Goto('GetThere');

Delay:
	dlog("AI : AgroSearch, Delay   :"$Self);
	
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	PlayIdleAgro();
	FinishAnim();
	
	Goto('DeterminePath');

DoneWithRoute:
	dlog("AI : AgroSearch, DoneWithRoute   :"$Self);

	Disable('Tick');

	if ( SearchTime + TimeToSearch + Frand() < Level.TimeSeconds )
	{
		Enable('Tick');
		Goto('DeterminePath');
	}

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();	

	PlayIdleAgro();
	FinishAnim();

	ChooseNextState();

StartJump:
	dlog("AI : AgroSearch, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : AgroSearch, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	FinishAnim();
	
	Goto('Jumped');

Landed:
	dlog("AI : AgroSearch, Landed   :"$Self);

	TakeFallingDamage();

	SetPhysics(PHYS_Walking);
	PlayLanding();
	Acceleration = Vect(0,0,0);
	FinishAnim();

	Enable('Tick');
	Goto('DeterminePath');

AdjustFromWall:
	dlog("AI : AgroSearch, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('GotToNode');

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
		Disable('HearNoise');
		Acceleration = Vect(0,0,0);
		bCanJump = TRUE;
		GroundSpeed = SetGroundSpeed * (WalkingSpeed * 0.7);
		SearchTime = Level.TimeSeconds;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
		if ( bCloaks && bIsCloaked )
		{
			if (!HandleCloakingDevice(FALSE))
				GotoState('Searching','Pause');
		}
	}

	//-----------------------------------------------------------------------------
	//	Searching:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		SearchTime = 0.0;
		SearchObject = None;
	}

	//-----------------------------------------------------------------------------
	//	Searching:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Searching:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('Searching','Startjump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Searching:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Searching','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Searching:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Searching', 'Moving');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('Searching', 'AdjustFromWall');
			}
			else
				GotoState('Searching','GotToTarget');
		}
	}

	//-----------------------------------------------------------------------------
	//	Searching:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local vector outVect;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;
		
		if ( SearchObject == None )
		{
			SearchTime = 0.0;
			Disable('Tick');
			Disable('Bump');
			GotoState('Searching','GotToTarget');
			return;
		}

		if ( CheckFov( Self.Location, Self.Rotation, SearchObject, SightRadius*0.7, CosFOV, outVect, FALSE, TRUE) > 0.3 )
		{
			if ( IsActorAnEnemy(SearchObject) )
			{
				Enemy = Pawn(SearchObject);
				GotoState('Acquisition','WhatToDo');
				return;
			}
			else
			{
				ChooseNextState();
				return;
			}
		}

		if ( SearchTime + TimeToSearch + Frand() < Level.TimeSeconds )
		{
			Disable('Tick');
			Disable('Bump');
			GotoState('Searching','GotToTarget');
			return;
		}		

		ScanForActors();
		CheckEnvironment();
		
	}


	//-----------------------------------------------------------------------------
	//	Searching:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Searching, I (" $self $") Took Damage ");
		if ( SearchObject == InstigatedBy && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(SearchObject);
			NextState = 'Acquisition';			// the actor I am searching for just attacked me
			NextLabel = 'ReadyToAttack';
		}
		else if ( !bIsAttacking && IsActorAnEnemy(InstigatedBy) )
		{
			AddToEnemyList( InstigatedBy );				// this actor attacked me, add to my enemy list
			Pawn(InstigatedBy).AddToEnemyList( Self );		// make this actor my current enemy, I can't find the actor I am looking for
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Searching';
			NextLabel = 'SeekCover';
		}
		AddToActorList2( InstigatedBy, TRUE );		// add this actor to my actor list

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Searching:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;
		
		if ( Other == SearchObject )
		{
			if ( IsActorAnEnemy(Other) )
			{
				Enemy = Pawn(SearchObject);
				GotoState('Acquisition','Begin');
				Disable('Bump');
				return;
			}
			else
			{
				Acceleration = Vect(0,0,0);
				Disable('Tick');
				Disable('Bump');
				GotoState('Searching','GotToTarget');
				return;
			}
		}
		Global.Bump(Other);		
	}
	
	//-----------------------------------------------------------------------------
	//	Searching:HearNoise
	//-----------------------------------------------------------------------------
	event HearNoise( float Loudness, actor Instigator )
	{
	}

	//-----------------------------------------------------------------------------
	//	Searching:FindCoverSpot
	//-----------------------------------------------------------------------------
	function bool FindCoverSpot( optional float radius )
	{
		local CTV_CoverSpot	cSpot;

		//<NOTE> try out as RadiusVis, concern is that traces will fail often due to decorations, geomotry, etc..
		foreach RadiusVisiblePathNodes( class'CTV_CoverSpot', cSpot, 1024, Self.Location )
		{
			//<NOTE> no need for closest test, assumed that RadiusPathNodes will return the closest
			OrderObject = cSpot;
			CoverSpotObject = cSpot;
			return(TRUE);
		}

		return(FALSE);
	}

Begin:
	dlog("AI : Searching, Begin "$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( Enemy!=None )
		ChooseAttackStyle();

	if ( SearchObject == None )
		ChooseNextState();					

	if ( (Self.Health < (Self.Default.Health*0.80)) && (FRand() < Aggressiveness) && !bIsAttacking )
		Goto('SeekCover');

StartSearch:
	dlog("AI : Searching, StartSearch ");

	Acceleration = Vect(0,0,0);

	if ( !FindReachableNodeNearActor( SearchObject ) )
	{
		dlog("AI : Searching, StartSearch- Can't seem to get to object");
		//delay here
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		// not sure what it is, and can't seem to get there
		if ( bHasRangedAttack )
		if ( CanTraceObject(SearchObject) )
		if ( SearchObject.IsA('Pawn') )
		if ( IsActorAnEnemy(SearchObject) )
		{
			Enemy = Pawn(SearchObject);
			GotoState('Acquisition','Begin');
		}
		else
			ChooseNextState();
	}

	slog("AI : Searching, Begin - Moving to OrderObject ="$OrderObject);
	Goto('Investigate');

Investigate:
	dlog("AI : Searching, Investigate ");

	if ( ActorReachable( OrderObject ) )
	{
		MoveTarget = OrderObject;
		DupMoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( !GetDestination() )
	{
		// unable to find a path to the order object
		slog("AI : Searching, Investigate - Could Not FindPathToward() : OrderObject="$OrderObject);
		Goto('GotToTarget');
	}
	else
		Goto('Moving');

Moving:
	dlog("AI : Searching, Moving   :"$Self);

	if ( Orders == HardGuard || bIsGuarding )
	{
		// if guarding, go to the last node within the guard radius
		if ( VSize(MoveTarget.Location - GuardPObject.Location) > GuardPObject.GuardingRadius )
			Goto('GotToTarget');
	}

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	Destination = MoveTarget.Location;
	LoopAgroWalk();
	MoveToward(MoveTarget);

	Goto('GotToNode');
	
GotToNode:
	dlog("AI : Searching, GotToNode   :"$self);

	if ( MoveTarget == OrderObject )
	{
		Goto('GotToTarget');
	}
	else
		Goto('Investigate');

GotToTarget:
	dlog("AI : Searching, GotToTarget  :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(SearchObject);

	PlayIdleAgro();
	FinishAnim();

	PlayIdleAgro();
	FinishAnim();

	PlayIdleAgro();
	FinishAnim();

	slog("AI : Searching, GotToTarget : SearchTime ="$SearchTime$"  Time="$Level.TimeSeconds);
	if ( SearchTime + TimeToSearch > Level.TimeSeconds )
	{
		slog("AI : Searching, GotToTarget - StartSearch   :"$Self);
		Goto('StartSearch');
	}
	else
	{
		dlog("AI : Searching, GotToTarget - ChooseNextState()   :"$Self);
		ChooseNextState();
	}

SeekCover:
	dlog("AI : Searching, SeekCover   :"$Self);
	
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( !FindCoverSpot() )
	{
		Goto('StartSearch');
	}
	else
		Goto('GoToCoverSpot');

GotoCoverSpot:
	dlog("AI : Searching, GotoCoverSpot   :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('MovingToCoverSpot');
	}
	else if ( GetDestination() )
	{
		Goto('MovingToCoverSpot');
	}
	else
	{
		// unable to get a path to the cover spot....going to searching
		sleep(0.01);
		Goto('StartSearch');
	}


MovingToCoverSpot:
	dlog("AI : Searching, MovingToCoverSpot    :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	if ( Orders == HardGuard || bIsGuarding )
	{
		if (VSize(GuardPObject.Location - Location) > GuardPObject.GuardingRadius )
			Goto('GotToTarget');
	}

	LoopRunning();
	MoveToward(MoveTarget);
	Goto('GoingToCoverSpot');


GoingToCoverSpot:
	dlog("AI : Searching, GoingToCoverSpot   :"$Self);

	if ( MoveTarget == OrderObject )
		Goto('GotToCoverSpot');
	else
		Goto('GoToCoverSpot');

GotToCoverSpot:
	dlog("AI : Searching, GotToCoverSpot   :"$Self);

	x = DetermineTurnDirection(SearchObject);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(SearchObject);
	Goto('AtCoverSpot');

AtCoverSpot:
	dlog("AI : Searching, AtCoverSpot   :"$Self);

	Acceleration = vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	PlayIdleAgro();
	FinishAnim();

	Goto('StartSearch');	

StartJump:
	dlog("AI : Searching, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : Searching, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : Searching, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('StartSearch');

Wait:
	dlog("AI : Searching, Wait  :"$Self);

	WaitTime = Level.TimeSeconds;

Waiting:
	dlog("AI : Searching, Waiting   :"$Self);

	if ( WaitTime + TimeToSearch < Level.TimeSeconds )
	{
		ChooseNextState();
	}
	else
	{
		Acceleration = Vect(0,0,0);

		PlayWaitingAgro();
		FinishAnim();
		Goto('Waiting');
	}

Pause:
	dlog("AI : Searching, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');

AdjustFromWall:
	dlog("AI : Searching, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('GotToNode');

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
		TempEnemy = Enemy;
		bShootSpecial = FALSE;
		bCanJump = TRUE;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		if ( bCloaks && bIsCloaked )
			HandleCloakingDevice(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bShootSpecial = FALSE;
		Enemy = Pawn(TempEnemy);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
	}
	
	//-----------------------------------------------------------------------------
	//	Sequence:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Sequence:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Sequence', 'Moving');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('Sequence', 'AdjustFromWall');
			}
			else
				GotoState('Sequence','Done');
		}
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('Sequence','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('Sequence','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Sequence:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
		}
		Global.Bump( Other );
	}
	
	//-----------------------------------------------------------------------------
	//	Sequence:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Sequence, I ("$self$") Took Damage ");
		AddToActorList2( InstigatedBy, TRUE );
		if ( bGetToAlarmOrDie )
		{
			NextState = 'Sequence';
			NextLabel = 'Moving';
		}
		else
		{
			NextState = 'Acquisition';
			NextLabel = 'ReadyToAttack';
		}

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:FindNextAlarmPoint
	//-----------------------------------------------------------------------------
	function bool FindNextAlarmPoint()
	{
		local CTV_AlarmPoint Apoint;

		//<NOTE> All vs Radius - have faith that LD's place alarm points within 1200 units.  will cause failure if long run to alarm
		//		 Radius vs RadiusVis - alarm points may not be immediately visible to Pawns, given patrol routes, roaming, etc..
//		foreach AllPathNodes(class'CTV_AlarmPoint', Apoint)
		foreach RadiusPathNodes(class'CTV_AlarmPoint', Apoint, 1200)
		{
			if ( CTV_AlarmPoint(OrderObject).NextAlarmPoint == Apoint.Tag )
			{
				OrderObject = APoint;
				Destination = APoint.Location;
				
				slog("AI : Sequence, FindNextAlarmPoint, another alarm point was found  "$OrderObject$"    "$self);
				return(TRUE);
			}
		}

		slog("AI : Sequence, FindNextAlarmPoint() - No next point was found");
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:FindFirstAlarmPoint
	//-----------------------------------------------------------------------------
	function bool FindFirstAlarmPoint()
	{
		Local CTV_AlarmPoint	Apoint;

		//<NOTE> All vs Radius - have faith that LD's place alarm points within 1200 units.  will cause failure if long run between alarms
		//		 Radius vs RadiusVis - alarm points may not be immediately visible to Pawns, given that alarm points may not be within the same room/area.
		foreach AllPathNodes(class'CTV_AlarmPoint', Apoint)
		//<NOTE>10/26/00 - switched to All, Radius was failing...reason-UNKNOWN
		//		foreach RadiusPathNodes(class'CTV_AlarmPoint', Apoint, 1200)
		{
			slog("AI : Sequence, FindAlarmPoint() -"$APoint$"  Tag="$APoint.OwnerTag);
			if ( APoint.OwnerTag == self.AlarmPointTag )
			{
				OrderObject = APoint;
				Destination = APoint.Location;
				return(TRUE);	// indicate that an alarm point was found
			}
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Sequence:LoopRunning
	//-----------------------------------------------------------------------------
	function LoopRunning()
	{
		LoopAnim('RunF', 1.0, 0.05, );
	}

Begin:
	dlog("AI : Sequence, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	if ( FindFirstAlarmPoint() )
	{
		slog("AI : Sequence, GetToAlarm - An Alarm Point was found");
		Goto('GetToAlarmPoint');
	}
	else
	{
		// no alarm point was found, bail out and go back to acquisition
		elog("AI : Sequence, GetToAlarm - NO Alarm Point was found");
		Goto('Done');
	}

GetToAlarmPoint:
	dlog("AI : Sequence, GetToAlarmPoint  "$self);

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
	{
		slog("AI : Sequence, GetToAlarmPoint  - GetDestination Failed   :"$Self);
		Goto('Done');
	}

Moving:
	dlog("AI : Sequence, Moving  :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	LoopRunning();
	MoveToward(MoveTarget);
	
	if ( OrderObject == MoveTarget )
		Goto('GotToAlarmPoint');
	else
		Goto('GetToAlarmPoint');

GotToAlarmPoint:
	dlog("AI : Sequence, GotToAlarmPoint   :"$Self);

	if ( !bInformed )
		AlertMyFriends();

	if ( CTV_AlarmPoint(OrderObject).bDestroyRunner )
	{
		slog("AI : Sequence, GotToAlarmPoint  - bDestroyRunner=TRUE   :"$Self);
		Self.Destroy();
	}
	
	if ( CTV_AlarmPoint(MoveTarget).PauseTime > 0 )
	{
		Goto('Pause');
	}
	else if ( CTV_AlarmPoint(MoveTarget).ShootAtTarget != '' )
	{
		Goto('ShootAtTarget');
	}
	else
		Goto('GoToNextAlarmPoint');

Pause:
	dlog("AI : Sequence, Pausing  :"$Self);

	Acceleration = Vect(0,0,0);	// make sure he is stopped before he rotates
	
	TurnTo(Location+2000*vector(OrderObject.Rotation));

	PauseTime = Level.TimeSeconds;

	Goto('Pausing');

Pausing:
	dlog("AI : Sequence, Pausing   :"$Self);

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
			PlayIdleAnim();
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("AI : Sequence, CheckPauseTime   "$Self);

	if ( (PauseTime + CTV_AlarmPoint(MoveTarget).PauseTime) < Level.TimeSeconds )
		Goto('GoToNextAlarmPoint');
	else
		Goto('Pausing');

ShootAtTarget:
	dlog("AI : Sequence, ShootAtTarget   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);

	TurnToward(CTV_AlarmPoint(OrderObject).ShootTarget);
	FinishInterpolation();

	bShootSpecial = TRUE;
	SpecialTarget = CTV_AlarmPoint(OrderObject).ShootTarget;

	PlayRangedAttack();
	FinishAnim();
	bShootSpecial = FALSE;

	Goto('GoToNextAlarmPoint');	

GoToNextAlarmPoint:
	dlog("AI : Sequence, GoToNextAlarmPoint   :"$Self);

	if ( !FindNextAlarmPoint() )
		Goto('Done'); // No next alarm point
	else
		Goto('GetToAlarmPoint');

Done:
	dlog("AI : Sequence, Done   :"$Self);

	GotoState('Acquisition','ReadyToAttack');

StartJump:
	dlog("AI : Sequence, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : Sequence, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : Sequence, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('Moving');

AdjustFromWall:
	dlog("AI : Sequence, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('Moving');

}


//
//-------		TRANSITIONAL STATES		 -------		
//

//*****************************************************************************
//	KilledPlayer
//*****************************************************************************
State KilledPlayer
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
		UnTouch,
		Attach,
		Detach,
		Tick,
		Bump,
		HearNoise,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	KilledPlayer:PlayTauntAnim
	//-----------------------------------------------------------------------------
	function PlayTauntAnim()
	{
		local int Choice;

		Choice = Rand(3);

		if ( Choice == 0 )
			PlayConvWTF1();
		else if ( Choice == 1)
			PlayConvPoint();
		else
			PlayConvMad();
	}

Begin:
	dlog("AI : KilledPlayer, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();

	TurnToward(Enemy);

	PlayTauntAnim();
	FinishAnim();

	ChooseNextState();

Falling:
	dlog("AI : KilledPlayer, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');

}

//*****************************************************************************
//	GoHome
//*****************************************************************************
// Causes the pawn to return to it's default location
// used for when the pawns get pulled off of thier route by the player
State GoHome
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
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		bCanJump = TRUE;
		Enable('HearNoise');
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
		if ( bCloaks && bIsCloaked )
		{
			if ( !HandleCloakingDevice(FALSE) )
				GotoState('GoHome','Pause');
		}
	}

	//-----------------------------------------------------------------------------
	//	GoHome:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	GoHome:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	GoHome:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('GoHome', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	GoHome:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('GoHome','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	GoHome:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('GoHome','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	GoHome:CheckForNavPointsNearStartLocation
	//-----------------------------------------------------------------------------
	function NavigationPoint CheckForNavPointsNearStartLocation()
	{
		Local NavigationPoint	NavP, BestChoice;
		Local Float				BestDistance, Distance;

		BestDistance = 1000;
		Distance = 0;
		NavP = None;
		BestChoice = None;

		slog("AI : GoHome, CheckForNavPointsNearStartLocation() - StartingLocation = "$StartingLocation$"  :"$Self);

		if ( StartingLocation == Vect(0,0,0) )
		{
			elog("AI : GoHome, CheckForNavPointsNearStartLocation() - StartingLocation Not Set  "$StartingLocation$"  :"$Self);
			return(None);
		}

//		foreach AllPathNodes(class'NavigationPoint',NavP )
//		{
//			distance = VSize(NavP.Location - StartingLocation);
//			if ( distance < BestDistance )
//			{
//				BestChoice = NavP;
//				BestDistance = distance;
//			}
//		}
//
//		return(BestChoice);

//<NOTE> RadiusVis does not seem to be working...seems to always fail
//temp replacing with All and going back if there is time
//		log("---- RadiusVisiblePathNodes , 1000units, StartingLocation("$StartingLocation$")   :"$Self);
		foreach RadiusVisiblePathNodes(class'NavigationPoint',NavP, 1000, StartingLocation)
		{
			slog("AI : GoHome, CheckForNavPointsNearStartLocation(), found a point to go to");
//			log("--- Found...:"$NavP);
			OrderObject = NavP;
			return( NavP );
		}
//		log("---- No Points Found ----");

		dlog("AI : GoHome, CheckForNavPointsNearStartLocation(), no points near start location - Self="$Self);
		return(None);
	}

Begin:
	dlog("AI : GoHome, Begin  :"$Self);

	Goto('CheckForPointsToGoTo');

CheckForPointsToGoTo:
	dlog("AI : GoHome, CheckForPointsToGoTo  :"$Self);

	// Quick check to see if there are points near the start location of the pawn
	OrderObject = CheckForNavPointsNearStartLocation();
	if ( OrderObject == None )
	{
		dlog("AI : GoHome, CheckForPointsToGoTo, No points near starting location, going to Waiting, "$self);
		GotoState('Waiting','Begin');
	}
	else
		Goto('GotOnTheNetwork');

GotOnTheNetwork:
	dlog("AI : GoHome, GotOnTheNetwork  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		slog("AI : GoHome, GotOnTheNetwork - OrderObject("$OrderObject$") Directly reachable   :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else 
	{
		sleep(0.01);
		if ( !GetDestination() )
		{
			slog("AI : GoHome, GotOnTheNetwork - Unable to find a path to "$OrderObject$"  :"$Self);
			GotoState('Waiting','Begin');
		}
		else
			Goto('Moving');
	}

	Goto('FindPointsToGoTo');

Moving:
	dlog("AI : GoHome, Moving  :"$self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	Destination = MoveTarget.Location;

	PlayWalking();
	MoveToward(MoveTarget);

	Goto('GotToNode');
	
GotToNode:
	dlog("AI : GoHome, GotToNode   :"$Self);

	if ( OrderObject == MoveTarget )
	{
		Goto('GotHome');
	}
	else
		Goto('GotOnTheNetwork');

GetToExactSpot:
	dlog("AI : GoHome, GetToExactSpot  :"$Self);

	if ( PointReachable(StartingLocation) )
	{
		PlayWalking();
		MoveTo(StartingLocation);
	}
	else
		Goto('GotHome');

GotHome:
	dlog("AI : GoHome, GotHome  :"$Self);

	DesiredRotation = StartingRotation;

	ChooseNextState();

StartJump:
	dlog("AI : GoHome, StartJump   :"$Self);
	
	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : GoHome, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : GoHome, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('GotOnTheNetwork');

Pause:
	dlog("AI : GoHome, Pause   :"$Self);

	sleep(2);

	if ( !HandleCloakingDevice(FALSE) )
		Goto('Pause');
	else
		Goto('Begin');

}

//
//-------		TACTICAL ATTACK STATES		 -------		
//

//*****************************************************************************
//	DefendSpot
//*****************************************************************************
State DefendSpot
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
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

	//----------------------------------------------------------------------------
	//	DefendSpot:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( CanTraceEnemy() )
		{
			slog("AI : DefendSpot, Tick()  - Going To Attack");
			LastSeenPos = Enemy.Location;
			GotoState('DefendSpot','ReadyToAttack');
			Disable('Tick');
			return;
		}
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Disable('Tick');
		Disable('AnimEnd');

		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAtCoverSpot = FALSE;
		bIsMoving = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
		if ( bIsMoving )
			GotoState('DefendSpot','MoveToNavPoint');
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return(TRUE);
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( VSize(Velocity) < 100 )
			{
				bIsMoving = FALSE;
				Disable('Tick');
				Disable('AnimEnd');
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : DefendSpot, EncroachingOn()  - Going to Wait  :"$Self);
				Disable('EncroachingOn');
				GotoState('DefendSpot','Wait');
				return(TRUE);
			}
		}
		return(FALSE);		
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( Other == Enemy )
			{
				bIsMoving = FALSE;
				NextState = 'ContinueAttacking';
				NextLabel = 'Done';
				dlog("AI : DefendSpot, Bump - Going to MeleeAttack:Begin   "$Self);
				Disable('AnimEnd');
				GotoState('MeleeAttack','Begin');
				return;
			}
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('DefendSpot','GotToNode');
			return;
		}
		else
		{
			bIsMoving = FALSE;
			Disable('AnimEnd');
			GotoState('ContinueAttacking','Done');
		}
	}

	//-----------------------------------------------------------------------------
	//	DefendSpot:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('DefendSpot', 'MoveToNavPoint');
			return;
		}
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local float chance;

		chance = FRand();
		if ( Chance < 0.7 )
			GotoState('DefendSpot','RangedAttack');
		else
			GotoState('DefendSpot','TacticalMove');
	}

	//----------------------------------------------------------------------------
	//	DefendSpot:IsInViewOfNavPoint
	//-----------------------------------------------------------------------------
	function bool IsInViewOfANavPoint( Pawn Enemy )
	{
		local NavigationPoint	NavP;
		local actor				HitActor;
		local vector			HitLocation, HitNormal;


		//<NOTE> Radius Vs RadiusVis --- Search is from GuardPoint to keep pawn within it's guard area
		//	disturbance may be outside of viewable area but may be viewable by a navigation point within the guarding area
		foreach RadiusPathNodes( class'NavigationPoint', NavP, GuardPObject.GuardingRadius, GuardPObject.Location)
		{
			// see if Nav Point can see the enemy
			HitActor = Trace(HitLocation, HitNormal, Enemy.Location, NavP.Location );
			if ( HitActor == None || HitActor == Enemy )
			{
				OrderObject = NavP;
				if ( ActorReachable(NavP) )
				{
					MoveTarget = NavP;
					return(TRUE);
				}
				else if ( GetDestination() )
				{
					return(TRUE);
				}
			}
		}
		
		OrderObject = None;
		return(FALSE);		
	}

Begin:
	dlog("AI : DefendSpot, Begin  :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

Attack:
	dlog("AI : DefendSpot, Attack  :"$Self);

	if ( !CanTraceEnemy() )
		Goto('CanISeeHim');

ReadyToAttack:
	dlog("AI : DefendSpot, ReadyToAttack  :"$Self);

	Disable('AnimEnd');
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	DetermineAction();

CanISeeHim:
	dlog("AI : DefendSpot, CanISeeHim  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( IsInViewOfANavPoint( Enemy ) )
		Goto('MoveToNavPoint');
	else
		Goto('Wait');

GetRoute:
	dlog("AI : DefendSpot, GetRoute   :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		slog("AI : DefendSpot, GetRoute - OrderObject Directly Reachable  :"$Self);
		MoveTarget = OrderObject;
		Goto('MoveToNavPoint');
	}
	else if ( !GetDestination() )
	{
		dlog("AI : DefendSpot, GetRoute - Unable to get a route  :"$Self);
		Goto('Wait');
	}
	else
	{
		Goto('MoveToNavPoint');
	}

MoveToNavPoint:
	dlog("AI : DefendSpot, MoveToNavPoint  :"$Self);
	
	bIsMoving = TRUE;
	Enable('Tick');
	Enable('AnimEnd');
	Enable('EncroachingOn');

	PlayRunning();
	MoveToward(MoveTarget);

	Disable('AnimEnd');
	Disable('Tick');
	Disable('EncroachingOn');

	bIsMoving = FALSE;

	if ( OrderObject == MoveTarget )
		Goto('GotToNode');
	else
		Goto('GetRoute');

GotToNode:
	dlog("AI : DefendSpot, GotToNode  :"$Self);
	
	Disable('Tick');
	Disable('AnimEnd');
	bIsMoving = FALSE;

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('ReadyToAttack');

RetreatToGuardPoint:
	dlog("AI : DefendSpot, RetreatToGuardPoint  :"$Self);

	OrderObject = GuardPObject;
	Goto('GetRoute');

RangedAttack:
	dlog("AI : DefendSpot, RangedAttack  :"$Self);

	NextState = 'ContinueAttacking';
	NextLabel = 'Done';
	
	GotoState('RangedAttack','Begin');

TacticalMove:
	dlog("AI : DefendSpot, TacticalMove   :"$Self);

	NextState = 'ContinueAttacking';
	Nextlabel = 'Done';

	GotoState('TacticalMove','Begin');

Wait:
	dlog("AI : DefendSpot, Wait  :"$Self);

	Enable('Tick');
	Disable('AnimEnd');
	WaitTime = Level.TimeSeconds;
	
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('Waiting');

Waiting:
	dlog("AI : DefendSpot, Waiting  :"$Self);

	if ( WaitTime + PursuitTime + FRand() < Level.TimeSeconds )
		ChooseNextState();
	else
	{
		Acceleration = Vect(0,0,0);
		PlayWaitingAgro();
		TurnToward(Enemy);
		FinishAnim();
		Goto('Waiting');
	}

Falling:
	dlog("AI : DefendSpot, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;


	//-----------------------------------------------------------------------------
	//	DefensiveStance:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Enable('Tick');
	}


	//-----------------------------------------------------------------------------
	//	DefensiveStance:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy )
		{
			slog("AI : DefensiveStance, Bump() - Other = Enemy..Going To Melee Attack  :"$Self);
			GotoState('MeleeAttack','Begin');
			return;
		}
		else
		{
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.01);
		}
	}
	
	//-----------------------------------------------------------------------------
	//	DefensiveStance:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'DefensiveStance';
		NextLabel = 'DetermineAction';
		AddToActorList2( InstigatedBy, TRUE );
		
		if ( !CanTakeDamage(DamageType, InstigatedBy ))
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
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

		DistToEnemy = VSize(Enemy.Location - Location);

		AttackChoice = (0.5*FRand()) + ( 0.65 * Aggressiveness * Courage );

		// first check if still within "Tactical Range"
		if ( DistToEnemy > ClosingRange && (ValidAttacks[ATTACK_Charge]==1) )
		{
			//<NOTE> This is the expensive test atm, need to remove this
			OrderObject = Enemy;
			if ( GetDestination() )
			{
				slog("AI : DefensiveStance, DetermineAction, Enemy Out of range, going to charging to close  :"$Self);
				GotoState('DefensiveStance','Charging');
				return;
			}
		}

		// now check on Melee Range
		if ( CheckMeleeRange(Enemy) )
		{
			GotoState('DefensiveStance','Melee');
			return;
		}

		if ( ( numGrenades > 0 ) && bHasGrenadeAttack && (FRand() <= GrenadeRate) && ValidAttacks[ATTACK_Grenade] == 1)
		{
			GotoState('DefensiveStance','GrenadeAttack');
			return;
		}


//		if ( (FRand() < 0.40) || (bHasRangedAttack && (LastFireTime+RefireRate > Level.TimeSeconds)) && (ValidMoves[MOVE_TacticalMove]==1))
		if ( (FRand() < 0.35) && (ValidMoves[MOVE_TacticalMove]==1))
		{
			if ( DistToEnemy > (0.5*ClosingRange) )  //<NOTE> have to make this condition just slightly larger than the one in charging, TacticalMove, and Pursue
			{
				slog("AI : DefensiveStance, DetermineAction, Decided to make a tactical move   :"$Self);
				GotoState('DefensiveStance','TacticalMove');
				return;
			}
		}

		if ( StimLevel < -0.8 && AttackChoice < 0.2 )
		{	
			slog("AI : DefensiveStance, DetermineAction - RunAway");
			GotoState('DefensiveStance','RunAway');
		}
		else if ( (StimLevel < 0) && (AttackChoice < 0.4) )
		{	
			slog("AI : DefensiveStance, DetermineAction - CoverSpotAttack  :"$Self);
			GotoState('DefensiveStance','CoverSpotAttack');
		}
		else if ( CheckMeleeRange(Enemy) && (ValidAttacks[ATTACK_Melee]==1))
		{	
			slog("AI : DefensiveStance, DetermineAction - Melee");
			GotoState('DefensiveStance','Melee');
		}
		else if ( AttackChoice < 0.5 && (StimLevel < 0.3) && (ValidMoves[MOVE_TacticalMove]==1) )
		{	
			slog("AI : DefensiveStance, DetermineAction - DetermineTacticalMove   :"$Self);
			GotoState('DefensiveStance','DetermineTacticalMove');
		}
		else
		{	
			slog("AI : DefensiveStance, DetermineAction - DetermineAttack   :"$Self);
			GotoState('DefensiveStance','DetermineAttack');
		}
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:DetermineAttack
	//-----------------------------------------------------------------------------
	function DetermineAttack()
	{
		local float AttackChoice;

		AttackChoice = (0.5*FRand()) + ( 0.5 * Aggressiveness * Courage );

		if ( StimLevel > 0 )
		{
			// pawn is still offensive minded
			// Charging
			// Ranged Attack
			// Grenade Attack
			if ( AttackChoice < 0.35 && (ValidAttacks[ATTACK_Grenade]==1) )
				GotoState('DefensiveStance','GrenadeAttack');
			else if ( AttackChoice < 0.85 && (ValidAttacks[ATTACK_Ranged]==1) )
				GotoState('DefensiveStance','RangedAttack');
			else if ( (ValidAttacks[ATTACK_Charge] == 1) && ( VSize(Enemy.Location - Location) > (0.6*ClosingRange)))
				GotoState('DefensiveStance','Charging');
			else
				GotoState('DefensiveStance','NoAttacks');
		}
		else
		{
			// pawn is defensive minded
			// Ranged Attack
			// CoverSpotAttack
			// Melee Attack
			// Grenade Attack
			if ( AttackChoice < 0.15 && (ValidAttacks[ATTACK_Charge]==1) && ( VSize(Enemy.Location - Location) > (0.6*ClosingRange)))
				GotoState('DefensiveStance','Charging');
			else if ( AttackChoice < 0.35 && (ValidAttacks[ATTACK_Grenade] == 1) )
				GotoState('DefensiveStance','GrenadeAttack');
			else if ( AttackChoice < 0.60 )
				GotoState('DefensiveStance','CoverSpotAttack');
			else if ( ValidAttacks[ATTACK_Ranged] == 1 )
				GotoState('DefensiveStance','RangedAttack');
			else
				GotoState('DefensiveStance','NoAttacks');
		}
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:DetermineMove
	//-----------------------------------------------------------------------------
	function DetermineMove()
	{
		local float AttackChoice;

		AttackChoice = (0.5*FRand()) + ( 0.5 * Aggressiveness * Courage );

		if ( StimLevel > 0 )
		{
			// pawn is still offensive minded
			// charging
			// tact advance
			// sidestep
			if ( AttackChoice < 0.2 && (ValidAttacks[ATTACK_SideStep]==1) )
			{
				slog("AI : DefensiveStance, DetermineMove - SideStep   :"$Self);
				GotoState('DefensiveStance','SideStep');
				return;
			}
			else if ( AttackChoice < 0.35 && (ValidMoves[MOVE_TacticalAdvance] == 1) )
			{
				slog("AI : DefensiveStance, DetermineMove - Tactical Advance  :"$Self);
				GotoState('DefensiveStance','TacticalAdvance');
				return;
			}
			else if ( AttackChoice < 0.6 && (ValidMoves[MOVE_TacticalMove]==1) )
			{
				slog("AI : DefensiveStance, DetermineMove - TacticalMove  :"$Self);
				GotoState('DefensiveStance','TacticalMove');
				return;
			}
			else if ( (ValidAttacks[ATTACK_Charge] == 1) && ( VSize(Enemy.Location - Location) > (0.6*ClosingRange)))
			{
				slog("AI : DefensiveStance, DetermineMove - Charging   :"$Self);
				GotoState('DefensiveStance','Charging');
				return;
			}
		}
		else
		{
			// pawn is defensive minded, ie-> is hurting
			// run away - <NOTE> remove, Ricardo's request
			// tact retreat
			// sidestep
//			if ( AttackChoice < 0.25 )
//			{
//				slog("AI : DefensiveStance, DetermineMove - RunAway  :"$Self);
//				GotoState('DefensiveStance','RunAway');
//				return;
//			}
//			else if ( AttackChoice < 0.75 && (ValidMoves[MOVE_TacticalRetreat]==1) )
			if ( AttackChoice < 0.3 && (ValidMoves[MOVE_TacticalRetreat]==1) )
			{
				slog("AI : DefensiveStance, DetermineMove - Tactical Retreat  :"$Self);
				GotoState('DefensiveStance','TacticalRetreat');
				return;
			}
			else if (ValidAttacks[ATTACK_SideStep]==1)
			{
				slog("AI : DefensiveStance, DetermineMove - SideStep   :"$Self);
				GotoState('DefensiveStance','SideStep');
				return;
			}
		}
		GotoState('DefensiveStance','NoAttacks');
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

DetermineAction:
	dlog("AI : DefensiveStance, DetermineAction  :"$Self);

//	Acceleration = Vect(0,0,0);
	
	if ( GetAnimGroup(AnimSequence) != 'Ducking' )
	{
		TweenToFighter(0.1);
		FinishAnim();
	}

	DetermineAction();

DetermineAttack:
	dlog("AI : DefensiveStance, DetermineAttack  :"$Self);

	DetermineAttack();

DetermineTacticalMove:
	dlog("AI : DefensiveStance, DetermineTacticalMove  :"$Self);

	DetermineMove();

	// no atack or move, if here
	GotoState('Holding','Begin');

//====  Action  ==============================
CoverSpotAttack:
	dlog("AI : DefensiveStance, CoverSpotAttack   :"$Self);

	LastRangeAttack = 0;
	ResetAttacks();

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('CoverSpotAttack','Begin');

//====  Attacks  ==============================
RangedAttack:
	dlog("AI : DefensiveStance, RangedAttack   :"$Self);

	Acceleration = Vect(0,0,0);

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('RangedAttack','Begin');
	
GrenadeAttack:
	dlog("AI : DefensiveStance, GrenadeAttack  :"$Self);

	Acceleration = Vect(0,0,0);

	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('GrenadeAttack','Begin');

//====  Melee ==============================
Melee:
	dlog("AI : DefensiveStance, Melee  :"$Self);

	Acceleration = Vect(0,0,0);

	LastRangeAttack = 0;

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('MeleeAttack','Begin');

//====  Moves  ==============================
TacticalMove:
	dlog("AI : DefensiveStance, TacticalMove   :"$Self);

	if ( !bIsCloaked && bCloaks )
	{
		if ( HandleCloakingDevice(TRUE) )
			sleep(0.2);
	}

	ResetAttacks();
	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('TacticalMove','Begin');

RunAway:
	dlog("AI : DefensiveStance, RunAway   :"$Self);

	if ( !bIsCloaked && bCloaks )
	{
		HandleCloakingDevice(TRUE);
		sleep(0.2);
	}

	ResetAttacks();
	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('RunAway','Begin');

TacticalRetreat:
	dlog("AI : DefensiveStance, TacticalRetreat   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('TacticalRetreat','Begin');

SideStep:
	dlog("AI : DefensiveStance, SideStepAttack   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('SideStep','Begin');

TacticalAdvance:
	dlog("AI : DefensiveStance, TacticalAdvance   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('TacticalAdvance','Begin');

Charging:
	dlog("AI : DefensiveStance, Charging    :"$Self);

	if ( bCloaks && !bIsCloaked )
		HandleCloakingDevice(TRUE);

	LastRangeAttack = 0;

	sleep(0.01);
	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('Charging','Begin');

NoAttacks:
	dlog("AI : DefensiveStance, NoAttacks   :"$Self);

	if ( ValidAttacks[ATTACK_Charge] == 1)
		GotoState('Charging','Begin');
	else 
		GotoState('PursueEnemy','Begin');

Falling:
	dlog("AI : DefensiveStance, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}


//*****************************************************************************
//	ContinueAttacking
//*****************************************************************************
State ContinueAttacking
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
	//	ContinueAttacking:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('ContinueAttacking','Falling');
	}

	//-----------------------------------------------------------------------------
	//	ContinueAttacking:Landed
	//-----------------------------------------------------------------------------
	function Landed( Vector HitNormal )
	{
		GotoState('ContinueAttacking','Landed');
	}

	//-----------------------------------------------------------------------------
	//	ContinueAttacking:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bAtCoverSpot = FALSE;
		if ( Physics == PHYS_Falling )
			GotoState('ContinueAttacking','Falling');
	}		

	//-----------------------------------------------------------------------------
	//	ContinueAttacking:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			return;
		}
		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	ContinueAttacking:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DeltaTime )
	{
		local vector OutVect;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		ReduceStimulus();
//<NOTE>MIA- if ( InFOV(Enemy, Self, 7) ) - too slow, replaced with C++ version of call
		if ( CheckFOV( Self.Location, Rotator(Enemy.Location - Self.Location), Enemy, 1200, CosFOV, outVect) > 0.1 )
		{
			LastSeenPos = Enemy.Location;
			ChooseAttackStyle();
			return;
		}

		if ( StimLevel > 0 )
			GotoState('ContinueAttacking','LostEnemy');
	}

	//-----------------------------------------------------------------------------
	//	ContinueAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );
		
		if ( !CanTakeDamage( DamageType, InstigatedBy) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
	
Begin:
	dlog("AI : ContinueAttacking, Begin  :"$Self);

	ResetAttackAndMovement();

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( ((Orders == HardGuard) || bIsGuarding) || (Health < RunAwayHealth))
		Goto('Done');

	// determine what to do
	// I can't see the enemy, go to pursuit
	if ( !CanTraceEnemy() )
	{
		if ( VSize(Enemy.Location - Self.Location) < 512 && FRand() < 0.30 )	// still close by, pause a sec possibly
			Goto('StartWait');
		else
			Goto('LostEnemy');	// not close by, go after him
	}
	else if ( FRand() < 0.3 ) // 30% chance to wait a sec here
		Goto('StartWait');
	else
		Goto('Done');

StartWait:
	dlog("AI : ContinueAttacking, StartWait  :"$Self);

	WaitTime = Level.TimeSeconds;

Wait:
	dlog("AI : ContinueAttacking, Wait  :"$Self);

	Acceleration = Vect(0,0,0);

	if ( WaitTime + (6*(1-AggressiveNess)) < Level.TimeSeconds )
		Goto('LostEnemy');
	else
	{
		PlayIdleAgro();
		FinishAnim();
		Goto('Wait');
	}

LostEnemy:
	dlog("AI : ContinueAttacking, LostEnemy  :"$Self);

	GotoState('PursueEnemy','Begin');

Done:
	dlog("AI : ContinueAttacking, Done  :"$Self);

	if ( Physics == PHYS_Falling )
		Goto('Falling');
	
	if ( Health < RunAwayHealth && ((Orders!=HardGuard) && (!bIsGuarding)))
	{
		RunAwayHealth = 0;				// make sure they only run away once =)
		GotoState('RunAway','Begin');
	}
	else
		ChooseAttackStyle();

Falling:
	dlog("AI : ContinueAttacking, Falling    :"$Self);

	Disable('Tick');
	Disable('Bump');

	WaitForLanding();

	Goto('Done');

Landed:
	dlog("AI : ContinueAttacking, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	Enable('Tick');
	Enable('Bump');

	Goto('Done');

}


//*****************************************************************************
//	AvoidHazard
//*****************************************************************************
State AvoidHazard
{
ignores	Tick,
		HearNoise,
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
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	AvoidHazard:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAvoidLedges = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bAvoidLedges = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
		if ( bIsMoving )
			GotoState('AvoidHazard','Moving');
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:Bump
	//-----------------------------------------------------------------------------
	function Bump(Actor Other)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			GotoState('ContinueAttacking','Done');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2(Other, FALSE);
			return;
		}
		
		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanJump = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:DetermineLocationOfHazard
	//-----------------------------------------------------------------------------
	function DetermineLocationOfHazard()
	{
		local vector Right, P;
		local float  x;

		// get the right hand vector
		Right = Vect(0,0,1) cross Vector(Rotation);
		Right = Normal(Right);

		// get the vector from me to the hazard object
		P = HazardObject.Location - Self.Location;
		P = Normal(P);

		// check ahead and behind first
		x = Vector(Self.Rotation) dot P;
		if ( x > 0.707 )
			GotoState('AvoidHazard','HazardAhead');
		else if ( x > -0.707 )
			GotoState('AvoidHazard','HazardBehind');

		// not ahead or behind so must be on side, now determine which side
		x = Right Dot P;
		if ( x >= 0 )
			GotoState('AvoidHazard','HazardRight');
		else
			GotoState('AvoidHazard','HazardLeft');
	}


	//-----------------------------------------------------------------------------
	//	AvoidHazard:TestMove
	//-----------------------------------------------------------------------------
	// 1 = ahead, 2 = back, 3 = rigbt, 4 = left
	function bool TestMove( int Direction )
	{
		local vector Extents, Right, Left;
		local vector HitLocation, HitNormal;
		local Actor  HitActor;
		local float	 StepLength;

		Extents.X = Self.CollisionRadius;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight;

		StepLength = 96;

		switch ( Direction )
		{
			Case 1:
				HitActor = Trace(HitLocation, HitNormal,location + Vector(Rotation)*StepLength, location, , Extents);
				if ( HitActor == None )
				{
					Destination = Location + Vector(Rotation)*StepLength;
					return(TRUE);
				}
				break;

			Case 2:
				HitActor = Trace(HitLocation, HitNormal,location + (-Vector(Rotation)*StepLength), location, , Extents);
				if ( HitActor == None )
				{
					Destination = Location + (-Vector(Rotation)*StepLength);
					return(TRUE);
				}
				break;

			Case 3:
				right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
				HitActor = Trace(HitLocation, HitNormal,location + right*StepLength, location, , Extents);
				if ( HitActor == None )
				{
					Destination = Location + Right*StepLength;
					return(TRUE);
				}
				break;

			Case 4:
				left = vector(self.Rotation) cross vect(0,0,1);
				HitActor = Trace(HitLocation, HitNormal,location + left*StepLength, location, , Extents);
				if ( HitActor == None )
				{
					Destination = Location + Left*StepLength;
					return(TRUE);
				}
				break;
		}

		Destination = Self.Location;
		return( FALSE );
	}

	//-----------------------------------------------------------------------------
	//	AvoidHazard:DetermineHazardTreat
	//-----------------------------------------------------------------------------
	function DetermineHazardThreat()
	{
		// the hazard is really close, I better move away
		if ( VSize(HazardObject.Location - Self.Location) < 384 )
			return;
		else
		{
			// the hazard is not that close, can I see the enemy
			if ( CanTraceEnemy() && bHasRangedAttack )
			{
				// There is a hazard, but I can see the enemy, shoot at him =)
				GotoState('RangedAttack','Begin');
			}
		}
			
	}

Begin:
	dlog("AI : AvoidHazard, Begin   :"$Self);

	// sanity check, gots to make sure that there is an actual hazard
	if ( HazardObject == None )
		Goto('Done');

	DetermineHazardThreat();

	DetermineLocationOfHazard();

	// Hazard Avoidance, as a gen rule, always try and go opposite way of hazard
HazardAhead:
	dlog("AI : AvoidHazard, HazardAhead  :"$Self);

	if ( TestMove(1) )
		Goto('Moving');

// Hazard is ahead, can't move back, try moving left, if that fails then right, and if that fails exit
MoveBackFail:
	dlog("AI : AvoidHazard, MoveBackFail  :"$Self);

	if ( TestMove(3) )
		Goto('Moving');
	else if ( TestMove(4) )
		Goto('Moving');
	else
		Goto('Done');

HazardBehind:
	dlog("AI : AvoidHazard, HazardBehind  :"$Self);

	if ( TestMove(2) )
		Goto('Moving');

// Hazard is behind, can't move ahead, try moving left, if that fails then right, and if that fails exit
MoveAheadFail:
	dlog("AI : AvoidHazard, MoveAheadFail  :"$Self);

	if ( TestMove(3) )
		Goto('Moving');
	else if ( TestMove(4) )
		Goto('Moving');
	else
		Goto('Done');

HazardLeft:
	dlog("AI : AvoidHazard, HazardLeft  :"$Self);

	if ( TestMove(3) )
		Goto('Moving');

// Hazard is to my left, can't move right, try moving ahead, if that fails then back, and if that fails exit
MoveRightFail:
	dlog("AI : AvoidHazard, MoveRightFail  :"$Self);

	if ( TestMove(1) )
		Goto('Moving');
	else if ( TestMove(2) )
		Goto('Moving');
	else
		Goto('Done');

HazardRight:
	dlog("AI : AvoidHazard, HazardRight  :"$Self);

	if ( TestMove(4) )
		Goto('Moving');

// Hazard is to my right, can't move left, try moving ahead, if that fails then back, and if that fails exit
MoveLeftFail:
	dlog("AI : AvoidHazard, MoveLeftFail  :"$Self);

	if ( TestMove(1) )
		Goto('Moving');
	else if ( TestMove(2) )
		Goto('Moving');
	else
		Goto('Done');
		
Moving:
	dlog("AI : AvoidHazard, Moving  :"$Self);

	bIsMoving = TRUE;

	if ( !DetermineRunType(HazardObject, Destination) )
	{
		x = DetermineTurnDirection3(Enemy);
		if ( x == 1 )
			PlayFastStrafeLeft();
		else  if ( x == 2 )
			PlayFastStrafeRight();
		else if ( x == 3 )
			PlayRunningBackwards();
		else
			LoopRunning();
		StrafeTo(Destination, Enemy.Location);
		MoveTarget = DupMoveTarget;
	}
	else
	{
		LoopRunning();
		MoveTo(Destination);	// move to the target
	}


	bIsMoving = FALSE;
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);

	Goto('Done');

Done:
	dlog("AI : AvoidHazard, Done  :"$Self);

	GotoState('ContinueAttacking','Begin');


Falling:
	dlog("AI : AvoidHazard, Falling   :"$Self);

	WaitForLanding();
	Goto('Done');
}

//*****************************************************************************
//	Dodge
//*****************************************************************************
State Dodge
{
ignores	Tick,
		Bump,
		HearNoise,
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
	//	Dodge:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed * 0.50;
		bCanJump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Dodge:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Dodge:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Dodge:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
	}

	//-----------------------------------------------------------------------------
	//	Dodge:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		local int ActualDamage;

		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
			return;

		if ( InstigatedBy.IsA('Pawn') )
			actualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));
		
		if ( !(InstigatedBy.IsA('PlayerPawn') && Self.bFriend) )
		{
			slog("AI : Dodge, TakeDamage  - non-friendly...Applying Damage   :"$Self);
			Health -= actualDamage;
		}
		if ( Health < 0 )
		{
			// the pawn didn't make it.....
			Died(instigatedBy, damageType, HitLocation);
			GotoState('Dying','Begin');
			return;
		}

		if ( NextState == 'Constrained' )
			GotoState(NextState,NextLabel);
	}
	
	//-----------------------------------------------------------------------------
	//	Dodge:TestDodgeDirection
	//-----------------------------------------------------------------------------
	function int TestDodgeDirection(int direction)
	{
		local vector left, right;
		local float distance;
		local vector HitLocation, HitNormal, Extents;
		local actor HitActor;
		local bool goRight, goLeft;
		local int StepLength;

		StepLength = 50;
		HitLocation = vect(0,0,0);
		HitNormal = vect(0,0,0);
		HitActor = None;
		Extents.X = Self.CollisionRadius;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight;

		if ( direction == 1 )	// check right
		{
			//	check right
			right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
			HitActor = Trace(HitLocation, HitNormal, location + Right*( StepLength + collisionRadius ), Location, ,Extents);
			if ( HitActor == None )
			{
				Destination = Location + Right*StepLength;
				if ( PointReachable(Destination) )
					return (1);
			}
		}
		else
		{
			//	check left
			left = vector(self.Rotation) cross vect(0,0,1);
			HitActor = Trace(HitLocation, HitNormal, location + Left*( StepLength + collisionRadius ), Location, ,Extents);
			if ( HitActor == None )
			{
				Destination = Location + left*StepLength;
				if ( PointReachable(Destination) )
					return (2);
			}
		}

		return(0);
	}

	//-----------------------------------------------------------------------------
	//	Dodge:DetermineDodgeDirection
	//-----------------------------------------------------------------------------
	function DetermineDodgeDirection()
	{
		if ( TestDodgeDirection(1) == 1 )
			GotoState('Dodge', 'DodgeRight');
		else if ( TestDodgeDirection(2) == 2)
			GotoState('Dodge', 'DodgeLeft');
		else
			GotoState('Dodge','Done');
	}

	
Begin:
	dlog("AI : Dodge, Begin   :"$Self);

	LastDodgeTime = Level.TimeSeconds;

	DetermineDodgeDirection();
	
DodgeRight:
	dlog("AI : Dodge, DodgeRight   :"$Self);

	PlayRollRight();
	Goto('Move');

DodgeLeft:
	dlog("AI : Dodge, DodgeLeft   :"$Self);

	PlayRollLeft();
	Goto('Move');

Move:
	dlog("AI : Dodge, Move   :"$Self);

	if ( ValidEnemy() )
		StrafeTo(Destination, Enemy.Location);
	else
		MoveTo2(Destination);
	MoveTarget = DupMoveTarget;
	FinishAnim();

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('Done');
	
Done:
	dlog("AI : Dodge, Done   :"$Self);

	GotoState(NextState, NextLabel);

Falling:
	dlog("AI : Dodge, Falling   :"$Self);

	WaitForLanding();
	Goto('Done');
}


//
//-------		GENERAL ATTACK STATES		 -------		
//

//*****************************************************************************
//	WaitOnForceField
//*****************************************************************************
State WaitOnForceField
{
ignores	EncroachingOn,
		Tick,
		Bump,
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
		PreTeleport,
		PostTeleport,
		HearNoise;

	//-----------------------------------------------------------------------------
	// WaitOnForceField:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		WaitTime = Level.TimeSeconds;
	}

	//-----------------------------------------------------------------------------
	// WaitOnForceField:PlayGoHomeAnim
	//-----------------------------------------------------------------------------
	function PlayGoHomeAnim()
	{
		local int	Choice;
		
		Choice = Rand(3);
		if ( Choice == 0 )
			PlayConvNormal1();
		else if ( Choice == 1 )
			PlayConvUnsure();
		else
			PlayConvWTF1();
	}

Begin:
	dlog("AI : WaitOnForceField,  Begin  :"$self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('Idle');

Idle:
	dlog("AI : WaitOnForceField,  Idle   :"$Self);
	
	if ( !bBlockedByForceField )
	{
		log("AI : WaitOnForceField - ForceFieldDown :"$Self);
		if ( Enemy != None )
			ChooseAttackStyle();
		else
			ChooseNextState();
	}
	else if ( WaitTime + 15 + FRand() < Level.TimeSeconds )
	{
		PlayGoHomeAnim();	
		FinishAnim();	
		Orders = Waiter;
		ChooseNextState();
	}
	
	PlayIdleAgro();
	FinishAnim();


	Goto('Idle');

Falling:
	dlog("AI : WaitOnForceField, Falling    :"$Self);

	WaitForLanding();

	Goto('Idle');
}


//*****************************************************************************
//	Holding
//*****************************************************************************
State Holding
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
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport,
		HearNoise;

	//-----------------------------------------------------------------------------
	// Holding:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( bIsAttacking && ValidEnemy() )
		{
			if ( (FRand() < 0.4) && (ActorReachable(Enemy) || CanTraceEnemy()) )
			{
				slog("AI : Holding, Tick - Enemy is now reachable or can be seen  :"$Self);
				GotoState('ContinueAttacking','Done');
				return;
			}
		}
		else if ( bIsAttacking && !ValidEnemy() )
		{
			ChooseNextState();
			return;	
		}
//		else
//			Global.Tick(DeltaTime);
	}

	//-----------------------------------------------------------------------------
	// Holding:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			Disable('Bump');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			dlog("AI : Charging, Bump()  - Going to Wait  :"$Self);
			GotoState('Holding','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Holding:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Holding, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Holding:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Acceleration = vect(0,0,0);
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
		WaitTime = Level.TimeSeconds;
	}

	//-----------------------------------------------------------------------------
	//	Holding:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

Begin:
	dlog("AI : Holding, Begin   :"$Self);

	ResetMovement();
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	PlayIdleAnim();
	FinishAnim();
	Goto('Waiting');

Waiting:
	dlog("AI : Holding, Waiting   :"$Self);

	// hold for only so long
	if ( (WaitTime + (PursuitTime*3)) < Level.TimeSeconds )
		ChooseNextState();

	OrderObject = Enemy;
	if ( GetDestination() )
	{
		slog("AI : Holding, Waiting - Enemy is reachable by paths - going to continue  :"$Self);
		sleep(0.01);
		GotoState('ContinueAttacking','Done');
	}

	sleep(0.1);
	Goto('KeepWaiting');

KeepWaiting:
	dlog("AI : Holding, KeepWaiting   :"$Self);

	PlayWaiting();
	FinishAnim();

	goto('Waiting');

Falling:
	dlog("AI : Holding, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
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
		LastRangeAttack = ATTACK_Ranged;
		if ( AnimSequence == 'Crch' || AnimSequence == 'FireCrch' )
			LastRangeAttack = ATTACK_Crouch;
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
		local float DistToTargetedBy;

		if ( TargetedBy == None )
			return;

		if ( LastDodgeTime + 2 > Level.TimeSeconds )
			return;

		if ( GetAnimGroup(AnimSequence) == 'Ducking' )
			return;
		
		DistToTargetedBy = VSize(TargetedBy.Location - Location);

		// the projectile is pretty far away, or not too close
		if ( DistToTargetedBy > 2048 || DistToTargetedBy < 256 )
			return;

		// modify behavior based upon skill
		if ( FRand() < DodgeSkill )
			GotoState('Dodge','Begin');
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		IncreaseStimulus();

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : RangedAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
			GotoState( NextState, Nextlabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('RangedAttack','Falling');
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('RangedAttack','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	RangedAttack:DetermineRangedAttackMethod
	//-----------------------------------------------------------------------------
	function DetermineRangedAttackMethod( optional bool bFirePrimary )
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

		// global var
		bAltFire =		FALSE;

		// find out how we can fire, don't crouch at close range
		if ( bFirePrimary && CanFirePrimary() )
		{
			if ( !bCanCrouch || (VSize(Enemy.Location-Location)<256) )
				bCrouch = FALSE;
			else
				bCrouch = CanFireAtEnemy(FIRE_Crouch, Enemy, Extents);
			bWaist = CanFireAtEnemy(FIRE_Waist, Enemy, Extents);
			bShoulder = CanFireAtEnemy(FIRE_Shoulder, Enemy, Extents);
			if ( !bWaist && !bCrouch && !bShoulder )
			{
				GotoState('RangedAttack','NoAttacks');
				return;
			}

		}
		else if ( CanIAltFire() )
		{
			bAltFire = TRUE;
			if ( !bCanCrouch || (VSize(Enemy.Location-Location)<256) )
				bCrouch = FALSE;
			else
				bCrouch = CanFireAtEnemy(FIRE_Crouch, Enemy, AltExtents);
			bWaist = CanFireAtEnemy(FIRE_Waist,, AltExtents);
			bShoulder = CanFireAtEnemy(FIRE_Shoulder, Enemy, AltExtents);
			if ( bWaist || bShoulder || bCrouch )
				bAltFire = TRUE;
			else
				bAltFire = FALSE;
			if ( !bWaist && !bCrouch && !bShoulder )
			{
				GotoState('RangedAttack','NoAttacks');
				return;
			}
		}

		slog("AI : RangedAttack. DetermineRangedAttackMethod() - bWaist="$bWaist$"  bShoulder="$bShoulder$"  bCrouch="$bCrouch$"  :"$Self);
		slog("AI : RangedAttack, DetermineRangedAttackMethod() - LastRangeAttack ="$LastRangeAttack);

		if ( LastRangeAttack != 0 )
		{
			switch ( LastRangeAttack )
			{
				case ATTACK_Shoulder:
					if ( bShoulder )
					{
						GotoState('RangedAttack','AttackShoulder');
						return;
					}
					break;
				case ATTACK_Mid:
					if ( bWaist )
					{
						GotoState('RangedAttack','AttackMidLevel');
						return;
					}
					break;
				case ATTACK_Crouch:
					if ( bCrouch )
					{
						GotoState('RangedAttack','AttackCrouched');
						return;
					}
					break;
			}
		}

		// 1) sum up the valid choices
		// indicate which are valid ranged attacks
		if ( bCrouch )
		{
			WeightSum += Crouch;
			ChoiceCounter++;
			ValidAttacks[ATTACK_Crouch] = 1;
		}
		else
			ValidAttacks[ATTACK_Crouch] = 0;

		if ( bWaist )
		{
			WeightSum += Waist;
			ChoiceCounter++;
			ValidAttacks[ATTACK_Mid] = 1;
		}
		else
			ValidAttacks[ATTACK_Mid] = 0;

		if ( bShoulder )
		{
			WeightSum += Shoulder;
			ChoiceCounter++;
			ValidAttacks[ATTACK_Shoulder] = 1;
		}
		else
			ValidAttacks[ATTACK_Shoulder] = 0;

		// 2) make a selection
		Choice = Rand(WeightSum);
		
		// 3) determine which is the choice
		if ( bCrouch )
		{
			if ( Choice < (WeightSum - (WeightSum - Crouch)) )
			{
				GotoState('RangedAttack','AttackCrouched');
				return;
			}
			else
			{
				Choice -= Crouch;
				WeightSum -= Crouch;
			}
		}

		if ( bShoulder )
		{
			if ( Choice < (WeightSum - (WeightSum - Shoulder)) )
			{
				GotoState('RangedAttack','AttackShoulder');
				return;
			}
			else
			{
				Choice -= Shoulder;
				WeightSum -= Shoulder;
			}
		}
		
		if ( bWaist )
		{
			if ( Choice < (WeightSum - (WeightSum - Waist)) )
			{
				GotoState('RangedAttack','AttackMidLevel');
				return;
			}
			else
			{
				Choice -= Waist;
				WeightSum -= Waist;
			}
		}


		// no selection was made, assuming no valid ranged attacks
		if ( bFirePrimary )
			GotoState('RangedAttack','TryAltAttacks');
		else
			GotoState('RangedAttack','NoAttacks');
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:CanBackUp
	//-----------------------------------------------------------------------------
	function Bool CanBackUp()
	{
		local Actor		HitActor;
		local Vector	HitLocation, HitNormal;

		// can I actually move back?
		if ( TestRetreat() )
		{
			// can I shoot at the target from there
			HitActor = Trace(HitLocation, HitNormal, Location+Vector(Rotation)*96, Enemy.Location,, Extents);
			if ( HitActor == None || HitActor == Enemy )
				return(TRUE);
		}

		return(FALSE);
	}

Begin:
	dlog("AI : RangedAttack, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if (!bHasRangedAttack)
	{
		// make sure we have a ranged attack
		// no the go pick another cause of action
		ValidAttacks[ATTACK_Ranged] = 0;
		GotoState(NextState, NextLabel);	
	}

	if ( (VSize(Enemy.Location - Location ) > ClosingRange) && (Orders != HardGuard) )
	{
		OrderObject = Enemy;
		if ( GetDestination() )
			Goto('NoAttacks');
	}

	Goto('CanIAttack');

CanIAttack:
	dlog("AI : RangedAttack, CanIAttack   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if ( CheckMeleeRange(Enemy) )
	{
		dlog("AI : RangedAttack, CanIAttack - Going To Melee, Too close to enemy  :"$Self);
		GotoState('MeleeAttack','Begin');
	}

	if ( (LastFireTime + RefireRate + Frand()) > Level.TimeSeconds )
	{
		if ( LastRangeAttack != ATTACK_Crouch || GetAnimGroup(AnimSequence)!='Ducking')
		{
			x = DetermineTurnDirection(Enemy);
			if ( x == 1 )
				PlayTurnRight();
			else if ( x == 2 );
				PlayTurnLeft();
		}

		TurnToward(Enemy);		//keep facing the enemy
		Goto('WaitToAttack');
	}
	else
		Goto('ReadyToAttack');

WaitToAttack:
	dlog("AI : RangedAttack, WaitToAttack   :"$Self);

	if ( GetAnimGroup(AnimSequence) != 'Ducking' )
	{
		PlayWaitingAgro();
		FinishAnim();
	}

	if ( CheckForHazards() )
	{
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		GotoState('AvoidHazard','Begin');
	}

	Goto('CanIAttack');

ReadyToAttack:
	dlog("AI : RangedAttack, ReadyToAttack   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if ( LastRangeAttack != ATTACK_Crouch )
	{
		x = DetermineTurnDirection(Enemy);
		if ( x == 1 )
			PlayTurnRight();
		else if ( x == 2 );
			PlayTurnLeft();
	}
	TurnToward(Enemy);

	if ( CheckMeleeRange(Enemy) )
	{
		dlog("AI : RangedAttack, Begin - Going To Melee, Too close to enemy  :"$Self);
		GotoState('MeleeAttack','Begin');
	}

	AlertMyFriends();
	DetermineRangedAttackMethod( true );

TryAltAttacks:
	dlog("AI : RangedAttack, TryAltAttacks   :"$Self);

	sleep(0.01);
	if ( !CanIAltFire() )
	{
		dlog("AI : RangedAttack, TryAltAttacks - No Alt Attack Available   :"$Self);
		Goto('NoAttacks');
	}
		

	Acceleration = Vect(0,0,0);
	PlayIdleAgro();
	FinishAnim();

	DetermineRangedAttackMethod( false );		

AttackCrouched:
	dlog("AI : RangedAttack, AttackCrouched   :"$Self);

	LastRangeAttack = ATTACK_Crouch;

	if ( bIsCloaked && bCloaks )
	{
		if ( !HandleCloakingDevice(FALSE) )
		{
			Goto('CrouchDelay');
		}
		else
			sleep(0.2);
	}

	PlayCrouchRangedAttack();
	FinishAnim();
	Goto('FinishedAttack');

CrouchDelay:
	dlog("AI : RangedAttack, CrouchDelay   :"$Self);

	sleep(2);
	Goto('AttackCrouched');

AttackShoulder:
	dlog("AI : RangedAttack, AttackShoulder   :"$Self);

	LastRangeAttack = ATTACK_Shoulder;

	if ( bIsCloaked && bCloaks )
	{
		if ( !HandleCloakingDevice(FALSE) )
			Goto('ShoulderDelay');
		else
			sleep(0.2);
	}

	// Now Attack
	PlayShoulderRangedAttack();
TurnShoulder:
	TurnToward(Enemy);
	sleep(0.01);
	if ( AnimFrame < 0.8 && AnimSequence == 'FireShldr' )
		Goto('TurnShoulder');

	FinishAnim();
	Goto('FinishedAttack');

ShoulderDelay:
	dlog("AI : RangedAttack, ShoulderDelay   :"$Self);

	sleep(2);
	Goto('AttackShoulder');

AttackMidLevel:
	dlog("AI : RangedAttack, AttackMidLevel   :"$Self);

	LastRangeAttack = ATTACK_Mid;
	Acceleration = Vect(0,0,0);
	TurnToward(enemy);

	if ( bIsCloaked && bCloaks )
	{
		if ( !HandleCloakingDevice(FALSE) )
			Goto('MidDelay');
		else
			sleep(0.2);
	}

	// Now Attack
	PlayRangedAttack();
TurnMid:
	TurnToward(Enemy);
	sleep(0.01);
	if ( AnimFrame < 0.8 && AnimSequence == 'Fire' )
		Goto('TurnMid');

	FinishAnim();	
	Goto('FinishedAttack');

MidDelay:
	dlog("AI : RangedAttack, MidDelay   :"$Self);

	sleep(2);
	Goto('AttackMidLevel');

NoAttacks:
	dlog("AI : RangedAttack, NoAttacks   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	ValidAttacks[ATTACK_Ranged] = 0;
	
	LastRangeAttack = 0;
	
	if ( NextState == 'ContinueAttacking' && NextLabel == 'Begin' )
		GotoState('ContinueAttacking','Done');
	else
		GotoState(NextState, NextLabel);

FinishedAttack:
	dlog("AI : RangedAttack, FinishedAttack   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if ( CheckForHazards() )
	{
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		GotoState('AvoidHazard','Begin');
	}

	if ( VSize(Enemy.Location - Location) < (128+CollisionRadius+Enemy.CollisionRadius) )
	{
		if ( ValidMoves[MOVE_TacticalRetreat] != 0 && TestRetreat())
		{
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			GotoState('TacticalRetreat','Begin');
		}
	}

	// fire some more?
	if ( FRand() < 0.66 && CanTraceEnemy() )
		Goto('Begin');

	ResetAttacks();

	GotoState(NextState, NextLabel);

Falling:
	dlog("AI : RangedAttack, Falling  :"$Self);

	PlayInAir();
	FinishAnim();
	WaitForLanding();

	Goto('Falling');

Landed:
	dlog("AI : RangedAttack, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('FinishedAttack');
}


//*****************************************************************************
//	MeleeAttack
//*****************************************************************************
//	State handles close range combat
State MeleeAttack
{
ignores	HearNoise,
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
	//	MeleeAttack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;

		MeleeAttackCount = 0;
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		if (Other == Enemy) 
		{
			slog("AI-GM : MeleeAttack, Bump() - Bumped into Enemy   :"$Self);
			Disable('Bump');
			GotoState('MeleeAttack','Attack');
		}
	}
	
	//-----------------------------------------------------------------------------
	//	MeleeAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();

		if ( !CheckMeleeRange(Enemy) && (AnimSequence != 'MelKickR' && AnimSequence != 'MelPnchR') )
			GotoState('MeleeAttack','StopAttack');
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : MeleeAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('MeleeAttack','Falling');
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('MeleeAttack','Landed');
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:CanIMoveLeftRight
	//-----------------------------------------------------------------------------
	function bool CanIMoveLeftRight(int Direction)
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

		slog("AI : CanIMoveLeftRight()");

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
	dlog("AI : MeleeAttack, Begin   :"$Self);

	// make sure it's a valid enemy
	if ( !ValidEnemy() || !CheckMeleeRange(Enemy))
		Goto('Done');

	if ( LastMeleeAttack + MeleeAttackRate + ( Frand()*0.25) > Level.TimeSeconds )
		Goto('Wait');

	Goto('CheckCloak');

CheckCloak:
	dlog("AI : MeleeAttack, CheckCloak  :"$Self);

	if ( bIsCloaked && bCloaks )
	{
		if ( !HandleCloakingDevice(FALSE) )
			Goto('MeleeDelay');
		else
			sleep(0.2);
	}

	Goto('Attack');

Attack:
	dlog("AI : MeleeAttack, Attack  :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	MeleeAttackCount++;
	PlayMeleeAttack(1);
	FinishAnim();
	LastMeleeAttack = Level.TimeSeconds;
	// added here so that they won't immediately fire after a melee attack
	LastFireTime = Level.TimeSeconds;

	Goto('CheckOnEnemy');

MeleeDelay:
	dlog("AI : MeleeAttack, MeleeDelay    :"$Self);

	TweenToFighter(0.10);
	FinishAnim();
	sleep(2);

	Goto('CheckCloak');

CheckOnEnemy:
	dlog("AI : MeleeAttack, CheckOnEnemy   :"$Self);

	if ( CheckMeleeRange(Enemy) && (MeleeAttackCount < 2) )
		Goto('Wait');
	else
		Goto('Done');

Wait:
	dlog("AI : MeleeAttack, Wait   :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);		//keep facing the enemy

	if ( LastMeleeAttack + MeleeAttackRate + ( Frand()*0.25) > Level.TimeSeconds )
	{
		if ( !CheckMeleeRange(Enemy) )
			Goto('Done');
		else
			Goto('Waiting');
	}
	else
		Goto('Begin');


Waiting:
	dlog("AI : MeleeAttack, Waiting   :"$Self);

	if ( FRand() < 0.7 )
	{
		Acceleration = Vect(0,0,0);
		PlayWaitingAgro();
		FinishAnim();
	}
	else if ( FRand() < 0.4 )
	{
		if ( CanIMoveLeftRight(1) )
			Goto('MoveRight');
	}
	else if ( FRand() < 0.6 )
	{
		if ( CanIMoveLeftRight(2) )
			Goto('MoveLeft');
	}
	else
	{
		Acceleration = Vect(0,0,0);
		PlayWaitingAgro();
		FinishAnim();
	}

	Goto('Wait');

MoveLeft:
	dlog("AI : MeleeAttack, MoveLeft   :"$Self);

	PlayFastStrafeLeft();
//	StrafeTo(Destination,Enemy.Location);
	MoveTo2(Destination);

	Goto('Wait');

MoveRight:
	dlog("AI : MeleeAttack, MoveRight   :"$Self);

	PlayFastStrafeRight();
//	StrafeTo(Destination,Enemy.Location);
	MoveTo2(Destination);

	Goto('Wait');

StopAttack:
	dlog("AI : MeleeAttack, StopAttack   :"$Self);

	Disable('Tick');

	Goto('CheckOnEnemy');

Done:
	dlog("AI : MeleeAttack, finished attack   :"$Self);

	if ( MeleeAttackCount >= 2 )
		ValidAttacks[ATTACK_Melee] = 0;

	GotoState(NextState,NextLabel);

Falling:
	dlog("AI : MeleeAttack, Falling   :"$Self);

	PlayInAir();
	FinishAnim();
	WaitForLanding();

	Goto('Falling');

Landed:
	dlog("AI : MeleeAttack, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('Done');
}


//*****************************************************************************
//	SideStepAttack
//*****************************************************************************
//	This state is designed to cause the pawn to make a tactical move in combat
//	the pawn will face the player and take a step to the right or left fireing
State SideStepAttack
{
ignores	HearNoise,
		Tick,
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
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	SideStepAttack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bCanJump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	SideStepAttack:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	SideStepAttack:Bump
	//-----------------------------------------------------------------------------
	function Bump( actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			return;
		}
		Global.Bump( Other );
	}

	//-----------------------------------------------------------------------------
	//	SideStepAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : SideStepAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	SideStepAttack:MayFall
	//-----------------------------------------------------------------------------
	// MayFall() called by engine physics if walking and bCanJump, and
	//	is about to go off a ledge.  Pawn has opportunity (by setting
	//	bCanJump to false) to avoid fall
	function MayFall()
	{
		bCanJump = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	SideStepAttack:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return(TRUE);
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( VSize(Velocity) < 100 )
			{
				Disable('AnimEnd');
				Disable('Tick');
				bIsMoving = FALSE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : SideStepAttack, EncroachingOn()  - Going to Wait  :"$Self);
				Disable('EncroachingOn');
				GotoState('SideStepAttack','NoSideStep');
				return(TRUE);
			}
		}
		return(FALSE);		
	}

	//-----------------------------------------------------------------------------
	//	SideStepAttack:TestSideStepDirection
	//-----------------------------------------------------------------------------
	// direction = 1 for right, 2 for left
	// returns - 0 for no left or right, 1 for right, 2 for left
	function int TestSideStepDirection(int direction)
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

		slog("AI : TestSideStepDirection()");

		if ( direction == 1 )	// check right
		{
			//	check right
			right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
			HitActor = Trace(HitLocation, HitNormal,location+ right*StepLength, location, , Extents);
			if ( HitActor == None )
			{
				Destination = Location + Right*StepLength;
				if ( PointReachable(Destination) )
					return (1);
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
					return (2);
			}
		}

		return(0);
	}

Begin:
	dlog("AI : SideStepAttack, Begin   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	Acceleration = Vect(0,0,0);	// stop the pawn

	Goto('DetermineSideStepDirection');

DetermineSideStepDirection:
	dlog("AI : SideStepAttack, DetermineSideStepDirection   :"$Self);

	if ( FRand() < 0.5 )	//50-50 chance on direction of sidestep
	{
		// try left
		if ( TestSideStepDirection(2) != 0 )
			Goto('SideStepLeft');
		else
			Goto('TryRight');
	}
	else
	{
		// try right
		if ( TestSideStepDirection(1) != 0 )
			Goto('SideStepRight');
		else
			Goto('TryLeft');
	}
	
TryLeft:
	dlog("AI : SideStepAttack, TryLeft   :"$Self);

	if ( TestSideStepDirection(2) != 0 )
		Goto('SideStepLeft');
	else
		Goto('NoSideStep');

TryRight:
	dlog("AI : SideStepAttack, TryRight   :"$Self);

	if ( TestSideStepDirection(1) != 0 )
		Goto('SideStepRight');
	else
		Goto('NoSideStep');

NoSideStep:
	dlog("AI : SideStepAttack, NoSideStep   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	// just return to a different attack state if we can't sidestep
	ValidMoves[MOVE_SideStep] = 0;
	GotoState(NextState, NextLabel);

SideStepLeft:
	dlog("AI : SideStepAttack, SideStepLeft   :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	if ( CanFireAtEnemy(FIRE_Waist,Enemy, DetermineProjectileExtents()) )
	{
		// Now Attack
		PlaySideStepFireLeft();
		MoveTo2(Destination);
		FinishAnim();
	}
	else
	{
		ValidMoves[MOVE_SideStep] = 0;
		GotoState( NextState, NextLabel );
	}
	
	Goto('DoneAttacking');

SideStepRight:
	dlog("AI : SideStepAttack, SideStepRight   :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	if ( CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents()) )
	{
		// Now Attack
		PlaySideStepFireRight();
		MoveTo2(Destination);
		FinishAnim();
	}
	else
	{
		ValidMoves[MOVE_SideStep]  = 0;
		GotoState(NextState, NextLabel);
	}

	Goto('DoneAttacking');

DoneAttacking:
	dlog("AI : SideStepAttack, DoneAttacking  -"$self);
	
	// reset the valid states
	ResetMovement();

	GotoState('ContinueAttacking','Begin');

Falling:
	dlog("AI : SideStepAttack, Falling   :"$Self);

	WaitForLanding();
	Goto('DoneAttacking');
}

//*****************************************************************************
// CoverSpotAttack
//*****************************************************************************
State CoverSpotAttack
{
ignores	HearNoise,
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
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float DistToEnemy;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
		{
			GotoState('ContinueAttacking','Begin');
			return;
		}

		IncreaseStimulus();

		DistToEnemy = VSize( Enemy.Location - Location );
//		if ( (DistToEnemy > ClosingRange) && (StimLevel > 0) )
//		{
//			GotoState('Charging','Begin');
//		}
//		else if ( CheckMeleeRange(Enemy) )
		if ( CheckMeleeRange(Enemy) )
		{
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			GotoState('MeleeAttack','Begin');
		}

	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:DetermineStrafeDirection
	//-----------------------------------------------------------------------------
	function DetermineStrafeDirection()
	{
		// which direction can I strafe
		if (( CoverSpotObject.StrafeLeft > 0 ) && ( CoverSpotObject.StrafeRight > 0 ))
		{
			slog("AI : CoverSpotAttack, strafe both ways is ok");
			GotoState('CoverSpotAttack','StrafeBothWays');
		}
		else if ( CoverSpotObject.StrafeLeft > 0.0 )
		{
			slog("AI : CoverSpotAttack, gotta strafe left");
			GotoState('CoverSpotAttack','StrafeLeft');
		}
		else if ( CoverSpotObject.StrafeRight > 0.0 )
		{
			slog("AI : CoverSpotAttack, gotta strafe right");
			GotoState('CoverSpotAttack','StrafeRight');
		}
		else
			GotoState('CoverSpotAttack','NoStrafe');
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:FindSpecificCoverSpot
	//-----------------------------------------------------------------------------
	function bool FindSpecificCoverSpot()
	{
		local CTV_CoverSpot	CoverP;

		//<NOTE> All vs Radius --- All allows LD's to set up scenarios where pawn may run out of area, to a coverspot
		//		 Radius vs RadiusVis - Radius allows coverspots, usually not directly visible, to be considered candidates for 
		//		 yse
		//		 assumed that LD's who assign specific coverspots will ensure that there is a path to them by the assigned pawn
		//		 thus, saving on the path finding test, may still have to path to navigate to spot
//		foreach AllPathNodes( class'CTV_CoverSpot', CoverP )
		foreach RadiusPathNodes( class'CTV_CoverSpot', CoverP, 800 )
		{
			if ( (CoverP.Tag == Self.CoverSpotTag) && (!CoverP.bOccupied) )
			{
				CoverSpotObject = CoverP;
				OrderObject = CoverSpotObject;
				Destination = CoverSpotObject.Location;
				CoverSpotObject.bOccupied = TRUE;
				return(TRUE);	// indicate a cover spot was found
			}
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:DodgeMove
	//-----------------------------------------------------------------------------
	function DodgeMove()
	{
		if ( FRand() < 0.2 )
			GotoState('CoverSpotAttack','NoStrafe');
		else
			DetermineStrafeDirection();
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:CheckDodgeAction
	//-----------------------------------------------------------------------------
	function bool CheckDodgeAction()
	{
		local vector outVect;

		if ( bTargeted && (CheckFOV( self.Location, Self.Rotation, TargetedBy, SightRadius, cosFOV, outVect) > 0.0) )
			return(TRUE);
		else
			return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:StillInSight
	//-----------------------------------------------------------------------------
	function bool StillInSight()
	{
		local vector OutVect;

		if ( CheckFOV( self.Location, Self.Rotation, Enemy, SightRadius, cosFOV, outVect) > 0.1 )
			return(TRUE);
		else
			return(FALSE);
	}

Begin:
	dlog("AI : CoverSpotAttack, Begin  :"$Self);

	if ( bAtCoverSpot )
		Goto('Attack');
	else
		Goto('GetToCoverSpot');

GetToCoverSpot:
	dlog("AI : CoverSpotAttack, GetToCoverSpot  :"$Self);

	// am I assigned a specific cover spot?
	if ( bUseCoverSpotTag )	
	{
		if ( FindSpecificCoverSpot() )
		{
			OrderObject = CoverSpotObject;
			Goto('MoveToCoverSpot');
		}
	}

	// is there a cover spot? or is the enemy to close to me to go for one?
	if ( !FindCoverSpot(1000) || (VSize(Enemy.Location - Location) < 250) )
	{
		slog("AI : CoverSpotAttack - Could not find a cover spot or too close to enemy-"$VSize(Enemy.Location - Location)$" self-"$self);
		Goto('Done');
	}
	OrderObject = CoverSpotObject;

	Goto('MoveToCoverSpot');

MoveToCoverSpot:
	dlog("AI : CoverSpotAttack, MoveToCoverSpot  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( !GetDestination() )
	{
		slog("AI : CoverSpotAttack, MoveToCoverSpot - Unable to find a path to the coverspot("$CoverSpotObject$")  OrderObject="$OrderObject$"   :"$Self);
		GotoState('ContinueAttacking','Begin');
	}
	else
		Goto('Moving');

Moving:
	dlog("AI : CoverSpotAttack, Moving   :"$Self);

	LoopRunning();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
	{
		TweenToFighter(0.1);
		FinishAnim();
		Goto('Attack');
	}
	else
	{
		Goto('MoveToCoverSpot');
	}

Attack:
	dlog("AI : CoverSpotAttack, Attack  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.01);
	FinishAnim();

	TurnToward(Enemy);

	bAtCoverSpot = TRUE;

	// determine what kind of cover spot this is
	if (CoverSpotObject.bDuckCover && !CoverSpotObject.bStandingCover)
	{
		Goto('HandleDuckingCover');
	}
	else if ( CoverSpotObject.bStandingCover )
	{
		Goto('HandleStandingCover');
	}
	// is this a valid cover spot?
	else if ( !CoverSpotObject.bStandingCover && !CoverSpotObject.bDuckCover )
	{
		// cover spot had no real cover, no standing or ducking cover, bad coverspot
		elog("AI : CoverSpotAttack, CoverSpot cover properties were not set");
		bAtCoverSpot = False;
		ChooseAttackStyle();
	}

HandleDuckingCover:
	dlog("AI : CoverSpotAttack, HandleDuckingCover  :"$Self);

//<NOTE>MIA - Orig condition, prior to C++ code change
//	if ( bTargeted && InFieldOfView(TargetedBy, self, 7, cosFOV)!=0 )
	if ( CheckDodgeAction() )
	{
		DodgeMove();
	}
	else
		Goto('CanIFire');

HandleStandingCover:		
	dlog("AI : CoverSpotAttack, HandleStandingCover   :"$Self);

//<NOTE>MIA - Orig condition, prior to C++ code change
//	if ( bTargeted && InFieldOfView(TargetedBy, self, 7, cosFOV)!=0 )
	if ( CheckDodgeAction() )
	{
		DodgeMove();
	}
	else
	{
		DetermineStrafeDirection();
	}

StrafeRight:
	dlog("AI : CoverSpotAttack, StrafeRight  :"$Self);
	
	if ( ValidEnemy() )
	{
		//right
		Destination = vect(0,0,1) cross vector(CoverSpotObject.Rotation);	// assuming up vector is straight up
		Destination = Normal(Destination);
		Destination = Location + (Destination*CoverSpotObject.StrafeRight);

		PlayStepRight();

		StrafeFacing(Destination, Enemy);
		FinishAnim();
	}

	Goto('AttackingRight');

StrafeLeft:
	dlog("AI : CoverSpotAttack, StrafeLeft  :"$Self);

	if ( ValidEnemy() )
	{
		Destination = vector(CoverSpotObject.Rotation) cross vect(0,0,1);	// assuming up vector is straight up
		Destination = Normal(Destination);
		Destination = Location + (Destination * CoverSpotObject.StrafeLeft);

		PlayStepLeft();

		StrafeFacing(Destination, Enemy);
		FinishAnim();
	}
	Goto('AttackingLeft');

	
StrafeBothWays:
	dlog("AI : CoverSpotAttack, StrafeBothWays   :"$Self);

	if ( FRand() < 0.50 )
		Goto('StrafeRight');
	else
		Goto('StrafeLeft');

NoStrafe:
	dlog("AI : CoverSpotAttack, NoStrafe   :"$Self);

	Goto('AttackOverObstruction');

AttackingRight:
	dlog("AI : CoverSpotAttack, AttackingRight  :"$Self);

	TurnToward(Enemy);
	sleep(0.01);

	if ( CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents()) )
	{
		// Now Attack
		PlayRangedAttack();
AttackRightTurn:
		TurnToward(Enemy);
		sleep(0.01);
		if ( AnimFrame < 0.8 )
			Goto('AttackRightTurn');
		FinishAnim();
	}

	Goto('StrafeBackFromRight');

AttackingLeft:
	dlog("AI : CoverSpotAttack, AttackingLeft  :"$Self);

	TurnToward(Enemy);

	if ( CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents()) )
	{
		// Now Attack
		PlayRangedAttack();
AttackTurnLeft:
		TurnToward(Enemy);
		sleep(0.01);
		if ( AnimFrame < 0.8 && AnimSequence == 'Fire' )
			Goto('AttackTurnLeft');
		FinishAnim();
	}

	Goto('StrafeBackFromLeft');

AttackOverObstruction:
	dlog("AI : CoverSpotAttack, AttackOverObstruction  :"$Self);

	TurnToward(Enemy);

	if ( CanFireAtEnemy(FIRE_Shoulder, Enemy, DetermineProjectileExtents()) )
	{
		// Now Attack
		PlayShoulderRangedAttack();
AttackOverTurn:
		TurnToward(Enemy);
		sleep(0.01);
		if ( AnimFrame < 0.8 && AnimSequence == 'FireShldr' )
			Goto('AttackOverTurn');
		FinishAnim();
	}

	Goto('ContinueAttack');

WaitingToFire:
	dlog("AI : CoverSpotAttack, WaitingToFire   :"$Self);

	TurnToward(Enemy);

	Acceleration = Vect(0,0,0);

	PlayIdleAgro();
	FinishAnim();

	Goto('CanIFire');

CanIFire:
	dlog("AI : CoverSpotAttack, CanIFire   :"$Self);

	if ( LastFireTime + RefireRate > Level.TimeSeconds )
		Goto('WaitingToFire');
	else
		Goto('AttackOverObstruction');

StrafeBackFromLeft:
	dlog("AI : CoverSpotAttack, StrafeBack   :"$Self);

	if ( ValidEnemy() )
	{
		PlayStepRight();
		StrafeFacing(CoverSpotObject.Location, Enemy);
		finishAnim();
	}
	Goto('ContinueAttack');

StrafeBackFromRight:
	dlog("AI : CoverSpotAttack, StrafeBackFromRight  :"$Self);

	if ( ValidEnemy() )
	{
		PlayStepLeft();
		StrafeFacing(CoverSpotObject.Location, Enemy);
		FinishAnim();
	}
	Goto('ContinueAttack');

ContinueAttack:
	dlog("AI : CoverSpotAttack, ContinueAttack  :"$Self);

	if ( ValidEnemy() && StillInSight() )
	{
		LastSeenPos = Enemy.Location;
		Goto('Attack');
	}
	else
		Goto('Done');

Done:
	dlog("AI : CoverSpotAttack, Done  :"$Self);

	bAtCoverSpot = FALSE;
	GotoState( NextState, NextLabel );

Falling:
	dlog("AI : CoverSpotAttack, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}


//*****************************************************************************
// GrenadeAttack
//*****************************************************************************
//	State handles the Pawn throwing a grenade and reacting appropriately
State GrenadeAttack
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
	//	GrenadeAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
	}

	//-----------------------------------------------------------------------------
	//	GrenadeAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : GrenadeAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	GrenadeAttack:MeasureDistance
	//-----------------------------------------------------------------------------
	function bool MeasureDistance()
	{
		local float DistToEnemy;

		DistToEnemy = VSize(Enemy.Location - Self.Location);

		if ( (DistToEnemy > maxGrenadeRange) || (DistToEnemy < minGrenadeRange) )
			return(FALSE);
		else
			return(TRUE);
	}

	//-----------------------------------------------------------------------------
	//	GrenadeAttack:CheckOnThrowSafety
	//-----------------------------------------------------------------------------
	function bool CheckOnThrowSafety()
	{
		local CTV_AiPawn OtherPawn;
		local pawn Next;

		Next = Level.PawnList;

		// if there is a pawn near the enemy don't throw the grenade
		While ( Next != None )
		{
			if ( Next != Self )
			if ( Next != Enemy )
			if ( Next.Health > 0 )
			if ( Next.IsA('CTV_AiPawn') )
			if ( VSize(Enemy.Location - Next.Location) < 384 )
			{
				slog("AI : GrenadeAttack, CheckOnThrowSafety() - Pawn within range   :"$Self);
				return(FALSE);
			}
			Next = Next.NextPawn;
		}

		return(TRUE);
	}

	//-----------------------------------------------------------------------------
	//	GrenadeAttack:CheckOnThrowingWindow
	//-----------------------------------------------------------------------------
	function bool CheckOnThrowingWindow()
	{
		local actor		HitActor;
		local vector	HitLocation, HitNormal, extents, HandLocation;
		local rotator	hRotation;

		Extents.X = Self.CollisionRadius * 2;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight * 0.5;

		C3DGetAttachPtCoords( 'GrenadePoint', HandLocation, hRotation );

		// just do a rough trace
		HitActor = Trace(HitLocation, HitNormal, Enemy.Location, HandLocation, ,Extents); 
		slog("AI : GrenadeAttack, CheckOnThrowingWindow() - HitActor ="$HitActor);
		if ( HitActor == None || HitActor == Enemy )
			return(TRUE);
		else
			return(FALSE);
	}


Begin:
	dlog("AI : GrenadeAttack, Begin  :"$Self);

	// Sanity Checks for this state
	// 1. We need to know about an enemy, then
	// 2. We need to make sure he is not too close and if not,
	// 3. We need to have a grenade attack and
	// 4. We need at least one grenade and then
	// 5. We need to be able to determine if we can throw it at the enemy and if not
	// 6. We need to determine if we can roll it to the enemy

	// is there a valid enemy
	if( !ValidEnemy() )
	{
		slog("AI : GrenadeAttack, Begin, Not a ValidEnemy()");
		ChooseNextState();
	}
	else if ( !bHasGrenadeAttack || numGrenades <= 0 )
	{
		slog("AI : GrenadeAttack, Begin - No Grenades or No Grenade Attack   :"$Self);
		bHasGrenadeAttack = FALSE;
		ValidAttacks[ATTACK_Grenade] = 0;
		Goto('Exit');
	}
	else
	{
		Goto('CheckGrenadeDistance');
	}

CheckGrenadeDistance:
CanIThrowGrenade:
	dlog("AI : GrenadeAttack, CheckGrenadeDistance  :"$Self);

	if ( !MeasureDistance() )
	{
		slog("AI : GrenadeAttack, CheckGrenadeDistance - Enemy too close or too far   :"$Self);
		ValidAttacks[ATTACK_Grenade] = 0;
		Goto('Exit');
	}
	else if ( !CheckOnThrowSafety() )
	{
		slog("AI : GrenadeAttack, CheckGrenadeDistance - Another Pawn was too close to enemy to throw grenade   :"$Self);
		ValidAttacks[ATTACK_Grenade] = 0;
		Goto('Exit');
	}
	else if ( !CheckOnThrowingWindow() )
	{
		slog("AI : GrenadeAttack, CheckGrenadeDistance - Something is in the way of the throw   :"$Self);
		ValidAttacks[ATTACK_Grenade] = 0;
		Goto('Exit');
	}
	else if ( LastGrenadeTime + GrenadeRefireRate + FRand() > Level.TimeSeconds )
	{
		slog("AI : GrenadeAttack, CheckGrenadeDistance - Passed Checks,  RefireRate Delay   :"$Self);
		Goto('WaitToAttack');
	}
	else
		Goto('ThrowGrenade');
	

WaitToAttack:
	dlog("AI : GrenadeAttack, WaitToAttack  :"$Self);

	TurnToward(Enemy);
	PlayIdleAgro();
	FinishAnim();
	Goto('CanIThrowGrenade');

ThrowGrenade:
	dlog("AI : GrenadeAttack, ThrowGrenade  :"$Self);

	if ( bCloaks && bIsCloaked )
	{
		HandleCloakingDevice(FALSE);
		Sleep(0.2);
		Goto('WaitToAttack');
	}

	Acceleration = Vect(0,0,0);	// make sure the pawn is stopped when it throws the grenade
	TurnToward(Enemy);

	PlayGrenadeThrowing();
	numGrenades--;
	FinishAnim();

	Goto('DoneAttacking');	//Goto('AttackLoop');

DoneAttacking:
	dlog("AI : GrenadeAttack, DoneAttacking   :"$Self);

	ResetAttacks();

Exit:
	dlog("AI : GrenadeAttack, Exit  :"$Self);

	if ( ValidAttacks[ATTACK_Grenade] == 0 )
		GotoState('ContinueAttacking','Done');
	else
		GotoState(NextState, NextLabel);
	
}


// Maintains and returns the appropriate cover fire vector
function vector GetCoverFireVector()
{
	numCoverFireVec++;

	return(CoverFireVectors[numCoverFireVec-1]);
	
}

//*****************************************************************************
//	CoverFire
//*****************************************************************************
State CoverFire
// The idea here is to have the pawn spray fire in the direction of the player, not actually aiming, just firing
// ie-> spraying fire with a fully automatic machine gun
{
	//-----------------------------------------------------------------------------
	//	CoverFire:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//plog( "AI : CoverFire, I (" $self $") Took Damage ");
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	CoverFire:GatherCoverFireVectors
	//-----------------------------------------------------------------------------
	function GatherCoverFireVectors()
	{
		local vector	right, left;

		numCoverFireVec = 0;

		CoverFireVectors[1] = Enemy.Location - Location;
		
		right = vect(0,0,1) cross CoverFireVectors[1];	// assuming up vector is straight up
		left = CoverFireVectors[1] cross vect(0,0,1);

		CoverFireVectors[0] = CoverFireVectors[1] + (right*0.05);
		CoverFireVectors[2] = CoverFireVectors[1] + (left*0.05);
	}

Begin:
//	BroadCastMessage("CoverFire");

	sleep(0.01);		// got to give the engine a chance

	Acceleration = Vect(0,0,0);	// stop the pawn from moving

	TweenToFighter(0.1);
	FinishAnim();

	Goto('PlotCoverFire');

PlotCoverFire:
	GatherCoverFireVectors();
	sleep(0.01);		// gotta give the engine a chance

	Goto('CanIFire');

CanIFire:
	sleep(0.01);	// gotta give the engine a chance
	if ( (LastFireTime + RefireRate) > Level.TimeSeconds )
	{
//<FIX> remove for now, it doesn't look right
		x = DetermineTurnDirection(Enemy);
		if ( x == 1 )
			PlayTurnRight();
		else if ( x == 2 );
			PlayTurnLeft();

		TurnToward(Enemy);
		Goto('WaitToAttack');
	}
	else
		Goto('ReadyToAttack');

WaitToAttack:
	sleep(0.01);

//<FIX> remove for now, it doesn't look right
	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);
	Goto('CanIFire');

ReadyToAttack:
//<FIX> remove for now, it doesn't look right
	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	// Now Attack
	PlayRangedAttack();
	FinishAnim();

	if ( numCoverFireVec >= 3 || !InFOV(Enemy,self,7)) // make it exit this a little quicker when enemy moves away
		Goto('DoneAttacking');
	else
		Goto('CanIFire');

DoneAttacking:
	//plog("AI : CoverFire, DoneAttacking - NextState= "$NextState$"  NextLabel="$NextLabel);

	// reset the valid states
	ResetAttacks();

	GotoState(NextState, NextLabel);

}






//
//-------		TACTICAL MOVE STATES		 -------		
//


//*****************************************************************************
//	Tactical Retreat
//*****************************************************************************
//	This state is designed to cause the pawn to make a tactical move in combat
//	The pawn will take a few steps backward, retreating to an extent, creating more
//	space between him and the enemy
State TacticalRetreat
{
ignores	HearNoise,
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
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		bAvoidLedges = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bAvoidLedges = FALSE;
		bIsMoving = FALSE;
	}
	
	//-----------------------------------------------------------------------------
	//	TacticalRetreat:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = FALSE;
		Disable('MayFall');
		Acceleration = Vect(0,0,0);
		GotoState('TacticalRetreat','Done');
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			Disable('AnimEnd');
			GotoState('TacticalRetreat','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('TacticalRetreat','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	TacticalRetreat:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( Other == Enemy )
			{
				NextState = 'ContinueAttacking';
				NextLabel = 'Done';
				GotoState('MeleeAttack','Begin');
				return;
			}
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('TacticalRetreat','Done');
			return;
		}
		Global.Bump( Other );
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( Other == Enemy )
			{
				NextState = 'ContinueAttacking';
				NextLabel = 'Done';
				GotoState('MeleeAttack','Begin');
				return(TRUE);
			}
			Disable('AnimEnd');
			Disable('Tick');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('TacticalRetreat','Done');
			return(TRUE);
		}
		Return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
		if ( GetAnimGroup(AnimSequence) == 'Movement' && bIsMoving )
			CanIShoot();
	}

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:CanIShoot
	//-----------------------------------------------------------------------------
	function bool CanIShoot()
	{
		local vector OutVect;

//<NOTE>MIA - Orig condition, prior to C++ code change
//		if ( InFieldOfView(Enemy, Self, Self.SightRadius, runningCosFOV, , 7) != 0 )
		if( CheckFOV( self.Location, Self.Rotation, TargetedBy, SightRadius, cosFOV, outVect) > 0.0 )
		{
			if ( bHasRangedAttack && CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents()) )
				GotoState('TacticalRetreat','ShootAndStepBack');
		}
	}

Begin:
	dlog("AI : TacticalRetreat, Begin  :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	// face the enemy
	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);

	if ( TestRetreat() )
	{
		Goto('StepBack');
	}

	// could not step back
	ValidMoves[MOVE_TacticalRetreat] = 0;
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	GotoState(NextState, NextLabel);

StepBack:
	dlog("AI : TacticalRetreat, StepBack  :"$Self);
	
	Disable('Tick');

	Destination = Location+Vector(Rotation)*-96;
	
	bIsMoving = TRUE;
	PlayRunningBackwards();
	MoveTo2(Destination);
	bIsMoving = FALSE;

	GotoState( NextState, NextLabel );

ShootAndStepBack:
	dlog("AI : TacticalRetreat, ShootAndStepBack  :"$Self);

	Disable('Tick');

	Destination = Location+Vector(Rotation)*-96;

	bIsMoving = TRUE;
	PlayWalkBackAndFire();
	MoveTo2(Destination);
	bIsMoving = FALSE;

	Goto('Done');

Done:
	dlog("AI : TacticalRetreat, Done   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	GotoState(NextState, NextLabel);

StartJump:
	dlog("AI : TacticalRetreat, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : TacticalRetreat, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : TacticalRetreat, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Enable('AnimEnd');

	GotoState(NextState, NextLabel);
	
}


//*****************************************************************************
//	Tactical Advance
//*****************************************************************************
// short advance towards the enemy 6ft+(0..6)ft
State TacticalAdvance
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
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
	//	TacticalAdvance:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		bAvoidLedges = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bAvoidLedges = FALSE;
	}
	
	//-----------------------------------------------------------------------------
	//	TacticalAdvance:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = FALSE;
		Disable('MayFall');
		Acceleration = Vect(0,0,0);
		GotoState('TacticalAdvance','Done');
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			Disable('AnimEnd');
			GotoState('TacticalAdvance','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('TacticalAdvance','Landed');
	}
	

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( Other == Enemy )
			{
				NextState = 'ContinueAttacking';
				NextLabel = 'Done';
				GotoState('MeleeAttack','Begin');
			}
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('TacticalAdvance','Done');
			return;
		}
		Global.Bump( Other );
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return(TRUE);
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( VSize(Velocity) < 100 )
			{
				Disable('AnimEnd');
				Disable('Tick');
				bIsMoving = FALSE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : TacticalAdvance, EncroachingOn()  - Going to Wait  :"$Self);
				Disable('EncroachingOn');
				GotoState('TacticalAdvance','Done');
				return(TRUE);
			}
		}
		return(FALSE);		
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('TacticalAdvance', 'StepForward');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('TacticalAdvance', 'AdjustFromWall');
			}
			else
				GotoState('TacticalAdvance','Done');
		}
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
	}

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:TestAdvance
	//-----------------------------------------------------------------------------
	function bool TestAdvance()
	{
		local Actor		HitActor;
		local vector	HitLocation, HitNormal, Extents;
			
		Extents.X = Self.CollisionRadius;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight;

		HitActor  = Trace(HitLocation, HitNormal, Location+Vector(Rotation)*96, Location,, Extents);	//96 = 6feet
		if ( HitActor == None )
		{
			if ( PointReachable(Location+Vector(Rotation)*96) )
				Return(TRUE);
			else
				Return(FALSE);
		}
		else
			Return(FALSE);
	}

Begin:
	dlog("AI : TacticalAdvance, Begin   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	// face the enemy
	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);


	if ( TestAdvance() )
	{
		Goto('StepForward');
	}

	// could not step forward
	GotoState(NextState, NextLabel);

StepForward:
	dlog("AI : TacticalAdvance, StepForward   :"$Self);

	LoopRunning();
	Destination = Location+Vector(Rotation)*96;
	MoveTo2(Destination);

	Goto('Done');

Done:
	dlog("AI : TacticalAdvance, Done   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	GotoState( 'ContinueAttacking', 'Done');

StartJump:
	dlog("AI : TacticalAdvance, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : TacticalAdvance, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : TacticalAdvance, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Enable('AnimEnd');

	GotoState('ContinueAttacking', 'Done');
	
AdjustFromWall:
	dlog("AI : Charging, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('Done');
}


//*****************************************************************************
//	TacticalMove
//*****************************************************************************
State TacticalMove
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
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
	//	TacticalMove:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bCanJump = FALSE;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAvoidLedges = TRUE;
		bIsMoving = FALSE;
		bIsFalling = FALSE;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bAvoidLedges = FALSE;
		bIsMoving = FALSE;
		bIsFalling = FALSE;
		Enable('AnimEnd');
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanjump = FALSE;
		// stop the pawn, tell it to plot another move
		Acceleration = Vect(0,0,0);
		bIsFalling = TRUE;

		dlog("AI : TacticalMove, MayFall - Going to ContinueAttacking:Done  "$Self);
		Disable('AnimEnd');
		ValidMoves[MOVE_TacticalMove] = 0;
		GotoState('ContinueAttacking','Done');
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			Disable('AnimEnd');
			bIsMoving = FALSE;
			GotoState('TacticalMove','Jumped');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		Disable('AnimEnd');
		bIsMoving = FALSE;
		GotoState('TacticalMove','Landed');
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		bIsMoving = FALSE;
		slog("AI : TacticalMove, TakeDamage - Going To ContinueAttacking:Done  "$Self);
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();

		if (( AnimSequence == 'RunL' ) || ( AnimSequence == 'RunR' ))
			GroundSpeed = SetGroundSpeed * RunningSpeed * 0.75;
		else
			GroundSpeed = SetGroundSpeed * RunningSpeed;

		if ( !ValidEnemy() || VSize(Enemy.Location - Self.Location) < 128 )
		{
			GotoState('TacticalMove','Done');
			return;
		}

		if ( CheckForHazards() )
		{
			dlog("AI : TacticalMove, Tick  - Discovered Hazard  "$Self);
			Disable('AnimEnd');
			bIsMoving = FALSE;
			GotoState('AvoidHazard','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return(TRUE);
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( VSize(Velocity) < 100 )
			{
				Disable('AnimEnd');
				Disable('Tick');
				bIsMoving = FALSE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : TacticalMove, EncroachingOn()  - Going to Done  :"$Self);
				Disable('EncroachingOn');
				GotoState('TacticalMove','Done');
				return(TRUE);
			}
		}
		return(FALSE);		
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			Disable('Bump');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			Disable('AnimEnd');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			dlog("AI : TacticalMove, Bump()  - Going to Done  :"$Self);
//			Disable('Bump');
			GotoState('TacticalMove','Done');
			return;
		}
		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		GotoState('TacticalMove','Done');		
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
		if ( bIsMoving && (Physics == PHYS_Walking) )
		{
			dlog("AI : TacticalMove, AnimEnd  - Going to TacticalMove:Moving  "$Self);
			GotoState('TacticalMove','Moving');
		}
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:PickDestination
	//-----------------------------------------------------------------------------
	function PickDestination(bool bNoCharge)
	{
		local vector pickdir, enemydir, enemyPart, Y, minDest;
		local actor HitActor;
		local vector HitLocation, HitNormal, collSpec;
		local float Aggression, enemydist, minDist, strafeSize, optDist;
		local bool success, bNoReach, bChangeDir, bStrafeDir;
	
		bChangeDir = false;
		
		success = false;
		enemyDist = VSize(Self.Location - Enemy.Location);
		Aggression = 2 * (AggressiveNess + FRand()) - 1.1;

		if ( Enemy.IsA('PlayerPawn') && (StimLevel < 0) )
			Aggression = Aggression - 2 - 2 * CombatStyle;

		if ( enemyDist > 1000 )
			Aggression += 1;
		if ( bIsPlayer && !bNoCharge )
			bNoCharge = ( Aggression < FRand() );

		if ( (Physics == PHYS_Walking) || (Physics == PHYS_Falling) )
		{
			if (Self.Location.Z > Enemy.Location.Z + 140) //tactical height advantage
				Aggression = FMax(0.0, Aggression - 1.0 + AggressiveNess);
			else if (Self.Location.Z < Enemy.Location.Z - CollisionHeight) // below enemy
			{
				if ( !bNoCharge && (Aggression > 0) && (FRand() < (1-AggressiveNess)) )
				{
					GotoState('TacticalMove','Charge');
					return;
				}
				else if ( (enemyDist < 1.1 * (Enemy.Location.Z - Self.Location.Z)) && !actorReachable(Enemy) )
				{
					bNoReach = TRUE;
					aggression = -1.5 * FRand();
				}
			}
		}
	
		if (!bNoCharge && (Aggression > 2 * FRand()))
		{
			if ( bNoReach && (Physics != PHYS_Falling) )
			{
				GotoState('TacticalMove', 'NoReach');
			}
			else
				GotoState('TacticalMove','Charge');
			return;
		}

		if (enemyDist > 240)
			Aggression += 0.4 * FRand();
			
		enemydir = (Enemy.Location - Location)/enemyDist;
		minDist = FMin(160.0, 3*CollisionRadius);
		optDist = 80 + FMin(EnemyDist, 250 * (FRand() + FRand()));
		Y = (enemydir Cross vect(0,0,1));
		if ( Physics == PHYS_Walking )
		{
			Y.Z = 0;
			enemydir.Z = 0;
		}
		else
			enemydir.Z = FMax(0,enemydir.Z);
			
		strafeSize = FMax(-0.7, FMin(0.85, (2 * Aggression * FRand() - 0.3)));
		enemyPart = enemydir * strafeSize;
		strafeSize = FMax(0.0, 1 - Abs(strafeSize));
		pickdir = strafeSize * Y;
		if ( bStrafeDir )
			pickdir *= -1;
		bStrafeDir = !bStrafeDir;
		collSpec.X = CollisionRadius;
		collSpec.Y = CollisionRadius;
		collSpec.Z = FMax(6, CollisionHeight - 18);
		
		minDest = Location + minDist * (pickdir + enemyPart);
		HitActor = Trace(HitLocation, HitNormal, minDest, Location, false, collSpec);
		if (HitActor == None)
		{
			success = (Physics != PHYS_Walking);
			if ( !success )
			{
				collSpec.X = FMin(14, 0.5 * CollisionRadius);
				collSpec.Y = collSpec.X;
				HitActor = Trace(HitLocation, HitNormal, minDest - (18 + MaxStepHeight) * vect(0,0,1), minDest, false, collSpec);
				success = (HitActor != None);
			}
			if (success)
				Destination = minDest + (pickdir + enemyPart) * optDist;
		}
	
		if ( !success )
		{					
			collSpec.X = CollisionRadius;
			collSpec.Y = CollisionRadius;
			minDest = Location + minDist * (enemyPart - pickdir);
			HitActor = Trace(HitLocation, HitNormal, minDest, Location, false, collSpec);
			if (HitActor == None)
			{
				success = (Physics != PHYS_Walking);
				if ( !success )
				{
					collSpec.X = FMin(14, 0.5 * CollisionRadius);
					collSpec.Y = collSpec.X;
					HitActor = Trace(HitLocation, HitNormal, minDest - (18 + MaxStepHeight) * vect(0,0,1), minDest, false, collSpec);
					success = (HitActor != None);
				}
				if (success)
					Destination = minDest + (enemyPart - pickdir) * optDist;
			}
			else
			{
				if ( (StimLevel <= 0) && Enemy.IsA('PlayerPawn') )
					enemypart = vect(0,0,0);
				else if ( (enemydir Dot enemyPart) < 0 )
					enemyPart = -1 * enemyPart;
				pickDir = Normal(enemyPart - pickdir + HitNormal);
				minDest = Location + minDist * pickDir;
				collSpec.X = CollisionRadius;
				collSpec.Y = CollisionRadius;
				HitActor = Trace(HitLocation, HitNormal, minDest, Location, false, collSpec);
				if (HitActor == None)
				{
					success = (Physics != PHYS_Walking);
					if ( !success )
					{
						collSpec.X = FMin(14, 0.5 * CollisionRadius);
						collSpec.Y = collSpec.X;
						HitActor = Trace(HitLocation, HitNormal, minDest - (18 + MaxStepHeight) * vect(0,0,1), minDest, false, collSpec);
						success = (HitActor != None);
					}
					if (success)
						Destination = minDest + pickDir * optDist;
				}
			}	
		}
					
		if ( !success )
			GotoState('TacticalMove','Done');
		else
		{
			pickDir = (Destination - Location);
			enemyDist = VSize(pickDir);
			if ( enemyDist > minDist + 2 * CollisionRadius )
			{
				pickDir = pickDir/enemyDist;
				HitActor = Trace(HitLocation, HitNormal, Destination + 2 * CollisionRadius * pickdir, Location, false);
				if ( (HitActor != None) && ((HitNormal Dot pickDir) < -0.6) )
					Destination = HitLocation - 2 * CollisionRadius * pickdir;
			}
		}
	}

Begin:
	dlog("AI : TacticalMove, Begin  :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	Acceleration = Vect(0,0,0);

	if ( ValidAttacks[ATTACK_Charge] == 1 )
		PickDestination(FALSE);
	else
		PickDestination(TRUE);

Moving:
	dlog("AI : TacticalMove, Moving   :"$Self);

	if ( bIsGuarding || Orders==HardGuard )
	{
		if (VSize(Destination - GuardPObject.Location) > GuardPObject.GuardingRadius)
			Goto('Done');
	}

	if ( !PointReachable(Destination) )
	{
		dlog("AI : TacticalMove, Moving - Destination Not Reachable  "$Self);
		ValidMoves[MOVE_TacticalMove] = 0;
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.1);
		Goto('Done');
	}

	bIsMoving = TRUE;

	if ( !DetermineRunType(Enemy, Destination) )
	{
		if ( SpecialPause > 0.0 )
		{
			Disable('AnimEnd');
			Acceleration = vect(0,0,0);
			TweenToFighter(0.1);
			Sleep(SpecialPause);
			Enable('AnimEnd');
			SpecialPause = 0.0;
		}
		x = DetermineTurnDirection3(Enemy);
		if ( x == 1 )
		{
			if ( CanRunAndFire() )
				PlaySideStepFireLeft();
			else
				PlayFastStrafeLeft();
		}
		else  if ( x == 2 )
		{
			if ( CanRunAndFire() )
				PlaySideStepFireRight();
			else
				PlayFastStrafeRight();
		}
		else if ( x == 3 )
		{
			if ( CanRunAndFire() )
				PlayWalkBackAndFire();
			else
				PlayRunningBackwards();
		}
		else
		{
			if ( CanRunAndFire() )
				PlayRunningAndFiring();
			else
				LoopRunning();
		}
		StrafeTo(Destination, Enemy.Location);
	}
	else
	{
		if ( SpecialPause > 0.0 )
		{
			Disable('AnimEnd');
			Acceleration = vect(0,0,0);
			TweenToFighter(0.1);
			Sleep(SpecialPause);
			Enable('AnimEnd');
			SpecialPause = 0.0;
		}

		if ( CanRunAndFire() )
			PlayRunningAndFiring();
		else
			LoopRunning();

		MoveTo(Destination);	// move to the target
	}

	MoveTarget = DupMoveTarget;
	Goto('Done');

Charge:
	dlog("AI : TacticalMove, Charge   :"$Self);

	if ( bIsGuarding || Orders==HardGuard )
		GotoState('DefendSpot','Attack');
	else
		GotoState('Charging','Begin');

NoReach:
	dlog("AI : TacticalMove, NoReach   :"$Self);

	ValidMoves[MOVE_TacticalMove] = 0;

	Goto('Done');

Done:
	dlog("AI : TacticalMove, Done   :"$Self);

	bIsMoving = FALSE;

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	GotoState(NextState, NextLabel);

StartJump:
	dlog("AI : TacticalMove, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : TacticalMove, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : TacticalMove, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	bIsFalling = FALSE;

	Enable('AnimEnd');
	Goto('Moving');
}


//*****************************************************************************
//	Charging
//*****************************************************************************
// Handles the pawn closing distance between the player and himself
State Charging
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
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
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		Disable('HearNoise');
		Disable('AnimEnd');
		Disable('Bump');
		Disable('Tick');
		Disable('Timer');

		Destination = Vect(0,0,0);
		bAvoidLedges = FALSE;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		bIsAttacking = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Charging:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bAvoidLedges = FALSE;
		bIsMoving = FALSE;
	}
	
	//-----------------------------------------------------------------------------
	//	Charging:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		slog("AI : Charging, Falling event  "$Self);
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			Disable('Animend');
			GotoState('Charging','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	Charging:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		slog("AI : Charging, Landed event  "$Self);
		GotoState('Charging','Landed');
	}
	
	//-----------------------------------------------------------------------------
	//	Charging:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return(TRUE);
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( VSize(Velocity) < 50 )
			{
				Disable('AnimEnd');
				Disable('Tick');
				bIsMoving = FALSE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : Charging, EncroachingOn()  - Going to Wait  :"$Self);
				GotoState('Holding','Begin');
				return(TRUE);
			}
		}
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Charging:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			Disable('Bump');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			Disable('AnimEnd');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			dlog("AI : Charging, Bump()  - Going to Wait  :"$Self);
			GotoState('Holding','Begin');
//			GotoState('Charging','Done');
			return;
		}
//		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	Charging:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();

		if ( !ValidEnemy() )
		{
			GotoState('ContinueAttacking','Begin');
			return;
		}

		if ( bCloaks && bIsCloaked )
		{
			if ( VSize(Enemy.Location - Self.Location) < MaxCloakRange+Self.CollisionRadius+Enemy.CollisionRadius )
				HandleCloakingDevice(FALSE);
		}

		if ( CheckMeleeRange(Enemy) )
		{
			dlog("AI : Charging, Tick(), in melee range   "$Self);
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			Disable('AnimEnd');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('MeleeAttack','Begin');
			return;
		}

		if ( VSize(Enemy.Location - Location ) < (0.5*ClosingRange) && bHasRangedAttack)
		{
			dlog("AI : Charging, Tick(), close enough   "$Self);
			ValidAttacks[ATTACK_Charge] = 0;
			Disable('AnimEnd');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('ContinueAttacking','Done');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
		if ( bIsMoving && Physics!=PHYS_Falling)
		{
			slog("AI : Charging, AnimEnd()  - going to moving  :"$Self);
			GotoState('Charging','Moving');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		slog("AI : Charging, Timer()   :"$Self);
		if ( !ActorReachable(Enemy) )
		{
			dlog("AI : Charging, Timer - Can't Reach   "$Self);
			GotoState('Charging','NoCharge');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Charging', 'Moving');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('Charging', 'AdjustFromWall');
			}
			else
				GotoState('Charging','Done');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
		NextState = 'Charging';
		NextLabel = 'Begin';
		Global.ShotAt( TargetedBy );
	}

Begin:
	dlog("AI : Charging, Begin   :"$Self);

	sleep(0.01);
	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	slog("AI : Charging, Begin, About to try cloak   :"$Self);
	if ( bCloaks && !bIsCloaked )
	{
		slog("AI : Charging, Begin - Attempting to Cloak   :"$Self);
		HandleCloakingDevice(TRUE);
	}

	// do a direct test...can I get onto the players heels
	if ( ActorReachable(Enemy) )
	{
		slog("AI : Charging, Begin - Enemy directly reachable   :"$Self);
		sleep(0.01);
		bDirectCharge = TRUE;
		MoveTarget = Enemy;
		Destination = Enemy.Location;
		OrderObject = None;
		Enable('Timer');
		SetTimer(0.1, TRUE);
		Goto('Moving');
	}
	// direct test failed, go to node search
	else
	{
		bDirectCharge = FALSE;
		sleep(0.01);	// give the engine a chance, the next check is expensive
//Experiment, this new method is not really working in many cases, the data seems to be very old at times
// and several catches in the code are going off, indicating this
// the result is the AI running to the same node over and over, or just running to the "wrong" node outright
// this is more of a matter of "feeling" regarding the AI, and it doesn't "feel" right at the moment
//		Goto('StartSearchForNode');
		Goto('TryAlternative');
	}

StartSearchForNode:
	dlog("AI : Charging, StartSearchForNode    :"$Self);

	// find a node to navigate to
	StartSearch(Enemy);
	sleep(0.01);

KeepSearching:
	dlog("AI : Charging, KeepSearching   :"$Self);

	SearchForReachableNodes(Enemy);
	if ( !DoneSearching() )
	{
		sleep(0.01);
		Goto('KeepSearching');
	}
	else
		Goto('DoneSearching');

DoneSearching:
	dlog("AI : Charging, DoneSearching    :"$Self);

	sleep(0.01);
	// did I find a node?  if so, path over to it
	if ( OrderObject == None )
//experiment
//Goto('TryAlternative');
		Goto('NoCharge');
	else
		Goto('FindRoute');

TryAlternative:
	dlog("AI : CHarging, TryAlternative   :"$Self);

	// could not find a node and the enemy was not directly reachable
	// do the dreaded test....
	sleep(0.01);
	OrderObject = Enemy;
	if ( !GetDestination() )
	{	// bad test failed
		sleep(0.01);
//Experiment
//		Goto('NoCharge');
		Goto('StartSearchForNode');
	}
	else
	{
		// dreaded test succeeded...get the OrderObject from the route cache then path to it
		SetMoveTarget();
		sleep(0.01);
		Goto('Moving');
	}
	
FindRoute:
	dlog("AI : Charging, FindRoute   :"$Self);

Pathing:
	dlog("AI : Charging, Pathing   :"$Self);

	sleep(0.01);	// give the engine a chance, the next check is expensive
	if ( !GetDestination() )
	{
		slog("AI : Charging, FindRoute - Could not find a route  :"$Self);
		Goto('NoCharge');
	}
	else
	{
		sleep(0.01);	// give the engine a chance, last check was expensive 
		Destination = MoveTarget.Location;
		Goto('Moving');
	}

Moving:
	dlog("AI : Charging, Moving   :"$Self);

	Enable('Tick');
	Enable('AnimEnd');
	Enable('Bump');
	Enable('EncroachingOn');
	bIsMoving = TRUE;
	if ( Destination == Vect(0,0,0) )
		Goto('Done');

	if ( !DetermineRunType(Enemy, Destination) )
	{
		if ( SpecialPause > 0.0 )
		{
			Disable('AnimEnd');
			Acceleration = vect(0,0,0);
			TweenToFighter(0.1);
			Sleep(SpecialPause);
			Enable('AnimEnd');
			SpecialPause = 0.0;
		}
		x = DetermineTurnDirection3(Enemy);
		if ( x == 1 )
		{
			if ( CanRunAndFire() )
				PlaySideStepFireLeft();
			else
				PlayFastStrafeLeft();
		}
		else  if ( x == 2 )
		{
			if ( CanRunAndFire() )
				PlaySideStepFireRight();
			else
				PlayFastStrafeRight();
		}
		else if ( x == 3 )
		{
			if ( CanRunAndFire() )
				PlayWalkBackAndFire();
			else
				PlayRunningBackwards();
		}
		else
		{
			if ( CanRunAndFire() )
				PlayRunningAndFiring();
			else
				LoopRunning();
		}
		slog("AI : Charging, Moving - Strafe  :"$Self);
		StrafeTo(Destination, Enemy.Location);
	}
	else
	{
		if ( SpecialPause > 0.0 )
		{
			Disable('AnimEnd');
			Acceleration = vect(0,0,0);
			TweenToFighter(0.1);
			Sleep(SpecialPause);
			Enable('AnimEnd');
			SpecialPause = 0.0;
		}

		if ( CanRunAndFire() )
			PlayRunningAndFiring();
		else
			LoopRunning();

		MoveTo(Destination);	// move to the target
	}

	MoveTarget = DupMoveTarget;

	bIsMoving = FALSE;
	Disable('Tick');
	Disable('AnimEnd');
	Disable('Bump');
	Disable('EncroachingOn');
	if ( bDirectCharge || OrderObject == MoveTarget )
		Goto('Done');
	else
		Goto('Pathing');

NoCharge:
	dlog("AI : Charging, NoCharge   "$Self);

	ValidAttacks[ATTACK_Charge] = 0;

	Goto('Done');

Done:
	dlog("AI : Charging, Done  :"$Self);

	Disable('Tick');
	Disable('Timer');
	Disable('AnimEnd');
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( bHasRangedAttack && CanFireAtEnemy( FIRE_Waist, Enemy, DetermineProjectileExtents()) )
	{
		slog("AI : Charging, Done - Can shoot, going to ranged attack   :"$Self);
		GotoState('RangedAttack','Begin');
	}
	else
		GotoState('ContinueAttacking','Done');

StartJump:
	dlog("AI : Charging, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

Jumped:
	dlog("AI : Charging, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	FinishAnim();
	
	Goto('Jumped');

Landed:
	dlog("AI : Charging, Landed   :"$Self);

	TakeFallingDamage();

	SetPhysics(PHYS_Walking);
	PlayLanding();
	Acceleration = Vect(0,0,0);
	FinishAnim();

	GotoState('ContinueAttacking', 'Done');

AdjustFromWall:
	dlog("AI : Charging, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('Done');
}

//*****************************************************************************
//	SideStep
//*****************************************************************************
//	This state is designed to cause the pawn to make a tactical move in combat
//	the pawn will face the player and take a step to the right or left
State SideStep
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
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
	//	SideStep:EncroachingOn
	//-----------------------------------------------------------------------------
	function bool EncroachingOn( Actor Other )
	{
		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			return(TRUE);
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			if ( VSize(Velocity) < 50 )
			{
				Disable('AnimEnd');
				Disable('Tick');
				bIsMoving = FALSE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : Charging, EncroachingOn()  - Going to Wait  :"$Self);
				Disable('EncroachingOn');
				GotoState('SideStep','NoSideStep');
				return(TRUE);
			}
		}
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	SideStep:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
	}

	//-----------------------------------------------------------------------------
	//	SideStep:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other.IsA('Pawn') )
		{
			if ( Other == Enemy )
			{
				NextState = 'ContinueAttacking';
				NextLabel = 'Begin';
				GotoState('MeleeAttack','Begin');
				return;
			}
			AddToActorList2( Other, FALSE );
			return;
		}
		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	SideStep:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : SideStep, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, Instigatedby ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	SideStep:MayFall
	//-----------------------------------------------------------------------------
	// MayFall() called by engine physics if walking and bCanJump, and
	//	is about to go off a ledge.  Pawn has opportunity (by setting
	//	bCanJump to false) to avoid fall
	function MayFall()
	{
		bCanJump = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	SideStep:TestSideStepDirection
	//-----------------------------------------------------------------------------
	// direction = 1 for right, 2 for left
	// returns - 0 for no left or right, 1 for right, 2 for left
	function int TestSideStepDirection(int direction)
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

		slog("AI : TestSideStepDirection()");

		if ( direction == 1 )	// check right
		{
			//	check right
			right = vect(0,0,1) cross vector(self.Rotation);	// assuming up vector is straight up
			HitActor = Trace(HitLocation, HitNormal,location+ right*StepLength, location,, Extents);
			if ( HitActor == None )
			{
				Destination = Location + Right*StepLength;
				if ( PointReachable(Destination) )
					return (1);
			}
		}
		else
		{
			//	check left
			left = vector(self.Rotation) cross vect(0,0,1);
			HitActor = Trace(HitLocation, HitNormal,location+ Left*StepLength, location,, Extents);
			if ( HitActor == None )
			{
				Destination = Location + left*StepLength;
				if ( PointReachable(Destination) )
					return (2);
			}
		}

		return(0);
	}

Begin:
	dlog("AI : SideStep, Begin  :"$Self);

	Acceleration = Vect(0,0,0);	// stop the pawn

	Goto('DetermineSideStepDirection');

DetermineSideStepDirection:
	dlog("AI : SideStep, DetermineSideStepDirection  :"$Self);

	if ( FRand() < 0.5 )	//50-50 chance on direction of sidestep
	{
		// try left
		if ( TestSideStepDirection(2) != 0 )
			Goto('SideStepLeft');
		else
			Goto('TryRight');
	}
	else
	{
		// try right
		if ( TestSideStepDirection(1) != 0 )
			Goto('SideStepRight');
		else
			Goto('TryLeft');
	}
	
TryLeft:
	dlog("AI : SideStep, TryLeft  :"$Self);

	if ( TestSideStepDirection(2) != 0 )
		Goto('SideStepLeft');
	else
		Goto('NoSideStep');

TryRight:
	dlog("AI : SideStep, TryRight  :"$Self);

	if ( TestSideStepDirection(1) != 0 )
		Goto('SideStepRight');
	else
		Goto('NoSideStep');

NoSideStep:
	dlog("AI : SideStep, NoSideStep  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	// just return to a different attack state if we can't sidestep
	ValidMoves[MOVE_SideStep] = 0;
	GotoState(NextState, NextLabel);

SideStepLeft:
	dlog("AI : SideStep, SideStepLeft  :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	PlayStepLeft();
	MoveTo2(Destination);

	Goto('DoneStepping');

SideStepRight:
	dlog("AI : SideStep, SideStepRight  :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	PlayStepRight();
	MoveTo2(Destination);

	Goto('DoneStepping');

DoneStepping:
	dlog("AI : SideStep, DoneStepping -"$self);
	
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	// reset the valid states
	ResetMovement();

	GotoState(NextState, NextLabel);

Falling:
	dlog("AI : SideStep, Falling  :"$Self);

	WaitForLanding();
	Goto('DoneStepping');

}

//*****************************************************************************
//	PursueEnemy
//*****************************************************************************
State PursueEnemy
{
ignores HearNoise,
		Touch,
		EncroachedBy,
		Spawned,
		GainedChild,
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
	//	PursueEnemy:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		slog("AI : PursueEnemy, BeginState()   :"$Self);
		Disable('AnimEnd');
		Disable('Bump');
		Disable('EncroachingOn');

		StartPursuitTime = Level.TimeSeconds;	// when did we start pursuit

		GroundSpeed =	SetGroundSpeed * RunningSpeed;	
		bAtCoverSpot =	FALSE;
		bIsMoving =		FALSE;
		bAvoidLedges =	FALSE;
		bSpecialGoal =	FALSE;
		bCanJump =		TRUE;
		SpecialPause =	0.0;
		SpecialGoal =	None;
		OrderObject =	None;

		ResetAttackAndMovement();
		if ( !ValidEnemy() )
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		slog("AI : PursueEnemy, EndState()   :"$Self);
		GroundSpeed =	SetGroundSpeed;
		bIsMoving =		FALSE;
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
		slog("AI : PursueEnemy, AnimEnd()    :"$Self);
		if ( bIsMoving && (Physics == PHYS_Walking) && (GetAnimGroup(AnimSequence)!='Base' && GetAnimGroup(AnimSequence)!='Waiting') )
		{
			slog("AI : PursueEnemy, AnimEnd - Going to moving   :"$Self);
			GotoState('PursueEnemy','Moving');
		}
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		slog("AI : PursueEnemy, Falling()   :"$Self);
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Disable('Tick');
			Disable('AnimEnd');		
			Enable('Landed');

			bIsMoving = FALSE;
			GotoState('PursueEnemy','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		slog("AI : PursueEnemy, Landed()   :"$Self);
		Disable('AnimEnd');
		Disable('Tick');
		GotoState('PursueEnemy','Landed');
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			ChooseAttackStyle();
			Disable('Bump');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
					
			if ( BumpDirection(Other) )
				return;

			AddToActorList2( Other, FALSE );
			Disable('AnimEnd');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			dlog("AI : PursueEnemy, Bump()  - Going to Wait  :"$Self);
			GotoState('Holding','Begin');
			return;
		}
		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		slog("AI : PursueEnemy, HitWall()     :"$Self);	
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('PursueEnemy', 'Moving');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination))
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');

				bCanJump = TRUE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				GotoState('PursueEnemy', 'AdjustFromWall');
			}
			else
			{
				bCanJump = TRUE;
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				GotoState('PursueEnemy','DetermineAction');
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : PursueEnemy, TakeDamage()   :"$Self);
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local int x;

		slog("AI : PursueEnemy, Tick()   :"$Self);

		// not on the ground, wait till I hit the ground0
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		// no engagement, drop stim level
		ReduceStimulus();

		// can I re-engage the enemy?
		if ( CanTraceEnemy() && bHasRangedAttack )
		{
			// reset the clock, can see the enemy, so pursuit continues
			StartPursuitTime = Level.TimeSeconds;
			slog("AI : PursueEnemy, Tick() - CanTraceEnemy   :"$Self);
			if ( CanFireAtEnemy( FIRE_Waist, Enemy, DetermineProjectileExtents()) )
			{
				slog("AI : PursueEnemy, Tick() - CanFireAtEnemy   :"$Self);
				Disable('Tick');
				Disable('AnimEnd');
				GotoState('PursueEnemy','HaveAShot');
				return;
			}
		}

		// keep pursuing?
		if ( StartPursuitTime + FRand() + PursuitTime < Level.TimeSeconds )
		{
			slog("AI : PursueEnemy, Tick() - PursuitTimer ran out   :"$Self);
			Disable('Tick');
			Disable('AnimEnd');
			GotoState('PursueEnemy','DonePursuing');
			return;
		}

		// keep pursuing?
		if ( ( StimLevel < 0.0 ) && (StartPursuitTime + PursuitTime*0.5 < Level.TimeSeconds) )
		{
			slog("AI : PursueEnemy, Tick() - stim level low and been pursuing a bit, giving up   :"$Self);
			Disable('Tick');
			Disable('AnimEnd');
			GotoState('PursueEnemy','DonePursuing');
			return;
		}
		
		// check for dangers on the ground
		if ( CheckForHazards() )
		{
			slog("AI : PursueEnemy, Tick() - Hazard Found   :"$Self);
			GotoState('AvoidHazard','Begin');
			return;
		}

	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:CanIGetToEnemy
	//-----------------------------------------------------------------------------
	function bool CanIGetToEnemy()
	{
		OrderObject = Enemy;
		if ( GetDestination() )
		{
			slog("AI : PursueEnemy, CanIGetToEnemy() - Route to Enemy("$Enemy$") found   :"$Self);
			if ( SetMoveTarget() )
				return(TRUE);
			else
			{
				slog("AI : PursueEnemy, CanIGetToEnemy() - Route to Enemy found, but unable to find    :"$Self);
				return(FALSE);
			}
		}
		else
		{
			slog("AI : PursueEnemy, CanIGetToEnemy() - No Route directly to Enemy   :"$Self);
			OrderObject = None;
			return(FALSE);
		}
	}
	
Begin:
	dlog("AI : PursueEnemy, Begin   :"$Self);

	sleep(0.01);

	// safety measure
	Disable('AnimEnd');

	// if no valid enemy, nothing to pursue....
	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	// cloak, since we are going into pursuit, if can cloak
	if ( bCloaks && !bIsCloaked )
		HandleCloakingDevice(TRUE);

	// animation- start out in fighter pose
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	TurnToward(Enemy);
	FinishAnim();
	
	Goto('DetermineAction');

DetermineAction:
	dlog("AI : PursueEnemy, DetermineAction  :"$Self);

	bIsMoving = FALSE;

StartSearchForNode:
	dlog("AI : PursueEnemy, StartSearchForNode    :"$Self);

	sleep(0.01);
	StartSearch(Enemy);

KeepSearching:
	dlog("AI : PursueEnemy, KeepSearching   :"$Self);

	SearchForReachableNodes(Enemy);
	if ( !DoneSearching() )
	{
		sleep(0.01);
		Goto('KeepSearching');
	}
	else
		Goto('DoneSearching');

DoneSearching:
	dlog("AI : PursueEnemy, DoneSearching    :"$Self);

	sleep(0.01);
	if ( OrderObject == None )
		Goto('TryAChange');
	else
		Goto('PreMoveCheck');

TryAChange:
	dlog("AI : PursueEnemy, TryAChange   :"$Self);

	if ( bHasRangedAttack )
	{
		sleep(0.01);

		if ( FindReachableNodeNearMeThatCanSeeActor(Enemy) )
		{
			slog("AI : PursueEnemy, DetermineAction - Found a node near me that can see the enemy ("$OrderObject$")    :"$Self);
			Goto('PreMoveCheck');
		}
	}

	sleep(0.01);
	
	// last chance, do a computationally brutal check here, this is the pawns last oppurtunity to find a node near the player
	// all similiar checks( better performance ones ) have failed
	if ( CanIGetToEnemy() )
	{
		slog("AI : PursueEnemy, DetermineAction - Route to Enemy Found, going to moving  :"$Self);
		Goto('PreMoveCheck');
	}

	// didn't take action
	Goto('Wait');

PreMoveCheck:
	dlog("AI : PursueEnemy, PreMoveCheck   :"$Self);

	sleep(0.01);	// give engine a chance, previous check was expensive

	// is there something in my way?  preventing me from moving...
	if ( ClearAhead() )
	{
		sleep(0.01);
		Goto('PlotCourse');
	}
	else
		Goto('BlockedPath');

PlotCourse:
	dlog("AI : PursueEnemy, PlotCourse   :"$Self);

	bCanJump = FALSE;
	if ( ActorReachable(OrderObject) )
	{
		slog("AI : PursueEnemy, PlotCourse - "$OrderObject$" is DirectlyReachable   :"$Self);
		bCanJump = TRUE;
		MoveTarget = OrderObject;
		DupMoveTarget = OrderObject;
		Destination = OrderObject.Location;
		dupMoveTarget = MoveTarget;
		sleep(0.01);
		Goto('Moving');
	}
	else 
	{
		sleep(0.01);
		bCanJump = TRUE;
		if ( GetDestination() )
		{
			slog("AI : PursueEnemy, PlotCourse - Pathing to "$OrderObject$"    :"$Self);
			Destination = MoveTarget.Location;
			Goto('Moving');
		}
		else
		{
			slog("AI : PursueEnemy, PlotCourse - Could not find a way to get to "$OrderObject$"   :"$Self);
			Goto('Wait');
		}
	}

SpecialNavigate:
	dlog("AI : PursueEnemy, SpecialNavigate   :"$Self);

	if (SpecialPause > 0.0)
	{
		Acceleration = vect(0,0,0);
		Disable('AnimEnd');
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
		Enable('AnimEnd');
	}
	Goto('Moving');

Moving:
	dlog("AI : PursueEnemy, Moving   :"$Self);

	Enable('Bump');
	Enable('AnimEnd');
	Enable('EncroachingOn');

	MoveTarget = DupMoveTarget;
	Destination = MoveTarget.Location;

	// handle doors/lifts
	if ( SpecialPause > 0.0 )
	{
		Disable('AnimEnd');
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		Enable('AnimEnd');
		SpecialPause = 0.0;
	}

	bIsMoving = TRUE;

	if ( !DetermineRunType(Enemy, Destination) )
	{
		x = DetermineTurnDirection3(Enemy);
		if ( x == 1 )
			PlayFastStrafeLeft();
		else  if ( x == 2 )
			PlayFastStrafeRight();
		else if ( x == 3 )
			PlayRunningBackwards();
		else
			LoopRunning();
		StrafeTo(Destination, Enemy.Location);
	}
	else
	{
		LoopRunning();
		MoveToward(MoveTarget);	// move to the target
	}

	MoveTarget = DupMoveTarget;

	Disable('Bump');
	Disable('AnimEnd');
	Disable('EncroachingOn');
	bIsMoving = FALSE;
	Goto('GotToPoint');

GotToPoint:
	dlog("AI : PursueEnemy, GotToPoint   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( MoveTarget == OrderObject )
	{
		slog("AI : PursueEnemy, GotToPoint - OrderObject = MoveTarget   :"$Self);
		Goto('FinishedRoute');
	}
	else
		Goto('PlotCourse');

HaveAShot:
	dlog("AI : PursueEnemy, HaveAShot   :"$Self);

	bIsMoving = FALSE;
	Disable('Tick');
	Disable('AnimEnd');

	sleep(0.01);
	TweenToFighter(0.1);
	FinishAnim();
	GotoState('RangedAttack','AttackMidLevel');


	if( ActorReachable(Enemy) )
	{
		slog("AI : PursueEnemy, HaveAShot, Enemy is Reachable - Going to attack  :"$Self);
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		ChooseAttackStyle();
	}
	else
	{
		if ( NextState != 'Attack' )
		{
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			GotoState('RangedAttack','Begin');
		}
		else
			GotoState('Attack','Begin');
	}

FinishedRoute:
	dlog("AI : PursueEnemy, FinishedRoute  :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( (StartPursuitTime + PursuitTime + FRand() > Level.TimeSeconds) )
	{
		slog("AI : PursueEnemy, FinishedRoute - Still more time to pursue, getting a new course  :"$Self);
		Disable('AnimEnd');
		Disable('Tick');
		
		sleep(0.01);	// do I have a shot?
		if ( CanFireAtEnemy( FIRE_Waist, Enemy, DetermineProjectileExtents()) )
			Goto('HaveAShot');
		else
			Goto('Begin');
	}
	else
	{
DonePursuing:
	dlog("AI : PursueEnemy, DonePursuing:"$Self);

		Disable('Tick');
		Disable('AnimEnd');
		
		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);
		PlayIdleAgro();
		FinishAnim();

		GotoState('AgroSearch','Begin');
	}

Wait:
	dlog("AI : PursueEnemy, Wait   :"$Self);

	Disable('Bump');
	Disable('AnimEnd');

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	if ( FRand() < 0.5 )
	{
		Goto('DetermineAction');
	}
	TurnToward(Enemy);
	PlayIdleAgro();
	FinishAnim();

	Goto('FinishedRoute');

BlockedPath:
	dlog("AI : PursueEnemy, BlockedPath  :"$Self);

	sleep(0.01);
	Goto('Wait');

StartJump:
	dlog("AI : PursueEnemy, StartJump   :"$Self);

	Disable('AnimEnd');
	Disable('Tick');

	if ( DetermineJumpType() )
	{
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : PursueEnemy, Jumped   :"$Self);
	
	Disable('AnimEnd');
	Disable('Tick');

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Jumped');

Landed:
	dlog("AI : PursueEnemy, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Enable('Tick');

	Goto('Begin');

AdjustFromWall:
	dlog("AI : PursueEnemy, AdjustFromWall  "$Self);
	
	Disable('AnimEnd');

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('Begin');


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
		bCanJump = TRUE;
		Disable('AnimEnd');
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		SpecialPause = 0.0;
		SpecialGoal = None;
		bIsMoving = FALSE;
		bAvoidLedges = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bIsMoving = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('WaitOnForceField','Begin');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('RunAway', 'Moving');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	RunAway:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	RunAway:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('RunAway','StartJump');
		}
		else
			Disable('Landed');
	}

	//-----------------------------------------------------------------------------
	//	RunAway:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('RunAway','Landed');
	}

	//-----------------------------------------------------------------------------
	// RunAway:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			slog("AI : RunAway, Bump()  - Bumped into my enemy while trying to runaway - Kamikazi  :"$Self);
			GotoState('ContinueAttacking','Done');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
//			Disable('AnimEnd');
//			Acceleration = Vect(0,0,0);
//			TweenToFighter(0.1);
//			GotoState('RunAway','Done');
//			return;
		}
		Global.Bump( Other );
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

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
			GotoState( NextState, NextLabel );
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	RunAway:LoopRunning
	//-----------------------------------------------------------------------------
	function LoopRunning()
	{
		LoopAnim('RunF', 1.0, 0.05, );
	}


Begin:
	dlog("AI : RunAway, Begin  "$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if ( FindSpecificRunAwayPoint() )
		Goto('GetToRunAwayPoint');
	else if ( FindClosestRunAwayPoint() )
		Goto('GetToRunAwayPoint');	
	else
		Goto('Done');

GetToRunAwayPoint:
	dlog("AI : RunAway, GetToRunAwayPoint  "$Self);

	bCanJump = FALSE;
	if ( ActorReachable(OrderObject) )
	{
		slog("AI : GetToRunAwayPoint, ActorReachable  :"$Self);
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		bCanJump = TRUE;
		Goto('Moving');
	}
	else if ( GetDestination() )
	{
		bCanJump = TRUE;
		Goto('Moving');
	}
	else
	{
		slog("AI : RunAway, GetToRunAwayPoint - Could Not Find A Path -"$Self);
		bCanJump = TRUE;
		Goto('Done');
	}

Moving:
	dlog("AI : RunAway, Moving  "$Self);
	
	bIsMoving = TRUE;

	if (SpecialPause > 0.0)
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	Destination = MoveTarget.Location;
	LoopRunning();	
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject || (VSize(OrderObject.Location - Self.Location) < CollisionRadius) )
		Goto('Done');
	else
		Goto('GetToRunAwayPoint');

Done:
	dlog("AI : RunAway. Done  "$Self);

	if ( !bInformed )
		AlertMyFriends();

	// reset
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	TurnTo(Location + Vector(OrderObject.Rotation) * 200);
//	TurnTo(Location + (CTV_RunAwayPoint(OrderObject)).Rotation);
	FinishInterpolation();

	bIsMoving = FALSE;
	ClearOutActorList();
	RemoveFromEnemyList(Enemy);
	bIsAttacking = FALSE;			// the pawn is not attacking if it is here
	bIsUnderOrders = FALSE;			// the pawn is no longer under the leaders orders if it is returning to it's normal duties
	Enemy = None;					// there is no longer an enemy
	StimLevel = 0;					// reset the stim level

	GotoState('Waiting','Begin');

StartJump:
	dlog("AI : RunAway, StartJump   :"$Self);

	if ( DetermineJumpType() )
	{
//		Velocity*=1.7;
		if ( VSize( Velocity ) < (minJumpVelocityMod*SetGroundSpeed) )
			Velocity = Vector(Rotation)*(minJumpVelocityMod*SetGroundSpeed);
		Velocity.Z += JumpZ;

		PlayLeap();
		FinishAnim();		
	}
	else
	{
		PlayJumpDown();
		FinishAnim();
	}

	Goto('Jumped');

Jumped:
	dlog("AI : RunAway, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI : RunAway, Landed   :"$Self);

	TakeFallingDamage();

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Enable('AnimEnd');

	Goto('GetToRunAwayPoint');

}



//
//-------		GENERAL MOVEMENT STATES		 -------		
//





//*****************************************************************************
//	IFalling
//*****************************************************************************
//	This state is used when the character starts out falling
state IFalling
{
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		//plog( "AI : IFalling, I (" $self $") Took Damage ");
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	WaitForLanding();
	SetPhysics(PHYS_Walking);
	GotoState(NextState, NextLabel);
}


State Jumping
{
	//choose a jump velocity
	function adjustJump()
	{
		local float velZ;
		local vector FullVel;

		velZ = Velocity.Z;
		FullVel = Normal(Velocity) * GroundSpeed;

		If (Location.Z > Destination.Z + CollisionHeight + 2 * MaxStepHeight)
		{
			Velocity = FullVel;
			Velocity.Z = velZ;
			Velocity = EAdjustJump();
			Velocity.Z = 0;
			if ( VSize(Velocity) < 0.9 * GroundSpeed )
			{
				Velocity.Z = velZ;
				return;
			}
		}

		Velocity = FullVel;
		Velocity.Z = JumpZ + velZ;
		Velocity = EAdjustJump();
	}

Begin:
	LastState = 'Jumping';

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.2);
	FinishAnim();

StartJump:
//	PlayJumping();
	sleep(0.1);
	AdjustJump();

}



//*****************************************************************************
//	InAir
//*****************************************************************************
state InAir
{
ignores Bump, Hitwall, WarnTarget;

	//choose a jump velocity
	function adjustJump()
	{
		local float velZ;
		local vector FullVel;

		velZ = Velocity.Z;
		FullVel = Normal(Velocity) * GroundSpeed;

		If (Location.Z > Destination.Z + CollisionHeight + 2 * MaxStepHeight)
		{
			Velocity = FullVel;
			Velocity.Z = velZ;
			Velocity = EAdjustJump();
			Velocity.Z = 0;
			if ( VSize(Velocity) < 0.9 * GroundSpeed )
			{
				Velocity.Z = velZ;
				return;
			}
		}

		Velocity = FullVel;
		Velocity.Z = JumpZ + velZ;
		Velocity = EAdjustJump();
	}

	function Landed(vector HitNormal)
	{
		local float landVol, minJumpZ;

		//plog("AI : InAir, Landed(),   :"$self);

		minJumpZ = FMax(JumpZ, 150.0);
		bJustLanded = true;
		if ( (Velocity.Z < -0.8 * minJumpZ) || bUpAndOut)
		{
			MakeNoise(-0.5 * Velocity.Z/minJumpZ);
			PlayLanded(Velocity.Z);
			if ( Velocity.Z < FMin(-600, -3.5 * JumpZ) )
				TakeDamage(-0.04 * (Velocity.Z + FMax(400, 3.5 * JumpZ)), Self, Location, vect(0,0,0), 'fell');
			landVol = Velocity.Z/JumpZ;
			landVol = 0.005 * Mass * FMin(5, landVol * landVol);
			if ( !FootRegion.Zone.bWaterZone )
				PlaySound(Land, SLOT_Interact, FMin(20, landVol));


			//plog("AI : InAir, Landed,  GoingTo InAir:Landed   :"$self);
	
			GotoState('InAir', 'Landed');
		}
		else if ( Velocity.Z < -0.8 * JumpZ )
		{
			PlayLanded(Velocity.Z);
			//plog("AI : InAir, Landed,  GoingTo InAir:FastLanded   :"$self);
			GotoState('InAir', 'FastLanded');
		}
		else
		{
			//plog("AI : InAir, Landed,  GoingTo InAir:Done   :"$self);
			GotoState('InAir', 'Done');
		}
	}
	
LongFall:
//plog("AI : InAir, LongFall,   :"$self);
	if ( bCanFly )
	{
		SetPhysics(PHYS_Flying);
		Goto('Done');
	}
	Sleep(0.7);
	TweenToFalling();
	if ( Velocity.Z > -150 ) //stuck
	{
		SetPhysics(PHYS_Falling);
		if ( Enemy != None )
			Velocity = groundspeed * normal(Enemy.Location - Location);
		else
			Velocity = groundspeed * VRand();

		Velocity.Z = FMax(JumpZ, 250);
	}
	Goto('LongFall');	

FastLanded:
//plog("AI : InAir, Fastlanded,   :"$self);
	FinishAnim();
	Goto('Done');

Landed:
//plog("AI : InAir, landed,   :"$self);
	if ( !bIsPlayer ) //bots act like players
		Acceleration = vect(0,0,0);
//	FinishAnim();
	if ( !bIsPlayer && (skill < 3) )
		Sleep(0.08);
	if ( FallState != '' )
	{
		//plog("AI : InAir, Landed...GoingTo -FallState="$FallState$"  -FallLabel="$FallLabel);
		GotoState(FallState, FallLabel);
	}
	else
	{
		//plog("AI : InAir, Landed, GoingTo - ChooseNextState()");
		ChooseNextState();
	}

Done:
//plog("AI : InAir, Done,   :"$self);
	bUpAndOut = false;
	if ( FallState != '' )
	{
		//plog("AI : InAir, Done...GoingTo -FallState="$FallState$"  -FallLabel="$FallLabel);
		GotoState(FallState, FallLabel);
	}
	else
	{
		//plog("AI : InAir, Done, GoingTo - ChooseNextState()");
		ChooseNextState();
	}

Begin:
//plog("AI : InAir, Begin,   :"$self);
	if ( !bJumpOffPawn )
		AdjustJump();
	else
	{
		bJumpOffPawn = false;

PlayFall:
//plog("AI : InAir, PlayFall,   :"$self);
		TweenToFalling();
		FinishAnim();
		PlayInAir();
	}
	
	if (Physics != PHYS_Falling)
		Goto('Done');

	Sleep(2.0);
	Goto('LongFall');
}

//-------------------------------
function ApplyFacialExpression()
//-------------------------------
{
	local float	Rand;
	local name	MyAnimGroup;

	MyAnimGroup = GetAnimGroup(AnimSequence);
	Rand = FRand();

	if ( Health <= 0 ) //|| IsInState('PlayDead') )
	{
		FacialExpression = FEX_Dead;
	}
	else if ( IsInState('TakeHit') || MyAnimGroup == 'TakeHit' )
	{
		FacialExpression = FEX_Surprise;
		FacialTimer = Level.TimeSeconds + 0.5 + Rand;
	}
	else if ( FacialTimer < Level.TimeSeconds )
	{
		// Melee attacking
		if ( IsInState('MeleeAttack') && FRand() < 0.1 )
		{
			FacialExpression = FEX_HateScream;
			FacialTimer = Level.TimeSeconds + 1.0 + Rand;
		}
		// Waiting & Walking
		else if ( (MyAnimGroup == 'Waiting' || MyAnimGroup == 'Walking') && FRand() < 0.2 )
		{
			if ( Rand < 0.4 )
			{
				FacialExpression = FEX_Determined; //Yawn;
				FacialTimer = Level.TimeSeconds + 3.0 + FRand();
			}
			else
			{
				FacialExpression = FEX_Happy;
				FacialTimer = Level.TimeSeconds + 2.0 + FRand();
			}
		}
		// Working
		else if ( !bIsAttacking && MyAnimGroup != 'Waiting' && FRand() < 0.2 )
		{
			if ( Rand < 0.5 )
			{
				FacialExpression = FEX_Determined;
				FacialTimer = Level.TimeSeconds + 2.0 + FRand();
			}
			else
			{
				FacialExpression = FEX_Wince;
				FacialTimer = Level.TimeSeconds + 2.0 + FRand();
			}
		}
		// Attacking
		else if ( bIsAttacking && Enemy != None && FRand() < 0.4 )
		{
			if ( Rand < 0.2 )
			{
				FacialExpression = FEX_HateScream;
				FacialTimer = Level.TimeSeconds + 2.0 + FRand();
			}
			else if ( Rand < 0.4 )
			{
				FacialExpression = FEX_Determined;
				FacialTimer = Level.TimeSeconds + 2.0 + FRand();
			}
			else
			{
				FacialExpression = FEX_Angry;
				FacialTimer = Level.TimeSeconds + 2.0 + FRand();
			}
		}
		// Hurting
		else if ( Health < (Default.Health * 0.4) && FRand() < 0.2 )
		{
			if ( Rand < 0.5 )
			{
				FacialExpression = FEX_Ouch;
				FacialTimer = Level.TimeSeconds + 1.0 + FRand();
			}
			else
			{
				FacialExpression = FEX_Surprise;
				FacialTimer = Level.TimeSeconds + 1.0 + FRand();
			}
		}
		else
		{
			FacialExpression = FEX_Normal;
			FacialTimer = Level.TimeSeconds + 0.5;
		}

//		log("FX: " $FacialExpression );
	}

	Super.ApplyFacialExpression();
}

//
//	Constructor, Default Values
//

