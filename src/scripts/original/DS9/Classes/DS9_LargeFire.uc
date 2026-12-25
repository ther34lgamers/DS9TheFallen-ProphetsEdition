/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_LargeFire
*
*  Author        Paul Im
*********************************************************************************/

/*******************************************************************************
How to:

DamageCycle //how frequently Damage is given in a second
DamageGive  //Damage deal to pawn
********************************************************************************/

class DS9_LargeFire expands Decoration;

//
// import the graphic resources we'll need
//

#exec MESH C3DIMPORT MESH=DS9_LargeFire C3DFILE=MODELS\LargeFire.c3d
#exec OBJ LOAD FILE=textures\DS9_FireFx.utx PACKAGE=DS9.DS9_FireFx


var() float DamageCycle; //how frequently Damage is given in a second
var() float DamageGive;  //Damage deal to pawn

var() float SmokeRate;	 //the chance of getting a dark smoke


var float smokeTimer;	 //smokeTimer of second smoke will be made
var float DamageRadi;

var int MaxSpawned;
var float SeepedOut;
var float DamageRateTimer;


var int NumPawnin;


function PostBeginPlay()
{
	
	MultiSkins[0] = Texture'FireSide02';	
	MultiSkins[1] = Texture'FireB01';	
	smokeTimer = Frand()*2;
	DamageRateTimer=DamageCycle;
	DamageRadi=CollisionRadius+100;

}

event Touch( Actor Other )
{
	if(pawn(other)!=none)
	{
		
		
		if(NumPawnin<0)
			NumPawnin=0;
		NumPawnin++;
		
	}	
}

function UnTouch( Actor Other )
{
	if(pawn(other)!=none)
	{
		
		NumPawnin--;
		
	}
}

function DoFireDamage(float DeltaTime)
{
	local int i;
	local Pawn ob;

	DamageRateTimer -=DeltaTime;
	
	
	if(NumPawnin>0)
	{
		if(DamageRateTimer<0)
		{

			
			i=0;
			foreach RadiusPawns( class'Pawn', ob, DamageRadi )
			{
				i++;
				
				ob.takeDamage(DamageGive,ob,Location,vect(0.0,0.0,0.0),'Fire');
			}
			if(i==0)
			{
				
				NumPawnin=0;
			}
			DamageRateTimer=DamageCycle;
		}
	}		

	
}

function Tick(float DeltaTime)
{
	local actor ob;
	local vector FLoc;
	
	
	DoFireDamage(DeltaTime);
//	smokeTimer -=DeltaTime;
//	if(smokeTimer <0 && SmokeRate < Frand())
//	{		
//		smoke.makeSmoke();							
//		smokeTimer = Frand()/3;
//	}
}
//
// presets
//
