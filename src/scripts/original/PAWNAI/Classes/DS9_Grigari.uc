

//*****************************************************************************
//*****************************************************************************
//
//	DS9_Grigari.uc
//
//*****************************************************************************
//*****************************************************************************

class DS9_Grigari expands DS9_PawnAI;

// import the flick
#exec TEXTURE IMPORT NAME=EyeFlick FILE=Textures\GrigariEye.flc 

// Audio Resources
//#exec OBJ LOAD FILE=D:\DS9\Sounds\Grigari.uax	PACKAGE=PawnAI.Grigari
#exec AUDIO IMPORT NAME=BreathSound		FILE=sounds\grig_breath.wav
#exec AUDIO IMPORT NAME=GStep1			FILE=sounds\Grig_Step_1.wav
#exec AUDIO IMPORT NAME=GStep2			FILE=sounds\Grig_Step_2.wav
#exec AUDIO IMPORT NAME=GStep3			FILE=sounds\Grig_Step_4.wav

//*****************************************************************************
//*****************************************************************************
//					Global Variables ( Global to this Class )
//*****************************************************************************
//*****************************************************************************
// modifyable vars
var(AI_MeleeCombat)			int								PunchDamage;
var(AI_MeleeCombat)			int								PunchMomentum;
var(AI_MeleeCombat)			int								PoundDamage;
var(AI_MeleeCombat)			int								PoundMomentum;

var(AI_Orders)				float							MovementRadius;

var(AI_Startup)				bool							bDropInvenWhenDisintigrated;

var							bool							bCarryingItem;			// indicates that an item is in hand. ie=> scavenge peice
var							bool							bShortItem;				// indicates whether or not scavenge piece is a short item  T=Short, F=Long
var							bool							bMovingObject;			// indicates that an object is being moved by this actor
var							Actor							CurrentScavengePiece;	// piece that the GM is scavengering currently

var							GRI_LaserEye					LaserEye;

var							bool							bSpark;
var							float							LastStaticSparkTime;
var							float							StaticSparkTimeInterval;
var							DS9_GrigariSentryDrone_SparkFX	Sparks;
var							float							LastSparkTime;
var							float							SparkTime;
var							float							SparkTimeInterval;

var							bool							bPlayHurtSound;			// whether or not to Play the hurt sound, true only for shots that damage
var							bool							bFirstContact;			// whether or not the Grigari has seen the enemy
var							bool							bScanning;				// whether or not the Grigari is scanning
var							bool							bScanningPlayer;		// whether or not the Grigari is scanning the player
var							float							AcquisitionTime;		// Time Pawn started to Attack the player

var							float							EyeBeamMovementRate;	// variable eye beam movment var's
var							float							EyeBeamOffset;
var							float							EyeBeamCount;
var							int								EyeBeamDirection;
var							vector							EyeBeamDestination;

var							vector							TakeHitMomentum;
var							Name							LastHitDamageType;

var							int								ModulationFrequency;
var							DS9_PawnShield					Shield;
var	localized				string							NoScanGrigari;

var							CTV_MeleeProjectile				MeleeProjectile3;
var							CTV_MeleeProjectile				MeleeProjectile4;
var							bool							LastMeleeType;			// 1 = right punch, 0 = left punch
var							bool							bMeleeAttackSuccessful;	// indicates a succesful melee attack
var							bool							bLastMeleeAttackWasPound;

var							bool							bAlreadyScanned;	// indicates whether or not the grigari has been scanned

var							Sound							StepSounds[3];
var							Sound							AlertSounds[2];
var							Sound							Breath;

// localized string data
var	localized				string							TricorderBig1b;

//*****************************************************************************
//*****************************************************************************
//							Function Definitions
//*****************************************************************************
//*****************************************************************************
function PostBeginPlay()
{
	ModulationFrequency = 125 + Rand(130);
    AmbientSound=Breath;
	
	Extents.X = 10;
	Extents.Z = 10;
	Extents.Y = 10;

	AltExtents.x = 10;
	AltExtents.y = 10;
	AltExtents.z = 10;

	Super.PostBeginPlay();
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
	else
		CreateShield();
	return true;
}

