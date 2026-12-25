/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TurretPieceGun
*
*  Author        Simon Hallam
*
*  Date          00-05-07
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_TurretPieceGun expands DS9_TurretPiece;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-02-29 Simon	-started-
*****************************************************************************/
//function PostBeginPlay()
//{
//}

function GetTricorderFOVData( out float theFov, out float theRange )
{
	local DS9_TurretController control;

	control = DS9_TurretController( Owner );

	if( control == None )
		return;

	if( Owner.IsInState( 'Dormant' ) )
	{
		theFOV = 0;
		theRange = 0;
	}
	else
	{
		theFOV = control.MaxCameraFieldOfViewInDegrees;
		theRange = control.MaxAttackRange;
	}
}

//
// defaults
//
