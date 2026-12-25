/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_CoronaTail2
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class OB_CoronaTail2 expands CTV_Quad;


//#exec OBJ LOAD FILE=..\textures\DS9_ObanakFx.utx

auto State Fading
{
	function Tick(float DeltaTime)
	{		
		ScaleGlow -= deltaTime;		
		DrawScale += deltaTime/2;	
	}
}

