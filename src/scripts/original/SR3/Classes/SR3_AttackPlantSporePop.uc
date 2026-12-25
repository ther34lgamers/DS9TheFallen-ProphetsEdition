/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_AttackPlantSporePop
*
*  Author        Michel de Messieres
*
*  Date          99-11-20
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class SR3_AttackPlantSporePop expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=SR3_AttackPlantSporeTail FILE=Textures\Sr3APGas01.pcx GROUP="SR3_AttackPlantGas" FLAGS=2 MIPS=OFF

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{	
	MM.Texture = Texture'SR3_AttackPlantSporeTail';
}

/*****************************************************************************
  STATE:        defaultproperties
  DESCRIPTION:
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
