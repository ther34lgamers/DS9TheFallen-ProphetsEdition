
//=============================================================================
//
//	DS9_Bajoran_Fanatic.
//
//=============================================================================

class DS9_Bajoran_Fanatic expands DS9_PawnAI;


//=============================================================================
//
//	Resources
//
//=============================================================================

// Assets
#exec MESH		C3DIMPORT	MESH=BajFanatic			C3DFILE=MODELS\ds9_BajoranFanatic.c3d CHARSCALE=93
#exec MESH		C3DALTMESH	MESH=BajFanatic			ALTMESH=shared.MaleTwo
#exec MESH		C3DALTMESH	MESH=BajFanatic			ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=BajFanatic BONE=Thumb1-L H11=0.996195 H12=-0.087156 H13=0.000000 H21=0.087156 H22=0.996195 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanatic BONE=Thumb1-L R11=-0.051011 R12=0.488217 R13=-0.871230 R21=-0.986203 R22=0.112943 R23=0.121033 R31=0.157489 R32=0.865383 R33=0.475719 R41=-0.054378 R42=1.752635 R43=1.936503 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajFanatic BONE=Thumb2-L H11=-0.965927 H12=0.258819 H13=0.000000 H21=-0.258819 H22=-0.965927 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanatic BONE=Thumb2-L R11=-0.089148 R12=0.968699 R13=-0.231683 R21=-0.705333 R22=0.102838 R23=0.701378 R31=0.703249 R32=0.225940 R33=0.674087 R41=-0.000000 R42=-0.000000 R43=2.452307 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=BajFanatic BONE=Thumb1-R H11=1.000000 H12=0.000000 H13=0.000000 H21=0.000000 H22=1.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=7
#exec MESH C3D_R_BONEADJ MESH=BajFanatic BONE=Thumb1-R R11=0.903318 R12=-0.023912 R13=0.428341 R21=0.013891 R22=0.999568 R23=0.026507 R31=-0.428784 R32=-0.017994 R33=0.903247 R41=-1.802664 R42=-0.065878 R43=1.888236 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajFanatic BONE=Thumb2-R H11=-0.996196 H12=0.087156 H13=0.000000 H21=-0.087156 H22=-0.996196 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanatic BONE=Thumb2-R R11=-0.045818 R12=-0.998281 R13=-0.036575 R21=0.857358 R22=-0.020507 R23=-0.514315 R31=0.512680 R32=-0.054923 R33=0.856821 R41=-0.000000 R42=0.000000 R43=2.452310 RFLAG=4

#exec AUDIO		IMPORT		NAME=BombSound			FILE=sounds\BombTicker.wav

// Animation triggers
#exec MESH NOTIFY MESH=BajFanatic SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=BajFanatic SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=BajFanatic SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=BajFanatic SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=BajFanatic SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=BajFanatic SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=BajFanatic SEQ=MelPnchR			TIME=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=BajFanatic SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=BajFanatic SEQ=MelKickR			TIME=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=BajFanatic SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=BajFanatic SEQ=Bomb				TIME=0.50	FUNCTION=PlayBombSound

#exec MESH NOTIFY MESH=BajFanatic SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanatic SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanatic SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanatic SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanatic SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanatic SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajFanatic SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanatic SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=BajFanatic NAME=FireGunTipLoc			ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=BajFanatic NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=BajFanatic NAME=FireCrchGunTipLoc		ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=BajFanatic NAME=FireRunBGunTipLoc		ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=BajFanatic NAME=FireRunFGunTipLoc		ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=BajFanatic NAME=FireRunLGunTipLoc		ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=BajFanatic NAME=FireRunRGunTipLoc		ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat) int		GunWhipDamage;
var(AI_MeleeCombat) int		GunWhipMomentum;
var(AI_MeleeCombat) int		KickDamage;
var(AI_MeleeCombat) int		KickMomentum;

