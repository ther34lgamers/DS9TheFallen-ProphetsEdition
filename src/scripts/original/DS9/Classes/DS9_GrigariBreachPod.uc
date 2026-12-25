/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GrigariBreachPod
*
*  Author        Paul Im
*
*  Date          00-10-17
*
*  Portability   Platform dependent (unreal)
*
*********************************************************************************/
class DS9_GrigariBreachPod expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_GrigariBreachPod C3DFILE=MODELS\DS9_GrigariBreachPod.c3d

var() float GlowSize;
var() float GlowShake;
var DS9_GrigariBreachPodGlow BackGlow;


function PostBeginPlay()
{
	local rotator GlowR;
	local vector GlowL;
	C3DGetAttachPtCoords('GlowPoint',GlowL,GlowR);
	BackGlow = spawn(class'DS9_GrigariBreachPodGlow',self,,GlowL,GlowR);	
	BackGlow.DrawScale=GlowSize;
}

function tick(float DeltaTime)
{
	local rotator GlowR;
	local vector GlowL;
	local vector camVec;


	camVec = Level.Player.OldCameraLocation - Location;
	C3DGetAttachPtCoords('GlowPoint',GlowL,GlowR);
	BackGlow.SetLocation(GlowL);														
										// Take out the if 90 from camera
	BackGlow.ScaleGlow=(( vector(BackGlow.Rotation) dot Normal(camVec) )) * ( 1.0 - (GlowShake*Frand()) );
	BackGlow.DrawScale=GlowSize * ( 1.0 - (GlowShake*Frand()) ); 
}

function Trigger( actor Other, pawn EventInstigator )
{	
	GotoState('off');
}

state off
{
	function BeginState()
	{
		BackGlow.destroy();
	}
	function tick(float DeltaTime)
	{
	}
	function Trigger( actor Other, pawn EventInstigator )
	{
	}
}

