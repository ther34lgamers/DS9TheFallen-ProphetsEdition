/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_ElectricSegment
*
*  Author        Paul Im
*
*  
*********************************************************************************/
class OB_ElectricSegment expands Effects;

// should be read in from the ds9 package
// #exec MESH C3DIMPORT MESH=DS9_Spark C3DFILE=MODELS\JLarcSimple01.c3d

#exec TEXTURE IMPORT NAME=OB_ElectricSegment_texture FILE=Textures\OBArc01.pcx
function PostBeginPlay()
{
		MultiSkins[0] = Texture'OB_ElectricSegment_texture';
}


