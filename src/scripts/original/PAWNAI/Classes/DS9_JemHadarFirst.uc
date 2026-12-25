
//=============================================================================
//
//	DS9_JemHadarFirst
//
//=============================================================================

class DS9_JemHadarFirst expands DS9_JemHadar;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT 	MESH=JemHadarFirst		C3DFILE=MODELS\DS9_JemHadar_First.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=JemHadarFirst		ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=JemHadarFirst		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=JemHadarFirst BONE=Thumb1-L H11=-0.173649 H12=0.984809 H13=0.000000 H21=-0.984809 H22=-0.173649 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemHadarFirst BONE=Thumb1-L R11=-0.128318 R12=0.277635 R13=-0.952079 R21=-0.961701 R22=-0.269305 R23=0.051083 R31=-0.242217 R32=0.922168 R33=0.301558 R41=0.362532 R42=1.262417 R43=2.367729 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JemHadarFirst BONE=Thumb2-L H11=-0.342020 H12=-0.939693 H13=0.000000 H21=0.939693 H22=-0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemHadarFirst BONE=Thumb2-L R11=0.399439 R12=0.896787 R13=0.190328 R21=-0.815895 R22=0.253072 R23=0.519879 R31=0.418054 R32=-0.362947 R33=0.832768 R41=-0.000000 R42=-0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=JemHadarFirst BONE=Thumb1-R H11=-0.573577 H12=-0.819153 H13=0.000000 H21=0.819153 H22=-0.573577 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemHadarFirst BONE=Thumb1-R R11=0.914614 R12=-0.402535 R13=-0.038495 R21=0.385694 R22=0.839811 R23=0.382089 R31=-0.121474 R32=-0.364304 R33=0.923342 R41=-2.221760 R42=0.439662 R43=1.687921 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JemHadarFirst BONE=Thumb2-R H11=0.087155 H12=0.996196 H13=0.000000 H21=-0.996196 H22=0.087155 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemHadarFirst BONE=Thumb2-R R11=0.430998 R12=-0.857545 R13=0.280823 R21=0.859440 R22=0.484948 R23=0.161842 R31=-0.274972 R32=0.171597 R33=0.946017 R41=0.000000 R42=-0.000000 R43=2.452307 RFLAG=4

#exec MESH NOTIFY MESH=JemHadarFirst SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=MelPnchR			Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=MelKickR			Time=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireDelay			TIME=0.18	FUNCTION=PreFireProjectile
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireDelay			TIME=0.60	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireShldrDelay		TIME=0.18	FUNCTION=PreFireProjectile
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireShldrDelay		TIME=0.60	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireCrchDelay		TIME=0.18	FUNCTION=PreFireProjectile
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=FireCrchDelay		TIME=0.60	FUNCTION=FireWeaponCrouch

#exec MESH NOTIFY MESH=JemHadarFirst SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHadarFirst SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireGunTipLocDly		ATTACHPT=GunTip SEQ=FireDelay		TIME=0.60
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireShldrGunTipLocDly	ATTACHPT=GunTip SEQ=FireShldrDelay	TIME=0.60
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireCrchGunTipLocDly	ATTACHPT=GunTip SEQ=FireCrchDelay	TIME=0.60
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireGunTipLoc			ATTACHPT=GunTip SEQ=Fire			TIME=0.05
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireShldrGunTipLoc		ATTACHPT=GunTip SEQ=FireShldr		TIME=0.05
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireCrchGunTipLoc		ATTACHPT=GunTip SEQ=FireCrch		TIME=0.05
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireRunBGunTipLoc		ATTACHPT=GunTip SEQ=FireRunB		TIME=0.05
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireRunFGunTipLoc		ATTACHPT=GunTip SEQ=FireRunF		TIME=0.05
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireRunLGunTipLoc		ATTACHPT=GunTip SEQ=FireRunL		TIME=0.05
#exec MESH PREATTACH MESH=JemHadarFirst NAME=FireRunRGunTipLoc		ATTACHPT=GunTip SEQ=FireRunR		TIME=0.05


