/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TricorderAbstract
*
*  Author        Michel de Messieres
*
*  Date          00-11-00
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_TricorderAbstract extends DS9_Weapon
	abstract;

var sound ScanningSound;

var bool bWaitingForHud;

var bool bMapMode3D;
var bool bBeacon;
var Vector BeaconVector;

var  bool    bValidTarget;

var  float   AnalyzeAngle;
var  float   AnalyzeRotateRate;

var  float   TricorderFOV;

var  float   TricorderMinDotScan; // dot product of normal vectors is greater than this to scan

var  float   KillAmbientInThisTime;

var  vector  TricorderCamLocation;

var float BestDist, BestDot;
var bool bAnalyzing;

var actor HighLightActor;
var int AnalyzeCount;

var float analyzeDist;
var float minHoldToAnalyzeTime;

var float heldRButtonTime;

var actor OldTargetActor;

var sound ChangeView;

var localized float ScanRadius;
var float MinScanRadius;
var float MaxScanRadius;
var float CutOffItems;

var bool bScannedMarauder; // for a special game event

var float desiredModulation;

/*****************************************************************************
  FUNCTION:     ClearActorList
  DESCRIPTION:	hud clear queue before beginning list
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function ClearActorList()
{
	BestDot = 0.0;
	BestDist = CalibrateCrosshairRange;
	TargetActor = None;
}

/*****************************************************************************
  FUNCTION:     CheckActor
  DESCRIPTION:	See if we can scan this - hud passes them to us
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function CheckActor( Actor A )
{
	local vector path;
	local float dist;
	local float theDot;

	path = A.Location - WeaponTipLocation;
	dist = VSize( path ); // - A.CollisionRadius;	// subtract radius allows nesting sorting
	
	if( dist < 1 )
		dist = 1;

	path /= dist;
	
	theDot = WeaponAxesX Dot path;

	if( theDot > TricorderMinDotScan )
	{
		if( theDot > BestDot )
		{
			TargetActor = A;
			BestDot = theDot;
		}
	}
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function Tick( float deltaTime )
{
	if( bWaitingForHud )
		TurnOn( false );

	Super.Tick( deltaTime );

	if( KillAmbientInThisTime > 0 )
	{
		KillAmbientInThisTime -= DeltaTime;
		if( KillAmbientInThisTime <= 0 )
		{
			KillAmbientInThisTime = 0.0;
			AmbientSound = None;
		}
	}
	
	if( TargetActor != None && Level.Player.Weapon == self )
	{
		AnalyzeAngle += AnalyzeRotateRate * deltaTime;
		if( AnalyzeAngle > 6.283185307 )
			AnalyzeAngle -= 6.283185307;
	}
}

/*****************************************************************************
  FUNCTION:     Analyzing
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function bool Analyzing()
{
	if( bAnalyzing && TargetActor != None && TargetActor != Level )
			return true;

	return false;
}

/*****************************************************************************
  FUNCTION:     SendMarauderEvent
  DESCRIPTION: Hack event for DS9
*****************************************************************************/
function SendMarauderEvent()
{
	local Actor A;

	foreach AllActors( class 'Actor', A, 'ScannedMarauder' )
		A.Trigger( Level.Player, Level.Player );
}

