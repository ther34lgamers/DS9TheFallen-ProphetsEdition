/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_ElecticSpark
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description   Based on Michel's DS9_Spark
*********************************************************************************/
class OB_ElecticSpark expands DS9_Spark;

/*****************************************************************************
  FUNCTION:     LightOn   
*****************************************************************************/
function LightOn()
{
}

// michel - to work with new native class
function PostBeginPlay()
{
	MultiSkins[0] = Texture'OB_ElectricSegment_texture';
	Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     PlaySparkSound
*****************************************************************************/
function PlaySparkSound()
{
/*	if( FRand() < 0.5 )
		PlaySound( sound'lance_electric1', Slot_None, 500.0, false, SparkSoundRadius, 0.97 + FRand() * 0.06 );
	else
		PlaySound( sound'lance_electric2', Slot_None, 500.0, false, SparkSoundRadius, 0.97 + FRand() * 0.06 );

	if( FRand() < 0.5 )
		PlaySound( sound'shield_broke1', Slot_None, 500.0, false, SparkSoundRadius, 0.97 + FRand() * 0.06 );
	else
		PlaySound( sound'shield_broke2', Slot_None, 500.0, false, SparkSoundRadius, 0.97 + FRand() * 0.06 );
*/

}

//
// defaults
//
