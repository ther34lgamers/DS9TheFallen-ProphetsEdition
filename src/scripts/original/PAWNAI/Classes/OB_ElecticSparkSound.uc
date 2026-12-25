/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_ElecticSparkSound
*
*  Author        Paul Im
*********************************************************************************/
class OB_ElecticSparkSound expands Effects;

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax

var sound SparkSound[10];


/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	PlaySparkSound();
}

/*****************************************************************************
  FUNCTION:     PlaySparkSound
*****************************************************************************/
function PlaySparkSound()
{

	SoundRadius=200;
    SoundVolume=255;
    SoundPitch=64;
	AmbientSound=SparkSound[Rand(ArrayCount(SparkSound))];
}

//
// defaults
//
