
//=============================================================================
//
//	DS9_JemHadar_Lance.uc
//
//=============================================================================

class DS9_JemHadar_Lance expands DS9_JemHadar;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=JemhadarLance		C3DFILE=MODELS\DS9_JemHadar_ELance.c3d CHARSCALE=100
#exec MESH C3DALTMESH	MESH=JemhadarLance		ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=JemhadarLance		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=JemhadarLance BONE=Thumb1-L H11=-0.000000 H12=1.000001 H13=0.000000 H21=-1.000001 H22=-0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhadarLance BONE=Thumb1-L R11=0.002297 R12=0.468333 R13=-0.883551 R21=-0.967555 R22=-0.222194 R23=-0.120291 R31=-0.252656 R32=0.855158 R33=0.452626 R41=0.287183 R42=1.442778 R43=2.282442 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JemhadarLance BONE=Thumb2-L H11=-0.173648 H12=-0.984808 H13=0.000000 H21=0.984808 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhadarLance BONE=Thumb2-L R11=0.033496 R12=0.997306 R13=0.065298 R21=-0.502753 R22=-0.039653 R23=0.863521 R31=0.863783 R32=-0.061753 R33=0.500068 R41=-0.000000 R42=-0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=JemhadarLance BONE=Thumb1-R H11=-0.258819 H12=-0.965926 H13=0.000000 H21=0.965926 H22=-0.258819 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhadarLance BONE=Thumb1-R R11=0.881030 R12=0.052781 R13=0.470142 R21=-0.185143 R22=0.952982 R23=0.239964 R31=-0.435364 R32=-0.298454 R33=0.849364 R41=-2.121749 R42=0.388907 R43=1.917642 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JemhadarLance BONE=Thumb2-R H11=0.342020 H12=0.939694 H13=0.000000 H21=-0.939694 H22=0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhadarLance BONE=Thumb2-R R11=-0.085037 R12=-0.902014 R13=0.423253 R21=0.828851 R22=-0.299792 R23=-0.472371 R31=0.552972 R32=0.310644 R33=0.773126 R41=-0.000000 R42=0.000000 R43=2.452311 RFLAG=4

#exec MESH NOTIFY MESH=JemhadarLance SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder

#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab1mid		Time=0.10	FUNCTION=PlayMeleeSound
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab1mid		Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab1mid		TIME=0.95	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab2mid		Time=0.10	FUNCTION=PlayMeleeSound
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab2mid		Time=0.13	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab2mid		TIME=0.95	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab1hi		Time=0.10	FUNCTION=PlayMeleeSound
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab1hi		Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerstab1hi		TIME=0.95	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe2hi		Time=0.20	FUNCTION=PlayMeleeSound
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe2hi		Time=0.30	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe2hi		TIME=0.95	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe1hi		Time=0.35	FUNCTION=PlayMeleeSound
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe1hi		Time=0.42	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe1hi		TIME=0.95	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe1lo		Time=0.35	FUNCTION=PlayMeleeSound
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe1lo		Time=0.42	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemhadarLance SEQ=tazerswipe1lo		TIME=0.95	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=JemhadarLance SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemhadarLance SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemhadarLance SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemhadarLance SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemhadarLance SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemhadarLance SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemhadarLance SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=JemhadarLance NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat)		int				GunWhipDamage;
var(AI_MeleeCombat)		int				GunWhipMomentum;

var						bool			bStrafing;			// used by Jem Hadar Lance NPC

var						Sound			MissSounds[4];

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
	Extents.Z = 10;
	Extents.Y = 10;

	AltExtents.x = 10;
	AltExtents.y = 10;
	AltExtents.z = 10;

	Super.PostBeginPlay();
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

function bool CanFireAtEnemy(optional EFireLocation FireLocation, optional actor other, optional vector Extents )
{
	return(FALSE);
}

//encforcer lance
function PlayLanceSwipe1()
{
	PlayAnim('tazerstab1mid', 1.3, 0.15);
}

function PlayLanceSwipe2()
{
	PlayAnim('tazerstab2mid', 1.3, 0.15);
}

