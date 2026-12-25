/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         FliTexture
*
*  Author        Lee Cooper
*
*  Date          99-10-06
*
*  Portability   Platform dependent (unreal)
*
*  Description	 Animated texture based on a .fli (.flc) file.
*********************************************************************************/


class FliTexture extends Texture
	native
	noexport;


// Play mode types
enum EPlayMode
{
	PLAY_Stop  ,
	PLAY_Once  ,
	PLAY_Loop  ,
};


var(FliTexture) float		Length;
var(FliTexture) float		FrameTime;
var(FliTexture) int			FrameNum;
var(FliTexture) float		Rate;
var(FliTexture) EPlayMode	Mode;
var(FliTexture) int		bFinishAtEnd;	// Determines the behaviour after carrying 
										// out a PLAY_Once. If set then it finishes
										// at the last frame, otherwise at the start
										// frame.

var				int		bDoInitialise;

var(FliTexture) C3DFLIC		Flic;

defaultproperties
{
      FrameNum=1
      Rate=1.000000
      Mode=2
      bFinishAtEnd=1
}
