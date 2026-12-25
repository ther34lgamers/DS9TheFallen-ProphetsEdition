/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FallingEmber
*
*  Author        Michel de Messieres
*
*  Date          99-11-06
*
*  Portability   Platform dependent (unreal)
*  
*  Description   A bubble 
*  
*********************************************************************************/

class DS9_FallingEmber expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_FallingEmber FILE=Textures\Ember01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var DS9_FallingEmberTrail trail;

var float deltaPulseRate;
var bool bGrowBrighter;

/*****************************************************************************
  FUNCTION:     PostBeginPlay   
  DESCRIPTION:  
*****************************************************************************/
function PostBeginPlay()
{
	trail =	Spawn( class'DS9_FallingEmberTrail',,, Location + Vect( 0,0,70 ), );
	trail.SetPhysics( PHYS_Falling );
	AddLight();
}

/*****************************************************************************
  FUNCTION:		SetLight
  DESCRIPTION:	Do it like this so we can pass info on to the canister
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
function AddLight()
{
	LightBrightness=255;
	LightHue=20;
	LightSaturation=30;
	LightPeriod=0;
	LightRadius=3.1;
	LightEffect=LE_CloudCast;
	LightType=LT_Steady;
}

/*****************************************************************************
  FUNCTION:     Destroyed   
  DESCRIPTION:  
*****************************************************************************/
function Destroyed()
{
	if( trail != None )
		trail.LifeSpan=1.5;
}

/*****************************************************************************
  FUNCTION:     Tick   
  DESCRIPTION:  
*****************************************************************************/
function Tick( float deltaTime )
{
	Velocity.Z += 500 * deltaTime;
	trail.Velocity.Z += 500 * deltaTime;

return;
	if( bGrowBrighter )
	{
		ScaleGlow += deltaTime * deltaPulseRate;
		if( ScaleGlow > 1 )
			bGrowBrighter = false;
	}
	else
	{
		ScaleGlow -= deltaTime * deltaPulseRate;
		if( ScaleGlow < 0 )
			bGrowBrighter = True;
	}
}

/*****************************************************************************
  EVENT:         Landed   
  DESCRIPTION:  
*****************************************************************************/
event Landed( Vector HitNormal )
{
	Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties   
  DESCRIPTION:  Drop occasional ash
*****************************************************************************/
