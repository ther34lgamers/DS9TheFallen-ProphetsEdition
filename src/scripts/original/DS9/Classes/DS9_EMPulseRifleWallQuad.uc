/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleWallQuad
*
*  Author        Simon Hallam
*
*  Date          00-03-27
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleWallQuad expands CTV_Quad;

// #exec OBJ LOAD FILE=..\textures\DS9_GriPCannon.utx


function PostBeginPlay()
{
}

/*****************************************************************************
  STATE:        Idle
  DESCRIPTION:
  REVISIONS:    00-03-28 Simon  -started-
*****************************************************************************/
auto state Idle
{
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
// initial defaults
//
