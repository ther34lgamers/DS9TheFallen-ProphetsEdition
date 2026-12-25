/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleSpark
*
*  Author        Simon
*
*  Date          00-03-28
*
*  Portability   Platform dependent (unreal)
*
*  Description   Based on Michel's DS9_Spark
*********************************************************************************/
class DS9_EMPulseRifleSpark expands DS9_Spark;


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
	PlaySound(SparkSound[Rand(ArrayCount(SparkSound))], Slot_None, 0.3);
}

//
// defaults
//
