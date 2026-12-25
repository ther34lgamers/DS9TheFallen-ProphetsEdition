/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleProjEdge
*
*  Author        Simon Hallam
*
*  Date          00-03-28
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleProjEdge expands Effects;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=EMPulseRifleProjMesh C3DFILE=..\ds9\MODELS\GrigariEMPulseCannonProj.c3d

#exec MESHMAP NEW MESHMAP=EMPulseRifleProjMesh MESH=EMPulseRifleProjMesh
// #exec OBJ LOAD FILE=..\textures\DS9_GriPCannon.utx
#exec MESHMAP SETTEXTURE MESHMAP=EMPulseRifleProjMesh NUM=0 TEXTURE=Gri_PCProjectile01

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=Audio_EMPulseProj2 FILE=..\ds9\sounds\grig_pulse_prjctl_E.wav

//
// variables
//
var sound ProjSound;
var float fSoundPitch;
var float SoundPitchVelocity;

/*****************************************************************************
  FUNCTION:     SetFlying
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function SetFlying()
{
    AmbientSound = ProjSound;
    fSoundPitch = SoundPitch;
}

/*****************************************************************************
  STATE:        PowerBuildup
  DESCRIPTION:  Stuck on to the end of the gun barrel while we're being pumped
                up with power
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
auto state FollowMyOwner
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-03-27 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        local rotator NewRotation;

        if(Owner != None)
            SetLocation(Owner.Location);

        NewRotation = Rotation;
        NewRotation.Roll += DeltaTime * 22800;
        NewRotation.Yaw  += DeltaTime * 28000;
        SetRotation(NewRotation);
	}
}

/*****************************************************************************
  STATE:        DyingButGottaWaitForOtherEffectsToDieFirst
  DESCRIPTION:
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
state DyingButGottaWaitForOtherEffectsToDieFirst
{

Begin:

    Destroy();
}

//
// defaults
//
