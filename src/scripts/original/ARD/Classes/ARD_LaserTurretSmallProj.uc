/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_LaserTurretSmallProj
*
*  Author        Simon Hallam
*
*  Date          00-03-03
*
*  Portability   Platform dependent (unreal)
*
*  Description   The projectile that wall & ceiling mounted laser turrets in
*                Arduria fire out
*********************************************************************************/
class ARD_LaserTurretSmallProj expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec MESH C3DIMPORT MESH=ArdTurretSmallProjMesh C3DFILE=MODELS\DS9_JemRiflePulse.c3d

//
// import the audio resources we'll need
//

//
// variables
//
var sound   AudioImpact[3];
//var CTVE_Sprite RifleParticle;
var float   NextDummySoundTime;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    99-05-10 Matt   -started-
                99-09-21 Simon  Randomises the doppler effected projectile
                                sound, calcs initial velocity & acceleration
                                values, plays fire sound
*****************************************************************************/
simulated function PostBeginPlay()
{
    AxisScale.X = 4.0;
    AxisScale.Y = 0.5;
    AxisScale.Z = 0.5;

    if(Rand(100) < 90)
        AmbientSound = None;

	Velocity = Speed * vector(Rotation);
	Acceleration = 100.0 * vector(Rotation);

    PlayDummySound(1.0, 2048);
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
    local CTV_WeaponImpactFX ImpactFX;
	local float LSumxyzAbs;
	local DS9_TurretController OwnerTrue;
	local float Differ;
	local DS9_ImpactParticleBits tempPart;

    PlayDummySound(1.0, 768);

	Instigator = Level.Player;

    if(HitActor != None)
    	HitActor.TakeDamage(3,
	    					Instigator,
							HitLocation,
							MomentumTransfer * HitNormal,
		    				'exploded');
    else
        HurtRadius(3, 64, 'exploded', MomentumTransfer, HitLocation);

    ImpactFX = Spawn(class'DS9.ARD_LaserTurretSmallImpactFX', self,, HitLocation + HitNormal, Rotator(HitNormal));
    ImpactFX.HitActor = HitActor;
    ImpactFX.Init();
										// Paul's code here......
	if(Owner.isa('DS9_TurretController'))
	{

		OwnerTrue = DS9_TurretController(Owner);

		LSumxyzAbs = abs(HitLocation.x)+ abs(HitLocation.y )+ abs(HitLocation.z); // save location
		Differ = Abs(LSumxyzAbs - OwnerTrue.SumxyzAbs);							  // what has changed
		
		if( Differ >= 50)
        {	// optimized don't over drow.
			// so the explostion know who it hit

			Spawn(class'DS9.ARD_LaserTurretSmallImpactExplosion',  self,, HitLocation + HitNormal, Rotator(HitNormal));

            if(Level.bHighDetailMode)
            {
    			tempPart = Spawn(class'DS9.DS9_ImpactParticleBits', self,, HitLocation + HitNormal, Rotator(HitNormal));	
	    		tempPart.SparksToCreate = 10.0;
            }
		}
        else
        {
			if(FRand()>=0.50)
			{			
				Spawn(class'DS9.ARD_LaserTurretSmallImpactExplosion',  self,, HitLocation + HitNormal, Rotator(HitNormal));

                if(Level.bHighDetailMode)
                {
		    		tempPart = Spawn(class'DS9.DS9_ImpactParticleBits', self,, HitLocation + HitNormal, Rotator(HitNormal));
			    	tempPart.SparksToCreate = 10.0	;
                }
			}
		}
		OwnerTrue.SumxyzAbs = LSumxyzAbs;
		OwnerTrue.HitLocationProj = HitLocation;
	}
	

//	if(RifleParticle != None)
//        RifleParticle.Destroy();

    if(Rand(100) < 50)
        PlaySound(AudioImpact[Rand(3)], SLOT_None, 0.3);

    Destroy();
}

/*****************************************************************************
  STATE:        SkinnyDown
  DESCRIPTION:
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
auto state SkinnyDown
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        AxisScale.X -= DeltaTime * 4.0;
        AxisScale.Y -= DeltaTime * 2.0;
        AxisScale.Z -= DeltaTime * 2.0;

        if(AxisScale.X <= 0.5)
        {
            AxisScale.X = 0.5;
        }

        if(AxisScale.Y <= 0.25)
        {
            AxisScale.Y = 0.25;
            AxisScale.Z = 0.25;
        }

        if(NextDummySoundTime < Level.TimeSeconds)
        {
            PlayDummySound(1.0, 448);
            NextDummySoundTime = Level.TimeSeconds + 0.2;
        }
	}
}

//
// defaults
//
