

//=============================================================================
//
//	DS9_FriendlyAI
//
//=============================================================================

class DS9_FriendlyAI expands CTV_AiPawn;


//=============================================================================
//
//	Resources
//
//=============================================================================

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
var							bool					bStartedUp;			// if pawn ran through startup code successfully

var(AI_Startup)				bool					bAlarmed;			// if pawn starts out with weapon armed

var(AI_MeleeAttack)			bool					bHasMeleeAttack;	// if pawn has a melee attack

var							bool					bHasPhaser;			// if pawn has a phaser
var							bool					bPhaserArmed;		// if the phaser is in the pawns hand

var(AI_Startup)				bool					bHasTricorder;		// if pawn has a tricorder, or similiar device
var							Actor					TriCorder;
var							bool					bScaning;			// if the tricorder is in the pawns hand

var							float					HoldStartTime;		// time pawn started hold state
var							float					HoldTime;			// time pawn should remain in hold state

var							Actor					DropItem;

var							NavigationPoint			LastRoamPoint;		// last point reached when roaming
var							NavigationPoint			PrevLastRoamPoint;	// prior to last point reached when roaming

//=============================================================================
//
//	Function Definitions
//
//=============================================================================
function PlayMeleeAttack( optional int AttackType )
{
	PlayMeleeKick();
}
function TweenToFighter(float tweentime)
{
	if ( bHasPhaser && bPhaserArmed )
		TweenAnim('IdlePhaser', tweentime);
	else if ( bAlarmed )
		TweenAnim('BaseReady', tweenTime);
	else
		TweenAnim('BaseRelax', tweentime);
}
function TweenToWaiting(float tweentime)
{
	TweenAnim('BaseRelax', tweentime);
}
function PlayAlertedAnim()
{
	if ( bHasPhaser && bPhaserArmed )
		PlayAnim('IdlePhaser',1.0, 0.05);
	else if ( bAlarmed )
		PlayAnim('BaseReady', 1.0, 0.05);
	else
		PlayAnim('BaseRelax',1.0, 0.05);
}
function LoopAgroWalk()
{
	if (bHasPhaser && bPhaserArmed)
		LoopAnim('WalkPhaserF', 1.5, 0.1, );
	else
		LoopAnim('WalkF', 1.2, 0.1, 0.8);
}
function PlayWalking()
{
	if (bHasPhaser && bPhaserArmed)
		LoopAnim('WalkPhaserF', 1.2, 0.1, 0.8);
	else
		LoopAnim('WalkF', 1.2, 0.1, 0.8);
}
function PlayWalkingBackwards()
{
	if (bHasPhaser && bPhaserArmed)
		LoopAnim('WalkPhaserB', 1.2, 0.1, );
	else
		LoopAnim('WalkB', 1.2, 0.1, );
}
function PlayFireWeapon()
{
	PlayAnim('FirePhaser', 1.0, 0.1);
}
function PlayWaitingAgro()
{
	PlayIdleAgro();
}
function PlayIdleAgro()
{
	local float Chance;

	Chance = FRand();

	if ( Chance < 0.80 )
		PlayIdleAgro1();
	else
		PlayIdleAgroLook();
}
function PlayIdleAgro1()
{
	if (bHasPhaser && bPhaserArmed)
		PlayAnim('IdlePhaser', 2.0, 0.1);
	else
		PlayAnim('Idle1', 1.0, 0.1);
}
function PlayIdleAgroLook()
{
	if (bHasPhaser && bPhaserArmed)
		PlayAnim('IdlePhaserLook', 1.0, 0.1);
	else
	{
		if ( Frand() < 0.5 )
			PlayAnim('IdleLookL', 1.5, 0.1);
		else
			PlayAnim('IdleLookR', 1.5, 0.1);
	}
}
function PlayTricorderScan()
{
	local float temp;

	temp = FRand();

	if ( temp < 0.25 )
		PlayTricorderLoop();
	else if ( temp < 0.5 )
		PlayTricorderScanRight();
	else if ( temp < 0.75 )
		PlayTricorderScanLeft();
	else
		PlayTricorderIdle();
}

function PlayTricorderScanSound()
{
    if(Tricorder != None && TriCorder.IsA('DS9_Tricorder_Actor') )
        DS9_Tricorder_Actor(Tricorder).TempScan(2.2);
}

function PlayTricorderLoop()
{
	PlayAnim('TricorderScanLoop', 1.3, 0.3 );
}

function PlayTricorderScanRight()
{
	PlayAnim('TricorderScan1', 1.3, 0.3 );
}

function PlayTricorderScanLeft()
{
	PlayAnim('TricorderScan2', 1.3, 0.3 );
}

function PlayTricorderIdle()
{
	PlayAnim('TricorderIdle', 1.3, 0.3 );
}

function PlayTricorderGet()
{
	PlayAnim('TricorderGet', 1.3, 0.3 );
}

function PlayTricorderHide()
{
	PlayAnim('TricorderHide', 1.3, 0.3 );
}

