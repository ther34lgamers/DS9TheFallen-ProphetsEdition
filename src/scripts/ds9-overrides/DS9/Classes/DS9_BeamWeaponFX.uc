/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_BeamWeaponFX
*
*  Author        Simon Hallam
*
*  Date          99-09-15
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_BeamWeaponFX expands CTVE_BeamFX;

//
// import graphic assets we're gonna need
//
#exec MESH C3DIMPORT MESH=BeamFXMesh C3DFILE=MODELS\BeamFX.c3d

//
// import audio assets we're gonna need
//
#exec AUDIO IMPORT NAME=DS9_AudioEndLoop FILE=sounds\silence.wav

#exec AUDIO IMPORT NAME=Audio_PhaserBeamFire1 FILE=sounds\fed_handphsr_on_1.wav
#exec AUDIO IMPORT NAME=Audio_PhaserBeamFire2 FILE=sounds\fed_handphsr_on_4.wav

#exec AUDIO IMPORT NAME=Audio_PhaserBeamFireOverlay1 FILE=sounds\hand_phaser_shrt.wav

//
// variables
//
var float WaitHarm;

var  class<Actor> EndcapClass;                              // endcap class type that will be used
var  class<Actor> ImpactDecalClass;                         // impact decal that will be left behind
var  class<Actor> ImpactDebrisClass;                        // impact debris that will be thrown from impact (not this does NOT refer to particles)
var  class<DS9_BeamWeaponMuzzleFlash> MuzzleFlashClass;     // muzzle flash effect class type that will be used
var  class<DS9_BeamWeaponImpactHalo> ImpactHaloClass;       // impact halo effect class type that will be used
var  class<CTVE_Particle> BeamParticleClass;                // beam particle class type that will be used

var  Actor HeadEndcap;                                      //
var  DS9_BeamWeaponMuzzleFlash MuzzleFlash;                 //
var  DS9_BeamWeaponImpactHalo ImpactHalo;                   //

var() int    ImpactParticlesToCreateEachFrame;              //

var() float  MinFireTime;                                   // minimum length of time this weapon is allowed to fire
var() float  DamagePercentageAtFadeoutRange;                // What percentage of the normal damage gets inflicted at the point where the beam fades to being invisible
var() float  DamageBeginFadeoutRange;                       // Range at which damage begins to fadeout
var  float   RangedDamageFactor;                            // Used when calculating how much to damage an actor based on it's distance from the beams origin

var  float   MinImpactDecalSpacingSquared;                  // minimum distance squared between adjacent decals

var  vector  LastImpactDecalLocation;                       // the last location where we spawned a new impact decal

var  actor  HitActor;                                       // current the actor that the beam intersects
var  actor  PreviousHitActor;                               // previous actor that the beam intersected
var  vector HitLocation;                                    // the location where the beam intersects HitActor

var  float  LastSectionRemainder;                           //
var  bool   bCheckAlternateFireState;                       // flags whether we should be checking our owners normal or alternate fire variable

var  sound  AudioBeam;                                      //
var  sound  AudioStopLoop;                                  //
var  float  InitialDamage;                                  // how much damage gets done when the beam first touches an actor
var  float  InitialDamageFactor;                            //
var  float  DamageDone;                                     // we wanna do damage over time, but TakeDamage() takes a float for the actual damage amount - so we fix aliasing problems ourself

var  int	ReflectCount;			                        // when beam is spawned from phaser this is default - each reflection reduces by 1 to ensure no infinite reflections
var  DS9_BeamWeaponFX reflectBeam;	
var  actor  RealOwner;                                      //
var  float  AutoStopFireTimeForAiPawn;                      // if were owned by an AiPawn this is the time we'll stop firing
var  bool   bAiPawnOwnerControlsStoppedFiring;

var  sound  AudioFireBeam[2];
var() float	DisintigrationRate;
var  bool   bExtendIntersectionLengthByTargetCollisionRadius;
var  DS9_ForceField_Mover ForceField;	                    // if we hit a field
var  vector HitNormal;
var  DS9_BeamWeaponFX OwnerHitForceField;
var  float DummySoundRadius;
var  float NextMakeADummySoundTime;

var  bool  bContinuousPhaserBurn;

var actor CutSceneTarget;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  secondary constructor
  REVISIONS:    99-08-05 Simon  -started-