function int GetModulation()
{
	return ModulationFrequency;	
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		Killed
//	Purpose:		Called when a pawn dies
//	Parameters:		Killer - who killed the pawn
//					Other - who was killed
//					DamageType - What killed the pawn
//	Date:			8/10/00
//	Version:		1.0
//	Note:			handles when Pawns are carrying items
////////////////////////////////////////////////////////////////////////////////////
function Killed( Actor Killer, Pawn Other, Name DamageType )
{
	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	if ( Self.Health <= 0 )
		return;

	if ( (Other != None) && Other.IsA('PlayerPawn') && (!Self.IsInState('Dying') && !Self.IsInState('Dead')) )
		ChooseNextState();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		Destroy
//	Purpose:		To Handle when the pawn is destroyed
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
//	Note:			handles when Pawns are carrying items
////////////////////////////////////////////////////////////////////////////////////
function Destroyed()
{
	SetOwner(None);
	DestroyLaserEye();
	DestroyShield();
	Super.Destroyed();
	DropObject();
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
	Velocity += NewVelocity;
}

//=============================================================================
//		Tricorder Utility Functions
//=============================================================================

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetModulationString()
{
	local int num, dec;
	local string str;

	if( ModulationFrequency == 0 )
		return NoScanGrigari;
	else
	{
		num = ModulationFrequency / 10;
		dec = ModulationFrequency - num * 10;

		str = TricorderBig2 $ " " $ num;
		str = str $ ".";
		str = str $ dec;

		return ( str );
	}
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
			if( GetMissionLevel() > 10 ) // not sure this is right
				return TricorderBig1b;
			else
				return TricorderBig1;
			break;
		case 3:
			return GetModulationString();
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ScannedWithTricorder
//	Purpose:		Called by Tricorder to let Grigari know that it is being scanned
//	Parameters:		none
//	Return Val:		none		
//	Date:			8/17/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ScannedWithTricorder()
{
	if ( (!bIsAttacking || !Self.IsInState('Frozen')) && !bAlreadyScanned )
	{
		bAlreadyScanned = TRUE;
		bFirstContact = FALSE;
		bIsAttacking = TRUE;
		if ( ptrPlayer == None )
			ptrPlayer = GetPlayer();
		DestroyLaserEye();
		Enemy = ptrPlayer;
		GotoState('Acquisition','AlarmRunner');
	}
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

	if ( StartFallTime + 1.5 > Level.TimeSeconds )
		return;
	
	FallTime = Level.TimeSeconds - (StartFallTime + 1.5);
	Damage = FallTime * 10;
	Health -= Damage;
	if ( Health < 0 )
	{
		Died(None, 'Falling', Vect(0,0,0));
		GotoState('Dying','Begin');
	}

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeDamage
//	Purpose:		Determines if this damage type can damage this pawn type
//	Parameters:		Name - DamageType,   the type of damage potentially taken
//	Return Val:		Bool,  if this pawn can be damaged by this type of damage
//	Date:			7/28/00
//	Version:		1.0
//	Note:			Specific to Grigari
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeDamage( name DamageType, Actor InstigatedBy )
{
	LastHitDamageType = DamageType;

	if  (	(DamageType == 'Grigari')		|| 
			(DamageType == 'Exploded')		|| 
			(DamageType == 'GrigariPlasma')	|| 
			(DamageType == 'Slashed')		||
			(DamageType == 'Electricity')
		)
		return(TRUE);
	else if ( DamageType == 'Disintigrated' || DamageType == 'PhaserBurn' || DamageType == 'Falling' )
	{
		if ( InstigatedBy.IsA('PlayerPawn') && (DS9_Weapon(Pawn(InstigatedBy).Weapon).ModulationFrequency == self.ModulationFrequency) )
			return(TRUE);
		else if ( InstigatedBy.IsA('CTV_AiPawn') && CTV_AiPawn(InstigatedBy).bHasMatchingPhaseModulation ) 
			return(TRUE);
		else 
			return(FALSE);
	}
	else
		return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeMomentumChange
//	Purpose:		Determines if this damage type can cause a momentum change
//	Parameters:		Name - DamageType,   the type of damage potentially taken
//	Return Val:		Bool,  if this pawn's momentum can be affected by this damage type
//	Date:			7/28/00
//	Version:		1.0
//	Note:			Specific to Grigari
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeMomentumChange( name DamageType )
{
	if  (	(DamageType == 'Grigari')		|| 
			(DamageType == 'Exploded')		|| 
			(DamageType == 'GrigariPlasma')	|| 
			(DamageType == 'Slashed')		||
			(DamageType == 'Disintigrated')	||
			(DamageType == 'Energy')		||
			(DamageType == 'PhaserBurn' )	||
			(DamageType == 'M4Rifle')		
		)
		return(TRUE);
	else
		return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseNextState
//	Purpose:		General way of choosing the AI's next state, causes
//					the AI to go to that state
//	Parameters:		None
//	Return Val:		None
//	Date:			7/3/99
//	Version:		2.0
//	Note:			Consider this a reset
////////////////////////////////////////////////////////////////////////////////////
function ChooseNextState()
{

	local name toState, toLabel;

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

	dlog("AI-GM : ChooseNextState() -"$self);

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
//	Function:		Tick
//	Purpose:		General Tick event for Grigari
//	Parameters:		float, DeltaTime - time since last tick event
//	Return Val:		none,  
//	Date:			8/12/00
//	Version:		1.0
//	Note:			Non-Agro State's Tick Event
////////////////////////////////////////////////////////////////////////////////////
Event Tick( float DeltaTime )
{
	CalcEyeBeamDirection();

	if ( Physics==PHYS_Falling || GetAnimGroup(AnimSequence)=='Jumping' )
		return;

	ScanForActors();
	if ( FRand() < Alertness && !bFirstContact )
		CheckEnvironment();

	if ( bFirstContact )
	{
		if ( VSize(Enemy.Location - Self.Location) + Self.CollisionRadius + Enemy.CollisionRadius < 384 )
			GotoState('Acquisition','AlarmRunner');
	}
}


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


//=============================================================================
//		Sound Utility Functions
//=============================================================================
function FootStep()
{
	local int choice;
	local Gri_ScreenShake	SS;

	choice = Rand(3);

	SS = Spawn(class'Gri_ScreenShake', Self, '', Self.Location, Self.Rotation);

	PlaySound( StepSounds[Choice], SLOT_None, 0.75, false, 1000.0);
}


function TalkNoise()
{
	local int choice;

	choice = Rand(7);
//	PlaySound( TalkSounds[Choice], SLOT_None, 1.0, false, 1000.0);
}

//=============================================================================
//		Scavenger Utility Functions
//=============================================================================
function CarryObject()
{
	bMovingObject = TRUE;
	CurrentScavengePiece.C3DAttach( Self, 'LeftHand', 'GrabPoint');
}
function DropThrowObject()
{
	bMovingObject = FALSE;
	CurrentScavengePiece.C3DDetach( Self );
	DS9_ScavengerProp(CurrentScavengePiece).Throw(Vector(Rotation));
	CurrentScavengePiece = None;
}
function DropObject()
{
	if ( CurrentScavengePiece == None )
		return;
	
	bMovingObject = FALSE;
	CurrentScavengePiece.C3DDetach( Self );
	DS9_ScavengerProp(CurrentScavengePiece).DrapScavengerProp();
	CurrentScavengePiece = None;
}



//=============================================================================
//		Laser Eye Functions
//=============================================================================
function LaserEyeBeam()
{
	local vector	Loc;
	local Rotator	Rot;

	C3DGetAttachPtCoords( 'EyePoint', Loc, Rot );
	bScanning = TRUE;

	if ( LaserEye == None )
	{
		LaserEye = Spawn(class'GRI_LaserEye', Self, '', Loc, Rot);
	}
}
function DestroyLaserEye()
{
	bScanning = FALSE;

	if ( LaserEye == None )
		return;

	LaserEye.KillEverythingNicely();
	LaserEye.Destroy();
	LaserEye = None;
}

function CalcEyeBeamDirection()
{
    local Vector	WeaponAxesY, WeaponAxesZ;
	local Vector	Loc, tempEnemyLoc;
	local Rotator	Rot;


	if ( !ValidEnemy() )
	{
		DestroyLaserEye();
		return;
	}

	if ( (Vector(Self.Rotation) dot Normal(Enemy.Location - Self.Location)) < 0.7 )
	{
		DestroyLaserEye();
		return;
	}
	else if ( LaserEye == None )
		LaserEyeBeam();

	TempEnemyLoc = Enemy.Location;

	C3DGetAttachPtCoords( 'EyePoint', Loc, Rot );
	
	Rot = Rotator(Normal(TempEnemyLoc - Loc));

    LaserEye.WiggleScanAmplitudeA = atan(Enemy.CollisionRadius / VSize(TempEnemyLoc - Self.Location)) * 10430.3783;
    LaserEye.WiggleScanAmplitudeB = LaserEye.WiggleScanAmplitudeA * 0.5;

	LaserEye.WeaponTipLocation = Loc;
	LaserEye.WeaponTipRotation = Rot;
}



//=============================================================================
//		Shield Functions
//=============================================================================
function CreateShield()
{
	if ( Shield == None )
		Shield = Spawn(class'DS9_PawnShield', self);

	if ( Shield == None )
	{
		elog("AI-G : Unable to Create Shield  :"$Self);
		return;
	}

	Shield.GlowTime = 0.5;
	Shield.DoShieldFX();
}


function DestroyShield()
{
	if ( Shield != None )
		Shield.Destroy();
}


//=============================================================================
//		Explosion Functions
//=============================================================================
function CreateBlowAway()
{
	local actor blowaway;
	local vector temp;

	temp = Vect(0,0,0);

	blowaway = Spawn(class'GRI_BlowAway', Self, '', Self.Location, Self.Rotation);
	if ( blowaway != None )
	{
		BlowAway.TakeDamage(0, self, temp, TakeHitMomentum, 'Damage');
	}

}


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
//		Animation Functions
//=============================================================================
//******* Movement Anims
function LoopAgroWalk()
{
	LoopAnim('WalkF', 0.8, 0.1, 0.03);
}
function PlayWalking()
{
	if ( bCarryingItem )
	{
		if ( bShortItem )
			LoopAnim('ObjectSWalk', 0.8, 0.1, 0.03);
		else
			LoopAnim('ObjectLWalk', 0.8, 0.1, 0.03);
	}
	else
		LoopAnim('WalkF', 0.88, 0.1, 0.03);
}
function LoopRunning()
{
//	LoopAnim('RunF', 0.5, 0.1);
	LoopAnim('WalkF', 1.65, 0.1);
}

//******* Jumping Anims
function PlayJumpForward()
{
	PlayLeap();
}
function PlayJumpDown()
{
	PlayAnim('JumpLaunch', 1.7, 0.1);
}
function PlayJumpUp()
{
	PlayAnim('JumpLaunch', 1.7, 0.1);
}
function PlayInAir()
{
	LoopAnim('JumpFly', 1.2, 0.1, 0.03);
}
function PlayLanding()
{
	PlayAnim('JumpLand', 1.0, 0.1);
}
function PlayLeap()
{
	PlayAnim('JumpLaunch', 1.2, 0.1);
}


//******* Melee Anims
function PlayMovingMeleeAttack()
{
	PlayAnim('PoundRunF', 0.8, 0.1);
}
function PlayRightPunch()
{
	PlayAnim('PunchR', 2.2, 0.1 );
}
function PlayLeftPunch()
{
	PlayAnim('PunchL', 2.2, 0.1 );
}
function PlayPound()
{
	PlayAnim('Pound', 1.7, 0.1 );
}


//******* Pose Anims
function TweenToFighter(float tweentime)
{
	if ( AnimSequence == 'IdleReady1' || AnimSequence == 'IdleReadyLookR' || AnimSequence == 'IdleReadyLookL')
	{
		return;
	}
	else if ( AnimSequence == 'BaseReady')
		return;
	else
		TweenAnim('Idle1', tweentime);
}

function PlayAlertedAnim()
{
	if ( FRand() < 0.60 )
		PlaySound(AlertSounds[Rand(2)], Slot_None, 1.0, False, 3000 );

	PlayAnim('Menacing',1.0, 0.1);
}

function TweenToPatrolStop(float TweenTime )
{
	TweenAnim('Menacing', TweenTime);
}

function PlayPatrolStop()
{
	PlayAnim('Menacing', 1.0, 0.2);
}


//******* Idle Anims
function PlayWaiting()
{
	PlayIdleAnim();
}
function PlayWaitingWithItem()
{
	if ( !bShortItem )
		PlayAnim('ObjectLIdle', 1.0, 0.1);
	else
		PlayAnim('ObjectSIdle', 1.0, 0.1);
}
function PlayIdleAnim()
{
	local float temp;

	temp = FRand();
	
	if ( temp <= 0.5 )
		PlayPatrolStop();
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
	PlayAnim('IdleLookD', pRate, 0.1 );
}
function PlayIdle2()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('IdleLookU', pRate, 0.1 );
}
function PlayIdleLook1()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('IdleLookR', pRate, 0.1);
}
function PlayIdleLook2()
{
	local float pRate;

	pRate = FRand();
	pRate += 0.7;
	PlayAnim('IdleLookL', pRate, 0.1);
}


//******* Idle Agro Anims
function PlayWaitingAgro()
{
//	PlayAnim('Menacing', 1.0, 0.2);
	PlayAnim('Idle1', 1.0, 0.2);
}
function PlayIdleAgro()
{
	local float temp;

	temp = FRand();

	if ( Temp < 0.4 )
		PlayIdleAgroLook1();
	else if ( Temp < 0.8 )
		PlayIdleAgroLook2();
	else if ( Temp < 0.9 )
		PlayIdleAgro1();
	else
		PlayIdleAgro2();
}
function PlayIdleAgro1()
{
	PlayAnim('MenacingLookD', 1.0, 0.1);
}
function PlayIdleAgro2()
{
	PlayAnim('MenacingLookU', 1.0, 0.1);
}
function PlayIdleAgroLook1()
{
	PlayAnim('MenacingLookR', 1.0, 0.1);
}
function PlayIdleAgroLook2()
{
	PlayAnim('MenacingLookL', 1.0, 0.1);
}
function PlayDodgeleft()
{
	PlayAnim('DodgeL', 1.0, 0.1);
}
function PlayDodgeright()
{
	PlayAnim('DodgeR', 1.0, 0.1);
}

//=============================================================================
//	Get Hit Animations
//=============================================================================
//******* Big Hit Get Up Anims
function PlayBigHitBackUp()
{
	// no anim, pawn is never actually knocked down, just back
}

function PlayBigHitLeftUp()
{
	// no anim, pawn is never actually knocked down, just back
}

function PlayBigHitRightUp()
{
	// no anim, pawn is never actually knocked down, just back
}

function PlayBigHitForwardUp()
{
	// no anim, pawn is never actually knocked down, just back
}



//******* Big Hit Anims
function PlayBlownLeft()
{
	PlayAnim('BlownL', 1.3, 0.15);
}
function PlayBlownRight()
{
	PlayAnim('BlownR', 1.3, 0.15);
}
function PlayBlownBack()
{
	PlayAnim('BlownB', 1.3, 0.15);
}
function PlayBlownForward()
{
	PlayAnim('BlownF', 1.3, 0.15);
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
	PlayAnim('HitStomach1',,0.1);
}
function PlayGutHit2()
{
	PlayAnim('HitStomach2',,0.1);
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
	PlayAnim('HitFront1',, 0.20);
}
function PlayFrontHit2()
{
	PlayAnim('HitFront2',, 0.20);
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
	PlayAnim('HitBack1',, 0.20);
}
function PlayBackHit2()
{
	PlayAnim('HitBack2',, 0.20);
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
	PlayAnim('Hit1L',,0.20);
}
function PlayHitLeft2()
{
	PlayAnim('Hit2L',,0.20);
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
	PlayAnim('Hit1R',,0.20);
}
function PlayHitRight2()
{
	PlayAnim('Hit2R',,0.20);
}



//******* Head Front Hits
function PlayHeadHitFront()
{
	PlayFrontHit();
}

//******* Head Back Hits
function PlayHeadHitBack()
{
	PlayBackHit();
}

//******* Head Left Hits
function PlayHeadHitLeft()
{
	PlayHitLeft();
}

//******* Head Right Hits
function PlayHeadHitRight()
{
	PlayHitRight();
}


//******* Electrocution
function PlayElectrocutedFront()
{
//	PlayAnim('ShutDown', 1.0, 0.1);
	if ( AnimFrame > 0.5 )
		PlayAnim('Death2',,0.1);
//	PlayFrontHit();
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
	PlayElectrocutedFront();
}


function PlayShutDown()
{
	PlayAnim('ShutDown', 1.0, 0.1);
}

//=============================================================================
// Death Animations
//=============================================================================
function PlayDeath()
{
	if ( FRand() < 0.5 )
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
	//<NOTE> anim ends with creature in mid-air...can not use
	//	PlayAnim('Death2',,0.1);
	PlayAnim('Death1',,0.1);
}


//=============================================================================
// Scavenge Animations
//=============================================================================
function PlayScavengeShortFloor()
{
	PlayAnim('ScavengeSFloor', 1.0, 0.1 );
}
function PlayScavengeShortConsole()
{
	PlayAnim('ScavengeSCon', 1.0, 0.1 );
}
function PlayScavengeShortConsoleAngled()
{
	PlayAnim('ScavengeSConAngle', 1.0, 0.1 );
}
function PlayScavengeShortWall()
{
	PlayAnim('ScavengeSWall', 1.0, 0.1 );
}
function PlayScavengeLongFloor()
{
	PlayAnim('ScavengeLFloor', 1.0, 0.1 );
}
function PlayScavengeLongConsole()
{
	PlayAnim('ScavengeLCon', 1.0, 0.1 );
}
function PlayScavengeLongConsoleAngled()
{
	PlayAnim('ScavengeLConAngle', 1.0, 0.1 );
}
function PlayScavengeLongWall()
{
	PlayAnim('ScavengeLWall', 1.0, 0.1 );
}
function PlayThrowAwayObject()
{
//	if ( FRand() < 0.5 )
//		PlayObjectThrow();
//	else
		PlayObjectDrop();
}
function PlayObjectThrow()
{
	if ( bShortItem )
		PlayAnim('ObjectSThrow', 1.0, 0.1);
	else
		PlayAnim('ObjectLThrow', 1.0, 0.1);
}
function PlayObjectDrop()
{
	if ( bShortItem )
		PlayAnim('ObjectSDrop', 1.0, 0.1);
	else
		PlayAnim('ObjectLDrop', 1.0, 0.1);
}

//=============================================================================
// Misc	
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ShotAt
//	Purpose:		Pawn notification, from weapons, of being shot at
//	Parameters:		TargetBy - who is shooting
//	Return Val:		none
//	Date:			10/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function ShotAt( actor TargetedBy )
{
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
		slog("AI-GM : LostChild() - HitActor ="$Projectile(Other).HitActor$"  StimLevel ="$StimLevel$"  Projecilte ="$Other);
		if ( Projectile(Other).HitActor == Enemy )
		{
			AddStimulus(STIM_HitEnemy);
			bMeleeAttackSuccessful=TRUE;
		}
		else
			AddStimulus(STIM_Missed);
	}
}


//*****************************************************************************
//*****************************************************************************
//
//		ATTACX
//
//*****************************************************************************
//*****************************************************************************
//=============================================================================
//	MeleeAttack
//=============================================================================
function MissedEnemy()
{
	
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).Miss();
	}

	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).Miss();
	}

	if ( MeleeProjectile3 != None )
	{
		MeleeProjectile3.Miss();
	}

	if ( MeleeProjectile4 != None )
	{
		MeleeProjectile4.Miss();
	}
}


