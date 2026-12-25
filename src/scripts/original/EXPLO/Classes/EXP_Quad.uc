/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Quad
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Quad expands CTVE_Quad;

function PostBeginPlay()
{
	if( EXP_Explosion( Owner ) == None )
		return;

	DrawScale		= EXP_Explosion( Owner ).DrawScale;
	MultiSkins[0]	= EXP_Explosion( Owner ).MultiSkins[0];
	ColorFilter		= EXP_Explosion( Owner ).Base_Color;
}

