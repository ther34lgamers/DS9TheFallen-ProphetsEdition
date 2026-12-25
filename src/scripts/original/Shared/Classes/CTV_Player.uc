//---------------------------------=
// CTV_Player.
// Perform all player character IK & bone manipulation functions
//---------------------------------=
class CTV_Player expands CTVE_PlayerPawn
	abstract;

// *************************************
// *********** FOLEY SOUNDS ************
// *************************************

// Foley sounds - Linked at run time
#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Foley_SFX.uax
#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Screams3_SFX.uax
#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Feet_SFX.uax
#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Punches_SFX.uax

var sound S_ClamberSound;
var sound S_FootStepWaterDeep[2];

var(Foley) Sound S_FootStepNormal[6]; // Footsteps are organized... 2xwalk 2xrun 1xstop 1xland
var(Foley) Sound S_FootStepMetal[6];
var(Foley) Sound S_FootStepWood[6];
var(Foley) Sound S_FootStepWater[6];
var(Foley) Sound S_FootStepSnow[6];
var(Foley) Sound S_FootStepMud[6];
var(Foley) Sound S_FootStepRock[6];
var(Foley) Sound S_FootStepGrass[6];
var(Foley) Sound S_FootStepGravel[6];
var(Foley) Sound S_FootStepCarpet[6];
var(Foley) Sound S_BodyFall[2];
//var(Foley) Sound S_HandImpact[2];
var(Foley) Sound S_PunchImpact[2];
var(Foley) Sound S_KickImpact[2];
var(Foley) Sound S_BoneImpact[2];
var(Foley) Sound S_SwordImpact[2];
var(Foley) Sound S_MeleeMiss[2];
var(Foley) Sound S_FemalePain[2];
//var(Foley) Sound S_FemaleDie[2];
var(Foley) Sound S_MalePain[2];
var(Foley) Sound S_MaleDie[2];
var(Foley) Sound S_MaleBreath[4];
//var(Foley) Sound S_FemaleBreath[4];
var(Foley) Sound S_MaleGasp[3];
//var(Foley) Sound S_FemaleGasp[3];
var(Foley) Sound S_MaleExertion; //[2];
var(Foley) Sound S_MaleDrown[3];

// *************************************
// ********** Constants ****************
// *************************************

const PunchDamage = 4;
const ChopDamage = 35;
const MissedChopDamage = 2;
const KickDamage = 5;
const PunchMomentum = 80;
const ChopMomentum = 51;
const KickMomentum = 100;
const BatlethDamage = 10;
const BatlethMomentum = 200;
const JemLanceDamage = 10;
const JemLanceMomentum = 200;

const cChopAttackAngleThreshold = 0.8;
const cChopAttackRadiusThreshold = 15.0;

const MaxTwister=60.0;
const MaxBackBend=40.0;
const MaxBackTwist=18.0;
const cAutoTargetRange=2000.0;
const cAutoTargetAngle=0.85;
const cAutoTargetMinDistance=50.0;
const WeaponChangeSpeed=3.0;

// *************************************
// ********* Structs *******************
// *************************************

struct IKChain
{
	var bool	bLocked, bOverride;
	var float	OverrideLifeSpan;
	var vector	OverridePos;
	var float	MaxPosBlendVal, MaxRotBlendVal;
	var float	PosBlendVal, RotBlendVal;
	var vector	Pos;
	var rotator	Rot;
	var bool	bPosTargetSet, bRotTargetSet;
	var name	IKPosTarget, IKRotTarget;
};

// *************************************
// ************* IK ********************
// *************************************

const IK_LArm = 0;
const IK_RArm = 1;
const IK_LLeg = 2;
const IK_RLeg = 3;

var IKChain IKChains[4];

// Misc.
var float	PitchDegrees;
var float	IKLatency;
var float	IKRecoil;
var bool	bBatlethAttached;
var bool	bJemLanceAttached;
var bool	bJemLanceAltFire;
var bool	bUsingFlashLight;
var float	LastFeetPivotZ;
var CTVE_Weapon IKWeapon;

// Foot alignment
var bool	bStationary;
var bool	bFeetAligned;
var vector	LFootAlignment;
var vector	RFootAlignment;
var name	AlignmentAnim;
var bool	bLHanging, bRHanging;

// Left Arm
var bool	bDoLeftArmWeaponIK;
var vector	IK_LeftArmWeaponPos;
var rotator	IK_LeftHandWeaponRot;

//Right Arm
var bool	bDoRightArmWeaponIK;
var vector	IK_RightArmWeaponPos;
var rotator	IK_RightHandWeaponRot;

// *************************************
// ********** Bone Manipulation ********
// *************************************

var float BackTwist;
var float HipTwist;
var float BackBend;
var float NeckBend;

var rotator Twister;
var bool	bTwisterCatchUp;

var rotator LFootRotator;
var rotator RFootRotator;

// *************************************
// ******** Weapon Manipulation ********
// *************************************

var class<Inventory> DefaultWeapon;
var float	WeaponSwitch;
var Weapon	OldWeapon;
var bool	bWeaponObstructed;

// *************************************
// ******* Auto Targetting *************
// *************************************

var vector	WeaponTipLocation;
var rotator WeaponRotation;
var rotator WeaponTipRotation;
var rotator PlayerRotation;
var rotator AutoTargetDeltaRotation;
var actor	WeaponTarget;
var actor	OldWeaponTarget;
var float	AutoTargetHeightAdjuster;
var float	AutoTargetRange;
var float	AutoTargetAngle;
var bool	bAutoTargetLockedOn;

// *************************************
// *********** Misc ********************
// *************************************

var int		MeleeDamage;
var int		MeleeMomentum;
var CTV_PlayerMeleeProjectile MeleeProjectile;
var float	OldTime;
var actor	fighterActor;	// hack to get baj fighter auto targetted

var mesh	AltMeshes[3];

//var actor PivotMarker;
//var actor WeaponMarker;

//=============================================================================
//=============== Initialization & Core Functions =============================
//=============================================================================

//---------------------------------
function PostBeginPlay()
//---------------------------------
{
	Super.PostBeginPlay();

	// temp kludge
	DefaultFOV = DesiredFOV;	// somethin is setting default to 100 while desired is 90

	InitIK();

	FindFighter();
}

//---------------------------------
function PlayerTick( float deltaTime )
//---------------------------------
{
	Super.PlayerTick( deltaTime );

	CheckForHidingSpots();				// update if the player is concealed
}

//---------------------------------
function FindFighter()
//---------------------------------
{
	local actor a;
	foreach AllActors( class'Actor', A )
	{
		if( A.IsA( 'Baj_StrikeFighter' ) )
			fighterActor = A;
	}
}

//---------------------------------
function texture GetCrosshairTexture()
//---------------------------------
{
	switch( myHud.Crosshair )
	{
		case 0:		return texture'CH_APCX';	break;
		case 1:		return texture'CH_BPCX';	break;
		case 2:		return texture'CH_CPCX';	break;
		case 3:		return texture'CH_DPCX';	break;
		case 4:		return texture'CH_EPCX';	break;
		case 5:		return texture'CH_FPCX';	break;
		case 6:		return texture'CH_GPCX';	break;
	}

	return None;
}

//---------------------------------
function InitPlayerStart()
//---------------------------------
{
	local CTVE_Director D;

	if( PlayerStart == None )
		log("PLAYER: INIT PLAYER START - FAILED TO FIND PLAYERSTART" );
	else
		log("PLAYER: INIT PLAYER START - " $PlayerStart $ " - with Tag: " $ PlayerStart.Tag );

	EquipInventory();

	// If a valid player start was found, set inventory and weapons
	if ( PlayerStart != None )
	{
		if( PlayerStart.Tag == 'Intro' )
			Level.bIntroLevel = true; // kludge - many cinematics in this map

		bNeverSwitchOnPickup=True;
		bNeverAutoSwitch=True;
		//Spawn HUD early
		if ( (Viewport(Player) != None) && (HUDType != None) )
			myHUD = spawn(HUDType, self);
		// Fade up time
		DesiredFlashFog = vect(0,0,0);
		CTV_Hud(myHud).FadeIn( PlayerStart.FadeUpTime );
		// Start with a cut-scene?
		if ( PlayerStart.StartingDirector != '' )
		{
			foreach AllActors( class 'CTVE_Director', D, PlayerStart.StartingDirector )
			{
//				PlaySound(TestSound,,1.0);
				D.Trigger( self, None );
				break;
			}
		}
		// Set to beam in
		if ( PlayerStart.bPlayBeamInEffect )
		{
			bHidden=true;
			GotoState('Frozen');
			SetTimer(PlayerStart.PauseBeforeBeamIn+0.01,false);
		}
		// Play any opening sound track
		if ( PlayerStart.OpeningSoundTrack != None )
			CurrentMusic = PlayerStart.OpeningSoundTrack;

		PlayerStart.InitAtLoad(); // send events and do schtuff
	}

	GetDataBank();				// if we don't have one ( from a load ) then we make one

//	Test code
//	PivotMarker = Spawn( class'CTV_Marker',,, Location);
//	WeaponMarker = Spawn( class'CTV_Marker',,, Location);
}

//-----------------------------------------
function ChangePhaserFrequency( int delta )
//-----------------------------------------
{
	local Inventory Inv;

	Inv = Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( 'DS9_Phaser' ) )
		{
			CTV_Weapon( Inv ).ChangeModulationFrequency( delta );
			break;
		}
		Inv = Inv.Inventory;
	}
}

//---------------------------------
function bool CheckForWeaponObstruction( optional bool bUseThisFirePos, optional vector FirePos )
//---------------------------------
{
	local vector HitLocation, HitNormal;
	local float Extra;
	local rotator Dummy;

	bWeaponObstructed = false;
	// Get the firepoint, we're going to see whether the weapon cannot be fired because it's poking in geometry
	if ( Weapon != None && !Weapon.bChangeWeapon && CTVE_Weapon(Weapon).bUseIK )
	{
		if ( !bUseThisFirePos )
			Weapon.C3DGetAttachPtCoords( 'FirePoint', FirePos, Dummy );
		Extra = ((VSize2D(Velocity) * Level.DeltaTime)+2.0f);
		FirePos += vector(Weapon.Rotation) * Extra;
		FirePos += vector(Rotation) * Extra;
		if ( Trace( HitLocation, HitNormal, FirePos, Location, false ) != None )
			bWeaponObstructed = true;
	}
//	log( Level.TimeSeconds $" WO: " $bWeaponObstructed $" " $Location $" - " $FirePos );

	return bWeaponObstructed;
}
//---------------------------------
event C3DPreRender()
//---------------------------------
{
//	CheckForWeaponObstruction();
//	if ( Weapon != None )
//		UpdateWeaponTip( Weapon.ProjectileSpeed );
}

//---------------------------------
function bool IsFlashLightOn()
//---------------------------------
{
	local Inventory Inv;

	Inv = Inventory;
	while( Inv != None )
	{
		if( Inv.IsA('DS9_FlashLight') && Inv.IsInState('Activated') )
			return true;
		Inv = Inv.Inventory;
	}
	return false;
}

