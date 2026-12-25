/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoPlant2
*
*  Author        Simon Hallam
*
*  Date          99-10-05
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JerradoPlant2 expands DS9_Decoration_Jerrado;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JerradoPlant2 C3DFILE=MODELS\DS9_JerradoPlant2.c3d
#exec TEXTURE IMPORT NAME=DS9_JerradoPlant2 FILE=Textures\DS9_JerradoPlant2_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

//
// presets
//
