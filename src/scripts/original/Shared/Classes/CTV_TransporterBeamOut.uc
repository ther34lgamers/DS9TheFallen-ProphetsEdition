/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_TransporterBeamOut
*
*  Author        Simon Hallam - Michel
*
*  Date          06-07-00
*********************************************************************************/

class CTV_TransporterBeamOut expands CTV_Quad;

//
// import graphic resources we'll need
//
#exec OBJ LOAD FILE=textures\CTV_TransporterFX.utx PACKAGE=Shared.CTV_TransporterFX

//
// import the sound resources we'll need
//
#exec AUDIO IMPORT NAME=TransportInSound FILE=..\shared\sounds\trns_beam_in.wav
#exec AUDIO IMPORT NAME=TransportOutSound FILE=..\shared\sounds\trns_beam_out.wav

//
// variables
//
var  sound   InSound;
var  sound   OutSound;

var  actor   TransportingActor;
var  actor   ParticleActor;
var  vector  CylinderBaseLocation;
var  vector  ParticleLocationList[16];
var  float   ParticleTimeList[16];
var  float   VerticalScaleFactor;
var  float   FuzzScaleFactor;
var  float   TeleportHeight;
var  float   TeleportBaseZ;
var  float   BeamDisappearsDownVelocity;
var  float   BeamMaxRadius;
var  float   ParticalVerticalPositionFactor;
var  vector  ParticleHotspot;
var  float   GridSize;
var  float   BeamMinInsideRadius;
var  int     QuadCount;

var  bool    bCameraFacing;
var  bool    bBeamAppearsDown;
var  bool    bBeamDisappearsDown;
var  bool    bBeamUseGlobalScaleGlow;
var  bool    bFadeInSparkly;
var  bool    bCrossfadeSparkly;
var  bool    bBeamDissipate;
var  bool    bCreateParticles;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-01-31 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local float X, Y, ElementRadiusSquared, TransportingActorCollisionRadiusSquared;
    local float BeamMinInsideRadiusSquared;
    local CTVE_MultiMesh MM;
    local vector TempVector;
    local rotator TempRotation;

    TransportingActor = owner;

	if( Owner != None )
		Owner.DisableShutdownForSomeTime( 8.0 );

    ParticleActor = Spawn(class'CTV_ParticleViolet', self,, location);

    Texture = Texture'Shared.FedTransBeam01';

    TeleportHeight = TransportingActor.CollisionHeight + 10.0;
    TeleportBaseZ = TransportingActor.Location.Z + 10.0;
    VerticalScaleFactor = (TeleportHeight * 2.0) / 80.0;        // 80.0 is the 'magic value' corresponding to the size of a CTV_Quad

    ParticleHotspot = TransportingActor.Location;
    ParticleHotspot.Z += TeleportHeight * 0.22;

    BeamMaxRadius = TransportingActor.CollisionRadius + 5.0;
    TransportingActorCollisionRadiusSquared = BeamMaxRadius * BeamMaxRadius;
    BeamMinInsideRadiusSquared = BeamMinInsideRadius * BeamMinInsideRadius;

    QuadCount = 0;
    for(X = -BeamMaxRadius; X < BeamMaxRadius; X += GridSize)
        for(Y = -BeamMaxRadius; Y < BeamMaxRadius; Y += GridSize)
        {
            ElementRadiusSquared = (X * X) + (Y * Y);
            if(ElementRadiusSquared < TransportingActorCollisionRadiusSquared &&
               ElementRadiusSquared > BeamMinInsideRadiusSquared)
            {
                MM = NewMultiMesh();

                MM.Location.X = Location.X + X + (FRand() - 0.5) * 4.0;
                MM.Location.Y = Location.Y + Y + (FRand() - 0.5) * 4.0;
                MM.Location.Z = Location.Z;
                MM.Rotation.Roll = 0.0;
                MM.Rotation.Pitch = 0.0;
                MM.Rotation.Yaw = 0.0;
                MM.Velocity = vect(0.0, 0.0, 0.0);
                MM.Acceleration = vect(0.0, 0.0, 0.0);
                MM.AxisScale.X = 0.1;
                MM.AxisScale.Y = 1.0;
                MM.AxisScale.Z = 1.0;

                QuadCount++;
            }
        }

    if(QuadCount >= 128)
        log("ERROR: CTV_TransporterBeam.uc, object radius too large to beam in, accessed array outside boundary!!!");
}

