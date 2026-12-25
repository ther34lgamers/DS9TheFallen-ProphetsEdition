/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BjrnScncShpParticle
*
*  Author        Paul Im
*
*********************************************************************************/
class DS9_BjrnScncShpParticle expands CTVE_Sprite;


var float FadeRate;
var float Acceleration;

function tick(float DeltaTime)
{
	ScaleGlow -= FadeRate * DeltaTime;
	velocity += velocity * Acceleration * DeltaTime;
}

