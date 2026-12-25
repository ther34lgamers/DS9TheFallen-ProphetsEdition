/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Phaser
*
*  Author        Simon Hallam
*
*  Date          99-09-16
*
*  Portability   Platform dependent (unreal)
*
*  Description	Note: Frequency is stored as an int so 232 = 23.2
*********************************************************************************/
class DS9_Phaser expands DS9_Weapon;


#exec MESH C3DIMPORT MESH=DS9_Phaser C3DFILE=MODELS\DS9_Phaser.c3d
#exec TEXTURE IMPORT NAME=PhaserHudTexture	FILE=Textures\W_FedPhaser.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

//
// variables
//
var  float   AmmoUseRate;
var  float   AltAmmoUseRate;
var  float   AmmoUsed;

var  float   StartFireTime;
var  float   StopFireTime;
var  float   MinFireTime;
var  float   ReloadTime;

var int NoFireTicks;

function Tick( float deltaTime )
{
	Super.Tick( deltaTime );

	if( Level.Player.bFire == 0 )
		++NoFireTicks;
	else
		NoFireTicks = 0;
}

function int GetModulationFrequency()
{
	return ModulationFrequency;
}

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
			return TricorderBig2;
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
  FUNCTION:     TraceCrosshair
  DESCRIPTION:  Throw out multiple scans to find best distance
  REVISIONS:    00-01-12 Michel  -started-
*****************************************************************************/
function TraceCrosshair()
{
	local vector End, Start, CutPath, Loc, CameraPath, Extents, Normal;
	local float Dist;
	local Actor A;
	local vector path, normalPath;
	local int FieldCount;

	End  = WeaponTipLocation + WeaponAxesX * CalibrateCrosshairRange;

	normalPath = End - WeaponTipLocation;
	normalPath /= VSize( normalPath );

	// first get the precise impact point
    TargetActor = Trace( TargetLocation, TargetNormal, End, WeaponTipLocation, True );

	if( TargetActor == None )
		TargetLocation = End;

	// check for force field hit
	while( TargetActor != None && DS9_ForceField_Mover( TargetActor ) != None )
	{
		// remove the true if want the crosshair to be on surface of shield when you can't penetrate
		// however, this lets the player find the right frequency by sliding along until the crosshair pops
		if( True || PenetrateShield( DS9_ForceField_Mover( TargetActor ).ModulationFrequency() ) )
		{
			path = TargetLocation + normalPath * 25;

			if( PointCheck( path ) == false )
				break;

			// extend the trace since we penetrated the shield
			TargetActor = Trace( TargetLocation, TargetNormal, End, path, TRUE );

			if( TargetActor == None )
				TargetLocation = End;

			++FieldCount;

			if( FieldCount > 4 )
				break; // error
		}
		else
			break;
	}

//	BroadCastMessage( "Through " $FieldCount $" shields." );

    TargetVector = TargetLocation - WeaponTipLocation;
	TargetNormal = TargetVector / VSize( TargetVector );

	CameraPath = Level.Player.OldCameraLocation - TargetLocation;
	CameraPath /= VSize( CameraPath );

	Loc = TargetLocation;

	// now we move back along the camera path to find a clear spot
	Dist = VSize( Level.Player.OldCameraLocation - WeaponTipLocation );
	Start = Level.Player.OldCameraLocation - CameraPath * Dist;
	End = TargetLocation;
	Extents = Vect( 10, 10, 10 );
	A = Trace( Loc, Normal, End, Start, True, Extents );
	
	if( A == None )
		Loc = TargetLocation;	// no geometry blocks us

	// back through the fields again
	FieldCount = 0;
	while( A != None && DS9_ForceField_Mover( A ) != None )
	{
		Start -= CameraPath * 25;
		A = Trace( Loc, Normal, End, Start, True, Extents );

		if( A == None )
			Loc = TargetLocation;	// no geometry blocks us

		++FieldCount;
		if( FieldCount > 4 )
			break; // error
	}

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

	// added on last check, if we don't have line of sight between the crosshair
	// and the target, don't show the crosshair, since we can't see our target from the camera
	A = Trace( Loc, Normal, TargetLocation, Loc, True );

	if( A != None && DS9_ForceField_Mover(A) != none )	
		ProjectedCrosshair.bHidden = True;
}