/*****************************************************************************
  FUNCTION:     ResetParticles
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
function ResetParticles()
{
    local int i;

    CylinderBaseLocation = TransportingActor.Location;
    CylinderBaseLocation.Z += TeleportHeight;

    for(i = 0; i < 16; i++)
        ParticleTimeList[i] = -99.99;
}

/*****************************************************************************
  FUNCTION:     CreateParticles
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
function CreateParticles(float DeltaTime, float DeltaParticalVerticalPositionFactor)
{
    local CTVE_MultiMesh MM;
    local int i, j;
    local float RndCompare, CylinderBaseOffset;

    ParticalVerticalPositionFactor -= DeltaParticalVerticalPositionFactor;
    if(ParticalVerticalPositionFactor < 0.0)
        ParticalVerticalPositionFactor = 0.0;

    CylinderBaseLocation.Z = TeleportBaseZ - TeleportHeight + (TeleportHeight * 2.0) * ParticalVerticalPositionFactor;

    for(i = 0; i < 16; i++)
    {
        if(ParticleTimeList[i] < Level.TimeSeconds)
        {
            if(Rand(10) >= 9)
            {
                ParticleLocationList[i].X = CylinderBaseLocation.X + ((FRand() - 0.5) * TransportingActor.CollisionRadius);
                ParticleLocationList[i].Y = CylinderBaseLocation.Y + ((FRand() - 0.5) * TransportingActor.CollisionRadius);
                ParticleLocationList[i].Z = CylinderBaseLocation.Z;
                ParticleTimeList[i] = Level.TimeSeconds + ((FRand() * 0.3) + 0.1);
            }
        }
        else
        {
            CylinderBaseOffset = 0.0;
            for(j = 0; j < 2; j++)
            {
                MM = ParticleActor.NewMultiMesh();
                MM.Location = ParticleLocationList[i];
                MM.Location.Z = CylinderBaseLocation.Z + CylinderBaseOffset;
                MM.Velocity = vect(0.0, 0.0, 0.0);
                MM.Acceleration = vect(0.0, 0.0, 0.0);

                RndCompare = 100.0 - (VSize(ParticleHotspot - MM.Location) * 5.0);

                if(MM.Location.Z > ParticleHotspot.Z)
                {
                    if(RndCompare < 10.0)
                        RndCompare = 10.0;
                }
                else
                {
                    if(RndCompare < 4.0)
                        RndCompare = 4.0;
                }

                if(Rand(100) <= RndCompare)
                    MM.Lifespan = 2.0;
                else
                    MM.Lifespan = 0.5;

                CylinderBaseOffset += ParticalVerticalPositionFactor * 0.5;
            }
        }
    }
}

/*****************************************************************************
  FUNCTION:     QuadsFaceCamera
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
function QuadsFaceCamera()
{
    local CTVE_MultiMesh MM;
    local rotator NewRotation;

    NewRotation = rotator(Level.Player.OldCameraLocation - Location);

    MM = MultiMesh.GetFirst();
    while(MM != None)
    {
        MM.Rotation.Yaw = NewRotation.Yaw;
        MM = MultiMesh.GetNext();
    }
}

/*****************************************************************************
  FUNCTION:     BeamUseGlobalScaleGlow
  DESCRIPTION:
  REVISIONS:    00-02-08 Simon  -started-
*****************************************************************************/
function BeamUseGlobalScaleGlow()
{
    local CTVE_MultiMesh MM;

    MM = MultiMesh.GetFirst();
    while(MM != None)
    {
        MM.ScaleGlow = ScaleGlow;
        MM = MultiMesh.GetNext();
    }
}

