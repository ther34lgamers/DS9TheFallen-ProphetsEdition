/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleImpactGlow
*
*  Author        Simon Hallam
*
*  Date          99-12-09
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleImpactGlow expands CTV_ImpactHalo;

//
// get the graphic resources we'll need
//
//#exec TEXTURE IMPORT NAME=M4RiflePrimImpactRing FILE=..\ds9\Textures\JemM4RPrimImpactRing.PCX GROUP=Skins

#exec OBJ LOAD FILE=textures\DS9_M4Impact.utx PACKAGE=DS9.M4Impact


//
// initial defaults
//
