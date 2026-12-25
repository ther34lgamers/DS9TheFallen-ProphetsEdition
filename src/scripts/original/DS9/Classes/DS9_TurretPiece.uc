/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TurretPiece
*
*  Author        Simon Hallam
*
*  Date          99-07-23
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_TurretPiece expands Decoration;

//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretU FILE=sounds\ARD_turret_sml_clnk_U.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretD FILE=sounds\ARD_turret_sml_clnk_D.wav

#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretServoU FILE=sounds\ARD_turret_sml_srv_U.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretServoD FILE=sounds\ARD_turret_sml_srv_D.wav

#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretL FILE=sounds\ARD_turret_sml_clnk_L.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretR FILE=sounds\ARD_turret_sml_clnk_R.wav

#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretServoL FILE=sounds\ARD_turret_sml_srv_L.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCeilingTurretServoR FILE=sounds\ARD_turret_sml_srv_R.wav

#exec AUDIO IMPORT NAME=Audio_ArdTurretCool1 FILE=sounds\ARD_turret_srvo_rndm1.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool2 FILE=sounds\ARD_turret_srvo_rndm2.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool3 FILE=sounds\ARD_turret_srvo_rndm3.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool4 FILE=sounds\ARD_turret_srvo_rndm4.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool5 FILE=sounds\ARD_turret_srvo_rndm5.wav
#exec AUDIO IMPORT NAME=Audio_ArdTurretCool6 FILE=sounds\ARD_turret_srvo_rndm6.wav

//
// variables
//
var sound  AudioCoolServoSnippets[6];
var sound  AudioBeginMovingPitch[2], AudioBeginMovingYaw[2];
var sound  AudioLoopMovingPitch[2], AudioLoopMovingYaw[2];
var float  fSoundPitch, fSoundPitchTarget;
var int    PrevPitch, PrevYaw;
var int    PrevPitchFlag, PrevYawFlag;
var float  LastPitchClickSoundTime, LastYawClickSoundTime;
var int    PrevMovingDirection;
var int    PitchOrYaw;

var() float  AudioCoolServoSnippets_vol1;
var() float  AudioCoolServoSnippets_vol2;


/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-02-29 Simon	-started-
*****************************************************************************/
function PostBeginPlay()
{
    PrevPitch = Rotation.Pitch;
    PrevPitchFlag = 0;

    PrevYaw = Rotation.Yaw;
    PrevYawFlag = 0;

    fSoundPitch = 128.0;
    fSoundPitchTarget = 128.0;
}

auto state ChoseServosControlPitchOrYaw
{

Begin:

    if(PitchOrYaw == 1)
        GotoState('ServosControlPitch');                                    // go manage them
    else
        GotoState('ServosControlYaw');                                      // go manage them
}

state ServosControlPitch
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:
      REVISIONS:    00-03-02 Simon	-started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local int DeltaRotation, PosDeltaRotation;
        local int PitchFlag;
        local int MovingDirection;

    	if(PrevPitch > Rotation.Pitch)
    	{
    		if(PrevPitch - Rotation.Pitch < 32768)
    			DeltaRotation = -(PrevPitch - Rotation.Pitch);
    		else
    			DeltaRotation = Rotation.Pitch + 65536 - PrevPitch;
    	}
    	else
    	{
    		if(Rotation.Pitch - PrevPitch < 32768)
    			DeltaRotation = Rotation.Pitch - PrevPitch;
    		else
    			DeltaRotation = -(PrevPitch + 65536 - Rotation.Pitch);
    	}

        PosDeltaRotation = abs(DeltaRotation);

        if(PosDeltaRotation < 4)
            PitchFlag = 0;
        else
            PitchFlag = 1;

        if(DeltaRotation > 0)
            MovingDirection = 0;
        else
            MovingDirection = 1;

        if((Level.TimeSeconds - LastPitchClickSoundTime) > 0.25)
        {
            if(PitchFlag != PrevPitchFlag)
            {
                if(Rand(100) < 30)
                    PlaySound(AudioCoolServoSnippets[Rand(6)], SLOT_None, AudioCoolServoSnippets_vol1 , false);

                PlaySound(AudioBeginMovingPitch[MovingDirection], SLOT_None, AudioCoolServoSnippets_vol2 , false);
                LastPitchClickSoundTime = Level.TimeSeconds;
            }
            else
            {
                if(PitchFlag == 1 && MovingDirection != PrevMovingDirection && PosDeltaRotation > 4)
                {
                    if(Rand(100) < 30)
                        PlaySound(AudioCoolServoSnippets[Rand(6)], SLOT_None, AudioCoolServoSnippets_vol1 , false);


                    fSoundPitch -= 32.0;
                    if(fSoundPitch <= 128.0)
                        fSoundPitch = 129.0;

                    PlaySound(AudioBeginMovingPitch[MovingDirection], SLOT_None, AudioCoolServoSnippets_vol2 , false);
                    LastPitchClickSoundTime = Level.TimeSeconds;
                }
            }
        }

        PrevPitchFlag = PitchFlag;
        PrevPitch = Rotation.Pitch;
        PrevMovingDirection = MovingDirection;

        if(PitchFlag == 0)
        {
            fSoundPitchTarget = 128.0;
        }
        else
        {
            fSoundPitchTarget = 192.0;
            AmbientSound = AudioLoopMovingPitch[MovingDirection];
            SoundVolume = 2;
        }

        if(fSoundPitch < fSoundPitchTarget)
            fSoundPitch += DeltaTime * 200.0;

        if(fSoundPitch > fSoundPitchTarget)
            fSoundPitch -= DeltaTime * 250.0;

        if(fSoundPitch <= 128.0)
        {
            fSoundPitch = 128.0;
            AmbientSound = None;
            SoundVolume = 2;
        }

        SoundPitch = fSoundPitch;
    }
}

