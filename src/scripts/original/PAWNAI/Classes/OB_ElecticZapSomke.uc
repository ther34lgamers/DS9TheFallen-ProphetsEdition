/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_ElecticZapSomke	
*
*  Author        Paul Im
*
*  Date          00-3-12
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class OB_ElecticZapSomke extends CTV_SmokeGenerator;


var float FadeTimer1;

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
	FadeTimer1 += DeltaTime;

	if ( FadeTimer1 > 1.0 ) Destroy();	
}	

//bFadeGlow=ture
