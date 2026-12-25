/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_Weapon
*
*  Author        Simon Hallam / Michel
*
*  Date          99-09-07
*
*  Portability   Platform dependent (unreal)
*
*  Description   baseclass for all DS9 weapons - provides basic info about the
*                weapon top, orientation, manages the projected crosshair
*
*********************************************************************************/
class CTV_Weapon expands CTVE_Weapon abstract;

var  CTV_Crosshair ProjectedCrosshair;                          // the crosshair we map onto actors within the scene
var  class<CTV_Crosshair> ProjectedCrosshairClass;              // crosshair class type that will be created

var  sound	NoAmmoSound;

var  actor   TargetActor;                                       // actor object the targeting trace currently intersects
var  vector  TargetLocation;                                    // point where the targeting trace intersects a target actor
var  vector  TargetNormal;                                      // normal to the targeting trace intersecting a target actor
var  vector  TargetVector;                                      // vector from the player location to the current target actor location
var  vector  OldWeaponTipLocation;								// where the tip was, to fix latency
var  vector  TipShift;											// where the tip was, to fix latency

var  vector  WeaponAxesX;                                       // X orientation axes of the gun
var  vector  WeaponAxesY;                                       // Y orientation axes of the gun
var  vector  WeaponAxesZ;                                       // Z orientation axes of the gun
var  Texture HudTexture;                                        // texture to display on the hud when this weapon is selected
var  bool    bCoversHud;										// do we cover the hud
var  float   MaxRange;											// max distance cursor goes from player
var  float   Radius;											// radius of crosshair texture in world units
var  float   CalibrateCrosshairRange;							// this should be the range of the max visual fx of weapon - ex: phaser - set it to length
var  float   MaxCrosshairDistance;
var  float   SniperRange;	
var  bool    bNormalWeapon;			// is it a normal hud selected weapon - or is it something like binoculars or tricorder
var CTV_Weapon LastWeaponSelected;  // remember last weapon if we are a special weapon
var()  float   RecoilAmount;

// used for turning off collision temp on cloaked pawns or pawns which are crounching in trace
struct ShotThroughPawnStruct
{
	var Pawn who;
	var bool bBlockAct, bBlockPlay, bCollideAct, bProjTar;
	var float width, height;
};

// some objects just don't fit the usual ticket
// also, corpses need to have focus point
function AdjustAutoTargetLocation( actor theTarget, out vector v)
{
	if( theTarget == None )
		return;

	if( Pawn( theTarget ) != None && Pawn( TargetActor ).Health <= 0 )
		v.Z -= Pawn( theTarget ).Default.CollisionHeight;
	else if( theTarget.IsA( 'DS9_GrigariSentryDrone' ) )
		v.Z += 30;
	else if( theTarget.IsA( 'DS9_InjuredBajoran' ) )
		v.Z -= 30;
	else if( theTarget.IsA( 'DS9_WoundedEnsign' ) )
	{
		if( theTarget.IsA( 'DS9_WoundedEnsign1' ) )
			v.Z -= 30;
		if( theTarget.IsA( 'DS9_WoundedEnsign3' ) )
			v.Z -= theTarget.Default.CollisionHeight - 3;
	}
}

function ChangeModulationFrequency( float changeFreq, optional int SnapValue )
{
	// ds9_weapon handles
}

function RestoreMultiTexture()
{
	// weapons should restore fx after uncloaking
}

function BecomeItem()
{
	SetPhysics( PHYS_Trailer );
	Super.BecomeItem();
}
// ctv tricorder stuff

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			return TricorderBig2 $ " " $ PickupAmmoCount;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

/*****************************************************************************
  FUNCTION:     RecordFireTime
	Used by AI to determine if CTV_PlayerHiding is valid
*****************************************************************************/
function RecordFireTime()
{
	Level.Player.LastFireTime = Level.TimeSeconds;
}

/*****************************************************************************
  FUNCTION:     AmmoCount
*****************************************************************************/
function int AmmoCount()
{
	return ( AmmoType.AmmoAmount );
}