/*
	1) bInterrogateBajoran - designates that the Fanatic will not attack immediately
	2) Anim1, Anim2, Anim3 - anims to play while Interrogating, defaults to Idle anims
	3) bRandomizeAnims - if set to TRUE, plays the anims randomly, false-plays in order 1..3
	4) NumTimesToPlayAnim1..3 - how many times to play each anim
	5) PauseTime - How long to pause before finishing interrogation behavior
*/
var(AI_Interrogate)	bool	bInterrogateBajoran;
var(AI_Interrogate)	Name	Anim1;
var(AI_Interrogate)	Name	Anim2;
var(AI_Interrogate)	Name	Anim3;
var(AI_Interrogate)	bool	bRandomizeAnims;
var(AI_Interrogate)	int		NumTimesToPlayAnim1;
var(AI_Interrogate)	int		NumTimesToPlayAnim2;
var(AI_Interrogate)	int		NumTimesToPlayAnim3;
var(AI_Interrogate)	float	PauseTime;
var					float	StartInterrogateTime;
var					bool	bCompletedInterrogation;

var					float	ArmedBombTime;
var					sound	BombTickSound;

//=============================================================================
//
//	Function Definitions
//
//=============================================================================


//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Extents.X = 10;
	Extents.Y = 10;
	Extents.Z = 10;

	AltExtents.X = 10;
	AltExtents.Y = 10;
	AltExtents.Z = 10;

	Super.PostBeginPlay();
}


function PlayBombSound()
{
	ArmedBombTime = Level.TimeSeconds;
	PlaySound( BombTickSound, Slot_None, 1.0, false, 2560,, FALSE );
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		Died
//	Purpose:		To handle the death of a Pawn
//	Parameters:		Killer		- the Pawn whom was responsible for the death
//					DamageType	- Type of Damage, ie->'Decapitated'
//					HitLoc		- Location of Hit
//	Date:			5/6/99
//	Version:		2.0
//	NOTE:			Overwritten here to handle suicide state explosion
////////////////////////////////////////////////////////////////////////////////////
function Died(Actor Killer, name damageType, vector HitLocation)
{
	local Actor		Explosion;
		
	if ( Self.IsInState('Suicide') && ArmedBombTime > 0.0 )
		Explosion = Spawn(class'DS9_Bajoran_Fanatic_Fx' ,self,'', Self.Location, Self.Rotation);

	Super.Died( Killer, DamageType, HitLocation );
}


//=====================================================================================================
//				**********************************************************
//										STATES
//				**********************************************************
//=====================================================================================================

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
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

WhatToDo:
	dlog("AI-BF : Acquisition, WhatToDo   :"$Self);

	// calculate the distance, am I too far to figure out what it is
	if ( bInterrogateBajoran && (Enemy.IsA('DS9_Bajoran_Monk') || Enemy.IsA('DS9_Bajoran_Nun')) && !bCompletedInterrogation )
		GotoState('InterrogateBajoran','Begin');

	Goto('LeadPlayer');
}