*****************************************************************************/
function PostBeginPlay()
{
    local vector WeaponAxesY, WeaponAxesZ;
    local int i;

    //
    // if the spawn point is buried inside geometry we just kill ourself
    //

	PlayFireSound();
    if(!PointCheck(Location))
    {
        Destroy();
        return;
    }
    //
    // do the rest of the init
    //
    OneOverSectionLength = 1.0 / SectionLength;
    MaxSectionsAllowedToUse = FadeoutRange * OneOverSectionLength;
    RangeScaleGlowFactor = 1.0 / MaxSectionsAllowedToUse;
    RangedDamageFactor = 1.0 - (DamagePercentageAtFadeoutRange * 0.01);

    if(MaxSectionsAllowedToUse >= SectionListSize)
    {
        log("MASSIVE PROBLEM IN DS9_BeamWeaponFX, number of beam sections we need to use is greater than array extent!");
        broadcastmessage("MASSIVE PROBLEM IN DS9_BeamWeaponFX, number of beam sections we need to use is greater than array extent!");
    }

    InitTextureAnimation();

    SectionAxisScale = vect(1.0, 1.0, 1.0);
    BeamSectionColorFilter = vect(1.0, 1.0, 1.0);
    TailParticleColorFilter = vect(1.0, 1.0, 1.0);

    WeaponTipRotation = Rotation;                               // DFWIIW: initially set weapon tip location, rotation & axesx incase
    WeaponTipLocation = Location;                               //         we were spawned by an NPC.
    GetAxes(Rotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);   //

    SpawnHeadSections();
    LockToTip();

    if(MuzzleFlashClass != None && MuzzleFlash == None)
        MuzzleFlash = Spawn(MuzzleFlashClass, MuzzleFlashOwner(),, location, rotation);

}

event Destroyed()
{
    local int i;

    for(i = 0; i < 128; i++)
        BeamSectionList[i] = NONE;

    Super.Destroyed();
}

function Actor MuzzleFlashOwner()
{
	return Owner;	// friendly ai will load in phaser
}

/*****************************************************************************
  FUNCTION      InitTextureAnimation
  DESCRIPTION:
  REVISIONS:    00-07-22 Simon  -started-
*****************************************************************************/
function InitTextureAnimation()
{
    local int i;

    for(i = 0; i < (MaxTextureCount - 1); i++)
    {
        TextureArray[i].AnimNext = TextureArray[i + 1];
        TextureArray[i].MinFrameRate = TextureRate;
        TextureArray[i].MaxFrameRate = TextureRate;
    }

    TextureArray[MaxTextureCount - 1].AnimNext = TextureArray[0];
    TextureArray[MaxTextureCount - 1].MinFrameRate = TextureRate;
    TextureArray[MaxTextureCount - 1].MaxFrameRate = TextureRate;

    MultiSkins[0] = TextureArray[0];
}

/*****************************************************************************
  FUNCTION      PlayFireSound
  REVISIONS:    00-05-6 Paul  -started-
*****************************************************************************/
function PlayFireSound()
{
	PlaySound(AudioFireBeam[Rand(2)], SLOT_None, 1.0,,,, TRUE);
    PlaySound(sound'Audio_PhaserBeamFireOverlay1', SLOT_None, 1.0,,,, TRUE);	
}

/*****************************************************************************
  FUNCTION      TickLoopSound
  REVISIONS:    00-08-31 Simon  -started-
*****************************************************************************/
function bool TickLoopSound(float DeltaTime, bool bBeamIsActive)
{
    return FALSE;
}

/*****************************************************************************
  FUNCTION      SpawnHeadSections
  DESCRIPTION:  spawns new beam sections at the "sharp end" of the beam to
                give the impression that the beam is moving outwards
  REVISIONS:    99-08-16 Simon  -started-
*****************************************************************************/
function SpawnHeadSections()
{
    local float NumSectionsThatShouldBeAlive;

    //
    // early bail check, if the beam intersects an actor we should not spawn any new sections at the "sharp end"
    //
    NumSectionsThatShouldBeAlive = HeadTime * HeadVelocity * OneOverSectionLength;

    if(NumSectionsThatShouldBeAlive < 1)
        NumSectionsThatShouldBeAlive = 1;

    while(BeamSectionIndexLast < MaxSectionsAllowedToUse &&
          BeamSectionIndexLast < NumSectionsThatShouldBeAlive)
    {
        BeamSectionList[BeamSectionIndexLast] = NewMultiMesh();
        BeamSectionList[BeamSectionIndexLast].Location = BeamOrigin + (BeamSectionIndexLast * BeamSectionAxesX);
        BeamSectionList[BeamSectionIndexLast].Rotation = BeamRotation;
        BeamSectionList[BeamSectionIndexLast].ScaleGlow = 1.0 - (BeamSectionIndexLast * RangeScaleGlowFactor);
        BeamSectionList[BeamSectionIndexLast].ColorFilter = BeamSectionColorFilter;
        BeamSectionIndexLast++;
    }

    if(NumSectionsThatShouldBeAlive == 1)
        BeamSectionList[BeamSectionIndexLast - 1].AxisScale.X = 0.0;    // looks odd but for the first frame we want new sections invisible until
}

