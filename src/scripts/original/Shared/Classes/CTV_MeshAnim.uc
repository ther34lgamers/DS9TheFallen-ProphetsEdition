/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_MeshAnim
*
*  Author        Lee Cooper
*
*  Date          99-08-10
*
*  Portability   Platform dependent (unreal)
*
*  Description   Mesh object that displays an animating texture.
*
*********************************************************************************/

class CTV_MeshAnim expands Effects
	abstract;

var(CTV_MeshAnim) float	Rate;
var(CTV_MeshAnim) int	NumFrames;
var(CTV_MeshAnim) bool	bLoop;

var Texture TextureArray[32];
var int i;


function PreBeginPlay()
{
	Super.PreBeginPlay();

	// Display first frame and set timer
	i=0;
	Texture = TextureArray[i];

	SetTimer( Rate, false);
}


function Timer()
{
//	log( self$ " index " $i );

	// Increment counter and display new frame
	i++;

	if (i >= NumFrames)
	{
		i=0;
	}

	Texture = TextureArray[i];

	// If we're not looping then don't set the timer again.
	if ( i == NumFrames-1 && !bLoop ) return;

	SetTimer( Rate, false);
}


