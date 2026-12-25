/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_DeleteMe
*
*  Author        Gary Priest
*
*  Date          99-15-09
*
*  Portability   Platform dependent (unreal)
*
*  Description   Delete me class - Add subclasses below this of removed classes
*
*********************************************************************************/

class CTVE_DeleteMe expands CTVE_Sprite
	abstract;

#exec TEXTURE IMPORT NAME=DeleteMeIcon FILE=Textures\DeleteMe.pcx

defaultproperties
{
      Style=1
      Texture=Texture'Engine.DeleteMeIcon'
}