//---------------------------------
function UpdatePlayerIK()
//---------------------------------
{
	local rotator Rot;
	local float DeltaTime;

	C3DUpdateAnimationState( self );

	// Check if we're using the flashlight
	bUsingFlashLight = IsFlashLightOn() && WeaponSwitch == 0.0 && ( IsInState('PlayerWalking') || IsInState('PlayerSwimming') || IsInState('PlayerActivate') );

	// Calculate how much time has elapsed since last update
	DeltaTime = Level.TimeSeconds - OldTime;
	OldTime = Level.TimeSeconds;
	IKLatency = FClamp( DeltaTime * 8.0, 0.0, 1.0 ); //*0.6

	// Set up the default rotations based upon view and player rotation
	WeaponRotation = Rotation;
	if ( IsInState('PlayerWalking') )
		WeaponRotation.Pitch = ViewRotation.Pitch;
	WeaponTipRotation = WeaponRotation;
	PlayerRotation = Rotation;
	PlayerRotation.Pitch = ViewRotation.Pitch;

	// Auto Target Assist. May alter weapon and character rotation
	AutoTarget( DeltaTime );

	// Set up IK variables
	PitchDegrees = PlayerRotation.Pitch;
	if ( PitchDegrees > 32767 ) PitchDegrees -= 65536;
	if ( PitchDegrees < -32768 ) PitchDegrees += 65536;
	PitchDegrees *= (-360.0/65536.0);

	// Jem lance code
	bJemLanceAltFire = bUsingJemLance && MeleeType != MT_None;
	if ( bJemLanceAltFire )
		IKChains[IK_RArm].RotBlendVal = 0.05;

	// Set up weapon IK overriders
	bDoLeftArmWeaponIK =	(IsInState('PlayerWalking') || (IsInState('PlayerActivate') && ActivateAnimation == '')) &&
							GetAnimGroup(AnimSequence) != 'Jumping' &&
							Weapon != None &&
							!CTVE_Weapon(Weapon).bSingleHanded &&
							CTVE_Weapon(Weapon).bUseIK &&
							PitchDegrees < CTVE_Weapon(Weapon).IK_LeftHandRelease &&
							!bWeaponObstructed &&
							!bJemLanceAltFire && 
							( (!bIsCrouching && PitchDegrees > -80 && PitchDegrees < 80) || (bIsCrouching && PitchDegrees > -50 && PitchDegrees < 50) );
	bDoRightArmWeaponIK =	bUsingFlashLight ||
							( Weapon != None &&
							CTVE_Weapon(Weapon).bUseIK &&
							!bJemLanceAltFire );
//	bDoLeftArmWeaponIK =	false;

	// Bend the back dependent upon view rotation (before twist)
	ApplyBackBend( DeltaTime );

	// Apply any back twist
	ApplyBackTwist( DeltaTime );

	// Apply feet alignment
	ApplyFeetAlignment( DeltaTime );

	// Focus the head on a target?
	ApplyHeadRotation( DeltaTime );

	// Apply the actual weapon IK
	ApplyWeaponIK( DeltaTime );

	// Apply and blend the IK
	BlendIK( DeltaTime );

//	Rot = rotator(VRand());
//	C3DApplyWorldRotation( 'Bip01_Ponytail1', Rot );
//	C3DApplyWorldRotation( 'Bip01_Ponytail11', Rot );

	if ( Weapon != None )
		OldWeapon = Weapon;
	OldWeaponTarget = WeaponTarget;
}

//=============================================================================
//=============== HUD Functionality ===========================================
//=============================================================================

//---------------------------------
exec function Tricorder()
//---------------------------------
{
	if( CTV_Hud( myHud ) != None && Health > 0 )
	CTV_Hud( myHud ).ToggleTricorder();
}

//---------------------------------
exec function ToggleHud()
//---------------------------------
{
	if( CTV_Hud( myHud ) != None )
	CTV_Hud( myHud ).ToggleHud();
}

//---------------------------------
exec function Communicator()
//---------------------------------
{
	if( CTV_Hud( myHud ) != None && Health > 0 )
	CTV_Hud( myHud ).ToggleCommunication();
}

//---------------------------------
exec function DropBeacon()
//---------------------------------
{
	if( CTV_Hud( myHud ) != None )
	CTV_Hud( myHud ).HudEvent( 30 ); // drop beacon, this will be changed through CTV_Hud - michel
}

//=============================================================================
//================= Misc ======================================================
//=============================================================================

//---------------------------------
function SpawnFootprint( Vector loc, bool bLeftFoot, Actor A )
//---------------------------------
{
	local CTV_Footprint print;
	local vector HitLocation, HitNormal;
	local vector x, y, z;
	local rotator r;
	local float theSize;
	
	if( Trace( hitLocation, hitNormal, loc - Vect( 0, 0, 50 ), loc , false ) != Level )
		return;	// can't find ground so forget it

	x = HitNormal;
	z = Vector( A.Rotation ) * -1;
	z /= VSize( z );
	y = z Cross x;

	r = OrthoRotation( x, y, z );

	theSize = class'CTV_Footprint'.default.DrawScale * 1.75;

	if( CTV_Female( A ) != None )
		theSize *= 0.75;

	if( bLeftFoot )
		SpawnDecal( hitLocation, rotator(hitnormal), Texture'CTV_Footprint_Left', theSize, vect(1,0,0) >> A.Rotation ); // New Decal Code
	else
		SpawnDecal( hitLocation, rotator(hitnormal), Texture'CTV_Footprint_Right', theSize, vect(1,0,0) >> A.Rotation ); // New Decal Code

//	print = Spawn( class'CTV_Footprint', DecalManager, , hitLocation + hitNormal, r );
//	if( bLeftFoot )
//		print.LeftFoot();		// default to right so set it to left print if left foot down

}

//---------------------------------
function BeamOut()
//---------------------------------
{
	Spawn( class'CTV_TransporterBeamOut', self, , Location );
	GotoState( 'Frozen' ); // the beam out doesn't kick this in until next tick so do it now or anim won't work
	PlayWaiting();
}

//---------------------------------
function CheckForHidingSpots()
//---------------------------------
{
	local CTV_PlayerHiding A;

	bHiddenFromAI = false;		// set true if in any

	if( Level.TimeSeconds - LastFireTime < 8.0 )
		return; // still visible since we just fired

	ForEach TouchingActors( class'CTV_PlayerHiding', A )
		bHiddenFromAI = true;	
}

//=============================================================================
//================== Weaponry & Inventory =====================================
//=============================================================================

//---------------------------------
function EquipInventory()
//---------------------------------
{
	local Inventory	  NewInv;
	local int i;
	local int checkCount;

	if( bPreserveInventory )
	{
		bPreserveInventory = false;	// next time we will clear unless set again by a ctve_endlevel actor

		if( Weapon != None )
			Weapon.bHidden = false; // should be visible but isn't - hmmmmmm

		return; // we already have our items from the previous load
	}

	// we are going to get a fresh batch of items from the playerstart
	// first we clean out any items that traveled over from a previous level
	while( Inventory != None )
	{
		++checkCount;
		Inventory.Destroy(); // keep striking from the list until done
	
		if( checkCount > 1000 )
		{
			log( "ERROR: EquipInventory() infinite loop." );
			break;	// this failed somehow
		}
	}

	if ( PlayerStart != None )
	{
		// Set weapons
		for ( i = 0; i < ArrayCount(PlayerStart.Weapons); i++ )
		{
			if ( PlayerStart.Weapons[i] != None )
			{
				if ( Inventory == None || Inventory.CanPickUp( PlayerStart.Weapons[i] ) )
				{
					NewInv = Spawn( PlayerStart.Weapons[i] );
					NewInv.SpawnCopy(self);

					if( NewInv.IsA( 'DS9_FederationPhaserMines' ) )
						bStartsWithMines = true;
				}
			}
		}
		// Set inventory
		for ( i = 0; i < ArrayCount(PlayerStart.Items); i++ )
		{
			if ( PlayerStart.Items[i] != None )
			{
				if ( Inventory == None || Inventory.CanPickUp( PlayerStart.Items[i] ) )
				{
					NewInv = Spawn( PlayerStart.Items[i] );
					NewInv.SpawnCopy(self);
				}
			}
		}
	}
	else
	{
		NewInv = Spawn(DefaultWeapon);

		if( NewInv != None )	// this is none though DefaultWeapon seems ok - not sure why - michel
			NewInv.SpawnCopy(self);
	}

	DoHolsterWeapon();	// michel - I need to separate the exec command so I can determine whether to holster or just close weapon menu - Michel
}

//---------------------------------
function ProcessMeleeAttack( float DeltaTime )
//---------------------------------
{
	if ( Weapon != None || !IsInState('PlayerWalking') )
	{
		MeleeTimer = 0.0;
	}
	else
	{
		MeleeTimer = FMax( 0.0, MeleeTimer - DeltaTime );
	}
}

//---------------------------------
function PlaySwoosh()
//---------------------------------
{
	PlayFoleySound( FS_MeleeMiss, 0.05 );
}

//---------------------------------
function vector GetChopPos()
//---------------------------------
{
	local vector ChopPos;

	// Calculcate the position of the chopping hand
	ChopPos = Location;
	ChopPos.Z += CollisionHeight*0.7;
	ChopPos += (vector(Rotation)*CollisionRadius*2.0);

	return ChopPos;
}

//---------------------------------
function SpawnMeleeProjectile( Name AttachPoint, int Damage, int Momentum, name DamType )
//---------------------------------
{
	local Rotator	Rotation;
	local vector	ProjStart;

	MeleeProjectile = spawn( class'CTV_PlayerMeleeProjectile',self);
	if ( MeleeProjectile != None )
	{
		PlayFoleySound( FS_MeleeMiss, 0.05 );
		MeleeProjectile.AttachmentPoint = AttachPoint;
		MeleeProjectile.DamType = DamType;
		MeleeProjectile.ProjectileDamage = Damage;
		MeleeProjectile.ProjectileMomentum = Momentum;
		MeleeProjectile.ImpactSound = None;
	}
	else
		CTV_Human(self).StopMeleeAttack();
}

//---------------------------------
function ChopImpact()
//---------------------------------
{
	local actor A;
	local CTVE_Pawn P;
	local vector ChopPos, NeckPos, HitLocation, Dir, PDir;
	local float AttackAngle;

	ChopPos = GetChopPos();

	if ( !PointCheck( ChopPos ) )
	{
		PlayFoleySound( FS_PunchImpact );
	}
	else
	{
		// See if we have a pawn to hit
		foreach RadiusPawns( None, A, 60 )
		{
			P = CTVE_Pawn(A);
			if ( P != None && P.Health > 0 )
			{
				// Make sure the chopping hand is within this pawns collision cylinder, so we know we should do *some* damage
				if ( ChopPos.Z > (P.Location.Z-P.CollisionHeight) && ChopPos.Z < (P.Location.Z+P.CollisionHeight) )
				{
					// Set the HitLocation for the damage function
					Dir = vector(Rotation);
					PDir = vector(P.Rotation);
					HitLocation = P.Location - Dir * P.CollisionRadius;
					// See if we actually hit the guys neck
					NeckPos = P.Location;
					NeckPos.Z += P.CollisionHeight*0.7;
					NeckPos -= (PDir*P.CollisionRadius*0.5);
					if ( VSize(ChopPos-NeckPos) < cChopAttackRadiusThreshold )
					{	
						// Check that the angle of attack is within the threshold (30')
						AttackAngle = Dir dot PDir;
						if ( AttackAngle > cChopAttackAngleThreshold )
						{
//							log("Angle:" $AttackAngle $" Dist:" $AttackDist $" Damage:" $ProjectileDamage );
							P.TakeDamage( ChopDamage, self, HitLocation, Dir*ChopMomentum, 'chopped' );
							PlaySound( S_BoneImpact[1], SLOT_None, 2.0, false, 400.0, 0.95 + FRand()*0.1 );
//							PlayFoleySound( FS_BoneImpact );
							break;
						}
					}
					P.TakeDamage( MissedChopDamage, self, HitLocation, Dir*ChopMomentum, 'chopped' );
					PlayFoleySound( FS_PunchImpact );
					break;
				}
			}
		}
	}
	CTV_Human(self).StopMeleeAttack();
}

