/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GRiGibbedPartFootR
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_GRiGibbedPartFootR expands DS9_GriGibbedPart;

#exec MESH C3DIMPORT	MESH=DS9_GRiGibbedPartFootR		C3DFILE=MODELS\Gri_FootR.c3d

function PostBeginPlay()
{    
	Multiskins[0] = Texture'GRI_PART1';
	Multiskins[1] = Texture'GRI_PART2';
}