/*****************************************************************************
  FUNCTION      SliceBeamAtActorIntersection
  DESCRIPTION:
  REVISIONS:    99-08-17 Simon  -started-
*****************************************************************************/
function BOOL SliceBeamAtActorIntersection(float DeltaTime)
{
    local vector LastImpactVector;
    local float LastImpactRangeSquared;
    local float RangedDamageModifier;
    local int i, IntersectionIndex;
    local DS9_Weapon ParentWeapon;
	local vector path, reflectPath, end, start, MomentumToTransfer;
	local bool bDoneTrace;
    local Pawn PawnInstigator;
    local CTVE_MultiMesh MM;
    local vector X, Y, Z, inVect, outVect;
    local vector RealLocation, BeamEndLocation;
    local actor ImpactDecal;
	local actor testOwner;
    local float IntersectionLength;
    local bool retval;

    //
    // early bail check ensures we don't perform trace if there's no beam
    //
    if(BeamSectionIndexLast == BeamSectionIndexFirst)
        return FALSE;

	UpdateBeamSections( DeltaTime );

    if(EndcapClass != None && HeadEndcap == None)
        HeadEndcap = Spawn(EndcapClass, self,, location, rotation);

    //
    // trace from the visible tail to the sharp end of the phaser beam
    //
	end = BeamSectionList[BeamSectionIndexLast - 1].Location + BeamSectionAxesX;
	start = BeamSectionList[BeamSectionIndexFirst].Location;

	bDoneTrace = False;

	while( !bDoneTrace ) // keep looping trace until we satisfy force field problem
	{
		HitActor = Trace( HitLocation, HitNormal, end, start, TRUE );

		if( HitActor == None )
			break;	// we have a proper trace

		ForceField = DS9_ForceField_Mover( HitActor );

		if( ForceField == None )
			break;	// we have a proper trace

		// if we are blocked handle reflection
		if( RealOwner != None )
			testOwner = RealOwner;
		else
			testOwner = Owner;

		if( testOwner == None || CTV_Weapon( testOwner ) == None || CTV_Weapon( testOwner ).PenetrateShield( ForceField.ModulationFrequency() ) == False )
		{
            if(InitialDamage != 0.0)        // don't want reflections for non weapons related beams
            {
    			// we have impacted a shield so spawn some fx
    			ForceField.ImpactFX( HitLocation, HitNormal * -1, true );

    			if( ForceField.bReflect && ReflectCount > 0 )	// reflect count reduces each reflection to prevent infinite reflections
    			{
    				reflectPath = BeamAxesX - 2 * ( BeamAxesX DOT HitNormal ) * HitNormal;
    				if( ReflectBeam == None )
    				{
    					ReflectBeam = Spawn(class'DS9_BeamWeaponReflected', CTV_Weapon( testOwner ),, HitLocation + HitNormal, Rotator( reflectPath ) );
    					
    					if( ReflectBeam != None )
    					{
    						ReflectBeam.ReflectCount = ReflectCount - 1;

    						// pass on the data so reflected beam will impact
    						ReflectBeam.EndcapClass			= EndcapClass;
    						ReflectBeam.MuzzleFlashClass	= MuzzleFlashClass;
    						ReflectBeam.ImpactHaloClass		= ImpactHaloClass;
    						ReflectBeam.BeamParticleClass	= BeamParticleClass;
                            ReflectBeam.OwnerHitForceField  = self;
    					}
    				}
    			}
            }

			bDoneTrace = True;
		}
		else
		{
			// we penetrated this shield so we extend the trace
			path = end - start;
			path /= VSize( path );
			start += path * 25;	// extend the trace a bit to get through the force field
		}
	}

    //
    // if we hit something, & if we really really hit it, go ahead & do the blast effects & cause some damage
    //
    if((HitActor != None) &&
       (HitActor.bProjTarget || (HitActor == Level) || (HitActor.bBlockActors && HitActor.bBlockPlayers)) &&
       ((Pawn(HitActor) == None) || Pawn(HitActor).AdjustHitLocation(HitLocation, Velocity)))
    {		
	    //
        // calc the distance between the beam's origin & the point at which it intersects something solid
        // NOTE: this length is from the base origin where the beam was most recently connected to the gun tip,
        //       it does NOT take the beam's current tail location into account.
        //
        IntersectionLength = vsize(HitLocation - BeamOrigin);

        //
        // calc how to modify the ammount of damage done based upon how far away from the beams origin the hit happened
        //
        if(IntersectionLength <= DamageBeginFadeoutRange)
            RangedDamageModifier = 1.0;
        else
            RangedDamageModifier = 1.0 - (((IntersectionLength - DamageBeginFadeoutRange) * RangedDamageFactor) / (FadeoutRange - DamageBeginFadeoutRange));

        //
        // this is kindof a hack to get around the problem where reflected beams were not able to hit the player (or whatever had
        // created the initial beam).  Were setting up the actor that's actually causing the damage (the weapon that owns us) based
        // upon whether we're the original beam or a reflected beam (reflected beams get their RealOwner setup when they are first
        // spawned)
        //
        if(RealOwner != None)
        {
            if(RealOwner.Isa('Pawn'))
                PawnInstigator = Pawn(RealOwner);
            else if( RealOwner.Owner != None )
                if(RealOwner.Owner.IsA('Pawn'))
                    PawnInstigator = Pawn(RealOwner.Owner);
        }
        else if( Owner != None )
        {
            if(Owner.Isa('Pawn'))
                PawnInstigator = Pawn(Owner);
            else if( Owner.Owner != None )
                if(Owner.Owner.IsA('Pawn'))
                    PawnInstigator = Pawn(Owner.Owner);
        }

        //
        // cause harm to the HitActor
        //
		if(InitialDamage != 0.0)	// don't bother for non weapon related beams
		{
			if(HitActor == PreviousHitActor)
			{
				//
				// we've done damage to this actor last frame
				//
				DamageDone += Damage * RangedDamageModifier * DeltaTime;
                MomentumToTransfer = vect(0.0, 0.0, 0.0);
			}
			else
			{
                DamageDone = InitialDamage * RangedDamageModifier * InitialDamageFactor;
                MomentumToTransfer = MomentumTransfer * BeamAxesX;
				InitialDamageFactor = 0.10;

				//
				// give the AI a chance to dodge (even though it's actually too late!)
				//
				if(Owner != None && Owner.IsA('DS9_Weapon'))
				{
					ParentWeapon = DS9_Weapon(Owner);
					ParentWeapon.InformAIOfImenentFire();
				}
			}

            if(HitActor != Level)
            {
//
// <Simon 00-10-13> Code meant to "shock" pawnai objects that get zapped by one of the continuous beam phasers
//
                if(DS9_PawnAI(HitActor) != NONE && bContinuousPhaserBurn)
                {
					WaitHarm -= DeltaTime;
					if( WaitHarm < 0 )
					{
						DS9_PawnAI(HitActor).PhaserBurn( MomentumToTransfer * 0.1, DamageDone, PawnInstigator );
						WaitHarm = 0.333;

						if(DamageDone >= 1.0)
							DamageDone -= int(DamageDone);
					}
				}
                else
				{
        			HitActor.TakeDamage(DamageDone,
	        							PawnInstigator,
		        						HitLocation,
			        					-MomentumToTransfer,
				        				'Disintigrated');

			        if(DamageDone >= 1.0)
						DamageDone -= int(DamageDone);
				}

                if(bExtendIntersectionLengthByTargetCollisionRadius)
                    IntersectionLength += HitActor.CollisionRadius;     // ensures the beam extends to the center of collision radius of the actor we
                                                                        // hit rather than stopping on the outside edge if its collision cylinder

    			if(HitActor != level.player &&
                   DisintigrationRate >= FRand() &&
                   HitActor.isa('pawn') &&
                   pawn(HitActor).health <= 0 &&
                   !HitActor.IsA('DS9_TurretController'))
                {
		    		Spawn(class'DS9_DisintigrationFX',HitActor);
                }
            }
            else
                DamageDone = 0.0;
		}


        PreviousHitActor = HitActor;

        //
        // create some impact particles
        //
        if(Level.bHighDetailMode)
        {
            if(BeamParticle == None)
                BeamParticle = Spawn(BeamParticleClass, self);

            inVect = vector(BeamRotation);
            outVect = inVect - 2 * ((inVect dot HitNormal) * HitNormal);    // calculate an orientation vector for the reflected particles velocity
            GetAxes(rotator(outVect), X, Y, Z);

    		if( BeamParticle != None )
    		{
    			for(i = 0; i < ImpactParticlesToCreateEachFrame; i++)
    			{
    				MM = BeamParticle.NewMultiMesh();

    				if( MM != None )
    				{
    					MM.Location = HitLocation+HitNormal;
    					MM.Velocity = X * FRand() * 200.0 + Y * (FRand() - 0.5) * 100.0 + Z * (FRand() - 0.5) * 100.0;

    					MM.Acceleration = vect(0.0, 0.0, -450.0);
    					MM.ScaleGlow = (FRand() * 0.20) + 0.50;
    					MM.DrawScale = (FRand() * 0.20) + 0.30;
    					MM.Lifespan = FRand() * 0.8 + 0.40;
    					MM.ColorFilter = TailParticleColorFilter;
    				}
    			}
    		}

            //
            // spawn impact decals & / or debris if necessary, ensures we don't spawn a decal too close to wherever the last one was created
            //
            if((ImpactDecalClass != None || ImpactDebrisClass != None) && ForceField == None && HitActor != None && HitActor == Level)
            {
                LastImpactVector = LastImpactDecalLocation - (HitLocation + HitNormal);
                LastImpactRangeSquared = LastImpactVector.X * LastImpactVector.X +
                                         LastImpactVector.Y * LastImpactVector.Y +
                                         LastImpactVector.Z * LastImpactVector.Z;

                if(LastImpactRangeSquared > MinImpactDecalSpacingSquared)
                {
                    LastImpactDecalLocation = HitLocation+HitNormal;

                    if(ImpactDecalClass != None && DS9_ForceField_Mover( HitActor ) == None )
    				    SpawnDecal( LastImpactDecalLocation, Rotator(HitNormal), ImpactDecalClass.default.Skin, ImpactDecalClass.default.DrawScale ); // New Decal Code

                    if(ImpactDebrisClass != None)
    					Spawn(ImpactDebrisClass, self,, LastImpactDecalLocation, Rotator(HitNormal));
                }
            }
        }

        //
        // handle creation of & subsequent position / rotation updates for the ImpactHalo
        //
        if(ImpactHaloClass != None && HitActor != None)
        {
            if(ImpactHalo == None)
                ImpactHalo = Spawn(ImpactHaloClass, self);

			if( ImpactHalo != None )
			{
				ImpactHalo.SetLocation(HitLocation + HitNormal);
				ImpactHalo.SetRotation(Rotator(HitNormal));
				ImpactHalo.GotoState('FadeIn');
			}
		}

        //
        // delete any sections that exist PAST the intersecting section
        //
        IntersectionIndex = IntersectionLength * OneOverSectionLength;

        while(BeamSectionIndexLast > IntersectionIndex + 1)
        {
            BeamSectionIndexLast--;
            BeamSectionList[BeamSectionIndexLast].Delete();
        }

        //
        // set the length of the last section so it perfectly intersects the HitActor
        //
        LastSectionRemainder = IntersectionLength * OneOverSectionLength;
        LastSectionRemainder = LastSectionRemainder - int(LastSectionRemainder);
        BeamSectionList[BeamSectionIndexLast - 1].AxisScale.X = LastSectionRemainder * SectionAxisScale.X;

        //
        // the beam length may have changed, update the current HeadTime to reflect the new length
        //
        HeadTime = (((BeamSectionIndexLast - 1) * SectionLength) / HeadVelocity) - (((1.0 - (LastSectionRemainder - 1)) * SectionLength) / HeadVelocity);

        BeamEndLocation = HitLocation;

        //
        //
        //
        if(HeadEndcap != None)
        {
            HeadEndcap.SetLocation(HitLocation);
            HeadEndcap.SetRotation(BeamRotation);
        }

        retval = TRUE;
    }
    else
    {
        //
        // we didn't hit anything this time around
        //
        if(ImpactHalo != None)  ImpactHalo.GoToState('FadeOut');

        BeamEndLocation = BeamSectionList[BeamSectionIndexLast - 1].Location + BeamSectionAxesX * BeamSectionList[BeamSectionIndexLast - 1].AxisScale.X;

        //
        //
        //
        if(HeadEndcap != None)
        {
            HeadEndcap.SetLocation(BeamEndLocation);
            HeadEndcap.SetRotation(BeamRotation);
        }

        retval = FALSE;
    }

    if(DummySoundRadius > 0.0 && NextMakeADummySoundTime < Level.TimeSeconds)
    {
        RealLocation = Location;
        SetLocation(BeamEndLocation);
        PlayDummySound(1.0, DummySoundRadius);
        SetLocation(RealLocation);
        NextMakeADummySoundTime = Level.TimeSeconds + 0.1;
    }

    return retval;
}

