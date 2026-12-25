/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_BajoranMine
*
*  Author        Simon
*
*  Date          00-07-11
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_BajoranMine expands DS9_CardassianMine;

#exec MESH C3DIMPORT MESH=BajoranMineMesh C3DFILE=MODELS\DS9_BajoranMine.c3d
#exec TEXTURE IMPORT NAME=BajoranMineFlic FILE=Textures\BM_Top01.flc

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-08-09 Simon  -started-
*****************************************************************************/
function PreBeginPlay()
{
    SetTimer(CheckForPlayerFrequencyInSeconds, FALSE);
    MultiSkins[0] = Texture'BajoranMineFlic';
}

