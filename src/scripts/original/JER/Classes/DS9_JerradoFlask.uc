/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoFlask
*
*  Author        Simon Hallam
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_JerradoFlask expands DS9_Decoration_Jerrado;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=JerradoFlask C3DFILE=MODELS\DS9_JerradoFlask.c3d
#exec TEXTURE IMPORT NAME=DS9_JerradoFlask FILE=Textures\DS9_JerradoFlask_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

//
// presets
//
