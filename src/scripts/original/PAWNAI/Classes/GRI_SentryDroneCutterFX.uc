
//*****************************************************************************
//*****************************************************************************
//
//	GRI_SentryDroneCutterFX.uc
//
//*****************************************************************************
//*****************************************************************************

class GRI_SentryDroneCutterFX expands GRI_LaserEye;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-06-05 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    Super.PostBeginPlay();
    BeamSectionColorFilter = vect(0.8, 0.0, 1.0);
    TailParticleColorFilter = vect(0.8, 0.0, 1.0);
}

/*****************************************************************************
  FUNCTION:     CalcWeaponTipRotationAndLocation
  DESCRIPTION:
  REVISIONS:    00-06-05 Simon  Based on GRI_LaserEye.uc
				5/30/00 Matt
*****************************************************************************/
function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local vector	WeaponAxesY, WeaponAxesZ;
	local vector	Loc;
	local Rotator	Rot;

	if ( Owner == None )
		return;

	GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
}

//
// defaults
//
