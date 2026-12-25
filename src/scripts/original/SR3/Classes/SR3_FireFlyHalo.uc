/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_FireFlyHalo
*
*  Author        Lee Cooper - Michel de Messieres
*
*  Date          99-09-16
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*		
*		See SR3_FireFlySwarm for list/explanation of editable parameters.
*
*********************************************************************************/
class SR3_FireFlyHalo expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=SR3_FireFlyHaloText FILE=Textures\SR3_FireFlyHalo.PCX GROUP=Skins

var float NominalDrawScale;
var float NominalScaleGlow;

var CTVE_MultiMesh MM;	// which MM we are attached to

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	local float val, val2;

	if ( LifeSpan > Default.LifeSpan - 0.3 )
		val = ( Default.LifeSpan - LifeSpan ) / 0.3;
	else if ( LifeSpan < 0.7 )
		val = LifeSpan / 0.7;
	else
		val = 1.0;

	DrawScale = NominalDrawScale * val;
	ScaleGlow = NominalScaleGlow * val;
	LightBrightness = 255.0 * val;

	SetLocation( MM.Location );
}

/*****************************************************************************
  FUNCTION:     SetSource
*****************************************************************************/
function SetSource( CTVE_MultiMesh newMM )
{
	if( newMM == None )
	{
		Destroy();
		return;
	}

	MM = newMM;
	MM.bUse = true;
	MM.ScaleGlow = 0.65;
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	if( Owner != None ) // if owner is None our generator is gone and MM does not exist
	{
		MM.ScaleGlow = 0.45;
		MM.bUse = false;
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