function PlayMeleeAttack(optional int AttackType)
{
	local int choice;

//	if ( FRand() < 0.60 )
//		PlaySound(AttackSounds[Rand(3)], Slot_None, 1.0, False, 3000 );

	if ( bMeleeAttackSuccessful && !bLastMeleeAttackWasPound )
	{
		bLastMeleeAttackWasPound = TRUE;
		bMeleeAttackSuccessful = FALSE;
		PlayPound();
	}
	else
	{
		bLastMeleeAttackWasPound = FALSE;
		bMeleeAttackSuccessful=FALSE;
		if ( LastMeleeType )
		{
			PlayRightPunch();
			LastMeleeType = FALSE;
		}
		else
		{
			PlayLeftPunch();
			LastMeleeType = TRUE;
		}
	}
}

function BackHand()
{
	local Rotator	Rotation;
	local Vector	ProjStart;
	local Vector	secProjStart;
	local Rotator	secRotation;

	slog("AI-GM : BackHand");

	// make sure the old projectiles are deleted
	MissedEnemy();

	C3DGetAttachPtCoords( 'RightFist', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'RightForeArm', secProjStart, secRotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'RightFist';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = PunchDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = PunchMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	else
		elog("AI-GM : GunWhip() - Unable to create MeleeProjectile 1   :"$Self);
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'RightForeArm';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = PunchDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = PunchMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}
	else
		elog("AI-GM : GunWhip() - Unable to create MeleeProjectile 2   :"$Self);
}

function PunchR()
{
	local Rotator	Rotation;
	local Vector	ProjStart;

	local Rotator	secRotation;
	local Vector	secProjStart;

	slog("AI-GM : PunchR");

	// make sure the old projectiles are deleted
	MissedEnemy();

	C3DGetAttachPtCoords( 'RightFist', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'RightForeArm', secProjStart, secRotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'RightFist';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = PunchDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = PunchMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	else
		elog("AI-GM : GunWhip() - Unable to create MeleeProjectile 1   :"$Self);
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'RightForeArm';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = PunchDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = PunchMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}
	else
		elog("AI-GM : GunWhip() - Unable to create MeleeProjectile 2   :"$Self);
}

function PunchL()
{
	local Rotator	Rotation;
	local Vector	ProjStart;

	local Rotator	secRotation;
	local Vector	secProjStart;

	slog("AI-GM : PunchL");

	// make sure the old projectiles are deleted
	MissedEnemy();

	C3DGetAttachPtCoords( 'LeftFist', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'LeftForeArm', secProjStart, secRotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'LeftFist';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = PunchDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = PunchMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	else
		elog("AI-GM : GunWhip() - Unable to create MeleeProjectile 1   :"$Self);
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'LeftForeArm';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = PunchDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = PunchMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}
	else
		elog("AI-GM : GunWhip() - Unable to create MeleeProjectile 2   :"$Self);
}

function Pound()
{
	local Rotator	Rotation;
	local Vector	ProjStart;
	local Rotator	secRotation;
	local Vector	secProjStart;
	
	C3DGetAttachPtCoords( 'BottomRightFist', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'bottomLeftFist', secProjStart, secRotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'bottomLeftFist';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = PoundDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = PoundMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'BottomRightFist';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Squash';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = PoundDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = PoundMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}

	C3DGetAttachPtCoords( 'LeftForeArm', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'RightForeArm', secProjStart, secRotation );

	MeleeProjectile3 = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile3 != None )
	{
		MeleeProjectile3.AttachmentPoint = 'LeftForeArm';
		MeleeProjectile3.DamType = 'Squash';
		MeleeProjectile3.ProjectileDamage = PoundDamage;
		MeleeProjectile3.ProjectileMomentum = PoundMomentum;
		MeleeProjectile3.ImpactSound = None;
	}
	
	MeleeProjectile4 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
	if ( MeleeProjectile4 != None )
	{
		MeleeProjectile4.AttachmentPoint = 'RightForeArm';
		MeleeProjectile4.DamType = 'Squash';
		MeleeProjectile4.ProjectileDamage = PoundDamage;
		MeleeProjectile4.ProjectileMomentum = PoundMomentum;
		MeleeProjectile4.ImpactSound = None;
	}

}

//=============================================================================
//	General Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		CheckMeleeRange
//	Purpose:		Determines if an Actor is within melee range
//	Parameters:		Actor,	the actor to check on
//	Return Val:		bool,	whether or not the player is within melee range
//	Date:			3/10/99
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function Bool CheckMeleeRange( Actor A )
{
	local vector	Extents, HitLocation, HitNormal;
	local actor		HitActor;
	local float		Distance, AVel;

	Extents.X = Self.CollisionRadius;
	Extents.Y = Self.CollisionRadius;
	Extents.Z = Self.CollisionHeight;

	AVel = VSize( A.Velocity );
	Distance = VSize( A.Location - Self.Location );

//	slog("AI-GM : CheckMeleeRange() - AVel="$AVel$"   Distance="$Distance);

	// if A is moving and out of melee range, can't attack
	if ( ( AVel > 1 ) && ( Distance > (MeleeRange*0.7)) )
		return( FALSE );

//	slog("AI-GM : CheckMeleeRange() - Made it past movement check");

	// now, are we actually in range
	if( (( AVel > 1 ) && ( Distance < MeleeRange*0.7 )) || ( (Distance < MeleeRange) && (AVel < 1)) )
	{
		// make sure nothing is in the way
		HitActor = Trace(HitLocation, HitNormal, Self.Location, A.Location, , Extents );
		if ( HitActor == None || HitActor == A || HitActor == Self || HitActor.IsA('LevelInfo') )
			return( TRUE );

//		slog("AI-GM : CheckMeleeRange() - HitActor = "$HitActor);
	}

//	slog("AI-GM : CheckMeleeRange() - Default Fail");
	// failed checks
	return(FALSE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		PlayMeleeSound
//	Purpose:		Plays sound effect for melee attacks
//	Parameters:		none
//	Return Val:		none
//	Date:			5/18/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function PlayMeleeSound()
{
	local int choice;

}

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
	if ( Killer!=None && Killer.IsA('Pawn') )
	{
		if( Event != '' )
			foreach AllActors( class 'Actor', A, Event )
				A.Trigger( Self, Pawn(Killer) );
	}

	if ( bDropInvenWhenDisintigrated )
		DiscardInventory(self);
	Velocity.Z *= 1.3;

	if ( RemoteRole == ROLE_AutonomousProxy )
		ClientDying(DamageType, HitLocation);

	PlayDying(DamageType, HitLocation);
}

//*****************************************************************************
//	TakeHit
//*****************************************************************************
State TakeHit
{
ignores	Bump,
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
	//	TakeHit:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	TakeHit:PlayHitSoundEffect
	//-----------------------------------------------------------------------------
	function PlayHitSoundEffect()
	{
		// replaced by Dialog engine
	}

	//-----------------------------------------------------------------------------
	//	TakeHit:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();
	}

TakenHit:
	dlog("AI-GM : TakenHit, TakenHit");

	Acceleration = Vect(0,0,0);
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

		Acceleration = Vect(0,0,0);
		TweenToFighter(0.25);
		FinishAnim();
	}

	Enable('Falling');
	Enable('Landed');

//<NOTE>MIA- remove this as per Richard's request......electrocution works normaly, not auto-shutdown anymore
//	if ( bElectrocuted )
//	{
//		slog("AI-GM : TakeHit, TakenHit - bElectrocuted   :"$Self);
//		Acceleration = Vect(0,0,0);
//		NextState = 'ShutDown';
//		NextLabel = 'Begin';
//	}

	GotoState(NextState, NextLabel);
}


//*****************************************************************************
//	ShutDown
//*****************************************************************************
State ShutDown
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
	//	ShutDown:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		Health = -1.0;
		DestroyLaserEye();
	}

	//-----------------------------------------------------------------------------
	//	ShutDown:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	ShutDown:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
	}

	//-----------------------------------------------------------------------------
	//	ShutDown:CreateZaps
	//-----------------------------------------------------------------------------
	function CreateZaps()
	{
		local actor Zaps;

//<MATT> Enabled for Paul Im to Test
//		return;
		
		Zaps = Spawn(class'Gri_Zaps', Self,, Location);
		Zaps.LifeSpan = 3.0;
	}