function PlayGiveCard()
{
	DLG_Event( "GPI" ); // give player item
	PlayAnim('ActivateCard', 2.0, 0.2);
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
function PlayCowerCrouchToStand()
{
	PlayAnim('Surrender', 1.5, 0.1 );
	bAnimReversed = TRUE;
	AnimFrame = 1.0;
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
	PlayAnim('SurrenderIdle', 1.0, 0.2);
}

function PlaySurrenderIdleLook()
{
	PlayAnim('SurrenderIdleLook', 1.0, 0.2);
}

function PlaySurrenderTurnR()
{
	PlayAnim('SurrenderTurnR', 2.0, 0.2);
}

function PlaySurrenderTurnL()
{
	PlayAnim('SurrenderTurnL', 2.0, 0.2);
}

function LoopRunning()
{
	LoopAnim('RunF', 0.8, 0.2 );
}

function PlayBigHitBackUp()
{
	PlayAnim('BlownUF', 1.35, 0.05);
}
function PlayBigHitForwardUp()
{
	PlayAnim('BlownUB', 1.35, 0.05);
}
function PlayBlownBack()
{
	PlayAnim('BlownF', 1.3, 0.05);
}
function PlayBlownForward()
{
	PlayAnim('BlownB', 1.3, 0.05);
}

//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Extents.X = 1.0;
	Extents.Y = 1.0;
	Extents.Z = 1.0;
	Super.PostBeginPlay();

	if ( bHasPhaser )
	{
		Phaser = None;
		CreatePhaser();
		if ( Phaser == None )	// if unable to create phaser, Disable that behavior
			bHasPhaser = FALSE;
	}

	if ( bHasTricorder )
	{
		Tricorder = None;
		CreateTricorder();
		if ( Tricorder == None )	// if unable to create tricorder, Disable that behavior
			bHasTricorder = FALSE;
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
			InvenInHand.SetCollision(false, false, false);
			InvenInHand.C3DAttach( Self, 'LPalm', 'Center' );
		}
		else
			elog("AI-F : Unable to create "$DropWhenKilled$"   :"$Self);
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
	GotoState('GiveInventory','WaitForCardGrab');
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
	if ( TriCorder != None )
	{
		TriCorder.C3DDetach( Self );
		TriCorder.Destroy();
		TriCorder = None;
	}

	if ( Phaser != None )
	{
		Phaser.C3DDetach( Self );
		Phaser.Destroy();
		Phaser = None;
	}

	Super.Destroyed();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreatePhaser
//	Purpose:		Creates the Phaser for the pawns which have them
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CreatePhaser()
{
	if ( Phaser == None )
	{
		Phaser = spawn( class'DS9_MaleEnsignPhaser',self,'', Self.Location, Self.Rotation);
		if ( Phaser == None )
			elog("AI-F :  ArmPhaser, CreatePhaser()  Failed to create Phaser     "$Self);
		else
		{
			// put phaser on belt
			Phaser.C3DDetach( Self );
			Phaser.C3DAttach( Self, 'BeltClip', 'BeltAttach');
			bPhaserArmed = FALSE;
		}
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CreateTricorder
//	Purpose:		Creates the Tricorder for the pawns which have them
//	Parameters:		none
//	Date:			8/10/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function CreateTricorder()
{
	if ( TriCorder == None )
	{
		TriCorder = spawn( class'DS9_TriCorder_Actor',self,'', Self.Location, Self.Rotation);
		if ( TriCorder == None )
			elog("AI-F :  Work, CreateTricorder()  Failed to create Tricorder     "$Self);
		else
		{
			// put Tricorder on Belt
			Tricorder.C3DDetach( Self );
			Tricorder.C3DAttach( Self, 'BeltClip', 'BeltAttach' );
			bScaning = FALSE;
		}
	}

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		Killed
//	Purpose:		Notifies pawn of anothers death
//	Parameters:		Killer		- the Pawn whom was responsible for the death
//					DamageType	- Type of Damage, ie->'Decapitated'
//	Date:			9/18/00
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function Killed( Actor Killer, Pawn Other, Name DamageType )
{
	if ( Self.Health <= 0 )
		return;

	if ( Other == Enemy && !IsInState('Dying') && !IsInState('Dead') )
		ChooseNextState();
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

//	PlaySound(DeathSound, Slot_Talk, 0.75 );
	PlayDying(DamageType, HitLocation);

}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanTakeDamage
//	Purpose:		Determines if the pawn can be damaged by the damagetype and the instigator
//	Parameters:		DamageType ,  what type of damage
//					InstigatedBy, who caused the damage
//	Return Val:		bool, yah or nay
//	Date:			10/28/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanTakeDamage( Name DamageType, Actor InstigatedBy )
{
	if ( InstigatedBy.IsA('PlayerPawn') && Self.bFriend )
		return(FALSE);
	else
		return(TRUE);
}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineProjectileExtents
//	Purpose:		Gets the projectile extents
//	Parameters:		none
//	Return Val:		vector, the extents of the projectile
//	Date:			10/29/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function vector DetermineProjectileExtents()
{
	return( Extents );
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

	Phaser.C3DGetAttachPtCoords( 'FirePoint', tGunTipLocation, tRotation );

	return(tGunTipLocation);
}


function FirePhaser()
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;

	lastFireTime = Level.TimeSeconds;
	
	CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents());

	Phaser.C3DGetAttachPtCoords( 'FirePoint', WeaponTipLocation, tRotation );
	
	Spawn(class'DS9_MaleEnsignPhaserFX', self,'', WeaponTipLocation, Rotator(FireVector));
}



//=====================================================================================================
//				**********************************************************
//								AWARNESS FUNCTIONS
//				**********************************************************
//=====================================================================================================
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

	slog("AI-F : HearNoise() - Instigator="$Instigator$"   Instigator.Owner="$Instigator.Owner);
	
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
			slog("AI-F : HearNoise() - StimWeapon");
    	    SearchObject = Instigator.Owner;
			if ( IsActorAnEnemy(SearchObject) )
				GotoState('Searching','Begin');
			return;
		}
		else
		{
			slog("AI-F : HearNoise() - StimWeapon, InView");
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
			slog("AI-F : HearNoise() - StimProjectile");

            if(Instigator.Owner.IsA('DS9_Weapon') && Instigator.Owner.Owner != None)
    			SearchObject = Instigator.Owner.Owner;
            else
	    		SearchObject = Instigator.Owner;
			if ( IsActorAnEnemy(SearchObject) )
				GotoState('Searching','Begin');
			return;
		}
		else
		{
			slog("AI-F : HearNoise() - StimProjectile, InView");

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
		// friendlies are not alerted to sounds created by the player, as per Rich
		return;
	}
	else if ( Instigator.IsA('Effect') )
	{
		if ( Instigator.Owner == None )
			return;
		slog("AI-F : HearNoise() - StimExplosion");
		AddStimulus(STIM_Explosion);
		SearchObject = Instigator.Owner;
		GotoState('Searching','Begin');
		return;
	}
	else
	{
		slog("AI-F : HearNoise() - UnKnown");
		AddStimulus(STIM_Sound);
//		SearchObject = Instigator.Owner;
//		GotoState('Searching','Begin');
		return;
	}

}


