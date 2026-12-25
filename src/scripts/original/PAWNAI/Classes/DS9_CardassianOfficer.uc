
//=============================================================================
//
//	DS9_CardassianOfficer.
//
//=============================================================================

class DS9_CardassianOfficer expands DS9_Cardassian;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=CardassianOfficer		C3DFILE=MODELS\DS9_CardassianOfficer.c3d CHARSCALE=100
#exec MESH C3DALTMESH	MESH=CardassianOfficer		ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=CardassianOfficer		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=CardassianOfficer BONE=Thumb1-L H11=-0.000000 H12=1.000001 H13=0.000000 H21=-1.000001 H22=-0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianOfficer BONE=Thumb1-L R11=-0.094064 R12=0.426772 R13=-0.899455 R21=-0.984768 R22=-0.172595 R23=0.021094 R31=-0.146239 R32=0.887737 R33=0.436506 R41=0.251966 R42=1.287960 R43=2.813722 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=CardassianOfficer BONE=Thumb2-L H11=-0.422619 H12=-0.906309 H13=0.000000 H21=0.906309 H22=-0.422619 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianOfficer BONE=Thumb2-L R11=0.344293 R12=0.918450 R13=0.194722 R21=-0.672209 R22=0.096356 R23=0.734067 R31=0.655440 R32=-0.383628 R33=0.650562 R41=-0.000000 R42=-0.000000 R43=2.452307 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=CardassianOfficer BONE=Thumb1-R H11=0.422619 H12=-0.906308 H13=0.000000 H21=0.906308 H22=0.422619 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianOfficer BONE=Thumb1-R R11=0.780970 R12=0.229135 R13=0.581049 R21=-0.469715 R22=0.828641 R23=0.304558 R31=-0.411690 R32=-0.510769 R33=0.754760 R41=-2.548856 R42=0.870321 R43=1.709401 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=CardassianOfficer BONE=Thumb2-R H11=-0.000000 H12=1.000001 H13=0.000000 H21=-1.000001 H22=-0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianOfficer BONE=Thumb2-R R11=-0.306810 R12=-0.871115 R13=0.383445 R21=0.371668 R22=-0.480544 R23=-0.794319 R31=0.876205 R32=-0.101191 R33=0.471199 R41=0.000000 R42=0.000000 R43=2.452310 RFLAG=4

#exec MESH NOTIFY MESH=CardassianOfficer SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireMulti			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireShldrMulti		TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=MelPnchR			Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=MelKickR			Time=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=CardassianOfficer SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianOfficer SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireGunTipLoc		ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireCrchGunTipLoc	ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireRunBGunTipLoc	ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireRunFGunTipLoc	ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireRunLGunTipLoc	ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=CardassianOfficer NAME=FireRunRGunTipLoc	ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05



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


//******* Ranged Attack Anims
function PlayRangedAttack()
{
	if ( CanIAltFire() )
	 	PlayAnim('Fire', 1.3, 0.06);
	else
		PlayAnim('FireMulti', 0.7, 0.06);
}
function PlayCrouchRangedAttack()
{
	if ( CanIAltFire() )
		PlayAnim('FireCrch', 1.5, 0.09);
	else
		PlayAnim('FireCrchMulti', 1.5, 0.09);
}
function PlayRunningAndFiring()
{
	PlayAnim('FireRunF', 1.3, 0.05);	
}
function Playsidestepfireright()
{
	PlayAnim('FireRunL', 1.3, 0.04);	
}
function PlaysidestepFireleft()
{
	PlayAnim('FireRunR', 1.3 ,0.04);	
}
function PlayWalkBackAndFire()
{
	PlayAnim('FireRunB', 1.3, 0.04);	
}
function PlayShoulderRangedAttack()
{
	if ( CanIAltFire() )
	 	PlayAnim('FireShldr', 1.1, 0.07);
	else
		PlayAnim('FireShldrMulti', 0.9, 0.07 );
}


