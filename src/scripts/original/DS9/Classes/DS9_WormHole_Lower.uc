/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHole_Lower
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHole_Lower expands Effects;

//#exec OBJ LOAD FILE=..\textures\DS9_WormholeFX.utx
#exec MESH C3DIMPORT MESH=DS9_WormHole_Lower C3DFILE=MODELS\WH_Lower.c3d

var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHole_Lower");	

//	bMultiTextureEnvMap		= False;
//	bMultiTextureOn			= True;
//	bMultiTextureOneUnlit	= true;	
//	bMultiTextureTwoUnlit	= true;	
//	MultiTextureOneScaleGlow = 1.0;
//	MultiTextureOneStyle	= STY_Translucent;
//	MultiTextureTwo			= Texture'WH_Vortex_Lower';
//	MultiTextureTwoFatness	= 132;
//	MultiTextureTwoScaleGlow = 1.0;	
//	MultiTextureTwoStyle	= STY_Translucent;
}

Auto state Hide
{
	
begin:
	bhidden = True;
}

state Openwh
{

begin:	
	PlayAnim('WH_Lower_Open',OpenRate,0.0);
	bhidden = false;
}

state Closewh
{

begin:
	PlayAnim('WH_Lower_Close',CloseRate,0.0);
}

state Spinwh
{

begin:
	LoopAnim('WH_Lower_Spin',SpinRate,0.0);
}

//
// defaults
//
