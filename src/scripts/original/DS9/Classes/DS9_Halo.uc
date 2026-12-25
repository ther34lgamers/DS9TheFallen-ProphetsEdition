/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Halo
*
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class DS9_Halo extends CTVE_Quad;

#exec TEXTURE IMPORT NAME=DS9_Halo FILE=Textures\FPMexpglow.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

/******************
Editable Variables
*******************/

var float  DeltaScale;		// how fast it grows or shrinks - Default 3 ( 3x in 3 seconds )
var bool   bGrowAndShrink;	// does glow shrink or just keep expanding - Default True

/******************
Internal Variables
*******************/

var float	TotalLife;		// uses to time finish

/*****************************************************************************
  FUNCTION:        PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	TotalLife = LifeSpan; // save it
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float DeltaTime )
{
	if( bGrowAndShrink )
	{
		if( LifeSpan > TotalLife / 2 )
			DrawScale += DeltaScale * DeltaTime;
		else
			DrawScale -= DeltaScale * DeltaTime;
	}
	else
		DrawScale += DeltaScale * DeltaTime;

	ScaleGlow = LifeSpan / TotalLife;
}

/*****************************************************************************
  FUNCTION:        defaultproperties
*****************************************************************************/
