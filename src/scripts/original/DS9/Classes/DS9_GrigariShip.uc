//=============================================================================
// DS9_GrigariShip
//=============================================================================
class DS9_GrigariShip expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_GrigariShip C3DFILE=MODELS\DS9_GrigariShip.c3d

var(ProjSpeedOverride) float ProjSpeedOverride;

/*****************************************************************************
  FUNCTION:     CutSceneFire
  DESCRIPTION:
  REVISIONS:    00-10-04 Simon  -started-
*****************************************************************************/
function CutSceneFire(optional actor TargetActor)
{
    local DS9_EMPulseRifleProj Proj;
	local vector vl, vr;
	local rotator rl, rr;

	C3DGetAttachPtCoords('FireL', vl, rl);
	C3DGetAttachPtCoords('FireR', vr, rr);

    if(TargetActor != NONE)
    {
        Proj = Spawn(class'DS9_EMPulseRifleProj', self,, vl, rotator(TargetActor.Location - vl));
        Proj.SetPowerFactor(0.5);
        Proj.bSpeedOverride = TRUE;
        Proj.SpeedOverride = ProjSpeedOverride;
		Proj.GotoState('Flying');

        Proj = Spawn(class'DS9_EMPulseRifleProj', self,, vr, rotator(TargetActor.Location - vr));
        Proj.SetPowerFactor(0.5);
        Proj.bSpeedOverride = TRUE;
        Proj.SpeedOverride = ProjSpeedOverride;
		Proj.GotoState('Flying');
    }
    else
    {
        Proj = Spawn(class'DS9_EMPulseRifleProj', self,, vl, Rotation);
        Proj.SetPowerFactor(0.5);
        Proj.bSpeedOverride = TRUE;
        Proj.SpeedOverride = ProjSpeedOverride;
		Proj.GotoState('Flying');

        Proj = Spawn(class'DS9_EMPulseRifleProj', self,, vr, Rotation);
        Proj.SetPowerFactor(0.5);
        Proj.bSpeedOverride = TRUE;
        Proj.SpeedOverride = ProjSpeedOverride;
		Proj.GotoState('Flying');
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

