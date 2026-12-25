/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GRiGibbedHip
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_GRiGibbedHip expands DS9_GriGibbedPart;

#exec MESH C3DIMPORT	MESH=DS9_GRiGibbedHip		C3DFILE=MODELS\Gri_Hip.c3d

function PostBeginPlay()
{    
	Multiskins[0] = Texture'GRI_PART1';
	Multiskins[1] = Texture'GRI_PART2';
}


