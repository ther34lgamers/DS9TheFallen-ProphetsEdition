/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Hud_Tricorder_Marker
*
*  Author        Michel de Messieres
*
*  Date          99-08-18
*
*  Portability   Platform dependent (unreal)
*
*  Description	Spawned and managed by hud, not for anything else
*
*********************************************************************************/
class DS9_Hud_Tricorder_Marker expands DS9_Hud_Tool;

#exec MESH C3DIMPORT MESH=DS9_Hud_Tricorder_Marker C3DFILE=MODELS\H_Tri_ObjectivePoint.c3d
#exec TEXTURE IMPORT NAME=DS9_Hud_Tricorder_Marker FILE=Textures\H_Tri_3DObjectiveDot01.flc
#exec MESHMAP NEW MESHMAP=DS9_Hud_Tricorder_Marker MESH=DS9_Hud_Tricorder_Marker
#exec MESHMAP SETTEXTURE MESHMAP=DS9_Hud_Tricorder_Marker NUM=0 TEXTURE=DS9_Hud_Tricorder_Marker


function PostBeginPlay()
{
	FliTexture'DS9_Hud_Tricorder_Marker'.Rate = 0.5;
}