//---------------------------------
function MeleeImpact()
//---------------------------------
{
	if ( MeleeProjectile != None )
		MeleeProjectile.MeleeImpact();
}

//---------------------------------
exec function SelectNextWeapon()
//---------------------------------
{
	if( CTV_Hud( myHud ) != None )
	CTV_Hud( myHud ).HandleNextWeaponEvent();
}

//---------------------------------
exec function SelectPrevWeapon()
//---------------------------------
{
	if( CTV_Hud( myHud ) != None )
	CTV_Hud( myHud ).HandlePrevWeaponEvent();
}

//---------------------------------
function bool CanChangeWeapon( bool Up )
//---------------------------------
{
//	log(Level.TImeSeconds $" WO: " $bWeaponObstructed $" " $Location);

	if ( bLookAround )
		return false;

	if ( Weapon == None || bUsingBatleth )
		return true;

	if ( Up )
	{
		if ( WeaponSwitch < 1.0 )
			return false;
	}
	else
	{
		if ( WeaponSwitch > 0.0 )
			return false;
	}

	return true;
}

//---------------------------------
function RecordLine( String newLine, String Speaker, int code )
//---------------------------------
{
	local Inventory Inv;
	Inv = Inventory;

	while( Inv != None )
	{
		if( CTV_DataBank( Inv ) != None )
		{
			CTV_DataBank( Inv ).RecordLine( newLine, Speaker, code );
			return;
		}
		Inv = Inv.Inventory;
	}
}

//---------------------------------
function GetDataBank()
//---------------------------------
{
	local Inventory Inv;
	local bool bHasDataBank;
	Inv = Inventory;

	while( Inv != None )	// check if we already have one
	{
		if( CTV_DataBank( Inv ) != None )
			bHasDataBank = True;
		Inv = Inv.Inventory;
	}

	if( ! bHasDataBank )	// if we don't, make one ( an empty log )
	{
		Inv = Spawn( class'CTV_DataBank' );
		Inv.SpawnCopy( self );
	}
}



//---------------------------------
function Inventory BeamDownItem( vector Loc, optional class<Inventory> theClass, optional string classString )
//---------------------------------
{
	local vector v;
	local vector HitLocation, HitNormal;
	local Actor theItem;

	v = Loc;

	if( VSize( v - Level.Player.Location ) < 10 )
	{
		v += Vector( Level.Player.Rotation ) * 60;
		v += VRand() * 40;
		v.z = Level.Player.Location.Z;
	}
		
	if( ! PointCheck( v ) ) // if no good spot, spawn at player's feet where we know geometry is valid
	{
		v = Loc;
		v.Z -= Level.Player.CollisionHeight;
	}
	else
	{
		if( Trace( HitLocation, HitNormal, v - Vect( 0, 0, 200 ), v, false ) != Level )
		{
			v = Loc;
			v.Z -= Level.Player.CollisionHeight;
		}
		else
		{
			v = HitLocation;
		}
	}
	
	if( classString != "" )
	{
		theItem = SpawnUsingString( classString, None, , v );
	}
	else
		theItem = Spawn( theClass, None,  , v );

	theItem.TransporterBeamIn( class'CTV_TransporterBeamIn' , theItem );

	return( Inventory(theItem) );
}

//=============================================================================
//=================== Bone Manipulation =======================================
//=============================================================================

//---------------------------------
function SlideOffLedge( float DeltaTime, bool Left, bool Right, vector LFootPos, vector RFootPos )
//---------------------------------
{
	local int		i, AirCount;
	local actor		HitActor;
	local vector	HitLocation, HitNormal;
	local vector	SlideDir, Offset, Start, End, Extent;
	local float		RadOffset;

	// Try shooting a smaller axis aligned cube into the floor to determine solid footing
	RadOffset = CollisionRadius * 0.55;
	Start = Location;
	Start.Z -= (CollisionHeight-1);
	End = Start;
	End.Z -= (CollisionRadius - RadOffset + 2.0);
	Extent.X = RadOffset;
	Extent.Y = RadOffset;
	Extent.Z = 1.0;
	HitActor = Trace( HitLocation, HitNormal, End, Start, true, Extent );
	if ( HitActor == None || (Left && Right) )
	{
		if ( Left && !Right )
		{
			AirCount = 2;
			Start = LFootPos;
			End = RFootPos;
			End.Z = Start.Z;
			End += (End-Start);
			HitActor = Trace( HitLocation, HitNormal, End, Start, false );
			if ( HitActor != None && HitNormal dot Normal(End-Start) < 0.0 )
				SlideDir = HitNormal;
			else
				SlideDir = Normal(Start-End);
		}
		else if ( Right && !Left )
		{
			AirCount = 2;
			Start = RFootPos;
			End = LFootPos;
			End.Z = Start.Z;
			End += (End-Start);
			HitActor = Trace( HitLocation, HitNormal, End, Start, false );
			if ( HitActor != None && HitNormal dot Normal(End-Start) < 0.0 )
				SlideDir = HitNormal;
			else
				SlideDir = Normal(Start-End);
		}
		else
		{
			// Try tracing a box at each corner of the axis-aligned collision cube. If any are in air, start sliding.
			Offset = vect(1,1,0);
			RadOffset = CollisionRadius*0.5;
			Extent.X = RadOffset;
			Extent.Y = RadOffset;
			Extent.Z = 1.0;
			RadOffset = sqrt(RadOffset*RadOffset*2.0);
			for ( i = 0; i < 4; i++ )
			{
				Start = Location + (Offset*RadOffset);
				Start.Z -= (CollisionHeight-1);
				End = Start;
				End.Z -= RadOffset;
				HitActor = Trace( HitLocation, HitNormal, End, Start, true, Extent );
				if ( HitActor == None )
				{
					AirCount++;
					SlideDir += Offset;
				}
				Offset = Offset >> rot(0,16384,0);
			}	
		}
	}

	// Only add on slide dir if the current velocity is not opposing it
	if ( AirCount > 0 && VSize(Velocity) < 10.0 || (Normal(Velocity) dot Normal(SlideDir)) > -0.7 )
		Velocity += (SlideDir * DeltaTime * 1000.0);
}

//	R.Yaw = -HipTwist * 182.0;
//	Rot += R;
//	log("ROT: " $Rot );

//		FootNormal = FootNormal << FootRot;
//		R = rot(-16384,0,0);
//		FootNormal = FootNormal >> R;

//---------------------------------
function bool CalcFootZ( bool bLeftFoot, name BoneName, out vector FootPos, out rotator FootRot, out vector FootNormal, out float FootZ )
//---------------------------------
{
	local vector	Start, End, HitLocation, HitNormal, LocalNormal, BoxOffset, Extents;
	local rotator	R;
	local float		XYDiff, ZDiff;
	local bool		bHanging;
	local actor		HitActor;

	// Get the feet positions
	C3DGetJointWorldPos( BoneName, FootPos, FootRot );
	// Override with stored positions?
	if ( bFeetAligned )
		if ( bLeftFoot )
			FootPos = (LFootAlignment >> Twister) + Location + PrePivot;
		else
			FootPos = (RFootAlignment >> Twister) + Location + PrePivot;
	
	// Determine whether feet are on floor (rather than animating)
	XYDiff = VSize2D( FootPos - (Location + PrePivot) );
	ZDiff = FootPos.Z - (Location.Z + PrePivot.Z - CollisionHeight);

//	if ( !bLeftFoot )
//		log("BW: " $bWobbling $" Z: " $ZDiff $" P: " $FootPos );

//	log("XY: " $XYDiff $"  Z: " $ZDiff );

	if ( XYDiff < (CollisionRadius*1.5) && ZDiff < 12.0 /*&& ( FootRot.Pitch < 5000 || FootRot.Pitch > 60536 )*/ ) // Foot bone is about 7 units above ground
	{
		BoxOffset = (vect(6,0,0) >> FootRot);
		Start = FootPos;
		Start += BoxOffset;
		Start.Z = Location.Z;
		End = Start;
		End.Z -= (CollisionHeight + 30);

		if ( !PointCheck( Start, vect(6,6,1) ) )
			Extents = vect(0,0,0);
		else
			Extents = vect(6,6,1);

		if ( Extents.X == 0 && !PointCheck( Start ) )
		{
			FootNormal = vect(0,0,1);
			FootZ = Location.Z - CollisionHeight;
//			log("abort: " $(FootZ-(Location.Z-CollisionHeight)) );
		}
		else
		{
			HitActor = Trace( HitLocation, FootNormal, End, Start, true, Extents );
			if ( HitActor != None )
			{
				// If we hit a surface higher than the floor the foot must be sticking out of the bounding box, trace using a point instead
				if ( (HitLocation.Z-2.5) > (Location.Z-CollisionHeight) )
					HitActor = Trace( HitLocation, FootNormal, End, Start, true );
				// Make sure we still have a good hit
				if ( HitActor != None )
				{
					FootZ = HitLocation.Z-2.0; //4.0; //2.5;
					HitLocation.Z -= ((1.0-FootNormal.Z) * 7.2);
					LocalNormal = FootNormal << FootRot;
					R = rot(-16384,0,0);
					LocalNormal = LocalNormal >> R;
					R = rotator(LocalNormal);
					R.Roll = R.Yaw;
					R.Yaw = 0;
//					log("hit: " $(FootZ-(Location.Z-CollisionHeight)) );
				}
			}
			// If we didn't have a good hit, hang foot
			if ( HitActor == None )
			{
				FootNormal = vect(0,0,1);
				R = rot(-5000,0,0);
				FootZ = End.Z;
				if ( bStationary ) //GetAnimGroup(AnimSequence) == 'Waiting' || GetAnimGroup(AnimSequence) == 'Wobbling' )
					bHanging = true;
//				log("hang: " $(FootZ-(Location.Z-CollisionHeight)) );
			}
		}
	
		FootRot += R;
		if ( bStationary ) //GetAnimGroup(AnimSequence) == 'Waiting' || GetAnimGroup(AnimSequence) == 'Wobbling' )
			FootZ = fmax( -24, FootZ-(Location.Z-CollisionHeight) );
		else
			FootZ = fmax( -12, FootZ-(Location.Z-CollisionHeight) );
	}

//	log("XY:" $XYDiff $" Z:" $ZDiff $" FZ:" $FootZ $" PP:" $PrePivot.Z );
	return bHanging;
}

//	LFootRotator = InterpolateRotation( LFootRotator, LFootRot, IKLatency );
//	C3DApplyWorldRotation( 'Bip01_L_Foot', LFootRotator );

//	RFootPos.Z -= (FeetPivotZ-RFootZ);

//	if ( false ) //VSize2D(Velocity) < 10 /*GetAnimGroup(AnimSequence) == 'Waiting'*/ )
//	{
//		FootAdjust = vect(0.3,-0.3,0) * FeetDiff;
//		LFootNormal = LFootNormal << Rotation;
//		FootAdjust -= ((LFootNormal dot FootAdjust) * LFootNormal);
//		FootAdjust.Z *= 1.5;
//		LFootPos += FootAdjust;
//	}


