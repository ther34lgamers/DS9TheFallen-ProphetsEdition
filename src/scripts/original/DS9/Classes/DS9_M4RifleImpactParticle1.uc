/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_M4RifleImpactParticle1
*
*  Author        Simon Hallam
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_M4RifleImpactParticle1 expands CTVE_Sprite;

#exec TEXTURE IMPORT NAME=DS9_M4RifleParticleTexture FILE=Textures\DS9_JemHadarM4RifleProj_02.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var float ScaleFade;
var float Speed;

/*****************************************************************************
  FUNCTION:     Spawned
  DESCRIPTION:
  REVISIONS:    99-12-01 Simon  -started-
*****************************************************************************/
event Spawned()
{
    local CTVE_MultiMesh MM;
	local vector X, Y, Z;
    local float tx, ty, tz;
    local int i;

	GetAxes(Rotation, X, Y, Z);

    for(i = 0; i < 7; i++)
    {
        ty = (FRand() - 0.5) * Speed;
        tz = (FRand() - 0.5) * Speed;

    	Velocity = X * FRand() * Speed * 0.4 +
                   Y * ty +
                   Z * tz;

        MM = NewMultiMesh();
        MM.Location = Location;
        MM.Velocity = Velocity;
        MM.Acceleration = vect(0.0, 0.0, -320.0);
        MM.Lifespan = FRand() + 0.5;

    	Velocity = X * FRand() * Speed * 0.04 +
                   Y * -ty +
                   Z * tz;

        MM = NewMultiMesh();
        MM.Location = Location;
        MM.Velocity = Velocity;
        MM.Acceleration = vect(0.0, 0.0, -320.0);
        MM.Lifespan = FRand() + 0.5;

    	Velocity = X * FRand() * Speed * 0.04 +
                   Y * ty +
                   Z * -tz;

        MM = NewMultiMesh();
        MM.Location = Location;
        MM.Velocity = Velocity;
        MM.Acceleration = vect(0.0, 0.0, -320.0);
        MM.Lifespan = FRand() + 0.5;

    	Velocity = X * FRand() * Speed * 0.04 +
                   Y * -ty +
                   Z * -tz;

        MM = NewMultiMesh();
        MM.Location = Location;
        MM.Velocity = Velocity;
        MM.Acceleration = vect(0.0, 0.0, -320.0);
        MM.Lifespan = FRand() + 0.5;
    }
}

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:
  REVISIONS:    99-12-01 Simon  -started-
*****************************************************************************/
event Tick(float DeltaTime)
{

	Velocity += (Acceleration * DeltaTime);
	SetLocation(Location + (Velocity * DeltaTime));

	DrawScale -= DeltaTime * ScaleFade;

	if(DrawScale < 0.0)
        Destroy();
}

//
//
//