////////////////////////////////////////////////////////////////////////////////////
//	Function:		IsActorAnEnemy
//	Purpose:		Checks to see if it is a valid enemy
//	Parameters:		Actor, the potential enemy
//	Return Val:		bool
//	Date:			7/6/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool IsActorAnEnemy( Actor PotentialEnemy )
{
	slog("AI-F : IsActorAnEnemy()  PotentialEnemy = "$PotentialEnemy$"   :"$Self);

	if ( PotentialEnemy == None || PotentialEnemy == Self || (PotentialEnemy.IsA('Pawn') && (Pawn(PotentialEnemy).Health<=0 || Pawn(PotentialEnemy).bHiddenFromAI)) )
		return(FALSE);

	if ( PotentialEnemy.IsA('PlayerPawn') )
	{
		if ( bCanAttackPlayer && !bInterrogates )
		{
			slog("AI-F : IsActorAnEnemy() - player & bCanAttackPlayer = "$bCanAttackPlayer);
			return(TRUE);
		}
		else if (( bFollowPlayer || bLeadPlayer ) && ( !bIsFollowing && !bIsLeading ) )
		{
			slog("AI-F : IsActorAnEnemy() - Player && bFollowPlayer || bLeadPlayer    :"$Self);
			return(TRUE);
		}
		else if ( DropWhenKilled != None )
		{
			slog("AI-F : IsActorAnEnemy() - Player & Carrying Item for player     :"$Self);
			return(TRUE);
		}
		else if ( !bCanAttackPlayer && bAlarmRunner )
		{
			slog("AI-F : IsActorAnEnemy() - Player and I'm an alarm runner   :"$Self);
			return(TRUE);
		}
		else
		{
			slog("AI-F : IsActorAnEnemy() - Passed player checks...returning false    :"$Self);
			return(FALSE);
		}
	}
	
	if ( PotentialEnemy.IsA('Pawn') )
	{
		if ( PotentialEnemy.Tag == Self.HatedTag )
		{
			slog("AI-F : IsActorAnEnemy() - HatedTag matches objects tag ("$PotentialEnemy$")  :"$Self);
			return(TRUE);
		}
	}
	
	if ( PotentialEnemy.IsA('CTV_AiPawn') )
	{
		if ( PotentialEnemy.Class == Hated )
		{
			slog("AI-F : IsActorAnEnemy() - Hated = "$Hated);
			return(TRUE);
		}
		
		if ( CTVE_Pawn(PotentialEnemy).RaceType != RaceType )
		{
			slog("AI-F : IsActorAnEnemy() - RaceType != Self.RaceType  :"$Self );
			return(TRUE);
		}
	}

	
	if ( PotentialEnemy.IsA('DS9_CreatureAI') && bCanAttackCreatures )
	{
		if ( bCanAttackCreatures )
		{
			slog("AI-F : IsActorAnEnemy() - creature & bCanAttackCreatures = "$bCanAttackCreatures);
			return(TRUE);
		}
	}

	return(FALSE);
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

	foreach ListActors( class'actor', A, aLE, self )
	{
		bIsThereAnEnemy = FALSE;
		
		if ( aLE.Item != None )
		{
			if ( IsActorAnEnemy(aLE.Item) )
			{
				if ( aLE.Item.IsA('PlayerPawn') )
				{
					AddStimulus(STIM_Player);
				}
				else if ( aLE.Item.Class == Hated || aLE.Item.Tag == HatedTag )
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
				AddToEnemyList(aLE.Item);					// add enemy to my enemy list
				Pawn(aLE.Item).AddToEnemyList(Self);		// add myself to enemies enemy list
			}
		}
	}
	
	return(bEnemyFound);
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

	bIsThereAnEnemy = FALSE;

	if ( AwarenessRadiusTime + AwarenessCheckTime + FRand() < Level.TimeSeconds )
	{
		AwarenessRadiusTime = Level.TimeSeconds;
		Next = Level.PawnList;
		
		While( Next!= None )
		{
			if ( Next != Self )
			if ( IsActorAnEnemy(Next) && (VSize(Next.Location - Self.Location) < AwarenessRadius) )
			if ( !Next.IsA('CTVE_PlayerPawn') || CTVE_PlayerPawn(Next).bSneak == 0 ) // Don't notice the player if he's sneaking about
			if ( CanSeeActor(Next) ) // Only add it if there's a line of sight to enemy
			{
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
					EnemyList[x].Priority = 1;
				else if ( EnemyList[x].numTimesHitMe == 1 )
					EnemyList[x].Priority = 1;
				else
					EnemyList[x].Priority = 1;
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
		slog("AI-F : ChooseEnemy() : EnemyList["$x$"].Item == "$EnemyList[x].Item$"  priority ="$EnemyList[x].Priority$"   :"$Self);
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
		slog("AI-F : ChooseEnemy(), could not find an enemy in the enemy list");
		return(FALSE);
	}
	else
	{
		Enemy = Pawn(EnemyList[slot].Item);
		slog("AI-F : ChooseEnemy(), set "$Enemy$" as the enemy  :"$Self);
		return(TRUE);
	}
		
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

	IsThereAnEnemy();
	CheckAwarenessRadius();

	// check for enemies
	if ( bEnemyFound )
	{
		bEnemyFound = FALSE;
		//prioritize enemy list, incase there are more than one enemy
		PrioritizeEnemyList();
		
		// choose the best enemy
		if ( !ChooseEnemy() )
		{
			// something went wrong, ChooseEnemy cannot find an enemy in the Enemy List
			elog("AI-F : CheckEnvironment(),  Choose Enemy Cannot find an Enemy in the enemy list  :"$Self);
			for ( x = 0; x < 10; x++ )
			{
				elog("AI-F : CheckEnvironment(), EnemyList[x].Item = "$EnemyList[x].Item);
			}
			return;
		}
		if ( bIsFollowing || bIsLeading )
		{
			NextState = 'Acquisition';
			NextLabel = 'ReadyToAttack';
		}
		GotoState( NextState, NextLabel );
	}
}


//=====================================================================================================
//				**********************************************************
//								STATE FUNCTIONS
//				**********************************************************
//=====================================================================================================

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

	if ( Health <= 0 )
	{
		GotoState('Dying','Begin');
		return;
	}

	if ( bHidden )
		bHidden = FALSE;

	if ( Enemy != None )
		RemoveFromEnemyList(Enemy);

	if ( bHasPhaser && bPhaserArmed )
	{
		NextState = 'ArmPhaser';
		NextLabel = 'Done';
		GotoState('ArmPhaser','PutAwayPhaser');
		return;
	}

	bIsAttacking = FALSE;			// the pawn is not attacking if it is here
	bIsUnderOrders = FALSE;			// the pawn is no longer under the leaders orders if it is returning to it's normal duties
	Enemy = None;					// there is no longer an enemy
	StimLevel = 0;					// reset the stim level
	bInformed = FALSE;				// reset help calls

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
			Case BangOnWindows:
				toState = 'BangOnWindows';
				break;
			Case NoOrders:
			default :
				toState = 'Work';
		}

		GotoState(toState, toLabel);
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseAttackStyle
//	Purpose:		Choose's How Pawn Attacks
//	Parameters:		None
//	Return Val:		None
//	Date:			7/6/00
//	Version:		2.0
////////////////////////////////////////////////////////////////////////////////////
function ChooseAttackStyle()
{
	GotoState('Attack','Begin');
}


//=====================================================================================================
//				**********************************************************
//										STATES
//				**********************************************************
//=====================================================================================================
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
	dlog("AI-F : StartupAI2, Begin  :"$Self);

	TweenToFighter(0.01);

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
	else if ( bAlarmed && bHasPhaser )
	{
		GotoState('ArmPhaser','Begin');
	}
	else
	{
		ChooseNextState();
	}

}


//*******************************************************************************
//	Stasis
//*******************************************************************************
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
	//	Stasis:Trigger
	//-----------------------------------------------------------------------------
	function Trigger( actor Other, pawn EventInstigator )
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

	//-----------------------------------------------------------------------------
	//	Stasis:HearNoise
	//-----------------------------------------------------------------------------
	function HearNoise( float Loudness, actor Instigator )
	{
		ChooseNextState();
	}

}

