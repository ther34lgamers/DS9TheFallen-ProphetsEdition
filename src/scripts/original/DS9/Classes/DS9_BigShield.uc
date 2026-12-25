/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BigShield
*
*  Author        Paul Im
*
*  Date          00-03-06
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_BigShield expands Effects;

//
// import the graphic resources we need
//

//#exec MESH C3DIMPORT MESH=DS9_Defiant C3DFILE=MODELS\DS9_Defiant.c3d
#exec OBJ LOAD FILE=..\textures\DS9_ForceFields.utx

var DS9_Bigfx1 Ob;

var() float			ShieldSizet;		//How big the shield will be 1.0 will the same size as the mesh	
var() float			ShakeSizet;			//How much will shake the shield
var() float			ShakeSizetX;
var() float			ShakeSizetY;
var() float			ShakeSizetZ;
var() float			ShakeTime;			//how long it will shake for in sec.
var() int			Layers;				//How many layers of fx you want to show... (too many layers will slow down the game!)
var() float			FindRadius;			//the Radius to the target actor to be with shield fx
var() class<actor>  SpawnClass;			//you can use it for any actor...by changing this
var() texture		ShieldTextrue;		//Texture can be changed


/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
event Trigger(actor Other, pawn EventInstigator)
{    
	local actor Ra;
	local int i;
	//broadcastmessage("triggered");
	//broadcastmessage("SpawnClass");
	
	foreach RadiusActors(SpawnClass,Ra,FindRadius)
	{		
		//broadcastmessage("found a object");
		//broadcastmessage(SpawnClass);
		for(i=0;i<Layers;i++)
		{
			ob = Spawn(class'DS9_Bigfx1',self,,Ra.Location,Ra.Rotation);	
			ob.Mesh = Ra.Mesh;
			ob.Settings(ShieldSizet ,ShakeSizet,ShakeSizetX,ShakeSizetY,ShakeSizetZ,ShakeTime,ShieldTextrue);
		}
	}
}

