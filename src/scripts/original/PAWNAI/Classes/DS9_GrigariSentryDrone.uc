
//*****************************************************************************
//*****************************************************************************
//
//	DS9_GrigariSentryDrone.uc
//
//*****************************************************************************
//*****************************************************************************
class DS9_GrigariSentryDrone expands DS9_PawnAI;


//*****************************************************************************
//*****************************************************************************
//								Resources
//*****************************************************************************
//*****************************************************************************
// model data
#exec MESH C3DIMPORT	MESH=GrigSentryDrone		C3DFILE=MODELS\DS9_GrigariSentryDrone.c3d

// Mandatory projectile Launch
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack01		TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack02		TIME=0.05	FUNCTION=FireWeapon

// attack chance 1
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack01		TIME=0.10	FUNCTION=FireWeaponSecondChance
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack02		TIME=0.10	FUNCTION=FireWeaponSecondChance

// attack chance 2
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack01		TIME=0.15	FUNCTION=FireWeaponThirdChance
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack02		TIME=0.15	FUNCTION=FireWeaponThirdChance

// attack chance 3
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack01		TIME=0.20	FUNCTION=FireWeaponFourthChance
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack02		TIME=0.20	FUNCTION=FireWeaponFourthChance

// attack chance 4
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack01		TIME=0.25	FUNCTION=FireWeaponLastChance
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneAttack02		TIME=0.25	FUNCTION=FireWeaponLastChance

#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneScavange01		TIME=0.05	FUNCTION=ScanDebris
#exec MESH NOTIFY MESH=GrigSentryDrone SEQ=GrigariSentryDroneScavange02		TIME=0.05	FUNCTION=ScanDebris

// attachment point pre-computes
#exec MESH PREATTACH MESH=GrigSentryDrone NAME=FireGunTipLoc	ATTACHPT=GunTip SEQ=GrigariSentryDroneAttack01	TIME=0.05

// Audio Resources
//#exec OBJ LOAD FILE=D:\DS9\Sounds\Grigari.uax	PACKAGE=PawnAI.Grigari
#exec AUDIO IMPORT NAME=BrthSound		FILE=sounds\grig_sentry_drn.wav


var		GRI_LaserEye					LaserEye;
var		actor							ScanObject;
var		float							HoldStartTime;
var		float							HoldTime;
var		bool							bSpark;
var		float							LastStaticSparkTime;
var		float							StaticSparkTimeInterval;
var		DS9_GrigariSentryDrone_SparkFX	Sparks;
var		float							LastSparkTime;
var		float							SparkTime;
var		float							SparkTimeInterval;
var		float							PlayerInSparkAreaStartTime;

var		bool							bAltProjStart;
var		bool							bFiredFirstProjectile;
var		bool							bFiredSecondProjectile;

var		Sound							Breath;
//var		Sound							TalkSounds[6];
//var		Sound							AlertSounds[2];
//var		Sound							AttackSounds[3];
//var		Sound							DeathSounds;
//var		Sound							HurtSounds[2];
//var		Sound							PainSounds[4];

function Killed( Actor Killer, Pawn Other, Name DamageType )
{
	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	if ( Self.Health <= 0 )
		return;

	if ( (Other != None) && Other.IsA('PlayerPawn') && (!Self.IsInState('Dying') && !Self.IsInState('Dead')) )
		ChooseNextState();
}

/* GARY - Do not uncomment this, I need to control these calls
//-------------------------------
function ApplyFacialExpression()
//-------------------------------
{
	// no facial anims - mdm
}

//--------------------------
event UpdateHeadAnimation()
//--------------------------
{
	// no head animations - mdm
}
*/

//=============================================================================
//		ShutDown/Explostion/Spark Functions
//=============================================================================
function CreateStaticSparks()
{
	if ( !bSpark || Sparks != None )
	{
		slog("AI-GM : Dying, CreateStaticSparks() - Spark Time Expired    :"$Self);
		return;
	}

	if ( LastStaticSparkTime + StaticSparkTimeInterval < Level.TimeSeconds )
	{
		LastStaticSparkTime = Level.TimeSeconds;
		Sparks = Spawn( class'DS9_GrigariSentryDrone_SparkFX', Self);
		if ( Sparks == None )
			elog("AI-GSD : Dying, CreateStaticSparks() - Unable to create static sparks   :"$Self);
	}
}

function DestroyStaticSparks()
{
	if ( Sparks != None )
		Sparks.Destroy();
}


//=============================================================================
//		Sound Functions
//=============================================================================
function AdjustDronePitch()
{
	local int proposedPitch;

	slog("TEST - SoundPitch = "$SoundPitch);

	slog("VSize(Velocity)="$VSize(Velocity)$"   GroundSpeed="$GroundSpeed);
	proposedPitch = 128 * VSize(Velocity)/GroundSpeed;

	slog("TEST - ProposedSoundPitch = "$ProposedPitch);
	if ( proposedPitch < 128 )
		proposedPitch = 128;

	if ( proposedPitch > 150 )
		proposedPitch = 150;

	Self.SoundPitch = proposedPitch;
	slog("TEST - Resulted SoundPitch = "$SoundPitch);
}