//---------------------------------
function ApplyFeetAlignment( float DeltaTime )
//---------------------------------
{
	local vector	LFootPos, RFootPos, LFootNormal, RFootNormal, FootAdjust, LocalLFootPos, LocalRFootPos;
	local rotator	LFootRot, RFootRot;
	local float		LFootZ, RFootZ, FeetPivotDiff, FeetDiff;
	local bool		bReverse, bTestSlide, bLIKActive, bRIKActive, bO;

	bStationary = ( VSize(Velocity) < 1.0 && Physics == PHYS_Walking );

	if ( !bStepped && Health > 0 && /*(IsInState('PlayerWalking') || IsInState('PlayerActivate')) &&*/ Physics == PHYS_Walking )
	{
		bTestSlide = true;

		// Get the feet positions
		bLHanging = CalcFootZ( true,  'Bip01_L_Foot', LFootPos, LFootRot, LFootNormal, LFootZ );
		bRHanging = CalcFootZ( false, 'Bip01_R_Foot', RFootPos, RFootRot, RFootNormal, RFootZ );

		bReverse = (DuckStage != DST_Standing && DuckStage != DST_DuckToStand); //bIsCrouching;

		// Set up foot stores?
		if ( bStationary )
		{
			if ( bFeetAligned )
			{
				if ( AlignmentAnim != AnimSequence && !bWobbling )
					bFeetAligned = false;
			}
			else if ( GetAnimGroup(AnimSequence) == 'Waiting' && AnimFrame >= 0.0 )
			{
				LFootAlignment = (LFootPos-(Location+PrePivot)) << Twister;
				RFootAlignment = (RFootPos-(Location+PrePivot)) << Twister;
				AlignmentAnim = AnimSequence;
				bFeetAligned = true;
			}
			// Set to wobble?
			bWobbling = ( (bLHanging || bRHanging) && bFeetAligned );
		}
		else
		{
			bFeetAligned = false;
			bWobbling = false;
		}

//		log("Anim: " $AnimSequence $"  Frame: " $AnimFrame $"  LFootZ: " $LFootZ $"  RFootZ: " $RFootZ $"  LFootPos: " $LFootPos $"  RFootPos: " $RFootPos $"  Hanging: " $bLHanging $":" $bRHanging $"  bFeetAligned: " $bFeetAligned $"  AlignAnim: " $AlignmentAnim );

		// Adjust the FeetPivot
		if ( (LFootZ < 0.0 && (!bLHanging || RFootZ < 0.0)) || (RFootZ < 0.0 && (!bRHanging || LFootZ < 0.0)) )
		{
			if ( bReverse || bWobbling )
				LastFeetPivotZ = fmax( LFootZ, RFootZ );
			else
				LastFeetPivotZ = fmin( LFootZ, RFootZ );
		}
		else if ( LFootZ > 0.0 && RFootZ > 0.0 )
			LastFeetPivotZ = 0.0;
	}
	else
	{
		bWobbling = false;
//		if ( Physics != PHYS_None )
			LastFeetPivotZ = 0.0;
	}

	// Set the feet pivot offset (actually moves the mesh relative to the collision cylinder)
	FeetPivotDiff = (LastFeetPivotZ-FeetPivotZ) * fmin(1.0,IKLatency*1.0);
	FeetPivotZ += FeetPivotDiff;
	LocationOffset.Z -= FeetPivotDiff;

	// Set IK for bent leg, or straight leg if crouching
	if ( abs(LFootZ-RFootZ) > 2.0 && !bWobbling )
	{
		if ( LFootZ < 0.0 && RFootZ == LastFeetPivotZ )
		{
			bLIKActive = true;
			FeetDiff = (LFootZ - FeetPivotZ); // * 1.5;
			LFootPos.Z += FeetDiff;
			LocalLFootPos = (LFootPos-Location) << Rotation;
			if ( !bReverse )
				IKChains[IK_LLeg].MaxPosBlendVal = FClamp( FeetDiff / 8, 0.0, 1.0 );
			else
				IKChains[IK_LLeg].MaxPosBlendVal = 1.0;
//			PivotMarker.SetLocation( (LFootPos>>Rotation)+Location ); //DEBUG
		}
		else if ( RFootZ < 0.0 && LFootZ == LastFeetPivotZ )
		{
			bRIKActive = true;
			FeetDiff = (RFootZ - FeetPivotZ); // * 1.5;
			RFootPos.Z += FeetDiff;
			LocalRFootPos = (RFootPos-Location) << Rotation;
			if ( !bReverse )
				IKChains[IK_RLeg].MaxPosBlendVal = FClamp( FeetDiff / 8, 0.0, 1.0 );
			else
				IKChains[IK_RLeg].MaxPosBlendVal = 1.0;
//			PivotMarker.SetLocation( (RFootPos>>Rotation)+Location ); //DEBUG
		}
	}

	// Constrain foot rotation
	if ( LFootZ < 0.0 )
		ConstrainRotation( 6000, 32768, 4000, LFootRot );
	if ( RFootZ < 0.0 )
		ConstrainRotation( 6000, 32768, 4000, RFootRot );

	// Set IK
	BlendIKChain( DeltaTime, IKChains[IK_LLeg], bLIKActive, LFootZ < 0.0, false, LocalLFootPos, LFootRot );
	BlendIKChain( DeltaTime, IKChains[IK_RLeg], bRIKActive, RFootZ < 0.0, false, LocalRFootPos, RFootRot );

	// Slide off ledge if precariously balanced?
	if ( bTestSlide )
		SlideOffLedge( DeltaTime, bLHanging, bRHanging, LFootPos, RFootPos );
}

// Apply any back bend effects
//---------------------------------
function ApplyBackBend( float DeltaTime )
//---------------------------------
{
	local float Degrees, Spine, Neck, LArm, RArm;
	local bool	bLookDown;
	local name AnimGroup;

	AnimGroup = GetAnimGroup(AnimSequence);

	Degrees = (MaxBackBend/180.0*PitchDegrees);
	if ( Weapon != None )
		Degrees *= WeaponSwitch;

	bLookDown = ( Degrees > 0.0 );

//	log("AnimGroup: " $AnimGroup $" " $AnimSequence );
	if ( IsInState('PlayerWalking') || IsInState('PlayerHanging') || IsInState('PlayerClimbing') || IsInState('PlayerSwimming') )
	{
		switch (AnimGroup)
		{
			case 'Walking':
			case 'Running':
				Spine = 0.6;
				Neck = 0.7;
				break;
			case 'Ducking':
				if ( bIsCrawling )
					Neck = 0.7;
				else if ( bLookDown )
				{
//					Spine = 0.5;
					Neck = 1.0;
				}
				else
				{
					Spine = 1.0;
					Neck = 0.5;
				}
				break;
			case 'Climbing':
			case 'Hanging':
				if ( bLookDown )
					Neck = 4.0;
				else
					Neck = 1.0;
				break;
			case 'Turning':
			case 'Waiting':
				if ( bIsCrouching )
				{
					if ( bIsCrawling )
						Neck = 0.7;
					else if ( bLookDown )
					{
//						Spine = 0.5;
						Neck = 1.0;
					}
					else
					{
						Spine = 1.0;
						Neck = 0.5;
					}
				}
				else if ( !IsInState('PlayerSwimming') || bOnWaterSurface )
				{
					Neck = 0.7;
					Spine = 0.7;
				}
				break;
			case 'Clambering':
			case 'Swimming':
			case 'TakeHit':
			case 'Jumping':
			case 'Falling':
			case 'Dodge':
				break;
		};
	}

	BackBend += ( ((Degrees*Spine)-BackBend) * IKLatency );
	NeckBend += ( ((Degrees*Neck)-NeckBend) * IKLatency );

	C3DApplyRotation('Bip01_Spine',		'Pitch', BackBend * 0.66 );
	C3DApplyRotation('Bip01_Spine1',	'Pitch', BackBend * 0.66 );
	C3DApplyRotation('Bip01_Spine2',	'Pitch', BackBend * 0.66 );
//	C3DApplyRotation('Bip01_Neck',		'Pitch', NeckBend );
	C3DApplyRotation('Bip01_Head',		'Pitch', NeckBend );

//	log("BackBend: " $BackBend $" NeckBend: " $NeckBend );
	C3DApplyRotation('Bip01_L_UpperArm','Roll', -((BackBend*2.0)/*+NecKBend*/) );
	C3DApplyRotation('Bip01_R_UpperArm','Roll',  ((BackBend*2.0)/*+NeckBend*/) );

	// Ledge hanging adjustment
	if ( IsInState('PlayerHanging') )
	{
		C3DApplyRotation( 'Bip01_L_UpperArm', 'Yaw', HangingAdjust.X );
		C3DApplyRotation( 'Bip01_R_UpperArm', 'Yaw', -HangingAdjust.X );
	}
}

// Apply roll to spine to assist double handed weapons
//---------------------------------
function ApplyBackTwist( float DeltaTime )
//---------------------------------
{
	local vector	Dir;
	local float		Degrees, Diff, NewBackTwist, BackTwistScalar, SpineTwist;
	local rotator	RTemp;
	local bool		bRunTwist;

	Twister.Pitch = Rotation.Pitch;
	Twister.Roll = Rotation.Roll;

	// If we're running / walking at an angle, twist the legs
	if ( IsInState('PlayerWalking') && VSize2D(Velocity) > 1 &&
		 (AnimSequence == 'runf' || AnimSequence == 'runb' ||
		  AnimSequence == 'walkf' || AnimSequence == 'walkb' ||
		  AnimSequence == 'sneakf' || AnimSequence == 'sneakb' ||
		  AnimSequence == 'wadef' || AnimSequence == 'wadeb' ||
		  AnimSequence == 'crchwalkf' || AnimSequence == 'crchwalkb') )
	{
		Dir = Velocity;
		Dir.Z = 0;
		Diff = Dir dot vector(Rotation);
		if ( Abs(Diff) > 1 )
		{
			if ( Diff >= 0.0 )
				RTemp = rotator(Dir);
			else
				RTemp = rotator(-Dir);
			Twister.Yaw = RTemp.Yaw;
			bRunTwist = true;
		}
//		log("Twister: " $Twister.Yaw $" D: " $Dir $" S: " $VSize2D(Velocity) $" DF: " $Diff );
	}

	// Twister can differ from ViewRotation up to a certain amount before locking back to center.
	Degrees = PlayerRotation.Yaw - Twister.Yaw;
	while ( Degrees > 32767 ) Degrees -= 65536;
	while ( Degrees < -32768 ) Degrees += 65536;
	Degrees *= (360.0 / 65536.0);
//	log("Degrees: " $Degrees $" PY: " $PlayerRotation.Yaw $" TY: " $Twister.Yaw );

	if ( !bRUnTwist )
	{
		// If we're not waiting or turning, force catch up
		if ( GetAnimGroup(AnimSequence) != 'Waiting' && GetAnimGroup(AnimSequence) != 'Turning' ||
			 (DuckStage != DST_Standing && DuckStage != DST_Ducking) ||
			 !IsInState('PlayerWalking') || bWobbling )
		{
			if ( Abs( Degrees ) > 1 )
				bTwisterCatchUp = true;
			Twister.Yaw = PlayerRotation.Yaw; // ViewRotation
			Degrees = 0.0;
		}
		// If we've twisted over a certain amount, smooth catch up
		else if ( Abs( Degrees ) > ( MaxTwister * ( (MaxBackBend-Min(abs(BackBend*1.8),MaxBackBend)) / MaxBackBend ) ) )
		{
			PlayTurning();
//			if ( Degrees > 0 )
//				PlayAnim('TurnR',2.0,0.1);
//			else
//				PlayAnim('TurnL',2.0,0.1);
			bTwisterCatchUp = true;
			Twister.Yaw = PlayerRotation.Yaw; // ViewRotation
			Degrees = 0.0;
		}
	}
	// Smooth catch up, or lock at degrees?
	if ( bTwisterCatchUp || bRunTwist )
	{
		Diff = Degrees - HipTwist;
		if ( Abs(Diff) < 1 )
		{
			bTwisterCatchUp = false;
			HipTwist = Degrees;
		}
		else
			HipTwist += ( Diff * IKLatency );
	}
	else
	{
		HipTwist = Degrees;
	}

	// DEBUG: Uncomment these two lines to disable twister
//	Twister = ViewRotation; //DEBUG
//	HipTwist = 0; //DEBUG

	// Back Twist for double handed weapons
	if ( bDoLeftArmWeaponIK )
	{
		BackTwistScalar = ((MaxBackBend-Min(abs(BackBend*CTVE_Weapon(Weapon).IK_BackTwistScalar),MaxBackBend))/MaxBackBend);
		NewBackTwist = MaxBackTwist * BackTwistScalar;
		if ( bIsCrouching )
			NewBackTwist *= 0.3;
	}
	else
		NewBackTwist = 0.0;

	BackTwist += ( (NewBackTwist-BackTwist) * IKLatency );
	SpineTwist = BackTwist + HipTwist * 0.5;

	RTemp.Yaw = -HipTwist * 182.0;
//	C3DApplyWorldRotation( 'Bip01'/*'Dummy-Main'*/, RTemp );
	C3DApplyWorldRotation( 'root'/*'Dummy-Main'*/, RTemp );

	RTemp.Yaw = SpineTwist * 182.0;
	RTemp.Roll = -SpineTwist * (BackBend / MaxBackBend) * 182.0;
	C3DApplyWorldRotation( 'Bip01_Spine1', RTemp );
	C3DApplyWorldRotation( 'Bip01_Spine2', RTemp );

	RTemp.Yaw = -BackTwist * 182.0;
//	RTemp.Roll = -BackTwist * (BackBend / MaxBackBend) * 182.0;
	C3DApplyWorldRotation( 'Bip01_Neck', RTemp );

	RTemp.Roll = 0.0;
	C3DApplyWorldRotation( 'Bip01_Head', RTemp );

}

