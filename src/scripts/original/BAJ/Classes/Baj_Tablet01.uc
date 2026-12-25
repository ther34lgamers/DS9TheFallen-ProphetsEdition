/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_Tablet01
*
*  Author        Paul Im
					Michel - made pickup
*********************************************************************************/
class Baj_Tablet01 expands PickUp;

#exec MESH C3DIMPORT MESH=Baj_Tablet01 C3DFILE=MODELS\Baj_Tablet01.c3d

#exec TEXTURE IMPORT NAME=I_Baj_Tablet FILE=TEXTURES\I_Obelisc.flc GROUP="Icons" MIPS=OFF

function bool HandlePickupQuery( inventory Item )
{
	// we intentionally cut out all the blocking here for multiple copies
	// player CAN HAVE two tablets 
	if ( Inventory == None )
		return false;

	return Inventory.HandlePickupQuery(Item);
}

