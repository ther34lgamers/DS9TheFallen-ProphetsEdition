/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         GRI_SentryDronePhaserFX
*
*  Author        Simon Hallam
*
*  Date          00-03-27
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class GRI_SentryDronePhaserFX expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec OBJ LOAD FILE=textures\DS9_GriPCannon.utx PACKAGE=DS9.DS9_GriPCannon

//
// import audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_Impact1 FILE=..\ds9\sounds\DS9_CardDisruptor_Impact_1.wav

#exec AUDIO IMPORT NAME=DS9_Audio_Projectile FILE=..\ds9\sounds\projectile_nu_a.wav

//
// member variables
//
var actor ParticleMaster;
var bool bNoMoreTrail;
var int ExplodeCount;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
   	Velocity = Speed * vector(Rotation);
    ParticleMaster = Spawn(class'CTV_ParticleWhite', self,, location);
    bNoMoreTrail = FALSE;
    SetTimer(0.01, FALSE);
}

/*****************************************************************************
  FUNCTION:     Timer
  DESCRIPTION:
  REVISIONS:    00-09-21 Simon  -started-
*****************************************************************************/
event Timer()
{
    local CTVE_MultiMesh MM;
    local int i;

    for(i = 2; i > 0; i--)
    {
        MM = ParticleMaster.NewMultiMesh();
        MM.Location = Location + VRand() * 8.0;
        MM.Lifespan = 0.2;
//        MM.DrawScale=1.3;
        MM.DrawScale=1.0;
    }

    if(!bNoMoreTrail)
        SetTimer(0.02, FALSE);
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:  Handles us colliding with another actor
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation,Normal(HitLocation-Other.Location));
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local CTVE_MultiMesh MM;
    local int i, ParticleCount;
	local vector X, Y, Z;

    SetPhysics(PHYS_None);
    bHidden = TRUE;
	bBlockPlayers = FALSE;
	bBlockActors = FALSE;

//    ExplodeCount++;
//    if(ExplodeCount != 1)
//    {
        bNoMoreTrail = TRUE;
        AmbientSound = NONE;

    	PlaySound(Sound'Audio_Impact1', Slot_None, 1.0, FALSE, 5000.0, 1.0, TRUE);

        if(HitActor != None)
        {
            HitActor.TakeDamage(Damage,
                                Owner.Instigator,
                                HitLocation,
                                MomentumTransfer * HitNormal,
                                'Grigari');
        }

        if(Level.bHighDetailMode)
            ParticleCount = 80;
        else
            ParticleCount = 20;

    	GetAxes( Rotation, X, Y, Z );

    	Acceleration = vect(0,0,-160);

        for(i = ParticleCount; i > 0; i--)
        {
            MM = ParticleMaster.NewMultiMesh();
            MM.Location = Location + VRand() * 8.0;

            if(HitActor != Level)
        	    MM.Velocity = X * FRand() * Speed * 0.4 + Y * (FRand() - 0.5) * Speed + Z * (FRand() - 0.5) * Speed;
            else
        	    MM.Velocity = X * FRand() * Speed * -0.4 + Y * (FRand() - 0.5) * Speed + Z * (FRand() - 0.5) * Speed;

            MM.Lifespan = FRand() * 0.5 + 0.2;

//            MM.DrawScale=0.6;
            MM.DrawScale=0.4;

            if(Rand(10) > 5)
                MM.Texture = Texture;
        }

        GotoState('ImpactFXStuff');
//    }
}

state ImpactFXStuff
{
    ignores Bump, Touch;

Begin:

    Sleep(2.0);

    if(ParticleMaster != NONE)
        ParticleMaster.Destroy();

    Destroy();
}

//
// defaults
//