Begin:
	dlog("AI-GM : ShutDown, Begin   :"$Self);

	SetOwner(None);

	Acceleration = Vect(0,0,0);
	PlayShutDown();
	CreateZaps();
	FinishAnim();

	sleep(0.5);
	
	SetCollision( false, false, false );
	CreateBlowAway();
	bhidden=true;
	Goto('Destroy');

Destroy:
	dlog("AI-GM : ShutDown, Destroy    :"$Self);

	GotoState('Dying','Begin');

}

//*****************************************************************************
//	GoToNearestNode
//*****************************************************************************
State GoToNearestNode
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
	//	GoToNearestNode:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		CalcEyeBeamDirection();
		StartPursuitTime = Level.TimeSeconds;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bIsMoving = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bIsMoving = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();

		if ( StartPursuitTime + PursuitTime + FRand() < Level.TimeSeconds && !CanTraceEnemy() && (VSize(Enemy.Location-Self.Location) > 512) )
		{
			dlog("AI-GM : GoToNearestNode, Tick - Pursuit Time has run out  :"$Self);
			ChooseNextState();
			return;
		}

		if ( FRand() < 0.5 )
		{
			if ( ActorReachable(Enemy) )
				ChooseAttackStyle();
		}
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy )
			ChooseAttackStyle();
		else if ( Other.IsA('Pawn') )
		{
			if ( VSize(Other.Velocity) < 1 )
			{
				GotoState('GoToNearestNode','WaitForClearPassage');
				return;
			}
			else
				Global.Bump(Other);
		}
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : GoToNearestNode, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Begin';
			}
			else if ( NextState != 'Constrained' )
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
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanJump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('GoToNearestNode','Jumped');
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('GoToNearestNode','Landed');
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:HitWall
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
			GotoState('GoToNearestNode', 'Moving');
			return;
		}
	}


Begin:
	dlog("AI-GM : GoToNearestNode, Begin  :"$Self);
	
	Goto('StartSearchForNode');

StartSearchForNode:
	dlog("AI-GM : GoToNearestNode, StartSearchForNode    :"$Self);

	sleep(0.01);
	StartSearch(Enemy);

KeepSearching:
	dlog("AI-GM : GoToNearestNode, KeepSearching   :"$Self);

	SearchForReachableNodes(Enemy);
	if ( !DoneSearching() )
	{
		sleep(0.01);
		Goto('KeepSearching');
	}
	else
		Goto('DoneSearching');

DoneSearching:
	dlog("AI-GM : GoToNearestNode, DoneSearching    :"$Self);

	if ( OrderObject == None )
		Goto('TryAlternative');
	else
		Goto('Navigate');

TryAlternative:
	dlog("AI-GM : GoToNearestNode, TryAlternative    :"$Self);
	//<NOTE> Gary's foreach Pathnode code is failing here as well
	// use expensive search...SearchForReachableNodes is unreliable

	OrderObject = Enemy;
	sleep(0.01);
	if ( GetDestination() )
	{
		Destination = MoveTarget.Location;
		DupMoveTarget = MoveTarget;
		SetMoveTarget();
		Goto('Moving');
	}
	else
		GotoState('Holding','Begin');
	

Navigate:
	dlog("AI-GM : GoToNearestNode, Navigate  :"$Self);

	sleep(0.01);
	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = MoveTarget.Location;
		Goto('Moving');
	}
	else if ( !GetDestination() )
	{
		slog("AI-GM : GoToNearestNode, Navigate - Unable to get a destination  "$Self);
		GotoState('Holding','Begin');
	}
	else
		Goto('Moving');

Moving:
	dlog("AI-GM : GoToNearestNode, Moving   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	LoopRunning();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
	{
		bCanJump = TRUE;
		if ( ActorReachable(Enemy) )
			ChooseAttackStyle();
		else
			Goto('GotThere');
	}
	else
		Goto('Navigate');

GotThere:
	dlog("AI-GM : GoToNearestNode, GotThere   :"$Self);

	Acceleration = Vect(0,0,0);

	TurnToward(Enemy);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('Idling');

Idling:
	dlog("AI-GM : GoToNearestNode, Idling   :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);

	MoveTarget = FindPathToward(Enemy);

	if ( ActorReachable(Enemy) || MoveTarget!=None )
		ChooseAttackStyle();
	else
	{
		PlayWaitingAgro();
		FinishAnim();
	}

	Goto('Idling');

WaitForClearPassage:
	dlog("AI-GM : GoToNearestNode, WaitForClearPassage   :"$Self);

	Acceleration = Vect(0,0,0);
	PlayWaitingAgro();
	FinishAnim();

	if ( ClearAhead() )
		Goto('Begin');
	else
		Goto('WaitForClearPassage');

Jumped:
	dlog("AI-GM : GoToNearestNode, Jumped   :"$Self);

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
	dlog("AI-GM : GoToNearestNode, Landed   :"$Self);

	PlayLanding();
	FinishAnim();
	Goto('Moving');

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
	//	Holding:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		CalcEyeBeamDirection();
		StartPursuitTime = Level.TimeSeconds;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bIsMoving = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;
	}

	//-----------------------------------------------------------------------------
	//	Holding:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : Investigate, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Begin';
			}
			else if ( NextState != 'Constrained' )
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType );
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	Holding:ClearAhead
	//-----------------------------------------------------------------------------
	// determines if the pawn can move directly ahead
	function bool ClearAhead()
	{
		local Actor		HitActor;
		local Vector	HitLocation, HitNormal, Extents;
		
		Extents.X = Self.CollisionRadius;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight;
		HitActor = Trace(HitLocation, HitNormal, MoveTarget.Location, Self.Location,, Extents);
		if ( HitActor != None )
		{
//			if ( ( HitActor.IsA('Pawn') || HitActor.IsA('LevelInfo') ) && (VSize(HitLocation - Self.Location) < 96) )
			if ( HitActor.IsA('Pawn') && (VSize(HitLocation - Self.Location) < Self.CollisionRadius*5) )
			{
				return( FALSE );
			}				
		}
		return( TRUE );
	}

	//-----------------------------------------------------------------------------
	// Holding:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DeltaTime )
	{
		CalcEyeBeamDirection();

		if ( Physics == PHYS_Falling || GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
			return;
	
		if ( StartPursuitTime + PursuitTime + FRand() < Level.TimeSeconds && !CanTraceEnemy() && (VSize(Enemy.Location-Self.Location)>512) )
			ChooseNextState();
	}

Begin:
	dlog("AI-GM : Holding, Begin   :"$Self);

	ResetMovement();
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('Waiting');

Waiting:
	dlog("AI-GM : Holding, Waiting   :"$Self);

	sleep(0.1);
	Goto('KeepWaiting');

KeepWaiting:
	dlog("AI-GM : Holding, KeepWaiting   :"$Self);
	
	OrderObject = Enemy;
	if ( GetDestination() )
	{
		sleep(0.01);
		GotoState('GoToNearestNode','Begin');
	}

	sleep(0.01);

	if ( ActorReachable(Enemy) )
		ChooseAttackStyle();

	PlayWaiting();
	FinishAnim();
	goto('Waiting');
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
		GroundSpeed = RunningSpeed * SetGroundSpeed * 2;
		SpecialPause = 0.0;
		SpecialGoal = None;
		bIsMoving = FALSE;
		bAvoidLedges = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : RunAway, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Begin';
			}
			else if ( NextState != 'Constrained' )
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
			return;

		CreateShield();
	}
}

//*****************************************************************************
//	Acquisition
//*****************************************************************************
State Acquisition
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
	//	Acquisition:ScannedWithTricorder
	//-----------------------------------------------------------------------------
	function ScannedWithTricorder()
	{
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DelatTime )
	{
		CalcEyeBeamDirection();
	}

	//-----------------------------------------------------------------------------
	//	Acquisition:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : Acquisition, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			NextState = 'Acquisition';
			NextLabel = 'Begin';
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

Begin:
	dlog("AI-GM : Acquisition, Begin   :"$Self);

	if ( Self.Health < 0 )
	{
		elog("AI-GM : Acquisition, Begin - Pawn detected with <0 health");
		GotoState('ErrorState','Begin');
	}

	if ( bIsAttacking )
		ChooseAttackStyle();

	Acceleration = Vect(0,0,0);

	if ( Orders != Sniper )
		TurnToward(Enemy);

	if ( Orders != Worker ) 
	{
		Goto('AlarmRunner');
	}

	if ( !bFirstContact )
	{
		GotoState('AssesEnemy','Begin');
	}

	Goto('WhatToDo');

WhatToDo:
	dlog("AI-GM : Acquisition, WhatToDo   :"$Self);

	// calculate the distance, am I too far to figure out what it is
	if( (VSize(Enemy.Location - Location) > 512) && (Orders!=Sniper))
	{
		GotoState('Investigate','Begin');
	}

AlarmRunner:
	dlog("AI-GM : Acquisition, WhatToDo   :"$Self);

	// am I supposed to trigger the alarm?

	DestroyLaserEye();
	
	TurnToward(Enemy);
	if ( bCarryingItem )
	{
		Acceleration = Vect(0,0,0);
		PlayObjectThrow();
		FinishAnim();
		bCarryingItem = FALSE;
	}

	if ( bAlarmRunner )
	{
		if ( !bInformed )
			AlertMyFriends();
		GotoState('Sequence','Begin');
	}

	Goto('ReadyToAttack');

ReadyToAttack:
	dlog("AI-GM : Acquisition, ReadyToAttack   :"$Self);

	Goto('Attack');

Attack:
	dlog("AI-GM : Acquisition, Attack   :"$Self);

	AcquisitionTime = Level.TimeSeconds;

	ChooseAttackStyle();		
}

//*****************************************************************************
//	AssesEnemy
//*****************************************************************************
State AssesEnemy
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
	//	AssesEnemy:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		DestroyLaserEye();
	}

	//-----------------------------------------------------------------------------
	//	AssesEnemy:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : PursueEnemy, I (" $self $") Took Damage ");

		DestroyLaserEye();
		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			NextState = 'Acquisition';		
			Nextlabel = 'Begin';
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType );
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	AssesEnemy:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();

		if ( VSize(Enemy.Location - Self.Location) < 256 )
		{
			DestroyLaserEye();
			GotoState('Acquisition','AlarmRunner');
		}
	}

	//-----------------------------------------------------------------------------
	//	AssesEnemy:ChooseNextState
	//-----------------------------------------------------------------------------
	function ChooseNextState()
	{
		local Name toState, toLabel;

		toLabel = 'Begin';
		toState = 'Work';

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
			Case Sniper:
				toState = 'Sniper';
				break;
			Case HuntPawn:
				if ( bHunted )
					toState = 'Roaming';
				else
					toState = 'HuntPawn';
				break;
			Case PlayDead:
				toState = 'PlayDead';
				break;
			Case NoOrders:
			default :
				toState = 'Roaming';
		}

		DestroyLaserEye();
		GotoState(toState, toLabel);
	}

