/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserRifleFXImpactHalo
*
*  Author        Simon Hallam
*
*  Date          99-08-19
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_FederationPhaserRifleFXImpactHalo expands DS9_BeamWeaponImpactHalo;

#exec TEXTURE IMPORT NAME=FedPhaserRifleImpactHalo01 FILE=Textures\FedPhaserImpactHalo01.PCX
#exec TEXTURE IMPORT NAME=FedPhaserRifleImpactHalo02 FILE=Textures\FedPhaserImpactHalo02.PCX
#exec TEXTURE IMPORT NAME=FedPhaserRifleImpactHalo03 FILE=Textures\FedPhaserImpactHalo03.PCX
#exec TEXTURE IMPORT NAME=FedPhaserRifleImpactHalo04 FILE=Textures\FedPhaserImpactHalo04.PCX
#exec TEXTURE IMPORT NAME=FedPhaserRifleImpactHalo05 FILE=Textures\FedPhaserImpactHalo05.PCX

var texture TexList[5];

/*****************************************************************************
  STATE:        Idle
  DESCRIPTION:  Does absolutely nothing, we expect our parent class to kick us
                into the FadeOut state whenever it feels like it - this is so
                weapons with long beam times can have an extended muzzle flash
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
state Idle
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  the sprite gets bigger
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        Texture = TexList[Rand(5)];
    }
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
        Super.Tick(DeltaTime);
        Texture = TexList[Rand(5)];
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
        Super.Tick(DeltaTime);
        Texture = TexList[Rand(5)];
    }

Begin:

    DesiredLightBrightness = 0.0;
}

//
// initial defaults
//
