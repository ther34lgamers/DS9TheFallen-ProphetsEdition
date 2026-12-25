/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Baj_StrikeFighter_Proj
*
*  Author        Michel de Messieres
*
*  Date          00-03-03
*********************************************************************************/

class Baj_StrikeFighter_Proj expands Projectile;

#exec MESH C3DIMPORT MESH=Baj_StrikeFighter_Proj C3DFILE=MODELS\DS9_JemRiflePulse.c3d

#exec TEXTURE IMPORT NAME=Baj_StrikeFighter_Proj1 FILE=Textures\DS9_BajStrikeFighterProjectile_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
#exec TEXTURE IMPORT NAME=Baj_StrikeFighter_Proj2 FILE=Textures\DS9_BajStrikeFighterProjectile_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

#exec MESHMAP NEW MESHMAP=Baj_StrikeFighter_Proj MESH=Baj_StrikeFighter_Proj
#exec MESHMAP SETTEXTURE MESHMAP=Baj_StrikeFighter_Proj NUM=0 TEXTURE=Baj_StrikeFighter_Proj1
#exec MESHMAP SETTEXTURE MESHMAP=Baj_StrikeFighter_Proj NUM=1 TEXTURE=Baj_StrikeFighter_Proj2

var sound   AudioImpact[3];

#exec AUDIO IMPORT NAME=M4RifleFireSound1 FILE=sounds\jem_m4rifle_dist.wav

var sound FireSound;

function PostBeginPlay()
{
	Acceleration = Vect( 0,0,0 );
	Velocity = Speed * vector( Rotation );	

	PlaySound( FireSound, Slot_None, 1.0, , 10000 );
}

function Explode(vector HitLocation, vector HitNormal)
{
	BlowUp();
}

function BlowUp()
{
    PlaySound( AudioImpact[Rand(3)], SLOT_None, 0.3 );
	Destroy();
}

function Bump( Actor Other )
{
	if( Other != Level.Player )
		Damage = 10000;	// always kills destroys non player stuff

	Other.TakeDamage( Damage, Owner, Location, Normal( Velocity ) * 100, 'explosion' );
	BlowUp();
}

function HitWall( Vector HitNormal, Actor Wall )
{
	SpawnDecal( Location, Rotator(HitNormal), class'Baj_StrikeFighter_Impact'.default.Skin, class'Baj_StrikeFighter_Impact'.default.DrawScale ); // New Decal Code
//	Spawn( class'Baj_StrikeFighter_Impact', Level.Player.DecalManager, , Location, Rotator( HitNormal ) );
	BlowUp();
}

