/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BloodSpurt
*
*  Author        Michel de Messieres
*
*  Date          99-10-04
*
*  Portability   Platform dependent (unreal)
*
*  Description   spawns burst of blood drops
*
*********************************************************************************/

class DS9_BloodSpurt expands DS9_LiquidBurst;

auto state Run
{
	begin:
		if( Region.Zone.bWaterZone ) 
			LiquidType = class'DS9_BloodWater';

		Burst();
		Destroy();
}

