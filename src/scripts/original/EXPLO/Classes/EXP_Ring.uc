/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Ring
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Ring expands Effects;

#exec MESH C3DIMPORT MESH=EXP_Ring C3DFILE=MODELS\EXP_Ring.c3d

#exec OBJ LOAD FILE=textures\EXP_DustWave.utx PACKAGE=Explo

#exec MESHMAP NEW MESHMAP=EXP_Ring MESH=EXP_Ring
#exec MESHMAP SETTEXTURE MESHMAP=EXP_Ring NUM=0 TEXTURE=LargeDustWave

var float growth, verticalGrowth, StartLife;

function PostBeginPlay()
{
	local EXP_Explosion explo;

	explo = EXP_Explosion( Owner );

	if( explo == None )
		return;

	ColorFilter = explo.Ring_Color;

//	growth = explo.Ring_GrowthRate;
//	verticalGrowth = explo.Ring_VerticalGrowthRate;

//  AxisScale.X = explo.Ring_Radius;
//	AxisScale.Y = explo.Ring_Radius;
//	AxisScale.Z = explo.Ring_Height;

	LifeSpan = explo.Ring_Life;
	StartLife = LifeSpan;

	RotationRate.Yaw = 0;
	RotationRate.Pitch = 0;
	RotationRate.Roll = explo.Ring_SpinRate;
}

function Tick( float deltaTime )
{
	AxisScale.X += verticalGrowth * deltaTime;
	AxisScale.Y += growth * deltaTime;
	AxisScale.Z += growth * deltaTime;

	ScaleGlow = LifeSpan / StartLife;
}