//=====================================================================================================
//				**********************************************************
//									GENERAL STATES
//				**********************************************************
//=====================================================================================================
//*******************************************************************************
//	Work
//*******************************************************************************
State Work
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
	//	Work:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * WalkingSpeed;

		// safety check to see if it has something to work with
		if ( !bHasTricorder )
			GotoState('Waiting','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Work:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
		GroundSpeed = SetGroundSpeed;
		bCanJump = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Work:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );

		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

	//-----------------------------------------------------------------------------
	//	Work:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanJump = FALSE;		
	}

	//-----------------------------------------------------------------------------
	//	Work:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
			GotoState('Work','Bumped');
		else
			Super.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	Work:FindPathNodes
	//-----------------------------------------------------------------------------
	function NavigationPoint FindPathNodes()
	{
		local NavigationPoint	NavP;
		local NavigationPoint	nPoints[10];
		local int				NavCount;
		local int				x;

		NavCount = 0;
		bCanJump = FALSE;
//		ForEach RadiusActors( class'NavigationPoint', NavP, Self.SightRadius, Self.Location )
		foreach RadiusPathNodes( class'NavigationPoint', NavP, Self.SightRadius, Self.Location )
		{
			if ( ActorReachable(NavP) && (Navp != LastRoamPoint) && (NavP != PrevLastRoamPoint) && (!NavP.Region.Zone.bWaterZone) )
			{
				nPoints[NavCount] = NavP;
				NavCount++;
			}

			if ( NavCount >= 10 )
				break;
		}

		bCanJump = TRUE;

		if ( NavCount == 0 )
		{
			slog("AI - ME: Work, FindPathNodes  :"$Self);
			return( None );
		}
		else
		{
			x = Rand(NavCount);
			PrevlastRoamPoint = LastRoamPoint;
			LastRoamPoint = nPoints[x];
			Destination = nPoints[x].Location;
			return( nPoints[x] );
		}
	}

	//-----------------------------------------------------------------------------
	//	Work:PickDestination
	//-----------------------------------------------------------------------------
	function bool PickDestination()
	{
		local NavigationPoint NavP;

		NavP = FindPathNodes();
		if ( NavP == None )
		{
			eLog("AI-F : Work, PickDestination() - Not Enough PathNodes Around, going to Waiting  :"$Self);
			GotoState('Waiting','Begin');
			return(FALSE);
		}

		OrderObject = NavP;
		return(TRUE);
	}


Begin:
	dlog("AI-F :  Work Begin   :"$Self);

	bIsAttacking = FALSE;
	
	Acceleration = Vect(0,0,0);
	TweenToWaiting(0.1);
	FinishAnim();
	
	Goto('StartWorking');

StartWorking:
	dlog("AI-F :  Work StartWorking   :"$Self);

	bScaning = FALSE;

//	Tricorder.C3DDetach( Self );
//	Tricorder.C3DAttach( Self, 'BeltClip', 'RightHand');

	PickDestination();

	sleep(0.01);

	Goto('StartMoving');

StartMoving:
	dlog("AI-F :  Work StartMoving   :"$Self);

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
		slog("AI-F :  Work, StartMoving, Unable to get to MoveTarget  :"$Self);
		Sleep(0.01);	// give the engine a break here
		Goto('Begin');
	}

Moving:
	dlog("AI-F :  Work Moving   MoveTarget="$MoveTarget$"   :"$Self);

	PlayWalking();
	MoveToward(MoveTarget);

	if ( MoveTarget != OrderObject )
		Goto('StartMoving');
	else
		Goto('GotToTarget');

GotToTarget:
	dlog("AI-F :  Work GotToTarget   :"$Self);

	if ( FRand() < 0.6 )
		Goto('StartScan');
	else
		Goto('Done');

StartScan:
	dlog("AI-F :  Work StartScan   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToWaiting(0.1);
	FinishAnim();

	if ( bPhaserArmed )
	{
		NextState = 'Work';
		NextLabel = 'GetTricorderOut';
		GotoState('ArmPhaser','PutAwayPhaser');
	}

GetTricorderOut:
	dlog("AI-F : Work, GetTricorderOut   :"$Self);

	bScaning = TRUE;
	Tricorder.C3DDetach( Self );
	Tricorder.C3DAttach( Self, 'Righthand', 'RightHand' );

	// get tricorder out
	PlayTricorderGet();
	FinishAnim();

	Goto('Scan');

Scan:	
	dlog("AI-F : Work Scan   :"$Self);


	// scan a bit
	PlayTricorderScan();
	FinishAnim();
	
	// maybe scan some more
	if ( Frand() < 0.5 )
	{
		PlayTricorderScan();
		FinishAnim();

		if ( Frand() < 0.20 )
			Goto('Scan');
	}

	Goto('FinishScan');
	
FinishScan:	
	dlog("AI-F : Work FinishScan   :"$Self);

	PlayTricorderHide();
	FinishAnim();

	bScaning = FALSE;
	Tricorder.C3DDetach( Self );
	Tricorder.C3DAttach( Self, 'BeltClip', 'BeltAttach' );

	if ( bAlarmed )
	{
		NextState = 'Work';
		NextLabel = 'StartWorking';
		GotoState('ArmPhaser','GetPhaser');
	}

	Goto('StartWorking');

Done:
	dlog("AI-F : Work Done   :"$Self);

	Goto('StartWorking');

Bumped:
	dlog("AI-F : Work, Bumped   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);

	Goto('Begin');

Falling:
	dlog("AI-F : Work, Falling   :"$Self);

	WaitForLanding();
	Goto('Begin');
}


//*******************************************************************************
//	BangOnWindows
//*******************************************************************************
State BangOnWindows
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
	//	BangOnWindows:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other.IsA('PlayerPawn') )
			GotoState('Acquisition','Begin');
	}

	//-----------------------------------------------------------------------------
	//	BangOnWindows:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( ptrPlayer == None )
			ptrPlayer = GetPlayer();

		Enemy = ptrPlayer;

		if ( VSize(Enemy.Location - Self.Location) < 196 && CanTraceEnemy() )
		{
			GotoState('Acquisition','Begin');
			return;
		}

		Enemy = None;
	}

	//-----------------------------------------------------------------------------
	//	BangOnWindows:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );
		
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

	//-----------------------------------------------------------------------------
	//	BangOnWindows:PlayBangOnWindows
	//-----------------------------------------------------------------------------
	function PlayBangOnWindows()
	{
		PlayAnim('Pound1', 1.0, 0.1);
	}

Begin:
	dlog("AI-F : BangOnWindows, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('Bang');

Bang:
	dlog("AI-F : BangOnWindows, Bang   :"$Self);

	PlayBangOnWindows();
	FinishAnim();

	Goto('Bang');

Falling:
	dlog("AI-F : BangOnWindows, Bang   :"$Self);

	WaitForLanding();
	Goto('Begin');

}


//*******************************************************************************
//	Waiting
//*******************************************************************************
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
	//	Waiting:Bump
	//-----------------------------------------------------------------------------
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
			return;
		}
		else if ( Other.IsA('PlayerPawn') && !bStayPut )
		{
			GotoState('Roaming','Begin');
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Waiting:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );
		
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

	//-----------------------------------------------------------------------------
	//	Waiting:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics==PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping' )
			return;

		ScanForActors();
		if ( FRand() < Alertness )
			CheckEnvironment();
	}

}


