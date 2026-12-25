/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_LaserTurretExplosionWave
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class ARD_LaserTurretExplosionWave expands CTVE_Sprite;

#exec MESH C3DIMPORT	MESH=ARD_LaserTurretExplosionWave		C3DFILE=MODELS\Explosion_Wave.c3d
#exec OBJ LOAD FILE=textures\ExplosionWave.utx PACKAGE=ARD.ExplosionWave


var float DrawScaleRate;
var float DrawScaleRateAcc;

function PostBeginPlay()
{
	 
	

	bMultiTextureEnvMap		= False;
	bMultiTextureOn			= True;
	bMultiTextureOneUnlit	= true;	
	bMultiTextureTwoUnlit	= true;		
	MultiTextureOneStyle	= STY_Translucent;
	MultiTextureTwo			= Texture'ExplosionWave';
	MultiTextureTwoFatness	= 132;
	MultiTextureTwoStyle	= STY_Translucent;
	MultiTextureOneScaleGlow = ScaleGlow;
	MultiTextureTwoScaleGlow = ScaleGlow;
}

function Tick(float DeltaTime)
{
	DrawScale += DrawScaleRate * DeltaTime;
	
	DrawScaleRate += DrawScaleRateAcc * DeltaTime;
	ScaleGlow -= DeltaTime/2/lifespan;
	MultiTextureOneScaleGlow = ScaleGlow;
	MultiTextureTwoScaleGlow = ScaleGlow;
}

