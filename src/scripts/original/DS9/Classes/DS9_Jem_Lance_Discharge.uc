/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance_Discharge
*
*  Author        Michel de Messieres
*
*  Date          00-02-18
*
*********************************************************************************/

class DS9_Jem_Lance_Discharge extends CTVE_Quad;

#exec TEXTURE IMPORT NAME=DS9_Jem_Lance_Discharge FILE=Textures\JLmuzzleflash.PCX GROUP=Skins

var float DeltaScale;

/*****************************************************************************
	FUNCTION     Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	DrawScale += DeltaScale * DeltaTime;
	ScaleGlow -= DeltaTime * 0.25;
}

/*****************************************************************************
	FUNCTION     defaultproperties
*****************************************************************************/