/*****************************************************************************
  FUNCTION:     SetUpViewport
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function SetUpViewport( canvas Canvas, float X, float Y, float Width, float Height, float Distance, bool bView3D )
{
	local vector CamLocation;
	local vector CamDiff;
	local vector OffsetCam;
	local rotator CamRotation;
	local vector CamTarget;
	local Vector aX, aY, aZ;
	local vector min, max;
	local float dz, dx;
	local vector spot;
	local int newDesiredMod;

	// Calculate camera position
	if( Analyzing() )
	{
		if( TargetActor != None && TargetActor.IsA( 'DS9_GrigariMarauder' ) && bScannedMarauder == false )
		{
			bScannedMarauder = true;
			SendMarauderEvent();
		}

		if( TargetActor != None )
		{
			if( TargetActor.IsA( 'DS9_ForceField_Emitter' ) || TargetActor.IsA( 'DS9_Grigari' ) )
			{
				newDesiredMod = TargetActor.GetModulation();
				if( newDesiredMod != 0 )
				{
					desiredModulation = newDesiredMod;
				}
			}
		}

		if( oldTargetActor != TargetActor )
		{
			if( TargetActor.Mesh != None )
			{
				if( TargetActor.IsA( 'CTV_AiPawn' ) )
				{
					dz = 90.0 * 0.5;
					dx = 35.0;
				}
				else
				{
					TargetActor.C3DGetBoundingBox( min, max );
				
					max -= min;

					dz = max.z;
					max.z = 0;
					dx = VSize( max );

					dz *= 0.5;	// tricorder has more vertical room than horizontal
				}

				analyzeDist = FMax( dx, dz ) * 2.5 * TargetActor.DrawScale;
			}
			else
				analyzeDist = 50;

			oldTargetActor = TargetActor;
		}			

		if( analyzeDist < 1 )
			analyzeDist = 1;

		if( TargetActor.bRotatesInTricorder )
		{
			OffsetCam.X = analyzeDist * Sin( AnalyzeAngle );
			OffsetCam.Y = analyzeDist * Cos( AnalyzeAngle );
		}
		else
		{
			OffsetCam = analyzeDist * -1 * Vector( TargetActor.Rotation );
		}

		if( TargetActor != None )
		{
			spot = TargetActor.Location;

			// shift corpse spot location
			if( Pawn( TargetActor ) != None && Pawn( TargetActor ).Health <= 0 )
				spot.Z -= Pawn( TargetActor ).CollisionHeight;

			// sentry drone is funny
			if( TargetActor.IsA( 'DS9_GrigariSentryDrone' ) )
				spot.Z += 20;
		}

		CamLocation = spot - OffsetCam;

		CamRotation = Rotator( OffsetCam );

		GetAxes( CamRotation, aX, aY, aZ );

		CamLocation -= aY * analyzeDist * 0.2; // shift it to side so it's in right spot

		CamLocation.Z += analyzeDist * 0.1; // slightly up to balance the text

		if( TargetActor != None && CTV_AiPawn( TargetActor ) != none )
		{
			// bipeds feet go slightly off so we shift them a bit
			CamLocation.Z -= analyzeDist * 0.11;
		}

		if( TargetActor.IsA( 'DS9_Grigari' ) )
		{
			// make sure the frequency is not covered by the image
			CamLocation.Z += analyzeDist * 0.2;
		}

		if( TargetActor.IsA( 'DS9_Sovak' ) && TargetActor.bMultiTextureOn )
		{
			// make sure the frequency is not covered by the image
			CamLocation.Z -= analyzeDist * 0.3;
		}
	}
	else if( bView3D )
	{
		OffsetCam = Vector( Level.Player.OldCameraRotation );
		OffsetCam /= VSize( OffsetCam );
		OffsetCam *= Distance * -1;
	
		CamLocation = Level.Player.Location;
		CamLocation.Z -= Level.Player.CollisionHeight;
		CamLocation += OffsetCam;
	}
	else
	{
		CamLocation = Level.Player.Location;
		CamLocation.Z += Distance - Level.Player.CollisionHeight;
	}


	// determine the rotation
	if( ! Analyzing() )
	{
		// Set a new frame transform
		TricorderCamLocation += ( CamLocation - TricorderCamLocation) * 0.1;

		CamDiff = CamLocation - TricorderCamLocation;

		if( VSize( CamDiff ) < 10 )
			TricorderCamLocation = CamLocation;
		else
		{
			CamDiff *= 10.0 / VSize( CamDiff );
			TricorderCamLocation += CamDiff;
		}

		// temp to fix interpolation glitch - so forget it for now
		TricorderCamLocation = CamLocation;

		CamTarget = Level.Player.Location;
		CamTarget.Z -= Level.Player.CollisionHeight;
	
		GetAxes( Level.Player.OldCameraRotation, aX, aY, aZ );

		aX = CamTarget - TricorderCamLocation;
		aX /= VSize( aX );
		aY /= VSize( aY );

		aZ = aX Cross aY;

		CamRotation = OrthoRotation( aX, aY, aZ );

		Canvas.SetRenderFrame( X, Y, Width, Height, TricorderCamLocation, CamRotation, TricorderFOV, true );
	}
	else
		Canvas.SetRenderFrame( X, Y, Width, Height, CamLocation, CamRotation, TricorderFOV, true );
}

/*****************************************************************************
  FUNCTION:     Fire
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function Fire( float Value )
{
	bMapMode3D = !bMapMode3D;
}

/*****************************************************************************
  FUNCTION:     AltFire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function AltFire(float Value)
{
	if( TargetActor != None )
		GotoState('AltFiring');
}


/*****************************************************************************
  STATE:        AltFiring
  DESCRIPTION:
  REVISIONS:    00-01-17 Michel  -started-
*****************************************************************************/
state AltFiring
{
	function bool PutDown()
	{
		Level.Player.bFire = 0;
		Level.Player.bAltFire = 0;		
		AmbientSound = None;
		CTV_Hud( Level.Player.myHud ).DeactivateTricorder();
		Super.PutDown();
		return true;
	}

	function Tick( float DeltaTime )
	{
        Global.Tick(DeltaTime);

		heldRButtonTime += deltaTime;

    	if( Level.Player.bAltFire == 0 || 
				bHidden || TargetActor == None || 
				( Inventory( TargetActor ) != None && Inventory( TargetActor ).bCarriedItem ) || 
				TargetActor.bDeleteMe
		) // do we stop alt firing
    	{
			if( heldRButtonTime < minHoldToAnalyzeTime )
			{
				if( changeview != None )
					PlaySound( ChangeView, Slot_None, 0.16, , , , true );
				HighLightActor = TargetActor;
			}

			TargetActor = None;
			bAnalyzing = False;
    		GoToState('Idle');
    	}
	}

	Begin:
		heldRButtonTime = 0.0;
		Sleep( 0.16 );
		bAnalyzing = True;
}

