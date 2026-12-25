/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         CARD_TransporterTube
*
*  Author        Simon Hallam
*
*  Date          00-09-20
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class CARD_TransporterTube expands Effects;

//
// import graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=TransporterTubeMesh C3DFILE=MODELS\CARD_TransporterTube.c3d MLOD=0
#exec TEXTURE IMPORT NAME=TransporterTubeTexture FILE=Textures\CardTransParticle01.PCX GROUP=Skins

//
//
//
var float YawRate;
var float FadeRate;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-09-21 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    YawRate = 48000 + Rand(24000);
	SetTimer(0.8, FALSE);
}

auto state FadeIn
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-09-21 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local rotator NewRot;

        if(ScaleGlow < 0.50)
            ScaleGlow += DeltaTime * 1.5;
        else
            ScaleGlow = 0.50;

        NewRot = Rotation;
        NewRot.Yaw += DeltaTime * YawRate;
        SetRotation(NewRot);

        YawRate -= DeltaTime * 16000;

        AxisScale.X -= DeltaTime * 0.4;
        AxisScale.Y -= DeltaTime * 0.4;
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-09-21 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        GotoState('FadeOutAndDie');
    }
}

state FadeOutAndDie
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-09-21 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local rotator NewRot;

        if(ScaleGlow > 0.0)
            ScaleGlow -= DeltaTime * FadeRate;
        else
            Destroy();

        NewRot = Rotation;
        NewRot.Yaw += DeltaTime * YawRate;
        SetRotation(NewRot);

        YawRate -= DeltaTime * 16000;

        AxisScale.X -= DeltaTime * 0.4;
        AxisScale.Y -= DeltaTime * 0.4;
    }
}

//
// initial defaults
//
