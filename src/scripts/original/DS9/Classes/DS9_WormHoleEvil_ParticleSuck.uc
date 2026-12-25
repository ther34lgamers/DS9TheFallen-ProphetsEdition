/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WormHoleEvil_ParticleSuck
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_WormHoleEvil_ParticleSuck expands effects;

var vector XAxis, YAxis, ZAxis;
var float Dist,Wide;

function PostBeginPlay()
{
	GetAxes( rotation, XAxis, YAxis, ZAxis );
	SetTimer(0.5*FRand()+0.0,False);
}
function Kill()
{	
	local DS9_WormHoleEvil_Particle Ob;

	foreach RadiusActors(class'DS9_WormHoleEvil_Particle',Ob,500)
	{
		Ob.ScaleGlow=0.0;
		Ob.Destroy();
	}
}
function Timer()
{
	local DS9_WormHoleEvil_Particle Ob;
	local vector startloct,startpatht,xDist;

	xDist = XAxis*Frand()*Dist;

	startpatht = Location + xDist ;
	startloct = Location + ZAxis*(Frand()-0.5)*Wide + YAxis*(Frand()-0.5)*Wide + xDist ;

	Ob = Spawn(class'DS9_WormHoleEvil_Particle',self,,startloct);
	Ob.startLoc  = startloct ;
	Ob.startPath = startpatht;
	Ob.endLoc	 = Location	 ;
	Ob.TimePassed = 0;		
	SetTimer(0.5*FRand()+0.0,False);
}