//*****************************************************************************
//	InterrogateBajoran
//*****************************************************************************
State InterrogateBajoran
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
	//	InterrogateBajoran:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog("AI-BF : Suicide, TakeDamage()  :"$Self);
		AddToActorList2( InstigatedBy, TRUE );
		if ( IsActorAnEnemy( InstigatedBy ) )
		{
			if ( InstigatedBy != Enemy && !bResolute )
				Enemy = Pawn(InstigatedBy);
		}
		NextState = 'Acquisition';
		NextLabel = 'ReadyToAttack';
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	InterrogateBajoran:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( Actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	InterrogateBajoran:DetermineAnimToPlay
	//-----------------------------------------------------------------------------
	function bool DetermineAnimToPlay()
	{
		local bool	bHasAnim1, bHasAnim2, bHasAnim3;
		local int	AnimsAvailToPlay, AnimChoice;
		local Name	AnimToPlay;

		AnimsAvailToPlay = 0;
		bHasAnim1 = FALSE;
		bHasAnim2 = FALSE;
		bHasAnim3 = FALSE;

		if ( Anim1 != '' && (NumTimesToPlayAnim1 > 0) )
			bhasAnim1 = TRUE;
		if ( Anim2 != '' && (NumTimesToPlayAnim2 > 0) )
			bHasAnim2 = TRUE;
		if ( Anim3 != '' && (NumTimesToPlayAnim3 > 0) )
			bHasAnim3 = TRUE;

		if ( bHasAnim1 && (NumTimesToPlayAnim1 > 0) )
			AnimsAvailToPlay++;
		if ( bHasAnim2 && (NumTimesToPlayAnim2 > 0) )
			AnimsAvailToPlay++;
		if ( bHasAnim3 && (NumTimesToPlayAnim3 > 0) )
			AnimsAvailToPlay++;

		AnimChoice = Rand(AnimsAvailToPlay);

		// no anims set up, play idle anim
		if ( !bHasAnim1 && !bHasAnim2 && !bHasAnim3 )
		{
			PlayIdleAgro();
			return(FALSE);
		}
		// randomize the setup anims
		else if ( bRandomizeAnims )
		{
			if ( AnimChoice == 0 )
			{
				NumTimesToPlayAnim1--;
				if ( NumTimesToPlayAnim1 < 0 )
					AnimToPlay = Anim1;
				else
					AnimChoice = 1;	// move it to the next selection then, if unavailable
			}
			if ( AnimChoice == 1 )
			{
				NumTimesToPlayAnim2--;
				if ( NumTimesToPlayAnim2 < 0 )
					AnimToPlay = Anim2;
				else
					AnimChoice = 2;
			}
			if ( AnimChoice == 2 )
			{
				NumTimesToPlayAnim3--;
				if ( NumTimesToPlayAnim3 < 0 )
					AnimToPlay = Anim3;
				else
					AnimChoice = 3;
			}
			if ( AnimChoice == 3 )
			{
				PlayIdleAgro();
				return(FALSE);
			}

			PlayAnim( AnimToPlay, 1.0, 0.1);
			return(TRUE);
		}
		// anims set up, but not randomized
		else
		{
			if ( bHasAnim1 )
			{
				AnimToPlay = Anim1;
				NumTimesToPlayAnim1--;
			}
			else if ( bHasAnim2 )
			{
				AnimToPlay = Anim2;
				NumTimesToPlayAnim2--;
			}
			else if ( bHasAnim3 )
			{
				AnimToPlay = Anim3;
				NumTimesToPlayAnim3--;
			}
			else
			{
				PlayIdleAgro();
				return(FALSE);
			}

			PlayAnim( AnimToPlay, 1.0, 0.1 );
			return(TRUE);
		}
	}

Begin:
	dlog("AI-BF : InterrogateBajoran, Begin   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	TurnToward(Enemy);

	StartInterrogateTime=Level.TimeSeconds;

StartInterrogation:
	dlog("AI-BF : InterrogateBajoran, StartInterrogation    :"$Self);
	
	Acceleration = Vect(0,0,0);

	if ( DetermineAnimToPlay() )
	{
		FinishAnim();
		if ( !ValidEnemy() )
			ChooseNextState();
		TurnToward(Enemy);
		Goto('StartInterrogation');
	}
	else
	{
		FinishAnim();
		if ( !ValidEnemy() )
			ChooseNextState();
		TurnToward(Enemy);
		if ( StartInterrogateTime + FRand() + PauseTime < Level.TimeSeconds )
			Goto('Done');
		else
			Goto('StartInterrogation');
	}

Done:
	dlog("AI-BF : InterrogateBajoran, Done  :"$Self);

	bCompletedInterrogation=TRUE;
	GotoState('Acquisition','ReadyToAttack');

Falling:
	dlog("AI-BF : InterrogateBajoran, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');

}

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

TakenHit:
	dlog("AI-BF : TakenHit, TakenHit");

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

	if ( bElectrocuted )
	{
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.25);
		FinishAnim();
	}

//<NOTE> Old conditional
//	if ( Self.Health < (0.5*Self.Default.Health) && (Orders!=Sniper && Orders!=Grenadier) )

	// latest conditions to trigger suicide behavior
	if ( ValidEnemy() )	// still need a valid enemy
	if ( Health < 12 )  // near death?
	if ( Orders != HardGuard ) // am I set to guard
	if ( !bIsGuarding )	// am I guarding
	if ( Orders != Sniper ) // am I a sniper
	if ( Orders != Grenadier ) // am I a grenadier
	if ( CanTraceEnemy() ) // can I see the enemy
	if ( (VSize(Enemy.Location - Self.Location) < 512) && (VSize(Enemy.Location-Self.Location) > (2*MeleeRange)) ) // am I too far or too close?
	{
		GotoState('Suicide','Begin');
	}

//	Acceleration = OldAcceleration;
	GotoState(NextState, NextLabel);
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

Done:
	dlog("AI-BF : ContinueAttacking, Done  :"$Self);

//<NOTE> Old conditional
//	if ( (Health < (0.5*Self.Default.Health)) && ((Orders!=HardGuard) && (!bIsGuarding)) && Orders!=Sniper && Orders!=Grenadier)

	// latest conditions to trigger suicide behavior
	if ( ValidEnemy() )	// still need a valid enemy
	if ( Health < 12 )  // near death?
	if ( Orders != HardGuard ) // am I set to guard
	if ( !bIsGuarding )	// am I guarding
	if ( Orders != Sniper ) // am I a sniper
	if ( Orders != Grenadier ) // am I a grenadier
	if ( CanTraceEnemy() ) // can I see the enemy
	if ( (VSize(Enemy.Location - Self.Location) < 512) && (VSize(Enemy.Location-Self.Location) > (2*MeleeRange)) ) // am I too far or too close?
	{
		RunAwayHealth = 0;				// make sure they only run away once =)
		GotoState('Suicide','Begin');
	}

	ChooseAttackStyle();
}

