/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FireCombLarge
*
*  Author        Paul Im
*********************************************************************************/
class DS9_FireCombLarge expands DS9_Fire;

function PostBeginPlay()
{
	Spawn(class 'DS9_FireSmallFloor', self, , location + vect(14,5,5) ,Rotation);
	Spawn(class 'DS9_LargeFire', self, , location  ,Rotation);
	Super.PostBeginPlay();
}
	
