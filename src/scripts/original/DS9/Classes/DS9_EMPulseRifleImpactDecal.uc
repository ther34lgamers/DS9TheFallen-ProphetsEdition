/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleImpactDecal
*
*  Author        Simon Hallam
*
*  Date          00-09-27
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_EMPulseRifleImpactDecal expands CTV_Quad;

auto state FadeOut
{
    function Tick(float DeltaTime)
    {
        DrawScale += DeltaTime * 0.4;

        if(ScaleGlow > 0.0)
            ScaleGlow -= DeltaTime * 0.6;
        else
            Destroy();
    }
}

//
// default values
//
