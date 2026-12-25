/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         JemHadarShip
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class JemHadarShip expands Decoration;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JemHadarShip C3DFILE=MODELS\JemHadarShip.c3d

/*****************************************************************************
  FUNCTION:     CutSceneFire
  DESCRIPTION:
  REVISIONS:    00-10-04 Simon  -started-
*****************************************************************************/
function CutSceneFire(optional actor TargetActor)
{
    local ARD_ShipProj Proj;
	local vector v;
	local rotator r;

	C3DGetAttachPtCoords('Fire', v, r);

    if(TargetActor != NONE)
    {
        Spawn(class'ARD_ShipProj', self,, v, rotator(TargetActor.Location - v));
    }
    else
    {
        Spawn(class'ARD_ShipProj', self,, v, Rotation);
    }
}

/*****************************************************************************
  FUNCTION:     Trigger
  DESCRIPTION:
  REVISIONS:    00-10-04 Simon  -started-
*****************************************************************************/
event Trigger(actor Other, pawn EventInstigator)
{
    CutSceneFire();
}

//
// presets
//
