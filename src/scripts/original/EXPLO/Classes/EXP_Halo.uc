/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Halo
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Halo expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=EXP_Halo FILE=Textures\EXP_Halo.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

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
	local EXP_Explosion explo;

	explo = EXP_Explosion( Owner );

	if( explo == None )
	{
		Destroy();
		return;
	}

	LifeSpan	= explo.Halo_Life;
	DeltaScale	= explo.Halo_GrowthRate / 80.0;
	bGrowAndShrink = explo.Halo_bGrowAndShrink;
	DrawScale	= explo.Halo_Size / 80.0;

	ColorFilter = explo.Halo_Color;

	if( explo.Halo_Sprite != None )
		Texture = explo.Halo_Sprite;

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
	AmbientGlow = ScaleGlow * 255;
}

/*****************************************************************************
  FUNCTION:        defaultproperties
*****************************************************************************/
