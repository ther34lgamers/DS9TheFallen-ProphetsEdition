/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleAmmo
*
*  Author        Simon Hallam
*
*  Date          99-11-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleAmmo expands Ammo;

//
// get the graphic resources we need
//
#exec MESH C3DIMPORT MESH=DS9_PolaronPowerMesh C3DFILE=..\ds9\MODELS\DS9_JemHadarPowerAmpule.c3d

#exec MESHMAP NEW MESHMAP=DS9_PolaronPowerMesh MESH=DS9_PolaronPowerMesh
#exec OBJ LOAD FILE=textures\JHM4Rifle.utx PACKAGE=DS9
#exec MESHMAP SETTEXTURE MESHMAP=DS9_PolaronPowerMesh NUM=1 TEXTURE=JHM4Rifle

//
// default values
//
