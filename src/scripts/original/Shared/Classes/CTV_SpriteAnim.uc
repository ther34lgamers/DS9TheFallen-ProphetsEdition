/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_SpriteAnim
*
*  Author        Lee Cooper
*
*  Date          99-08-10
*
*  Portability   Platform dependent (unreal)
*
*  Description   Sprite object that displays an animating texture.
*
*********************************************************************************/

class CTV_SpriteAnim expands CTVE_Sprite
	abstract;

var(CTV_SpriteAnim) float	Rate;
var(CTV_SpriteAnim) int		NumFrames;
var(CTV_SpriteAnim) bool	bLoop;

var Texture TextureArray[32];
var int TextureIndex;


function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Display first frame and set timer
	TextureIndex=0;
	Texture = TextureArray[0];

	SetTimer( Rate, false);
}


function Timer()
{
	// Increment counter and display new frame
	TextureIndex++;

	if (TextureIndex >= NumFrames)
	{
		if ( !bLoop )
		{
			Destroy();
		}

		TextureIndex=0;
	}

	Texture = TextureArray[TextureIndex];

	SetTimer( Rate, false);
}


