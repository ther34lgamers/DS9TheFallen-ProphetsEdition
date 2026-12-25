/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         BAJ_EngineeringCard
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class BAJ_EngineeringCard expands BAJ_Card;

#exec MESH C3DIMPORT MESH=BAJ_EngineeringCard C3DFILE=MODELS\BAJ_EngineeringCard.c3d

#exec TEXTURE IMPORT NAME=BAJ_EngineeringCard FILE=Textures\I_BjSecCrd01.flc Mips=Off Mask=Off Flags=2

