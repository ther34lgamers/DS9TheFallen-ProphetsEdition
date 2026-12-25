/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_LaserCoreProj
*
*  Author        Michel de Messieres
*********************************************************************************/
class ARD_LaserCoreProj expands DS9_EmPulseRifleProj;

function ResizeDimensions()
{
	SetCollisionSize( 15, 15 );
}

state Shockwave
{
    Ignores EncroachingOn,
            Touch,
            ProcessTouch,
            HitWall,
            Explode;

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        GotoState('DyingButGottaWaitForOtherEffectsToDieFirst');
    }
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
    local DS9_EMPulseRifleImpactDecal ImpactDecal;

    PlayDummySound(1.0, 768 + 512 * PowerFactor);
	PlaySound(ImpactSound, Slot_None, 1.0, FALSE, 5000.0, 1.0, TRUE);

	if( Instigator == None )
		Instigator = Level.Player;

	if( HitActor != None )
	{
        HitActor.TakeDamage(100,
                            Owner.Instigator,
                            HitLocation,
                            (340.0 + PowerFactor * 510.0) * HitNormal,
                            'Grigari');

		if( HitActor == Level.Player )
			Spawn( class'DS9.DS9_DisintigrationFX', Level.Player );
	}

    if(HitActor == Level)
    {
        ImpactDecal = Spawn(class'DS9_EMPulseRifleImpactDecal', Self,, Location - HitNormal, rotator(HitNormal));
        ImpactDecal.DrawScale = 0.5 + PowerFactor * 2.0;
		ImpactDecal.ColorFilter = ColorFilter;
    }

    if(ProjEdge != None)
        ProjEdge.Destroy();

    DestroySparks();

    SetLocation(Location + HitNormal * 16.0);

    SetPhysics(PHYS_None);
    AmbientSound = None;
	bBlockPlayers = FALSE;
    bBlockActors = FALSE;
    bHidden = TRUE;

    LightBrightness=255;
    LightHue=198;
    LightSaturation=255;
    LightType=LT_Steady;

    fLightRadius = PowerFactor * 60.0;
    LightRadius = fLightRadius;
/*
    if(PowerFactor > 0.3 &&
       VSize(Location - Level.Player.OldCameraLocation) < 700.0)
    {
    	Earthquake = Spawn(class'CTV_Earthquake', self,, Level.Player.Location,);
    	Earthquake.Duration = 0.4;
    	Earthquake.Radius = 800;
    	Earthquake.Magnitude = 0.1;
    	Earthquake.Speed= 200.0;
    }
*/
    GotoState('ImpactBlast');
}

//
// defaults
//