//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	Extents.X = 5;
	Extents.Y = 5;
	Extents.Z = 5;

	AltExtents.X = 10;
	AltExtents.Y = 10;
	AltExtents.Z = 10;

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
	if ( bAltFire )
		return(AltExtents);
	else
		return(Extents);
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
	if ( VSize(Enemy.Location-Location) > 1024 || FRand() < 0.10 )
		return(FALSE);
	else
		return(TRUE);
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		CanIAltFire
//	Purpose:		if the conditions are met for the pawn to fire it's alt
//	Parameters:		none
//	Return Val:		bool, if can use Alt Firing Methods
//	Date:			10/29/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function bool CanIAltFire()
{
	return(TRUE);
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
	local vector							WeaponTipLocation;
	local rotator							tRotation;
    local DS9_CardDisruptorFiringMechanism	DisruptorFireMechanism;
	local int								NumShots;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
//    DisruptorFireMechanism = Spawn( class'DS9_CardDisruptorFiringMechanism', Self,'',WeaponTipLocation+((CollisionRadius+10)*Vector(Rotation)),Rotator(FireVector) );
    DisruptorFireMechanism = Spawn( class'DS9_CardDisruptorFiringMechanism', Self,'',WeaponTipLocation, Rotator(FireVector) );
    DisruptorFireMechanism.SetTargetVector( FireVector );		// set the firing direction
	if ( bAltFire )
		DisruptorFireMechanism.FireSecondary();
	else
	{
		NumShots = 3;
	    DisruptorFireMechanism.FirePrimary(NumShots);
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

	if ( Ang < 0.8 )
		return;

	// replot firing vector
	if ( !CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents()) )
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
	local actor  Target;

	if ( Self.IsInState('Frozen') )
		return;

	if ( bShootSpecial ) 
		Target = SpecialTarget;
	else
		Target = Enemy;

	// replot firing vector
	CanFireAtEnemy(FIRE_Waist, Enemy, DetermineProjectileExtents());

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
//	RunningAndFiring - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireProjectileRunning(vector StartOffset, float Accuracy)
{
	local Vector	Temp;
	local Float		Ang;
	
	if ( Self.IsInState('Frozen') )
		return;

	// make sure that this is not a crazy shot
	Ang = Normal(Vector(Self.Rotation)) dot Normal(Enemy.Location - Self.Location);

	if ( Ang < 0.7 )
		return;

	// replot firing vector
	if ( !CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents()) )
		return;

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
		slog("AI-CO : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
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
function PlayMeleeAttack(optional int AttackType)
{
	if ( Enemy.IsA('PlayerPawn') && PlayerPawn(Enemy).bIsCrouching )
		PlayMeleeKick();
	else
		PlayMeleeGunButt();
}

function MissedEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();

	if ( MeleeProjectile2 != None )
		CTV_MeleeProjectile(MeleeProjectile2).Miss();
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
	C3DGetAttachPtCoords( 'GunTip', secProjStart, secRotation );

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


FinishedAttack:
	dlog("AI-CO : RangedAttack, FinishedAttack   :"$Self);

	if ( !ValidEnemy() )
		ChooseNextState();

	if ( VSize(Enemy.Location - Location) < (128+CollisionRadius+Enemy.CollisionRadius) )
	{
		if ( ValidMoves[MOVE_TacticalRetreat] != 0 && CanBackUp())
		{
			ValidAttacks[ATTACK_Ranged] = 0;
			GotoState('TacticalRetreat','Begin');
		}
	}

	if ( CheckForHazards() )
	{
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		GotoState('AvoidHazard','Begin');
	}

	// fire some more?
	if ( FRand() < 0.66 && CanTraceEnemy() )
	{
		if ( CheckMeleeRange(Enemy) )
		{
			dlog("AI-CO : RangedAttack, FinishedAttack - Going to Melee  :"$Self);
			GotoState('MeleeAttack','Begin');
		}

		if ( LastRangeAttack != ATTACK_Crouch )
		{
			x = DetermineTurnDirection(Enemy);
			if ( x == 1 )
				PlayTurnRight();
			else if ( x == 2 );
				PlayTurnLeft();
		}

		TurnToward(Enemy);		//keep facing the enemy

		if ( LastRangeAttack == ATTACK_Crouch )
			Goto('AttackCrouched');
		else if ( LastRangeAttack == ATTACK_Shoulder )
			Goto('AttackShoulder');
		else
			Goto('AttackMidLevel');
	}

	ResetAttacks();

	GotoState(NextState, NextLabel);
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
