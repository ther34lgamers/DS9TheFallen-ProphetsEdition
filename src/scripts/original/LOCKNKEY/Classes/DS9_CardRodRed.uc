/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardRodRed
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class DS9_CardRodRed expands DS9_CardRod;

#exec MESH C3DIMPORT MESH=DS9_CardRodRed C3DFILE=MODELS\CardIsoRodRed.c3d

#exec TEXTURE IMPORT NAME=DS9_CardRodRed FILE=Textures\I_IsoRodRd02.flc Mips=Off Mask=Off Flags=2

