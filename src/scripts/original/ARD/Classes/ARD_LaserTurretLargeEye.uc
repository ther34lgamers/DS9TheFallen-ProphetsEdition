/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_LaserTurretLargeEye
*
*  Author        Simon Hallam
*
*  Date          00-03-10
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class ARD_LaserTurretLargeEye expands DS9_TurretPiece;

//
// import the art stuff we need
//
#exec MESH C3DIMPORT MESH=ArduriaLaserTurretLargeEyeMesh C3DFILE=MODELS\ARD_LaserTurretLargeEye.c3d

#exec MESHMAP NEW MESHMAP=ArduriaLaserTurretLargeEyeMesh MESH=ArduriaLaserTurretLargeEyeMesh
#exec OBJ LOAD FILE=textures\DS9_JemLTurret.utx PACKAGE=ARD.JemLTurret
#exec MESHMAP SETTEXTURE MESHMAP=ArduriaLaserTurretLargeEyeMesh NUM=0 TEXTURE=LTurretEye01

//
// variables
//
var DS9_ArduriaLaserTurretLarge Turret;
var ARD_LaserTurretTargetBeam TargetBeam;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-03-11 Simon	-started-
*****************************************************************************/
function PostBeginPlay()
{
    local vector NewLocation;
    local vector X, Y, Z;

    GetAxes(Rotation, X, Y, Z);
    NewLocation = Location + 27.0 * X +
                              0.0 * Y +
                           -136.5 * Z;

    SetLocation(NewLocation);

    Turret = DS9_ArduriaLaserTurretLarge(Owner);

    //
    // eye is only allowed pitch & yaw control
    //
    RotationRate.Pitch = class'DS9_ArduriaLaserTurretLarge'.default.TrackingPitchVelocityInDegrees * 182.0444444;
    RotationRate.Yaw = class'DS9_ArduriaLaserTurretLarge'.default.TrackingYawVelocityInDegrees * 182.0444444;
}

/*****************************************************************************
  FUNCTION      LookAt
  DESCRIPTION:  Tracks pitch & yaw values towards the LocationLookAt, if we
                can't get to face the location because we've reached a
                rotation constraint, we stop at that constraint.
  REVISIONS:    00-05-07 Simon  -started-
*****************************************************************************/
function LookAt(vector LocationToLookAt)
{
    local rotator BaseRelTargetRot, BaseRelTurretRot;
    local vector X, Y, Z;

    //
    // calculate base relative rotations for the target & our turret / eye
    //
    GetAxes(Rotation, X, Y, Z);
	BaseRelTargetRot = rotator((LocationToLookAt - Location) << Rotation);
	BaseRelTurretRot = rotator(X << Rotation);

    //
    // ensure the target rotation yaw component is within the constraints
    //
    if(BaseRelTargetRot.Yaw < Turret.MinYaw)
        BaseRelTargetRot.Yaw = Turret.MinYaw;

    if(BaseRelTargetRot.Yaw > Turret.MaxYaw)
        BaseRelTargetRot.Yaw = Turret.MaxYaw;

    //
    // set the rotation to turn the yaw component to & the direction in which we should go to get there
    //
    DesiredRotation.Yaw = Rotation.Yaw + BaseRelTargetRot.Yaw;
    RotationRate.Yaw = Turret.TrackingYawVelocity * GetSign(BaseRelTargetRot.Yaw - BaseRelTurretRot.Yaw, 1.0);

    //
    // ensure the target rotation pitch component is within the constraints
    //
    if(BaseRelTargetRot.Pitch < Turret.MinPitch)
        BaseRelTargetRot.Pitch = Turret.MinPitch;

    if(BaseRelTargetRot.Pitch > Turret.MaxPitch)
        BaseRelTargetRot.Pitch = Turret.MaxPitch;

    //
    // set the rotation to turn the pitch component to & the direction in which we should go to get there
    //
    DesiredRotation.Pitch = Rotation.Pitch + BaseRelTargetRot.Pitch;
    RotationRate.Pitch = Turret.TrackingPitchVelocity * GetSign(BaseRelTargetRot.Pitch - BaseRelTurretRot.Pitch, 1.0);
}

/*****************************************************************************
  FUNCTION      GetSign
  DESCRIPTION:  returns +1.0, -1.0 or 0.0 depending on the size & sign of the
                param passes
  REVISIONS:    00-04-23 Simon  -started-
*****************************************************************************/
function float GetSign(float Value, float Hysteresis)
{
    if(Value > Hysteresis)
        return 1.0;

    if(Value < -Hysteresis)
        return -1.0;

    return 0.0;
}

auto state Tracking
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:
      REVISIONS:    00-03-11 Simon	-started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        if(owner != NONE)
        {
            if(owner.IsInState('Dormant'))
            {
                if(TargetBeam != NONE)
                    TargetBeam.Destroy();
            }
            else
            {
                if(TargetBeam == NONE)
                    TargetBeam = Spawn(class'ARD_LaserTurretTargetBeam', self,, location, rotation);
            }
      }

        if(TargetBeam != None)
            TargetBeam.SetLocation(Location);

        if(Turret != None)
            if(Turret.Target != None)
            {
                //
                // our turret owner currently has a valid target, we're gonna point straight at it & make the targeting beam
                // point at it too
                //
                LookAt(Turret.TargetLocation);

                if(TargetBeam != NONE)
                    TargetBeam.SetRotation(Rotation);
            }
            else
            {
                //
                // our turret owner currently does NOT have a valid target, we're gonna point in roughly
                // the same direction as the gun turret
                //
                DesiredRotation.Pitch = Turret.Gun.Rotation.Pitch;
                DesiredRotation.Yaw = Turret.Gun.Rotation.Yaw;

                if(TargetBeam != NONE)
                    TargetBeam.SetRotation(Turret.Gun.Rotation);
            }
    }

    /*****************************************************************************
      FUNCTION      BeginState
      DESCRIPTION:
      REVISIONS:    00-03-13 Simon  -started-
    *****************************************************************************/
//    function BeginState()
//    {
//        TargetBeam = Spawn(class'ARD_LaserTurretTargetBeam', self,, location, rotation);
//    }
}

//
// defaults
//
