/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         BAJ_StorageCard
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class BAJ_StorageCard expands BAJ_Card;

#exec MESH C3DIMPORT MESH=BAJ_StorageCard C3DFILE=MODELS\BAJ_StorageCard.c3d

#exec TEXTURE IMPORT NAME=BAJ_StorageCard FILE=Textures\I_BjSecCrd03.flc Mips=Off Mask=Off Flags=2

