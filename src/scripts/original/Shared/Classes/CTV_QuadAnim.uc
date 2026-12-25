/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_QuadAnim
*
*  Author        Lee Cooper
*
*  Date          99-08-09
*
*  Portability   Platform dependent (unreal)
*
*  Description   Quad object that displays an animating texture.
*
*********************************************************************************/

class CTV_QuadAnim expands CTV_Quad
	abstract;

var(CTV_QuadAnim) float Rate;
var(CTV_QuadAnim) int	NumFrames;
var(CTV_QuadAnim) bool  bLoop;

var Texture TextureArray[32];
var int i;


function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Display first frame and set timer
	i=0;
	Texture = TextureArray[0];

	SetTimer( Rate, false);
}


function Timer()
{
	// Increment counter and display new frame
	i++;

	if (i >= NumFrames)
	{
		if ( !bLoop )
		{
			GotoState('Die');
			Return;
		}

		i=0;
	}

	Texture = TextureArray[i];

	SetTimer( Rate, false);
}


