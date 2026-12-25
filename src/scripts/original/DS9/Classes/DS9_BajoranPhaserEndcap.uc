/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BajoranPhaserEndcap
*
*  Author        Simon Hallam
*
*  Date          99-08-18
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_BajoranPhaserEndcap expands CTV_Quad;

//
//
//
#exec TEXTURE IMPORT NAME=BajoranPhaserEndcapTexture FILE=..\ds9\Textures\BajoranPhaserCap.pcx GROUP=Skins

//
//
//
#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleBeam FILE=..\ds9\sounds\DS9_FederationPhaserRifle_Beam.wav

//
// variables
//
var CTVE_MultiMesh StationaryMM, CameraFacingMM;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-01-25 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
//    StationaryMM = NewMultiMesh();
//    CameraFacingMM = NewMultiMesh();
//	Mesh = Mesh'Engine.CTVE_Quad';
//    Texture = Texture'BajoranPhaserEndcapTexture';
}

auto state SomeState
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-01-25 Simon  -started-
    *****************************************************************************/
    function Tick(float deltaTime)
    {
        local DS9_BeamWeaponFX BeamOwner;

        BeamOwner = DS9_BeamWeaponFX(Owner);

        if(BeamOwner != NONE)
        {
            if(BeamOwner.HitActor != NONE)
                SetRotation(rotator(BeamOwner.HitNormal));
            else
                SetRotation(BeamOwner.Rotation);
        }

//        StationaryMM.Location = Location;
//        StationaryMM.Rotation = Rotation;
//
//        CameraFacingMM.Location = Location;
//        CameraFacingMM.Rotation = rotator(Level.Player.OldCameraLocation - Location);
    }
}

//
//
//