function PlayLanceSwipe3()
{
	PlayAnim('tazerstab1hi', 1.3, 0.15);
}

function PlayLanceSwipe4()
{
	PlayAnim('tazerswipe1hi', 1.3, 0.15);
}

function PlayLanceSwipe5()
{
	PlayAnim('tazerswipe2hi', 1.3, 0.15);
}

function PlayLanceSwipe6()
{
	PlayAnim('tazerswipe1lo', 1.3, 0.15);
}

function LoopRunning()
{
	LoopAnim('RunF', 1.0,, 0.5);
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

	slog("AI-JHL : FireProjectile()  :"$Self);

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
	Spawn(RangedProjectile ,self,'',WeaponTipLocation, Rotator(Enemy.Location - Self.Location));
}


//=============================================================================
//	ShoulderAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeaponFromShoulder()
{
	local vector temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot firing vector
//	CanFireAtEnemy(FIRE_Shoulder,,Extents);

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
		slog("AI-JHL : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
		return;
	}
	else
		numGrenades--;

	if ( numGrenades <=	0 )	// safety check
		numGrenades = 0;

	C3DGetAttachPtCoords( 'GrenadePoint', HandLocation, Rotation );
	spawn(class'JEM_Grenade' ,self,'', HandLocation+((CollisionRadius+10)*Vector(Rotation)), Self.Rotation);

}


//=============================================================================
//	MeleeAttack
//=============================================================================
function MissedEnemy()
{
	local int Choice;

	Choice = Rand(4);
	
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).Miss();
	}

	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).Miss();
	}
}


function PlayMeleeAttack(optional int AttackType)
{
	local int choice;
	local float distance;

	distance = VSize(Enemy.Location - Location);

	// if up close, slash not shock
	if ( Distance < MeleeRange )
		AttackType = 1;
	else
		AttackType = 2;

	// if the player is moving, have to shock
	if ( VSize(Enemy.Velocity) > 1 )
		AttackType = 2;

	if ( AttackType == 1 )
	{
		// determine which type of melee swipe/stab
		if ( Distance < (MeleeRange * 0.7) )
		{
			Choice = Rand(2);
			switch Choice
			{
				Case 0:
					PlayLanceSwipe1();
					break;
				Case 1:
					PlayLanceSwipe5();
					break;
				Default:
					PlayLanceSwipe5();
					break;
			}
		}
		else
		{
			Choice = Rand(4);
			switch Choice
			{
				Case 0:
					PlayLanceSwipe2();
					break;
				Case 1:
					PlayLanceSwipe3();
					break;
				Case 2:
					PlayLanceSwipe4();
					break;
				Case 3:
					PlayLanceSwipe6();
					break;
				default:
					PlayLanceSwipe6();
					break;
			}
		}
	}
	else
	{
			PlayShoulderRangedAttack();
	}

}