//=============================================================================
//		Animation Functions
//=============================================================================
function TweenToFighter( float TweenRate )
{
	PlayAnim('GrigariSentryDroneBase', 1.0, TweenRate);
}
function PlayPatrolStop()
{
	PlayAnim('GrigariSentryDroneFwdStop', 1.0, 0.1);
}
function TweenToPatrolStop(float TweenTime)
{
	PlayAnim('GrigariSentryDroneFwdStop', 1.0, TweenTime);
}
function PlayBasePose()
{
	PlayAnim('GrigariSentryDroneBase', 1.0, 0.1);
}
function PlayAlertedAnim()
{
//	PlaySound( TalkSounds[Rand(5)], SLOT_None, 1.0, false, 1000.0);
	
	PlayAnim('GrigariSentryDroneAlertedFwd', 2.0, 0.1);
}
function PlayWaiting()
{
	PlayIdleAnim();
}
function PlayIdleAnim()
{
	local float choice;

//	if ( Frand() < 0.6 )
//		PlaySound( TalkSounds[Rand(6)], SLOT_None, 1.0, false, 1000.0);

	choice = FRand();
	if ( choice < 0.50 )
		PlayIdle1();
	else if ( choice < 0.60 )
		PlayIdle2();
	else if ( choice < 0.70 )
		PlayIdle3();
	else if ( choice < 0.80 )
		PlayIdle4();
	else
		PlayIdle5();
}
function PlayIdle1()
{
	PlayAnim('GrigariSentryDroneIdle', 2.0, 0.1);
}
function PlayIdle2()
{
	PlayAnim('GrigariSentryDroneIdleDown', 2.0, 0.1);
}
function PlayIdle3()
{
	PlayAnim('GrigariSentryDroneIdleL', 2.0, 0.1);
}
function PlayIdle4()
{
	PlayAnim('GrigariSentryDroneIdleR', 2.0, 0.1);
}
function PlayIdle5()
{
	PlayAnim('GrigariSentryDroneIdleUp', 2.0, 0.1);
}
function PlayWaitingAgro()
{
	PlayIdleAgro();
}
function PlayIdleAgro()
{
//	if ( Frand() < 0.5 )
//		PlaySound( TalkSounds[Rand(6)], SLOT_None, 1.0, false, 1000.0);

	if ( FRand() < 0.3 )
		PlayAnim('GrigariSentryDroneIdleMenacing', 2.0, 0.1);
	else
		PlayAnim('GrigariSentryDroneIdle', 2.0, 0.1);
}

function PlayTurnRight()
{
	PlayAnim('GrigariSentryDroneTR', 2.0, 0.1);
}
function PlayTurnLeft()
{
	PlayAnim('GrigariSentryDroneTL', 2.0, 0.1);
}

function PlayRunning()
{
	LoopRunning();
}
function LoopRunning()
{
	LoopAnim('GrigariSentryDroneFwdIdle', 1.0, 0.1 );
}
function PlayWalking()
{
	PlayRunning();
}
function PlayFastStrafeLeft()
{
	LoopAnim('GrigariSentryDroneTL', 2.0, 0.1 );
}
function PlayFastStrafeRight()
{
	LoopAnim('GrigariSentryDroneTR', 2.0, 0.1 );
}
function PlayRunningBackwards()
{
	PlayRunning();
}
function PlayStepRight()
{
	PlayFastStrafeRight();
}
function PlayStepLeft()
{
	PlayFastStrafeLeft();
}
function LoopAgroWalk()
{
	PlayRunning();
}
function PlayWalkingBackwards()
{
	PlayRunning();
}
function PlayRollLeft()
{
	PlayFastStrafeLeft();
}
function PlayRollRight()
{
	PlayFastStrafeRight();
}
function PlayJumpForward()
{
	PlayRunning();
}
function PlayJumpDown()
{
	PlayRunning();
}
function PlayInAir()
{
	PlayRunning();
}
function PlayLanding()
{
	PlayRunning();
}
function PlayLeap()
{
	PlayRunning();
}

function PlayRangedAttack()
{
//	if ( FRand() < 0.4 )
//		PlaySound( TalkSounds[Rand(3)], SLOT_None, 1.0, false, 1000.0);

	if ( FRand() < 0.5 )
		bAltProjStart = FALSE;
	else
		bAltProjStart = TRUE;
	bFiredFirstProjectile = FALSE;
	bFiredSecondProjectile = FALSE;
	PlayAnim('GrigariSentryDroneAttack02', 1.0, 0.2);
}
function PlayRunningAndFiring()
{
	PlayRangedAttack();
}
function PlaySideStepFireRight()
{
	PlayRangedAttack();
}
function PlaySideStepFireLeft()
{
	PlayRangedAttack();
}
function PlayWalkBackAndFire()
{
	PlayRangedAttack();
}
function PlayMeleeAttack(optional int AttackType)
{
	PlayRangedAttack();
}


function PlayBigHitBackUp()
{
}
function PlayBigHitLeftUp()
{
}
function PlayBigHitRightUp()
{
}
function PlayBigHitForwardUp()
{
}