// GARY - Added
function BringUp()
{
	TurnOn();
	Super.BringUp();
}

/*****************************************************************************
  STATE:        TurnOn
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function TurnOn( optional bool bFromActivate )
{
	if( CTV_Hud( Level.Player.myHud ) == None )
	{
		bWaitingForHud = true;
		return;
	}

	bWaitingForHud = false;

	if( Level.Player.Weapon != self )
		LastWeaponSelected = CTV_Weapon ( Level.Player.Weapon ); // save it for restoration

	Level.Player.PendingWeapon = self;

	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;

	if( bFromActivate )
	{
		if ( Level.Player.Weapon == None )
			Level.Player.ChangedWeapon();
		else if ( Level.Player.Weapon != Level.Player.PendingWeapon )
			Level.Player.Weapon.PutDown();
	}

	CTV_Hud( Level.Player.myHud ).ActivateTricorder();
}

/*****************************************************************************
  STATE:        TempScan
  DESCRIPTION:	For ensign
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function TempScan( float time )
{
	SetTimer( time, false );
	AmbientSound=Sound'H_TricorderScan';
	SoundVolume = 100;
	KillAmbientInThisTime = time;
}

/*****************************************************************************
  STATE:        HolsterWeapon
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function bool HolsterWeapon()
{
	CTV_Hud( Level.Player.myHud ).DeactivateTricorder();
	AmbientSound = None;
	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;
	return true;
}

/*****************************************************************************
  STATE:        TurnOff
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
                00-05-10 Simon  Added bHidden=TRUE so tricorder will disappear
                                when turned off, things went a little screwy
                                when Gary added Worf's Batleth & changed the
                                way weapons get rendered.
*****************************************************************************/
function TurnOff( optional bool bFromActivate )
{
	if( LastWeaponSelected != None && LastWeaponSelected.bNormalWeapon == False )
		LastWeaponSelected = None;	// don't switch back from binocs to tricorder for example

	Level.Player.PendingWeapon = LastWeaponSelected;

	Level.Player.bFire = 0;
	Level.Player.bAltFire = 0;

	if( bFromActivate )
	{
		if( LastWeaponSelected == None ) // are we returning to the hand
		{
			Level.Player.ChangedWeapon();
			Level.Player.Weapon = None;
		}
		else if ( Level.Player.Weapon != Level.Player.PendingWeapon && Level.Player.Weapon != None )
			Level.Player.Weapon.PutDown();
	}
	
	AmbientSound = None;
	
	if( Level.Player.myHud != None )
		CTV_Hud( Level.Player.myHud ).DeactivateTricorder();

	AmbientSound = None;

    bHidden = TRUE;
}