function GunWhip()
{
	local Rotator	Rotation;
	local Vector	ProjStart;

	local Rotator	secRotation;
	local Vector	secProjStart;

	slog("AI-JHL : GunWhip");

	// make sure the old projectiles are deleted
	MissedEnemy();

	C3DGetAttachPtCoords( 'TazerTip', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'GunButt', secProjStart, secRotation );

	Spawn( class'DS9_Jem_Lance_BladeFX', self );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'TazerTip';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Electricity';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	else
		elog("AI-JHL : GunWhip() - Unable to create MeleeProjectile 1   :"$Self);
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', SecProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'GunButt';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Electricity';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}
	else
		elog("AI-JHL : GunWhip() - Unable to create MeleeProjectile 2   :"$Self);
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
//  Note:			Overriden so that the "Motionless" enemy is not considered
////////////////////////////////////////////////////////////////////////////////////
function Bool CheckMeleeRange( Actor A )
{
	local vector	Extents, HitLocation, HitNormal;
	local actor		HitActor;
	local float		Distance, AVel;

	Extents.X = Self.CollisionRadius*0.5;
	Extents.Y = Self.CollisionRadius*0.5;
	Extents.Z = Self.CollisionHeight*0.5;

	AVel = VSize( A.Velocity );
	Distance = VSize( A.Location - Self.Location );

//	BroadCastMessage("Distance = "$Distance);

	// if A is moving and out of melee range, can't attack
	if ( ( AVel > 1 ) && ( Distance > MeleeRange ) )
		return( FALSE );

	// now, are we actually in range
	if ( Distance < MeleeRange )
	{
		// make sure nothing is in the way
		HitActor = Trace(HitLocation, HitNormal, Self.Location, A.Location, , Extents );
		if ( HitActor == None || HitActor == A || HitActor == Self )
			return( TRUE );
	}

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

	Choice = Rand(4);
	
	PlaySound( MissSounds[Choice], SLOT_None, 1.0);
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


//*****************************************************************************
//	GoToNearestNode
//*****************************************************************************
State GoToNearestNode
{
ignores HearNoise,
		Touch,
		EncroachedBy,
		Spawned,
		GainedChild,
		AnimEnd,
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
		Tick;

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		WaitTime = Level.TimeSeconds;
		GroundSpeed = SetGroundSpeed * RunningSpeed;
		bAtCoverSpot = FALSE;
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
	//	GoToNearestNode:Bump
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
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			dlog("AI-JHL : PursueEnemy, Bump()  - Going to Wait  :"$Self);
//			Disable('Bump');
			GotoState('Holding','Begin');
//			GotoState('PursueEnemy','Wait');
			return;
		}
		Global.Bump(Other);
	}

	//-----------------------------------------------------------------------------
	//	GoToNearestNode:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-JHL : GoToNearestNode, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
		}
		else
		{
			NextState = 'RunAway';
			NextLabel = 'Begin';
		}
		AddToActorList2( InstigatedBy, TRUE );
		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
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
		if ( CheckFalling() )
		{
			StartFallTime = Level.TimeSeconds;
			Enable('Landed');
			GotoState('GoToNearestNode','Jumped');
		}
		else
			Disable('Landed');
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
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( SpecialPause > 0 )
				Acceleration = vect(0,0,0);
			GotoState('GoToNearestNode', 'Moving');
			return;
		}
	}