/*****************************************************************************
  FUNCTION:     CalcWeaponTipRotationAndLocation
  DESCRIPTION:
  REVISIONS:    99-08-18 Simon  -started-
*****************************************************************************/
function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local rotator	dummyrot;
    local vector	WeaponAxesY, WeaponAxesZ;
	local float		SpeedScalar;
    local CTV_AIPawn Friendly;
    local actor Phaser;

    //
    // bail checks
    //	
    if(Owner == None)
        return;

    //
    //
    //
    Friendly = CTV_AIPawn(Owner);
    if(Friendly != NONE)
    {
        Phaser = Friendly.Phaser;

        if(Phaser != NONE)
			Phaser.C3DGetAttachPtCoords( 'FirePoint', WeaponTipLocation, dummyrot );
        else
            Owner.C3DGetAttachPtCoords('GunTip', WeaponTipLocation, dummyrot);

        return;
    }

    //
    //
    //
//    if(Owner.IsA('CTV_AiPawn'))
//    {
//        Owner.C3DGetAttachPtCoords('GunTip', WeaponTipLocation, dummyrot);
//        return;
//    }

    if(Owner.Owner != Level.Player || Owner.Owner == None )
	{
		// cinematic fire
		if( Owner.IsA( 'CTV_Weapon' ) )
		{
			if ( !Owner.bDeleteMe )
			{
				CTV_Weapon(Owner).C3DGetAttachPtCoords( 'FirePoint', WeaponTipLocation, dummyrot );
				SetLocation( WeaponTipLocation );
	
				if( CutSceneTarget != None )
					WeaponTipRotation = Rotator( CutSceneTarget.Location - WeaponTipLocation );
				else
					WeaponTipRotation = Owner.Rotation;
	
				GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
			}
			return;
		}
	}

    //
    // update the gun tip location & rotation
    //	
    if( Level.Player.Weapon != None )
		Level.Player.GetWeaponTipData( 0.0, WeaponTipLocation, WeaponTipRotation );

	GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);

    SetLocation(WeaponTipLocation);
}


