/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleImpactShockSound
*
*  Author        Simon Hallam
*
*  Date          00-03-28
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleImpactShockSound expands Effects;

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=Audio_EMPulseShock1 FILE=..\ds9\sounds\grig_plse_rmble_B.wav

#exec AUDIO IMPORT NAME=Audio_EMPulseShockBy1 FILE=..\ds9\sounds\grig_pulse_by_b.wav
#exec AUDIO IMPORT NAME=Audio_EMPulseShockBy2 FILE=..\ds9\sounds\grig_pulse_by_a.wav

//
// variables
//
var sound  ShockBy[2];
var bool   bShockByPlayed;
var vector ImpactLocation;
var CTV_Earthquake Earthquake;

/*****************************************************************************
  FUNCTION:     PostBeginPlaye
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    ImpactLocation = Location;
    bShockByPlayed = FALSE;
}

/*****************************************************************************
  FUNCTION:     SetRadiusAndPower
  DESCRIPTION:
  REVISIONS:    00-03-29 Simon  -started-
*****************************************************************************/
function SetRadiusAndPower(float ShockRadius, float PowerFactor)
{
    local float ShockByRange;

    SetLocation(ImpactLocation + Normal(Level.Player.OldCameraLocation - ImpactLocation) * ShockRadius);

    if(!bShockByPlayed && PowerFactor > 0.0)
    {
        ShockByRange = VSize(Location - Level.Player.OldCameraLocation) - 1500.0;

        if(ShockByRange < 0)
        {
            if(ShockByRange < -500)
                PlaySound(ShockBy[0], SLOT_None, PowerFactor);
            else
                PlaySound(ShockBy[1], SLOT_None, PowerFactor);

            bShockByPlayed = TRUE;
        }
    }

    SoundVolume = 32 + PowerFactor * 200;

    if(Earthquake == None &&
       PowerFactor > 0.2 &&
       VSize(Location - Level.Player.OldCameraLocation) < 100.0)
    {
    	Earthquake = Spawn( class'CTV_Earthquake', self,, Level.Player.Location,);
    	Earthquake.Duration = 0.25;
    	Earthquake.Radius = 800;
    	Earthquake.Magnitude = PowerFactor * 0.5;
    	Earthquake.Speed= 200.0;
    }
}

//
// defaults
//
