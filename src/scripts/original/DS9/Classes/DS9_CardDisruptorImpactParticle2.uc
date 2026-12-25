/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorImpactParticle2
*
*  Author        Simon Hallam
*
*  Date          00-01-25
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptorImpactParticle2 expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=JDS9_CardDisImpactParticle1 FILE=Textures\ParticleRed.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;

event Spawned()
{
	local vector X, Y, Z;

	GetAxes( Rotation, X, Y, Z );

	Velocity = X * FRand() * Speed * 0.40 + Y * ( FRand() - 0.5 ) * Speed + Z * ( FRand() - 0.5 ) * Speed;
	
	Acceleration = vect(0,0,-160);
}

event Tick(float DeltaTime)
{
	Velocity += (Acceleration * DeltaTime);
	SetLocation(Location + (Velocity * DeltaTime));

	DrawScale -= DeltaTime * ScaleFade;

	if(DrawScale < 0.0)
        Destroy();
}

