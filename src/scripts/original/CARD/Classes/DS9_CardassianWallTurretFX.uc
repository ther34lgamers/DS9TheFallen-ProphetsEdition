/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianWallTurretFX
*
*  Author        Michel de Messieres
*
*  Date          99-09-12
*
*  Portability   Platform dependent (unreal)
* 
*  Description   Wall mounted gun turret projectile
*********************************************************************************/
class DS9_CardassianWallTurretFX expands Projectile;


#exec MESH C3DIMPORT MESH=DS9_CardassianWallTurretFX C3DFILE=MODELS\DS9_CardassianTurretPulse.c3d 
#exec MESH ORIGIN MESH=DS9_CardassianWallTurretFX X=0 Y=0 Z=0 YAW=192 PITCH=0 ROLL=0
#exec MESHMAP NEW MESHMAP=DS9_CardassianWallTurretFX MESH=DS9_CardassianWallTurretFX
#exec OBJ LOAD FILE=textures\DS9_CardTurretPulse.utx PACKAGE=CARD.DS9_CardTurretPulse

#exec MESHMAP SETTEXTURE MESHMAP=DS9_CardassianWallTurretFX NUM=0 TEXTURE=CardiTurret
#exec MESHMAP SETTEXTURE MESHMAP=DS9_CardassianWallTurretFX NUM=1 TEXTURE=CardiTurretCap

#exec AUDIO IMPORT NAME=DS9_Audio_Impact1 FILE=sounds\DS9_GunImpact_1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_Impact2 FILE=sounds\DS9_GunImpact_2.wav
#exec AUDIO IMPORT NAME=DS9_Audio_Impact3 FILE=sounds\DS9_GunImpact_3.wav
#exec AUDIO IMPORT NAME=DS9_Audio_Impact4 FILE=sounds\DS9_GunImpact_4.wav

var sound AudioImpact[4];
 
function Tick( float DeltaTime )
{
	DrawScale += 10 * DeltaTime;
	if( DrawScale > 1.5 )
		DrawScale = 1.5;
}

function PostBeginPlay()
{	
	Velocity = Speed * vector(Rotation);
}

simulated function Explode(vector HitLocation, vector HitNormal)
{

    Spawn(class'DS9_CardassianWallTurretHalo', self,, HitLocation + HitNormal, Rotator(HitNormal));
    PlaySound(AudioImpact[Rand(4)], SLOT_Talk, 0.5, false, 448 );
    Destroy();
}

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
	Other.TakeDamage( Damage, Level.Player, HitLocation, Vector( Rotation ) * MomentumTransfer, MyDamageType );
	Explode( HitLocation, Vector( Rotation ) );
}




