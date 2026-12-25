/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         OB_ElecticParticle2
*
*  Author        Paul js Im
*
*  Date          00-05-2
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class OB_ElecticParticle2 expands CTVE_Particle;


var   vector Axisx, Axisy, Axisz;
var   vector projVel;
var   float speedv;
var	  float fadeRate[20];	
var   CTVE_MultiMesh MMmaster;


var() Texture SSprites[10];
var() int NumSets;
	
simulated function Spawned()
{
	Texture = SSPrites[int(FRand()*NumSets*0.97)];
	if (Texture == None) Texture = Texture'S_Actor';
}


/*****************************************************************************
  FUNCTION:     PostBeginPlay
 *****************************************************************************/
function PostBeginPlay()
{
	CreateNewParticles(7);
}

/*****************************************************************************
  FUNCTION:     CreateNewParticle
*****************************************************************************/
function CreateNewParticles(int CreateCount)
{
	
    local float frnd;
    local int i;
	local vector Acceler;
	local float vs;
	
	GetAxes(Rotation, Axisx, Axisy, Axisz);

    for(i = 0 ; i<CreateCount; i++)
	{
        MMmaster = NewMultiMesh();
		SetPhysics( PHYS_Particle );		
		

		MMmaster.Velocity = Axisx * 500 * Frand() + Axisy * 500 *  (Frand()-0.5)  + Axisz * 500 * (Frand()-0.5);				

		MMmaster.Acceleration =  MMmaster.Velocity*-1;
               
        MMmaster.Location.Y = Location.Y + (FRand()*10);
        MMmaster.Location.Z = Location.Z + (FRand()*10);					
        MMmaster.LifeSpan = 3.0;
       
        MMmaster.ColorFilter = vect(1.0, 1.0, 0.0);	
	}	
   
}



//
// default values
//
