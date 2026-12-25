/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Rain
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   it's raining, it's pouring . . .
*
*********************************************************************************/

class DS9_Rain expands DS9_Weather;

var DS9_RainImpacts impacts;
var bool bImpacts;

/*****************************************************************************
  FUNCTION:     PostBeginPlay    
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();

//	if( bImpacts )
//		impacts = Spawn( class'DS9_RainImpacts', self,, Level.Player.Location + Vect( 0,0,200 ) ,  );

	ScaleGlow = 0.0;	// make it go away away
}

/*****************************************************************************
  FUNCTION:     Destroyed     
*****************************************************************************/
function Destroyed()
{
	if( impacts != None )
		impacts.Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
