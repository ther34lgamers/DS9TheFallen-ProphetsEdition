/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipBlue
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/

class DS9_FedIsolinearChipBlue expands DS9_FedIsolinearChip;

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipBlue C3DFILE=MODELS\FedIsolinearChipBlue.c3d

#exec TEXTURE IMPORT NAME=DS9_FedIsolinearChipBlue FILE=Textures\i_IsoChipBlue.flc Mips=Off Mask=Off Flags=2

#exec TEXTURE IMPORT NAME=GreenLightTex FILE=Textures\LHOn.flc PACKAGE=LOCKNKEY

