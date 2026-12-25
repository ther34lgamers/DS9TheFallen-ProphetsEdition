
//=============================================================================
//
//	DS9_CardassianSoldier.
//
//=============================================================================

class DS9_CardassianSoldier expands DS9_Cardassian;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=CardassianSoldier		C3DFILE=MODELS\DS9_CardassianSoldier.c3d CHARSCALE=95
#exec MESH C3DALTMESH	MESH=CardassianSoldier		ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=CardassianSoldier		ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=CardassianSoldier BONE=Thumb1-L H11=0.000000 H12=1.000000 H13=0.000000 H21=-1.000000 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianSoldier BONE=Thumb1-L R11=-0.084081 R12=0.505478 R13=-0.858734 R21=-0.994996 R22=-0.089284 R23=0.044867 R31=-0.053992 R32=0.858208 R33=0.510455 R41=0.251957 R42=1.287968 R43=2.813693 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=CardassianSoldier BONE=Thumb2-L H11=-0.342020 H12=-0.939693 H13=0.000000 H21=0.939693 H22=-0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianSoldier BONE=Thumb2-L R11=0.237645 R12=0.952524 R13=0.190329 R21=-0.752135 R22=0.056453 R23=0.656590 R31=0.614672 R32=-0.299188 R33=0.729840 R41=-0.000000 R42=-0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=CardassianSoldier BONE=Thumb1-R H11=-0.087156 H12=-0.996195 H13=0.000000 H21=0.996195 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianSoldier BONE=Thumb1-R R11=0.781117 R12=-0.383238 R13=0.492969 R21=0.075608 R22=0.841749 R23=0.534581 R31=-0.619817 R32=-0.380291 R33=0.686469 R41=-2.548857 R42=0.870300 R43=1.709408 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=CardassianSoldier BONE=Thumb2-R H11=-0.173649 H12=0.984809 H13=0.000000 H21=-0.984809 H22=-0.173649 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=CardassianSoldier BONE=Thumb2-R R11=0.471212 R12=-0.676040 R13=0.566510 R21=0.864675 R22=0.227303 R23=-0.447969 R31=0.174075 R32=0.700933 R33=0.691659 R41=0.000000 R42=-0.000000 R43=2.452311 RFLAG=4

#exec MESH NOTIFY MESH=CardassianSoldier SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=FireRunF			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=MelPnchR			Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=MelKickR			Time=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=CardassianSoldier SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=CardassianSoldier SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireGunTipLoc		ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireCrchGunTipLoc	ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireRunBGunTipLoc	ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireRunFGunTipLoc	ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireRunLGunTipLoc	ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=CardassianSoldier NAME=FireRunRGunTipLoc	ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05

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

	AltExtents.X = 10;
	AltExtents.Y = 10;
	AltExtents.Z = 10;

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

//=============================================================================
// Animation Transition Functions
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
		Beam.PlayDummySound(1.0, 2048);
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

	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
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