/*****************************************************************************
  FUNCTION:     PlayFireBeamSound
  DESCRIPTION:
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
//function PlayFireBeamSound()
//{
//    PlaySound(AudioFireBeam[Rand(2)], SLOT_None, 500.0, FALSE, 60.0 ,((Frand() * 0.25)) + 1.0);
//    PlaySound(AudioFireBeam[Rand(2)], SLOT_None, 100.0, FALSE, 60.0 ,((Frand() * 0.25)) + 1.0);
//    PlaySound(AudioFireBeam[Rand(2)], SLOT_None, 1.0, FALSE, 60.0 ,1.0);
//    PlaySound(AudioFireBeam[Rand(2)], SLOT_None, 1.0);
//    PlaySound(sound'Audio_PhaserBeamFireOverlay1', SLOT_None, 1.0);
//}

/*****************************************************************************
  FUNCTION:     PlayFireBeamSound
  DESCRIPTION:
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
//function PlayFireAltBeamSound()
//{
//    PlaySound(AudioFireAltBeam[Rand(4)], SLOT_Talk, 500);
//}

/*****************************************************************************
  FUNCTION:     ProjectileFire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
    local Projectile Proj;

	Recoil();
    InformAIOfImenentFire();
    Proj = Spawn(ProjClass, self);
    Proj.PlayDummySound(1.0, 2048.0);
    return Proj;
}


/*****************************************************************************
  STATE:        FireBeam
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
state FireBeam
{
    function Timer()
    {
		GoToState('Idle');
    }

    event EndState()
    {
        bStillFiring = FALSE;
        StopFireTime = Level.TimeSeconds;
    }

Begin:
    AmmoUsed = 0;
    SetTimer(0.5, TRUE);
  //  PlayFireBeamSound();
}

/*****************************************************************************
  FUNCTION:     CutSceneFire
  DESCRIPTION:
  REVISIONS:    00-11-03 Simon  -started-
*****************************************************************************/
function CutSceneFire(optional actor TargetActor)
{
    local Projectile Proj;

    Proj = Spawn( ProjectileClass, self );
	DS9_BeamWeaponFX(Proj).CutSceneTarget = TargetActor;
}

/*****************************************************************************
  FUNCTION:     Fire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function Fire(float Value)
{
	NoFireTicks = 0;

    if(((Level.TimeSeconds - StartFireTime) > ReloadTime) &&  AmmoType.UseAmmo(10))
	{
        bStillFiring = TRUE;
        ProjectileFire(ProjectileClass, ProjectileSpeed, TRUE);
		GotoState('NormalFire');
	}
}

/*****************************************************************************
  FUNCTION:     AltFire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function AltFire(float Value)
{
}

/*****************************************************************************
  STATE:        NormalFire
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
state NormalFire
{
	function Fire(float Value)
	{
		NoFireTicks = 0;	
	}

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  use up the ammo
      REVISIONS:    99-09-19 Simon  -started-
                    00-04-29 Simon  Removed use of PlyrPwn reference
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        Global.Tick(DeltaTime);
		RecordFireTime();
        AmmoUsed += AmmoUseRate * DeltaTime;
        if(AmmoUsed >= 1.0)
        {
            AmmoType.UseAmmo(AmmoUsed);
            AmmoUsed -= int(AmmoUsed);
        }

    	if(AmmoType.AmmoAmount <= 0)
    	{
            AmmoUsed -= int(AmmoUsed);
            Level.Player.bFire = 0;
    		GoToState('Idle');
    	}

        if((Level.TimeSeconds - StartFireTime) > MinFireTime ||
           ( Level.Player.bFire == 0 && NoFireTicks > 1 ) ||
           Level.Player.Health <= 0 ||
           (owner.IsA('CTV_Player') && CTV_Player(Level.Player).bWeaponObstructed))
    	{
            AmmoUsed -= int(AmmoUsed);
            Level.Player.bFire = 0;
    		GoToState('Idle');
    	}
	}

    event BeginState()
    {
        AmmoUsed = 0;
        StartFireTime = Level.TimeSeconds;
    }

    event EndState()
    {
        bStillFiring = FALSE;
        StopFireTime = Level.TimeSeconds;
    }

Begin:

}

/*****************************************************************************
  STATE:        AltFiring
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
                00-04-29 Simon  Removed use of PlyrPwn reference
*****************************************************************************/
state AltFiring
{
	function Tick(float DeltaTime)
	{
        Global.Tick(DeltaTime);
		ProjectedCrosshair.bHidden = true;
    	if(Level.Player.bAltFire == 0)
    	{
			ProjectedCrosshair.bHidden = false;
    		GoToState('Idle');	// don't allow firing while alt scrolling hud
    	}
	}

Begin:

}

//
// defaults
//
