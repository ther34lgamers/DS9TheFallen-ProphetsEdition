/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_PhaserFX
*
*  Author        Simon Hallam
*
*  Date          99-09-15
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_PhaserFX expands DS9_BeamWeaponFX;

//
// get the graphic resources we need
//
#exec Texture Import Name=FederationPhaserBeamTex_00 File=textures\FedHandPhaserFX_a00.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_01 File=textures\FedHandPhaserFX_a01.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_02 File=textures\FedHandPhaserFX_a02.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_03 File=textures\FedHandPhaserFX_a03.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_04 File=textures\FedHandPhaserFX_a04.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_05 File=textures\FedHandPhaserFX_a05.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_06 File=textures\FedHandPhaserFX_a06.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_07 File=textures\FedHandPhaserFX_a07.pcx Mips=Off Mask=Off Flags=2

//
// get the audio resources we need
//
#exec AUDIO IMPORT NAME=PhaserBeamFireSound FILE=sounds\hand_phaser_shrt.wav
#exec AUDIO IMPORT NAME=PhaserBeamLoopSound FILE=sounds\phsr_lp.wav

//
//
//
var float fSoundVolume;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  REVISIONS:    00-08-31 Simon  -simon-
*****************************************************************************/
function PostBeginPlay()
{
    HeadVelocity = class'DS9_Phaser'.default.ProjectileSpeed;
    Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION      PlayFireSound
  REVISIONS:    00-08-31 Simon  -simon-
*****************************************************************************/
function PlayFireSound()
{
    PlaySound(sound'PhaserBeamFireSound', SLOT_None, 1.0);
}

/*****************************************************************************
  FUNCTION      TickLoopSound
  REVISIONS:    00-08-31 Simon  -started-
*****************************************************************************/
function bool TickLoopSound(float DeltaTime, bool bBeamIsActive)
{
    local bool bGotVolume;

    bGotVolume = TRUE;

    if(bBeamIsActive)
    {
        if(SoundVolume < 255)
        {
            fSoundVolume += 512 * DeltaTime;

            if(fSoundVolume > 255.0)
                fSoundVolume = 255.0;
        }
    }
    else
    {
        if(SoundVolume > 0)
        {
            fSoundVolume -= 2048 * DeltaTime;
        }
    }

    if(fSoundVolume <= 0.0)
    {
        fSoundVolume = 0.0;
        bGotVolume = FALSE;
    }

    SoundVolume = fSoundVolume;

    return bGotVolume;
}