// Make head look at any intended target and check head zone changes
//---------------------------------
function ApplyHeadRotation( float DeltaTime )
//---------------------------------
{
	local PointRegion R;
	local vector HeadPos, NosePos, EyePos, LookVector, EyeVector;
	local rotator Rot, BoneRot;

	// Get head bone position and call head zone change if required
	C3DGetJointWorldPos( 'Bip01_Head', HeadPos, BoneRot );
	NosePos = HeadPos + (vect(-3,0,-6) >> BoneRot);
	if ( PointCheck( NosePos ) )
	{
		GetRegion( NosePos, R );
		if ( R.Zone != HeadRegion.Zone )
		{
			HeadZoneChange( R.Zone );
			HeadRegion = R;
		}
	}
//	PivotMarker.SetLocation( HeadPos ); //DEBUG
//	WeaponMarker.SetLocation( NosePos ); //DEBUG
/*
	// If we have a head target, set up the desired rotation
	if ( HeadTarget != None )
	{
		// Create a "additional" rotator to make the head face the target
		EyePos = HeadPos + (vect(-6,0,-6) >> BoneRot);
		EyeVector = vect(0,0,-1) >> BoneRot;
		LookVector = Normal(HeadTarget.Location - EyePos);
		Rot = rotator(LookVector) - rotator(EyeVector);
		// Constrain (God I hate these rotators!)
		if ( Rot.Pitch < 0 )
			Rot.Pitch += 65536;
		if ( Rot.Pitch > 15000 && Rot.Pitch <= 32768 )
			Rot.Pitch = 15000;
		else if ( Rot.Pitch > 32768 && Rot.Pitch < 60000 )
			Rot.Pitch = -5500;
		if ( Rot.Yaw < 0 )
			Rot.Yaw += 65536;
		if ( Rot.Yaw > 12000 && Rot.Yaw <= 32768 )
			Rot.Yaw = 12000;
		else if ( Rot.Yaw > 32768 && Rot.Yaw < 53500 )
			Rot.Yaw = -12000;
	}

	// Smooth rotate the head to the intended rotation
	HeadRotator = InterpolateRotation( HeadRotator, Rot, IKLatency );
	C3DApplyWorldRotation( 'Bip01_Head', HeadRotator );
*/
}

//=============================================================================
//==================== Auto Targetting ========================================
//=============================================================================

//---------------------------------
function GetTrueCollisionData( actor A, out vector TrueLocation, out float TrueCollisionHeight )
//---------------------------------
{
	local vector HitLocation, TraceDir;

	if ( A.IsA('Pawn') )
	{
		HitLocation = A.Location;
		TraceDir = vect(1,0,0);
		Pawn(A).AdjustHitLocation( HitLocation, TraceDir, TrueLocation, TrueCollisionHeight );
	}
	else
	{
		TrueLocation = A.Location;
		TrueCollisionHeight = A.CollisionHeight;
	}
}

// Find the best target that the player is roughly pointing towards.
// Takes into account the "lead" position, which may mean the player cannot IK into position
//---------------------------------
function bool AutoTarget( float DeltaTime )
//---------------------------------
{
	local actor		A, BestActor;
	local vector	WeaponTip, HitLocation, HitNormal, Dir, BestDir, WeaponDir, LeadDir, TrueLocation;
	local rotator	Dummy;
	local float		Distance, Angle, Weight, BestWeight, BestDistance, MaxZ, WeaponRange, BestAngle, TimeToTarget, LeadAngle, SlowestProjectile, TrueCollisionHeight;

	AutoTargetRange = cAutoTargetRange * ( (MyAutoAim * 0.05) + 0.5);
	AutoTargetAngle = 1.0 - (MyAutoAim * 0.1 * (1.0-cAutoTargetAngle));
//	log("ATR:" $AutoTargetRange $" ATA:" $AutoTargetAngle $" MAA:" $MyAutoAim );

//	log("Weapon: " $Weapon $" ATA: " $AutoTargetAngle $" PCH: " $CTV_Weapon(Weapon).ProjectedCrosshair $" PCHH: " $CTV_Weapon(Weapon).ProjectedCrosshair.bHidden $" WS: " $WeaponSwitch );

	if ( Weapon != None && AutoTargetAngle < 1.0 && !Weapon.IsA( 'DS9_Tricorder' ) &&
		 (IsInState('PlayerWalking') || IsInState('PlayerSwimming')) &&
		 CTV_Weapon(Weapon).ProjectedCrosshair != None && /*CTV_Weapon(Weapon).ProjectedCrosshair.bHidden == false &&*/
		 WeaponSwitch == 1.0 &&
         bForceFirstPerson == FALSE )
	{
		WeaponRange = Min( CTV_Weapon(Weapon).CalibrateCrosshairRange*1.2, AutoTargetRange );
		WeaponTip = Weapon.Location;
		WeaponDir = vector(WeaponRotation);

//		log( "xxxxxxxxxxx WT: " $WeaponTip $"   WD: " $WeaponDir );

		// Determine most relevant target - depends on range, importance & angle from current focus
		ForEach RadiusActors( class'actor', A, WeaponRange, Location )
		{
			if ( A.bAutoTarget && A != self )
			if ( CTV_AiPAwn(A)==None || CTV_AiPawn(A).bIsCloaked == False ) // don't track cloaked pawns
			if ( CTVE_Pawn(A) == None || CTVE_Pawn(A).bFriend == False ) // don't track friends
			if ( Pawn( A ) == None || Pawn( A ).Health > 0 )
			if( Level.Player.Weapon.IsA( 'DS9_Tricorder' ) == false || A.ScannableByTricorder() ) // some items have bAutoTarget but no scan info - so we should not lock to them
			{
				GetTrueCollisionData( A, TrueLocation, TrueCollisionHeight );

				if ( CheckFOV( WeaponTip, WeaponRotation, A, WeaponRange, AutoTargetAngle, HitLocation, false, false, TrueLocation.Z-A.Location.Z, TrueCollisionHeight-A.CollisionHeight ) > 0.0  )
				{
					// Calculate a weight based upon the angle between the actors, distance and importance
					Dir = TrueLocation - WeaponTip;
					Distance = VSize(Dir);
					if ( Distance > cAutoTargetMinDistance )
					{
						Angle = WeaponDir dot (Dir/Distance);	// AutoTargetAngle -> 1.0
						Weight = ((Angle-AutoTargetAngle)/(1.0-AutoTargetAngle))*5.0; // 0.0 -> 1.0
						Weight = Weight+(1.0-(Distance/WeaponRange)); // 0.0 -> 1.0
//						log(WeaponTarget $" " $BestWeight $" @ " $A $" - " $Weight $" - " $Distance $" - " $Angle);
						if ( A == WeaponTarget ) // Favour the previous target
							Weight *= 1.05;
						if ( Weight > BestWeight )
						{
							// Double check that this actor's not going so fast as to "lead" too far from this position
							if ( Weapon.ProjectileSpeed > 0 )
								SlowestProjectile = Weapon.ProjectileSpeed;
							if ( Weapon.AltProjectileSpeed > 0 && Weapon.AltProjectileSpeed < Weapon.ProjectileSpeed )
								SlowestProjectile = Weapon.AltProjectileSpeed;
							if ( SlowestProjectile > 0 )
							{
								TimeToTarget = Distance / SlowestProjectile;
								LeadDir = (TrueLocation+(A.Velocity*TimeToTarget)) - WeaponTip;
								LeadAngle = Normal(Dir) dot Normal(LeadDir);
								if ( LeadAngle < 0.9 )
									continue;
							}
							BestAngle = Angle;
							BestDistance = Distance;
							BestWeight = Weight;
							BestActor = A;
							BestDir = Dir;
						}
					}
				}
			}
		}
	}

	//-----------------------------------------------
	// FIGHTER HACK
	//-----------------------------------------------
	// we don't ever want to pick fighter over another actor since this only applies on the bridge and tight confines
	if( BestActor == None && fighterActor != None && VSize( fighterActor.Location - WeaponTip ) < 3000 )
	{
		Dir = fighterActor.Location - WeaponTip;
		Distance = VSize( Dir );
		Angle = WeaponDir dot ( Dir / Distance );
		Weight = ((Angle-AutoTargetAngle)/(1.0-AutoTargetAngle))*5.0; // 0.0 -> 1.0
		if( Angle > 0.9 ) // temp test
		{
			A = Trace( HitLocation, HitNormal, WeaponTip, fighterActor.Location, true );
			if( A == None || A == self )
			{
				BestAngle = Angle;
				BestDistance = Distance;
				BestWeight = Weight;
				BestActor = fighterActor;
				BestDir = Dir;
			}
		}
	}
	//-----------------------------------------------
	// END FIGHTER HACK
	//-----------------------------------------------

	// Latently point to target. If close, lock on. (Finds rotator local to weapon)
	if ( BestActor != None )
	{
		WeaponTarget = BestActor;
		GetTrueCollisionData( WeaponTarget, TrueLocation, TrueCollisionHeight );
		HeadTarget = BestActor;
		HeadTargetTimer = Level.TimeSeconds + 0.5;

		Dir = BestDir << WeaponRotation;
		// BestDistance = Hypotenuse, Dir.X = Adjacent, Dir.Z = Opposite
		// cos = adj / hyp :: cAutoTargetAngle = Dir.X / ? :: ? = Dir.X / cAutoTargetAngle;
		Weight = BestDistance/(VSize2D(Dir)/cAutoTargetAngle); // (hyp/big_hyp) ratio (0.85-1.0)
		Weight = (Weight-cAutoTargetAngle)/(1.0-cAutoTargetAngle);
		AutoTargetHeightAdjuster = FClamp( Weight*10.0, 0.0, 0.85 ); // "Feel" adjustment
		if ( Dir.Z >= 0 )
			AutoTargetHeightAdjuster = -AutoTargetHeightAdjuster;
		BestDir.Z += (TrueCollisionHeight * AutoTargetHeightAdjuster);
		Dir = BestDir << WeaponRotation;
		Dummy = rotator(Dir);
//		log ( "A: " $AutoTargetHeightAdjuster $"W: " $Weight $" D: " $Dir );

		if ( (vector(Dummy) dot vector(AutoTargetDeltaRotation)) > 0.98 )
		{
			bAutoTargetLockedOn = true;
			AutoTargetDeltaRotation = Dummy;
		}
		else
			bAutoTargetLockedOn = false;
	}
	else
	{
		bAutoTargetLockedOn = false;
		WeaponTarget = None;
//		if ( !IsInState('frozen') && HeadTargetTimer < Level.TimeSeconds )
//			HeadTarget = None;
		Dummy = rot(0,0,0);
	}

	// Smooth interpolate
	AutoTargetDeltaRotation = InterpolateRotation( AutoTargetDeltaRotation, Dummy, IKLatency );

	// Adjust the weapon rotation and player rotation
	WeaponRotation += AutoTargetDeltaRotation;
	WeaponTipRotation = WeaponRotation;

//	log( Level.TimeSeconds $" -  WR: " $WeaponRotation $"  WTR: " $WeaponTipRotation $"  bAT: " $bAutoTargetLockedOn $"  Targ: " $WeaponTarget );

	return (BestActor != None);
}

