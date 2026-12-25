/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoBugSpitDecal
*
*  Author        Simon Hallam
*
*  Date          99-09-30
*
*  Portability   Platform dependent (unreal)
*
*  Description
*                SPECIAL NOTE: The player character never gets a weapon that will
*                              fire this projectile
*********************************************************************************/
class DS9_JerradoBugSpitDecal expands CTV_Quad;

//
// import the graphic resources we'll need
//
#exec TEXTURE IMPORT NAME=JerradoBugSpitDecal FILE=Textures\Jer_BugSpitFX_Scorch01.PCX

//
// variables
//
var float FadeRate;
var float ScaleGlowVelocity;

/*****************************************************************************
  STATE:        FadeIn
  DESCRIPTION:
  REVISIONS:    99-09-30 Simon  -started-
*****************************************************************************/
auto state FadeIn
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite fades out, we kill ourself when ScaleGlow is less
                    than Zero
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        ScaleGlow += ScaleGlowVelocity * DeltaTime;

        if(ScaleGlow >= 1.0)
            GotoState('Idle');
    }
}

/*****************************************************************************
  STATE:        Idle
  DESCRIPTION:  Does absolutely nothing
  REVISIONS:    99-09-30 Simon  -started-
*****************************************************************************/
state Idle
{
}

//
// initial defaults
//