state ServosControlYaw
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:
      REVISIONS:    00-03-02 Simon	-started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local int DeltaRotation, PosDeltaRotation;
        local int YawFlag;
        local int MovingDirection;

    	if(PrevYaw > Rotation.Yaw)
    	{
    		if(PrevYaw - Rotation.Yaw < 32768)
    			DeltaRotation = -(PrevYaw - Rotation.Yaw);
    		else
    			DeltaRotation = Rotation.Yaw + 65536 - PrevYaw;
    	}
    	else
    	{
    		if(Rotation.Yaw - PrevYaw < 32768)
    			DeltaRotation = Rotation.Yaw - PrevYaw;
    		else
    			DeltaRotation = -(PrevYaw + 65536 - Rotation.Yaw);
    	}

        PosDeltaRotation = abs(DeltaRotation);

        if(PosDeltaRotation < 4)
            YawFlag = 0;
        else
            YawFlag = 1;

        if(DeltaRotation > 0)
            MovingDirection = 0;
        else
            MovingDirection = 1;

        if((Level.TimeSeconds - LastYawClickSoundTime) > 0.25)
        {
            if(YawFlag != PrevYawFlag)
            {
                if(Rand(100) < 30)
                   PlaySound(AudioCoolServoSnippets[Rand(6)], SLOT_None, AudioCoolServoSnippets_vol1 , false);

                PlaySound(AudioBeginMovingYaw[MovingDirection], SLOT_None, AudioCoolServoSnippets_vol2 , false);
                LastYawClickSoundTime = Level.TimeSeconds;
            }
            else
            {
                if(YawFlag == 1 && MovingDirection != PrevMovingDirection && PosDeltaRotation > 4)
                {
                    if(Rand(100) < 30)
                        PlaySound(AudioCoolServoSnippets[Rand(6)], SLOT_None, AudioCoolServoSnippets_vol1 , false);

                    fSoundPitch -= 32.0;
                    if(fSoundPitch <= 128.0)
                        fSoundPitch = 129.0;

                    PlaySound(AudioBeginMovingYaw[MovingDirection], SLOT_None, AudioCoolServoSnippets_vol2 , false);
                    LastYawClickSoundTime = Level.TimeSeconds;
                }
            }
        }

        PrevYawFlag = YawFlag;
        PrevYaw = Rotation.Yaw;
        PrevMovingDirection = MovingDirection;

        if(YawFlag == 0)
        {
            fSoundPitchTarget = 128.0;
        }
        else
        {
            fSoundPitchTarget = 192.0;
            AmbientSound = AudioLoopMovingYaw[MovingDirection];
            SoundVolume = 2;
        }

        if(fSoundPitch < fSoundPitchTarget)
            fSoundPitch += DeltaTime * 170.0;

        if(fSoundPitch > fSoundPitchTarget)
            fSoundPitch -= DeltaTime * 240.0;

        if(fSoundPitch <= 128.0)
        {
            fSoundPitch = 128.0;
            AmbientSound = None;
            SoundVolume = 2;
        }

        SoundPitch = fSoundPitch;
    }
}

//
// defaults
//
