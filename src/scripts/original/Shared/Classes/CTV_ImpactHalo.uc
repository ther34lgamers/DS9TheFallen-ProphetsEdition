/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ImpactHalo
*
*  Author        Simon Hallam
*
*  Date          99-09-16
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class CTV_ImpactHalo expands CTV_Quad;

//
// variables (like you couldn't tell!)
//
var float MaxDrawScale;
var float DrawScaleVelocity;
var float DrawScaleAcceleration;
var float ScaleGlowVelocity;
var float ScaleGlowAcceleration;

var float FadeOutDrawScaleVelocity;
var float FadeOutDrawScaleAcceleration;
var float FadeOutMaxDrawScale;
var bool  bForceFadeOutDrawScaleVelocity;

var float DesiredLightBrightness;
var float Brightness;

var bool bSpinIn;
var bool bSpinOut;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    99-11-17 Simon -started-
*****************************************************************************/
function PostBeginPlay()
{
    local Rotator NewRot;

    Brightness = LightBrightness;

    NewRot = Rotation;
    NewRot.Roll += Rand(65536);
    SetRotation(NewRot);
}

/*****************************************************************************
  FUNCTION:     WhatShouldIDoAfterFadeIn
  DESCRIPTION:  gets called after we've faded all the way in
  REVISIONS:    99-09-16 Simon -started-
*****************************************************************************/
function WhatShouldIDoAfterFadeIn()
{
    GoToState('FadeOut');
}

/*****************************************************************************
  FUNCTION:     UpdateLightBrightness
  DESCRIPTION:  gets called after we've faded all the way in
  REVISIONS:    99-09-16 Simon -started-
*****************************************************************************/
function UpdateLightBrightness(float DeltaTime)
{
    local float BrightnessVelocity;

    if(DesiredLightBrightness > Brightness)
        BrightnessVelocity = DeltaTime * 600.0;
    else
        BrightnessVelocity = DeltaTime * -600.0;

    Brightness += BrightnessVelocity;

    if(Brightness > 0.0)
        LightBrightness = Brightness;
    else
        LightBrightness = 0;
}

/*****************************************************************************
  STATE:        FadeIn
  DESCRIPTION:  We've just been created, increase our DrawScale to it's max
                value (DrawScaleMax) then kick into the Idle state waiting for
                our owner object to tell us when to fade out
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
auto state FadeIn
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite gets bigger
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local Rotator NewRot;

        if(bSpinIn)
        {
            NewRot = Rotation;
            NewRot.Roll += Rand(65536);
            SetRotation(NewRot);
        }

        DrawScale+= DrawScaleVelocity * DeltaTime;
        DrawScaleVelocity += DrawScaleAcceleration * DeltaTime;

        if(DrawScale > MaxDrawScale)
        {
            DrawScale = MaxDrawScale;
            WhatShouldIDoAfterFadeIn();
        }
    }

Begin:

    DesiredLightBrightness = LightBrightness;
}

/*****************************************************************************
  STATE:        FadeOut
  DESCRIPTION:  yousay weesa gonna fadeout & die?
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
state FadeOut
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite fades out, we kill ourself when ScaleGlow is less
                    than Zero
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local Rotator NewRot;

        UpdateLightBrightness(DeltaTime);

        if(bSpinOut)
        {
            NewRot = Rotation;
            NewRot.Roll += Rand(65536);
            SetRotation(NewRot);
        }

        if(bForceFadeOutDrawScaleVelocity)
        {
            DrawScale+= FadeOutDrawScaleVelocity * DeltaTime;
            FadeOutDrawScaleVelocity += FadeOutDrawScaleAcceleration * DeltaTime;
        }
        else
        {
            DrawScale+= DrawScaleVelocity * DeltaTime;
            DrawScaleVelocity += FadeOutDrawScaleAcceleration * DeltaTime;
        }

        if(DrawScale > FadeOutMaxDrawScale)
        {
            DrawScale = FadeOutMaxDrawScale;
        }

        ScaleGlow += ScaleGlowVelocity * DeltaTime;
        ScaleGlowVelocity += ScaleGlowAcceleration * DeltaTime;

        if(ScaleGlow < 0.0)
        {
            ScaleGlow = 0.0;

            if(LightBrightness <= 0)
                Destroy();
        }
    }

Begin:

    DesiredLightBrightness = 0.0;
}

//
// initial defaults
//
