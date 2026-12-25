/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Hud_3D_FOV
*
*  Author        Michel de Messieres
*
*  Date          00-07-06
*
*********************************************************************************/
class DS9_Hud_3D_FOV expands DS9_Hud_Tool;

#exec MESH C3DIMPORT MESH=DS9_Hud_3D_FOV C3DFILE=MODELS\DS9_Hud_3D_FOV.c3d
#exec MESHMAP NEW MESHMAP=DS9_Hud_3D_FOV MESH=DS9_Hud_3D_FOV

#exec TEXTURE IMPORT NAME=DS9_Hud_3D_FOV_Flick_R FILE=Textures\H_Tri_FOV_R.flc GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_Hud_3D_FOV_Flick_Y FILE=Textures\H_Tri_FOV_Y.flc GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_Hud_3D_FOV_Flick_B FILE=Textures\H_Tri_FOV_B.flc GROUP=Skins Mips=Off Mask=Off Flags=2

function PostBeginPlay()
{
	FliTexture'DS9_Hud_3D_FOV_Flick_R'.Rate = 0.5;
	FliTexture'DS9_Hud_3D_FOV_Flick_Y'.Rate = 0.5;
	FliTexture'DS9_Hud_3D_FOV_Flick_B'.Rate = 0.5;
}

function UseRed()
{
	MultiSkins[0] = texture'DS9_Hud_3D_FOV_Flick_R';
}

function UseYellow()
{
	MultiSkins[0] = texture'DS9_Hud_3D_FOV_Flick_Y';
}

function UseBlue()
{
	MultiSkins[0] = texture'DS9_Hud_3D_FOV_Flick_B';
}


