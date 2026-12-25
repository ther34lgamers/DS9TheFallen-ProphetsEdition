/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationPhaserRifleFX
*
*  Author        Simon Hallam
*
*  Date          99-08-05
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_FederationPhaserRifleFX expands DS9_BeamWeaponFX;

//
// import the graphic resources we'll need
//
#exec Texture Import Name=FederationPhaserRifleBeamTex_00 File=textures\XFedHandPhaserFX_a00.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserRifleBeamTex_01 File=textures\XFedHandPhaserFX_a01.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserRifleBeamTex_02 File=textures\XFedHandPhaserFX_a02.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserRifleBeamTex_03 File=textures\XFedHandPhaserFX_a03.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserRifleBeamTex_04 File=textures\XFedHandPhaserFX_a04.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserRifleBeamTex_05 File=textures\XFedHandPhaserFX_a05.pcx Mips=Off Mask=Off Flags=2
#exec Texture Import Name=FederationPhaserRifleBeamTex_06 File=textures\XFedHandPhaserFX_a06.pcx Mips=Off Mask=Off Flags=2

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=DS9_Audio_PhaserRifleBeam FILE=sounds\DS9_FederationPhaserRifle_Beam.wav

//
// variables
//
var() float InitialBuildUpPowerDelayTime;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  performs most of the init stuff done in DS9_BeamWeaponFX but
                without actually creating any sections, the rest of the init
                is handled in the InitialBuildUpPower state once the power
                build up time has passed.
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    HeadVelocity = class'DS9_FederationPhaserRifle'.default.ProjectileSpeed;

    //
    // if the spawn point is buried inside geometry we just kill ourself
    //
    if(!PointCheck(Location))
    {
        Destroy();
        return;
    }

    //
    // do the rest of the init
    //
    OneOverSectionLength = 1.0 / SectionLength;
    MaxSectionsAllowedToUse = FadeoutRange * OneOverSectionLength;
    RangeScaleGlowFactor = 1.0 / MaxSectionsAllowedToUse;
    RangedDamageFactor = 1.0 - (DamagePercentageAtFadeoutRange * 0.01);

    if(MaxSectionsAllowedToUse >= SectionListSize)
    {
        log("MASSIVE PROBLEM IN DS9_BeamWeaponFX, number of beam sections we need to use is greater than array extent!");
        broadcastmessage("MASSIVE PROBLEM IN DS9_BeamWeaponFX, number of beam sections we need to use is greater than array extent!");
    }

    SectionAxisScale = vect(1.0, 1.0, 1.0);
    BeamSectionColorFilter = vect(1.0, 1.0, 1.0);
    TailParticleColorFilter = vect(1.0, 1.0, 1.0);

    InitTextureAnimation();
}

/*****************************************************************************
  STATE:        InitialBuildUpPower
  DESCRIPTION:
  REVISIONS:    99-08-13 Simon  -started-
*****************************************************************************/
auto state InitialBuildUpPower
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  locks the muzzle flash to the tip
      REVISIONS:    99-11-16 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        CalcWeaponTipRotationAndLocation(DeltaTime);
        LockToTip();
    }

Begin:

    //
    // make the initial beam section invisible & wait while the power builds up
    //
    MuzzleFlash = Spawn(MuzzleFlashClass, owner,, location, rotation);
    Sleep(InitialBuildUpPowerDelayTime);

    //
    // after the build up delay allow the beam to be visible
    //
    MuzzleFlash.DrawScale *= 0.50;
    MuzzleFlash.GotoState('FadeIn');

    CalcWeaponTipRotationAndLocation(0.0); // Gary - altered code here
    LockToTip();
    SpawnHeadSections();

    DrawType = DT_Mesh;                                             // the beam is allowed to be visible now
    GotoState('FlyingOut');
}