Begin:
	dlog("AI-GM : AssesEnemy, Begin   :"$Self);

	bFirstContact = TRUE;

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

TargetEnemy:
	dlog("AI-GM : AssesEnemy, TargetEnemy   :"$Self);

	LaserEyeBeam();

	if ( !bCarryingItem )
	{
		bScanningPlayer = TRUE;

		PlayAlertedAnim();
		FinishAnim();

		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		PlayAlertedAnim();
		FinishAnim();

		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		PlayAlertedAnim();
		FinishAnim();

		bScanningPlayer = FALSE;
	}
	else
	{
		bScanningPlayer = TRUE;
		
		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		Sleep(0.2);

		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		Sleep(0.2);

		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		Sleep(0.2);

		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		Sleep(0.2);

		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		Sleep(0.2);

		bScanningPlayer = FALSE;

	}

	DestroyLaserEye();

Done:
	dlog("AI-GM : AssesEnemy, Done   :"$Self);

	ChooseNextState();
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
		HitWall,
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
		slog( "AI-GM : Investigate, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	Investigate:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local float distance;

		CalcEyeBeamDirection();

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
		{
			slog("AI-GM : Investigate, Tick() - Not Valid Enemy, returning to default orders  :"$Self);
			ChooseNextState();
			return;
		}
		
		if ( VSize(Enemy.Location-Location) < 512 && CanTraceEnemy() )
		{
			slog("AI-GM : Investigate, Tick()  - Closed Range, Going to Acquisition:WhatToDo   :"$Self);
			GotoState('Acquisition','WhatToDo');
			return;
		}
		else if ( SearchTime + TimeToSearch < Level.TimeSeconds )
		{
			ChooseNextState();
		}
	}

Moving:
	dlog("AI-GM : Investigate, Moving   :"$Self);

	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}

	PlayWalking();
	MoveToward(MoveTarget);

	if ( VSize(Enemy.Location - Location) < 512 )
	{
		slog("AI-GM : Investigate, Moving - Closed the range, can tell what it is now, going to Acquistion:WhatToDo   :"$Self);
		GotoState('Acquisition','WhatToDo');
	}
	else if ( OrderObject == MoveTarget )
	{
		slog("AI-GM : Investigate, Moving - MoveTarget==OrderObject  :"$Self);
		Goto('GotToTarget');
	}
	else
		Goto('GotToNode');

}

//*****************************************************************************
//	PursueEnemy
//*****************************************************************************
State PursueEnemy
{
ignores HearNoise,
		AnimEnd,
		Touch,
		EncroachedBy,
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
	//	PursueEnemy:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		StartPursuitTime = Level.TimeSeconds;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAtCoverSpot = FALSE;
		bIsMoving = FALSE;
		bSpecialGoal = FALSE;
		SpecialPause = 0.0;
		SpecialGoal = None;

		CalcEyeBeamDirection();

		if ( !ValidEnemy() )
			ChooseNextState();

		if ( (AcquisitionTime + 15.0 + FRand() < Level.TimeSeconds) && (!CanTraceEnemy() && (VSize(Enemy.Location-Self.Location)>256)) ) 
			ChooseNextState();
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bIsMoving = FALSE;

		DestroyLaserEye();
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
		StartFallTime = Level.TimeSeconds;
		GotoState('PursueEnemy','StartJump');
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		GotoState('PursueEnemy','Landed');
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local bool bCanReach;

		ReduceStimulus();

		CalcEyeBeamDirection();

		bCanReach = ActorReachable(Enemy);

		if ( !bCanReach )
		{
			GotoState('GoToNearestNode','Begin');
			return;
		}

		if ( CheckMeleeRange(Enemy) )
		{
			NextState = 'ContinueAttacking';
			NextLabel = 'Begin';
			ValidAttacks[ATTACK_Charge] = 1;
			GotoState('MeleeAttack','Begin');
			return;
		}

		if ( VSize(Self.Location - StartingLocation) > MovementRadius )
		if ( StartPursuitTime + PursuitTime + Frand() < Level.TimeSeconds ) 
		if ( !CanTraceEnemy() )
		if ( VSize(Enemy.Location - Self.Location) > 512 )
		{
			SearchObject = Enemy;
			GotoState('PursueEnemy','Done');
			return;
		}
		
		// check for dangers on the ground
		if ( CheckForHazards() )
		{
			GotoState('AvoidHazard','Begin');
			return;
		}

	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:HitWall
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
			GotoState('PursueEnemy', 'SpecialNavigate');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : PursueEnemy, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Begin';
			}
			else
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
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		bCanJump = FALSE;

		if ( CanTraceEnemy() && ActorReachable(Enemy))
		{
			bCanJump = TRUE;
			GotoState('Charging','Begin');
		}
		else
		{
			bCanJump = TRUE;
			if ( FindReachableNodeNearActor(Enemy) )
				GotoState('PursueEnemy','CheckForPath');
			else
				GotoState('GoToNearestNode','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	PursueEnemy:ClearAhead
	//-----------------------------------------------------------------------------
	// determines if the pawn can move directly ahead
	function bool ClearAhead()
	{
		local Actor		HitActor;
		local Vector	HitLocation, HitNormal, Extents;
		
		Extents.X = Self.CollisionRadius;
		Extents.Y = Self.CollisionRadius;
		Extents.Z = Self.CollisionHeight;
		HitActor = Trace(HitLocation, HitNormal, MoveTarget.Location, Self.Location,, Extents);
		if ( HitActor != None )
		{
			if ( HitActor.IsA('Pawn') && (VSize(HitLocation - Self.Location) < 96) )
			{
				return( FALSE );
			}				
		}
		return( TRUE );
	}

Begin:
	dlog("AI-GM : PursueEnemy, Begin   :"$Self);

	// animation- start out in fighter pose
//	Acceleration = Vect(0,0,0);
//	TweenToFighter(0.1);
//	FinishAnim();
	
	Goto('DetermineAction');

DetermineAction:
	dlog("AI-GM : PursueEnemy, DetermineAction  :"$Self);

	bIsMoving = FALSE;

	DetermineAction();

	Goto('CheckForPath');

CheckForPath:
	dlog("AI-GM : PursueEnemy, CheckForPath  :"$Self);

	// can I directly get to the OrderObject?
	if ( ActorReachable( OrderObject ) )
	{
		slog("AI-GM : PursueEnemy, CheckForPath - OrderObject is Directly Reachable  :"$Self);
		Destination = OrderObject.Location;
		MoveTarget = OrderObject;
		dupMoveTarget = MoveTarget;
		Goto('PreMoveCheck');
	}
	// no direct path, have to route, is there a route?
	else if ( GetDestination() )
	{
		slog("AI-GM : PursueEnemy, CheckForPath - Found a path to ("$OrderObject$")  :"$Self);
		Goto('PreMoveCheck');
	}

	// can't find a route towards the enemy
	dlog("AI-GN : PursueEnemy, CheckForPath - No Path Found   :"$Self);
	GotoState('GoToNearestNode','Begin');

PreMoveCheck:
	dlog("AI-GM : PursueEnemy, PreMoveCheck   :"$Self);

	sleep(0.01);

	// is there something in my way?  preventing me from moving...
	if ( ClearAhead() )
		Goto('Moving');
	else
		Goto('Wait');

Moving:
	dlog("AI-GM : PursueEnemy, Moving   MoveTarget="$MoveTarget$"   DupMoveTarget="$DupMoveTarget$"   :"$Self);

	Destination = MoveTarget.Location;
		
	// handle doors/lifts
	if ( SpecialPause > 0.0 )
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	LoopRunning();
	MoveToward(MoveTarget);	// move to the target

	MoveTarget = DupMoveTarget;
	Goto('GotToPoint');

GotToPoint:
	dlog("AI-GM : PursueEnemy, GotToPoint  :"$Self);
	

	slog("AI-GM : PursueEnemy, GotToPoint   -MoveTarget="$MoveTarget$"  OrderObject="$OrderObject);
	if ( MoveTarget == OrderObject )
	{
		Goto('Done');
	}
	else
		Goto('DetermineAction');	//<NOTE> might need to go back to Check for path instead of reploting

SpecialNavigate:
	dlog("AI-GM : PursueEnemy, SpecialNavigate   :"$Self);

	if (SpecialPause > 0.0)
	{
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	Goto('Moving');

Wait:
	dlog("AI-GM : PursueEnemy, Wait   :"$Self);

	bIsMoving = FALSE;

	GotoState('GoToNearestNode','Begin');

Done:
	dlog("AI-GM : PursueEnemy, Done   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	TurnToward(Enemy);

	PlayAlertedAnim();
	FinishAnim();

	ChooseNextState();

}

//*****************************************************************************
//	Searching
//*****************************************************************************
State Searching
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

Begin:
	dlog("AI-GM : Searching, Begin   :"$Self);

	GotoState('Investigate','Begin');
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
	//	DefensiveStance:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Begin';		
			}
			else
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
			return;

		CreateShield();
	}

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
		CalcEyeBeamDirection();

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		IncreaseStimulus();
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local bool	bCanTraceEnemy;

		bCanTraceEnemy = CanTraceEnemy();

		if ( CheckMeleeRange(Enemy) )
			GotoState('DefensiveStance','Melee');
		
		slog("AI-GM : DefensiveStance, DetermineAction - Not in MeleeRange   :"$Self);

		if ( CheckMeleeRange(Enemy) )
			GotoState('DefensiveStance','Melee');
		else if ( bCanTraceEnemy && ValidAttacks[ATTACK_Charge] == 1 )
			GotoState('DefensiveStance','Charging');
		else if ( bCanTraceEnemy && ValidAttacks[ATTACK_Charge] == 0 )
			GotoState('PursueEnemy','Begin');
		else if ( !bCanTraceEnemy )
			GotoState('PursueEnemy','Begin');
		else
			GotoState('DefensiveStance','Charging');
	}

DetermineAction:
	dlog("AI-GM : DefensiveStance, DetermineAction  :"$Self);

	DetermineAction();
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------0------------------------------------------------------------
	//	ContinueAttacking:Tick
	//-----------------------------------------------------------------------------
	function Tick( Float DeltaTime )
	{
		CalcEyeBeamDirection();
	
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		ReduceStimulus();
		if ( InFOV(Enemy, Self, 7) )
		{
			LastSeenPos = Enemy.Location;
			ChooseAttackStyle();
			return;
		}

		if ( StimLevel > 0 )
			GotoState('ContinueAttacking','LostEnemy');
	}

	//-----------------------------------------------------------------------------
	//	ContinueAttacking:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Begin';		
			}
			else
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
			return;

		CreateShield();
	}

