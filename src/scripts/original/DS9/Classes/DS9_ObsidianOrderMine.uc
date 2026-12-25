/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_ObsidianOrderMine
*
*  Author        Simon
*
*  Date          00-07-11
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_ObsidianOrderMine expands DS9_CardassianMine;

#exec MESH C3DIMPORT MESH=ObsidianOrderMineMesh C3DFILE=MODELS\DS9_ObsidianOrderMine.c3d
#exec TEXTURE IMPORT NAME=ObsidianMineFlic FILE=Textures\ObsidianMineA01.flc

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-08-09 Simon  -started-
*****************************************************************************/
function PreBeginPlay()
{
    SetTimer(CheckForPlayerFrequencyInSeconds, FALSE);
    MultiSkins[0] = Texture'ObsidianMineFlic';
	SetFlickSpeed(Texture'ObsidianMineFlic', 0.25);
}

/*****************************************************************************
  FUNCTION      SetFlickSpeed
  DESCRIPTION:
  REVISIONS:    00-10-01 Simon  -started-
*****************************************************************************/
function SetFlickSpeed(Texture theTex, float newRate)
{
	local FliTexture theFlick;

	theFlick = FliTexture( theTex );
	if( theFlick == None )
		return;

	theFlick.Rate = newRate;
}

