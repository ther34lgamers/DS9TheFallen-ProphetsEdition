/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GRiGibbedPartHandL
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_GRiGibbedPartHandL expands DS9_GriGibbedPart;

#exec MESH C3DIMPORT	MESH=DS9_GRiGibbedPartHandL		C3DFILE=MODELS\Gri_HandL.c3d

function PostBeginPlay()
{    
	Multiskins[0] = Texture'GRI_PART1';
	Multiskins[1] = Texture'GRI_PART2';
}

