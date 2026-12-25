/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Orb
*
*  Author        Michel de Messieres
* 
*  Date          00-01-25
*********************************************************************************/
class DS9_Orb expands PickUp;

var() bool bTriggerLight;
var() float LightRampSpeed;
var bool bTriggered;
var byte initialBrightness;
var float bright;
var bool bNoPickUp;

function bool CanPlayerHaveMe()
{
	if( bNoPickUp )
		return false;
	return true;
}

function Trigger( actor Other, pawn EventInstigator )
{
	bTriggered = true;
}

function PostBeginPlay()
{
	initialBrightness = LightBrightness;

	if( bTriggerLight )
		LightBrightness = 0;
}

function Tick( float deltaTime )
{
	if( bTriggerLight && bTriggered )
	{
		bright += LightRampSpeed * deltaTime;
		if( bright > initialBrightness )
			bright = initialBrightness;
		LightBrightness = bright;
	}
}