function PlayBlownLeft()
{
	PlayAnim('GrigariSentryDroneHitF', 2.0, 0.1);
}
function PlayBlownRight()
{
	PlayAnim('GrigariSentryDroneHitF', 2.0, 0.1);
}
function PlayBlownForward()
{
	PlayAnim('GrigariSentryDroneHitF', 2.0, 0.1);
}
function PlayBlownBack()
{
	PlayAnim('GrigariSentryDroneHitB', 2.0, 0.1);
}
function PlayGutHit(float tweentime)
{
	PlayBlownLeft();
}
function PlayFrontHit()
{
	PlayBlownLeft();
}
function PlayBackHit()
{
	PlayBlownBack();
}
function PlayHitLeft()
{
	PlayBlownLeft();
}
function PlayHitRight()
{
	PlayBlownLeft();
}
function PlayHeadHitFront()
{
	PlayBlownLeft();
}
function PlayHeadHitBack()
{
	PlayBlownLeft();
}
function PlayHeadHitLeft()
{
	PlayBlownLeft();
}
function PlayHeadHitRight()
{
	PlayBlownLeft();
}


function PlayBigDeath(name DamageType)
{
	PlayAnim('GrigariSentryDroneDeathTwich', 1.0, 0.1);
}
function PlayHeadDeath(name DamageType)
{
	PlayBigDeath( DamageType );
}
function PlayLeftDeath(name DamageType)
{
	PlayBigDeath( DamageType );
}
function PlayRightDeath(name DamageType)
{
	PlayBigDeath( DamageType );
}
function PlayGutDeath(name DamageType)
{
	PlayBigDeath( DamageType );
}
function PlayDeath()
{
	LoopAnim('GrigariSentryDroneDeathTwich', 1.0, 0.1);
}


function PlayElectrocutedFront()
{
	PlayAnim('GrigariSentryDroneHitF', 2.0, 0.1);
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
	PlayAnim('GrigariSentryDroneHitF', 2.0, 0.1);
}



//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
    AmbientSound=Breath;

	Extents.X = 5;
	Extents.Z = 5;
	Extents.Y = 5;

	AltExtents.x = 5;
	AltExtents.y = 5;
	AltExtents.z = 5;

	Super.PostBeginPlay();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		TakeFallingDamage
