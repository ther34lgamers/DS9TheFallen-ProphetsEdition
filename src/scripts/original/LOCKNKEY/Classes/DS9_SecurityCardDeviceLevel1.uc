/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardDeviceLevel1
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

class DS9_SecurityCardDeviceLevel1 expands DS9_SecurityCardDevice;

#exec MESH C3DIMPORT MESH=ARD_AlarmBox C3DFILE=MODELS\ARD_AlarmBox.c3d


// this remains so as not to break old maps
#exec MESH C3DIMPORT MESH=DS9_SecurityCardDeviceLevel1 C3DFILE=MODELS\DS9_SecurityCardLevel1.c3d

#exec TEXTURE IMPORT NAME=DS9_SecurityCardDeviceLevel1_Off FILE=Textures\AB_B.FLC
#exec TEXTURE IMPORT NAME=DS9_SecurityCardDeviceLevel1_On  FILE=Textures\ABB.FLC

/*****************************************************************************
  FUNCTION:     MeshOn
*****************************************************************************/
function MeshOn()
{
	MultiSkins[0]=Texture'DS9_SecurityCardDeviceLevel1_On';
}

/*****************************************************************************
  FUNCTION:     MeshOff
*****************************************************************************/
function MeshOff()
{
	MultiSkins[0]=Texture'DS9_SecurityCardDeviceLevel1_Off';
}


function PostBeginPlay()
{
	Super.PostBeginPlay();
	MeshOff();
	SetFlickSpeed( Texture'DS9_SecurityCardDeviceLevel1_Off', 0.33 );	
	SetFlickSpeed( Texture'DS9_SecurityCardDeviceLevel1_On', 0.33 );
}