//*******************************************************************************
//	Roaming
//*******************************************************************************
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
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );
		
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}
}


//*******************************************************************************
//	PatrolRoute
//*******************************************************************************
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
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );

		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

ArrivedAtPatrolPoint:
	dlog("AI-F : PatrolRoute, ReachedPatrolPoint   :"$Self);

	SendPatrolEvent();

	if ( PatrolPoint(MoveTarget).bTricorderScan && Self.bHasTricorder )
		Goto('StartScan');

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

StartScan:
	dlog("AI-F : PatrolRoute, StartScan   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToPatrolStop(0.1);
	FinishAnim();

	TurnTo(Location + (Patrolpoint(OrderObject)).lookdir);

	FinishInterpolation();

	if ( bPhaserArmed )
	{
		NextState = 'PatrolRoute';
		NextLabel = 'GetTricorderOut';
		GotoState('ArmPhaser','PutAwayPhaser');
	}

GetTricorderOut:
	dlog("AI-F : PatrolRoute, GetTricorderOut   :"$Self);

	bScaning = TRUE;
	Tricorder.C3DDetach( Self );
	Tricorder.C3DAttach( Self, 'Righthand', 'RightHand' );

	// get tricorder out
	PlayTricorderGet();
	FinishAnim();

	Goto('Scan');

Scan:	
	dlog("AI-F : PatrolRoute, Scan   :"$Self);

	// scan a bit
	PlayTricorderScan();
	FinishAnim();
	
	// maybe scan some more
	Patrolpoint(OrderObject).AnimCount--;
	if ( Patrolpoint(OrderObject).AnimCount > 0 )
		Goto('Scan');
	else
		Goto('FinishScan');
	
FinishScan:	
	dlog("AI-F : PatrolRoute, FinishScan   :"$Self);

	PlayTricorderHide();
	FinishAnim();

	bScaning = FALSE;
	Tricorder.C3DDetach( Self );
	Tricorder.C3DAttach( Self, 'BeltClip', 'BeltAttach' );

	Goto('GoToNextPatrolPoint');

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
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'Roaming';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );
		
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}
}


//*******************************************************************************
//	RandPatrolRoute
//*******************************************************************************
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
		HitWall,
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
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else 
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToEnemyList( InstigatedBy );

		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}
}

//=====================================================================================================
//				**********************************************************
//									AGGRO STATES
//				**********************************************************
//=====================================================================================================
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

Begin:
	dlog("AI-F : Searching, Begin "$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( Enemy!=None )
		ChooseAttackStyle();

	if ( (Self.Health < (Self.Default.Health*0.80)) && (FRand() < Aggressiveness) && !bIsAttacking )
		Goto('SeekCover');

GotToTarget:
	dlog("AI-F : Searching, GotToTarget  :"$Self);

	Acceleration = Vect(0,0,0);

	PlayIdleAgro();
	FinishAnim();

	PlayIdleAgro();
	FinishAnim();

	PlayIdleAgro();
	FinishAnim();

	slog("AI-F : Searching, GotToTarget : SearchTime ="$SearchTime$"  Time="$Level.TimeSeconds);
	if ( SearchTime + TimeToSearch > Level.TimeSeconds )
	{
		slog("AI-F : Searching, GotToTarget - StartSearch   :"$Self);
		Goto('StartSearch');
	}
	else
	{
		dlog("AI-F : Searching, GotToTarget - ChooseNextState()   :"$Self);
		ChooseNextState();
	}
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


	////////////////////////////////////////////////////////////////////////////////////
	//	Acquisition:AlertMyFriends
	////////////////////////////////////////////////////////////////////////////////////
	function AlertMyFriends()
	{
		local pawn Next;

		Next = Level.PawnList;

		While ( Next != None )
		{
			if ( Next.IsA('CTV_AiPawn') && (CTV_AiPawn(Next).RaceType == Self.RaceType) && (Next!=Self) && (Next.Health>0) && !Next.IsInState('ShutDown') )	// is it a buddy of mine and not myself
			{
				if ( VSize(Next.Location - Location) < CallForHelpDistance )	// are they in range to hear my pleas
				{
					if ( !CTV_AiPawn(Next).bIsAttacking && CTV_AiPawn(Next).bRespondsToHelp )
					{
//						if ( Next.IsActorAnEnemy(Enemy) )
//						{
							slog("AI : AlertMyFriends() - Telling "$Next$"  to attack   :"$Self);
							CTV_AiPawn(Next).bInformed = TRUE;				// stop chaining
							Next.Enemy = Enemy;					// set my enemy as thier enemy, work together to kill
							Next.AddToEnemyList( Self.Enemy );	// add my enemy to thier list
							Next.GotoState('Acquisition','Begin');
//						}
					}
				}
			}
			Next = Next.NextPawn;
		}

	}

WhatToDo:
	dlog("AI-F : Acquisition, WhatToDo   :"$Self);

	if ( Enemy.IsA('PlayerPawn') )
	{
		if ( DropWhenKilled != None )
			Goto('GiveInven');
		else
			Goto('LeadPlayer');
	}
	else
		Goto('AlarmRunner');

GiveInven:
	dlog("AI-F : Acquisition, GiveInven   :"$Self);

	GotoState('GiveInventory','Begin');

LeadPlayer:
	dlog("AI-F : Acquisition, LeadPlayer    :"$Self);

	if ( bLeadPlayer && !bCompletedLeadSequence )
	{
		GotoState('LeadPlayer','Begin');
	}
	
	Goto('FollowPlayer');

FollowPlayer:
	dlog("AI-F : Acquisition, FollowPlayer  :"$Self);

	if ( bFollowPlayer )
	{
		GotoState('FollowPlayer','Begin');
	}

	Goto('AlarmRunner');

ReadyToAttack:
	dlog("AI-F : Acquisition, ReadyToAttack   :"$Self);

	if ( bCanAttackPlayer && Enemy.IsA('PlayerPawn'))
	{
		GotoState('FacePlayer','Begin');
	}

	Goto('Attack');

Attack:
	dlog("AI-F : Acquisition, Attack   :"$Self);

	if ( !bInformed )
		AlertMyFriends();

	if ( !bHasPhaser )
		Goto('Done');

	NextState = 'Attack';
	NextLabel = 'Begin';

	GotoState('ArmPhaser','MakePhaser');

Done:
	dlog("AI-F : Acquisition, Done   :"$Self);

	ChooseAttackStyle();
}

//*****************************************************************************
//	FollowPlayer
//*****************************************************************************
State FollowPlayer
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
	//	FollowPlayer:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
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
		ZoneChange,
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

Done:
	dlog("AI-F : LeadPlayer, Done   :"$Self);

	bCanAttackPlayer = FALSE;
	bCompletedLeadSequence = TRUE;

	Goto('ReallyDone');

ReallyDone:
	dlog("AI-F : LeadPlayer,  ReallyDone   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);
	PlayIdleAnim();
	FinishAnim();

	bCompletedLeadSequence = TRUE;
	bLeadPlayer=FALSE;
	GotoState('Waiting','Begin');

}


