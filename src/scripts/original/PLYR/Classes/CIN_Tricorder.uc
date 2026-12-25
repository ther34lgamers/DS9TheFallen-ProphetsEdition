/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CIN_Tricorder
*
*  Author        Michel de Messieres
*
*  Date          06-7-00
*********************************************************************************/

class CIN_Tricorder extends Decoration;

#exec MESH C3DIMPORT MESH=CIN_Tricorder C3DFILE=MODELS\FedTricorder.c3d

function Activate()
{
	AmbientSound = CTVE_Hud(Level.Player.myHud).GameTricorderSound();
	bHidden = false;
}

function Deactivate()
{
	AmbientSound = None;
	bHidden = true;
}

/*****************************************************************************
  FUNCTION:        defaultproperties
*****************************************************************************/