/*****************************************************************************
  FUNCTION:     PutDown
*****************************************************************************/
function bool PutDown()
{
	if( ProjectedCrosshair != None )
		ProjectedCrosshair.bHidden = True;
	Super.PutDown();
}

/*****************************************************************************
  FUNCTION:     Recoil
				Cause a recoil.
*****************************************************************************/
function Recoil()
{
	if( RecoilAmount == 0.0 )
		return;	

	if ( Owner.IsA('CTV_Player') )
		CTV_Player(Level.Player).IKRecoil = RecoilAmount;
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	if( ProjectedCrosshair != None )
	{
		ProjectedCrosshair.bHidden = True;	// takes a few frames to destroy
		ProjectedCrosshair.Destroy();
	}
	Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  displays the projected crosshair if were not in zoom mode,
                calcs the location & orientation of the tip of the weapon,
                vector to the target
  REVISIONS:    99-08-26 Simon  -started-
                99-09-21 Gary   Fixed weapon tip location moving latent to
                                player bug
                99-09-22 Simon  Non "target object" targets now get correct
                                TargetLocation set
                00-04-29 Simon  Finally removed references to PlyrPwn.
*****************************************************************************/
function Tick(float DeltaTime)
{
    local rotator dummy;

	if( Level.Player.Weapon != self || IsInState( 'DownWeapon' ) || Level.Player.Health <= 0 || Level.Player.bLookAround || CTVE_Hud( Level.Player.myHud ).bLetterBox )	// hide the crosshair
	{
		if( ProjectedCrosshair != None )
		{
			ProjectedCrosshair.bHidden = True;	// takes a few frames to destroy
		    ProjectedCrosshair.Destroy();
		}
		ProjectedCrosshair = None;
		return;
	}

	if( ProjectedCrosshairClass != None && ProjectedCrosshair == None )
	{
		ProjectedCrosshair = Spawn( ProjectedCrosshairClass, self );
		ProjectedCrosshair.DrawScale *= 0.75;
	}

	if( Level.Player.bShowMenu )
		ProjectedCrosshair.bHidden = True;
	else if( ProjectedCrosshair != None )
		ProjectedCrosshair.bHidden = False;

	GetWeaponTipData( ProjectileSpeed, WeaponTipLocation, WeaponTipRotation );
    GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);

    //
    // set the WeaponTipLocation, uses different method based upon whether we're in 1st person zoomed mode
    // or 3rd person 'normal' mode.
    //
    if(Level.Player.bForceFirstPerson)
    {
        WeaponTipLocation = Level.Player.OldCameraLocation;
		TraceCameraLineOfSight();

		if( ProjectedCrosshair != None )
			ProjectedCrosshair.bHidden = True;
    }

	bTargetingFriend = False;

	if( ProjectedCrosshair != None )
	{
		ProjectedCrosshair.ColorFilter = Vect( 1, 1, 1 );
		if( Targeting() )
		{
			ProjectedCrosshair.Target();

			if( CTVE_Pawn( TargetActor ) != None )
			if( CTVE_Pawn( TargetActor ).bFriend )
			if( bNormalWeapon )
			{
				bTargetingFriend = True;
				ProjectedCrosshair.NoTarget();
				ProjectedCrosshair.ColorFilter = Vect( 1, 1, 0 );
			}
			
			if( Pawn( TargetActor ) != None && Pawn( TargetActor ).Health <= 0 )
			if( bNormalWeapon )
				ProjectedCrosshair.NoTarget();
		}
		else
			ProjectedCrosshair.NoTarget();
	}
}

/*****************************************************************************
  FUNCTION:     GetWeaponTipData
*****************************************************************************/
function GetWeaponTipData( float ProjectileSpeed, out vector TipLocation, out rotator TipRotation )
{
	if( self == Level.Player.Weapon )
		Level.Player.GetWeaponTipData( ProjectileSpeed, TipLocation, TipRotation );
	else
		C3DGetAttachPtCoords( 'FirePoint', TipLocation, TipRotation );
}

/*****************************************************************************
  FUNCTION:     C3DPreRender
*****************************************************************************/
event C3DPreRender()
{
	local rotator dummy;

	if( self != Level.Player.Weapon )
		return;

	if(Level.Player.bForceFirstPerson == false)
	{
		GetWeaponTipData( 0, WeaponTipLocation, WeaponTipRotation );
	    GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
		TraceCrosshair();
	}
}

