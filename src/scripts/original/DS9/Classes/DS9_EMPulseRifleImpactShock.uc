/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleImpactShock
*
*  Author        Simon Hallam
*
*  Date          00-03-28
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleImpactShock expands Effects;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=EMPulseRifleImpactShockMesh C3DFILE=..\ds9\MODELS\GrigariEMPulseCannonShockWave01.c3d

#exec MESHMAP NEW MESHMAP=EMPulseRifleImpactShockMesh MESH=EMPulseRifleImpactShockMesh
#exec OBJ LOAD FILE=..\textures\DS9_ForceFields.utx
#exec MESHMAP SETTEXTURE MESHMAP=EMPulseRifleImpactShockMesh NUM=0 TEXTURE=DS9_ForceFields.ForceFields.GrigariFF

//
// variables
//
var DS9_EMPulseRifleImpactShockSound ShockSound;
var float PowerFactor;
var float FadeRadius;
var float FadeRate;
var float ScaleRate;

/*****************************************************************************
  FUNCTION:     SetPowerFactor
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function SetPowerFactor(float NewPowerFactor)
{
    PowerFactor = NewPowerFactor;

    FadeRadius = PowerFactor * 8.0;

    FadeRate = 0.5 / PowerFactor;
    if(FadeRate > 6.0)
        FadeRate = 6.0;

    ScaleRate = 20 + PowerFactor * 20.0;
}

/*****************************************************************************
  STATE:        Expand
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
auto state Expand
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-03-29 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        DrawScale = 0.0;
        SetRotation(rotator(VRand() * 0xFFFF));
        ShockSound = Spawn(class'DS9_EMPulseRifleImpactShockSound', Self,, Location, Rotation);
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  Expand the effect & fade it out
      REVISIONS:    00-03-29 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        NewRotation = Rotation;
        NewRotation.Roll += DeltaTime * 2800;
        NewRotation.Yaw  += DeltaTime * 1397;
        SetRotation(NewRotation);

        DrawScale += DeltaTime * ScaleRate;
        ShockSound.SetRadiusAndPower(DrawScale * 64.0, ScaleGlow * PowerFactor);

        if(DrawScale > FadeRadius)
        {
            ScaleGlow -= DeltaTime * FadeRate;

            if(ScaleGlow <= 0)
            {
                ShockSound.Destroy();
                Destroy();
            }
        }
	}
}

//
// defaults
//
