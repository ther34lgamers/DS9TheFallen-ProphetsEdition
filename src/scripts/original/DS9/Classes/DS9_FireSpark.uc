/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FireSpark
*
*  Author        Paul Im
*********************************************************************************/
class DS9_FireSpark expands CTVE_EXP_Smoke;

#exec TEXTURE IMPORT NAME=DS9_FireSpark FILE=Textures\DS9_FrieSpark.pcx

var CTVE_MultiMesh MM;
var float DrawEnd;
var float DrawStart;
var float TimerFade;
var float TimerCountDown;
var float RateDraw;
var float FadeRate;
var float VelEnd;
var float VelStart;
var float VelRate;
var bool  bMakeSmoke;

function PostBeginPlay()
{		
}
	
function CaluateRates()
{
	FadeRate = (0.0 - 1.0)/TimerFade;
	RateDraw = ( DrawEnd - DrawStart )/TimerFade;
	VelRate  = (VelEnd - VelStart)/TimerFade;
}
function makeSmoke()
{

	bMakeSmoke=true;	
}

function CreateSmoke()
{
	//CaluateRates();
	MM = NewMultiMesh();
	if(MM != none)
	{
		MM.Location = Location + Vrand() * 3;
		MM.ScaleGlow = 1.0;
		MM.LifeSpan = TimerFade;
		MM.DrawScale = DrawStart;
		MM.Velocity = vect(0.0,0.0,1.0) * VelStart + vrand() * VelStart;;
		//MM.Phase = TimerFade;
	}
}

function Tick(float DeltaTime)
{
	if(MultiMesh!=none)
	{
		MM = MultiMesh.GetFirst();	
		while(MM != None)
		{			
			MM.Velocity		+=  MM.Velocity / VelRate * DeltaTime + vect(0.0,0.0,-500.0) * DeltaTime;					
			MM.DrawScale	+=  RateDraw * DeltaTime;
			//MM.ScaleGlow    +=  FadeRate * DeltaTime;			
			
			//Texture = FadeTex[0];		
			MM = MultiMesh.GetNext();
		}
	}

	if(bMakeSmoke==true)
	{
		CreateSmoke();
		bMakeSmoke=false;
	}
}

