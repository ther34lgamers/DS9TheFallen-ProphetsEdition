/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorParticle
*
*  Author        Simon Hallam
*
*  Date          99-09-09
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_CardDisruptorParticle expands CTVE_Particle;

#exec TEXTURE IMPORT NAME=CardDisruptorParticle FILE=..\ds9\Textures\DS9_FederationPhaserRifleBeamParticleFX.PCX GROUP=Skins

/*****************************************************************************
  EVENT:        Spawned
  DESCRIPTION:
  REVISIONS:    99-09-20 Simon  -started-
*****************************************************************************/
event Spawned()
{
}

/*****************************************************************************
  EVENT:        Tick
  DESCRIPTION:
  REVISIONS:    99-08-19 Simon  -started-
*****************************************************************************/
event Tick(float DeltaTime)
{
//    DrawScale -= DeltaTime * 3.0;
    DrawScale -= DeltaTime * 1.0;

    if(DrawScale < 0.0)
        Destroy();
}

