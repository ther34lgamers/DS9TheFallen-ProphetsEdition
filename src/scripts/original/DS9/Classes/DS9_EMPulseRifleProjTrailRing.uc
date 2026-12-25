/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleProjTrailRing
*
*  Author        Simon Hallam
*
*  Date          00-03-28
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleProjTrailRing expands CTV_Quad;

//
// import the graphic resources we'll need
//
// #exec OBJ LOAD FILE=..\textures\DS9_GriPCannon.utx


/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    Acceleration.Z = 0.0;
}

/*****************************************************************************
  FUNCTION:     SetPowerFactor
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function SetPowerFactor(float NewPowerFactor)
{
    Acceleration.Z = NewPowerFactor;    // Some nasty stuff happens here...
                                        // Our custom physics state uses the Acceleration.Z value as the expansion rate for the
                                        // multimeshed rings, note that it is NOT used linearly.
                                        //
}

/*****************************************************************************
  STATE:        FadeoutAndDie
  DESCRIPTION:  Waits 3 seconds then destroys ourself
  REVISIONS:    00-03-28 Simon  -started-
*****************************************************************************/
state FadeoutAndDie
{
Begin:

    Sleep(3.0);
    Destroy();
}

//
// defaults
//