//	Purpose:		Calculates Falling Damage for pawns
//	Parameters:		none
//	Return Val:		none		
//	Date:			8/17/00
//	Version:		1.0
//	Note:			Flying mob, shouldn't take falling damage
////////////////////////////////////////////////////////////////////////////////////
function TakeFallingDamage()
{
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeDamage
//	Purpose:		Determines if this damage type can damage this pawn type
//	Parameters:		Name - DamageType,   the type of damage potentially taken
//	Return Val:		Bool,  if this pawn can be damaged by this type of damage
//	Date:			7/28/00
//	Version:		1.0
//	Note:			Stubbed out for SentryDrone
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeDamage( name DamageType, Actor InstigatedBy )
{
	if ( DamageType == 'Pummelled' )
		return(FALSE);
	else
		return(TRUE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeMomentumChange
//	Purpose:		Determines if this damage type can cause a momentum change
//	Parameters:		Name - DamageType,   the type of damage potentially taken
//	Return Val:		Bool,  if this pawn's momentum can be affected by this damage type
//	Date:			7/28/00
//	Version:		1.0
//	Note:			Stubbed out for sentry drone
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeMomentumChange( name DamageType )
{
	return(TRUE);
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

//=============================================================================
//	BumpDirection
//=============================================================================
// returns TRUE if bumped into, FALSE if other bumped into
function bool BumpDirection( Actor Other )
{
	local vector CheckPoint;

	CheckPoint = Self.Location + Vector( Self.Rotation * 92 );
	if ( VSize(CheckPoint - Self.Location) < VSize(CheckPoint - Other.Location) )
		return(TRUE);
	else
		return(FALSE);
}

//=============================================================================
//	Died
//=============================================================================
function Died(Actor Killer, name damageType, vector HitLocation)
{
	local pawn OtherPawn;
	local actor A;

	if ( bDeleteMe )
		return; //already destroyed

	bProjTarget = FALSE;
	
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
		slog("AI - OO : Died  - sending events  -"$Event$"-   :"$Self);
		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Self, Pawn(Killer) );
	}

	DiscardInventory(self);
	Velocity.Z *= 1.3;

	if ( RemoteRole == ROLE_AutonomousProxy )
		ClientDying(DamageType, HitLocation);

//	PlaySound(DeathSounds, Slot_None, 1.0,,1000 );

	GotoState('Dying','Begin');
}

//=============================================================================
//		Laser Eye Functions
//=============================================================================
function LaserEyeBeam()
{
	local vector	Loc;
	local Rotator	Rot;

	C3DGetAttachPtCoords( 'EyePoint', Loc, Rot );

	if ( LaserEye == None )
	{
		LaserEye = Spawn(class'GRI_LaserEye', Self, '', Loc, Rot);
	}
}
function DestroyLaserEye()
{

	if ( LaserEye == None )
		return;

	LaserEye.KillEverythingNicely();
	LaserEye.Destroy();
	LaserEye = None;
}

function CalcEyeBeamDirection()
{
}


//=============================================================================
//	ScanDebris
//=============================================================================
function ScanDebris()
{
    local Vector	WeaponAxesY, WeaponAxesZ;
	local Vector	Loc;
	local Rotator	Rot;

	if ( LaserEye == None )
		LaserEyeBeam();

	if ( LaserEye == None )
		return;

	C3DGetAttachPtCoords( 'GunTip', Loc, Rot );
	
	Rot = Rotator(Normal(ScanObject.Location - Loc));

	LaserEye.WeaponTipLocation = Loc;
	LaserEye.WeaponTipRotation = Rot;	
}

//=============================================================================
//	AdjustHitLocation
//=============================================================================
function bool AdjustHitLocation(out vector HitLocation, vector TraceDir, optional out vector TrueLocation, optional out float TrueCollisionHeight )
{
	local float adjZ, maxZ;

	// Set up true location and height for auto-targeting
	TrueLocation = Location;
	TrueLocation.Z += (CollisionHeight * 0.5);
	TrueCollisionHeight = CollisionHeight * 0.5;

	if ( Self.IsInState('Frozen') )
		return(FALSE);

	// tracedir is the velocity, being passed in
	TraceDir = Normal(TraceDir);

	// gets the point on the collision cylinder where the hit took place
	HitLocation = HitLocation + 0.5 * CollisionRadius * TraceDir;
	
	//plog("HitLocation.Z ="$HitLocation.Z$"   Location.Z ="$Location.Z);

	maxZ = Self.Location.Z;				// just check if it is above the halfway point

	if ( Self.IsInState('Dying') )
	{
		TrueLocation.Z -= CollisionHeight;
		if ( HitLocation.Z > maxZ )
			return(FALSE);
		else
			return(TRUE);
	}
	else if ( HitLocation.Z < maxZ ) //-10 ) GARY - Alterered this
	{
		//plog("AdjustHitLocation - returning FALSE - HitLocation-Location > CollisionRadius");
		return false;
	}
	
//	//plog("AdjustHitLocation - Returning TRUE");
	return true;
}

//*****************************************************************************
//
//	Non-Agro States
//
//*****************************************************************************


//*****************************************************************************
//	PatrolRoute
//*****************************************************************************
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
	//	PatrolRoute:SetScanObject
	//-----------------------------------------------------------------------------
	function bool SetScanObject()
	{
		local DS9_ScavengerProp prop;

		foreach RadiusActors( class'DS9_ScavengerProp', Prop, 128 )
		{
			ScanObject = Prop;
			return(TRUE);			
		}

		return(FALSE);
	}

Pausing:
	dlog("AI : PatrolRoute, Pausing   :"$Self);

	sleep(0.01); // gotta give the engine a chance
	// if the level designers want an animation to be played while the pawn
	// is pausing on it's patrol route
	if ( (PatrolPoint(OrderObject).PatrolAnim != '') && (PatrolPoint(OrderObject).numAnims > 0) )
	{
		if (( PatrolPoint(OrderObject).PatrolAnim == 'GrigariSentryDroneScavange01' ) || (PatrolPoint(OrderObject).PatrolAnim == 'GrigariSentryDroneScavange02'))
			SetScanObject();
	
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
}


//*****************************************************************************
//
//	Agro States
//
//*****************************************************************************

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
	//	Holding:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		HoldStartTime = Level.TimeSeconds;
	}

	//-----------------------------------------------------------------------------
	// Holding:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		AdjustDronePitch();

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
	}

	//-----------------------------------------------------------------------------
	//	Holding:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GSD : Holding, I (" $self $") Took Damage ");
		NextState = 'RunAway';
		NextLabel = 'Done';
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

Begin:
	dlog("AI-GSD : Holding, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	TurnToward(Enemy);
	FinishAnim();

Idle:
	dlog("AI-GSD : Holding, Idle    :"$Self);

	if ( ActorReachable(Enemy) )
	{
		dlog("AI-GSD : Holding, Idle - ActorReachable    :"$Self);
		ChooseAttackStyle();
	}
	else
	{
		Acceleration = Vect(0,0,0);
		PlayIdleAnim();
		TurnToward(Enemy);
		FinishAnim();
		Goto('CheckTime');
	}

CheckTime:
	dlog("AI-GSD : Holding, CheckTime   :"$Self);

	if ( HoldStartTime + HoldTime + FRand() < Level.TimeSeconds )
	{
		// nothing to see around here, go home
		dlog("AI-GSD : Holding, CheckTime - Time Expired - Going Home  :"$Self);
		ChooseNextState();
	}
	else
		Goto('Idle');
}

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

