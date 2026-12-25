/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_EMPulseRifleProj
*
*  Author        Simon Hallam
*
*  Date          00-03-27
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_EMPulseRifleProj expands DS9_Projectile;

//
// import the graphic resources we'll need
//
#exec OBJ LOAD FILE=textures\DS9_GriPCannon.utx PACKAGE=DS9.DS9_GriPCannon

//
// import the audio resources we'll need
//
#exec AUDIO IMPORT NAME=Audio_EMPulseRifleFire1 FILE=..\ds9\sounds\grig_pulse_fire_c.wav
#exec AUDIO IMPORT NAME=Audio_EMPulseRifleFire2 FILE=..\ds9\sounds\grig_pulse_fire_d.wav
#exec AUDIO IMPORT NAME=Audio_EMPulseRifleFireOverlay FILE=..\ds9\sounds\grig_plse_fire_hi.wav
#exec AUDIO IMPORT NAME=Audio_EMPulseProj1 FILE=..\ds9\sounds\grig_pulse_prjctl_A.wav
#exec AUDIO IMPORT NAME=Audio_EMPulseProjImpact FILE=..\ds9\sounds\grig_plse_impct.wav
#exec AUDIO IMPORT NAME=Audio_EMPulseRifleBuildup FILE=..\ds9\sounds\grig_plse_build_e.wav

//
// variables
//
var(SpeedOverride) bool bSpeedOverride;
var(SpeedOverride) float SpeedOverride;

var sound   AudioFire[2];
var sound   AudioFireOverlay;
var sound   ProjectileSound;
var sound   ImpactSound;
var sound   AudioBuild;

var() float MaxScanRadius;

var float   PowerFactor;
var DS9_EMPulseRifle EMPulseRifle;
var vector  AxesX, AxesY, AxesZ;
var DS9_EMPulseRifleProjTrailRing TrailRing;
var DS9_EMPulseRifleProjEdge ProjEdge;
var DS9_EMPulseRifleWallQuad WallQuad;
var DS9_EMPulseRifleImpactShock ImpactShock;
var CTV_Earthquake Earthquake;
var DS9_EMPulseRifleImpact Impact;
var DS9_EMPulseRifleSpark EMPSpark[6];
var int     EMPSparkAvailable[6];
var vector  EMPSparkOffset[6];

var float   DistSinceLastTrailRing;
var float   DistTravelled;

var rotator ArcEdgeAngularVelocity[4];
var int     ArcEdgeMultiMeshCount;

var float   WallQuadsToCreate;

var float   FlashTime;
var float   FlashImpactDelay;

var sound   ProjSound;
var float   fSoundPitch;
var float   SoundPitchVelocity;

var float   fLightRadius;

var bool    bNPCOwned;		// is projectile spawned by grigari
var bool    bTestCase;		// is projectile spawned by summon for testing?

var float   MaxPulsePower;	// used by npc to determine strength of shot
var float   PulsePowerFactor;

var float   NextDummySoundTime;

var rotator PassOnRot;

var actor ParticleMaster;

