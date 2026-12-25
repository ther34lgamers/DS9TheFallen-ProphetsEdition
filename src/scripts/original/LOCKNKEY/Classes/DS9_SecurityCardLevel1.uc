/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardLevel1
*
*  Author        Michel de Messieres
*
*  Date          00-03-02
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

/*********************************************************************************

								Alarm System Insructions

						Please see DS9_SecurityCardDevice for Instructions

*************************************************************************************/

class DS9_SecurityCardLevel1 expands DS9_SecurityCard;

#exec MESH C3DIMPORT MESH=DS9_SecurityCardLevel1 C3DFILE=MODELS\DS9_SecurityCardLevel1.c3d

#exec TEXTURE IMPORT NAME=DS9_SecurityCardLevel1 FILE=Textures\I_ArdSecCard1.flc Mips=Off Mask=Off Flags=2

