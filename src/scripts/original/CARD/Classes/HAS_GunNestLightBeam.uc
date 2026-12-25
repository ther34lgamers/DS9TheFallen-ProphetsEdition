/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_GunNestLightBeam
*
*  Author        Simon Hallam
*
*  Date          00-04-05
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class HAS_GunNestLightBeam extends Light;


/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-04-05 Simon  -started-
*****************************************************************************/
function BeginPlay()
{
	DrawType = DT_None;
}

/*****************************************************************************
  FUNCTION      Tick
  DESCRIPTION:
  REVISIONS:    00-04-05 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    local vector X, Y, Z;

    SetRotation(Owner.Rotation);
    GetAxes(Rotation, X, Y, Z);
    SetLocation(Owner.Location + 3.20 * X - 22.00 * Y);
}

