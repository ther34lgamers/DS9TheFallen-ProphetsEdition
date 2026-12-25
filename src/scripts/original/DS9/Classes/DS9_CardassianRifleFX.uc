/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianRifleFX
*
*  Author        Matt Altman, Simon Hallam
*
*  Date          99-09-21
*
*  Portability   Platform dependent (unreal)
*
*  Description
*                SPECIAL NOTE: The player character never gets a weapon that will
*                              fire this projectile
*********************************************************************************/
class DS9_CardassianRifleFX expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=DS9_CardassianPhaserRifleBeamFX C3DFILE=..\ds9\MODELS\DS9_CardassianPhaserRifleFX.c3d
#exec MESHMAP NEW MESHMAP=DS9_CardassianPhaserRifleBeamFX MESH=DS9_CardassianPhaserRifleBeamFX
#exec OBJ LOAD FILE=textures\DS9_CardassianPhaserRifle.utx PACKAGE=DS9.DS9_CardassianPhaserRifle
#exec MESHMAP SETTEXTURE MESHMAP=DS9_CardassianPhaserRifleBeamFX NUM=0 TEXTURE=pulsetrail
#exec MESHMAP SETTEXTURE MESHMAP=DS9_CardassianPhaserRifleBeamFX NUM=1 TEXTURE=pulsecap

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=DS9_Audio_CardRifleProjectile FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Projectile.wav PACKAGE=DS9

#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleFire1 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Fire_1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleFire2 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Fire_2.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleFire3 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Fire_3.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleFire4 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Fire_4.wav

#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleImpact1 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Impact_1.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleImpact2 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Impact_2.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleImpact3 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Impact_3.wav
#exec AUDIO IMPORT NAME=DS9_Audio_CardassianRifleImpact4 FILE=..\ds9\sounds\DS9_CardassianPhaserRifle_Impact_4.wav

//
// variables
//
var sound   AudioFire[4];
var sound   AudioImpact[4];
var actor   HitActor;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    99-05-10 Matt   -started-
                99-09-21 Simon  Randomises the doppler effected projectile
                                sound, calcs initial velocity & acceleration
                                values, plays fire sound
*****************************************************************************/
simulated function PostBeginPlay()
{
    PlaySound(AudioFire[Rand(4)], SLOT_Talk, 1.0);              // play the fire sound

	Velocity = Speed * vector(Rotation);
	Acceleration = 100.0 * vector(Rotation);

	SetTimer(0.060 + FRand() * 0.10, FALSE);
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    99-09-22 Simon  -started-
*****************************************************************************/
function Timer()
{
    Spawn(class'DS9_FederationPhaserRifleFXBeamParticle', self,, Location);
	SetTimer(0.060 + FRand() * 0.10, FALSE);
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:  Handles us colliding with another actor
  REVISIONS:    99-09-21 Simon  -started-
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation,Normal(HitLocation-Other.Location));
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    99-09-09 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local DS9_CardassianPhaserImpactFX ImpactFX;

	if( Instigator == None )
		Instigator = Level.Player;

    HurtRadius(Damage, 100.0, 'exploded', MomentumTransfer, HitLocation);

    //
    // <99-09-21 Simon> TODO: wanna spawn the impact fx but we've currently got no easy way to get a reference on the
    //                        decal manager into the effect.
    //
    ImpactFX = Spawn(class'DS9_CardassianPhaserImpactFX', None,, HitLocation + HitNormal, Rotator(HitNormal));
    ImpactFX.HitActor = HitActor;
    ImpactFX.Init();

    PlaySound(AudioImpact[Rand(4)], SLOT_Talk, 1.0);
    Destroy();
}

//
// defaults
//
