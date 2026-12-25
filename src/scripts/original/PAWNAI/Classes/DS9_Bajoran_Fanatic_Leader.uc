
//=============================================================================
//
//	DS9_Bajoran_Fanatic_Leader.
//
//=============================================================================

class DS9_Bajoran_Fanatic_Leader expands DS9_PawnAI;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=BajFanaticLead	C3DFILE=MODELS\ds9_BajoranFanaticLeader.c3d CHARSCALE=89
#exec MESH C3DALTMESH	MESH=BajFanaticLead	ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=BajFanaticLead	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=BajFanaticLead BONE=Thumb1-L H11=0.984808 H12=-0.173648 H13=0.000000 H21=0.173648 H22=0.984808 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanaticLead BONE=Thumb1-L R11=0.025302 R12=0.176259 R13=-0.984019 R21=-0.977551 R22=-0.201603 R23=-0.061247 R31=-0.209176 R32=0.963478 R33=0.167201 R41=-0.076099 R42=0.856942 R43=2.120253 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajFanaticLead BONE=Thumb2-L H11=-0.906309 H12=0.422618 H13=0.000000 H21=-0.422618 H22=-0.906309 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanaticLead BONE=Thumb2-L R11=0.193559 R12=0.978658 R13=0.069041 R21=-0.847893 R22=0.131463 R23=0.513611 R31=0.493573 R32=-0.157953 R33=0.855241 R41=-0.000000 R42=-0.000000 R43=2.452310 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=BajFanaticLead BONE=Thumb1-R H11=0.996195 H12=0.087156 H13=0.000000 H21=-0.087156 H22=0.996195 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanaticLead BONE=Thumb1-R R11=0.862763 R12=-0.096752 R13=0.496299 R21=-0.130957 R22=0.905292 R23=0.404141 R31=-0.488389 R32=-0.413664 R33=0.768370 R41=-2.054463 R42=0.073441 R43=0.940270 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=BajFanaticLead BONE=Thumb2-R H11=-0.984808 H12=-0.173648 H13=0.000000 H21=0.173648 H22=-0.984808 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=BajFanaticLead BONE=Thumb2-R R11=0.226150 R12=-0.942439 R13=0.246305 R21=0.543719 R22=-0.087670 R23=-0.834677 R31=0.808225 R32=0.322683 R33=0.492595 R41=0.000000 R42=-0.000000 R43=2.452308 RFLAG=4

#exec MESH NOTIFY MESH=BajFanaticLead SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=FireShldr			TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=Throw				TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=MelPnchR			TIME=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=MelKickR			TIME=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=BajFanaticLead SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkb				TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkb				TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkf				TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkf				TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkl				TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkl				TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkr				TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=walkr				TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=BajFanaticLead SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireGunTipLoc			ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireCrchGunTipLoc		ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireRunBGunTipLoc		ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireRunFGunTipLoc		ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireRunLGunTipLoc		ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=BajFanaticLead NAME=FireRunRGunTipLoc		ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05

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
	Extents.X = 10;
	Extents.Y = 10;
	Extents.Z = 10;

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
		DS9_CardassianPhaserFX(Beam).PlayDummySound(1.0, 2048);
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
	C3DGetAttachPtCoords( 'GunTip', SecProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'', projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'GunWhipPoint';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Bashed';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', SecProjStart,	Self.Rotation);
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
