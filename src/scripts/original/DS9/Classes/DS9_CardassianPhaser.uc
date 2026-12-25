/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianPhaser
*
*  Author        Simon Hallam
*
*  Date          00-03-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardassianPhaser expands DS9_BajoranPhaser;

//
// import graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=DS9_CardassianPhaserMesh C3DFILE=MODELS\DS9_CardassianPhaser.c3d
#exec TEXTURE IMPORT NAME=CardassianPhaserHudTexture	FILE=Textures\W_CardPhaser.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF


//
// defaults
//