Attack:
	dlog("AI-GSD : Acquisition, Attack   :"$Self);

	ChooseAttackStyle();		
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
	//	DefensiveStance:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();

		AdjustDronePitch();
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

		if ( !bCanFireAtEnemy && ( DistToEnemy > ClosingRange || !CanTraceEnemy() ) )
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
//		else if ( StimLevel < 0 || AttackChoice < 0.5 )
		else if ( AttackChoice < 0.9 )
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
			GotoState('DefensiveStance','TacticalMove');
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
		else if ( AttackChoice < 0.1 )
		{
			slog("AI-GSD : DefensiveStance, DetermimeMove() - FallBack  :"$Self);
			GotoState('DefensiveStance','FallBack');
			return;
		}
		else if ( AttackChoice < 0.2 )
		{
			slog("AI-GSD : DefensiveStance, DetermineMove() - SideStep :"$Self);
			GotoState('DefensiveStance','SideStep');
			return;
		}
		else if ( AttackChoice < 0.3 )
		{
			slog("AI-GSD : DefensiveStance, DeteremineMove() - TacticalAdvance  :"$Self);
			GotoState('DefensiveStance','TacticalAdvance');
			return;
		}
		else if ( AttackChoice < 0.55 )
		{
			slog("AI-GSD : DefensiveStance, DetermineMove() - TacticalMove  :"$Self);
			GotoState('DefensiveStance','TacticalMove');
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
	dlog("AI : DefensiveStance, SideStepAttack   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('SideStep','Begin');

TacticalMove:
	dlog("AI : DefensiveStance, TacticalMove   :"$Self);

	ResetAttacks();
	LastRangeAttack = 0;

	NextState = 'ContinueAttacking';
	NextLabel = 'Begin';
	GotoState('TacticalMove','Begin');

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
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();

		AdjustDronePitch();
	}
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
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	SideStep:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();

		AdjustDronePitch();
	}
}


//*****************************************************************************
//	Charging
//*****************************************************************************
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
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		HitWall,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Charging:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		Disable('AnimEnd');
	}

	//-----------------------------------------------------------------------------
	//	Charging:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
		if ( bIsMoving && (Physics == PHYS_Walking) && (GetAnimGroup(AnimSequence)!='Base' && GetAnimGroup(AnimSequence)!='Waiting') )
		{
			GotoState('Charging','FindRoute');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
		AdjustDronePitch();

		if ( !ValidEnemy() )
		{
			GotoState('ContinueAttacking','Begin');
			return;
		}

		if ( VSize(Enemy.Location - Location ) < (0.5*ClosingRange))
		{
			dlog("AI : Charging, Tick(), close enough   "$Self);
			ValidAttacks[ATTACK_Charge] = 0;
			GotoState('ContinueAttacking','Done');
		}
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
			if ( BumpDirection( Other ) )
			{
				Acceleration = Vect(0,0,0);
				TweenToFighter(0.1);
				dlog("AI : PursueEnemy, Bump()  - Going to Wait  :"$Self);
				GotoState('Holding','Begin');
			}
			return;
		}
//		Global.Bump(Other);
	}

FindRoute:
	dlog("AI-GSD : Charging, FindRoute   :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('Moving');
	}
	else if ( !GetDestination() )
	{
		slog("AI : Charging, FindRoute - Could not find a route  :"$Self);
		Goto('NoCharge');
	}
	else
		Goto('Moving');

Moving:
	dlog("AI-GSD : Charging, Moving   :"$Self);

	Enable('AnimEnd');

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
			PlayFastStrafeLeft();
		}
		else  if ( x == 2 )
		{
			PlayFastStrafeRight();
		}
		else if ( x == 3 )
		{
			PlayRunningBackwards();
		}
		else
		{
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

		LoopRunning();
		MoveTo(Destination);	// move to the target
	}

	MoveTarget = DupMoveTarget;

	Disable('AnimEnd');

	Goto('GotToNode');

GotToNode:
	dlog("AI-GSD : Charging, GotToNode  :"$Self);

	if ( MoveTarget == OrderObject )
		Goto('Done');
	else
		Goto('FindRoute');

Done:
	dlog("AI-GSD : Charging, Done  :"$Self);

	GotoState('ContinueAttacking','Done');
}

//*****************************************************************************
//	TacticalMove
//*****************************************************************************
State TacticalMove
{
ignores	HearNoise,
		EncroachedBy,
		AnimEnd,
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
		Acceleration = Vect(0,0,0);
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
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('TacticalMove','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('TacticalMove','Landed');
	}

	//-----------------------------------------------------------------------------
	//	TacticalMove:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		slog("AI : TacticalMove, TakeDamage - Going To ContinueAttacking:Done  "$Self);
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
		AdjustDronePitch();

		if ( VSize(Enemy.Location - Self.Location) < (0.3*ClosingRange) )
		{
			Disable('Tick');
			GotoState('TacticalMove','Done');
			return;
		}

		if ( CheckForHazards() )
		{
			dlog("AI : TacticalMove, Tick  - Discovered Hazard  "$Self);
			bIsMoving = FALSE;
			GotoState('AvoidHazard','Begin');
		}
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

		if ( enemyDist > 1000 )
			Aggression += 1;

//		bNoCharge = ( AggressiveNess < FRand() );

		if ( Physics == PHYS_Walking )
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
	
		if ( !bNoCharge && (Aggression > 2 * FRand()) )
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
		Goto('Done');
	}

	bIsMoving = TRUE;
	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	LoopRunning();
	StrafeTo(Destination,Enemy.Location);	// move to the target

	MoveTarget = DupMoveTarget;

	if ( CanTraceEnemy() )
		Goto('Done');
	else
		GotoState('PursueEnemy','Begin');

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

	GotoState(NextState, NextLabel);

