/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardDisruptorBigTrailParticle
*
*  Author        Michel de Messieres & Simon Hallam
*
*  Date          00-01-25
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_CardDisruptorBigTrailParticle expands DS9_FederationPhotonGrenadeParticle;

function PostBeginPlay()
{
    local vector X, Y, Z;

	GetAxes(Rotation, X, Y, Z);

	Velocity = (X * (FRand() + 0.2) * Speed * 0.70) +
               (Y * (FRand() - 0.5) * Speed) +
               (Z *  FRand() * Speed);
}

auto state Idle
{
}

