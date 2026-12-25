/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Hud_Tricorder_FOV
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
class DS9_Hud_Tricorder_FOV expands Effects;

#exec MESH C3DIMPORT MESH=DS9_Hud_Tricorder_FOV C3DFILE=MODELS\H_Tri_3DRedDot01.c3d
#exec MESHMAP NEW MESHMAP=DS9_Hud_Tricorder_FOV MESH=DS9_Hud_Tricorder_FOV

#exec TEXTURE IMPORT NAME=DS9_Hud_Tricorder_FOV_Flick FILE=Textures\H_Tri_FOV01.flc GROUP=Skins Mips=Off Mask=Off Flags=2

#exec MESHMAP SETTEXTURE MESHMAP=DS9_Hud_Tricorder_FOV NUM=1 TEXTURE=DS9_Hud_Tricorder_FOV_Flick