StartJump:
	dlog("AI : TacticalMove, StartJump   :"$Self);
Jumped:
	dlog("AI : TacticalMove, Jumped   :"$Self);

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
	dlog("AI : TacticalMove, Landed   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	bIsFalling = FALSE;

	Goto('Moving');
	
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
	//	RangedAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		IncreaseStimulus();

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		AdjustDronePitch();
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
	function bool TestSideStepDirection(int direction)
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

	if ( !ValidEnemy() )
		ChooseNextState();

	Goto('CanIAttack');

CanIAttack:
	dlog("AI : RangedAttack, CanIAttack   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	if ( (LastFireTime + RefireRate + Frand()) > Level.TimeSeconds )
	{
		x = DetermineTurnDirection(Enemy);
		if ( x == 1 )
			PlayTurnRight();
		else if ( x == 2 );
			PlayTurnLeft();

		TurnToward(Enemy);		//keep facing the enemy
		if ( FRand() < 0.25 )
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

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	DetermineRangedAttackMethod(TRUE);

AttackMidLevel:
Attack:
	dlog("AI-GSD : RangedAttack, Attack  :"$Self);

	Acceleration=Vect(0,0,0);

	PlayRangedAttack();
AttackTurn:
	TurnToward(Enemy);
	sleep(0.01);
	if ( (AnimFrame < 0.8) && (AnimSequence == 'GrigariSentryDroneAttack02') )
		Goto('AttackTurn');
	FinishAnim();
	
	Goto('FinishedAttack');

WaitToAttack:
	dlog("AI-GSD : RangedAttack, WaitToAttack   :"$Self);

	TurnToward(Enemy);

	if ( FRand() < 0.9)
		Goto('MakeAMove');
	else
	{
		if ( !CanTraceEnemy() )
			Goto('FinishedAttack');
		else
		{
			PlayWaitingAgro();
			FinishAnim();
			Goto('CanIAttack');
		}
	}

MakeAMove:
	dlog("AI-GSD : RangedAttack, MakeAMove   :"$Self);

	if ( TestSideStepDirection(1) )
		Goto('MoveRight');
	else if ( TestSideStepDirection(0) )
		Goto('MoveLeft');
		
	Goto('DoneMoving');

MoveRight:
	dlog("AI-GSD : RangedAttack, MoveRight   :"$Self);
	
	PlayFastStrafeRight();
//	FinishAnim();
//	PlayRunning();
	MoveTo2(Destination);
	
	Goto('DoneMoving');

MoveLeft:
	dlog("AI-GSD : RangedAttack, MoveLeft   :"$Self);
	
	PlayFastStrafeLeft();
//	FinishAnim();
//	PlayRunning();
	MoveTo2(Destination);
	
	Goto('DoneMoving');


DoneMoving:
	dlog("AI-GSD : RangedAttack, DoneMoving   :"$Self);

	Goto('CanIAttack');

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

	if ( FRand() < 0.4 && CanTraceEnemy() )
		Goto('Begin');

	ResetAttacks();

	GotoState('ContinueAttacking', 'Done');
}



//*****************************************************************************
//
//	Chase States
//
//*****************************************************************************

//*****************************************************************************
//	RunAway
//*****************************************************************************
State RunAway
{
ignores HearNoise,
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
	//	RunAway:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		AdjustDronePitch();
	}

}

//*****************************************************************************
//
//	Take Damage/Dying States
//
//*****************************************************************************

//*****************************************************************************
//	TakeHit
//*****************************************************************************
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
	//	TakeHit:PlayHitSoundEffect
	//-----------------------------------------------------------------------------
	function PlayHitSoundEffect()
	{
		local int nSound;

		if ( FRand() < 0.3 )
			return;

		if ( FRand() < 0.3 )
		{
			nSound = Rand(4);
//			PlaySound(PainSounds[nSound], Slot_None, 1.0, False, 3000.0);		
		}
		else
		{
			nSound = Rand(2);
//			PlaySound(HurtSounds[nSound], Slot_None, 1.0, False, 3000.0);
		}
	}


TakenHit:
	dlog("AI-GSD : TakenHit, TakenHit");

	if ( Physics != PHYS_Walking )
		SetPhysics(PHYS_Walking);

	if ( AnimFrame != 1.0 )
		FinishAnim();

	if ( bTakenBigHit )
	{
		WaitForLanding();
		Acceleration = Vect(0,0,0);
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

//		Acceleration = Vect(0,0,0);
		TweenToFighter(0.25);
		FinishAnim();
	}

	if ( bElectrocuted )
	{
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.25);
		FinishAnim();
	}

	if ( Self.Health < Self.RunAwayHealth )
	{
		Self.RunAwayHealth = 0;
		NextState = 'RunAway';
		NextLabel = 'Begin';
	}

	GotoState('RangedAttack', 'MakeAMove');

