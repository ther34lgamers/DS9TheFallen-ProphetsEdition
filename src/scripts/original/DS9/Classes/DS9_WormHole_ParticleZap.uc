/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHole_ParticleZap
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHole_ParticleZap expands effects;

var vector XAxis, YAxis, ZAxis;
var float Dist,Wide;

function PostBeginPlay()
{
	GetAxes( rotation, XAxis, YAxis, ZAxis );
	SetTimer(0.5*FRand()+0.0,False);
}

function Kill()
{	
	local DS9_WormHole_Particle Ob;

	foreach RadiusActors(class'DS9_WormHole_Particle',Ob,500)
	{
		Ob.ScaleGlow=0.0;
		Ob.Destroy();
	}
}
function Timer()
{
	local DS9_WormHole_Particle Ob;
	local vector startloct,startpatht,zDist;

	zDist = ZAxis*Frand()*Dist;

	startpatht = Location + zDist ;

	startloct = Location + XAxis*(Frand()-0.5)*Wide + YAxis*(Frand()-0.5)*Wide + zDist ;
		
	

	SetTimer(0.5*FRand()+0.0,False);
}

