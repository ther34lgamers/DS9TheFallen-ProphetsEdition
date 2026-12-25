/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserMineHalo
*
*  Author        Michel de Messieres
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/

class DS9_FederationPhaserMineHalo expands DS9_Halo;

// #exec OBJ LOAD FILE=..\textures\DS9_FedPhseMine.utx

#exec TEXTURE IMPORT NAME=CTV_ExplosionHalo FILE=Textures\FPMexpglow.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

function Tick( float deltaTime )
{
	local rotator r;
	local float roll;

	r = Rotator( Level.Player.OldCameraLocation - Level.Player.Location );
	roll = FRand() * 65536;
	r.Roll = roll;
	SetRotation( r );

	Super.Tick( deltaTime );
}

