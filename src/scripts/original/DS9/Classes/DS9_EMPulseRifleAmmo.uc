/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleAmmo
*
*  Author        Simon Hallam
*
*  Date          00-03-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   Ammo class for the DS9_EMPulseRifle
*********************************************************************************/
class DS9_EMPulseRifleAmmo expands Ammo;

//
// get the graphic resources we need
//
#exec MESH C3DIMPORT MESH=DS9_EMPulseRifleAmmoMesh C3DFILE=..\ds9\MODELS\DS9_CardassianDisruptorAmmo.c3d

//
// default values
//