//---------------------------------
function GetWeaponTipData( float ProjectileSpeed, out vector TipLocation, out rotator TipRotation )
//---------------------------------
{
	UpdateWeaponTip( ProjectileSpeed );
	TipLocation = WeaponTipLocation;
	TipRotation = WeaponTipRotation;
//	log("GWTD - T: " $Level.TimeSeconds $" S: " $ProjectileSpeed );
}

//---------------------------------
function UpdateWeaponTip( float ProjectileSpeed )
//---------------------------------
{
	local float		TimeToTarget, TrueCollisionHeight;
	local vector	Pivot, WeaponTargetLead, vTemp, TrueLocation;
	local rotator	Dummy;

	// Force auto target to lock on more accurately (only if locked on)
	if ( Weapon != None && !bUsingBatleth )
	{		
        Weapon.C3DGetAttachPtCoords( 'FirePoint', WeaponTipLocation, Dummy );
		WeaponTipRotation = WeaponRotation;
		if ( WeaponTarget != None && bAutoTargetLockedOn )
		{
			GetTrueCollisionData( WeaponTarget, TrueLocation, TrueCollisionHeight );
			Pivot = TrueLocation;
			// Lead target based on projectile speed
			if ( ProjectileSpeed > 0 )
			{
				TimeToTarget = VSize(Pivot-WeaponTipLocation) / ProjectileSpeed;
				WeaponTargetLead = WeaponTarget.Velocity * TimeToTarget;
			}
			Pivot.Z += AutoTargetHeightAdjuster*TrueCollisionHeight;
			Pivot -= WeaponTipLocation;
			// Check that we're not trying to point outside of our constraints
			vTemp = vector(WeaponRotation);
			if ( Normal(Pivot) dot vTemp > 0.9 )
			{
				Pivot += WeaponTargetLead;
				if ( Normal(Pivot) dot vTemp > 0.9 )
					WeaponTipRotation = rotator(Pivot);
			}

//			log("UWT - T: " $Level.TimeSeconds $" S: " $ProjectileSpeed $" V: " $WeaponTarget.Velocity );
		}
	}
}

//---------------------------------
function float DistanceToLockedTarget()
//---------------------------------
{
	if ( Weapon != None && WeaponTarget != None && bAutoTargetLockedOn )
		return VSize( WeaponTarget.Location - WeaponTipLocation );
	else
		return 0.0;
}

//=============================================================================
//==================== Weapon IK ==============================================
//=============================================================================

//---------------------------------
function SetWeaponIK( CTVE_Weapon W )
//---------------------------------
{
	if ( W == None )
	{
		WeaponSwitch=0.0;
		if ( !bUsingFlashLight )
			W = CTVE_Weapon(OldWeapon);
	}
	IKWeapon = W;

	// Attach or Detach the Batleth
	if ( bUsingBatleth )
	{
		if ( !bBatlethAttached )
		{
			W.C3DAttach( self, 'RightHand', 'RightHand' );
			bBatlethAttached = true;
		}
		return;
	}
	else if ( bBatlethAttached )
	{
		OldWeapon.C3DDetach( self );
		bBatlethAttached = false;
	}

	// Attach or Detach the Jem Lance
	if ( bJemLanceAltFire )
	{
		if ( !bJemLanceAttached )
		{
			W.C3DAttach( self, 'RightHand', 'RightHand' );
			bJemLanceAttached = true;
		}
		return;
	}
	else if ( bJemLanceAttached && IKChains[IK_RArm].PosBlendVal > 0.6 )
	{
		OldWeapon.C3DDetach( self );
		bJemLanceAttached = false;
	}

}


//---------------------------------
function ApplyWeaponIK( float DeltaTime )
//---------------------------------
{
	local vector LHandPos, RHandPos, Pivot, WeaponPos, vTemp, ShoulderPos, FirePos, HitLocation, HitNormal;
	local rotator Rot, BoneRot, Dummy;
	local float	PitchDelta, SwimDelta, SwitchLatency;
	local CTVE_Weapon W;

//	bWeaponObstructed = false;
	W = CTVE_Weapon(Weapon);

	if ( ( W != None || bUsingFlashLight ) && ( bDoRightArmWeaponIK || bJemLanceAltFire ) )
	{
		// Calculate pitch delta to apply to the weapon rotation
		Rot = WeaponRotation;
		PitchDelta = WeaponRotation.Pitch;
		if ( PitchDelta > 32767 ) PitchDelta -= 65536;
		if ( PitchDelta < -32768 ) PitchDelta += 65536;
		// Kludge to fix IK failure when swimming directly down with weapon
		if ( IsInState('PlayerSwimming') && PitchDelta < -6000 )
		{
			SwimDelta = Rotation.Pitch;
			while ( SwimDelta > 32767 ) SwimDelta -= 65536;
			while ( SwimDelta < -32768 ) SwimDelta += 65536;
			SwimDelta /= 3;
			PitchDelta += SwimDelta;
		}
		// Get Shoulder world position
		C3DGetJointWorldPos( 'Bip01_R_UpperArm', ShoulderPos, BoneRot );

		// Flashlight special case
		if ( bUsingFlashLight )
		{
			// Add on upperarm using scaled rotation
			Rot.Pitch = (PitchDelta * ( 80.0/180.0));
			Pivot = ShoulderPos + ( vect(7,4,-16) >> Rot );
			// Add on lowerarm using scaled rotation
			Rot.Pitch += (PitchDelta * ( 60.0/180.0));
			Pivot += ( vect(16,0,10) >> Rot );
			Rot.Pitch = PitchDelta;
		}
		else
		{
			// Get the right arm offset, local to the weapon
			W.C3DGetAttachPtOffset( 'RightHand', RHandPos, IK_RightHandWeaponRot );
			RHandPos.X += IKRecoil;
			// Add on upperarm using scaled rotation
			Rot.Pitch = (PitchDelta * ( W.IK_UpperArmRot/180.0));
			Pivot = ShoulderPos + ( W.IK_UpperArmOffset >> (Rot/**BoneRot*/) );
//			PivotMarker.SetLocation( LadderLocation ); //DEBUG
			// Add on lowerarm using scaled rotation
			Rot.Pitch += (PitchDelta * ( W.IK_LowerArmRot/180.0));
			Pivot += ( W.IK_LowerArmOffset >> Rot );
//			WeaponMarker.SetLocation( Pivot ); //DEBUG
			Rot.Pitch = PitchDelta * W.IK_PivotRatio + (IKRecoil*500.0);
			Rot = Rot * W.IK_PreRotate;
		}
		WeaponPos = Pivot + (-RHandPos >> Rot);

		// Get the firepoint, we're going to see whether the weapon cannot be fired because it's poking in geometry
		if ( W != None && !W.bChangeWeapon && !bUsingBatleth )
		{
			W.C3DGetAttachPtOffset( 'FirePoint', FirePos, Dummy );
			FirePos = (FirePos>>Rot) + WeaponPos;
			CheckForWeaponObstruction( true, FirePos );
//			if ( Trace( HitLocation, HitNormal, FirePos, Location, false ) != None )
//				bWeaponObstructed = true;
		}
//		log(Level.TimeSeconds $" Obstructed Loc: " $bWeaponObstructed $" " $Location );

		// If we're changing weapons move weapon to switch position
		if ( W != None && (W.bChangeWeapon || WeaponSwitch < 1.0 || bWeaponObstructed) )
		{
			// Fade the controlling float
			if ( W.bChangeWeapon )
				WeaponSwitch = fmax( WeaponSwitch-DeltaTime*WeaponChangeSpeed, 0.0 );
			else if ( bWeaponObstructed )
				WeaponSwitch = fmax( WeaponSwitch-DeltaTime*WeaponChangeSpeed, 0.1 );
			else
				WeaponSwitch = fmin( WeaponSwitch+DeltaTime*WeaponChangeSpeed, 1.0 );
			// Find the position we want to fade to
			C3DGetJointWorldPos( 'Bip01_Spine1', Pivot, BoneRot );
			vTemp = vect(15.0,0.0,-4.0);
			vTemp.X += (0.5-Abs(WeaponSwitch-0.5))*20;
			BoneRot.Yaw = Rotation.Yaw;
			BoneRot.Pitch = Rotation.Pitch - 16000;
			BoneRot.Roll = -10000;
			if ( PitchDegrees < 0 )
			{
				vTemp.Z -= PitchDegrees*0.1;
				vTemp.X -= PitchDegrees*0.1;
				if ( PitchDegrees < -80 )
					BoneRot.Pitch -= (PitchDegrees+80)*160;
			}
			Pivot += vTemp>>Rotation;
			Pivot += (-RHandPos)>>BoneRot;
			WeaponPos += (Pivot-WeaponPos)*(1.0-WeaponSwitch);
			Rot = InterpolateRotation( BoneRot, Rot, WeaponSwitch );
			// Fade the mesh to invisible
			if ( bWeaponObstructed && !W.bChangeWeapon )
				W.ScaleGlow = fmin( W.ScaleGlow+DeltaTime*WeaponChangeSpeed, 1.0 );
			else
				W.ScaleGlow = WeaponSwitch;
			if ( W.ScaleGlow == 1.0 )
				W.Style = STY_Normal;
			else
				W.Style = STY_Blended;
		}
	
		// Set weapon position (set velocity the same
		if ( W != None && !bJemLanceAttached )
		{
			W.SetLocation( WeaponPos );
			W.SetRotation( Rot );
			W.Velocity = Velocity;
		}

		// Set hand positions and rotations of the weapon, relative to player
		RHandPos.X -= IKRecoil;
		RHandPos = RHandPos>>Rot;
		RHandPos += (WeaponPos-Location);
		RHandPos = RHandPos<<Rotation;

		if ( bUsingFlashLight )
		{
//			IK_RightArmWeaponPos += (RHandPos-IK_RightArmWeaponPos)*IKLatency;
			IK_RightArmWeaponPos = RHandPos;
		}
		else
		{
			SwitchLatency = fmin(IKLatency+WeaponSwitch,1.0);
			if ( WeaponSwitch != 1.0 )
				IK_RightArmWeaponPos += (RHandPos-IK_RightArmWeaponPos)*SwitchLatency;
			else
				IK_RightArmWeaponPos = RHandPos;
		}

		// Now do left arm
		if ( bDoLeftArmWeaponIK )
		{
			W.C3DGetAttachPtOffset( 'LeftHand', LHandPos, IK_LeftHandWeaponRot );
			LHandPos = LHandPos>>Rot;
			LHandPos += (WeaponPos-Location);
			LHandPos = LHandPos<<Rotation;
			if ( WeaponSwitch != 1.0 )
				IK_LeftArmWeaponPos += (LHandPos-IK_LeftArmWeaponPos)*SwitchLatency;
			else
				IK_LeftArmWeaponPos = LHandPos;
		}

		// Hand rotations
//		IK_RightHandWeaponRot = IK_RightHandWeaponRot - Rot;
//		IK_LeftHandWeaponRot = IK_LeftHandWeaponRot - Rot;

		if ( W != None )
			UpdateWeaponTip( W.ProjectileSpeed );
	}

	SetWeaponIK( W );
	IKRecoil -= IKRecoil*IKLatency;

//	log("WeaponPos: " $W.Location $"  WeaponRot: " $W.Rotation );
}

