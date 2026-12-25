/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Sprite
*
*  Author        Lee Cooper
*
*  Date          99-08-09
*
*  Portability   Platform dependent (unreal)
*
*  Description   Camera facing textured sprite.
*
*********************************************************************************/

class CTVE_Sprite expands Effects
	native
	abstract;

var float Deceleration;
var float InitialScale;

defaultproperties
{
      DrawType=1
      Style=3
      bUnlit=True
}
