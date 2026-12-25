/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil_Petals
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil_Petals expands Effects;

#exec MESH C3DIMPORT MESH=DS9_WormHoleEvil_Petals C3DFILE=MODELS\WH_Petals.c3d

#exec TEXTURE IMPORT NAME=DS9_WormHoleEvil_PetalsT FILE=Textures\WH_Red_Petal.pcx

var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHoleEvil_Petals");	
	MultiSkins[0] = Texture'DS9_WormHoleEvil_PetalsT';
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
	LoopAnim('WH_Petals_Spin',SpinRate,0.0);
}

//
// defaults
//
