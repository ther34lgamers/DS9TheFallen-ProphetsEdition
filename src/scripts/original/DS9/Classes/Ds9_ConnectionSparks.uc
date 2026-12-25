/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_ConnectionSparks
*
*  Author        Paul js Im
*
*  Date          00-05-2
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_ConnectionSparks expands CTVE_Sprite;

//
// import the graphic resources we'll need
//
//#exec MESH C3DIMPORT MESH=StretchSparkMesh C3DFILE=..\ds9\MODELS\ARD_LaserTurretTargetBeam2.c3d
//xec MESH C3DIMPORT MESH=StretchSparkMesh C3DFILE=..\ds9\MODELS\Spark2.c3d
#exec TEXTURE IMPORT NAME=DS9_ImpactParticleBits FILE=Textures\DS9_JemHadarM4RifleProj_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
//
//
//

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
	CreateNewParticles(11);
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

		MMmaster.Velocity = Axisx * 90 * Frand() + Axisy * 90 *  (Frand()-0.5)  + Axisz * (Frand()-0.5);				
               
        MMmaster.Location.Y = Location.Y + (FRand()*10);
        MMmaster.Location.Z = Location.Z + (FRand()*10);			
		fadeRate[i]=0.2+(0.3*Frand());

        MMmaster.LifeSpan = Frand();
       
        MMmaster.ColorFilter = vect(1.0, 1.0, 1.0);	
	}	
   
}



//
// default values
//
