
//=============================================================================
//
//	DS9_ObsidianOfficer.
//
//=============================================================================

class DS9_ObsidianOfficer expands DS9_ObsidianOrder;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=ObsidianOfficer	C3DFILE=MODELS\ds9_ObsidianOfficer.c3d CHARSCALE=97
#exec MESH C3DALTMESH	MESH=ObsidianOfficer	ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=ObsidianOfficer	ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=ObsidianOfficer BONE=Thumb1-L H11=-0.087156 H12=0.996197 H13=0.000000 H21=-0.996197 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=ObsidianOfficer BONE=Thumb1-L R11=-0.137223 R12=0.348666 R13=-0.927151 R21=-0.988812 R22=-0.103537 R23=0.107412 R31=-0.058543 R32=0.931511 R33=0.358971 R41=0.251967 R42=1.287962 R43=2.813722 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=ObsidianOfficer BONE=Thumb2-L H11=-0.342020 H12=-0.939694 H13=0.000000 H21=0.939694 H22=-0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=ObsidianOfficer BONE=Thumb2-L R11=0.254110 R12=0.960245 R13=0.115622 R21=-0.792989 R22=0.138408 R23=0.593312 R31=0.553721 R32=-0.242453 R33=0.796627 R41=0.000000 R42=0.000000 R43=2.452307 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=ObsidianOfficer BONE=Thumb1-R H11=0.087156 H12=-0.996195 H13=0.000000 H21=0.996195 H22=0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=ObsidianOfficer BONE=Thumb1-R R11=0.975227 R12=-0.027002 R13=0.219632 R21=-0.014483 R22=0.982627 R23=0.185116 R31=-0.220812 R32=-0.183707 R33=0.957877 R41=-2.548856 R42=0.870319 R43=1.709398 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=ObsidianOfficer BONE=Thumb2-R H11=-0.087156 H12=0.996196 H13=0.000000 H21=-0.996196 H22=-0.087156 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=ObsidianOfficer BONE=Thumb2-R R11=0.063514 R12=-0.958415 R13=0.278225 R21=0.942994 R22=-0.033628 R23=-0.331111 R31=0.326698 R32=0.283394 R33=0.901641 R41=-0.000000 R42=-0.000000 R43=2.452310 RFLAG=4

#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=FireShldr		TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=Throw			TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=MelPnchR			TIME=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=MelKickR			TIME=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		

#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=ObsidianOfficer SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireGunTipLoc		ATTACHPT=GunTip SEQ=Fire		TIME=0.05
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireShldrGunTipLoc	ATTACHPT=GunTip SEQ=FireShldr	TIME=0.05
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireCrchGunTipLoc	ATTACHPT=GunTip SEQ=FireCrch	TIME=0.05
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireRunBGunTipLoc	ATTACHPT=GunTip SEQ=FireRunB	TIME=0.05
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireRunFGunTipLoc	ATTACHPT=GunTip SEQ=FireRunF	TIME=0.05
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireRunLGunTipLoc	ATTACHPT=GunTip SEQ=FireRunL	TIME=0.05
#exec MESH PREATTACH MESH=ObsidianOfficer NAME=FireRunRGunTipLoc	ATTACHPT=GunTip SEQ=FireRunR	TIME=0.05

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
	
    DisruptorFireMechanism = Spawn( class'DS9_CardDisruptorFiringMechanism', Self,'', WeaponTipLocation, Rotator(FireVector) );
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
	local actor Target;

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
	local Rotator	Rotation, secRotation;
	local vector	ProjStart, secProjStart;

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
