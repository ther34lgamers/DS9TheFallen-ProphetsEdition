/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_ImpactParticleBits
*
*  Author        Paul js Im
*
*  Date          00-05-2
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_ImpactParticleBits expands CTVE_Sprite;

//
// import the graphic resources we'll need
//
//#exec MESH C3DIMPORT MESH=StretchSparkMesh C3DFILE=..\ds9\MODELS\ARD_LaserTurretTargetBeam2.c3d
//xec MESH C3DIMPORT MESH=StretchSparkMesh C3DFILE=..\ds9\MODELS\Spark2.c3d
#exec TEXTURE IMPORT NAME=DS9_ImpactParticleBits FILE=Textures\DS9_JemHadarM4RifleProj_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2
//
//
//
var() float CreateRateInSparksPerSecond;
var() float VelocityScalesAxisXFactor;
var() float LifespanScalesAxisYZFactor;

var   float SparksToCreate;
var   float GroundLevel;
var   bool  bFirstSparkFlag;

var   vector Axisx, Axisy, Axisz;
var   vector projVel;
var float speedv;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
 *****************************************************************************/
function PostBeginPlay()
{
	GetAxes(Rotation,Axisx,Axisy,Axisz);
	projVel = Owner.Velocity;
	//BroadCastMessage( ProjVel);
	speedv = Vsize(ProjVel);
	//BroadCastMessage( Speedv );
}

/*****************************************************************************
  FUNCTION:     CreateNewParticle
*****************************************************************************/
function CTVE_MultiMesh CreateNewParticles(int CreateCount)
{
	local CTVE_MultiMesh MMnew;
    local float frnd;
    local int i;
	local vector Acceler;
	local float vs;
	

	//BroadCastMessage( ProjVel);

    for(i = CreateCount; i > 0; i--)
    {
        MMnew = NewMultiMesh();
		MMnew.Velocity = Axisx + Axisy + Axisz;

		vs = Vsize(ProjVel);
		

        MMnew.Velocity =  (AxisY * (FRand() - 0.5) * (vs/3))+
						  (AxisZ * (FRand() - 0.5) * (vs/3))+
						  (AxisX ) +
						  (ProjVel / 10 );
		
		///MMnew.Velocity =  MMnew.Velocity * (projVel);

        frnd = FRand() * 0.25;
        MMnew.Location.X = Location.X + (MMnew.Velocity.X) * frnd;
        MMnew.Location.Y = Location.Y ;
        MMnew.Location.Z = Location.Z + (MMnew.Velocity.Z/1.5) * frnd;
		//MMnew.Acceleration = vect(-320.0, 0.0, 0.0);

		Acceler = (Axisx * (-320+(FRand() * 200))) + Axisy + Axisz;
	
        MMnew.Acceleration = Acceler ;
        MMnew.Rotation = rotator(MMnew.Velocity);
        MMnew.LifeSpan = (FRand() * 2.5) + 0.5;
        //MMnew.AxisScale.X = VSize(MMnew.Velocity) * VelocityScalesAxisXFactor;
        //MMnew.AxisScale.Y = MMnew.Lifespan * LifespanScalesAxisYZFactor;
        //MMnew.AxisScale.Z = MMnew.AxisScale.Y;
        MMnew.ColorFilter = vect(1.0, 1.0, 1.0);
    }

    return MMnew;
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	local CTVE_MultiMesh MMcurrent, MMprev;
    local float VelSize;

    //
    //
    //
    //SparksToCreate += DeltaTime * CreateRateInSparksPerSecond;

    //
    // create new particles if we need some
    //
    if(SparksToCreate >= 1.0)
    {
        
        CreateNewParticles(SparksToCreate);

        SparksToCreate -= int(SparksToCreate);
    }

    //
    // bail out if there are no multimesh objects
    //
	if(MultiMesh == None)
		return;

    //
    // walk the multimesh list, orient those in the air & spin those on the ground
    //
	MMcurrent = MultiMesh.GetFirst();
	while(MMcurrent != None)
	{
        MMcurrent.ScaleGlow -= DeltaTime * 2.0;
		//MMcurrent.DrawScale += DeltaTime * 1.5;

        if(MMcurrent.Location.Z < GroundLevel)
        {
            MMcurrent.Location.Z = GroundLevel;
            MMcurrent.Velocity = vect(0.0, 0.0, 0.0);
            MMcurrent.Acceleration = vect(0.0, 0.0, 0.0);
            //MMcurrent.AxisScale.X = MMcurrent.AxisScale.Y * 1.6;
            //MMcurrent.AxisScale.Y *= 2.0;
            //MMcurrent.AxisScale.Z = MMcurrent.AxisScale.Y;

            if(MMcurrent.Lifespan > 0.5)
                MMcurrent.Lifespan = 0.5;
        }

        //VelSize = VSize(MMcurrent.Velocity);
        if(VelSize > 0.0)
        {
            MMcurrent.Rotation = rotator(MMcurrent.Velocity);
			if(ScaleGlow <= 1.0)
			{
	            MMcurrent.AxisScale.X += DeltaTime * 3000.0;
			}

            
            
        }
        else
        {
            MMcurrent.Rotation.Pitch += MMcurrent.Lifespan * 655360 * DeltaTime;
            MMcurrent.Rotation.Yaw += MMcurrent.Lifespan * 897840 * DeltaTime;

            MMcurrent.ColorFilter = vect(1.0, 1.0, 1.0);
        }

        MMprev = MMcurrent;
		MMcurrent = MultiMesh.GetNext();
	}

    
}
//Mesh=Mesh'StretchSparkMesh'
//
// default values
//