/*****************************************************************************
  FUNCTION:     LockToTip
  DESCRIPTION:  The beam locks to the tip of the phaser until it's fully grown
                & starts flying
  REVISIONS:    99-08-16 Simon  -started-
*****************************************************************************/
function LockToTip()
{
    BeamOrigin       = WeaponTipLocation;
    BeamRotation     = WeaponTipRotation;
    BeamAxesX        = WeaponAxesX;
    BeamSectionAxesX = SectionLength * WeaponAxesX;

    if(ImpactHalo != None) ImpactHalo.SetRotation(BeamRotation);
}

/*****************************************************************************
  FUNCTION      KillEverythingNicely
  DESCRIPTION:  End the whole effect as quickly as possible whilst still
                looking nice
  REVISIONS:    99-11-16 Simon  -started-
*****************************************************************************/
function KillEverythingNicely()
{
    if(HeadEndcap != None)
        HeadEndcap.Destroy();

	if(ReflectBeam != None )
	   ReflectBeam.GotoState('OwnerStoppedFiring');

    GoToState('DyingButGottaWaitForExternalEffectsToDieFirst');
}

/*****************************************************************************
  STATE:        FlyingOut
  DESCRIPTION:
  REVISIONS:    99-08-13 Simon  -started-
*****************************************************************************/
auto state FlyingOut
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-03-23 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        if(AudioBeam != None)
            PlaySound(AudioBeam, SLOT_Talk, 0.8,,,, TRUE);
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  locks the beam to the tip of the gun for a while
      REVISIONS:    99-08-16 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local DS9_Weapon WeaponOwner;
        local vector temploc;

        AliveTime += DeltaTime;
        HeadTime += DeltaTime;

        TickLoopSound(DeltaTime, TRUE);

		CalcWeaponTipRotationAndLocation(DeltaTime);
	    LockToTip();
        SpawnHeadSections();
        SliceBeamAtActorIntersection(DeltaTime);

        //
        // should we still be firing?
        //
		if(ReflectCount == Default.ReflectCount && Owner != None) // if we're not reflected & we still have an owner
		{
		    if(Owner.IsA('DS9_Weapon'))
			{
				WeaponOwner = DS9_Weapon(Owner);

				if(!bCheckAlternateFireState)
					if(!WeaponOwner.bStillFiring)
				    {
					    GoToState('OwnerStoppedFiring');
    			        return;
					}
			}
            else
    		    if(Owner.IsA('CTV_AiPawn') && bAiPawnOwnerControlsStoppedFiring == FALSE  && Level.TimeSeconds > AutoStopFireTimeForAiPawn)
    			{
			        GoToState('OwnerStoppedFiring');
		            return;
    			}
        }

        if(Owner == NONE)   // <Simon 11-03-00> Added to prevent "beam in space" problem Richard noticed when a Bajoran dude got killed.
		{
		    GoToState('OwnerStoppedFiring');
		    return;
		}
    }
}

