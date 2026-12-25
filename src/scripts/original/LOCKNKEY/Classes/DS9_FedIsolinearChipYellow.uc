/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipYellow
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

class DS9_FedIsolinearChipYellow expands DS9_FedIsolinearChip;

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipYellow C3DFILE=MODELS\FedIsolinearChipYellow.c3d

#exec TEXTURE IMPORT NAME=DS9_FedIsolinearChipYellow FILE=Textures\i_IsoChipYellow.flc Mips=Off Mask=Off Flags=2

