/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ProjectileHoming
*
*  Author        Simon Hallam
*
*  Date          00-03-14
*
*  Portability   Platform dependent (unreal)
*
*  Description   Baseclass for a projectile that "homes in" on it's target
*********************************************************************************/
class DS9_ProjectileHoming expands DS9_Projectile;

//
//  \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
//  Instructions for coders using this class
//  /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
//
//  Revision history:  <Simon 00-03-14> First pass.
//
//
//
//
//
//

//
// variables
//
var actor Target;                                               // the object we're homing in on
var float AngularAccelerationInRadiansPerSecondPerSecond;       // determines that rate at which the AngularVelocityInRadiansPerSecond changes
var float MaxAngularVelocityInRadiansPerSecond;                 // defines our maximum turn speed (smaller value gives you a projectile that
                                                                // doesn't home in as tightly on its designated target

var float PitchVelocityInUnrealUnitsPerSecond;                  // current yaw turn rate in unreal units / second
var float YawVelocityInUnrealUnitsPerSecond;                    // current yaw turn rate in unreal units / second
var float AngularAccelerationInUnrealUnitsPerSecondPerSecond;   // AngularAccelerationInRadiansPerSecondPerSecond internally converted to unreal units
var float MaxAngularVelocityInUnrealUnitsPerSecond;             // MaxAngularVelocityInRadiansPerSecond internally converted to unreal units

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    00-03-14 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    AngularAccelerationInUnrealUnitsPerSecondPerSecond = AngularAccelerationInRadiansPerSecondPerSecond * 10430.38;
    MaxAngularVelocityInUnrealUnitsPerSecond = MaxAngularVelocityInRadiansPerSecond * 10430.38;
}

/*****************************************************************************
  FUNCTION:     SetTarget
  DESCRIPTION:  Our owner (although it doesn't have to be) calls SetTarget to
                lock us onto an actor we'll try to home in on & destroy.
                NOTE: If the actor value passed is None the projectile will
                      continue to fly forwards along whatever its current
                      orientation is.
  REVISIONS:    00-03-14 Simon  -started-
*****************************************************************************/
function SetTarget(actor NewTarget)
{
    Target = NewTarget;
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    00-03-14 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    local rotator RotationToTarget, NewRotation;
    local int ItsASign;

    Target = Level.Player;

    if(Target != None)
    {
        RotationToTarget = rotator(Target.Location - Location);

        //
        // finure out which way we gotsta turn the pitch
        //
		if(Rotation.Pitch > RotationToTarget.Pitch)
		{
			if(Rotation.Pitch - RotationToTarget.Pitch < 32768)
                ItsASign = -Min((Rotation.Pitch - RotationToTarget.Pitch), Abs(10.0));
			else
                ItsASign =  Min((RotationToTarget.Pitch + 65536 - Rotation.Pitch), Abs(10.0));
		}
		else
		{
			if(RotationToTarget.Pitch - Rotation.Pitch < 32768)
            {
                ItsASign = Min((RotationToTarget.Pitch - Rotation.Pitch), Abs(10.0));
            }
			else
            {
                ItsASign = -Min((Rotation.Pitch + 65536 - RotationToTarget.Pitch), Abs(10.0));
            }
		}

        //
        // increase or decrease PitchVelocityInUnrealUnitsPerSecond to turn us towards the target
        //
        if(ItsASign < 0)
            PitchVelocityInUnrealUnitsPerSecond -= DeltaTime * AngularAccelerationInUnrealUnitsPerSecondPerSecond;
        else
            PitchVelocityInUnrealUnitsPerSecond += DeltaTime * AngularAccelerationInUnrealUnitsPerSecondPerSecond;

        //
        // finure out which way we gotsta turn the yaw
        //
		if(Rotation.Yaw > RotationToTarget.Yaw)
		{
			if(Rotation.Yaw - RotationToTarget.Yaw < 32768)
                ItsASign = -Min((Rotation.Yaw - RotationToTarget.Yaw), Abs(10.0));
			else
                ItsASign =  Min((RotationToTarget.Yaw + 65536 - Rotation.Yaw), Abs(10.0));
		}
		else
		{
			if(RotationToTarget.Yaw - Rotation.Yaw < 32768)
                ItsASign = Min((RotationToTarget.Yaw - Rotation.Yaw), Abs(10.0));
			else
                ItsASign = -Min((Rotation.Yaw + 65536 - RotationToTarget.Yaw), Abs(10.0));
		}

        //
        // increase or decrease YawVelocityInUnrealUnitsPerSecond to turn us towards the target
        //
        if(ItsASign < 0)
            YawVelocityInUnrealUnitsPerSecond -= DeltaTime * AngularAccelerationInUnrealUnitsPerSecondPerSecond;
        else
            YawVelocityInUnrealUnitsPerSecond += DeltaTime * AngularAccelerationInUnrealUnitsPerSecondPerSecond;

        //
        // clamp pitch velocity to +/- MaxAngularVelocityInUnrealUnitsPerSecond
        //
        if(PitchVelocityInUnrealUnitsPerSecond > MaxAngularVelocityInUnrealUnitsPerSecond)
            PitchVelocityInUnrealUnitsPerSecond = MaxAngularVelocityInUnrealUnitsPerSecond;

        if(PitchVelocityInUnrealUnitsPerSecond < (-MaxAngularVelocityInUnrealUnitsPerSecond))
            PitchVelocityInUnrealUnitsPerSecond = (-MaxAngularVelocityInUnrealUnitsPerSecond);

        //
        // clamp yaw velocity to +/- MaxAngularVelocityInUnrealUnitsPerSecond
        //
        if(YawVelocityInUnrealUnitsPerSecond > MaxAngularVelocityInUnrealUnitsPerSecond)
            YawVelocityInUnrealUnitsPerSecond = MaxAngularVelocityInUnrealUnitsPerSecond;

        if(YawVelocityInUnrealUnitsPerSecond < (-MaxAngularVelocityInUnrealUnitsPerSecond))
            YawVelocityInUnrealUnitsPerSecond = (-MaxAngularVelocityInUnrealUnitsPerSecond);

        NewRotation.Pitch = Rotation.Pitch + DeltaTime * PitchVelocityInUnrealUnitsPerSecond;
        NewRotation.Yaw = Rotation.Yaw + DeltaTime * YawVelocityInUnrealUnitsPerSecond;

        SetRotation(NewRotation);

        Velocity = vector(Rotation) * VSize(Velocity);
    }
}

/*****************************************************************************
  FUNCTION      MinRotation
  DESCRIPTION:
  REVISIONS:    00-03-15 Simon  -started-
*****************************************************************************/
function int MinRotation(int RotateDelta)
{
    local int AbsRotateDelta;

    AbsRotateDelta = abs(RotateDelta) & 0xFFFF;

    //
    // if rotation is more tham half a circle flip direction
    //
    if(AbsRotateDelta > 0x8000)
    {
        return 0x10000 - AbsRotateDelta;
    }
    else
        return AbsRotateDelta;
}

//
// defaults
//
