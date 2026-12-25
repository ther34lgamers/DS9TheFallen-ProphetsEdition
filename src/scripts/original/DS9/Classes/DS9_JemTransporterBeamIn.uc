/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JemTransporterBeamIn
*
*  Author        Simon Hallam
*
*  Date          00-02-07
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JemTransporterBeamIn expands CTV_TransporterBeamIn;

//
// import the sound resources we'll need
//

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

//
// member variables
//
var  bool   bFadeInNormal;
var  bool   bBeamAppearsUpAndDown;
var  bool   bBeamDisappearsUpAndDown;
var  bool   bBeamFadesFromCenter;
var  bool   bBeamRotates;
var  float  BeamFadesFromCenterRadius;
var  float  BeamFadesFromCenterScaleGlowRate;

var  float  MinQuadStripSetupAngle, MaxQuadStripSetupAngle;
var  float  MaxQuadStripCountPerSpiral;
var  float  NumQuadStripsToFadeOut;
var  float  TotalQuadStripFadeOutTime;

var  float  BeamAppearsUpAndDownRate;
var  float  BeamFadeFromCenterRate;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-01-31 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local float QuadStripAngle, QuadStripDeltaAngle, NewQuadStripLifespan;
    local float QuadStripAngleToRadiusFactor;
    local vector NewQuadStripLocation;

    TransportingActor = owner;

    BeamMinInsideRadius = TransportingActor.CollisionRadius * 0.4;

//    Texture = Texture'Shared.FedTransBeam01';

    TeleportHeight = TransportingActor.CollisionHeight + 10.0;
    TeleportBaseZ = TransportingActor.Location.Z - 20.0;
    VerticalScaleFactor = (TeleportHeight * 2.0) / 80.0;        // 80.0 is the 'magic value' corresponding to the size of a CTV_Quad
    NumQuadStripsToFadeOut = 0.0;

    QuadStripAngleToRadiusFactor = TransportingActor.CollisionRadius / MaxQuadStripSetupAngle;
    QuadStripDeltaAngle = (MaxQuadStripSetupAngle - MinQuadStripSetupAngle) / MaxQuadStripCountPerSpiral;

    NewQuadStrip(Location + vect( 8.0, 0.0, 0.0));
    NewQuadStrip(Location + vect( 0.0, 8.0, 0.0));
    NewQuadStrip(Location + vect(-8.0, 0.0, 0.0));
    NewQuadStrip(Location + vect( 0.0,-8.0, 0.0));

    NewQuadStrip(Location + vect( 4.0, 4.0, 0.0));
    NewQuadStrip(Location + vect( 4.0,-4.0, 0.0));
    NewQuadStrip(Location + vect(-4.0,-4.0, 0.0));
    NewQuadStrip(Location + vect(-4.0, 4.0, 0.0));

    for(QuadStripAngle = MaxQuadStripSetupAngle; QuadStripAngle > MinQuadStripSetupAngle; QuadStripAngle -= QuadStripDeltaAngle)
    {
        NewQuadStripLocation = Location;
        NewQuadStripLocation.X += QuadStripAngle * QuadStripAngleToRadiusFactor * sin(QuadStripAngle);
        NewQuadStripLocation.Y += QuadStripAngle * QuadStripAngleToRadiusFactor * cos(QuadStripAngle);
        NewQuadStrip(NewQuadStripLocation);

        NewQuadStripLocation = Location;
        NewQuadStripLocation.X += QuadStripAngle * QuadStripAngleToRadiusFactor * sin(QuadStripAngle + 1.57079);
        NewQuadStripLocation.Y += QuadStripAngle * QuadStripAngleToRadiusFactor * cos(QuadStripAngle + 1.57079);
        NewQuadStrip(NewQuadStripLocation);

        NewQuadStripLocation = Location;
        NewQuadStripLocation.X += QuadStripAngle * QuadStripAngleToRadiusFactor * sin(QuadStripAngle + 3.14159);
        NewQuadStripLocation.Y += QuadStripAngle * QuadStripAngleToRadiusFactor * cos(QuadStripAngle + 3.14159);
        NewQuadStrip(NewQuadStripLocation);

        NewQuadStripLocation = Location;
        NewQuadStripLocation.X += QuadStripAngle * QuadStripAngleToRadiusFactor * sin(QuadStripAngle + 4.71238);
        NewQuadStripLocation.Y += QuadStripAngle * QuadStripAngleToRadiusFactor * cos(QuadStripAngle + 4.71238);
        NewQuadStrip(NewQuadStripLocation);
    }
}

