/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil_Outer
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil_Outer expands Effects;

#exec MESH C3DIMPORT MESH=DS9_WormHoleEvil_Outer C3DFILE=MODELS\WH_Outer.c3d

//#exec OBJ LOAD FILE=..\textures\DS9_WormholeFX.utx


var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHoleEvil_Outer");	
	MultiSkins[0] = Texture'WH_Cloud';
}

Auto state Hide
{
	
begin:
	bhidden = True;
}

state Openwh
{

begin:	
	PlayAnim('WH_Outer_Core_Open',OpenRate,0.0);
	bhidden = false;
}

state Closewh
{

begin:
	PlayAnim('WH_Outer_Core_Close',CloseRate,0.0);
}

state Spinwh
{

begin:
	LoopAnim('WH_Outer_Core_Spin',SpinRate,0.0);
}

//
// defaults
//
