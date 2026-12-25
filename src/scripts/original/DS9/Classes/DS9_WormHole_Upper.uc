/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHole_Upper
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHole_Upper expands Effects;

//#exec OBJ LOAD FILE=..\textures\DS9_WormholeFX.utx
#exec MESH C3DIMPORT MESH=DS9_WormHole_Upper C3DFILE=MODELS\WH_Upper.c3d


var float OpenRate,SpinRate,CloseRate;

function PostBeginPlay()
{
	//broadcastmessage("DS9_WormHole_Upper");	

//	bMultiTextureEnvMap		= False;
//	bMultiTextureOn			= True;
//	bMultiTextureOneUnlit	= true;	
//	bMultiTextureTwoUnlit	= true;	
//	MultiTextureOneScaleGlow = 1.0;
//	MultiTextureOneStyle	= STY_Translucent;
//	MultiTextureTwo			= Texture'WH_Vortex_Upper';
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
	PlayAnim('WH_Upper_Open',OpenRate,0.0);
	bhidden = false;
}

state Closewh
{

begin:
	PlayAnim('WH_Upper_Close',CloseRate,0.0);
}

state Spinwh
{

begin:
	LoopAnim('WH_Upper_Spin',SpinRate,0.0);
}

//
// defaults
//