//*******************************************************************************
//	ArmPhaser
//*******************************************************************************
State ArmPhaser
{
ignores	HearNoise,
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
	//	ArmPhaser:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{		
	}

	//-----------------------------------------------------------------------------
	//	ArmPhaser:PlayPhaserGet
	//-----------------------------------------------------------------------------
	function PlayPhaserGet()
	{
		PlayAnim('PhaserGet', 1.0, 0.1);
	}

	//-----------------------------------------------------------------------------
	//	ArmPhaser:PlayPhaserHide
	//-----------------------------------------------------------------------------
	function PlayPhaserHide()
	{
		PlayAnim('PhaserHide', 1.0, 0.1);
	}	


Begin:
	dlog("AI-F : ArmPhaser, Begin   :"$Self);

	if ( !bAlarmed )
	{
		Goto('DetermineWhatToDo');
	}

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	Goto('MakePhaser');

MakePhaser:
	dlog("AI-F : ArmPhaser, MakePhaser   :"$Self);

	Acceleration = Vect(0,0,0);

	// put tricorder away, if tricorder is out
	if ( bScaning )
	{
		PlayTricorderHide();
		FinishAnim();

		// put tricorder on hip
		Tricorder.C3DDetach( Self );
		Tricorder.C3DAttach( Self, 'BeltClip', 'BeltAttach');
		bScaning = FALSE;
	}

	Goto('GetPhaser');

GetPhaser:
	dlog("AI-F : ArmPhaser, GetPhaser    :"$Self);

	if ( !bPhaserArmed )
	{
		// put phaser in right hand
		Phaser.C3DDetach( Self );
		Phaser.C3DAttach( Self, 'Righthand', 'Grip' );

		bPhaserArmed = TRUE;
		PlayPhaserGet();
		FinishAnim();
	}

	Goto('DetermineWhatToDo');

PutAwayPhaser:
	dlog("AI-F : ArmPhaser, PutAwayPhaser    :"$Self);

	Acceleration = Vect(0,0,0);

	if ( bPhaserArmed )
	{
		PlayPhaserHide();
		FinishAnim();

		bPhaserArmed = FALSE;
		Phaser.C3DDetach( Self );
		Phaser.C3DAttach( Self, 'BeltClip', 'BeltAttach');
	}

	Goto('DetermineWhatToDo');

DetermineWhatToDo:
	dlog("AI-F : ArmPhaser, DetermineWhatToDo   :"$Self);

//	if ( bStartedUp )
//	{
		bStartedUp = TRUE;
		GotoState(NextState, NextLabel);
//	}
//	else
//	{
//		bStartedUp = TRUE;
//		Goto('Done');
//	}

Done:
	dlog("AI-F : ArmPhaser, Done   :"$Self);

	ChooseNextState();

Falling:
	dlog("AI-F : ArmPhaser, Falling   :"$Self);

	WaitForLanding();
	Goto('DetermineWhatToDo');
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
	}

Begin:
TurnMid:
	dlog("AI-F : RangedAttack, Begin   :"$Self);

	GotoState('Attack','FireWeapon');
}

//*****************************************************************************
//	Attack
//*****************************************************************************
State Attack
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
	//	Attack:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bIsAttacking = TRUE;
	}

	//-----------------------------------------------------------------------------
	//	Attack:MayFall
	//-----------------------------------------------------------------------------
	function MayFall()
	{
		bCanJump = TRUE;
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
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( !bResolute && IsActorAnEnemy(InstigatedBy) && InstigatedBy.IsA('Pawn') )
			Enemy = Pawn(InstigatedBy);
		NextState = 'Attack';
		NextLabel = 'StartAttacking';
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

	//-----------------------------------------------------------------------------
	//	Attack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( !ValidEnemy() )
		{
			ChooseNextState();
			return;
		}
	}

	//-----------------------------------------------------------------------------
	//	Attack:ClearAhead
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
			if ( HitActor.IsA('Pawn') && (VSize(HitLocation - Self.Location) < 96) )
			{
				return( FALSE );
			}				
		}
		return( TRUE );
	}
		
	//-----------------------------------------------------------------------------
	//	Attack:FindCloseNode
	//-----------------------------------------------------------------------------
	function bool FindCloseNode()
	{
		local NavigationPoint	NavP;
		local Actor				HitObject;
		local Vector			HitLocation, HitNormal;

//		foreach RadiusActors( class'NavigationPoint', NavP, 384 )
		foreach RadiusPathNodes( class'NavigationPoint', NavP, 384, Self.Location )
		{
			if ( VSize(NavP.Location - Self.Location) > 64 )
			{
				HitObject = Trace(HitLocation, HitNormal, Enemy.Location, NavP.Location);
				if ( HitObject == Enemy )
//				if ( HitObject == None || HitObject == Enemy )
				{
					OrderObject = NavP;
					return(TRUE);
				}
			}
		}
		return(FALSE);
	}

	//-----------------------------------------------------------------------------
	//	Attack:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local bool bCanShoot;
		local float EnemyDist;
		local bool bCanTraceEnemy;

		bCanShoot = CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents());
		EnemyDist = VSize(Enemy.Location-Self.Location);
		bCanTraceEnemy = CanTraceEnemy();
		
		if ( CheckMeleeRange(Enemy) && bHasMeleeAttack )
		{
			slog("AI-F : Attack, DetermineAction() - MeleeRange   :"$Self);
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('MeleeAttack','Begin');
			return;
		}
		else if ( !bCanShoot && bCanTraceEnemy)
		{
			slog("AI-F : Attack, DetermineAction() - Can See but Can't Shoot - Going to MoveNodes :"$Self);
			GotoState('Attack','MoveNodes');
			return;
		}
		else if ( EnemyDist < 2 * CollisionRadius )
		{
			slog("AI-F : Attack, DetermineAction() - Enemy Really close, going to move   :"$Self);
			GotoState('Attack','MoveNodes');
			return;
		}
		else if ( !bCanShoot || !bCanTraceEnemy )
		{
			slog("AI-F : Attack, DetermineAction() - Can't Shoot - Going to Pursue   :"$Self);
			NextState = 'Attack';
			NextLabel = 'Begin';
			GotoState('PursueEnemy','Begin');
			return;
		}
		else if ( (LastFireTime + ReFireRate + FRand()) < Level.TimeSeconds && bCanShoot )
		{
			slog("AI-F : Attack, DetermineAction() - Can Shoot - Going to FireWeapon   :"$Self);
			GotoState('Attack','FireWeapon');
			return;
		}
		else 
		{
			slog("AI-F : Attack, DetermineAction() - Can Shoot, Good Distance, No Refire Ti Going to Idle  :"$Self);
			GotoState('Attack','Wait');
			return;
		}

	}

Begin:
	dlog("AI-F : Attack, Begin  :"$Self);

	if ( !ValidEnemy() )
	{
		if ( bAlarmed )
			ChooseNextState();
		else
			Goto('DisarmPhaser');
	}

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);	
	TurnToward(Enemy);
	FinishAnim();

