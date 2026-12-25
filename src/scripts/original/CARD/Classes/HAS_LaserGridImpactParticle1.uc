/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         HAS_LaserGridImpactParticle1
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
class HAS_LaserGridImpactParticle1 extends CTVE_Sprite;
//
// get the graphic resources we need
//


// #exec OBJ LOAD FILE=..\textures\ds9genFX.utx

var float ScaleFade;
var float GlowFade;

function PostBeginPlay()
{
	colorFilter.y =0.5;
	colorFilter.z =0.5;
}

/*****************************************************************************
  FUNCTION:     Tick   
*****************************************************************************/
event Tick( float DeltaTime )
{


	DrawScale -= DeltaTime * ScaleFade;
	ScaleGlow -= DeltaTime * GlowFade;	

	if ( DrawScale < 0.0 ) Destroy();
	if ( ScaleGlow < 0.3 ) 
		LightOff();
	
	
}	


/*****************************************************************************
  FUNCTION:     LightOff   
*****************************************************************************/
function LightOff()
{
     LightType=LT_None;
	 LightEffect=LE_None;
}

