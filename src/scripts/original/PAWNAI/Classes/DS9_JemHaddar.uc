
//=============================================================================
//
//	DS9_JemHaddar.
//
//=============================================================================

class DS9_JemHaddar expands DS9_JemHadar;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=jemhaddar			C3DFILE=MODELS\ds9_jemhaddar.c3d CHARSCALE=100
#exec MESH C3DALTMESH	MESH=jemhaddar			ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=jemhaddar			ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=jemhaddar BONE=Thumb1-L H11=0.258819 H12=0.965927 H13=0.000000 H21=-0.965927 H22=0.258819 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=jemhaddar BONE=Thumb1-L R11=0.267922 R12=0.444418 R13=-0.854818 R21=-0.925827 R22=-0.126738 R23=-0.356069 R31=-0.266581 R32=0.886810 R33=0.377497 R41=0.287185 R42=1.442780 R43=2.282443 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=jemhaddar BONE=Thumb2-L H11=-0.173648 H12=-0.984808 H13=0.000000 H21=0.984808 H22=-0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=jemhaddar BONE=Thumb2-L R11=-0.125389 R12=0.976806 R13=0.173589 R21=-0.729619 R22=-0.209352 R23=0.651022 R31=0.672262 R32=-0.045023 R33=0.738944 R41=-0.000000 R42=0.000000 R43=2.452308 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=jemhaddar BONE=Thumb1-R H11=0.000000 H12=-1.000001 H13=0.000000 H21=1.000001 H22=0.000000 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=jemhaddar BONE=Thumb1-R R11=0.972755 R12=0.155292 R13=0.172239 R21=-0.177331 R22=0.976715 R23=0.120900 R31=-0.149451 R32=-0.148146 R33=0.977626 R41=-2.121749 R42=0.388906 R43=1.917642 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=jemhaddar BONE=Thumb2-R H11=-0.258820 H12=0.965927 H13=0.000000 H21=-0.965927 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=jemhaddar BONE=Thumb2-R R11=0.021098 R12=-0.961452 R13=-0.274174 R21=0.813558 R22=0.175905 R23=-0.554243 R31=0.581105 R32=-0.211364 R33=0.785904 R41=-0.000000 R42=0.000000 R43=2.452310 RFLAG=4

#exec MESH NOTIFY MESH=JemHaddar SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddar SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=JemHaddar SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=JemHaddar SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddar SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddar SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=JemHaddar SEQ=MelPnchR			TIME=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemHaddar SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemHaddar SEQ=MelKickR			TIME=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemHaddar SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=JemHaddar SEQ=BlownF				TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddar SEQ=BlownB				TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddar SEQ=BlownR				TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddar SEQ=BlownL				TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddar SEQ=Death2				TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddar SEQ=Death1				TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=JemHaddar SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddar SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=JemHaddar NAME=FireGunTipLoc		ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=JemHaddar NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=JemHaddar NAME=FireCrchGunTipLoc	ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=JemHaddar NAME=FireRunBGunTipLoc	ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=JemHaddar NAME=FireRunFGunTipLoc	ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=JemHaddar NAME=FireRunLGunTipLoc	ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=JemHaddar NAME=FireRunRGunTipLoc	ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat) int		GunWhipDamage;
var(AI_MeleeCombat) int		GunWhipMomentum;
var(AI_MeleeCombat) int		KickDamage;
var(AI_MeleeCombat)	int		KickMomentum;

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
	Extents.X = 20;
	Extents.Y = 20;
	Extents.Z = 5;

	AltExtents.X = 20;
	AltExtents.Y = 20;
	AltExtents.Z = 5;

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
	local actor		Beam;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
	Spawn(class'DS9_M4RifleMuzzleFlash', self,, WeaponTipLocation);
	Beam = Spawn(RangedProjectile, self, '', WeaponTipLocation, Rotator(FireVector));
	if ( Beam != None )
		DS9_JemRifleProj(Beam).PlayDummySound(1.0, 2304);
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
	CanFireAtEnemy(FIRE_Shoulder, Enemy, DetermineProjectileExtents());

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
	CanFireAtEnemy(FIRE_Shoulder, Enemy, DetermineProjectileExtents());

	FireProjectile( temp );
}

//=============================================================================
//	StandingAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeapon()
{
	local Vector Temp;
	local Actor Target;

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

	if ( Ang < 0.8 )
		return;

	// replot firing vector
	CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents());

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
		slog("AI-JH : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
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
	local vector	ProjStart;
	
	local Rotator	secRotation;
	local vector	secProjStart;

	slog("AI-JH : GunWhip");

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



//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
