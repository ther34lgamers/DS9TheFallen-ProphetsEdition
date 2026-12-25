/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoBarrel1
*
*  Author        Michel de Messieres
*
*  Date          99-09-22
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/

class DS9_JerradoBarrel1 expands DS9_Drum;

#exec MESH C3DIMPORT MESH=DS9_JerradoBarrel1 C3DFILE=MODELS\DS9_JerradoBarrel1.c3d

#exec TEXTURE IMPORT NAME=DS9_JerradoBarrel1Fragment FILE=Textures\DS9_JerradoBarrel1_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