/*****************************************************************************
  STATE:        OwnerStoppedFiring
  DESCRIPTION:  when our owner has stopped firing, this state is exectued so
                remaining phaser sections will move forwards "into" whatever
                they hit & the beam will fade out
  REVISIONS:    99-08-13 Simon  -started-
                99-11-16 Simon  Changed name since the tail doesn't always
                                catchup anymore
*****************************************************************************/
state OwnerStoppedFiring
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-03-23 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        //
        //
        //
        SetPhysics(PHYS_None);

        //
        // looks kinda funky modifying HeadTime like this, but it ensures we don't
        // get wierd length aliasing problems (where the tip could catchup the sharp
        // end of the beam) by locking HeadTime & TailTime into sync
        //
        HeadTime = (BeamSectionIndexLast * SectionLength) / HeadVelocity;
        TailTime = 0.0;

        if(AudioBeam != None)
            PlaySound(AudioStopLoop, SLOT_Talk, 1.0,,,, TRUE);   // force the beam sound to stop looping

        if(MuzzleFlash != None)
            MuzzleFlash.GoToState('FadeOut');

        //
        // if TailVelocity is zero it signifies that the tail never catches up, the
        // whole beam will fade out in one go so lets create a whole line of particles,
        // otherwise the tail should move forwards 'into' whatever the beam hit
        //
        //
        if(TailVelocity < 1.0)
            GotoState('OwnerStoppedFiringTailStationary');
        else
            GotoState('OwnerStoppedFiringTailCatchup');

    }
}