// Used by NPC
function NPCSetPower( float thePower )
{
	MaxPulsePower = thePower;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:  Secondary constructor
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local int i;

    Speed = 0;
    MaxSpeed = 0;

    for(i = 0; i < ArrayCount(EMPSpark); i++)
        EMPSparkAvailable[i] = 1;

	if( Owner.IsA( 'DS9_LaserCore' ) )
	{
		bTestCase = true;
	}
	else if( Owner != Level.Player )		// are we spawned by NPC?
		bNPCOwned = true;

	if( Owner == Level || Owner == None )
	{
		bNPCOwned = false;
		bTestCase = True;
	}
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:  Handles us colliding with another actor
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
function SetPowerFactor(float NewPowerFactor)
{
    local CTVE_MultiMesh MM;
    local int i;

	if(NewPowerFactor > 1.0)
		NewPowerFactor = 1.0;

    PowerFactor = NewPowerFactor;

    LightRadius = PowerFactor * 16;

    DrawScale = 0.5 + PowerFactor * 0.8;

    if(PowerFactor > 0.4)
    {
        if(ProjEdge == None)
            ProjEdge = Spawn(class'DS9_EMPulseRifleProjEdge', Self,,,);

        ProjEdge.DrawScale = (PowerFactor - 0.4) * 2.0;

		ProjEdge.ColorFilter = ColorFilter;
    }
}

/*****************************************************************************
  FUNCTION:     Bump
*****************************************************************************/
event Bump( Actor Other )
{
    HitActor = Other;
	if( ReflectsOnForceField( Other ) )
    {
		return;	// bump2 handled the reflection
    }
	Super.Bump( Other );
}

/*****************************************************************************
  FUNCTION:     HitWall
*****************************************************************************/
simulated function HitWall(vector HitNormal, actor Wall)
{
	local vector reflectPath;
	local DS9_EMPulseRifleProj newSpawn;
	local float thedot;

    HitActor = Wall;

	if( ReflectsOnForceField( Wall ) )
	if( bReflectForceFields )
	{
		// reflect the projectile
		Velocity = Vector( PassOnRot ) * VSize( Velocity );
		thedot = Velocity Dot HitNormal;
		if( thedot > 0 )
			thedot *= -1;

		reflectPath = Velocity - ( 2 * thedot * HitNormal );	

		newSpawn = Spawn(self.class, owner,, Location, Rotator(reflectPath));
		newSpawn.bBlockPlayers = True;
		newSpawn.bBlockActors = True;
        newSpawn.SetPowerFactor(PowerFactor);
        newSpawn.GotoState('Flying');
		newSpawn.ReflectCount = ReflectCount - 1;

        SetPhysics(PHYS_None);
        AmbientSound = None;
    	bBlockPlayers = FALSE;
        bBlockActors = FALSE;
        bHidden = TRUE;

        if(ProjEdge != None)
            ProjEdge.Destroy();

        DestroySparks();

        GotoState('DyingButGottaWaitForOtherEffectsToDieFirst');

		return;
    }

    Explode(Location, HitNormal);
}

/*****************************************************************************
  FUNCTION:     ProcessTouch
  DESCRIPTION:  Handles us colliding with another actor
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    HitActor = Other;
    Explode(HitLocation, Normal(HitLocation-Other.Location));
}

/*****************************************************************************
  FUNCTION:     Explode
  DESCRIPTION:
  REVISIONS:    00-02-04 Simon  -started-
*****************************************************************************/
simulated function Explode(vector HitLocation, vector HitNormal)
{
    local DS9_EMPulseRifleImpactDecal ImpactDecal;

    PlayDummySound(1.0, 768 + 512 * PowerFactor);
	PlaySound(ImpactSound, Slot_None, 1.0, FALSE, 5000.0, 1.0, TRUE);

	if( Instigator == None )
		Instigator = Level.Player;

    if(PowerFactor > 0.2 || HitActor == None)
    {
        HurtRadius(15.0 + PowerFactor * 45.0,
                   48.0 + PowerFactor * 400.0,
                   'Grigari',
                   340.0 + PowerFactor * 510.0,
                   Location);
    }
    else
    {
        HitActor.TakeDamage(15.0 + PowerFactor * 45.0,
                            Owner.Instigator,
                            HitLocation,
                            (340.0 + PowerFactor * 510.0) * HitNormal,
                            'Grigari');
    }

    if(HitActor == Level)
    {
        ImpactDecal = Spawn(class'DS9_EMPulseRifleImpactDecal', Self,, Location - HitNormal, rotator(HitNormal));
        ImpactDecal.DrawScale = 0.5 + PowerFactor * 2.0;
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

    if(PowerFactor > 0.3 &&
       VSize(Location - Level.Player.OldCameraLocation) < 4000.0)
    {
    	Earthquake = Spawn(class'CTV_Earthquake', self,, Level.Player.Location,);
    	Earthquake.Duration = PowerFactor * 0.25;
    	Earthquake.Radius = 800;
    	Earthquake.Magnitude = PowerFactor * 0.5;
    	Earthquake.Speed= 200.0;
    }

    GotoState('ImpactBlast');
}

/*****************************************************************************
  FUNCTION:     SetupNewSpark
  DESCRIPTION:
  REVISIONS:    00-03-28 Simon  -started-
*****************************************************************************/
function SetupNewSpark()
{
    local float RandAngle1;
    local vector TraceStart, TraceEnd;
    local vector HitLocation, HitNormal, TraceVect, StartOffset, StartPath;
    local int i;

    if(Level.bHighDetailMode)
    {
        GetAxes(Rotation, AxesX, AxesY, AxesZ);

        for(i = 0; i < ArrayCount(EMPSpark); i++)
        {
            if(EMPSparkAvailable[i] == 1)
            {
                //
                // fire out a randomly oriented trace within the radial plane of the projectile
                //
                RandAngle1  = FRand() * 6.28318;
                StartPath   = AxesY * sin(RandAngle1) + AxesZ * cos(RandAngle1);
                TraceVect   = AxesX + StartPath;
                StartOffset = TraceVect * PowerFactor * 24.0;
                TraceStart  = Location + StartOffset;
                TraceEnd    = Location + (TraceVect * PowerFactor * 200);
                HitActor = Trace(HitLocation, HitNormal, TraceEnd, TraceStart, FALSE);

                //
                // if we hit some geometry, stick the end of a spark there
                //
                if(HitActor != None)
                {
                    EMPSparkOffset[i] = StartOffset;

                    if(EMPSpark[i] == None)
                        EMPSpark[i] = Spawn(class'DS9_EMPulseRifleSpark', Self,,,);

                    EMPSpark[i].StartLoc   = TraceStart;
                    EMPSpark[i].StartPath  = StartPath * 80.0;
                    EMPSpark[i].FinishPath = HitNormal * 80.0;
                    EMPSpark[i].FinishLoc  = HitLocation;

                    EMPSpark[i].bHidden = FALSE;

                    EMPSparkAvailable[i] = 0;

                    return;
                }
            }
        }
    }
}

/*****************************************************************************
  FUNCTION:     TickSparks
  DESCRIPTION:
  REVISIONS:    00-03-28 Simon  -started-
*****************************************************************************/
function TickSparks(float DeltaTime)
{
    local int i;

    for(i = 0; i < ArrayCount(EMPSpark); i++)
    {
        if(EMPSpark[i] != None && EMPSparkAvailable[i] == 0)
        {
            if(VSize(EMPSpark[i].FinishLoc - EMPSpark[i].StartLoc) > 240.0)
            {
                EMPSparkAvailable[i] = 1;
                EMPSpark[i].bHidden = TRUE;
            }
            else
            {
                EMPSpark[i].StartLoc = Location + EMPSparkOffset[i];
                EMPSpark[i].bUpdate = TRUE;
            }
        }
    }
}

/*****************************************************************************
  FUNCTION:     DestroySparks
  DESCRIPTION:
  REVISIONS:    00-03-28 Simon  -started-
*****************************************************************************/
function DestroySparks()
{
    local int i;

    for(i = 0; i < ArrayCount(EMPSpark); i++)
        if(EMPSpark[i] != None)
            EMPSpark[i].Destroy();
}

/*****************************************************************************
  STATE:        PowerBuildup
  DESCRIPTION:  Stuck on to the end of the gun barrel while we're being pumped
                up with power
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
auto state PowerBuildup
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  use up the ammo
      REVISIONS:    99-09-19 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
		local vector v;
		local rotator r;

        TickSparks(DeltaTime);

        ScaleGlow += DeltaTime * 2.0;
        if(ScaleGlow > 1.0)
            ScaleGlow = 1.0;

		if( bNPCOwned )
		{
			Owner.C3DGetAttachPtCoords( 'GunTip', v, r );
			SetLocation( v );
			SetRotation( Rotator( DS9_PawnAi( Owner ).FireVector ) );

			PulsePowerFactor = 0.0;
			SetPowerFactor( PulsePowerFactor );

            ScaleGlow = 1.0;
            DrawScale = 0.8;

            if(bSpeedOverride)
            {
    		    Speed = SpeedOverride;
	    	    MaxSpeed = SpeedOverride;
            }
            else
            {
    		    Speed = 1200.0;
	    	    MaxSpeed = 1200.0;
            }

			AmbientSound = None;
			GotoState('Flying');
		}
		else
            if( bTestCase )
    		{
	    		PulsePowerFactor += DeltaTime * (1.0 / 1.1);
		    	SetPowerFactor( PulsePowerFactor );
			    if( PulsePowerFactor > MaxPulsePower )
    			{
	    			AmbientSound = None;
		    		GotoState('Flying');
    			}
		}

	}

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-03-28 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        SetupNewSpark();
        SetTimer(0.01, FALSE);
    }

	event BeginState()
	{
		PulsePowerFactor = 0;
		if( bNPCOwned || bTestCase )
			AmbientSound = AudioBuild;
	}

Begin:

    SetTimer(0.2, FALSE);
}

/*****************************************************************************
  STATE:        Flying
  DESCRIPTION:  Flying through the air once the gun lets us lose
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
state Flying
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:  We're let lose & are gonna fly forwards until we hit some
                    world geometry
      REVISIONS:    00-03-27 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        PlayDummySound(1.0, 2048 + 1024 * PowerFactor);
        PlaySound(AudioFire[Rand(2)], SLOT_None, 2.0,,,, FALSE);
        PlaySound(AudioFireOverlay, SLOT_None, 0.7,,,, FALSE);

		if(bNPCOwned)
		{
            if(bSpeedOverride)
            {
    		    Speed = SpeedOverride;
	    	    MaxSpeed = SpeedOverride;
            }
            else
            {
    		    Speed = 1200.0;
	    	    MaxSpeed = 1200.0;
            }
        }
        else
        {
            if(PowerFactor < 0.05)
            {
	    		SetPowerFactor(PulsePowerFactor);
                ScaleGlow = 1.0;
                DrawScale = 0.4;
            }

            if(bSpeedOverride)
            {
    		    Speed = SpeedOverride;
	    	    MaxSpeed = SpeedOverride;
            }
            else
            {
    		    Speed = 4800.0;
	    	    MaxSpeed = 4800.0;
            }
        }

        PassOnRot = Rotation;
    	Velocity = Speed * vector(Rotation);
    	Acceleration = 100.0 * vector(Rotation);
        GetAxes(Rotation, AxesX, AxesY, AxesZ);

        DistSinceLastTrailRing = 40.0;

        if(ProjEdge != None)
            ProjEdge.SetFlying();
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  use up the ammo
      REVISIONS:    99-09-19 Simon  -started-
    *****************************************************************************/
	function Tick(float DeltaTime)
	{
        local float RandAngle1;
        local float MaxTraceLength;
        local actor HitActor;
        local CTVE_MultiMesh MM;
        local vector TraceStart, TraceEnd;
        local vector HitLocation, HitNormal, TraceVect;
        local int i;
        local float  DistLastFrame;

        if(NextDummySoundTime < Level.TimeSeconds)
        {
            PlayDummySound(1.0, 768 + 512 * PowerFactor);
            NextDummySoundTime = Level.TimeSeconds + 0.1;
        }

        fSoundPitch += DeltaTime * SoundPitchVelocity;
        if(fSoundPitch < 32.0)
            fSoundPitch = 32.0;

        SoundPitch = fSoundPitch;

        TickSparks(DeltaTime);

        ScaleGlow += DeltaTime * 2.0;
        if(ScaleGlow > 1.0)
            ScaleGlow = 1.0;

        DistLastFrame = VSize(Location - OldLocation);

        DistSinceLastTrailRing += DistLastFrame;
        DistTravelled += DistLastFrame;

        if(Level.bHighDetailMode)
        {
            if(DistSinceLastTrailRing > (60.0 + DistTravelled * 0.20))
            {
                if(TrailRing == None)
                {
                    TrailRing = Spawn(class'DS9_EMPulseRifleProjTrailRing', Self,,,);
                    TrailRing.SetPowerFactor(PowerFactor);
                }

                MM = TrailRing.NewMultiMesh();
                MM.Location = Location;
                MM.Rotation = Rotation;
                MM.Rotation.Roll = Rand(0xFFFF);
                MM.Lifespan = 0.5625 + PowerFactor * 0.575;
                MM.DrawScale = 0.10 + PowerFactor * 0.40;

                DistSinceLastTrailRing = 0.0;
            }

            //
            // update the running count of wall quads we'd like to create
            //
            WallQuadsToCreate += 1000.0 / VSize(Location - Level.Player.Location) * DeltaTime * 200.0;

            //
            // don't ever want to create more than 8 quads in a single tick
            //
            if(WallQuadsToCreate > 8.0)
                WallQuadsToCreate = 8.0;

            //
            // if there's wall quads to create, see if we can find some geometry to slap 'em on
            //
            if(WallQuadsToCreate >= 1.0)
            {
                if(WallQuad == None) // if we don't gots a quad multimesh manager...
                    WallQuad = Spawn(class'DS9_EMPulseRifleWallQuad', Self,,,);     // create one
				WallQuad.ColorFilter = ColorFilter;

                RandAngle1 = FRand() * 6.28318;
                for(i = WallQuadsToCreate; i > 0; i--)
                {
                    //
                    // fire out a randomly oriented trace within the radial plane of the projectile
                    //
                    TraceVect  = AxesY * sin(RandAngle1);
                    TraceVect += AxesZ * cos(RandAngle1);

                    RandAngle1 += FRand() * (6.28318 * 0.25);

                    TraceStart = Location;
                    TraceEnd = TraceStart + (TraceVect * MaxScanRadius * PowerFactor);

            		HitActor = Trace(HitLocation, HitNormal, TraceEnd, TraceStart, FALSE);

                    //
                    // if we hit some geometry, slap a wall quad multimesh there
                    //
                    if(HitActor != None)
                    {
                        MM = WallQuad.NewMultiMesh();
                        MM.Location = HitLocation;
                        MM.Rotation = rotator(HitNormal);
                        MM.Rotation.Roll = Rand(0xFFFF);
                        MM.Lifespan = 1.2;
                    }
                }

                WallQuadsToCreate -= int(WallQuadsToCreate);
            }
        }
        else
        {
            if(DistSinceLastTrailRing > (100.0 + DistTravelled * 0.30))
            {
                if(TrailRing == None)
                {
                    TrailRing = Spawn(class'DS9_EMPulseRifleProjTrailRing', Self,,,);
                    TrailRing.SetPowerFactor(PowerFactor);
					TrailRing.ColorFilter = ColorFilter;
                }

                MM = TrailRing.NewMultiMesh();
                MM.Location = Location;
                MM.Rotation = Rotation;
                MM.Rotation.Roll = Rand(0xFFFF);
                MM.Lifespan = 0.5625 + PowerFactor * 0.575;
                MM.DrawScale = 0.10 + PowerFactor * 0.40;

                DistSinceLastTrailRing = 0.0;
            }

        }
	}

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-03-28 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        SetupNewSpark();
        SetTimer(0.01, FALSE);
    }

Begin:
	Sleep( 0.001 ); // need 1 tick to get off wall
	ResizeDimensions(); // used by laser core type
    SetTimer(0.1, FALSE);
    Sleep(0.1);
    AmbientSound=ProjectileSound;
}