StartAttacking:
	dlog("AI-F : Attack, StartAttacking   :"$Self);

	DetermineAction();

DisarmPhaser:
	dlog("AI-F : Attack, DisarmPhaser   :"$Self);

	NextState = 'ArmPhaser';
	NextLabel = 'Done';
	GotoState('ArmPhaser','PutAwayPhaser');

Wait:
	dlog("AI-F : Attack, Wait  :"$Self);

	Acceleration = Vect(0,0,0);
	PlayIdleAgro();
	TurnToward(Enemy);
	FinishAnim();

	Goto('StartAttacking');

FireWeapon:
	dlog("AI-F : Attack, FireWeapon   :"$Self);

	if ( !bInformed )
		AlertMyFriends();

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	PlayFireWeapon();
	FinishAnim();

	if ( Frand() < 0.3 )
		Goto('MoveNodes');
	else
		Goto('Begin');

MoveNodes:
	dlog("AI-F : Attack, MoveNodes  :"$Self);

	if ( !FindCloseNode() )
	{
		Goto('Begin');
	}
	else
		Goto('PlotCourse');

PlotCourse:
	dlog("AI-F : Attack, PlotCourse   :"$Self); 

	// can I directly get to the OrderObject?
	if ( ActorReachable( OrderObject ) )
	{
		slog("AI-F : Attack, PlotCourse - OrderObject is Directly Reachable  :"$Self);
		Destination = OrderObject.Location;
		MoveTarget = OrderObject;
		dupMoveTarget = MoveTarget;
		Goto('PreMoveCheck');
	}
	// no direct path, have to route, is there a route?
	else if ( GetDestination() )
	{
		slog("AI-F : PlotCourse, CheckForPath - Found a path to ("$OrderObject$")  :"$Self);
		Goto('PreMoveCheck');
	}
	// can't find a route towards the enemy
	else
		Goto('Begin');

PreMoveCheck:
	dlog("AI-F : Attack, PreMoveCheck   :"$Self);

	// is there something in my way?  preventing me from moving...
	if ( ClearAhead() )
		Goto('Moving');
	else
		Goto('Begin');

Moving:
	dlog("AI-F : Attack, Moving   :"$Self);

	LoopRunning();
	MoveToward(MoveTarget);

	Goto('GotToNode');

GotToNode:
	dlog("AI-F : Attack, GotToNode   :"$Self);

	if ( OrderObject == MoveTarget )
		Goto('GotThere');
	else
		Goto('PlotCourse');

GotThere:
	dlog("AI-F : Attack, GotThere   :"$Self);

	Goto('Begin');

Jumped:
	dlog("AI-F : Attack, Jumped   :"$Self);

	if ( DetermineJumpType() )
	{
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
Falling:
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI-F : Attack, Landed   :"$Self);

	Acceleration = Vect(0,0,0);

	PlayLanding();
	FinishAnim();

	Goto('Begin');
}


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

//		foreach RadiusActors( class'NavigationPoint', NavP, GuardPObject.GuardingRadius, GuardPObject.Location)
		foreach RadiusPathNodes( class'NavigationPoint', NavP, GuardPObject.GuardingRadius, GuardPObject.Location )
		{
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
	
	GotoState('Attack','Begin');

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

	if ( WaitTime + PursuitTime < Level.TimeSeconds )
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
//	FacePlayer
//*****************************************************************************
State FacePlayer
{
ignores HearNoise,
		AnimEnd,
		Touch,
		EncroachingOn,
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
		Bump,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	FacePlayer:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
	}

	//-----------------------------------------------------------------------------
	//	FacePlayer:EndState
	//-----------------------------------------------------------------------------
	function EndState()
	{
	}

	//-----------------------------------------------------------------------------
	//	FacePlayer:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( ptrPlayer == None )
			ptrPlayer = GetPlayer();

		Enemy = ptrPlayer;

		if ( VSize(Enemy.Location - Self.Location) > 256 && !CanTraceEnemy() )
		{
			GotoState('FacePlayer','TurnBack');
			return;
		}

		Enemy = None;
	}

	//-----------------------------------------------------------------------------
	//	FacePlayer:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-F : FacePlayer, I (" $self $") Took Damage ");
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		AddToActorList2( InstigatedBy, TRUE );
		if ( !bResolute && IsActorAnEnemy(InstigatedBy) && InstigatedBy.IsA('Pawn') )
		{
			if ( InstigatedBy.IsA('PlayerPawn') && (!bLeadPlayer && !bFollowPlayer) )
			{
				Enemy = Pawn(InstigatedBy);
				NextState = 'Acquisition';
				NextLabel = 'Begin';
			}
			else
			{
				NextState = 'RunAway';
				NextLabel = 'Begin';
			}
		}
		else
		{
			NextState = 'FacePlayer';
			NextLabel = 'Begin';
		}

		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else 
			GotoState( NextState, NextLabel );
	}

Begin:
	dlog("AI-F : FacePlayer, Begin   :"$Self);

	TweenToPatrolStop(0.1);
	FinishAnim();

Face:
	dlog("AI-F : FacePlayer, Face  :"$Self);

	x = DetermineTurnDirection(ptrPlayer);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	if ( x != 0 )
	{
		sleep(0.01);
		TurnToward(ptrPlayer);
	}

	PlayIdleAnim();
	FinishAnim();
	
	Goto('Face');

TurnBack:
	dlog("AI-F : FacePlayer, TurnBack  :"$Self);

	DesiredRotation = StartingRotation;

	ChooseNextState();

Falling:
	dlog("AI-F : FacePlayer, Falling   :"$Self);

	WaitForLanding();

	Goto('Begin');
}


//*****************************************************************************
//	GiveInventory
//*****************************************************************************
State GiveInventory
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
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	GiveInventory:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor TargetedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	GiveInventory:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		AddToEnemyList( InstigatedBy );
		NextState = 'GiveInventory';
		NextLabel = 'Begin';
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

Begin:
	dlog("AI-F : GiveInventory, Begin  "$Self);

	Acceleration = Vect(0,0,0);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	Goto('Surrender');

Surrender:
	dlog("AI-F : GiveInventory, Surrender  "$Self);

	TweenToFighter(0.1);
	FinishAnim();

FacePlayer:
	dlog("AI-F : GiveInventory, FacePlayer   "$Self);

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();

	TurnToward(Enemy);

	PlayWaiting();
	TurnToward(Enemy);
	FinishAnim();

	if ( (Enemy != None) && (VSize(Enemy.Location-Location)<192) && (DropWhenKilled!=None) && CanTraceEnemy() )
		Goto('GiveUpCard');
	else
		Goto('FacePlayer');

GiveUpCard:
	dlog("AI-F : GiveInventory, GiveUpCard   "$Self);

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

//	Goto('Surrendered');

