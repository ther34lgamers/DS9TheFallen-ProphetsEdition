/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BjrnScncShpPart2
*
*  Author        Paul Im
*
*********************************************************************************/
class DS9_BjrnScncShpPart2 expands Effects;

#exec MESH C3DIMPORT MESH=DS9_BjrnScncShpPart2 C3DFILE=..\ds9\MODELS\BssWreck_4.c3d

var int x,y,z;
var rotator RoationNew;

function tick(float DeltaTime)
{
	RoationNew = Rotation;
	RoationNew.Pitch += x*DeltaTime;
	RoationNew.Yaw	 += y*DeltaTime;
	RoationNew.Roll  += z*DeltaTime;

	SetRotation(RoationNew);
}

