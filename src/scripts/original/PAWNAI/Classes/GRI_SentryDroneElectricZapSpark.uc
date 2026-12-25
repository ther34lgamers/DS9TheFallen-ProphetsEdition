/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Gri_SentryDroneElectricZapSpark
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description   Based on Michel's DS9_Spark
*********************************************************************************/
class Gri_SentryDroneElectricZapSpark expands DS9_Spark;


/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	PlaySparkSound();
	Super.PostBeginPlay();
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