WaitForCardGrab:
	dlog("AI-F : Surrender, WaitForCardGrab  :"$Self);

	if ( WaitForCardGrabTime + 5.0 < Level.TimeSeconds )
	{
		AnimRate = 1.0;
		InvenInHand.SetPhysics(PHYS_Falling);
		FinishAnim();
		Goto('Surrendered');
	}
	else if ( InvenInHand.bHidden )
	{
		Goto('Surrendered');
	}
	else
	{
		sleep(0.01);
		Goto('WaitForCardGrab');
	}


Surrendered:
	dlog("AI-F: GiveInventory, Surrendered   "$Self);

	if ( IsActorAnEnemy(Enemy) )
		GotoState('Acquisition','WhatToDo');
	else
		ChooseNextState();


Falling:
	dlog("AI-F : GiveInventory, Falling   :"$Self);

	WaitForLanding();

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
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;


Begin:
	dlog("AI-F : RunAway, Begin  "$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( FindSpecificRunAwayPoint() )
		Goto('GetToRunAwayPoint');
	else if ( FindClosestRunAwayPoint() )
		Goto('GetToRunAwayPoint');	
	else
		Goto('Done');


Done:
	dlog("AI-F : RunAway. Done  "$Self);

	// reset
	Acceleration = Vect(0,0,0);
	bIsMoving = FALSE;
	ClearOutActorList();
	RemoveFromEnemyList(Enemy);
	bIsAttacking = FALSE;			// the pawn is not attacking if it is here
	bIsUnderOrders = FALSE;			// the pawn is no longer under the leaders orders if it is returning to it's normal duties
	Enemy = None;					// there is no longer an enemy
	StimLevel = 0;					// reset the stim level

	GotoState('Waiting','Begin');

StartJump:
	dlog("AI-F : RunAway, StartJump   :"$Self);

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

	Goto('Jumped');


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
	dlog("AI-F : ContinueAttacking, Done  :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();
	else
		ChooseAttackStyle();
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
		HoldStartTime = Level.TimeSeconds;
	}

	//-----------------------------------------------------------------------------
	//	Holding:ShotAt
	//-----------------------------------------------------------------------------
	function ShotAt( actor InstigatedBy )
	{
	}

	//-----------------------------------------------------------------------------
	//	Holding:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-F : Holding, I (" $self $") Took Damage ");
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		if ( InstigatedBy.IsA('Pawn') && IsActorAnEnemy(InstigatedBy) && !bResolute )
			Enemy = Pawn(InstigatedBy);
		NextState = 'Attack';
		NextLabel = 'Begin';
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

Begin:
	dlog("AI-F : Holding, Begin  :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	TurnToward(Enemy);
	FinishAnim();

Idle:
	dlog("AI-F : Holding, Idle    :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( ActorReachable(Enemy) )
	{
		dlog("AI-F : Holding, Idle - ActorReachable    :"$Self);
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
	dlog("AI-F : Holding, CheckTime   :"$Self);

	if ( HoldStartTime + HoldTime + FRand() < Level.TimeSeconds )
	{
		// nothing to see around here, go home
		dlog("AI-F : Holding, CheckTi Time Expired - Going Home  :"$Self);
		if ( bAlarmed  )
		{
			NextState = 'ArmPhaser';
			NextLabel = 'Done';
			GotoState('ArmPhaser','PutPhaserAway');
		}
		else
			ChooseNextState();
	}
	else
		Goto('Idle');
}


//*****************************************************************************
//	Cowering
//*****************************************************************************
State Cowering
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
		BaseChange,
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

		if ( !ValidEnemy() )
		{
			NextState = '';
			NextLabel = '';
			GotoState('Cowering','CowerDone');
			return;
		}

		if ( Enemy.IsA('PlayerPawn') )
		{
			if ( (bFollowPlayer || bLeadPlayer) && (!bCompletedLeadSequence) )
			{
				NextState = 'Acquisition';
				NextLabel = 'Begin';
				GotoState('Cowering','CowerDone');
				return;
			}
		}

		DistanceToEnemy = VSize(Enemy.Location - Location);
		if ( (DistanceToEnemy > 512 && !CanTraceEnemy()) || !ValidEnemy() )
		{
			NextState = '';
			NextLabel = '';
			GotoState('Cowering','CowerDone');
		}

		if ( FRand() < 0.15 )
			CowerCallForHelp();
	}

	//-----------------------------------------------------------------------------
	//	Cowering:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( InstigatedBy.IsA('PlayerPawn') && bFriend )
			return;

		AddToEnemyList( InstigatedBy );
		if ( (Health*2) < Self.Default.Health )
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Cowering';
			NextLabel = 'Begin';
		}

		if ( CanTakeDamage( DamageType, InstigatedBy ) )
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
		else
			GotoState( NextState, NextLabel );
	}

	//-----------------------------------------------------------------------------
	//	Cowering:Bump
	//-----------------------------------------------------------------------------
	function Bump( Actor Other )
	{
		if ( Other == Enemy )
		{
			Disable('Bump');
			NextState = 'RunAway';
			NextLabel = 'Begin';
			GotoState('Cowering','CowerDone');
		}
	}


Begin:
	dlog("AI-F : : Cowering, Begin   :"$Self);

	Acceleration = Vect(0,0,0);

	if ( AnimSequence != 'SurrenderIdle'	&&
		 AnimSequence != 'SurrenderIdleLook'&&
		 AnimSequence != 'SurrenderTurnR'	&&
		 AnimSequence != 'SurrenderTurnL'	
		)
	{
		PlayStandToCrouch();
		FinishAnim();
	}

	Goto('CrouchCower');

CrouchCower:
	dlog("AI-F : : Cowering, CrouchCower  "$Self);

	PlayCowerCrch();
	FinishAnim();

CrouchCowerIdle:
	dlog("AI-F : Cowering, CrouchCowerIdle  "$Self);

	PlayCowerCrchLook();
	FinishAnim();

	if ( Frand() < 0.3 )
		Goto('CrouchCower');
	else
		Goto('CrouchCowerIdle');

CowerDone:
	dlog("AI-F : Cowering, CowerDone   :"$Self);

	if ( AnimSequence == 'SurrenderIdle'	||
		 AnimSequence == 'SurrenderIdleLook'||
		 AnimSequence == 'SurrenderTurnR'	||
		 AnimSequence == 'SurrenderTurnL'	
		)
	{
		PlayCowerCrouchToStand();
		FinishAnim();
		sleep(1.5);
	}

	if ( NextState == '' )
		ChooseNextState();
	else
		GotoState( NextState, NextLabel );

Falling:
	dlog("AI-F : Cowering, Falling    :"$Self);

	WaitForLanding();
	Goto('Begin');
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

		if ( TriCorder != None )
		{
			TriCorder.C3DDetach( Self );
			TriCorder.Destroy();
			TriCorder = None;
		}

		if ( Phaser != None )
		{
			Phaser.C3DDetach( Self );
			Phaser.Destroy();
			Phaser = None;
		}
	}
	
}

