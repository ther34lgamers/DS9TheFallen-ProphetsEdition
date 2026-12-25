/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FireCombSmall
*
*  Author        Paul Im
*********************************************************************************/
class DS9_FireCombSmall expands DS9_Fire;

function PostBeginPlay()
{
	Spawn(class 'DS9_FireCenter', self, , location ,Rotation);
	Super.PostBeginPlay();
}

	
