/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         BAJ_TransporterBeamInFX
*
*  Author        Simon Hallam
*
*  Date          00-07-06
*
*  Portability   Platform dependent (unreal)
*
*  SPECIAL NOTE: Total time for this beam in effect is 0.88 seconds
*********************************************************************************/
class BAJ_TransporterBeamInFX expands CTV_TransporterBeamIn;

//
// import graphic resources we'll need
//
#exec OBJ LOAD FILE=textures\DS9_BajoranTransporterFX.utx PACKAGE=DS9.DS9_BajoranTransporterFX

#exec AUDIO IMPORT NAME=BajTransportInSound FILE=sounds\bajoran_beamin.wav


//
// member variables
//
var float BeamScaleGlow;
var bool  bFadeoutBeam;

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
  STATE:        Tick
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);

    if(bFadeoutBeam)
    {
        BeamScaleGlow -= DeltaTime * 0.5;
        SetBeamScaleGlow();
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

    ParticleActor.Destroy();

    BeamScaleGlow = 0.2;
    SetBeamScaleGlow();

    ResetParticles();
    PlaySound(InSound, SLOT_None, 1.0, TRUE, 1000);

    TransportingActor.bMultiTextureOn = TRUE;
    TransportingActor.bMultiTextureEnvMap = FALSE;
    TransportingActor.MultiTextureTwo = CrossfadeTexture;
    TransportingActor.MultiTextureOneStyle = STY_Blended;
    TransportingActor.MultiTextureTwoStyle = STY_Translucent;
    TransportingActor.MultiTextureOneScaleGlow = 0.0;
    TransportingActor.MultiTextureTwoScaleGlow = 0.0;
    TransportingActor.bMultiTextureOneUnlit = FALSE;
    TransportingActor.bMultiTextureTwoUnlit = TRUE;
    TransportingActor.MultiTextureTwoFatness = 128;

    ScaleGlow = 1.0;
    BeamDisappearsDownVelocity = 0.2;
    ParticalVerticalPositionFactor = 1.0;
    FuzzScaleFactor = 0.0;

    bCameraFacing = TRUE;
    bBeamAppearsDown = TRUE;
    bBeamDisappearsDown = FALSE;
    bFadeInSparkly = FALSE;
    bCrossfadeSparkly = FALSE;
    bBeamDissipate = FALSE;
    bBeamUseGlobalScaleGlow = FALSE;
    bFadeoutBeam = FALSE;
    bFadeInSparkly = TRUE;

    Sleep(0.17);

    bBeamDissipate = TRUE;

    Sleep(0.065);
    bFadeInSparkly = FALSE;
    Sleep(0.065);

    Sleep(0.1);

    bBeamAppearsDown = FALSE;
    bBeamDisappearsDown = TRUE;
    bFadeoutBeam = TRUE;

    Sleep(0.2);
    bCrossfadeSparkly = TRUE;

	if(!TransportingActor.IsA('Inventory'))
	   Sleep(0.28);

    TransportingActor.bMultiTextureOn = FALSE;

	if( TransportingActor.IsInState( 'CheatFlying' ) == False && TransportingActor.MoveCommander == None && TransportingActor.AnimCommander == None )
	{
		if(TransportingActor.PreferredExitFrozenState != '')
			TransportingActor.GotoState(TransportingActor.PreferredExitFrozenState);
		else
			TransportingActor.GotoState('Auto');
	}

    Destroy();
}

//
// initial defaults
//
