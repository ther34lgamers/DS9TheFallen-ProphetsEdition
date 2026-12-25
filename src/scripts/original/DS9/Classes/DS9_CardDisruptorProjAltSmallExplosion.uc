/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorProjAltSmallExplosion
*
*  Author        Simon Hallam
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptorProjAltSmallExplosion expands CTV_Quad;

//
// import the graphic resources we need
//
#exec TEXTURE IMPORT NAME=CardDisruptorAltSmallExplosion FILE=..\ds9\Textures\CarDisAlt1.flc

//
// variables
//
var FliTexture theFlick;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-01-25 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local Rotator NewRot;

	theFlick = FliTexture(Texture);
	if(theFlick != None)
		theFlick.Mode = Play_Once;

    NewRot = Rotation;
    NewRot.Roll += Rand(65536);
    SetRotation(NewRot);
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
		if(theFlick != None && theFlick.Mode == Play_Stop)
			Destroy();
	}
}


//
// defaults
//
