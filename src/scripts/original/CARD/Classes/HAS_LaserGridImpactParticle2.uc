/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_LaserGridImpactParticle2
*
*  Author        Paul Im
*
*  Date          00-3-12
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
/*********************************************************************************
 

*********************************************************************************/
class HAS_LaserGridImpactParticle2 extends CTVE_Sprite;

#exec TEXTURE IMPORT NAME=HAS_LaserGridImpactParticle2 FILE=Textures\DS9_SmokePuff.pcx

var float FadeTimer1;

function PostBeginPlay()
{
	colorFilter.y =0.5;
	colorFilter.z =0.5;
	SetPhysics(PHYS_Smoke);
}

