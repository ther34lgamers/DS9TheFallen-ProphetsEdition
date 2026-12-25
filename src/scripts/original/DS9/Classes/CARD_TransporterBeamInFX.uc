/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         CARD_TransporterBeamInFX
*
*  Author        Simon Hallam
*
*  Date          00-07-07
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class CARD_TransporterBeamInFX expands DS9_JemTransporterBeamIn;

//
// import graphic resources we'll need
//
#exec OBJ LOAD FILE=textures\DS9_CardassianTransporterFX.utx PACKAGE=DS9.DS9_CardassianTransporterFX

//
// member variables
//
var float BeamScaleGlow;
var bool  bFadeoutBeam;
var CARD_TransporterTube TubeActor;

/*****************************************************************************
  FUNCTION:     SetBeamScaleGlow
  DESCRIPTION:
  REVISIONS:    00-09-20 Simon  -started-
*****************************************************************************/
function SetBeamScaleGlow()
{
    local CTVE_MultiMesh MM;

    MM = MultiMesh.GetFirst();
    while(MM != None)
    {
        MM.ScaleGlow = BeamScaleGlow;
        MM = MultiMesh.GetNext();
    }
}

/*****************************************************************************
  STATE:        DoStuff
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
auto state DoStuff
{
Begin:

    TransportingActor.GotoState('Frozen');

    PlaySound(InSound, SLOT_None, 1.0, TRUE, 1000);

    SetBeamScaleGlow();

    TubeActor = Spawn(class'CARD_TransporterTube', self,, TransportingActor.Location);
    TubeActor.FadeRate = 2.2;
    TubeActor.AxisScale.X = 0.6;
    TubeActor.AxisScale.Y = 0.6;

//    Spawn(class'CARD_TransporterTube', self,, TransportingActor.Location);
    Spawn(class'CARD_TransporterTube', self,, TransportingActor.Location);

    TransportingActor.bMultiTextureOn = TRUE;
    TransportingActor.bMultiTextureEnvMap = FALSE;
    TransportingActor.MultiTextureTwo = Texture'Shared.FedTransChar';
    TransportingActor.MultiTextureOneStyle = STY_Blended;
    TransportingActor.MultiTextureTwoStyle = STY_Translucent;
    TransportingActor.MultiTextureOneScaleGlow = 0.0;
    TransportingActor.MultiTextureTwoScaleGlow = 0.0;
    TransportingActor.bMultiTextureOneUnlit = FALSE;
    TransportingActor.bMultiTextureTwoUnlit = TRUE;
    TransportingActor.MultiTextureTwoFatness = 128;

    ScaleGlow = 1.0;
    BeamDisappearsDownVelocity = 0.2;
    FuzzScaleFactor = 0.0;
    BeamFadesFromCenterRadius = BeamMaxRadius;
    BeamFadesFromCenterScaleGlowRate = 3.0;

    bBeamAppearsDown = FALSE;
    bBeamDisappearsUpAndDown = FALSE;
    bBeamDisappearsDown = FALSE;
    bBeamAppearsUpAndDown = TRUE;
    bFadeInSparkly = FALSE;
    bCrossfadeSparkly = FALSE;
    bBeamDissipate = FALSE;
    bCreateParticles = FALSE;
    bBeamUseGlobalScaleGlow = FALSE;
    bBeamRotates = TRUE;
    bFadeInNormal = FALSE;
    bBeamFadesFromCenter = TRUE;

    Sleep(0.15);

    bFadeInNormal = TRUE;
    Sleep(0.50);

    TransportingActor.bMultiTextureOn = FALSE;

	if(!TransportingActor.IsA('CTVE_PlayerPawn'))
	{
		if(TransportingActor.PreferredExitFrozenState != '')
			TransportingActor.GotoState(TransportingActor.PreferredExitFrozenState);
		else
			TransportingActor.GotoState('Auto');
	}

    Sleep(1.0);

    Destroy();
}

//
// initial defaults
//