Done:
	dlog("AI-GM : ContinueAttacking, Done   :"$Self);

	GotoState('DefensiveStance','Begin');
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
	//	RangedAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		IncreaseStimulus();

		CalcEyeBeamDirection();

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;
	}

	//-----------------------------------------------------------------------------
	//	RangedAttack:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

Begin:
	dlog("AI-GM : RangedAttack, Begin   :"$Self);

	BROADCASTMESSAGE(" GM  -  RANGED ATTACK   ");
}

//*****************************************************************************
//	AvoidHazard
//*****************************************************************************
State AvoidHazard
{
ignores	HearNoise,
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
	//	AvoidHazard:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();
	}
}

//*****************************************************************************
//	Dodge
//*****************************************************************************
State Dodge
{
ignores	Bump,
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
	//	Dodge:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	Dodge:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();
	}

DodgeRight:
	dlog("AI-GM : Dodge, DodgeRight   :"$Self);

	PlayDodgeRight();
	Goto('Move');

DodgeLeft:
	dlog("AI-GM : Dodge, DodgeLeft   :"$Self);

	PlayDodgeLeft();
	Goto('Move');
}


//*****************************************************************************
//	MeleeAttack
//*****************************************************************************
State MeleeAttack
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
	//	MeleeAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' && (AnimSequence == 'PunchR' || AnimSequence == 'PunchL' || AnimSequence =='Pound') )
			{
				Health -= Damage;
				if ( Health < 0 )
				{
					Died( InstigatedBy, DamageType, HitLocation );
					GotoState('Dying','Begin');
				}
				return;
			}
			else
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
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();

		if ( Physics == PHYS_Falling )
			return;

		IncreaseStimulus();

	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:LaserEyeBeam
	//-----------------------------------------------------------------------------
	function LaserEyeBeam()
	{
		local vector	Loc;
		local Rotator	Rot;

		DetermnieStartLoc();

		C3DGetAttachPtCoords( 'EyePoint', Loc, Rot );
		bScanning = TRUE;

		if ( LaserEye == None )
		{
			LaserEye = Spawn(class'GRI_LaserEye', Self, '', Loc, Rot);
		}
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:DetermineStartLoc
	//-----------------------------------------------------------------------------
	function DetermnieStartLoc()
	{
		EyeBeamDirection = Rand(3);
		EyeBeamCount = 0.0;
		
		if ( EyeBeamDirection == 0 || EyeBeamDirection == 1)
		{	
			// modify in the X or Y direction
			EyeBeamOffset = FRand()*Enemy.CollisionRadius;
		}
		else 
		{
			// modify in the Z direction
			EyeBeamOffset = FRand()*Enemy.CollisionHeight;
		}
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:GetNewEyeBeamDestination
	//-----------------------------------------------------------------------------
	function GetNewEyeBeamDestination()
	{
		if ( EyeBeamDirection == 0 )
		{	
			// modify in the X direction
			EyeBeamDestination = Enemy.Location;
			EyeBeamDestination.X += EyeBeamOffset - (EyeBeamMovementRate*EyeBeamCount);
		}
		else if ( EyeBeamDirection == 1 )
		{
			// modify in the Y direction
			EyeBeamDestination = Enemy.Location;
			EyeBeamDestination.Y += EyeBeamOffset - (EyeBeamMovementRate*EyeBeamCount);
		}
		else 
		{
			// modify in the Z direction
			EyeBeamDestination = Enemy.Location;
			EyeBeamDestination.Z += EyeBeamOffset - (EyeBeamMovementRate*EyeBeamCount);
		}
				
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:CalcEyeBeamDirection
	//-----------------------------------------------------------------------------
	function CalcEyeBeamDirection()
	{
		local Vector	WeaponAxesY, WeaponAxesZ;
		local Vector	Loc;
		local Rotator	Rot;

		if ( LaserEye == None )
			return;

		EyeBeamCount += 1.0;
		C3DGetAttachPtCoords( 'EyePoint', Loc, Rot );
		
		if ( bScanningPlayer )
		{
			Rot = Rotator(Normal(EyeBeamDestination - Loc));
		}		

		LaserEye.WeaponTipLocation = Loc;
		LaserEye.WeaponTipRotation = Rot;
	}

Begin:
	dlog("AI-GM : MeleeAttack, Begin   :"$Self);

	// make sure it's a valid enemy
	if ( !ValidEnemy() || !CheckMeleeRange(Enemy))
		Goto('Done');

	if ( bIsCloaked && bCloaks )
	{
		if ( !HandleCloakingDevice(FALSE) )
			Goto('MeleeDelay');
	}

	// if the player is being electrocuted, or getting up,  don't attack just yet
	if ( (Enemy.GetAnimGroup(Enemy.AnimSequence) == 'Electocuted')	|| 
		 (Enemy.AnimSequence == 'BlownUB')							||
		 (Enemy.AnimSequence == 'BlownUF')							||
		 (Enemy.AnimSequence == 'BlownUL')							||
		 (Enemy.AnimSequence == 'BlownUR')
	   )
		{
			// 10% chance to still attack
			if ( FRand() > 0.1 )
				Goto('Wait');
		}

	if ( bMeleeAttackSuccessful )
	{
		if ( LastMeleeAttack + (MeleeAttackRate * 2) + ( Frand()*0.25) > Level.TimeSeconds )
			Goto('Wait');
		else
			Goto('Attack');
	}
	else if ( !CheckMeleeRange(Enemy) )
	{
//		if ( LastMeleeAttack + MeleeAttackRate + ( Frand()*0.25) > Level.TimeSeconds )
//			Goto('Wait');
		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		TweenToFighter(0.1);
		ChooseAttackStyle();
	}

	Goto('CheckCloak');

Attack:
	dlog("AI-GM : MeleeAttack, Attack   :"$Self);

//	if ( VSize(Enemy.Velocity) < 1 && VSize(Velocity) < 1 )
	if ( VSize(Enemy.Velocity) < 1 )
	{
		Acceleration = Vect(0,0,0);
		TurnToward(Enemy);

		MeleeAttackCount++;
		PlayMeleeAttack(1);

		AcquisitionTime = Level.TimeSeconds;
		LastMeleeAttack = Level.TimeSeconds;
		FinishAnim();
	}
	else
	{
		PlayMovingMeleeAttack();
		FinishAnim();
		LastMeleeAttack = Level.TimeSeconds;
		AcquisitionTime = Level.TimeSeconds;

		TweenToFighter(0.1);
		FinishAnim();
	}

	Goto('CheckOnEnemy');

MeleeDelay:
	dlog("AI-GM : MeleeAttack, MeleeDelay   :"$Self);

	sleep(2);
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( !HandleCloakingDevice(FALSE) )
		Goto('MeleeDelay');
	else	
		Goto('Begin');

CheckOnEnemy:
	dlog("AI-GM : MeleeAttack, CheckOnEnemy   :"$Self);

	if ( CheckMeleeRange(Enemy) )
		Goto('Wait');
	else
		Goto('Done');

Wait:
	dlog("AI-GM : MeleeAttack, Wait   :"$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);		//keep facing the enemy

	if ( LastMeleeAttack + (MeleeAttackRate * 2) + ( Frand()*0.25) > Level.TimeSeconds )
	{
		if ( !CheckMeleeRange(Enemy) )
			Goto('Done');
		else
			Goto('Waiting');
	}

	Goto('Begin');


Waiting:
	dlog("AI : MeleeAttack, Waiting   :"$Self);

	Acceleration = Vect(0,0,0);
	bScanning = TRUE;

//	LaserEyeBeam();
	PlayWaitingAgro();
	FinishAnim();
//	DestroyLaserEye();

	Goto('Wait');

Done:
	dlog("AI-GM : MeleeAttack, Done  :"$Self);

	if ( NextState == 'MeleeAttack' )
		ChooseAttackStyle();
	else
		GotoState( NextState, NextLabel );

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
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	TacticalMove:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();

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
	//	TacticalMove:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Attack';
			}
			else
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
			return;

		CreateShield();
	}

Moving:
	dlog("AI-GM : TacticalMove, Moving   :"$Self);

	if ( bIsGuarding || Orders==HardGuard )
	{
		if (VSize(Destination - GuardPObject.Location) > GuardPObject.GuardingRadius)
			Goto('Done');
	}

	Enable('AnimEnd');
	Enable('Bump');
	Enable('EncroachingOn');
	bIsMoving = TRUE;

	if ( !DetermineRunType(Enemy, Destination) )
	{
		if ( SpecialPause > 0.0 )
		{
			Disable('AnimEnd');
			Acceleration = vect(0,0,0);
			TweenToFighter(0.06);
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
			TweenToFighter(0.06);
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

	Disable('AnimEnd');
	Disable('Bump');
	Disable('EncroachingOn');
	bIsMoving = FALSE;
	Goto('Done');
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
		HitWall,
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
//		LaserEyeBeam();
		GroundSpeed = RunningSpeed * SetGroundSpeed;
		Destination = Vect(0,0,0);
		bAvoidLedges = TRUE;
		bSpecialGoal = FALSE;
		SpecialGoal = None;
		SpecialPause = 0.0;
		bIsAttacking = FALSE;
	}

	//-----------------------------------------------------------------------------
	//	Charging:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bAvoidLedges = FALSE;
		DestroyLaserEye();
	}
	
	//-----------------------------------------------------------------------------
	//	Charging:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			if ( DamageType == 'Slashed' )
			{
				NextState = 'MeleeAttack';
				NextLabel = 'Attack';
			}
			else if ( NextState != 'Constrained' )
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
			return;

		CreateShield();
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
		slog("AI-GM : Charging, Falling event  "$Self);
		StartFallTime = Level.TimeSeconds;
		GotoState('Charging','StartJump');
	}

	//-----------------------------------------------------------------------------
	//	Charging:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
		slog("AI-GM : Charging, Landed event  "$Self);
		GotoState('Charging','Landed');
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
			dlog("AI-GM : Charging, Bump()  - Going to Wait  :"$Self);
			GotoState('Holding','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		IncreaseStimulus();
		CalcEyeBeamDirection();
		if ( CheckMeleeRange(Enemy) )
		{
			dlog("AI-GM : Charging, Tick(), in melee range   "$Self);
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			GotoState('MeleeAttack','Begin');
			return;
		}

		if ( bHasRangedAttack && FRand() < 0.4 )
		{
			if ( CanFireAtEnemy( FIRE_Waist, Enemy, DetermineProjectileExtents()) )
				GotoState('RangedAttack','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	Charging:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		if ( !CanTraceEnemy() || !ActorReachable(Enemy) )
		{
			dlog("AI-GM : Charging, Timer - Can't Reach   "$Self);
			GotoState('GoToNearestNode','Begin');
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
	}


Begin:
	dlog("AI-GM : Charging, Begin   :"$Self);

	if ( !ValidEnemy() )
		GotoState('ContinueAttacking','Begin');

	SetTimer(0.3, TRUE);

	if ( ActorReachable(Enemy) )
	{
		slog("AI-GM : Charging, Begin - Enemy directly reachable   :"$Self);
		MoveTarget = Enemy;
		Destination = Enemy.Location;
		Goto('Moving');
	}
	else
	{
		Goto('NoCharge');
	}

Moving:
	dlog("AI-GM : Charging, Moving   :"$Self);

	LoopRunning();
	MoveToward(Enemy);	// move to the target

	Goto('Done');

NoCharge:
	dlog("AI-GM : Charging, NoCharge   "$Self);

	ValidAttacks[ATTACK_Charge] = 0;

	Goto('Done');

Done:
	dlog("AI-GM : Charging, Done  :"$Self);

	if ( CheckMeleeRange(Enemy) )
	{
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		GotoState('MeleeAttack','Begin');
	}
	else
		GotoState('PursueEnemy','Begin');
}

//*****************************************************************************
//*****************************************************************************
//
//			Non Aggro State 
//
//*****************************************************************************
//*****************************************************************************

//*****************************************************************************
//	GoHome
//*****************************************************************************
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
		GroundSpeed = WalkingSpeed * SetGroundSpeed;
		bAlreadyScanned = FALSE;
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
	//	GoHome:Tick
	//-----------------------------------------------------------------------------
	Event Tick( float DeltaTime )
	{
		CalcEyeBeamDirection();

		if ( Physics==PHYS_Falling || GetAnimGroup(AnimSequence)=='Jumping' )
			return;

		ScanForActors();
		if ( FRand() < Alertness && !bFirstContact )
			CheckEnvironment();

		if ( bFirstContact )
		{
			if ( VSize(Enemy.Location - Self.Location) + Self.CollisionRadius + Enemy.CollisionRadius < 256 )
				GotoState('Acquisition','AlarmRunner');
		}
	}

	//-----------------------------------------------------------------------------
	//	GoHome:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : TakeHit, I (" $self $") Took Damage ");
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}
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
		slog( "AI : TakeHit, I (" $self $") Took Damage ");
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}
}