Landed:
	dlog("AI : TakeHit, Landed  :"$Self);

	TakeFallingDamage();

	Goto('TakenHit');
}


//*****************************************************************************
//	Dying
//*****************************************************************************
// State used when a Pawn dies
State Dying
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
	//	Dying:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		SparkTime = Level.TimeSeconds;
		LastSparkTime = 0.0;
		LastStaticSparkTime = 0.0;
		bSpark = TRUE;
		AmbientSound=None;
		PlayerInSparkAreaStartTime = 0.0;
		if ( bWasDisintigrated )
			GotoState('Dead','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Dying:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
	}

	//-----------------------------------------------------------------------------
	//	Dying:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( SparkTime + 15.0 > Level.TimeSeconds )
			bSpark = TRUE;
		else
		{
			bSpark = FALSE;
			GotoState('Dead','Begin');
			return;
		}

		if ( ptrPlayer == None )
			ptrPlayer = GetPlayer();

		if ( VSize(ptrPlayer.Location - Self.Location) < 128 )
			PlayerInSparkAreaStartTime += DeltaTime;
		else
			PlayerInSparkAreaStartTime = 0;

		if ( (SparkTime+1.0 < Level.TimeSeconds) && (PlayerInSparkAreaStartTime > 1.0) )
			CreateSpark();

		if ( bSpark )
			CreateStaticSparks();
		else
			DestroyStaticSparks();

	}

	//-----------------------------------------------------------------------------
	//	Dying:Landed
	//-----------------------------------------------------------------------------
	event Landed(vector HitNormal)
	{
		PlayFalling();
		GotoState('Dying','FinishedDeath');
	}

	//-----------------------------------------------------------------------------
	//	Dying:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		local vector AddedVel, DirectionOfImpact;

		slog( "AI-GSD : Dying, TakeDamage, I (" $self $") Took Damage ");

		SetPhysics(PHYS_Falling);
		DirectionOfImpact = Self.Location - HitLocation;
		AddedVel = Normal(DirectionOfImpact) * 1000;
		AddedVel.Z = 100;
		AddVelocity(AddedVel);

		GotoState('Dead','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Dying:CreateSpark
	//-----------------------------------------------------------------------------
	function CreateSpark()
	{
		local Gri_SentryDroneElectricZap Zap;
		local vector	SparkLocation;

		SparkLocation = Self.Location;
		SparkLocation.Z -= Self.CollisionHeight;

		if ( !bSpark )
		{
			slog("AI-GSD : Dying, CreateSpark() - Spark Time Expired    :"$Self);
			return;
		}

		if ( LastSparkTime + SparkTimeInterval < Level.TimeSeconds )
		{
			LastSparkTime = Level.TimeSeconds;
			Zap = Spawn( class'Gri_SentryDroneElectricZap', self, '', SparkLocation, Self.Rotation);
			if ( Zap == None )
				elog("AI-GSD : Dying, CreateSpark - Unable to create Spark effect  :"$Self);
		}
	}

	//-----------------------------------------------------------------------------
	//	Dying:PlayFalling
	//-----------------------------------------------------------------------------
	function PlayFalling()
	{
		PlayAnim('GrigariSentryDroneHitGround', 0.9, 0.1);
	}

	//-----------------------------------------------------------------------------
	//	Dying:PlayDeath
	//-----------------------------------------------------------------------------
	function PlayDeath()
	{
		LoopAnim('GrigariSentryDroneDeathTwich', 1.0, 0.1);
	}

Begin:
	dlog("AI-GSD : Dying, Begin    :"$Self$" Has DIED");

	Disable('Timer');
	Enable('Tick');

	if ( Physics == PHYS_Falling )
	{
		WaitForLanding();
		PlayFalling();
		FinishAnim();
	}
	else if ( GetAnimGroup(AnimSequence) == 'Falling' )
	{
		WaitForLanding();
		PlayFalling();
		FinishAnim();
	}
	else
		FinishAnim();


FinishedDeath:
	dlog("AI-GSD : Dying, FinishedDeath   :"$Self);

	SetOwner(None);

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	if ( bWasDisintigrated )
		GotoState('Dead','Begin');

	PlayDeath();
	FinishAnim();

	if ( bIsCloaked )
	{
		LastDeCloakTime = Level.TimeSeconds;
		CloakDevice.UnCloak();
		bIsCloaked = FALSE;
	}

	Goto('Wait');

Wait:
	dlog("AI-GSD : Dying, Wait    :"$Self);

	Acceleration = Vect(0,0,0);
	PlayDeath();
	FinishAnim();

	Goto('Wait');


SparkEnemy:
	dlog("AI-GSD : Dying, SparkEnemy   :"$Self);

	CreateSpark();
	
	Goto('Wait');	
}



