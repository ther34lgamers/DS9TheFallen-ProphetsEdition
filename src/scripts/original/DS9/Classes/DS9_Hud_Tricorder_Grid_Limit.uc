/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Hud_Tricorder_Grid_Limit
*
*  Author        Michel de Messieres
*
*  Date          00-07-08
*
*********************************************************************************/
class DS9_Hud_Tricorder_Grid_Limit expands Effects;

#exec MESH C3DIMPORT MESH=DS9_Hud_Tricorder_Grid_Limit C3DFILE=MODELS\H_Tri_Grid01.c3d

#exec TEXTURE IMPORT NAME=DS9_Hud_Tricorder_Grid_Limit FILE=Textures\H_Tri_OutRing01.pcx 

function PostBeginPlay()
{
	MultiSkins[0] = Texture'DS9_Hud_Tricorder_Grid_Limit';
}