//*****************************************************************************
//	Wandering
//*****************************************************************************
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Wandering:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : TakeHit, I (" $self $") Took Damage ");
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}
}

//*****************************************************************************
//	RandPatrolRoute
//*****************************************************************************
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	RandPatrolRoute:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : TakeHit, I (" $self $") Took Damage ");
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

}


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
	//	PatrolRoute:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}
}


//*****************************************************************************
//	Roaming
//*****************************************************************************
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
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Roaming:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Roaming, I (" $self $") Took Damage ");
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}
}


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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Work:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Work:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		DestroyLaserEye();
		GroundSpeed = SetGroundSpeed;
	}
	
	//-----------------------------------------------------------------------------
	//	Work:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 
		else if ( CanTakeMomentumChange( DamageType ) )
		{
			HandleMomentumChangeFromImpact(Momentum, HitLocation, DamageType);
		}
		else if ( DamageType == 'Gas' )
			return;

		CreateShield();
	}

	//-----------------------------------------------------------------------------
	//	Work:Tick
	//-----------------------------------------------------------------------------
	Event Tick( float DeltaTime )
	{
		if ( bScanning )
			CalcEyeBeamDirection();

		if ( Physics==PHYS_Falling || GetAnimGroup(AnimSequence)=='Jumping' )
			return;

		ScanForActors();
		if ( FRand() < Alertness && !bFirstContact )
			CheckEnvironment();

		if ( bFirstContact )
		{
			if ( ValidEnemy() )
			if ( VSize(Enemy.Location - Self.Location) + Self.CollisionRadius + Enemy.CollisionRadius < 384 )
				GotoState('Acquisition','AlarmRunner');
		}
	}
	//-----------------------------------------------------------------------------
	//	Work:FindInitialScavengerPoint
	//-----------------------------------------------------------------------------
	function bool FindInitialScavengerPoint()
	{
		local CTV_ScavengePoint		SPoint;

		Foreach AllActors(class'CTV_ScavengePoint', SPoint)
		{
			if ( SPoint.UserTag == Self.Tag )
			{
				OrderObject = SPoint;
				return( TRUE );
			}
		}

		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Work:FindNextScavengePoint
	//-----------------------------------------------------------------------------
	function bool FindNextScavengePoint()
	{
		local NavigationPoint	temp;

		temp = CTV_ScavengePoint(OrderObject).NextScavengePoint;
		slog("AI-GM : FindNextScavengePoint()  - temp="$Temp$"   OrderObject="$OrderObject$"  Next="$CTV_ScavengePoint(OrderObject).NextScavengePoint);
		if ( temp == None )
		{
			elog("AI-GM : FindNextScavengePoint() - NextScavengePoint=None   :"$Self);
			OrderObject = None;
			return(FALSE);
		}
		else
		{
			dlog("AI-GM : FindNextScavengePoint() - NextScavengePoint="$Temp$"   :"$Self);
			OrderObject = Temp;
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	//	Work:FindScavengerPiece
	//-----------------------------------------------------------------------------
	function bool FindScavengerPiece()
	{
		local Actor		sPiece;

		sPiece = None;

		foreach AllActors( class'Actor', sPiece, CTV_ScavengePoint(OrderObject).ScavengePieceTag )
		{
			break;
		} 
		
		if ( sPiece == None )	// did we find the piece
		{
			slog("AI-GM : Work, FindScavengerPiece() - Piece( "$CTV_ScavengePoint(OrderObject).ScavengePieceTag$" ) not found    :"$Self);
			return(FALSE);
		}
		else
		{
			CurrentScavengePiece = sPiece;
			return(TRUE);
		}
	}

	//-----------------------------------------------------------------------------
	//	Work:DetermineHeightOfStartPiece
	//-----------------------------------------------------------------------------
	function bool DetermineHeightOfStartPiece()
	{
		local float GroundHeight;
		local float	ObjectHeight;

		GroundHeight = Self.location.Z - CollisionHeight;
		ObjectHeight = abs(GroundHeight - CurrentScavengePiece.location.Z);

		if ( ObjectHeight < 50 )
		{
			// object is on the floor
			slog("AI-GM : Work, DetermineHeightOfStartPiece - Object on Floor   :"$Self);
			GotoState('Work','StartPieceFloor');
		}
		else if ( ObjectHeight < 70 )
		{
			// object is console height
			slog("AI-GM : Work, DetermineHeightOfStartPiece - Object on Console   :"$Self);
			GotoState('Work','StartPieceConsole');
		}
		else 
		{
			// object on wall
			slog("AI=GM : Work, DetermineHeightOfStartPiece - Object on Wall  :"$Self);
			GotoState('Work','StartPieceWall');
		}
		
	}

	//-----------------------------------------------------------------------------
	//	Work:DetermineHeightOfPiece
	//-----------------------------------------------------------------------------
	function bool DetermineHeightOfPiece()
	{
		local float GroundHeight;
		local float	ObjectHeight;

		GroundHeight = Self.location.Z - CollisionHeight;
		ObjectHeight = abs(GroundHeight - CurrentScavengePiece.Location.Z);

		if ( ObjectHeight < 50 )
		{
			// object is on the floor
			slog("AI-GM : Work, DetermineHeightOfPiece - Object on Floor   :"$Self);
			GotoState('Work','PieceFloor');
		}
		else if ( ObjectHeight < 70 )
		{
			// object is console height
			slog("AI-GM : Work, DetermineHeightOfPiece - Object on Console   :"$Self);
			GotoState('Work','PieceConsole');
		}
		else 
		{
			// object on wall
			slog("AI=GM : Work, DetermineHeightOfPiece - Object on Wall  :"$Self);
			GotoState('Work','PieceWall');
		}
		
	}


Begin:
	dlog("AI-GM : Work, Begin   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

FindStartingPoint:
	dlog("AI-GM : Work, FindStartingPoint   :"$Self);

	if ( !FindInitialScavengerPoint() )
	{
		elog("AI-GM : Work, FindStartingPoint - Could not find an initial point to go to   :"$Self);
		Goto('Done');
	}
	else
		Goto('GetToStartingPoint');

GetToStartingPoint:
	dlog("AI-GM : Work, GetToStartingPoint   :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		Goto('MovingToStartPoint');
	}
	else if ( GetDestination() )
	{
		Goto('MovingToStartPoint');
	}
	else
	{
		elog("AI-GM : Work, FindStartingPoint - Could Not reach initial Scavenge Point  :"$Self);
		Goto('Done');
	}

MovingToStartPoint:
	dlog("AI-GM : Work, MovingToStartPoint   :"$Self);

	PlayWalking();
	MoveToward(MoveTarget);

GotToStartNode:
	dlog("AI-GM : Work, GotToStartNode   :"$Self);

	if ( OrderObject == MoveTarget )
		Goto('GotToStartingPoint');
	else
		Goto('GetToStartingPoint');

GotToStartingPoint:
	dlog("AI-GM : Work, GotToStartingPoint   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	
	if ( CTV_ScavengePoint(OrderObject).bDropItem && bCarryingItem )
	{
		PlayThrowAwayObject();
		FinishAnim();
		bCarryingItem = FALSE;
	}
	
	if ( CTV_ScavengePoint(OrderObject).ScavengePieceTag != '' )
	{
		TurnTo(Location + (CTV_ScavengePoint(OrderObject)).lookdir);
		FinishInterpolation();

		Goto('GetStartScavengerPiece');
	}
	else if ( CTV_ScavengePoint(OrderObject).PauseTime > 0 )
	{
		TurnTo(Location + (CTV_ScavengePoint(OrderObject)).lookdir);
		FinishInterpolation();

		PauseTime = Level.TimeSeconds;

		Goto('StartPointPause');
	}
	else
		Goto('StartScavengering');

GetStartScavengerPiece:
	dlog("AI-GM : Work, GetStartScavengerPiece    :"$Self);

	if ( !FindScavengerPiece() )
	{
		CTV_ScavengePoint(OrderObject).ScavengePieceTag = '';
		Goto('GotToStartingPoint');
	}

	Goto('GrabStartPiece');

GrabStartPiece:
	dlog("AI-GM : Work, GrabStartPiece  :"$Self);
	
	Acceleration = Vect(0,0,0);
	bCarryingItem=TRUE;
	
	DetermineHeightOfStartPiece();
	DS9_ScavengerProp(CurrentScavengePiece).PullOut();

	elog("AI-GM : Work, GrabStartPiece - Should not be here   :"$Self);
	Goto('Done');

StartPieceFloor:
	dlog("AI-GM : Work, StartPieceFloor   :"$Self);

	if ( CurrentScavengePiece.IsA('DS9_ScavengerPropLong') )
	{
		bShortItem = FALSE;
		PlayScavengeLongFloor();
		FinishAnim();
	}
	else
	{
		bShortItem = TRUE;
		PlayScavengeShortFloor();
		FinishAnim();
	}

	Goto('StartScavengering');

StartPieceConsole:
	dlog("AI-GM : Work, StartPieceConsole   :"$Self);

	if ( CurrentScavengePiece.IsA('DS9_ScavengerPropLong') )
	{
		bShortItem = FALSE;
		if ( DS9_ScavengerPropLong(CurrentScavengePiece).bAngled )
		{
			PlayScavengeLongConsoleAngled();
			FinishAnim();
		}
		else
		{
			PlayScavengeLongConsole();
			FinishAnim();
		}
	}
	else
	{
		bShortItem = TRUE;
		if ( DS9_ScavengerPropShort(CurrentScavengePiece).bAngled )
		{
			PlayScavengeShortConsoleAngled();
			FinishAnim();
		}
		else
		{
			PlayScavengeShortConsole();
			FinishAnim();
		}
	}

	Goto('StartScavengering');

StartPieceWall:
	dlog("AI-GM : Work, StartPieceWall   :"$Self);

	if ( CurrentScavengePiece.IsA('DS9_ScavengerPropLong') )
	{
		bShortItem = FALSE;
		PlayScavengeLongWall();
		FinishAnim();
	}
	else
	{
		bShortItem = TRUE;
		PlayScavengeShortWall();
		FinishAnim();
	}

	Goto('StartScavengering');

StartPointPause:
	dlog("AI=GM : Work, StartPointPause   :"$Self);

	if ( (CTV_ScavengePoint(OrderObject).ScavengeAnim != '') && (CTV_ScavengePoint(OrderObject).numAnims > 0) )
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		PlayAnim(CTV_ScavengePoint(OrderObject).ScavengeAnim);
		FinishAnim();
		CTV_ScavengePoint(OrderObject).AnimCount = CTV_ScavengePoint(OrderObject).numAnims;
		While ( CTV_ScavengePoint(OrderObject).AnimCount > 0 )
		{
			CTV_ScavengePoint(OrderObject).AnimCount--;
			if (CTV_ScavengePoint(OrderObject).ScavengeSound != None )
				PlaySound( CTV_ScavengePoint(OrderObject).ScavengeSound );
			PlayAnim(CTV_ScavengePoint(OrderObject).ScavengeAnim);
			FinishAnim();
		}
	}
	else
	{
		LaserEyeBeam();
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		if ( !IsAnimating() )
		{
			if ( bCarryingItem )
				PlayWaitingWithItem();
			else
				PlayWaiting();
		}
		FinishAnim();
	}

	Goto('CheckPauseTime');

CheckPauseTime:
	dlog("AI-GM : Work, CheckPauseTime   :"$Self);

	if ( (PauseTime + CTV_ScavengePoint(OrderObject).PauseTime) < Level.TimeSeconds )
	{
		DestroyLaserEye();
		Goto('StartScavengering');
	}
	else
	{
		Goto('StartPointPause');
	}

StartScavengering:
	dlog("AI-GM : Work, StartScavengering    :"$Self);

	CTV_ScavengePoint(OrderObject).ScavengePieceTag = '';
	
	if ( !FindNextScavengePoint() )
	{
		elog("AI-GM : Work, GotToStartingPoint - Unable to get to next scavenge point  :"$Self);
		Goto('Done');
	}

	Goto('GetToNextScavengePoint');

GetToNextScavengePoint:
	dlog("AI-GM : Work, GetToNextScavengePoint    :"$Self);

	if ( ActorReachable( OrderObject ) )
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
		elog("AI-GM : Work, GetToNextScavengePoint - Unable to get to scavenge point "$OrderObject$"   :"$Self);
		Goto('Done');
	}

Moving:
	dlog("AI-GM : Work, Moving   :"$Self);

	PlayWalking();
	MoveToward(MoveTarget);

	Goto('GotToNode');

GotToNode:
	dlog("AI-GM : Work, GotToNode   :"$Self);

	if ( OrderObject == MoveTarget )
		Goto('GotToScavengePoint');
	else
		Goto('GetToNextScavengePoint');

GotToScavengePoint:
	dlog("AI-GM : Work, GotToScavengePoint  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();
	
	if ( CTV_ScavengePoint(OrderObject).bDropItem && bCarryingItem )
	{
		TurnTo(Location + (CTV_ScavengePoint(OrderObject)).lookdir);
		FinishInterpolation();

		PlayThrowAwayObject();
		FinishAnim();
		bCarryingItem = FALSE;
	}

	if ( CTV_ScavengePoint(OrderObject).ScavengePieceTag != '' )
	{
		TurnTo(Location + (CTV_ScavengePoint(OrderObject)).lookdir);
		FinishInterpolation();

		Goto('GetScavengerPiece');
	}
	else if ( CTV_ScavengePoint(OrderObject).PauseTime > 0 )
	{
		TurnTo(Location + (CTV_ScavengePoint(OrderObject)).lookdir);
		FinishInterpolation();

		PauseTime = Level.TimeSeconds;

		Goto('PointPause');
	}
	else
		Goto('StartScavengering');

PointPause:
	dlog("AI-GM : Work, PointPause   :"$Self);

	if ( (CTV_ScavengePoint(OrderObject).ScavengeAnim != '') && (CTV_ScavengePoint(OrderObject).numAnims > 0) )
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		PlayAnim(CTV_ScavengePoint(OrderObject).ScavengeAnim);
		FinishAnim();
		CTV_ScavengePoint(OrderObject).AnimCount = CTV_ScavengePoint(OrderObject).numAnims;
		While ( CTV_ScavengePoint(OrderObject).AnimCount > 0 )
		{
			CTV_ScavengePoint(OrderObject).AnimCount--;
			if (CTV_ScavengePoint(OrderObject).ScavengeSound != None )
				PlaySound( CTV_ScavengePoint(OrderObject).ScavengeSound );
			PlayAnim(CTV_ScavengePoint(OrderObject).ScavengeAnim);
			FinishAnim();
		}
	}
	else
	{
		Acceleration = Vect(0,0,0);	// stop the pawn from moving during animation
		if ( !IsAnimating() )
		{
			LaserEyeBeam();
			if ( bCarryingItem )
				PlayWaitingWithItem();
			else
				PlayWaiting();
		}
		else
			sleep(CTV_ScavengePoint(OrderObject).PauseTime);
		FinishAnim();
	}

	Goto('CheckPauseTimeB');

CheckPauseTimeB:
	dlog("AI-GM : Work, CheckPauseTimeB   :"$Self);

	if ( (PauseTime + CTV_ScavengePoint(OrderObject).PauseTime) < Level.TimeSeconds )
	{
		DestroyLaserEye();
		Goto('StartScavengering');
	}
	else
	{
		Goto('PointPause');
	}

GetScavengerPiece:
	dlog("AI-GM : Work, GetScavengerPiece    :"$Self);

	if ( bCarryingItem )
	{
		PlayThrowAwayObject();
		FinishAnim();
		bCarryingItem = FALSE;
	}

	if ( !FindScavengerPiece() )
	{
		CTV_ScavengePoint(OrderObject).ScavengePieceTag = '';
		Goto('GotToScavengePoint');
	}

	Goto('GrabPiece');

GrabPiece:
	dlog("AI-GM : Work, GrabStartPiece  :"$Self);
	
	Acceleration = Vect(0,0,0);
	bCarryingItem=TRUE;

	DetermineHeightOfPiece();
	DS9_ScavengerProp(CurrentScavengePiece).PullOut();

	elog("AI-GM : Work, GrabPiece - Should not be here   :"$Self);
	Goto('Done');

PieceFloor:
	dlog("AI-GM : Work, PieceFloor   :"$Self);

	if ( CurrentScavengePiece.IsA('DS9_ScavengerPropLong') )
	{
		bShortItem = FALSE;
		PlayScavengeLongFloor();
		FinishAnim();
	}
	else
	{
		bShortItem = TRUE;
		PlayScavengeShortFloor();
		FinishAnim();
	}

	Goto('StartScavengering');

PieceConsole:
	dlog("AI-GM : Work, PieceConsole   :"$Self);

	if ( CurrentScavengePiece.IsA('DS9_ScavengerPropLong') )
	{
		bShortItem = FALSE;
		if ( DS9_ScavengerPropLong(CurrentScavengePiece).bAngled )
		{
			PlayScavengeLongConsoleAngled();
			FinishAnim();
		}
		else
		{
			PlayScavengeLongConsole();
			FinishAnim();
		}
	}
	else
	{
		bShortItem = TRUE;
		if ( DS9_ScavengerPropShort(CurrentScavengePiece).bAngled )
		{
			PlayScavengeShortConsoleAngled();
			FinishAnim();
		}
		else
		{
			PlayScavengeShortConsole();
			FinishAnim();
		}
	}

	Goto('StartScavengering');

PieceWall:
	dlog("AI-GM : Work, StartPieceWall   :"$Self);

	if ( CurrentScavengePiece.IsA('DS9_ScavengerPropLong') )
	{
		bShortItem = FALSE;
		PlayScavengeLongWall();
		FinishAnim();
	}
	else
	{
		bShortItem = TRUE;
		PlayScavengeShortWall();
		FinishAnim();
	}

	Goto('StartScavengering');

Done:
	dlog("AI-GM : Work, Done   :"$Self);

	GotoState('Waiting','Begin');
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
	//	Dying:Landed
	//-----------------------------------------------------------------------------
	event Landed(vector HitNormal)
	{
		GotoState('Dying','Begin');
	}


Begin:
	dlog("AI-GM : Dying, Begin    :"$Self$" Has DIED");

	Disable('Timer');

	SetOwner(None);
	DestroyShield();
	DestroyLaserEye();

	//make sure the pawn stops moving if it's dead or dying
	Acceleration = Vect(0,0,0);

	PositionCorpse();

	if ( bIsCloaked )
	{
		LastDeCloakTime = Level.TimeSeconds;
		CloakDevice.UnCloak();
		bIsCloaked = FALSE;
	}

	SetCollision( false, false, false );

	if ( bWasDisintigrated )
		Goto('Wait');
	else if ( !bHidden )
	{
		CreateBlowAway();
		bhidden=true;
		Goto('FinishedDeath');
	}

	Goto('FinishedDeath');

FinishedDeath:
	dlog("AI-GM : Dying, FinishedDeath    :"$Self);
	
//	if ( Physics != PHYS_Walking )
//		SetPhysics(PHYS_Walking);

	Goto('Wait');

Wait:
	dlog("AI-GM : Dying, Wait    :"$Self$" Has DIED");

	sleep(20);
	if ( CanTracePlayer() )	// don't disappear if the player can still see
		Goto('Wait');
	else
	{
		dlog("AI - Dying, Wait - SetTimer   :"$Self);
		RemoveCorpse();
	}
}



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