/*****************************************************************************
  STATE:        OwnerStoppedFiringTailCatchup
  DESCRIPTION:  when our owner has stopped firing, this state is exectued so
                remaining phaser sections will move forwards "into" whatever
                they hit & the beam will fade out
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
state OwnerStoppedFiringTailCatchup
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-07-28 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        //
        //
        //
        SetPhysics(PHYS_None);
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-08-16 Simon  -started-
                    99-11-16 Simon  Sections now fadeout over time.
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local float RemainingScaleGlow;
        local float FadeFactor;
        local int i;

        AliveTime += DeltaTime;
        HeadTime += DeltaTime;
        TailTime += DeltaTime;

        TrailingParticleTime += DeltaTime;

        TickLoopSound(DeltaTime, TRUE);

        SpawnHeadSections();
        SliceBeamAtActorIntersection(DeltaTime);
        DestroyTailSections();

        //
        // fade the endcap visual FX out
        //
        if(HeadEndcap != None)
            HeadEndcap.ScaleGlow -= DeltaTime * 1.75;

        //
        // if the tail caught the head up we're out'a here
        //
        if(BeamSectionIndexFirst >= BeamSectionIndexLast)
            KillEverythingNicely();
    }

    /*****************************************************************************
      FUNCTION      DestroyTailSections
      DESCRIPTION:  destroys beam sections at the tail end of the beam to give the
                    impression that the tail end is moving outwards
      REVISIONS:    99-08-17 Simon  -started-
    *****************************************************************************/
    function DestroyTailSections()
    {
        local CTVE_MultiMesh MM;
        local float NumOfSectionsToDestroy, DestroyAllSectionsUpTo;
        local int i;
        local vector PhaserParticleVelocity;
        local vector BeamAxesXLengthDestroyed, TailOrigin;

        //
        // calc how many sections to destroy (if any)
        //
        DestroyAllSectionsUpTo = TailTime * TailVelocity * OneOverSectionLength;
        NumOfSectionsToDestroy = DestroyAllSectionsUpTo - BeamSectionIndexFirst;

        //
        // bail out if we're not gonna destroy any sections this time around
        //
        if(NumOfSectionsToDestroy <= 0)
            return;

        //
        // create particle effects along the length of sections we're gonna destroy
        //
        if(Level.bHighDetailMode)
        {
            if(BeamParticle == None)
                BeamParticle = Spawn(BeamParticleClass, self);

            TailOrigin = BeamOrigin + ((BeamSectionIndexFirst * SectionLength) * BeamAxesX);
            BeamAxesXLengthDestroyed = BeamAxesX * NumOfSectionsToDestroy * SectionLength;

            for(i = float(int(NumOfSectionsToDestroy * SectionLength)) * 0.03; i > 0; i--)	// DS9-on-469e: written out as the original compiler built it (469e's UCC picks the other operator)
            {
                MM = BeamParticle.NewMultiMesh();
                MM.Location = TailOrigin + BeamAxesXLengthDestroyed * Frand() + VRand();
                MM.Velocity = BeamAxesX * TailParticleVelocity;
                MM.Acceleration = vect(0.0, 0.0, 0.0);
                MM.ScaleGlow = (FRand() * 0.20) + 0.50;
                MM.DrawScale = (FRand() * 0.20) + 0.30;
                MM.Lifespan = FRand() * 0.3 + 0.40;
                MM.ColorFilter = TailParticleColorFilter;
            }
        }

        //
        // walk the sections we want to destroy
        //
        while(BeamSectionIndexFirst < MaxSectionsAllowedToUse &&
              BeamSectionIndexFirst < BeamSectionIndexLast &&
              BeamSectionIndexFirst < DestroyAllSectionsUpTo)
        {
            BeamSectionList[BeamSectionIndexFirst].Delete();
            BeamSectionIndexFirst++;
        }
    }
}