/*****************************************************************************
  FUNCTION:     Targeting
  DESCRIPTION:  Are we on a valid target
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function bool Targeting()
{
	if( TargetActor == None )
		return false;

	if( TargetActor.bAutoTarget )
		return true;

 //   if( TargetActor.IsA('Pawn') || TargetActor.IsA('Decoration') )
//		return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     GoodPosition
  DESCRIPTION:  do we segment anything which clips us
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function bool GoodPosition( Vector Loc )
{
	local Vector a, b;
	
	if( Trace( a, b, Loc + WeaponAxesY * Radius, Loc - WeaponAxesY * Radius, True ) != None )
		return false;
		
	if( Trace( a, b, Loc + WeaponAxesZ * Radius, Loc - WeaponAxesZ * Radius, True ) != None )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     CycleCrosshair
*****************************************************************************/
function CycleCrosshair()
{	
	if( ProjectedCrosshair != None )
		ProjectedCrosshair.Cycle();
}

/*****************************************************************************
  FUNCTION:     TraceUpdateTargetActor
  DESCRIPTION:  Sets TargetActor to the actor this weapon will hit if fired
                at it's current orientation.
  REVISIONS:    00-08-10 Simon  Moved code out from TraceCrosshair() & updated
                                so it'll handle firing traces 'through' the
                                empty area above a crouched pawn's head.
*****************************************************************************/
function TraceUpdateTargetActor(float TraceLength, bool bTraceThroughCloakedPawns)
{
	local ShotThroughPawnStruct ShotThroughPawn[5];
	local CTV_AiPawn aiPawn;
	local vector End, Dummy;
	local int count;
    local bool TraceComplete;

	End  = WeaponTipLocation + WeaponAxesX * TraceLength;

    //
    // get the precise impact point
    // if we hit an AiPawn that is currently cloaked OR a Pawn that is crouching & our trace struck it's collision cylinder
    // at a point above where it's head is located within the cylinder, then extend our collision trace through the actor
    //
    TraceComplete = FALSE;
	while(count <= 5 && !TraceComplete)
	{
		TargetActor = Trace( TargetLocation, TargetNormal, End, WeaponTipLocation, True );

		if( TargetActor == None )
		{
			TraceComplete = true;
			break;
		}
		Dummy = TargetLocation;
		if( (bTraceThroughCloakedPawns && TargetActor.IsA('CTV_AiPawn') && CTV_AiPawn(TargetActor).bIsCloaked) ||        // check for cloaked aipawns
           (TargetActor.IsA('Pawn') && !Pawn(TargetActor).AdjustHitLocation(Dummy, End - WeaponTipLocation)))  // check for crouching pawns
		{
   			ShotThroughPawn[count].who          = Pawn(TargetActor);
			ShotThroughPawn[count].bProjTar     = TargetActor.bProjTarget;
			ShotThroughPawn[count].bCollideAct  = TargetActor.bCollideActors;
			ShotThroughPawn[count].bBlockAct    = TargetActor.bBlockActors;
			ShotThroughPawn[count].bBlockPlay   = TargetActor.bBlockPlayers;
			ShotThroughPawn[count].width		= TargetActor.CollisionRadius;
			ShotThroughPawn[count].height		= TargetActor.CollisionHeight;

			TargetActor.SetCollision( false, false, false );
			TargetActor.SetCollisionSize( 0, 0 );
			TargetActor.bProjTarget = false;

			++count;
		}
		else
            TraceComplete = TRUE;

	}

	if( TargetActor == None )
	{
		TargetLocation = End;
		TargetNormal = WeaponTipLocation - End;
		TargetNormal /= VSize( TargetNormal );
	}

    TargetVector = TargetLocation - WeaponTipLocation;

    //
	// restore collision settings for pawns we forced ourself to trace through
    //
	while( count > 0 )
	{
		--count;
		ShotThroughPawn[count].who.SetCollision( ShotThroughPawn[count].bCollideAct, ShotThroughPawn[count].bBlockAct, ShotThroughPawn[count].bBlockPlay );
		ShotThroughPawn[count].who.bProjTarget = ShotThroughPawn[count].bProjTar;
		ShotThroughPawn[count].who.SetCollisionSize( ShotThroughPawn[count].width, ShotThroughPawn[count].height );
	}
}

