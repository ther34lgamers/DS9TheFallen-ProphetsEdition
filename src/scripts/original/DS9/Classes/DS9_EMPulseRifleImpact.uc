/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleImpact
*
*  Author        Simon Hallam
*
*  Date          00-03-29
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleImpact expands Effects;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=EMPulseRifleImpactMesh C3DFILE=..\ds9\MODELS\GrigariEMPulseCannonImpact01.c3d MLOD=0

#exec MESHMAP NEW MESHMAP=EMPulseRifleImpactMesh MESH=EMPulseRifleImpactMesh
//#exec OBJ LOAD FILE=..\textures\DS9_GriPCannon.utx
#exec MESHMAP SETTEXTURE MESHMAP=EMPulseRifleImpactMesh NUM=0 TEXTURE=Gri_Rays01
//#exec MESHMAP SETTEXTURE MESHMAP=EMPulseRifleImpactMesh NUM=1 TEXTURE=Gri_Impact02
#exec MESHMAP SETTEXTURE MESHMAP=EMPulseRifleImpactMesh NUM=1 TEXTURE=Gri_Impact03

//
// import the audio resources we'll need
//
#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

//
// variables
//
var sound SparkSound[10];

var DS9_EMPulseRifleImpactShockSound ShockSound;
var float PowerFactor;
var float FadeRadius;
var float FadeRate;
var float ScaleRate;

var float FlashTime;
var float fAmbientGlow;

var float AnimFrameVelocity;
var float AnimFrameAcceleration;
var float AnimFrameAccelerationAcceleration;
var float TimeSinceStarted;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-03-30 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    ScaleRate = 10;
    fAmbientGlow = default.AmbientGlow;

    AnimFrameVelocity = 320.0;
    AnimFrameAcceleration = 0.0;
    AnimFrameAccelerationAcceleration = -1000.0;

	PlaySound(SparkSound[Rand(ArrayCount(SparkSound))], Slot_None, 1.0, FALSE, 3000.0, 0.8);
}

/*****************************************************************************
  FUNCTION:     SetPowerFactor
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function SetPowerFactor(float NewPowerFactor)
{
    PowerFactor = NewPowerFactor;

    if(PowerFactor > 0.4)
        FlashTime = PowerFactor * 0.1;

    FadeRadius = PowerFactor * 8.0;

    FadeRate = 0.5 / PowerFactor;
    if(FadeRate > 6.0)
        FadeRate = 6.0;

    DrawScale = PowerFactor * 2.0;

    AnimFrame = 0.0;
}

/*****************************************************************************
  STATE:        Expand
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
auto state Expand
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  Expand the effect & fade it out
      REVISIONS:    00-03-29 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        TimeSinceStarted += DeltaTime;

        if(TimeSinceStarted < (PowerFactor * 0.15))
            AnimFrame += DeltaTime * 1000.0;
        else
            AnimFrame -= DeltaTime * (1.0 + (PowerFactor * 1.0));

        if(AnimFrame > 1.0)
            AnimFrame = 1.0;

        if(AnimFrame < 0.0)
            AnimFrame = 0.0;

        NewRotation = Rotation;
        NewRotation.Yaw  += DeltaTime * 3397;
        NewRotation.Pitch  += DeltaTime * 55397;
        SetRotation(NewRotation);

        DrawScale += DeltaTime * ScaleRate;
        ScaleRate -= DeltaTime * 2.0;
        if(ScaleRate < 1.0)
            ScaleRate = 1.0;

        fAmbientGlow -= DeltaTime * 300.0;

        if(fAmbientGlow < 0.0)
            fAmbientGlow = 0.0;

        AmbientGlow = fAmbientGlow;

        if(TimeSinceStarted > 0.2)
            ScaleGlow -= DeltaTime * 2.4;

        if(ScaleGlow <= 0)
        {
            if(ShockSound != None)
                ShockSound.Destroy();

            Destroy();
        }
	}
}

//
// defaults
//
