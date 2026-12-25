/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardDeviceLevel3
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

/*********************************************************************************

								Alarm System Insructions

						Please see DS9_SecurityCardDevice for Instructions

*************************************************************************************/

class DS9_SecurityCardDeviceLevel3 expands DS9_SecurityCardDevice;

// this remains so as not to break old maps
#exec MESH C3DIMPORT MESH=DS9_SecurityCardDeviceLevel3 C3DFILE=MODELS\DS9_SecurityCardLevel3.c3d

#exec TEXTURE IMPORT NAME=DS9_SecurityCardDeviceLevel3_Off FILE=Textures\AB3_B.FLC
#exec TEXTURE IMPORT NAME=DS9_SecurityCardDeviceLevel3_On  FILE=Textures\AB3B.FLC

/*****************************************************************************
  FUNCTION:     MeshOn
*****************************************************************************/
function MeshOn()
{
	MultiSkins[0]=Texture'DS9_SecurityCardDeviceLevel3_On';
}

/*****************************************************************************
  FUNCTION:     MeshOff
*****************************************************************************/
function MeshOff()
{
	MultiSkins[0]=Texture'DS9_SecurityCardDeviceLevel3_Off';
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	MeshOff();
	SetFlickSpeed( Texture'DS9_SecurityCardDeviceLevel3_Off', 0.33 );	
	SetFlickSpeed( Texture'DS9_SecurityCardDeviceLevel3_On', 0.33 );
}