//*****************************************************************************
//	Suicide
//*****************************************************************************
State Suicide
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
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Suicide:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		// set running speed, give a little extra since it's a suicide run
		GroundSpeed = SetGroundSpeed * (RunningSpeed + 0.1);
		Disable('Timer');
		Disable('Tick');
		ArmedBombTime = 0.0;
	}

	//-----------------------------------------------------------------------------
	//	Suicide:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
	}

	//-----------------------------------------------------------------------------
	//	Suicide:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		if ( !ValidEnemy() || !ActorReachable(Enemy) )
		{
			Disable('Timer');
			GotoState('Suicide','StopDirectCharge');
		}
	}

	//-----------------------------------------------------------------------------
	//	Suicide:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		slog("AI : Suicide, Tick()   :"$Self);
		
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( !ValidEnemy() )
			return;

		if ( ArmedBombTime != 0.0 )
			if ( ArmedBombTime + 2.0 < Level.TimeSeconds )
			{
				GotoState('Suicide','Explode');
				return;
			}

		if ( IsInDetonationRange() )
		{
			Disable('Tick');
			Disable('Timer');
			GotoState('Suicide','Lunge');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Suicide:HitWall
	//-----------------------------------------------------------------------------
	function HitWall(vector HitNormal, actor Wall)
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
		{
			if ( ArmedBombTime > 0.0 )
			{
				GotoState('Suicide','Explode');
				return;
			}
			else
				return;
		}

		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( Wall.IsA('DS9_ForceField_Mover') )
			{
				BlockingField = Wall;
				bBlockedByForceField = TRUE;
				GotoState('Suicide','Explode');
				return;
			}
			else if ( SpecialPause > 0.0 )
				Acceleration = vect(0,0,0);
			GotoState('Suicide', 'Moving');
			return;
		}
		else
		{
			Focus = Destination;
			bCanJump = FALSE;
			if (PickWallAdjust() && PointReachable(Destination) )
			{
				Disable('Falling');
				Disable('Landed');
				Disable('HitWall');
				GotoState('Suicide', 'AdjustFromWall');
			}
			else
			{
				Disable('HitWall');
				GotoState('Suicide','Navigate');
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	Suicide:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy )
		{
			Disable('Bump');
			GotoState('Suicide','Explode');
			return;
		}
		else if ( Other.IsA('Pawn') )
		{
			AddToActorList2( Other, FALSE );
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			dlog("AI-BF : Suicide, Bump()  - Going to Wait  :"$Self);
			GotoState('Suicide','NoRoute');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Suicide:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( Actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Suicide:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog("AI-BF : Suicide, TakeDamage()  InstigatedBy ="$InstigatedBy$"  :"$Self);

		if ( InstigatedBy == Self )
			return;

		if (( Damage >= 12 || Health < 0 ) && (ArmedBombTime > 0.0) )
			GotoState('Suicide','Explode');
		else 
		{
			Health -= Damage;
			if ( Health < 0 )
			{
				if ( ArmedBombTime > 0.0 )
					CreateExplosion();
				Died( InstigatedBy, DamageType, HitLocation );
				GotoState('Dying','Begin');
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	Suicide:Falling
	//-----------------------------------------------------------------------------
	function Falling()
	{
//		StartFallTime = Level.TimeSeconds;
//		GotoState('Suicide','Falling');
	}

	//-----------------------------------------------------------------------------
	//	Suicide:Landed
	//-----------------------------------------------------------------------------
	function Landed( vector HitNormal )
	{
//		GotoState('Suicide','Landed');
	}

	//-----------------------------------------------------------------------------
	//	Suicide:CreateExplosion
	//-----------------------------------------------------------------------------
	function CreateExplosion()
	{
		local Actor		Explosion;
		
		Explosion = Spawn(class'DS9_Bajoran_Fanatic_Fx' ,self,'', Self.Location, Self.Rotation);
	}

	//-----------------------------------------------------------------------------
	//	Suicide:AddLungeVelocity
	//-----------------------------------------------------------------------------
	function AddLungeVelocity()
	{
		local vector LungeVel;

		LungeVel.X = 0;
		LungeVel.Y = 0;
		if ( VSize(Velocity) < (minJumpVelocityMod*SetGroundSpeed) )
		{
			LungeVel = Vector(Rotation) * ( minJumpVelocityMod*SetGroundSpeed );
		}
		LungeVel.Z = 25;

		AddVelocity(LungeVel);
	}

	//-----------------------------------------------------------------------------
	//	Suicide:IsInDetonationRange
	//-----------------------------------------------------------------------------
	function bool IsInDetonationRange()
	{
		if ( VSize(Enemy.Location - Self.Location) < 256 )
			return(TRUE);
		else
			return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Suicide:PlayRunning
	//-----------------------------------------------------------------------------
	function PlayRunning()
	{
		LoopAnim('SuicideRun', 1.0, 0.1);
	}

	//-----------------------------------------------------------------------------
	//	Suicide:PlaySuicide
	//-----------------------------------------------------------------------------
	function PlaySuicide()
	{
		PlayAnim('SuicideLunge', 1.0, 0.1);
	}

	//-----------------------------------------------------------------------------
	//	Suicide:PlayArmBomb
	//-----------------------------------------------------------------------------
	function PlayArmBomb()
	{
		PlayAnim('Bomb', 1.0, 0.1);
	}

Begin:
	dlog("AI : Suicide, Begin   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();
	
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);

	Goto('CanICharge');

CanICharge:
	dlog("AI : Suicide, CanICharge  :"$Self);

	bCanJump = FALSE;
	if ( ActorReachable(Enemy) )
	{
		bCanJump = TRUE;
		sleep(0.01);
		Goto('StartDirectCharge');
	}
	else
	{
		bCanJump = TRUE;
		Goto('Navigate');
	}

StartDirectCharge:
	dlog("AI : Suicide, StartDirectCharge   :"$Self);

	PlayArmBomb();
	FinishAnim();

//	ArmedBombTime = Level.TimeSeconds;
	Enable('Tick');
	Enable('Timer');
	SetTimer(0.3, TRUE);

	Goto('DirectCharge');

DirectCharge:
	dlog("AI : Suicide, DirectCharge   :"$Self);

	PlayRunning();
	MoveToward(Enemy);

	Goto('Explode');

StopDirectCharge:
	dlog("AI : Suicide, StopDirectCharge    :"$Self);

	Goto('Navigate');

Navigate:
	dlog("AI : Suicide, Navigate   :"$Self);

	Disable('Timer');
	sleep(0.01);
	if ( !FindReachableNodeNearActor5(Enemy) )
	{	
		// not directly reachable, and a node near the enemy can not be found, go back to attacking
		slog("AI-BF : Suicide, Navigate - Can't get near the enemy, going back to attacking  :"$Self);
		if ( ArmedBombTime == 0.0 )
			Goto('NoRoute');
		else
		{
			sleep(0.01);
			OrderObject = Enemy;
			if ( GetDestination() )
			{
				sleep(0.01);
				SetMoveTarget();
				Goto('DetermineRoute');
			}
		}
	}
	else
		Goto('DetermineRoute');

DetermineRoute:
	dlog("AI : Suicide, DetermineRoute   :"$Self);

	Disable('Timer');
	sleep(0.01);
	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = OrderObject.Location;
		DupMoveTarget = OrderObject;
		if ( ArmedBombTime == 0.0 )
		{
			Acceleration = Vect(0,0,0);
			PlayArmBomb();
			FinishAnim();
		}
		Enable('Tick');
		Goto('Moving');
	}
	else 
	{
		sleep(0.01);
		if ( GetDestination() )
		{
			if ( ArmedBombTime == 0.0 )
			{
				Acceleration = Vect(0,0,0);
				PlayArmBomb();
				FinishAnim();
			}
			Enable('Tick');
			Goto('Moving');
		}
		else
		{
			Disable('Tick');
			Disable('Timer');
			Goto('NoRoute');
		}
	}

Moving:
	dlog("AI : Suicide, Moving  :"$Self);

	Enable('HitWall');
	PlayRunning();
	MoveToward(MoveTarget);

	Goto('CheckRoute');

CheckRoute:
	dlog("AI-BF : Suicide, CheckRoute   :"$Self);

//	Keep Going until in range.....
	if ( MoveTarget == OrderObject )
		Goto('GotThere');
	else
		Goto('Navigate');

GotThere:
	dlog("AI : Suicide, GotThere   :"$Self);

	if ( IsInDetonationRange() )
		Goto('Explode');
	else
		Goto('Navigate');

Lunge:
	dlog("AI : Suicide, Lunge   :"$Self);

	Disable('Tick');
	Disable('MayFall');
	Disable('Falling');
	Disable('Landed');

	if ( VSize(Velocity) < 50 )
		Goto('Explode');

	AddLungeVelocity();	

	PlaySuicide();
	FinishAnim();

	Goto('Explode');

Explode:
	dlog("AI : Suicide, Explode   :"$Self);

	Disable('Bump');

	CreateExplosion();

	GotoState('Dying','Begin');

NoRoute:
	dlog("AI : Suicide, NoRoute   :"$Self);

	// never armed bomb, so going back to attacking - here because there is no route
	if ( ArmedBombTime == 0.0 )
		ChooseAttackStyle();

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	OrderObject = Enemy;
	if ( ActorReachable(Enemy) || GetDestination() )
	{
		Goto('Navigate');
	}
	else
	{
		PlayIdleAgro();
		FinishAnim();
		Goto('NoRoute');
	}

StartJump:
	dlog("AI-BF : Suicide, StartJump   :"$Self);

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
	dlog("AI-BF : Suicide, Jumped   :"$Self);

	PlayInAir();
Falling:
	WaitForLanding();
	
	Goto('Landed');
	
Landed:
	dlog("AI-BF : Suicide, Landed   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	GotoState('ContinueAttacking', 'Done');

AdjustFromWall:
	dlog("AI-BF : Suicide, AdjustFromWall  "$Self);

	StrafeTo(Destination, Focus);
	MoveTarget = DupMoveTarget;

	Enable('HitWall');
	Enable('Falling');
	Enable('Landed');
	bCanJump = TRUE;

	Goto('Navigate');
}



////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineProjectileExtents
//	Purpose:		Global way of handling which type of firing the NPC will do (ie-> alt fire or reg)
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
	local vector	WeaponTipLocation;
	local rotator	tRotation;
	local Actor		Beam;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
	Beam = Spawn(RangedProjectile ,self,'',WeaponTipLocation, Rotator(FireVector));
	if ( Beam != None )
	{
		DS9_BajoranPhaserFX(Beam).AutoStopFireTimeForAiPawn=Level.TimeSeconds+0.05;
		DS9_BajoranPhaserFX(Beam).PlayDummySound(1.0, 2048);
	}
}

//=============================================================================
//	SideStepAttack
//=============================================================================
function FireWeaponSideStep()
{
	local Vector	Temp;
	local Float		Ang;
	
	if ( Self.IsInState('Frozen') )
		return;

	// make sure that this is not a crazy shot
	Ang = Normal(Vector(Self.Rotation)) dot Normal(Enemy.Location - Self.Location);

	if ( Ang < 0.9 )
		return;

	// replot firing vector
	if ( !CanFireAtEnemy(FIRE_Shoulder,,DetermineProjectileExtents()) )
		return;

	FireProjectile( temp );
}


//=============================================================================
//	ShoulderAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeaponFromShoulder()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot firing vector
	CanFireAtEnemy(FIRE_Shoulder,,DetermineProjectileExtents());

	FireProjectile( temp );
}

//=============================================================================
//	StandingAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeapon()
{
	local Vector Temp;
	local Actor	 Target;

	if ( Self.IsInState('Frozen') )
		return;

	if ( bShootSpecial )
		Target = SpecialTarget;
	else
		Target = Enemy;

	// replot firing vector
	CanFireAtEnemy(FIRE_Waist, Target, DetermineProjectileExtents());

	FireProjectile( temp );
}

//=============================================================================
//	CrouchAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeaponCrouch()
{
	local Vector Temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot the firing vector
	CanFireAtEnemy(FIRE_Crouch,,DetermineProjectileExtents());

	FireProjectile( temp );
}


//=============================================================================
//	GrenadeAttack
//=============================================================================
function ThrowGrenade()
{
	local vector ProjStart, HandLocation;
	local Rotator Rotation;

	if ( Self.IsInState('Frozen') )
		return;

	LastGrenadeTime = Level.TimeSeconds;

	// can't throw a grenade if there are none
	if ( numGrenades <= 0 || bThreatening )
	{
		slog("AI : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
		return;
	}
	else
		numGrenades--;

	if ( numGrenades <=	0 )	// safety check
		numGrenades = 0;

	C3DGetAttachPtCoords( 'GrenadePoint', HandLocation, Rotation );
	spawn(class'DS9_PhaseGrenade' ,self,'', HandLocation+((CollisionRadius+10)*Vector(Rotation)), Self.Rotation);

}


//=============================================================================
//	MeleeAttack
//=============================================================================
function MissedEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();

	if ( MeleeProjectile2 != None )
		CTV_MeleeProjectile(MeleeProjectile2).Miss();
}

function PlayMeleeAttack(optional int AttackType)
{
	if ( Enemy.IsA('PlayerPawn') && PlayerPawn(Enemy).bIsCrouching )
		PlayMeleeKick();
	else
		PlayMeleeGunButt();
}

function Kick()
{
	local Rotator	Rotation;
	local vector	ProjStart;

	C3DGetAttachPtCoords( 'KickPoint', ProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'KickPoint';
	CTV_MeleeProjectile(MeleeProjectile).DamType = 'Kicked';
	CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = KickDamage;
	CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = KickMomentum;
	CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
}

function GunWhip()
{
	local Rotator	Rotation;
	local Vector	ProjStart;
	local Rotator	secRotation;
	local Vector	secProjStart;
	
	C3DGetAttachPtCoords( 'GunWhipPoint', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'GunTip', secProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'GunWhipPoint';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Bashed';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'',secProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'GunTip';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Bashed';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}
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