/*****************************************************************************
  FUNCTION:     BeamAppearsDown
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
function BeamAppearsDown()
{
    local CTVE_MultiMesh MM;
//    local rotator NewRotation;
    local float LocationZ, ScaleZ, OneMinusScaleZ;

//    NewRotation = rotator(Level.Player.OldCameraLocation - Location);

    ScaleZ = FuzzScaleFactor * VerticalScaleFactor;
    LocationZ = TeleportBaseZ + TeleportHeight * (1.0 - FuzzScaleFactor);

    MM = MultiMesh.GetFirst();
    while(MM != None)
    {
        MM.Location.Z = LocationZ;
        MM.AxisScale.Z = ScaleZ;
        MM = MultiMesh.GetNext();
    }
}

/*****************************************************************************
  FUNCTION:     BeamDisappersDown
  DESCRIPTION:
  REVISIONS:    00-02-01 Simon  -started-
*****************************************************************************/
function BeamDisappearsDown()
{
    local CTVE_MultiMesh MM;
    local float LocationZ, ScaleZ, OneMinusScaleZ;

    ScaleZ = FuzzScaleFactor * VerticalScaleFactor;
    LocationZ = TeleportBaseZ - TeleportHeight * (1.0 - FuzzScaleFactor);

    MM = MultiMesh.GetFirst();
    while(MM != None)
    {
        MM.Location.Z = LocationZ;
        MM.AxisScale.Z = ScaleZ;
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
    if(bCameraFacing)
        QuadsFaceCamera();

    if(bBeamUseGlobalScaleGlow)
        BeamUseGlobalScaleGlow();

    if(bBeamAppearsDown)
    {
        FuzzScaleFactor += DeltaTime * 1.2;

        if(FuzzScaleFactor >= 1.0)
            FuzzScaleFactor = 1.0;

        BeamAppearsDown();
    }

    if(bBeamDisappearsDown)
    {
        FuzzScaleFactor -= DeltaTime * BeamDisappearsDownVelocity;
        BeamDisappearsDownVelocity += DeltaTime * 1.2;

        if(FuzzScaleFactor <= 0.0)
            FuzzScaleFactor = 0.0;

        BeamDisappearsDown();
    }

    if(bBeamDissipate)
    {
        ScaleGlow -= DeltaTime * 0.75;

        if(ScaleGlow < 0.0)
            ScaleGlow = 0.0;
    }

    if(bCrossfadeSparkly)
    {
        TransportingActor.MultiTextureOneScaleGlow -= DeltaTime * 0.4;
        TransportingActor.MultiTextureTwoScaleGlow -= DeltaTime * 0.4;

        if(TransportingActor.MultiTextureOneScaleGlow <= 0.7)
        {
			TransportingActor.bProjectsShadows = False;
		}

        if(TransportingActor.MultiTextureOneScaleGlow <= 0.0)
        {
            TransportingActor.MultiTextureOneScaleGlow = 0.0;
            TransportingActor.MultiTextureTwoScaleGlow = 0.0;
        }
    }

    if(bCreateParticles)
    {
        CreateParticles(DeltaTime, DeltaTime * 1.1);
    }

    if(bFadeInSparkly)
    {
        TransportingActor.MultiTextureTwoScaleGlow += DeltaTime * 1.5;

        if(TransportingActor.MultiTextureTwoScaleGlow >= 1.0)
            TransportingActor.MultiTextureTwoScaleGlow = 1.0;
    }

	DoWeapon();
}

function DoWeapon()
{
	local weapon w;
	local inventory inv;

	if( TransportingActor != Level.Player )
		return;

	w = Level.Player.Weapon;

	if( w != None )
	{
		w.bMultiTextureOn = true;
		w.MultiTextureTwoScaleGlow = TransportingActor.MultiTextureTwoScaleGlow;
		w.MultiTextureOneScaleGlow = TransportingActor.MultiTextureOneScaleGlow;
		w.MultiTextureTwo = TransportingActor.MultiTextureTwo;
		w.MultiTextureTwoStyle = TransportingActor.MultiTextureTwoStyle;
		w.MultiTextureOneStyle = TransportingActor.MultiTextureOneStyle;
	}

	// also beam out items
	inv = Level.Player.Inventory;

	while( inv != None )
	{			
		if( inv.DoBeamVisualFX() )
		{
			log( "Beaming Out " $ inv );

			inv.bMultiTextureOn = true;
			inv.MultiTextureTwoScaleGlow = TransportingActor.MultiTextureTwoScaleGlow;
			inv.MultiTextureOneScaleGlow = TransportingActor.MultiTextureOneScaleGlow;
			inv.MultiTextureTwo = TransportingActor.MultiTextureTwo;
			inv.MultiTextureTwoStyle = TransportingActor.MultiTextureTwoStyle;
			inv.MultiTextureOneStyle = TransportingActor.MultiTextureOneStyle;
		}

		inv = inv.Inventory;
	}

}

/*****************************************************************************
  STATE:        DoStuff
*****************************************************************************/
auto state DoStuff
{
Begin:

// - michel - need player to freeze
//	if ( !TransportingActor.IsA('CTVE_PlayerPawn') )
	    TransportingActor.GotoState('Frozen');

    ResetParticles();
    PlaySound(InSound, SLOT_None, 1.0, TRUE, 1000);

    TransportingActor.bMultiTextureOn = TRUE;
    TransportingActor.bMultiTextureEnvMap = FALSE;
    TransportingActor.MultiTextureTwo = Texture'Shared.FedTransChar';
    TransportingActor.MultiTextureOneStyle = STY_Blended;
    TransportingActor.MultiTextureTwoStyle = STY_Translucent;
    TransportingActor.MultiTextureOneScaleGlow = 1.0;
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
    bCreateParticles = TRUE;
    bBeamUseGlobalScaleGlow = TRUE;

    Sleep(0.2);

    bFadeInSparkly = TRUE;

    Sleep(0.5);

    bBeamDissipate = TRUE;
    bBeamUseGlobalScaleGlow = TRUE;

    Sleep(0.13);

    bBeamAppearsDown = FALSE;
    bBeamDisappearsDown = TRUE;

    Sleep(0.10);

    bCreateParticles = FALSE;

    Sleep(0.27);

    bFadeInSparkly = FALSE;

    Sleep(1.0);

    bBeamDisappearsDown = FALSE;
    bCrossfadeSparkly = TRUE;

	if( ! TransportingActor.IsA('Inventory') )
	   Sleep(3.0);

    bCrossfadeSparkly = FALSE;
    TransportingActor.bMultiTextureOn = FALSE;

	if ( !TransportingActor.IsA('CTVE_PlayerPawn') )
	{
		if(TransportingActor.PreferredExitFrozenState != '')
			TransportingActor.GotoState(TransportingActor.PreferredExitFrozenState);
		else
			TransportingActor.GotoState('Auto');
	}

    ParticleActor.Destroy();

	if( owner != Level.Player ) // we can't destroy the player
		owner.Destroy(); // the owner is now safe
	else
		Level.Player.bHidden = true; // don't wanna see you again till I'm ready - michel

    Destroy();
}



