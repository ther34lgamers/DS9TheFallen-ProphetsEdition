/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamWeaponImpactFlash
*
*  Author        Simon Hallam
*
*  Date          99-08-19
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_BeamWeaponImpactFlash expands CTV_QuadAnim;

//
// variables (like you couldn't tell!)
//
var float Brightness;

/*****************************************************************************
  STATE:        FadeIn
  DESCRIPTION:
  REVISIONS:    99-08-19 Simon  -started-
*****************************************************************************/
auto state FadeIn
{
    Begin:

        Brightness = LightBrightness;
        Sleep(0.2);
        GotoState('Loop');
}

/*****************************************************************************
  STATE:        Loop
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
state Loop
{
}

/*****************************************************************************
  STATE:        FadeOut
  DESCRIPTION:
  REVISIONS:    99-08-19 Simon  -started-
*****************************************************************************/
state FadeOut
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-08-19 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        Super.Tick(DeltaTime);

        Brightness -= DeltaTime *  600.0;

        if(Brightness > 0)
            LightBrightness = Brightness;
        else
            Destroy();
    }
}

//
// defaults
//