//*****************************************************************************
//	Dead
//*****************************************************************************
State Dead
{
ignores	HearNoise,
		Tick,
		Bump,
		TakeDamage,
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
	//	Dead:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		bProjTarget = FALSE;
		SetCollision( false, false, false );
	}

	//-----------------------------------------------------------------------------
	//	Dead:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Dead:RemoveCorpse
	//-----------------------------------------------------------------------------
	function RemoveCorpse()
	{
		dlog("AI-GSD : Dead, RemoveCorpse() :"$Self);
		if ( !bHidden )
			Destroy();
	}

	//-----------------------------------------------------------------------------
	//	Dead:PlayFalling
	//-----------------------------------------------------------------------------
	function PlayFalling()
	{
		PlayAnim('GrigariSentryDroneHitGround', 0.9, 0.1);
	}

	//-----------------------------------------------------------------------------
	//	Dead:PlayDeath
	//-----------------------------------------------------------------------------
	function PlayDeath()
	{
		PlayAnim('GrigariSentryDroneDeathTwich', 1.0, 0.1);
	}


Begin:
	dlog("AI-GSD : Dead, Begin  :"$Self);

	WaitForLanding();

	if ( AnimSequence != 'GrigariSentryDroneDeathTwich' )
	{
		PlayFalling();
		FinishAnim();
	}
	
	PlayDeath();
	DestroyStaticSparks();

	bProjTarget = FALSE;
	SetCollision( false, false, false );

	if ( Physics != PHYS_Walking )
		SetPhysics(PHYS_Walking);
	
	Goto('Wait');

Wait:
	dlog("AI-GSD : Dead, Wait    :"$Self$" Has DIED");

	sleep(20);
	if ( CanTracePlayer() )	// don't disappear if the player can still see
		Goto('Wait');
	else
	{
		dlog("AI - Dying, Wait - SetTimer   :"$Self);
		RemoveCorpse();
	}

	Goto('Wait');

}

//*****************************************************************************
//*****************************************************************************
//
//		ATTACX
//
//*****************************************************************************
//*****************************************************************************
//=============================================================================
//	RangedAttack
//=============================================================================
function FireProjectile(vector StartOffset)
{
	local vector	WeaponTipLocation, right, left, Beam1Start, Beam2Start;
	local rotator	tRotation;
	local Actor		Beam, Beam2;

	if ( Self.IsInState('Frozen') )
		return;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );

	right = vect(0,0,1) cross Vector(Self.Rotation);
	Beam1Start = WeaponTipLocation + (Normal(Right) * 12);
	Beam2Start = WeaponTipLocation + (Normal(Right) * -12);
	
	if ( bAltProjStart )
	{
		bAltProjStart = FALSE;
		Beam = Spawn(RangedProjectile ,self,'', Beam1Start, Rotator(FireVector));
		if ( Beam != None )
		{
			GRI_SentryDronePhaserFX(Beam).PlayDummySound(1.0, 2048);
		}
	}
	else
	{
		bAltProjStart = TRUE;
		Beam2 = Spawn(RangedProjectile ,self,'', Beam2Start, Rotator(FireVector));
		if ( Beam2 != None )
		{
			GRI_SentryDronePhaserFX(Beam2).PlayDummySound(1.0, 2048);
		}
	}

}

//=============================================================================
//	FireWeapon
//=============================================================================
function FireWeapon()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot firing vector
	CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents());

	FireProjectile( temp );
}

function FireWeaponSecondChance()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	if ( Frand() < 0.25 && !bFiredSecondProjectile )
	{
		bFiredSecondProjectile = TRUE;
		CanFireAtEnemy(FIRE_Waist,, DetermineProjectileExtents() );
		FireProjectile(Temp);
	}
}

function FireWeaponThirdChance()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	if ( Frand() < 0.25 && !bFiredSecondProjectile )
	{
		bFiredSecondProjectile = TRUE;
		CanFireAtEnemy(FIRE_Waist,, DetermineProjectileExtents() );
		FireProjectile(Temp);
	}
}

function FireWeaponFourthChance()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	if ( Frand() < 0.25 && !bFiredSecondProjectile )
	{
		bFiredSecondProjectile = TRUE;
		CanFireAtEnemy(FIRE_Waist,, DetermineProjectileExtents() );
		FireProjectile(Temp);
	}
}

function FireWeaponLastChance()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	if ( !bFiredSecondProjectile )
	{
		// replot firing vector
		bFiredSecondProjectile = TRUE;
		CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents());
		FireProjectile( temp );
	}
}


//=============================================================================
//	MeleeAttack
//=============================================================================
function MissedEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();
}


function Kick()
{
}


function GunWhip()
{
}


//=============================================================================
//	General Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseLeader
//	Purpose:		To Choose A Leader among a group of attackers
//	Parameters:		none
//	Return Val:		none
//	Date:			8/30/99
//	Version:		1.0
//	NOTE:			this should handle all cases
//					1) if the pawn is the only entry in the enemy list he becomes the leader
//					2) as each item is added to the enemy list of the enemy they check the first entry
//						and get the leadership info from them
//					so by default the first one on the scene becomes the leader, and all later additions
//					will follow that one
////////////////////////////////////////////////////////////////////////////////////
function ChooseLeader( float Radius )
{
}



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
