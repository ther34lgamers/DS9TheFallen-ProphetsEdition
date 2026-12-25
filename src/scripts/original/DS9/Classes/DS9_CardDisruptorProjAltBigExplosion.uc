/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorProjAltBigExplosion
*
*  Author        Simon Hallam
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptorProjAltBigExplosion expands CTV_Quad;

//
// inport the graphic resources we need
//
#exec TEXTURE IMPORT NAME=CardDisruptorAltBigExplosion FILE=..\ds9\Textures\CarDisAlt3.flc

//
// variables
//
var FliTexture theFlick;
var CTVE_MultiMesh StationaryMM, CameraFacingMM;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-01-25 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
	theFlick = FliTexture(Texture);
	if(theFlick != None)
		theFlick.Mode = Play_Once;

    SetLocation(Location + vector(Rotation) * 16.0);

    StationaryMM = NewMultiMesh();
    CameraFacingMM = NewMultiMesh();
}

/*****************************************************************************
  STATE:        Explode
  DESCRIPTION:
  REVISIONS:    00-01-25 Simon  -started-
*****************************************************************************/
auto state Explode
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-01-25 Simon  -started-
    *****************************************************************************/
	function Tick( float deltaTime )
	{
        CameraFacingMM.Rotation = rotator(Level.Player.OldCameraLocation - Location);

    	theFlick = FliTexture(Texture);
	    if(theFlick != None && theFlick.Mode == Play_Stop)
		   	Destroy();
	}
}

//
// defaults
//
