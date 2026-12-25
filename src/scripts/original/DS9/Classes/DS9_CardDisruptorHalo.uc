/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorHalo
*
*  Author        Simon Hallam
*
*  Date          99-08-19
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptorHalo expands CTV_Quad;

//#exec TEXTURE IMPORT NAME=CardDisruptorImpactHalo FILE=..\ds9\Textures\DS9_CardassianDisruptorImpactHalo.PCX GROUP=Skins
#exec TEXTURE IMPORT NAME=CardDisruptorImpactHalo FILE=..\ds9\Textures\cardisruptorimpacthalo.PCX GROUP=Skins

//
// variables (like you couldn't tell!)
//
var float SizeVelocity;
Var float SizeAcceleration;

var float FadeVelocity;
Var float FadeAcceleration;

/*****************************************************************************
  STATE:        Astate
  DESCRIPTION:
  REVISIONS:    99-08-19 Simon  -started-
*****************************************************************************/
auto state Astate
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite gets bigger
      REVISIONS:    99-08-19 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local Rotator NewRot;

        NewRot = Rotation;
        NewRot.Roll += Rand(65536);
        SetRotation(NewRot);

        DrawScale    += SizeVelocity * DeltaTime;
        SizeVelocity += SizeAcceleration * DeltaTime;

        if(DrawScale > 0.50)
        {
            ScaleGlow += FadeVelocity * DeltaTime;
        }

        if(ScaleGlow < 0.0)
            Destroy();
    }

    Begin:

        FadeVelocity     = -13.0;
        SizeVelocity     =  10.0;
        SizeAcceleration = 600.0;
}

//
// initial defaults
//
