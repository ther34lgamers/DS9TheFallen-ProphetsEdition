/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardLockLevel2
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

class DS9_SecurityCardLockLevel2 expands DS9_SecurityCardDevice;

#exec TEXTURE IMPORT NAME=DS9_SecurityCardLock_Activated FILE=Textures\LB_BodyOff01.pcx
#exec TEXTURE IMPORT NAME=DS9_SecurityCardLockLevel2_Waiting  FILE=Textures\LBL2.FLC

//#exec MESH C3DIMPORT MESH=ARD_LockBox  C3DFILE=MODELS\ARD_LockBox.c3d

/*****************************************************************************
  FUNCTION:     MeshOn
*****************************************************************************/
function MeshOn()
{
	MultiSkins[0]=Texture'DS9_SecurityCardLock_Activated';
}

/*****************************************************************************
  FUNCTION:     MeshOff
*****************************************************************************/
function MeshOff()
{
	MultiSkins[0]=Texture'DS9_SecurityCardLockLevel2_Waiting';
}

function PostBeginPlay()
{
	Super.PostBeginPlay();
	SetFlickSpeed( Texture'DS9_SecurityCardLockLevel2_Waiting', 0.33 );	
	SetFlickSpeed( Texture'DS9_SecurityCardLock_Activated', 0.33 );
	MeshOff();
}

