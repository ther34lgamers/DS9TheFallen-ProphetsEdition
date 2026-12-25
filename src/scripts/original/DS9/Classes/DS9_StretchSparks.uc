/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_StretchSparks
*
*  Author        Simon Hallam
*
*  Date          00-03-17
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_StretchSparks expands Decoration;

//
// import the graphic resources we'll need
//
//#exec MESH C3DIMPORT MESH=StretchSparkMesh C3DFILE=..\ds9\MODELS\ARD_LaserTurretTargetBeam2.c3d
#exec MESH C3DIMPORT MESH=StretchSparkMesh C3DFILE=..\ds9\MODELS\Spark2.c3d

//
//
//
var() float CreateRateInSparksPerSecond;
var() float VelocityScalesAxisXFactor;
var() float LifespanScalesAxisYZFactor;

var   float SparksToCreate;
var   float GroundLevel;
var   bool  bFirstSparkFlag;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
  REVISIONS:    00-03-17 Simon  -started-
*****************************************************************************/
//function PostBeginPlay()
//{
//}

/*****************************************************************************
  FUNCTION:     CreateNewParticle
  DESCRIPTION:
  REVISIONS:    00-03-21 Simon  -started-
*****************************************************************************/
function CTVE_MultiMesh CreateNewParticles(int CreateCount)
{
	local CTVE_MultiMesh MMnew;
    local float frnd;
    local int i;

    for(i = CreateCount; i > 0; i--)
    {
        MMnew = NewMultiMesh();
        MMnew.Velocity.X = (FRand() - 0.5) * 40.0;
        MMnew.Velocity.Y = (FRand() - 0.5) * 40.0;
        MMnew.Velocity.Z = (FRand() * 180.0) + 80.0;
        frnd = FRand() * 0.25;
        MMnew.Location.X = Location.X + MMnew.Velocity.X * frnd;
        MMnew.Location.Y = Location.Y + MMnew.Velocity.Y * frnd;
        MMnew.Location.Z = Location.Z;
//        MMnew.Acceleration = vect(0.0, 0.0, -240.0);
        MMnew.Acceleration = vect(0.0, 0.0, -320.0);
        MMnew.Rotation = rotator(MMnew.Velocity);
        MMnew.LifeSpan = (FRand() * 2.5) + 0.5;
        MMnew.AxisScale.X = VSize(MMnew.Velocity) * VelocityScalesAxisXFactor;
        MMnew.AxisScale.Y = MMnew.Lifespan * LifespanScalesAxisYZFactor;
        MMnew.AxisScale.Z = MMnew.AxisScale.Y;
        MMnew.ColorFilter = vect(1.0, 1.0, 1.0);
    }

    return MMnew;
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    00-03-20 Simon  -started-
*****************************************************************************/
function Tick(float DeltaTime)
{
	local CTVE_MultiMesh MMcurrent, MMprev;
    local float VelSize;

    //
    //
    //
    SparksToCreate += DeltaTime * CreateRateInSparksPerSecond;

    //
    // create new particles if we need some
    //
    if(SparksToCreate >= 1.0)
    {
        if(bFirstSparkFlag)
        {
            MMcurrent = CreateNewParticles(1);
            MMcurrent.Lifespan = 6.0;
            CreateNewParticles(SparksToCreate - 1.0);
            bFirstSparkFlag = FALSE;
        }
        else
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
        MMcurrent.ScaleGlow -= DeltaTime * 0.8;

        if(MMcurrent.Location.Z < GroundLevel)
        {
            MMcurrent.Location.Z = GroundLevel;
            MMcurrent.Velocity = vect(0.0, 0.0, 0.0);
            MMcurrent.Acceleration = vect(0.0, 0.0, 0.0);
            MMcurrent.AxisScale.X = MMcurrent.AxisScale.Y * 1.6;
            MMcurrent.AxisScale.Y *= 2.0;
            MMcurrent.AxisScale.Z = MMcurrent.AxisScale.Y;

            if(MMcurrent.Lifespan > 0.5)
                MMcurrent.Lifespan = 0.5;
        }

        VelSize = VSize(MMcurrent.Velocity);
        if(VelSize > 0.0)
        {
            MMcurrent.Rotation = rotator(MMcurrent.Velocity);
            MMcurrent.AxisScale.X = VelSize * VelocityScalesAxisXFactor;

            if(MMcurrent.ColorFilter.Z > 0.3)
                MMcurrent.ColorFilter.Z -= DeltaTime * 1.0;
            else
            {
                MMcurrent.ColorFilter.Z = 0.2;

                if(MMcurrent.ColorFilter.Y > 0.4)
                    MMcurrent.ColorFilter.Y -= DeltaTime * 1.5;
                else
                    MMcurrent.ColorFilter.Y = 0.2;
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

    if(MMprev.Location.Z > GroundLevel && !PointCheck(MMprev.Location))
        GroundLevel = MMprev.Location.Z + 1.0;
}

//
// default values
//
