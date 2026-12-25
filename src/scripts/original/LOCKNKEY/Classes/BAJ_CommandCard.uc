/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         BAJ_CommandCard
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class BAJ_CommandCard expands BAJ_Card;

#exec MESH C3DIMPORT MESH=BAJ_CommandCard C3DFILE=MODELS\BAJ_CommandCard.c3d

#exec TEXTURE IMPORT NAME=BAJ_CommandCard FILE=Textures\I_BjSecCrd02.flc Mips=Off Mask=Off Flags=2

