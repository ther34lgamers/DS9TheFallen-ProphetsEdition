/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoChair2
*
*  Author        Simon Hallam
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JerradoChair2 expands DS9_Decoration_Jerrado;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JerradoChair2 C3DFILE=MODELS\DS9_JerradoChair2.c3d

#exec TEXTURE IMPORT NAME=DS9_JerradoChair2Fragment FILE=Textures\DS9_JerradoChair2_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

//
// presets
//
