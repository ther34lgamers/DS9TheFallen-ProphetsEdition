/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BajoranPhaserFXPlayer
*
*  Author        Simon Hallam
*
*  Date          00-08-28
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_BajoranPhaserFXPlayer expands DS9_BeamWeaponFX;

//
// get the graphic resources we need
//
#exec Texture Import Name=FederationPhaserBeamTex_00 File=..\ds9\textures\FedHandPhaserFX_a00.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_01 File=..\ds9\textures\FedHandPhaserFX_a01.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_02 File=..\ds9\textures\FedHandPhaserFX_a02.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_03 File=..\ds9\textures\FedHandPhaserFX_a03.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_04 File=..\ds9\textures\FedHandPhaserFX_a04.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_05 File=..\ds9\textures\FedHandPhaserFX_a05.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_06 File=..\ds9\textures\FedHandPhaserFX_a06.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserBeamTex_07 File=..\ds9\textures\FedHandPhaserFX_a07.pcx Mips=Off Mask=Off Flags=2

//
//
//
var float fSoundVolume;

function PostBeginPlay()
{
    HeadVelocity = class'DS9_BajoranPhaser'.default.ProjectileSpeed;
    Super.PostBeginPlay();
    SectionAxisScale = vect(0.5, 1.0, 1.0);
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

