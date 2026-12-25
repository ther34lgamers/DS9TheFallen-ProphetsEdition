/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipRed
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

class DS9_FedIsolinearChipRed expands DS9_FedIsolinearChip;

#exec MESH C3DIMPORT MESH=DS9_FedIsolinearChipRed C3DFILE=MODELS\FedIsolinearChipRed.c3d

#exec TEXTURE IMPORT NAME=DS9_FedIsolinearChipRed FILE=Textures\i_IsoChipRed.flc Mips=Off Mask=Off Flags=2

