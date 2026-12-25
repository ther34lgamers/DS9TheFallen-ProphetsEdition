/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Bubble
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   A bubble
*
*********************************************************************************/

class DS9_Bubble expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_Bubble1 FILE=Textures\WaterBubble01.flc Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_Bubble2 FILE=Textures\WaterBubble02.flc Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=DS9_Bubble3 FILE=Textures\WaterBubble03.flc Mips=Off Mask=Off Flags=2

function PostBeginPlay()
{
	FliTexture'DS9_Bubble1'.Rate = 0.4;
	FliTexture'DS9_Bubble2'.Rate = 0.4;
	FliTexture'DS9_Bubble3'.Rate = 0.4;
}

/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-09-29 Michel  -started-
*****************************************************************************/