/*****************************************************************************
  STATE:        OwnerStoppedFiringTailStationary
  DESCRIPTION:  when our owner has stopped firing, this state is exectued so
                remaining phaser sections will fade out over time & leave a
                dissipating trail of particles
  REVISIONS:    00-03-23 Simon  -started-
*****************************************************************************/
state OwnerStoppedFiringTailStationary
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:  Creates a bunch of fading particles along the beams length
      REVISIONS:    00-03-23 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        local CTVE_MultiMesh MM;
        local int i;
        local vector TailOrigin, BeamAxesXLength;
        local float CreateLength;

        //
        //
        //
        SetPhysics(PHYS_None);

        CreateLength = (HeadTime * HeadVelocity) - (TailTime * TailVelocity);

        if(BeamParticle == None)
            BeamParticle = Spawn(BeamParticleClass, self);

        TailOrigin = BeamOrigin + ((TailTime * TailVelocity) * BeamAxesX);
        BeamAxesXLength = BeamAxesX * CreateLength;

        if(Level.bHighDetailMode)
        {
            for(i = (BeamSectionIndexLast - BeamSectionIndexFirst) * 3.0; i > 0; i--)
            {
                MM = BeamParticle.NewMultiMesh();
                MM.Location = TailOrigin + BeamAxesXLength * Frand() + VRand();
                MM.Velocity = BeamAxesX * TailParticleVelocity;
                MM.Acceleration = vect(0.0, 0.0, 0.0);
                MM.ScaleGlow = (FRand() * 0.20) + 0.50;
                MM.DrawScale = (FRand() * 0.20) + 0.30;
                MM.Lifespan = FRand() * 0.3 + 0.40;
                MM.ColorFilter = TailParticleColorFilter;
            }
        }
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-08-16 Simon  -started-
                    99-11-16 Simon  Sections now fadeout over time.
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        local float RemainingScaleGlow;
        local float FadeFactor;
        local int i;

        AliveTime += DeltaTime;
        HeadTime += DeltaTime;
        TailTime += DeltaTime;

        TrailingParticleTime += DeltaTime;

        TickLoopSound(DeltaTime, FALSE);

        CalcWeaponTipRotationAndLocation(DeltaTime);
        SpawnHeadSections();
        SliceBeamAtActorIntersection(DeltaTime);

        //
        // fade the endcap visual FX out
        //
        if(HeadEndcap != None)
            HeadEndcap.ScaleGlow -= DeltaTime * 1.75;

        //
        // fade the beam out
        //
        RemainingScaleGlow = 0.0;
        for(i = BeamSectionIndexFirst; i < BeamSectionIndexLast; i++)
        {
            FadeFactor  = (((MaxSectionsAllowedToUse - i) * 3.0) / MaxSectionsAllowedToUse) * 4.0;
            FadeFactor *= ((1.0 - (i * RangeScaleGlowFactor)));
            BeamSectionList[i].ScaleGlow -= DeltaTime * FadeFactor;

            if(BeamSectionList[i].ScaleGlow < 0.0)
                BeamSectionList[i].ScaleGlow = 0.0;

            RemainingScaleGlow += BeamSectionList[i].ScaleGlow;
        }

        if(RemainingScaleGlow < 0.001)
            KillEverythingNicely();
    }
}

/*****************************************************************************
  STATE:        DyingButGottaWaitForExternalEffectsToDieFirst
  DESCRIPTION:
  REVISIONS:    99-08-13 Simon  -started-
*****************************************************************************/
state DyingButGottaWaitForExternalEffectsToDieFirst
{
    /*****************************************************************************
      FUNCTION:     BeginState
      DESCRIPTION:
      REVISIONS:    00-07-28 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        //
        //
        //
        SetPhysics(PHYS_None);
    }

    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:  locks the beam to the tip of the gun for a while
      REVISIONS:    99-08-18 Simon -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        AliveTime += DeltaTime;
        CalcWeaponTipRotationAndLocation(DeltaTime);

        if((MuzzleFlash == None || MuzzleFlash.bDeleteMe) &&
           (ImpactHalo  == None || ImpactHalo.bDeleteMe) &&
           !TickLoopSound(DeltaTime, FALSE))
        {
            if(BeamParticle == None || BeamParticle.MultiMesh == None || BeamParticle.MultiMesh.GetFirst() == None)
            {
                Destroy();
            }
        }
    }

Begin:

    DrawType = DT_None;
    if(MuzzleFlash != None) MuzzleFlash.GoToState('FadeOut');
    if(ImpactHalo != None)  ImpactHalo.GoToState('FadeOut');
}

//
// initial defaults
//
