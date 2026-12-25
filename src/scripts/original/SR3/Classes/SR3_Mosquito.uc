/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_Mosquito
*
*  Author        Lee Cooper - Michel de Messieres
*
*  Date          99-10-19
*
*  Portability   Platform dependent (unreal)
*
*  Description :
*		
*		See SR3_MosquitoSwarm for list/explanation of editable parameters.
*
*********************************************************************************/

class SR3_Mosquito expands SR3_SwarmObject;

#exec MESH C3DIMPORT MESH=SR3_Mosquito C3DFILE=MODELS\SR3_Mosquito.c3d

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	Super.PostBeginPlay();

	AttachedSound[0].SoundPitch = 55;
	AttachedSound[1].SoundPitch = 55;

	LoopAnim( 'Fly', 1.0 );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
