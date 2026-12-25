/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         OB_ElecticParticle
*
*  Author        Paul js Im
*
*  Date          00-05-2
*********************************************************************************/
class OB_ElecticParticle expands CTVE_Generator;

//
// import the graphic resources we'll need
//

#exec OBJ LOAD FILE=..\textures\ds9genFX.utx


var   vector Axisx, Axisy, Axisz;
var   vector projVel;
var   float speedv;
var	  float fadeRate[20];	
var   CTVE_MultiMesh MMmaster;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
 *****************************************************************************/
function PostBeginPlay()
{
	GetAxes(Rotation, Axisx, Axisy, Axisz);
}

/*****************************************************************************
  FUNCTION:     CreateInitialActor
*****************************************************************************/
function CreateInitialActor()
{
	Super.CreateInitialActor();
	InitialActor.SetPhysics( PHYS_Particle);
	InitialActor.Texture=Texture'Spark03';
	InitialActor.colorfilter=vect(1.0,1.0,1.0);
	InitialActor.MultiSkins[0]=Texture'DS9_ImpactParticleBits';
	//InitialActor.ColorFilter=vect(1.0,1.0,0.0);
}

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
//	MM.Velocity = Axisx * 500 * Frand() + Axisy * 500 *  (Frand()-0.5)  + Axisz * 500 * (Frand()-0.5);				
//	MM.Acceleration =  MM.Velocity*-1;	
}

//
// default values
//
