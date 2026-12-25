/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_AmmoCrate
*
*  Author        Michel de Messieres
* 
*  Date          00-02-17
*  
*********************************************************************************/
class ARD_AmmoCrate expands DS9_Drum;

#exec MESH C3DIMPORT MESH=ARD_AmmoCrate C3DFILE=MODELS\ARD_AmmoCrate.c3d

function PostBeginPlay()
{
	if( Contents == None )
	{
		if( FRand() < 0.5 )
			Contents = class'DS9.DS9_Jem_Lance_Ammo';
		else
			Contents = class'DS9.DS9_M4RifleAmmo';
	}

	Super.PostBeginPlay();
}

