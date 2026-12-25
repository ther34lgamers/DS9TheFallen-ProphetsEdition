/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         EXP_Quad_Ring
*
*  Author        Michel de Messieres
*********************************************************************************/

class EXP_Quad_Ring expands CTVE_Quad;

#exec TEXTURE IMPORT NAME=EXP_Quad_Ring FILE=Textures\EXP_Quad_Ring.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float startZ;
var float growth;
var float startLife;
var float maxScaleGlow;
var float spinRate;

function PostBeginPlay()
{
	local EXP_Explosion explo;

	explo = EXP_Explosion( Owner );

	if( explo == None )
		return;

	growth = explo.FlatRing_GrowthRate;
	LifeSpan = explo.FlatRing_Life;
	StartLife = LifeSpan;

	Velocity = Vector( Rotation ) * explo.FlatRing_RiseRate;

	ColorFilter = explo.FlatRing_Color;

	if( explo.FlatRing_Sprite != None )
		Texture = explo.FlatRing_Sprite;

	MultiSkins[0] = Texture;

	maxScaleGlow = explo.FlatRing_MaxScaleGlow;

	RotationRate.Yaw = 0;
	RotationRate.Pitch = 0;
	RotationRate.Roll = explo.FlatRing_SpinRate;
}

function Tick(float DeltaTime)
{
	DrawScale += growth * DeltaTime;

	SetLocation( Location + Velocity * DeltaTime );

	ScaleGlow = LifeSpan / StartLife * maxScaleGlow;

	AmbientGlow = 255 * ScaleGlow;
}

