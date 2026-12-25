/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Bajoran_Fanatic_Ring
*
*  Author        Michel de Messieres
*********************************************************************************/
class DS9_Bajoran_Fanatic_Ring expands CTVE_Quad;

// #exec OBJ LOAD FILE=..\textures\ds9_fedphsemine.utx

/*****************************************************************************
  FUNCTION:        PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	Skin = Texture;
	MultiSkins[0] = Texture;
	SetRotation( Rotator( Vect( 0,0,1 ) ) );
}

/*****************************************************************************
  STATE:        Expanding
*****************************************************************************/
function Tick(float DeltaTime)
{
	DrawScale += 500.0 * DeltaTime;
	ScaleGlow = LifeSpan * 2;
}

/*****************************************************************************
  STATE:        defaultproperties
*****************************************************************************/