Begin:
	dlog("AI-JHL : GoToNearestNode, Begin  :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( FindNodeNearActor(Enemy) )
		Goto('Navigate');
	else
		GotoState('Holding','Begin');

Navigate:
	dlog("AI-JHL : GoToNearestNode, Navigate  :"$Self);

	if ( ActorReachable(OrderObject) )
	{
		MoveTarget = OrderObject;
		Destination = MoveTarget.Location;
		Goto('Moving');
	}
	else if ( !GetDestination() )
	{
		slog("AI-JHL : GoToNearestNode, Navigate - Unable to get a destination  "$Self);
		GotoState('Holding','Begin');
	}
	else
		Goto('Moving');

Moving:
	dlog("AI-JHL : GoToNearestNode, Moving   :"$Self);

	if ( SpecialPause > 0.0 )
	{
//		BroadCastMessage("Special Pause");
		Acceleration = vect(0,0,0);
		TweenToFighter(0.1);
		Sleep(SpecialPause);
		SpecialPause = 0.0;
	}
	LoopRunning();
	MoveToward(MoveTarget);

	if ( MoveTarget == OrderObject )
		Goto('GotThere');
	else
		Goto('Navigate');

GotThere:
	dlog("AI-JHL : GoToNearestNode, GotThere   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);

	Goto('Idling');

Idling:
	dlog("AI-JHL : GoToNearestNode, Idling   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	x = DetermineTurnDirection(Enemy);
	if ( x == 1 )
		PlayTurnRight();
	else if ( x == 2 );
		PlayTurnLeft();
	TurnToward(Enemy);

	OrderObject = Enemy;
	if ( ActorReachable(Enemy) || GetDestination() )
		ChooseAttackStyle();
//	else if ( bHasGrenadeAttack && (NumGrenades>0))
//	{
//		NextState = 'GoToNearestNode';
//		NextLabel = 'Idling';
//		GotoState('GrenadeAttack','Begin');
//	}
	else
	{
		PlayWaitingAgro();
		FinishAnim();
	}

	Goto('Idling');

Jumped:
	dlog("AI-JHL : GoToNearestNode, Jumped   :"$Self);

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
	
	PlayInAir();
	WaitForLanding();
	
	Goto('Landed');

Landed:
	dlog("AI-JHL : GoToNearestNode, Landed   :"$Self);

	PlayLanding();
	FinishAnim();
	Goto('Moving');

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
	//	DefensiveStance:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local bool	bCanTraceEnemy;

		OrderObject = Enemy;
		bCanTraceEnemy = CanTraceEnemy();

		if ( CheckMeleeRange(Enemy) )
			GotoState('DefensiveStance','Melee');
		else if ( bCanTraceEnemy && (ActorReachable(Enemy)||GetDestination()) )
			GotoState('DefensiveStance','Charging');
		else if ( bCanTraceEnemy  )
			GotoState('GoToNearestNode','Begin');
		else if ( !bCanTraceEnemy && ValidAttacks[ATTACK_Charge] == 0 )
			GotoState('PursueEnemy','Begin');
		else
		{
			slog("AI-JHL : DefensiveStance, DetermineAction - Defaulted to Charge  :"$Self);
			GotoState('DefensiveStance','Charging');
		}
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:Bump
	//-----------------------------------------------------------------------------
	Function Bump( Actor Other )
	{
		local vector VelDir, OtherDir;
		local float speed;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		if ( Other == Enemy || Other.IsA('PlayerPawn') )
		{
			Disable('Bump');
			GotoState('DefensiveStance','Melee');
			return;
		}
	}

DetermineAction:
	dlog("AI-JHL : DefensiveStance, DetermineAction  :"$Self);

//	Acceleration = Vect(0,0,0);
//	TweenToFighter(0.1);
//	FinishAnim();
	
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

Done:
	GotoState('DefensiveStance','Begin');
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
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	PursueEnemy:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		local int x;

		if ( Physics == PHYS_Falling && GetAnimGroup(AnimSequence)=='Jumping')
			return;

		ReduceStimulus();

		if ( CanTraceEnemy() )
		{
			slog("AI-JHL : PursueEnemy, Tick() - CanTraceEnemy   :"$Self);
			GotoState('Charging','Begin');
			return;
		}

		if ( StimLevel < 0.00 || (StartPursuitTime + PursuitTime + FRand() < Level.TimeSeconds) )
		{
			if ( FindReachableNodeNearActor(Enemy) )
			{
				dlog("AI-JHL : PursueEnemy, Tick() - Going To Searching  :"$Self);
				RemoveFromEnemyList(Enemy);
				ClearOutActorList();
				SearchObject = Enemy;
				Enemy = None;

				GotoState('Searching','Begin');
				return;
			}
			else
			{
				dlog("AI-JHL : PursueEnemy, Tick() - Going Home...unable to get to enemy :"$Self);
				ChooseNextState();
				return;
			}
		}
		
		// check for dangers on the ground
		if ( CheckForHazards() )
		{
			GotoState('AvoidHazard','Begin');
			return;
		}

	}
}

//*****************************************************************************
//	MeleeAttack
//	Jem Hadar Lance - Overrides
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
	//	MeleeAttack:PlayTaunt
	//-----------------------------------------------------------------------------
	function PlayTaunt()
	{
		if ( FRand() < 0.5 )
			PlayAnim('Signal1', 1.0, 0.1);
		else
			PlayAnim('Signal2', 1.0, 0.1);
	}

	//-----------------------------------------------------------------------------
	//	MeleeAttack:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( Physics == PHYS_Falling )
			return;

		IncreaseStimulus();
	}

Begin:
	dlog("AI-JHL : MeleeAttack, Begin   :"$Self);

	// make sure it's a valid enemy
	if ( !ValidEnemy() )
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
			// 10% chance to taunt
			if ( FRand() < 0.1 )
				Goto('Taunt');

			// 20% chance to still attack
			if ( FRand() > 0.2 )
				Goto('Wait');
		}

	if ( LastMeleeAttack + MeleeAttackRate + ( Frand()*0.25) > Level.TimeSeconds )
		Goto('Wait');


	if ( !CheckMeleeRange(Enemy) )
		Goto('Done');

	Goto('CheckCloak');

