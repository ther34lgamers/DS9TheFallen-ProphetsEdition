/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_WaterRing
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class CTVE_WaterRing expands CTVE_Quad;

// #exec OBJ LOAD FILE=textures\ds9genliquid.utx
#exec TEXTURE IMPORT NAME=CTVE_WaterRing FILE=Textures\CTVE_WaterRing.pcx Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=CTVE_WaterRingDir FILE=Textures\CTVE_WaterRing_Directional.pcx Mips=Off Mask=Off Flags=2

function PostBeginPlay()
{
	MultiSkins[0]=Texture'CTVE_WaterRing';
}

function UseDirectional()
{
	MultiSkins[0]=Texture'CTVE_WaterRingDir';	
	Skin=Texture'CTVE_WaterRingDir';	
	Texture=Texture'CTVE_WaterRingDir';	
}

defaultproperties
{
      Physics=34
      Texture=Texture'Engine.CTVE_WaterRing'
      Skin=Texture'Engine.CTVE_WaterRing'
      bUnlit=True
}
