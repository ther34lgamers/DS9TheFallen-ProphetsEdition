/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionLightFlash
*
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Timed flash of light which can grown and shrink or grow and fade.
*********************************************************************************/

class CTV_ExplosionLightFlash extends effects;

/******************
Editable Variables
*******************/
var float  Life;				// how long it survives - Default 1.0
var bool   GrowAndShrink;		// does glow shrink or just keep expanding - Default True
var float  MaxRadius;			// the maximum radius the light will reach
var float  MaxBrightness;		// the maximum brightness the light will reach
var float  BurnLevel;			// how sharply we go through fades - high burn means more of lifespan in bright range
/******************
Internal Variables
*******************/
var float  EffectTime;			// uses to time finish

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
function Tick( float DeltaTime )
{
	local float Factor;				// what percent of max are we at

	EffectTime += DeltaTime;

	Factor = EffectTime/Life; // this will be 0 - 1

	if( Factor < 0.5 )
		Factor *= 2.0;
	else 
	{
		Factor -= 0.5;
		Factor *= 2.0;
	}

	LightBrightness = MaxBrightness * Factor * BurnLevel;

	LightRadius = MaxRadius * Factor * BurnLevel;

	if( LightBrightness > MaxBrightness )
		LightBrightness = MaxBrightness;

	if( LightRadius > MaxRadius )
		LightRadius = MaxRadius;

	if( !GrowAndShrink )
		LightRadius = MaxRadius * EffectTime/Life * BurnLevel;
		
	if( EffectTime > Life )
		Destroy();
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