Attack:
	dlog("AI-JHL : MeleeAttack, Attack   :"$Self);

	Acceleration = Vect(0,0,0);
	TurnToward(Enemy);

	MeleeAttackCount++;
	PlayMeleeAttack(1);

	LastMeleeAttack = Level.TimeSeconds;
	FinishAnim();

	Goto('CheckOnEnemy');

MeleeDelay:
	dlog("AI-JHL : MeleeAttack, MeleeDelay   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	sleep(2);
	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	if ( !HandleCloakingDevice(FALSE) )
		Goto('MeleeDelay');
	else	
		Goto('Begin');

CheckOnEnemy:
	dlog("AI-JHL : MeleeAttack, CheckOnEnemy   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	// if enemy is really close, back up a bit
	if ( VSize(Enemy.Location - Self.Location) < 128+Self.CollisionRadius + Enemy.CollisionRadius )
	{
		Acceleration = Vect(0,0,0);
		TweenToFighter(0.1);
		FinishAnim();
		if ( (Enemy.GetAnimGroup(Enemy.AnimSequence) == 'Electocuted')	||
			 (Enemy.AnimSequence == 'BlownUB')							||
			 (Enemy.AnimSequence == 'BlownUF')							||
			 (Enemy.AnimSequence == 'BlownUL')							||
			 (Enemy.AnimSequence == 'BlownUR')
		   )
		{
			// 10% chance to taunt
			if ( FRand() < 0.25 )
				Goto('Taunt');
			else
			{
				PlayIdleAgro();
				FinishAnim();								
			}
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		if ( Frand() < 0.6 )
			GotoState('TacticalRetreat','Begin');
		else
			GotoState('TacticalMove','Begin');
	}
	
	if ( CheckMeleeRange(Enemy) )
		Goto('Wait');
	else
		Goto('Done');

Taunt:
	dlog("AI-JHL : MeleeAttack, Taunt   :"$Self);

	Acceleration = Vect(0,0,0);
	TweenToFighter(0.1);
	FinishAnim();

	TurnToward(Enemy);
	PlayTaunt();
	FinishAnim();

	Goto('Wait');

Done:
	dlog("AI-JHL : MeleeAttack, Done  :"$Self);

	GotoState( NextState, NextLabel );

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

		if ( bIsCloaked && bCloaks && (VSize(Enemy.Location - Self.Location) < MaxCloakRange+Self.CollisionRadius+Enemy.CollisionRadius) )
			HandleCloakingDevice(FALSE);

		if ( CheckMeleeRange(Enemy) )
		{
			dlog("AI-JHL : Charging, Tick(), in melee range   "$Self);
			NextState = 'ContinueAttacking';
			NextLabel = 'Done';
			Disable('AnimEnd');
			Acceleration = Vect(0,0,0);
			TweenToFighter(0.1);
			GotoState('MeleeAttack','Begin');
			return;
		}

	}

	//-----------------------------------------------------------------------------
	//	Charging:AnimEnd
	//-----------------------------------------------------------------------------
	function AnimEnd()
	{
	}


Moving:
	dlog("AI-JHL : Charging, Moving   :"$Self);

	Enable('AnimEnd');
	Enable('Bump');
	Enable('EncroachingOn');
	bIsMoving = TRUE;
	if ( Destination == Vect(0,0,0) )
		Goto('Done');

	if ( SpecialPause > 0.0 )
	{
		Disable('AnimEnd');
		Acceleration = vect(0,0,0);
		TweenToFighter(0.06);
		Sleep(SpecialPause);
		Enable('AnimEnd');
		SpecialPause = 0.0;
	}

	LoopRunning();
	MoveTo(Destination);	// move to the target
	MoveTarget = DupMoveTarget;


	Disable('AnimEnd');
	Disable('Bump');
	Disable('EncroachingOn');
	bIsMoving = FALSE;
	Goto('Begin');

Done:
	dlog("AI-JHL : Charging, Done  :"$Self);

	GotoState('ContinueAttacking','Done');
}

//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