/*****************************************************************************
  FUNCTION:     NewQuadStrip
  DESCRIPTION:
  REVISIONS:    00-05-04 Simon  -started-
*****************************************************************************/
function NewQuadStrip(vector NewQuadStripLocation)
{
    local CTVE_MultiMesh MM;

    MM = NewMultiMesh();
    MM.Location = NewQuadStripLocation;
    MM.Velocity = vect(0.0, 0.0, 0.0);
    MM.Acceleration = vect(0.0, 0.0, 0.0);
    MM.AxisScale.X = 0.1;
    MM.AxisScale.Y = 1.0;
    MM.AxisScale.Z = 0.0;
    MM.Rotation.Roll  = 0.0;
    MM.Rotation.Pitch = 0.0;
    MM.Rotation.Yaw   =  FRand() * 32000;
}

/*****************************************************************************
  FUNCTION:     BeamAppearsUpAndDown
  DESCRIPTION:
  REVISIONS:    00-02-08 Simon  -started-
*****************************************************************************/
function BeamAppearsUpAndDown()
{
    local CTVE_MultiMesh MM;
    local float ScaleZ;

    ScaleZ = FuzzScaleFactor * VerticalScaleFactor;

    MM = MultiMesh.GetFirst();
    while(MM != None)
    {
        MM.AxisScale.Z = ScaleZ;
        MM = MultiMesh.GetNext();
    }
}

/*****************************************************************************
  FUNCTION:     BeamFadesFromCenter
  DESCRIPTION:
  REVISIONS:    00-02-08 Simon  -started-
*****************************************************************************/
function BeamFadesFromCenter(float DeltaTime, float DeltaScaleGlowRadius, float DeltaScaleGlow)
{
    local int i;
    local CTVE_MultiMesh MM;

    NumQuadStripsToFadeOut += DeltaTime * (MaxQuadStripCountPerSpiral / TotalQuadStripFadeOutTime);

    if(NumQuadStripsToFadeOut >= 1.0)
    {
        MM = MultiMesh.GetFirst();
        if(MM != None)
        {
            i = 0;

            while(i < NumQuadStripsToFadeOut && MM != None)
            {
                if(MM.ScaleGlow > 0.0)
//                    MM.ScaleGlow -= DeltaTime * 4.0;
                    MM.ScaleGlow -= DeltaTime * BeamFadeFromCenterRate;

                i++;
                MM = MultiMesh.GetNext();
            }
        }
    }
}

/*****************************************************************************
  STATE:        DoStuff
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
auto state DoStuff
{
    /*****************************************************************************
      STATE:        Tick
      DESCRIPTION:
      REVISIONS:    00-02-01 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local int i;

        Super.Tick(DeltaTime);

        if(bBeamAppearsUpAndDown)
        {
            FuzzScaleFactor += DeltaTime * 2.0;

            if(FuzzScaleFactor >= 1.0)
                FuzzScaleFactor = 1.0;

            BeamAppearsUpAndDown();
        }

        if(bBeamDisappearsUpAndDown)
        {
            FuzzScaleFactor -= DeltaTime * BeamAppearsUpAndDownRate;

            if(FuzzScaleFactor <= 0.0)
                FuzzScaleFactor = 0.0;

            BeamAppearsUpAndDown();
        }

        if(bFadeInNormal)
        {
            TransportingActor.MultiTextureOneScaleGlow += DeltaTime * 1.8;

            if(TransportingActor.MultiTextureOneScaleGlow >= 1.0)
                TransportingActor.MultiTextureOneScaleGlow = 1.0;
        }

        if(bBeamFadesFromCenter)
        {
            BeamFadesFromCenterRadius -= BeamMaxRadius * DeltaTime * 1.0;
            BeamFadesFromCenter(DeltaTime, DeltaTime * BeamFadesFromCenterScaleGlowRate, 0.0);
        }
    }

Begin:

    TransportingActor.GotoState('Frozen');

    PlaySound(InSound, SLOT_None, 1.0, TRUE, 1000);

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
    bBeamFadesFromCenter = FALSE;
    bFadeInSparkly = FALSE;
    bCrossfadeSparkly = FALSE;
    bBeamDissipate = FALSE;
    bCreateParticles = FALSE;
    bBeamUseGlobalScaleGlow = FALSE;
    bBeamRotates = TRUE;
    bFadeInNormal = FALSE;

    bBeamFadesFromCenter = TRUE;

    Sleep(0.2);

    bFadeInNormal = TRUE;

    Sleep(0.60);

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
// defaults
//