//#exec AUDIO IMPORT NAME=FPR_sniper_wind FILE=sounds\FPR_sniper_wind.wav
#exec AUDIO IMPORT NAME=M4Rifle_PowerUp FILE=sounds\M4_npc_fire.wav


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

var sound M4RiflePrimaryBuildSound;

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
	Extents.X = 16;
	Extents.Y = 16;
	Extents.Z = 16;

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
	return(Extents);
}


/*
<NOTE> MIA - Removed as per Richards request. Wants the delay after the shot, as opposed to pre-fire
function PlayShoulderRangedAttack()
{
 	PlayAnim('FireShldrDelay', 1.1, 0.1);
}
function PlayRangedAttack()
{
 	PlayAnim('FireDelay', 1.0, 0.1);
}
function PlayCrouchRangedAttack()
{
	PlayAnim('FireCrchDelay', 1.0, 0.09);
}
*/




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
		local float AttackChoice;
		local float DistToEnemy;

		DistToEnemy = VSize(Enemy.Location - Location);

		AttackChoice = (0.5*FRand()) + ( 0.70 * Aggressiveness * Courage );

		// first check if still within "Tactical Range"
		if ( DistToEnemy > ClosingRange && (ValidAttacks[ATTACK_Charge]==1) )
		{
			OrderObject = Enemy;
			if ( GetDestination() )
			{
				slog("AI-JHF : DefensiveStance, DetermineAction, Enemy Out of range, going to charging to close  :"$Self);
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

		if ( (StimLevel < 0) && (AttackChoice < 0.15) )
		{	
			slog("AI-JHF : DefensiveStance, DetermineAction - CoverSpotAttack  :"$Self);
			GotoState('DefensiveStance','CoverSpotAttack');
		}
		else if ( CheckMeleeRange(Enemy) && (ValidAttacks[ATTACK_Melee]==1))
		{	
			slog("AI-JHF : DefensiveStance, DetermineAction - Melee");
			GotoState('DefensiveStance','Melee');
		}
		else if ( StimLevel > 0 && AttackChoice < 0.5)
		{
			slog("AI-JHF : DefensiveStance, DetermineAction - DetermineTacticalMove   :"$Self);
			GotoState('DefensiveStance','RangedAttack');
		}
		else 
		{	
			slog("AI-JHF : DefensiveStance, DetermineAction - DetermineTacticalMove   :"$Self);
			GotoState('DefensiveStance','DetermineTacticalMove');
		}
	}

}


//=============================================================================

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
final function PreFireProjectile()
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );

    Spawn(class'DS9_M4RifleMuzzleFlash', self,, WeaponTipLocation);
    PlaySound(M4RiflePrimaryBuildSound, SLOT_None, 1.0, FALSE, 1200.0, 1.0);
}

function FireProjectile(vector StartOffset)
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
    Spawn(RangedProjectile ,self,'',WeaponTipLocation+((CollisionRadius+10)*Vector(Rotation)),Rotator(FireVector));

	PreFireProjectile();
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
	local vector temp;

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
	local vector temp;
	local actor Target;

	if ( Self.IsInState('Frozen') )
		return;

	if ( bShootSpecial ) 
		Target = SpecialTarget;
	else
		Target = Enemy;

	// replot firing vector
	CanFireAtEnemy(FIRE_Waist, Target, DetermineProjectileExtents() );

	FireProjectile( temp );
}

//=============================================================================
//	CrouchAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeaponCrouch()
{
	local vector temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot the firing vector
	CanFireAtEnemy(FIRE_Crouch,	,DetermineProjectileExtents());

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

	if ( Ang < 0.9 )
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
		slog("AI-JHF : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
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
	C3DGetAttachPtCoords( 'GunTip', SecProjStart, SecRotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'GunWhipPoint';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Bashed';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'',SecProjStart,	Self.Rotation);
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
