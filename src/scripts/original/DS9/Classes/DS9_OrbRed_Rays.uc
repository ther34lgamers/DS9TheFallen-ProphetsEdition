/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_OrbRed_Rays
*
*  Author        Michel de Messieres
* 
*  Date          00-01-25
*********************************************************************************/
class DS9_OrbRed_Rays expands Effects;

// #exec OBJ LOAD FILE=..\textures\DS9_OrbFX.utx

#exec MESH C3DIMPORT MESH=DS9_OrbRed_Rays C3DFILE=MODELS\RedOrbRays01.c3d
#exec MESHMAP NEW MESHMAP=DS9_OrbRed_Rays MESH=DS9_OrbRed_Rays
#exec MESHMAP SETTEXTURE MESHMAP=DS9_OrbRed_Rays NUM=0 TEXTURE=DS9.DS9_OrbRed.RedOrb.BrighterRays