/*****************************************************************************
  STATE:        Idle
*****************************************************************************/
state Idle
{
	function BringUp()
	{
		TurnOn( False );
	}

	function bool PutDown()
	{
		Level.Player.bFire = 0;
		Level.Player.bAltFire = 0;		
		AmbientSound = None;
		CTV_Hud( Level.Player.myHud ).DeactivateTricorder();
		Super.PutDown();
		return true;
	}
}

/*****************************************************************************
  STATE:        Activate
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function Activate()
{	
	if( Level.Player.Weapon == self )
		TurnOff( true );
	else
		TurnOn( true );
}

/*****************************************************************************
  STATE:        DropBeacon
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
function DropBeacon()
{		
	if( bBeacon )
	{
		bBeacon = false;
		return;
	}

	bBeacon = True;
	BeaconVector = Level.Player.Location;
	BeaconVector.Z -= Level.Player.CollisionHeight;
}

/*****************************************************************************
  FUNCTION:     Targeting
  DESCRIPTION:  Are we on a valid target
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function bool Targeting()
{
	if( TargetActor == None || TargetActor == Level )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     TraceCrosshair
  DESCRIPTION:  Throw out multiple scans to find best distance
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function TraceCrosshair()
{
	local vector End, CutPath, Loc, CameraPath, Extents, Normal;
	local float Dist;
	local Actor A;
	local vector t;

	if( ProjectedCrosshair == None )
		return;

	End  = WeaponTipLocation + WeaponAxesX * CalibrateCrosshairRange;

	if( TargetActor == None || TargetActor == Level )	// if we don't have a target we must scan for wall
	{
		TargetActor = Trace( TargetLocation, TargetNormal, End, WeaponTipLocation, False );
		
		bValidTarget = False;
	
		if( TargetActor == None ) // empty space
		{
			TargetLocation = End;
			TargetNormal = WeaponTipLocation - End;
			TargetNormal /= VSize( TargetNormal );		
		}
		else if( TargetActor == Level )
		{
			// data is ok
		}
		else	// we picked up an actor but we don't know if it's valid - let the hud pass them to us
		{
			TargetActor = None;
		}
	}
	else
	{
		bValidTarget = True;
		TargetLocation = TargetActor.Location;

		TargetNormal = WeaponTipLocation - TargetActor.Location;
		TargetNormal /= VSize( TargetNormal );	
	}

	t = TargetLocation;

	AdjustAutoTargetLocation( TargetActor, t );


    TargetVector = t - WeaponTipLocation;

	CameraPath = Level.Player.OldCameraLocation - TargetLocation;
	CameraPath /= VSize( CameraPath );

	Loc = t;

	// now we move back along the camera path to find a clear spot
	Dist = VSize( Level.Player.OldCameraLocation - WeaponTipLocation );
	Extents = Vect( 10, 10, 10 );
	A = Trace( Loc, Normal, t, Level.Player.OldCameraLocation - CameraPath * Dist, True, Extents );
	
	if( A == None )
		Loc = TargetLocation;	// no geometry blocks us

	// clip it to max range
	if( VSize( Loc - Level.Player.OldCameraLocation ) > MaxCrosshairDistance )
	{
		Loc -= Level.Player.OldCameraLocation;
		Loc *= MaxCrosshairDistance / VSize( Loc );
		Loc += Level.Player.OldCameraLocation;
	}

	if( ProjectedCrosshair == None )
		return;

	ProjectedCrosshair.SetLocation( Loc );
    ProjectedCrosshair.SetRotation( Rotator( Level.Player.OldCameraLocation - Loc ) );

	UpdateCrosshair();

	ProjectedCrosshair.ScaleGlow = 1.0;		// if it fades out it's strange on close up items being scanned
	ProjectedCrosshair.AmbientGlow = 255;;
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-16 Michel  -started-
*****************************************************************************/
