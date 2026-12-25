/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_Crate3
*
*  Author        Michel de Messieres
* 
*  Date          00-02-17
*  
*********************************************************************************/
class ARD_Crate3 expands DS9_Drum;

#exec MESH C3DIMPORT MESH=ARD_Crate3 C3DFILE=MODELS\ARD_Crate3.c3d

function PostBeginPlay()
{
	if( Contents == None )
		Contents = class'DS9.DS9_JemHadarHypoSpray';

	Super.PostBeginPlay();
}

