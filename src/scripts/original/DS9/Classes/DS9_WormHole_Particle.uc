/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHole_Particle
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHole_Particle expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_ImpactParticleBits FILE=Textures\DS9_JemHadarM4RifleProj_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var vector startLoc,startPath,endLoc; 
var float TimePassed;

function Tick(float DeltaTime)
{	
	local vector newLocation;

	TimePassed +=DeltaTime;
	if(TimePassed > 1.0)
	{
		Destroy();

	}else
	{
		newLocation = startLoc * (1-TimePassed) * (1-TimePassed)   +   
						startPath * 2 * TimePassed * (1-TimePassed) +  
						endLoc * TimePassed * TimePassed;
		SetLocation(newLocation);
		ScaleGlow += DeltaTime;				
	}
}