//---------------------------------
function KillWeaponIK()
//---------------------------------
{
	if ( WeaponSwitch > 0.0 ) WeaponSwitch=0.0;
	if ( IKChains[IK_LArm].PosBlendVal > 0.0 ) IKChains[IK_LArm].PosBlendVal = 0.01;
	if ( IKChains[IK_LArm].RotBlendVal > 0.0 ) IKChains[IK_LArm].RotBlendVal = 0.01;
	if ( IKChains[IK_RArm].PosBlendVal > 0.0 ) IKChains[IK_RArm].PosBlendVal = 0.01;
	if ( IKChains[IK_RArm].RotBlendVal > 0.0 ) IKChains[IK_RArm].RotBlendVal = 0.01;
}

//=============================================================================
//==================== Core IK ================================================
//=============================================================================

//---------------------------------
function InitIK()
//---------------------------------
{
	local int i;

	IKChains[IK_LArm].IKPosTarget = 'LeftArm';
	IKChains[IK_LArm].IKRotTarget = 'LeftHand';
	IKChains[IK_RArm].IKPosTarget = 'RightArm';
	IKChains[IK_RArm].IKRotTarget = 'RightHand';
	IKChains[IK_LLeg].IKPosTarget = 'LeftLeg';
	IKChains[IK_LLeg].IKRotTarget = 'LeftFoot';
	IKChains[IK_RLeg].IKPosTarget = 'RightLeg';
	IKChains[IK_RLeg].IKRotTarget = 'RightFoot';

	for ( i = 0; i < ArrayCount(IKChains); i++ )
	{
		IKChains[i].MaxPosBlendVal = 1.0;
		IKChains[i].MaxRotBlendVal = 1.0;
	}
}

//---------------------------------
function SetPlayerLimbIK( int Limb, vector LocalPos, float Duration )
//---------------------------------
{
	if ( Limb >= 0 && Limb < ArrayCount(IKChains) )
	{
		IKChains[Limb].bOverride = true;
		IKChains[Limb].OverrideLifeSpan = Duration;
		IKChains[Limb].OverridePos = LocalPos;
	}
}

//---------------------------------
function ResetPlayerLimbIK( int Limb )
//---------------------------------
{
	if ( Limb > 0 && Limb < ArrayCount(IKChains) )
	{
		IKChains[Limb].bOverride = false;
		IKChains[Limb].OverrideLifeSpan = 0.0;
	}
}

//---------------------------------
function BlendIKChain( float DeltaTime, out IKChain Chain, bool bPosActive, bool bRotActive, optional bool bWeapon, optional vector NewPos, optional rotator NewRot )
//---------------------------------
{
	local float		PosLatency, RotLatency;
	local vector	PosTarget;

	PosLatency   = IKLatency;
	RotLatency   = FClamp( IKLatency * 2.0, 0.0, 1.0 );

	// Override IK
	if ( Chain.bOverride )
	{
		if ( Chain.OverrideLifeSpan > 0.0 )
		{
			Chain.OverrideLifeSpan -= DeltaTime;
			if ( Chain.OverrideLifeSpan < 0.0 )
				Chain.bOverride = false;
		}
		if ( Chain.bOverride )
		{
			NewPos = Chain.OverridePos;
			bPosActive = true;
			bRotActive = false;
			bWeapon = false;
		}
	}

	// Control latency's
	if ( Chain.PosBlendVal == 0.0 )
		PosLatency = 1.0;
	if ( Chain.RotBlendVal == 0.0 )
		RotLatency = 1.0;
	if ( bWeapon )
	{
		if ( Chain.bLocked )
		{
			PosLatency = 1.0;
			RotLatency = 1.0;
		}
	}
	else
		Chain.bLocked = false;

	// Interpolate to new positions and rotations
	if ( bPosActive )
		Chain.Pos += ((NewPos-Chain.Pos) * PosLatency);
	if ( bRotActive )
		Chain.Rot = InterpolateRotation( Chain.Rot, NewRot, RotLatency );

	// Lock to target if weapon and close enough
	if ( bWeapon && !Chain.bLocked && VSize(NewPos-Chain.Pos) < 1.0 )
		Chain.bLocked = true;

	// Blend and set positional IK
	if ( bPosActive || Chain.PosBlendVal > 0.0 )
	{
		if ( bPosActive )
		{
			// Fading up Pos IK
			if ( Chain.PosBlendVal != Chain.MaxPosBlendVal )
				Chain.PosBlendVal += ((Chain.MaxPosBlendVal-Chain.PosBlendVal) * IKLatency);
		}
		else
		{
			// Fading down Pos IK
			Chain.PosBlendVal -= (Chain.PosBlendVal * IKLatency);
			if ( Chain.PosBlendVal < 0.01 )
			{
				Chain.PosBlendVal = 0.0;
				if ( Chain.bPosTargetSet )
				{
					C3DClearIkTarget( Chain.IKPosTarget );
					Chain.bPosTargetSet = false;
				}
			}
		}

		if ( Chain.PosBlendVal > 0.0 )
		{
			// Set the IK position
			PosTarget = Chain.Pos;
			if ( !bWeapon )
				PosTarget.Z += HeightOffset;
			C3DSetIkTargetPositionAbs( Chain.IKPosTarget, Location+(PosTarget>>Rotation), Chain.PosBlendVal );
			Chain.bPosTargetSet = true;
		}
	}

	// Blend and set rotational IK
	if ( bRotActive || Chain.RotBlendVal > 0.0 )
	{
		if ( bRotActive )
		{
			// Fading up Rot IK
			if ( Chain.RotBlendVal != Chain.MaxRotBlendVal )
				Chain.RotBlendVal += ((Chain.MaxRotBlendVal-Chain.RotBlendVal) * IKLatency);
		}
		else
		{
			// Fading down Rot IK
			Chain.RotBlendVal -= (Chain.RotBlendVal * IKLatency);
			if ( Chain.RotBlendVal < 0.05 )
			{
				Chain.RotBlendVal = 0.0;
				if ( Chain.bRotTargetSet )
				{
					C3DClearIkTarget( Chain.IKRotTarget );
					Chain.bRotTargetSet = false;
				}
			}
		}

		if ( Chain.RotBlendVal > 0.0 )
		{
			// Set the IK rotation
			if ( bWeapon && (Chain.IKRotTarget == 'LeftHand' || Chain.IKRotTarget == 'RightHand') )
			{
				if ( IKWeapon != None )
					C3DSetIkTargetOrientation( Chain.IKRotTarget, IKWeapon, Chain.Rot, Chain.RotBlendVal );
			}
			else
				C3DSetIkTargetOrientationAbs( Chain.IKRotTarget, Chain.Rot, Chain.RotBlendVal );
			Chain.bRotTargetSet = true;
		}
	}

//	log("BIC: " $WeaponSwitch $" " $bPosActive $" " $bRotActive $" : " $Chain.IKPosTarget $" v:" $Chain.Pos $" b:" $Chain.PosBlendVal $"   " $Chain.IKRotTarget $" r:" $Chain.Rot $" b:" $Chain.RotBlendVal );
}

// Update all IK chain positions and rotations (tweened), then blend and set them
//---------------------------------
function BlendIK( float DeltaTime )
//---------------------------------
{

	// Left Hand
	if ( bDoLeftArmWeaponIK && WeaponSwitch > 0.0 )
		BlendIKChain( DeltaTime, IKChains[IK_LArm], true, true, true, IK_LeftArmWeaponPos, IK_LeftHandWeaponRot );
	else
		BlendIKChain( DeltaTime, IKChains[IK_LArm], false, false );

	// Right Hand
	if ( bDoRightArmWeaponIK )
	{
		if ( bUsingFlashLight )
			BlendIKChain( DeltaTime, IKChains[IK_RArm], true, false, true, IK_RightArmWeaponPos );
		else if ( WeaponSwitch > 0.0 )
			BlendIKChain( DeltaTime, IKChains[IK_RArm], true, true, true, IK_RightArmWeaponPos, IK_RightHandWeaponRot );
	}
	else
		BlendIKChain( DeltaTime, IKChains[IK_RArm], false, false );
}

//=============================================================================
//====================== Sounds ===============================================
//=============================================================================

//---------------------------------
function FootStep()
//---------------------------------
{
	if ( GetAnimGroup(AnimSequence) == 'Running' )
		PlayFoleySound( FS_FootStepRun );
	else
		PlayFoleySound( FS_FootStepWalk );
}

//---------------------------------
function Exertion()
//---------------------------------
{
	if ( FRand() > 0.1 )
	{
		if ( FRand() > 0.6 )
			PlayFoleySound( FS_MaleBreath, 0.1 + FRand()*0.05 );
	}
	else
		PlayFoleySound( FS_MaleExertion, 0.1 );
}

//---------------------------------
function HandSlap()
//---------------------------------
{
	if ( IsInState('PlayerHanging') )
		PlayFoleySound( FS_HandImpact, 0.2 );
	else
		PlayFoleySound( FS_HandImpact, 0.5 );
}

//---------------------------------
function BodyFall()
//---------------------------------
{
	PlayFoleySound( FS_BodyFall, 0.3 );
}

//---------------------------------
function PlayTakeHitSound(int Damage, name damageType, int Mult)
//---------------------------------
{
	local float pitchModifier, volumeModifier;

	if( Damage <= 0 )
		return;

	if ( Health > 0 && (Level.TimeSeconds - LastPainSound) < 0.25 )
		return;

	LastPainSound = Level.TimeSeconds;

	if( bMuffledSounds )
	{
		volumeModifier = 0.5;
		pitchModifier = -0.25;
	}

	if ( HeadRegion.Zone.bWaterZone )
		PlayFoleySound( FS_MaleDrown );
	else if ( Health > 0 )
	{
		if ( Damage < (5+Rand(6)) )
			PlayFoleySound( FS_MaleBreath, volumeModifier, , pitchModifier );
		else
			PlayFoleySound( FS_MalePain, volumeModifier, , pitchModifier );
	}
	else
		PlayFoleySound( FS_MaleDie, volumeModifier, , pitchModifier );
}

