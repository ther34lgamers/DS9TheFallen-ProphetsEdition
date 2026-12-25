/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardDeviceLevel2
*
*  Author        Michel de Messieres
*
*  Date          00-03-02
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

class DS9_SecurityCardDeviceLevel2 expands DS9_SecurityCardDevice;


// this remains so as not to break old maps
#exec MESH C3DIMPORT MESH=DS9_SecurityCardDeviceLevel2 C3DFILE=MODELS\DS9_SecurityCardLevel2.c3d

#exec TEXTURE IMPORT NAME=DS9_SecurityCardDeviceLevel2_Off FILE=Textures\AB2_B.FLC
#exec TEXTURE IMPORT NAME=DS9_SecurityCardDeviceLevel2_On  FILE=Textures\AB2B.FLC

/*****************************************************************************
  FUNCTION:     MeshOn
*****************************************************************************/
function MeshOn()
{
	MultiSkins[0]=Texture'DS9_SecurityCardDeviceLevel2_On';
}

/*****************************************************************************
  FUNCTION:     MeshOff
*****************************************************************************/
function MeshOff()
{
	MultiSkins[0]=Texture'DS9_SecurityCardDeviceLevel2_Off';
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	MeshOff();
	SetFlickSpeed( Texture'DS9_SecurityCardDeviceLevel2_Off', 0.33 );	
	SetFlickSpeed( Texture'DS9_SecurityCardDeviceLevel2_On', 0.33 );
}

