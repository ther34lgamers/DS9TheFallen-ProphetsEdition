//*********************************************************************************
//  GRI_LaserEye
//*********************************************************************************
class GRI_LaserEye expands DS9_BeamWeaponFX;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=LaserTurretTargetBeamMesh C3DFILE=MODELS\ARD_LaserTurretTargetBeam2.c3d

//
// variables
//
var  float   WiggleScanAngleA, WiggleScanAngleB;
var  float   WiggleScanAmplitudeA, WiggleScanAmplitudeB;
var  GRI_EyeGlow EyeGlow;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();
	SectionAxisScale = Vect( 1.0, 0.2, 0.2 );
	BeamSectionColorFilter = Vect( 1.0, 0.0, 0.0 );
    EyeGlow = Spawn(class'GRI_EyeGlow', self);
}

/*****************************************************************************
  FUNCTION:     PlayFireSound
  DESCRIPTION:
  REVISIONS:
*****************************************************************************/
function PlayFireSound()
{
}

/*****************************************************************************
  FUNCTION:     Destroy
  DESCRIPTION:
  REVISIONS:    00-08-18 Simon  -started-
*****************************************************************************/
function Destroyed()
{
    if(EyeGlow != NONE)
        EyeGlow.Destroy();

    Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     CalcWeaponTipRotationAndLocation
  DESCRIPTION:
  REVISIONS:    99-08-18 Simon  -started-
				5/30/00 Matt
                00-07-27 Simon  Added wiggle scan.
*****************************************************************************/
function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local vector  WeaponAxesY, WeaponAxesZ;
	local vector  Loc;
	local Rotator Rot;

	if ( Owner == None )
		return;

    WiggleScanAngleA += DeltaTime *  7.33;
    WiggleScanAngleB += DeltaTime * 10.68;

    WeaponTipRotation.Pitch += WiggleScanAmplitudeA * sin(WiggleScanAngleA);
    WeaponTipRotation.Yaw += WiggleScanAmplitudeB * sin(WiggleScanAngleB);

	GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);

    if(EyeGlow != NONE)
        EyeGlow.SetLocation(WeaponTipLocation);
}

//
// defaults
//
