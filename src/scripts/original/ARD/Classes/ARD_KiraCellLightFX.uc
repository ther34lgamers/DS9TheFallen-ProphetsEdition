/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_KiraCellLightFX
*
*  Author        Michel de Messieres
*
*  Date          99-08-18
*
*  Portability   Platform dependent (unreal)
*
*  Description	Used by DS9_HotSparks
*
*********************************************************************************/
class ARD_KiraCellLightFX expands Effects;

function On()
{
     LightBrightness=150;
     LightHue=0;
     LightSaturation=255;
     LightCone=128;
     LightEffect=LE_NONE;
     LightPeriod=0;
     LightRadius=5;
     LightType=LT_Steady;
     VolumeBrightness=0;
}

function Off()
{
     LightType=LT_None;
}

