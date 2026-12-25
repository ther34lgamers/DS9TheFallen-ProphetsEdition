//=============================================================================
//
//	DS9_Obsidian_Snow.
//
//=============================================================================

class DS9_Obsidian_Snow expands DS9_ObsidianOrder;


//=============================================================================
//
//	Resources
//
//=============================================================================
#exec MESH C3DIMPORT	MESH=Obsidian_Snow	C3DFILE=MODELS\ds9_Obsidian_Snow.c3d CHARSCALE=96
#exec MESH C3DALTMESH	MESH=Obsidian_Snow	ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=Obsidian_Snow	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=Obsidian_Snow BONE=Thumb1-L H11=-0.258819 H12=-0.965926 H13=0.000000 H21=0.965926 H22=-0.258819 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Snow BONE=Thumb1-L R11=0.115874 R12=0.642932 R13=-0.757108 R21=-0.988649 R22=0.001251 R23=-0.150248 R31=-0.095652 R32=0.765923 R33=0.635778 R41=-0.894344 R42=-0.425443 R43=2.990566 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Obsidian_Snow BONE=Thumb2-L H11=-0.173648 H12=-0.984809 H13=0.000000 H21=0.984809 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Snow BONE=Thumb2-L R11=0.019953 R12=0.992780 R13=-0.118289 R21=-0.868718 R22=0.075780 R23=0.489480 R31=0.494910 R32=0.092992 R33=0.863955 R41=-0.000000 R42=0.000000 R43=3.004696 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=Obsidian_Snow BONE=Thumb1-R H11=0.984810 H12=0.173648 H13=0.000000 H21=-0.173648 H22=0.984810 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Snow BONE=Thumb1-R R11=0.841311 R12=-0.353521 R13=0.408971 R21=0.367024 R22=0.928993 R23=0.048016 R31=-0.396899 R32=0.109704 R33=0.911306 R41=-2.983151 R42=-0.805470 R43=0.058079 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=Obsidian_Snow BONE=Thumb2-R H11=0.906308 H12=0.422618 H13=0.000000 H21=-0.422618 H22=0.906308 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=Obsidian_Snow BONE=Thumb2-R R11=0.133653 R12=-0.989668 R13=0.051961 R21=0.844009 R22=0.086189 R23=-0.529362 R31=0.519414 R32=0.114606 R33=0.846804 R41=0.000000 R42=-0.000000 R43=3.004694 RFLAG=4

#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=FireRunF			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=MelPnchR			Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=MelKickR			Time=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=Obsidian_Snow SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireGunTipLoc		ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireCrchGunTipLoc	ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireRunBGunTipLoc	ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireRunFGunTipLoc	ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireRunLGunTipLoc	ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=Obsidian_Snow NAME=FireRunRGunTipLoc	ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05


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
	Extents.X = 5;
	Extents.Y = 5;
	Extents.Z = 5;

	AltExtents.X = 5;
	AltExtents.Y = 5;
	AltExtents.Z = 5;

	Super.PostBeginPlay();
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
	local Actor Beam;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
	Beam = Spawn(RangedProjectile ,self,'',WeaponTipLocation, Rotator(FireVector));
	if ( Beam != None )
	{
		DS9_CardassianPhaserFX(Beam).AutoStopFireTimeForAiPawn=Level.TimeSeconds+0.05;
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
	local actor  Target;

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
		log("AI : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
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
	C3DGetAttachPtCoords( 'GunTip', ProjStart, Rotation );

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
