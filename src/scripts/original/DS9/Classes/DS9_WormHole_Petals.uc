/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHole_Petals
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHole_Petals expands Effects;

#exec MESH C3DIMPORT MESH=DS9_WormHole_Petals C3DFILE=MODELS\WH_Petals.c3d

var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHole_Petals");	
}

Auto state Hide
{
	
begin:
	bhidden = True;
}

state Openwh
{

begin:	
	PlayAnim('WH_Petals_Open',OpenRate,0.0);
	bhidden = false;
}

state Closewh
{

begin:
	PlayAnim('WH_Petals_Close',CloseRate,0.0);
}

state Spinwh
{

begin:
	LoopAnim('WH_Petals_Spin',SpinRate,0.01);
}

//
// defaults
//
