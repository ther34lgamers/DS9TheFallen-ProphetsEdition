/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardRodGreen
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class DS9_CardRodGreen expands DS9_CardRod;

#exec MESH C3DIMPORT MESH=DS9_CardRodGreen C3DFILE=MODELS\CardIsoRodGrn.c3d

#exec TEXTURE IMPORT NAME=DS9_CardRodGreen FILE=Textures\I_IsoRodGrn01.flc Mips=Off Mask=Off Flags=2

