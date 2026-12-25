/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_GriGibbedSparks
*
*  Author        Paul js Im
*
*********************************************************************************/
class DS9_GriGibbedSparks expands CTVE_Sprite;

function PostBeginPlay()
{    
	Multiskins[0] = Texture'GRI_PART1';
	Multiskins[1] = Texture'GRI_PART2';
}

