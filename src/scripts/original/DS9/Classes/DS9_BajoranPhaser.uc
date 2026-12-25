/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BajoranPhaser
*
*  Author        Simon Hallam
*
*  Date          00-02-28
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_BajoranPhaser expands DS9_Phaser;

//
// import graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=DS9_BajoranPhaserMesh C3DFILE=MODELS\DS9_BajoranPhaser.c3d
#exec TEXTURE IMPORT NAME=BajoranPhaserHudTexture	FILE=Textures\W_BajPhaser.flc GROUP="DS9_Icons" FLAGS=2 MIPS=OFF

//
// import the sound resources we'll need
//
#exec AUDIO IMPORT NAME=Audio_PhaserBeamFire1 FILE=..\ds9\sounds\fed_handphsr_on_1.wav
#exec AUDIO IMPORT NAME=Audio_PhaserBeamFire2 FILE=..\ds9\sounds\fed_handphsr_on_4.wav

#exec AUDIO IMPORT NAME=Audio_PhaserBeamFireOverlay1 FILE=..\ds9\sounds\hand_phaser_shrt.wav

var DS9_NoCollisionWeaponKludge fighter;	// kludge to hit fighter since it doesn't have collision

function PostBeginPlay()
{
    local DS9_NoCollisionWeaponKludge A;
 	ForEach AllActors(class'DS9_NoCollisionWeaponKludge', A)
		fighter = A;

	Super.PostBeginPlay();
}

function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
	if( fighter != None )
		fighter.FiredOn( WeaponTipRotation );

	return Super.ProjectileFire( ProjClass, ProjSpeed, bWarn );
}

//
// defaults
//