/*****************************************************************************
  FUNCTION:     TraceCameraLineOfSight
  DESCRIPTION:  Throw out one trace
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function TraceCameraLineOfSight()
{
    TraceUpdateTargetActor(SniperRange, FALSE);
}

/*****************************************************************************
  FUNCTION:     TraceCrosshair
  DESCRIPTION:  Throw out multiple scans to find best distance
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function TraceCrosshair()
{
	local vector CutPath, Loc, CameraPath, Extents, Normal;
	local float Dist;
	local Actor A;

	if( ProjectedCrosshair == None || ProjectedCrosshair.bHidden )
		return;

    TraceUpdateTargetActor(CalibrateCrosshairRange, TRUE);

    TargetVector = TargetLocation - WeaponTipLocation;

	CameraPath = Level.Player.OldCameraLocation - TargetLocation;
	CameraPath /= VSize( CameraPath );

	Loc = TargetLocation;

	// now we move back along the camera path to find a clear spot
	Dist = VSize( Level.Player.OldCameraLocation - WeaponTipLocation );
	Extents = Vect( 10, 10, 10 );
	A = Trace( Loc, Normal, TargetLocation, Level.Player.OldCameraLocation - CameraPath * Dist, True, Extents );
	
	if( A == None )
		Loc = TargetLocation;	// no geometry blocks us

	// clip it to max range
	if( VSize( Loc - Level.Player.OldCameraLocation ) > MaxCrosshairDistance )
	{
		Loc -= Level.Player.OldCameraLocation;
		Loc *= MaxCrosshairDistance / VSize( Loc );
		Loc += Level.Player.OldCameraLocation;
	}

	ProjectedCrosshair.SetLocation( Loc );
	ProjectedCrosshair.SetRotation( Rotator( Level.Player.OldCameraLocation - Loc ) );

	UpdateCrosshair();

	// added on last check, if we don't have line of sight between the crosshair
	// and the target, don't show the crosshair, since we can't see our target from the camera
	// don't use the extents because we want the crosshair if the center is visible even though a side bit might not be
	A = Trace( Loc, Normal, TargetLocation, Loc, True );
	if( A != None )	
		ProjectedCrosshair.bHidden = True;
}

function UpdateCrosshair()
{
	local float scale;
	local float cut;
	local float dist;

	if( ProjectedCrosshair == None )
		return;

	// set the scaleglow and size based on distance
	Dist = VSize( ProjectedCrosshair.Location - Level.Player.Location );

	cut = Dist / MaxCrosshairDistance;	// gives 0.0 - 1.0
	cut *= 0.5;							// gives 0.0 - 0.5
	cut += 0.5;							// gives 0.5 - 1.0

	// the drawscale is not going to be linear
	ProjectedCrosshair.DrawScale = ProjectedCrosshair.Default.DrawScale * 0.75 * cut;

	if( Dist < 50.0 )
		ProjectedCrosshair.ScaleGlow = 0.0;
	else if( Dist < 150.0 )
		ProjectedCrosshair.ScaleGlow = ( Dist - 50.0 ) / 100.0;
	else
		ProjectedCrosshair.ScaleGlow = 1.0;

	ProjectedCrosshair.AmbientGlow = ProjectedCrosshair.ScaleGlow * 255;
}

/*****************************************************************************
  FUNCTION:     PenetrateShield
  DESCRIPTION:  Can this weapon penetrate the shield at this frequency
*****************************************************************************/
function bool PenetrateShield( int frequency )
{
	return false;	// default for all weapons
}

function PlayNoAmmoSound()
{
	if( NoAmmoSound != None )
		PlaySound( NoAmmoSound );
	else if( Level.Player.myHud != None )
		 CTV_Hud( Level.Player.myHud ).NoAmmoSound();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
