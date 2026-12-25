/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PlasmaThrowerAmmo
*
*  Author        Michel de Messieres
* 
*  Date          00-01-25
*
*  Portability   Platform dependent (unreal)
*
*  Description   
* 
*********************************************************************************/
class DS9_PlasmaThrowerAmmo expands Ammo;

#exec MESH C3DIMPORT MESH=DS9_PlasmaThrowerAmmo C3DFILE=..\ds9\MODELS\DS9_PlasmaThrowerAmmo.c3d
#exec MESHMAP NEW MESHMAP=DS9_PlasmaThrowerAmmo MESH=DS9_PlasmaThrower
#exec MESHMAP SETTEXTURE MESHMAP=DS9_PlasmaThrowerAmmo NUM=1 TEXTURE=Gri_PlasmaB