function ResizeDimensions()
{

}

/*****************************************************************************
  STATE:        ImpactBlast
  DESCRIPTION:
  REVISIONS:    00-03-30 Simon  -started-
*****************************************************************************/
state ImpactBlast
{
    Ignores EncroachingOn,
            Touch,
            ProcessTouch,
            HitWall,
            Explode;

    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        if(PowerFactor > 0.4)
        {
            FlashTime = PowerFactor * 0.1;
        }
        else
            GotoState('Shockwave');
    }

    /*****************************************************************************
      FUNCTION:     EndState
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function EndState()
    {
        if(PowerFactor > 0.4)
        {
            Impact = Spawn(class'DS9_EMPulseRifleImpact', Self,, Location, Rotation);
            Impact.SetPowerFactor(PowerFactor);
			Impact.ColorFilter = ColorFilter;
        }
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
		if( Owner != None && Owner.IsA( 'DS9_LaserCore' ) )
			FlashTime = 0.0;

        if(FlashTime > 0.0)
        {
            FlashTime -= DeltaTime;

            Level.Player.FlashScale = vect(0.0, 0.0, 0.0);
   	        Level.Player.FlashFog   = vect(1.0, 0.9, 1.0);
        }
        else
            GotoState('Shockwave');
    }
}

/*****************************************************************************
  STATE:        Shockwave
  DESCRIPTION:
  REVISIONS:    00-03-30 Simon  -started-
*****************************************************************************/
state Shockwave
{
    Ignores EncroachingOn,
            Touch,
            ProcessTouch,
            HitWall,
            Explode;

    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        local CTVE_MultiMesh MM;
        local int i, ParticleCount;
    	local vector X, Y, Z;

        if(PowerFactor > 0.4)
        {
            SetTimer(0.2, FALSE);
        }
        else
        {
            if(PowerFactor < 0.05)
            {
                ParticleMaster = Spawn(class'CTV_ParticleWhite', self,, location);
				ParticleMaster.ColorFilter = ColorFilter;

                if(Level.bHighDetailMode)
                    ParticleCount = 80;
                else
                    ParticleCount = 20;

            	GetAxes( Rotation, X, Y, Z );
//            	Acceleration = vect(0,0,-160);

                for(i = ParticleCount; i > 0; i--)
                {
                    MM = ParticleMaster.NewMultiMesh();
                    MM.Location = Location + VRand() * 8.0;

                    if(HitActor != Level)
                	    MM.Velocity = (X * FRand() * Speed * 0.4 + Y * (FRand() - 0.5) * Speed + Z * (FRand() - 0.5) * Speed) * 0.2;
                    else
                	    MM.Velocity = (X * FRand() * Speed * -0.4 + Y * (FRand() - 0.5) * Speed + Z * (FRand() - 0.5) * Speed) * 0.2;

                    MM.Lifespan = FRand() * 0.5 + 0.2;

                    MM.DrawScale=0.6;

                    if(Rand(10) > 5)
                        MM.Texture = Texture;
                }
            }

            GotoState('DyingButGottaWaitForOtherEffectsToDieFirst');
        }
    }

    /*****************************************************************************
      FUNCTION:     EndState
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function EndState()
    {
		if(!bNPCOwned && PowerFactor > 0.05 && ( Owner == None || Owner.IsA( 'Ds9_LaserCore' ) == false ) )
        {
            ImpactShock = Spawn(class'DS9_EMPulseRifleImpactShock', Self,, Location, Rotation);
            ImpactShock.SetPowerFactor(PowerFactor);
			ImpactShock.ColorFilter = ColorFilter;
        }
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        GotoState('DyingButGottaWaitForOtherEffectsToDieFirst');
    }
}

/*****************************************************************************
  STATE:        DyingButGottaWaitForOtherEffectsToDieFirst
  DESCRIPTION:
  REVISIONS:    00-03-27 Simon  -started-
*****************************************************************************/
state DyingButGottaWaitForOtherEffectsToDieFirst
{
    Ignores EncroachingOn,
            Touch,
            ProcessTouch,
            HitWall,
            Explode;

    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-03-30 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        SetTimer(3.0, FALSE);
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-03-28 Simon  -started-
    *****************************************************************************/
    event Timer()
    {
        if(TrailRing != None)
            TrailRing.Destroy();

        if(WallQuad != None)
            WallQuad.Destroy();

        if(ParticleMaster != NONE)
            ParticleMaster.Destroy();

        Destroy();
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    00-03-31 Simon  -started-
    *****************************************************************************/
    event Tick(float DeltaTime)
    {
        fLightRadius -= DeltaTime * 30.0;
        if(fLightRadius < 0.0)
            fLightRadius = 0.0;

        LightRadius = fLightRadius;
    }
}

//
// defaults
//
