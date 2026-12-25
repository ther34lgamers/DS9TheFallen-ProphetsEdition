/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Spark
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   MM.Use1  = SpikeMag
*				 MM.Use2  = EndSpikeMag
*				 MM.Vect1 = Base Bezier Position in Curve
*				 MMEventLocation = Location of Spark Tip
*
*				 Runs on PHYS_Spark
* 
*********************************************************************************/

class DS9_Spark expands CTVE_ChainSpark;

/*************
	Sounds
*************/

#exec OBJ LOAD FILE=..\sounds\electricsfx.uax
var sound SparkSound[10];

#exec AUDIO IMPORT NAME=DS9_SparkBreak01 FILE=sounds\breaker_1.wav
#exec AUDIO IMPORT NAME=DS9_SparkBreak02 FILE=sounds\breaker_2.wav
#exec AUDIO IMPORT NAME=DS9_SparkBreak03 FILE=sounds\breaker_3.wav
var sound SparkBreak[3];

/*****************************************************************************
  FUNCTION:     PlaySparkSound  
*****************************************************************************/
function PlaySparkSound()
{
	PlaySound( SparkSound[ Rand( ArrayCount(SparkSound) ) ], Slot_None, 0.3 + FRand() * 0.3, false, SparkSoundRadius , 0.97 + FRand() * 0.06 );

	if( FRand() < 0.25 )
		PlaySound( SparkBreak[ Rand( ArrayCount(SparkBreak) ) ], Slot_None, 0.3 + FRand() * 0.7, false, SparkSoundRadius , 0.97 + FRand() * 0.06 );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
