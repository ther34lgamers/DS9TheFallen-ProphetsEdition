/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardRodWhite
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class DS9_CardRodWhite expands DS9_CardRod;

#exec MESH C3DIMPORT MESH=DS9_CardRodWhite C3DFILE=MODELS\CardIsoRodWht.c3d

#exec TEXTURE IMPORT NAME=DS9_CardRodWhite FILE=Textures\I_IsoRodWht03.flc Mips=Off Mask=Off Flags=2