//---------------------------------
function PlayerPlayFoleySound( Actor A, EFoleySoundType Type, float VolumeModifier, float Radius, optional float optionalPitchModifier )
//---------------------------------
{
	local sound			FoleySound;
	local ESoundSlot	Slot;
	local float			PitchModifier;

//	log("Play Foley: " $A $"   " $Type );

	if( A == None )
	{
		log( "ERROR: CTV_Player: PlayerPlayFoleySound got None for Actor." );
		return;
	}

	// Calculate desired volume and radius
	if ( VolumeModifier == 0.0 )
		VolumeModifier = 1.0;
	if ( Radius == 0.0 )
		Radius = 480.0f; // Default 30 ft

	if ( Type == FS_MalePain && FRand() < 0.4 )
		Type = FS_MaleBreath;
	else if ( Type == FS_FemalePain && FRand() < 0.4 )
		Type = FS_FemaleBreath;

	if ( A.IsA('CTVE_Playerpawn') )
	{
		// KLUDGE: TODO this should query the audio system to know if audio is centered around player
		VolumeModifier *= 1.4;
		// KLUDGE: Force all human sounds to female?
		if ( Type >= FS_MalePain && A.IsA('CTV_Female') )
			PitchModifier = 0.3;
	}

	// Get the sound and volume
	switch( Type )
	{
		case FS_FootStepWalk:
		case FS_FootStepRun:
		case FS_FootStepStop:
		case FS_FootStepLand:
			PlayFootStep( A, Type, VolumeModifier, Radius );
			return;
		case FS_BodyFall:
			FoleySound = S_BodyFall[Rand(ArrayCount(S_BodyFall))];
			break;
		case FS_HandImpact:
			VolumeModifier*=0.3;
		case FS_PunchImpact:
			FoleySound = S_PunchImpact[Rand(ArrayCount(S_PunchImpact))];
			break;
		case FS_KickImpact:
			FoleySound = S_KickImpact[Rand(ArrayCount(S_KickImpact))];
			break;
		case FS_BoneImpact:
			FoleySound = S_BoneImpact[Rand(ArrayCount(S_BoneImpact))];
			break;
		case FS_SwordImpact:
			FoleySound = S_SwordImpact[Rand(ArrayCount(S_SwordImpact))];
			break;
		case FS_MeleeMiss:
			FoleySound = S_MeleeMiss[Rand(ArrayCount(S_MeleeMiss))];
			break;
		case FS_MalePain:
			Slot = SLOT_Pain;
			FoleySound = S_MalePain[Rand(ArrayCount(S_MalePain))];
			break;
		case FS_FemalePain:
			Slot = SLOT_Pain;
			FoleySound = S_FemalePain[Rand(ArrayCount(S_FemalePain))];
			break;
		case FS_FemaleDie:
			PitchModifier = 0.3;
		case FS_MaleDie:
			Slot = SLOT_Pain;
			FoleySound = S_MaleDie[Rand(ArrayCount(S_MaleDie))];
			break;
		case FS_FemaleBreath:
			PitchModifier = 0.3;
		case FS_MaleBreath:
			Slot = SLOT_None;
			VolumeModifier*=0.2;
			FoleySound = S_MaleBreath[Rand(ArrayCount(S_MaleBreath))];
			break;
		case FS_FemaleGasp:
			PitchModifier = 0.3;
		case FS_MaleGasp:
			Slot = SLOT_Pain;
			FoleySound = S_MaleGasp[Rand(ArrayCount(S_MaleGasp))];
			break;
		case FS_FemaleExertion:
			PitchModifier = 0.3;
		case FS_MaleExertion:
			Slot = SLOT_Pain;
			FoleySound = S_MaleExertion; //[Rand(ArrayCount(S_MaleExertion))];
			break;
		case FS_FemaleDrown:
			PitchModifier = 0.3;
		case FS_MaleDrown:
			Slot = SLOT_Pain;
			FoleySound = S_MaleDrown[Rand(ArrayCount(S_MaleDrown))];
			break;
	}

	// Use dialogue engine instead?
	if ( A.IsA('Pawn') && Slot != SLOT_None && A.Speaker_Tag != '' && Type >= FS_MalePain )
	{
		switch( Type )
		{
			case FS_MalePain:
			case FS_FemalePain:
				A.PlayDialog("PAN");
				break;
			case FS_MaleDie:
			case FS_FemaleDie:
				if( Pawn( A ) != None )
				{
					if( Pawn(A).HeadRegion.Zone.bWaterZone )
						A.PlayDialog("DWN");
					else
						A.PlayDialog("DIE");
				}
				break;
			case FS_MaleGasp:
			case FS_FemaleGasp:
				A.PlayDialog("GSP");
				break;
			case FS_MaleExertion:
			case FS_FemaleExertion:
				A.PlayDialog("EXG");
				break;
		}
	}
	// Now actually play the sound
	else if ( FoleySound != None )
		A.PlaySound( FoleySound, Slot, VolumeModifier*2.0, false, Radius, 0.9+(FRand()*0.2)+PitchModifier+optionalPitchModifier);

//	log("FPS 1: " $FoleySound $" " $VolumeModifier $" " $Radius );
}


//---------------------------------
function PlayFootStep( Actor A, EFoleySoundType Type, float VolumeModifier, float Radius )
//---------------------------------
{
	local ESoundSlot	Slot;
	local Pawn		P;
	local sound		FootFall;
	local Texture	Tex;
	local vector	vleft, vright, loc;
	local rotator	r;
	local float		Index;
	local ETexMaterial theMaterial;
	local bool		bSnowHacked;

	// Is a pawn trying to play these sounds?
	P = Pawn(A);

	// Don't play if not rendered for 4 seconds or is out of range
	if ( P == None || !P.bIsPlayer ) 
		if ( A.bForceStasis || A.LastRenderTime < (Level.TimeSeconds - 4.0) || VSizeSquared(A.Location - Level.Player.Camera.Location) > 1000000 )
			return;

	// General foot step volume mod
	VolumeModifier *= 0.7;

	// Default slot to misc
	Slot = SLOT_Misc;

	// NOTE the following tests to see if this uses a C3DMesh and then calls
	// the C3DGetJointWorldPos after. This will only work if the player
	// model ALWAYS plays boned animations - Lee.
	if ( P != None && P.C3DUsesC3DMesh() )
	{
		// Determine the texture under foot
		A.C3DGetJointWorldPos( 'Bip01_R_Foot', vRight, r );
		A.C3DGetJointWorldPos( 'Bip01_L_Foot', vLeft, r );
		// Get lower foot
		if( vleft.z < vright.z )
			loc = vleft;
		else
			loc = vright;
	}
	else
	{
		loc = A.Location;
		loc.Z -= A.CollisionHeight;
	}
	// Get the texture	
	Tex = GetSurfaceTexture( loc + Vect( 0, 0, 5 ), loc - Vect( 0, 0, 50 ) );

	// Cache (or use a cached) texture if none available
	if ( Tex == None )
	{
		if( Level.bSnowHack && loc.Z > -2547 && loc.z < -2520 )	// 20 unit range should do it
		{
			bSnowHacked = true;
			theMaterial = TM_Snow;		// make it so - it is snow
		}
		else
			Tex = A.FloorTexture;
	}
	
	if( Tex != None )
	{
		A.FloorTexture = Tex;
		theMaterial = Tex.TexMaterial;
	}

	// Determine correct index into array depending on footstep type
	switch( Type )
	{
		case FS_FootStepWalk:
			VolumeModifier *= 0.2;
			Index = Rand(2);
			break;
		case FS_FootStepRun:
			VolumeModifier *= 0.5;
			Index = Rand(2)+2;
			break;
		case FS_FootStepLand:
			Slot = SLOT_None;
			Index = 4;
			break;
		case FS_FootStepStop:
			Index = 5;
			break;
	}

	// Set up a footfall sound
	if ( P != None && P.FootRegion.Zone.bWaterZone )
	{
		VolumeModifier *= 0.5;
		if ( (Type == FS_FootStepWalk || Type == FS_FootStepRun) && CTVE_PlayerPawn(A) != None && CTVE_PlayerPawn(A).bKneeDeepWater )
			FootFall = S_FootStepWaterDeep[Rand(ArrayCount(S_FootStepWaterDeep))];
		else
			FootFall = S_FootStepWater[Index];
	}
	else if ( P != None && P.GetAnimGroup(P.AnimSequence) == 'Climbing' )
	{
		FootFall = S_FootStepMetal[Index];
	}
	else if ( Tex != None || bSnowHacked )
	{
		if ( P != None )
		{
			if( theMaterial == TM_Snow )
			{
				SpawnFootprint( loc, vleft.z < vright.z, P );
				if ( P.ColdBreath == None )
					P.ColdBreath = Spawn( class'CTV_ColdBreath', P );
				else if( CTV_ColdBreath( P.ColdBreath ) != None )
					CTV_ColdBreath( P.ColdBreath ).Activate();
			}
			else if ( P.ColdBreath != None )
				P.ColdBreath.Destroy();
		}
		
		switch (theMaterial)
		{
			case TM_Normal:
				if ( Type == FS_FootStepRun )
					VolumeModifier *= 0.7;
				FootFall = S_FootStepNormal[Index];
				break;
			case TM_Metal:
				VolumeModifier *= 0.5;
				FootFall = S_FootStepMetal[Index];
				if ( Type != FS_FootStepWalk )
					VolumeModifier *= 0.7;
				break;
			case TM_Water:
				VolumeModifier *= 0.5;
                FootFall = S_FootStepWater[Index];
				break;
            case TM_Wood:
                FootFall = S_FootStepWood[Index];
				break;
            case TM_Snow:
				VolumeModifier *= 0.35;
                FootFall = S_FootStepSnow[Index];
				break;
            case TM_Mud:
				VolumeModifier *= 0.8;
                FootFall = S_FootStepMud[Index];
				break;
            case TM_Rock:
				if ( Type == FS_FootStepRun )
					VolumeModifier *= 0.7;
                FootFall = S_FootStepRock[Index];
				break;
            case TM_Grass:
				VolumeModifier *= 0.2;
                FootFall = S_FootStepGrass[Index];
				break;
            case TM_Gravel:
				VolumeModifier *= 0.35;
                FootFall = S_FootStepGravel[Index];
				break;
			case TM_Carpet:
				VolumeModifier *= 0.5;
				if ( Type != FS_FootStepWalk )
					VolumeModifier *= 0.4;
				FootFall = S_FootStepCarpet[Index];
				break;
		}
	}
	else
	{
		FootFall = S_FootStepNormal[Index];
	}

	// Now actually play the sound
	if ( FootFall != None )
		A.PlaySound( FootFall, Slot, VolumeModifier*2.0, false, Radius, 0.95 + FRand()*0.1 );

//	log("FPS 2: " $FootFall $" " $VolumeModifier $" " $Radius );
}

function CameraWaterTransitionSound()
{
	PlaySound( S_FootStepWater[ Rand( ArrayCount(S_FootStepWater) ) ], Slot_None, 0.3 );
}

//=============================================================================
//=============================================================================
//=============================================================================

