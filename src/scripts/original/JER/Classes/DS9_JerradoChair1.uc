/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoChair1
*
*  Author        Simon Hallam
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JerradoChair1 expands DS9_Decoration_Jerrado;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JerradoChair1 C3DFILE=MODELS\DS9_JerradoChair1.c3d

#exec TEXTURE IMPORT NAME=DS9_JerradoChair1Fragment FILE=Textures\DS9_JerradoChair1_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

//
// presets
//
