/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoPlate
*
*  Author        Simon Hallam
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JerradoPlate expands DS9_Decoration_Jerrado;


#exec TEXTURE IMPORT NAME=DS9_JerradoPlate FILE=Textures\DS9_JerradoPlate_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JerradoPlate C3DFILE=MODELS\DS9_JerradoPlate.c3d

//
// presets
//
