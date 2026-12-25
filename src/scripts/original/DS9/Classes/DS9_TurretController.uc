/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TurretController
*
*  Author        Simon Hallam
*
*  Date          99-07-23
*
*  Portability   Platform dependent (unreal)
*
*  Description   Control logic for a turret gun, the whole gun will consist of a
*                single DS9_TurretGunController & two DS9_TurretGunPiece's
*********************************************************************************/
class DS9_TurretController expands pawn;

//  \/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/
//  Instructions for placing & tuning turrets:
//  /\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\/\
//
//  Revision history:  <Simon 00-03-07> First pass turret documentation.
//                     <Simon 00-03-11> Added: DelayBetweenShotsInSeconds
//                                             MinDelayBetweenShotBatchesInSeconds
//                                             MaxDelayBetweenShotBatchesInSeconds
//                                             ProjectileDamage
//                                             ProjectileSplashRadius
//                                             MinPitchMovementRangeInDegrees
//                                             MinYawMovementRangeInDegrees
//                                             bUseMaxYawForMinYawToo
//                                             bUseMaxPitchForMinPitchToo
//                     <Simon 00-04-06> Fixed some really annoyingly stupid bugs that crept in as a result of rushing to get the
//                                      last batch of tweaky params in for LD's.  DFWIIW.
//                     <Simon 00-05--7> Had to ignore previous DFWIIW because there were still a couple of cases in the rotation
//                                      code which weren't accounted for.  Finally (thankfully) I'm using a base relative coordinate
//                                      system to handle deciding which is the appropriate direction to turn to get to a target
//                                      orientation.  I took out the seperate angle constraint system & incorporated a much simpler
//                                      version into the core routine which decides which direction to turn to point at the target.
//                                      This time it really does work, so DFWIIW.
//
//  General Notes:                         To use a turret object, only place the objects derived from DS9_TurretGunController
//                                         which can be found derived from pawn, eg:
//
//                                         actor -> pawn -> DS9_TurretGunController -> DS9_ArduriaTurretCeiling
//
//                                         There are other turret helper classes you might find somewhere below decoration,
//                                         but it would not be a wise move to use any of them them alone, the ones derived
//                                         from DS9_TurretGunController know all about their 'babies' & despite you not being
//                                         able to see either the rotating turret part or gun head within UnrealEd, rest assured
//                                         that the associated controller will ensure that all parts of the weapon of your chosen
//                                         destruction will be there when really needed (ie, during gameplay).
//
//  bDormantUntilTriggered:                If set TRUE the turret is in totally inactive until recieving a TRIGGER,
//                                         at which time it'll go into SearchForATarget mode.
//                                         If set FALSE the turret starts out in SearchForATargetMode ass soon as
//                                         the level loads up.
//
//  bCanHearUnauthorizedWeaponsFire:       If set TRUE the turret will respond to a players unauthorized weapons fire
//                                         within the MaxAttackRange of the turret.
//                                         If set FALSE the turret totally ignores all external sound events.
//
//  bCreateSparkParticlesWhenDamaged:      If set TRUE the turret genings to throw off sparking particle effects as
//                                         it becomes more & more damaged. <Simon 00-03-07> NOTE: the effect is lame right now
//                                         If set FALSE ther won't be any sparking particles created.
//
//  HateClass:                             Turrets ALWAYS prefer to shoot at players, but if a player is not within
//                                         visible or audiable range & it can see a class of the type specified, it'll
//                                         shoot the ass right off it.
//                                         If set to NONE the turret will only ever shoot at players.
//
//  Health:                                Kinda obvious really, the initial amount of health a turret has, when this
//                                         reaches zero the gun explodes leaving a sparking scorched shell of a gun.
//                                         NOTE: the large outdoor Ardurian turrets are invinsible, they NEVER take
//                                               any damage (per DanM instruction 00-03-07).
//
//  LowHealthMalfunctionThreshold:         Once the turrets health is reduced below this value the turret will begin to
//                                         "spaz out" every time it it hit.  As the threshold is crossed the amount of
//                                         time spent in spaz mode will initially be about 0.2 seconds, this increases
//                                         with each hit reaching a maximum of 4.0 seconds of wild spaz shooting just
//                                         before the gun explodes.
//
//  TrackingPitchVelocityInDegrees:        Value represents the maximum number of degrees the turret can pitch in one
//                                         second.
//
//  TrackingYawVelocityInDegrees:          Value represents the maximum number of degrees the turret can yaw in one
//                                         second.
//
//  MaxPitchMovementRangeInDegrees:        How far the gun can pitch up or down in degrees, for a total maximum travel
//                                         of 180 degrees set this value to 90.0
//                                         <Simon 99-03-11> NOTE: See bUseMaxPitchForMinYawToo &
//                                                                MinPitchMovementRangeInDegrees below
//
//  MaxYawMovementRangeInDegrees           How far the gun can yaw left & right in degrees, for total maximum travel of
//                                         60 degrees set this value to 30.0
//                                         <Simon 99-03-11> NOTE: See bUseMaxYawForMinYawToo &
//                                                                MinYawMovementRangeInDegrees below
//
//  MaxAttackRange:                        We don't try to fire at any object outside this range which is in UNREAL UNITS
//
//  MaxCameraFieldOfViewInDegrees:         The angle of the cameras field of view (FOV) in degrees.  For a FOV of
//                                         45 degrees set this value to 22.5
//
//  CoolDownPeriodAfterTargetLost:         Once a target moves out of the FOV or the turret heard unauthorized weapons
//                                         fire but couldn't see who instigated it, the turret will continue looking in
//                                         the same direction for this many seconds.  If a valid target passes the FOV
//                                         during that time the turret will instantly begin to fire at it, if the time passes
//                                         without a valid target becoming visible the turret switches to SearchForATarget
//                                         mode.
//
//  MinTargetAlignmentBeforeFireInDegrees: The gun doesn't have to be perfectly in line with it's current target to fire,
//                                         increase this value to allow some "leeway" in the firing accuracy & also to ensure
//                                         the gun stays busy firing as it's tracking rather than waiting for the target to
//                                         stop so the turret can get a perfect lock on it.  For a leeway of 20 degrees set
//                                         value to 10.0
//
//  SearchForTargetYawFactorList:          These values define the search pattern the turret will follow when in SearchForATarget
//  SearchForTargetPitchFactorList:        mode.  I've been here way too many hours to begin to know how to describe how to use
//  SearchForTargetNextIndexList:          them right now, but I'll write 'em up after I've got some sleep.
//  SearchForTargetDelayList:              <Simon 00-03-07> !!!WRITE SOME REAL INSTRUCTIONS HERE!!!
//
//  DelayBetweenShotsInSeconds:            The number of seconds the gun will wait between shots in a single batch.
//
//  MinDelayBetweenShotBatchesInSeconds:         The number of shots in a batch is chosen randomly, these values determine the minimum
//  MaxDelayBetweenShotBatchesInSeconds:         & maximum reload wait time wetween batches.
//
//  ProjectileDamage:                      The number of units of damage done at the center of the damage area where a projectile
//                                         hits.
//
//  ProjectileSplashRadius:                The splash damage radius within which objects will take damage when a projectile hits.
//
//  bUseMaxYawForMinYawToo:                Set TRUE to use the old Min / Max Pitch & Yaw Movement RangeInDegrees method where the
//  bUseMaxPitchForMinPitchToo:            Max values are mirrored to get the Min values.  Set FALSE to allow independant setting
//                                         of the Min & Max variables.
//                                         NOTE: default is set TRUE for these to remain compatible with previously placed turrets
//
//  MinPitchMovementRangeInDegrees         How far the gun can Pitch up in degrees.
//
//  MinYawMovementRangeInDegrees           How far the gun can yaw left in degrees.
//


//
// import the audio resources we need
//
#exec AUDIO IMPORT NAME=Audio_GunEcho FILE=sounds\turret_sml_echo2.wav

//
// UnrealEd editable variables
//
var(TurretSpecial)      bool bDormantUntilTriggered;                       // if TRUE we'll sit here like a dumbass until we recieve a trigger event
var(TurretSpecial)      bool bCanHearUnauthorizedWeaponsFire;              // if TRUE we'll respond to unauthorized weapons fire
var(TurretSpecial)      bool bCreateSparkParticlesWhenDamaged;             // if TRUE we'll create spark particles when we're seriously hurt
var(TurretSpecial)      bool bShouldAlwaysTargetKira;                      // Set FALSE if we should only target Kira when she's acting "aggressive"
var(TurretSpecial)      class<actor> HateClass;                            // we prefer to shoot players but we'll also shoot any classes of this type we see
var(TurretSpecial)      float LowHealthMalfunctionThreshold;               // turrets begin to malfunction when their health gets below this value (gets progressively worse)
var(TurretSpecial)      float CoolDownPeriodAfterTargetLost;               // Once a target moves out of the FOV or we heard something but couldn't see what caused it, we'll continue looking in that same direction for CoolDownPeriodAfterTargetLost seconds

var(TurretTurnSpeeds)   float TrackingPitchVelocityInDegrees;              // how fast the gun pitches to track a target
var(TurretTurnSpeeds)   float TrackingYawVelocityInDegrees;                // how fast the gun yaws to track a target
var(TurretTurnSpeeds)   float SearchTrackingPitchVelocityInDegrees;        // how fast the gun pitches to track a target when in search mode
var(TurretTurnSpeeds)   float SearchTrackingYawVelocityInDegrees;          // how fast the gun yaws to track a target when in search mode

var(TurretTurnLimits)   float MinPitchMovementRangeInDegrees;              // gun can only pitch from - this angle...
var(TurretTurnLimits)   float MaxPitchMovementRangeInDegrees;              //                   ...to + this angle
var(TurretTurnLimits)   float MinYawMovementRangeInDegrees;                // gun can only yaw from - this angle...
var(TurretTurnLimits)   float MaxYawMovementRangeInDegrees;                //                 ...to + this angle

var(TurretTurnLimits)   bool bUseMaxYawForMinYawToo;                       // backwards compatability because we added the MinXXXXMovementRangeInDegrees values
var(TurretTurnLimits)   bool bUseMaxPitchForMinPitchToo;                   // after a bunch of turrets had already been placed in levels

var(TurretSearching)    float SearchForTargetYawFactorList[16];            //
var(TurretSearching)    float SearchForTargetPitchFactorList[16];          //
var(TurretSearching)    int SearchForTargetNextIndexList[16];              //
var(TurretSearching)    int SearchForTargetDelayList[16];                  //

var(TurretAudio)        float MoveSoundVol;							       // gear moving sound
var(TurretAudio)        float MoveSoundRad;							       // how far you hear it.
var(TurretAudio)        float AudioCoolServoSnippets_vol1;			       // the clicking sound
var(TurretAudio)        float AudioCoolServoSnippets_vol2;

var(TurretGunFiring)    float DelayBeforeFiringFirstShotInSeconds;         //
var(TurretGunFiring)    float DelayBetweenShotsInSeconds;                  //
var(TurretGunFiring)    float MinDelayBetweenShotBatchesInSeconds;         //
var(TurretGunFiring)    float MaxDelayBetweenShotBatchesInSeconds;         //
var(TurretGunFiring)    float MaxAttackRange;                              // Max Range to target enemy
var(TurretGunFiring)    float MaxCameraFieldOfViewInDegrees;               // camera can only see objects within +/- this angle
var(TurretGunFiring)    float MinTargetAlignmentBeforeFireInDegrees;       // gun will fire if target is within +/- this angle
var(TurretGunFiring)    float ProjectileDamage;                            //
var(TurretGunFiring)    float ProjectileSpeedInitial;                      // spawned projectiles initial speed
var(TurretGunFiring)    float ProjectileSpeedMax;                          // spawned projectiles maximum speed
var(TurretGunFiring)    float ProjectileAcceleration;                      // spawned projectiles acceleration
var(TurretGunFiring)    float ProjectileSplashRadius;                      //

var(TurretTrigger)      bool  bTriggerEventAfterSeeingTarget;                         // whether we should trigger objects with matching event tags after targeting something
var(TurretTrigger)      bool  bTriggerEventAfterBeingAttacked;                        // whether we should trigger objects with matching event tags after we've been damaged by something
var(TurretTrigger)      float DelayBeforeTriggeringEventAfterSeeingTargetInSeconds;   // length of time we wait after finding something until we actually trigger the alarm
var(TurretTrigger)      bool  bAskClosePawnAIForHelp;                                 // whether we alert any local PawnAI's to the players wherabouts
var(TurretTrigger)      float AskClosePawnAIForHelpRadius;                            // radius within which we'll notify PawnAI's that we've seen the player
var(TurretTrigger)      bool  bTriggerEventWhenForgettingAboutTarget;
var(TurretTrigger)      bool  bTriggerEventWhenDestroyed;
var(TurretTrigger)      bool  bTriggerEventWhenAttackedIfSearchingForTarget;

//
// variables this class sets up & manages itself (we'd make 'em private if we could)
//
var  vector EndOfGunMuzzleOffset;                   // children should set this offset vector to the tip of the gun
var  DS9_TurretPiece Turret;                        // our turret child
var  DS9_TurretPiece Gun;                           // our gun child
var  actor TargetWeHopeReturns;                     // waiting to see if this target returns (only !None when in WaitForTargetToReturn state)
var  actor PrevTarget;                              // the previous object we were tracking
var  actor Target;                                  // the object we're currently tracking & gonna fire at
var  vector TargetLocation;                         // last known target point on the enemy
var  vector EndOfGunMuzzleLocation;                 // current position of the end of the gun muzzle
var  float CosMaxCameraFieldOfView;                 // cosine of MaxFieldOfViewInDegrees
var  float MinTargetAlignmentBeforeFire;            // MinTargetAlignmentBeforeFireInDegrees converted into unreal rotation units
var  float NextOkayToFireTime;
var  int ShotsLeftInRound;
var  sound  AudioGunEcho;
var  int SearchForTargetIndex;
var  float MaxPitch, MinPitch;
var  float MaxYaw, MinYaw;
var  rotator RotationToTarget, RotationDeltaToTarget;
var  vector GunVectorToTarget;
var  float FlailSpazFactor;
var  float EndFlailSpazTime;
var  CTVE_Particle WhiteParticleBase;
var  Mesh BaseBustedMesh, TurretBustedMesh;
var  Texture BaseBustedTexture, TurretBustedTexture;
var  vector SparkParticleCreateLocation;
var  float GunExplodedTimeSeconds;
var  float TrackingYawVelocity, TrackingPitchVelocity;
var  vector GunAxesX, GunAxesY, GunAxesZ;
var  vector GunRootLocation, GunRootOffset;
var  actor MatchingTagActor;
var  bool bThePlayerIsABadPerson;                   // mainly for CardKira, ensures that once we've targeted the player we'll always do so, even if they are not acting suspiciously
var  float NextCheckFOVTime;

var  class<Actor> ExplosionClass;                   // class that gets used when we're destroyed

var  bool bGoBackToBeingDormant;

//
// variables added by Paul Im
//
var  vector HitLocationProj	;		// used to reduce overdrow
var  float	SumxyzAbs;

/*****************************************************************************
  FUNCTION      PostBeginPlay
  DESCRIPTION:  secondary constructor, called as the level starts up, we
                expect derived classes to have spawned turret & gun objects
                for us in their PostBeginPlay() by his time
  REVISIONS:    99-07-16 Simon  -started-
                00-04-06 Simon  Bugfixes, just what in heck was I thinking?!?!
                                Found several problems with calculation of
                                MinYaw & MaxYaw which were totally screwing up
                                the yaw sweeping search & target tracking
                                constraints.
*****************************************************************************/
function PostBeginPlay()
{
    //
    // general init stuff
    //
	TricorderName = "";

    Super.PostBeginPlay();

	AudioCoolServoSnippets_vol1 = (MoveSoundVol/70);
	AudioCoolServoSnippets_vol2 = (MoveSoundVol/70) - (40/70);

	Turret.AudioCoolServoSnippets_vol1 = AudioCoolServoSnippets_vol1;		
	Turret.AudioCoolServoSnippets_vol2 = AudioCoolServoSnippets_vol2;
	Turret.SoundVolume = MoveSoundVol;
	Turret.SoundRadius = MoveSoundRad;

	Gun.AudioCoolServoSnippets_vol1 = AudioCoolServoSnippets_vol1;		
	Gun.AudioCoolServoSnippets_vol2 = AudioCoolServoSnippets_vol2;
	Gun.SoundVolume = MoveSoundVol;
	Gun.SoundRadius = MoveSoundRad;

    CosMaxCameraFieldOfView = cos(MaxCameraFieldOfViewInDegrees * 0.017453292);         // const converts degrees into radians
    MinTargetAlignmentBeforeFire = MinTargetAlignmentBeforeFireInDegrees * 182.0444444; // const converts degrees into unreal rotation units

    if(bUseMaxYawForMinYawToo)
        MinYaw = MaxYawMovementRangeInDegrees * -182.0444444;                           // const converts degrees into unreal rotation units
    else
        MinYaw = MinYawMovementRangeInDegrees * -182.0444444;                           // const converts degrees into unreal rotation units

    MaxYaw = MaxYawMovementRangeInDegrees * 182.0444444;                                // const converts degrees into unreal rotation units

    if(bUseMaxPitchForMinPitchToo)
        MinPitch = -MaxPitchMovementRangeInDegrees * 182.0444444;                       // const converts degrees into unreal rotation units
    else
        MinPitch = -MinPitchMovementRangeInDegrees * 182.0444444;                       // const converts degrees into unreal rotation units

    MaxPitch = MaxPitchMovementRangeInDegrees * 182.0444444;                            // const converts degrees into unreal rotation units

    SparkParticleCreateLocation = Location;
    SparkParticleCreateLocation.Z += 16.0;

    ShotsLeftInRound = -1;
}

//--------------------------
function UpdateHeadPosition( optional bool bForceUseBone )
//--------------------------
{
}

/*****************************************************************************
  FUNCTION      Trigger
  DESCRIPTION:
  REVISIONS:    Paul Im  -started-
*****************************************************************************/
function Trigger(actor Other, pawn EventInstigator)
{
	bDormantUntilTriggered = True;	
    GoToState('Dormant');	
}

/*****************************************************************************
  FUNCTION      SetTarget
  DESCRIPTION:
  REVISIONS:    00-04-06 Simon  -started-
*****************************************************************************/
function SetTarget(actor NewTarget)
{
    if(NewTarget != NONE &&
       NewTarget != Target &&
       !self.IsInState('DeadButBaseAndTurretStillDisplayed') &&
       !self.IsInState('Dormant'))
    {
        Target = NewTarget;
        TargetLocation = Target.Location;
        GotoState('LookTowardsTarget');
    }
}

/*****************************************************************************
  FUNCTION      UpdateBestTarget
  DESCRIPTION:  Sets BestTarget to the object we dislike the most that is
                currently within the cameras field of view (we actually cheat
                & look from the tip of the gun instead of the camera, but
                hopefully nobody will notice :)  If there's currently nothing
                worth shooting within the field of view BestTarget will be set
                to NULL.
                Returns TRUE is we can see a target, otherwise FALSE.
                Returns FALSE if we are forced to LockToPlayerEvenIfNotVisible
                & we still can't actually see the player.
  REVISIONS:    00-03-06 Simon  -started-
                00-04-06 Simon  Added special case checks for camouflaged Kira
*****************************************************************************/
function bool UpdateBestTarget(bool bLockToPlayerEvenIfNotVisible)
{
    local actor PotentialTarget;
    local vector BestHitLocation;

    PrevTarget = Target;

    //
    // early bail checks
    //
    if(Gun == None)
        return FALSE;

    //
    // optimisation for speed, we don't necessarily check for new targets every frame (depending upon current framerate)
    // to ensure that target checking is relatively load balanced across all the turret objects we introduce a random element
    // into the next target check time.
    //
    if(Level.TimeSeconds < NextCheckFOVTime)
    {
        if(Target != None)
        {
            TargetLocation = Target.Location;
            return TRUE;
        }
        else
            return FALSE;
    }
    else
        NextCheckFOVTime = Level.TimeSeconds + 0.1 + Frand() * 0.25;

    //
    // if the player is alive & we can see the player then he / she is deffinately our best target (we LOVE to shoot players!)
    //
    if(Level.Player.Health > 0.0 &&
       CheckFOV(EndOfGunMuzzleLocation,
                Gun.Rotation,
                Level.Player,
                MaxAttackRange,
                CosMaxCameraFieldOfView,
                BestHitLocation,
                TRUE) > 0.99)
    {
        if(bShouldAlwaysTargetKira == TRUE ||       // special case checks for camouflaged Kira
           Level.Player.IsConspicuous > 0.0 ||
           !Level.Player.IsA('DS9_KiraCard') ||
            bThePlayerIsABadPerson == TRUE)
        {
            TargetLocation = BestHitLocation;
            Target = Level.Player;

            bThePlayerIsABadPerson = TRUE;

            if(PrevTarget != Target)                // if the player is a new target for us don't give 'em a break, reload the gun so we
                ShotsLeftInRound = 8;               // hail a full set of shots down on him / her

            return TRUE;                            // gtfo
        }
    }

    //
    // if we can't see the player but we're determined to track him / her, set the TargetLocation appropriately
    //
    if(bLockToPlayerEvenIfNotVisible && Target == Level.Player)
    {
        ShotsLeftInRound = 8;                       // reload the gun so we'll hail a full set of shots when we find him / her
        return FALSE;                               // gtfo
    }

    //
    // if there's anything other than players we like to shoot at lets see if there's one we can see...
    //
    if(HateClass != None)
        foreach radiusactors(HateClass, PotentialTarget, MaxAttackRange)
            if(CheckFOV(EndOfGunMuzzleLocation,
                        Gun.Rotation,
                        PotentialTarget,
                        MaxAttackRange,
                        CosMaxCameraFieldOfView,
                        BestHitLocation,
                        TRUE) > 0.99)
            {
                TargetLocation = BestHitLocation;
                Target = PotentialTarget;

                if(PrevTarget != Target)    // if this is a new target for us don't give it a break, reload the gun so we
                    ShotsLeftInRound = 8;   // hail a full set of shots down on it

                return TRUE;                // gtfo
            }

    NextCheckFOVTime += 0.15;
    Target = None;
    return FALSE;
}

/*****************************************************************************
  FUNCTION      UpdateEndOfGunMuzzleLocation
  DESCRIPTION:  Updates the EndOfGunMuzzleLocation member based upon the
                EndOfGunMuzzleOffset member setup by whatever object is
                derived from us & our current pit & yaw.
  REVISIONS:    99-07-21 Simon  -started-
                00-05-07 Simon  If there's no gun we still setup valid values
                                for AxesX, AxesY & AxesZ based upon the turret
                                orientation.
*****************************************************************************/
function UpdateEndOfGunMuzzleLocation()
{
    if(Gun != None)
        GetAxes(Gun.Rotation, GunAxesX, GunAxesY, GunAxesZ);
    else
        GetAxes(Turret.Rotation, GunAxesX, GunAxesY, GunAxesZ);

    EndOfGunMuzzleLocation = Location + EndOfGunMuzzleOffset.X * GunAxesX +
                                        EndOfGunMuzzleOffset.Y * GunAxesY +
                                        EndOfGunMuzzleOffset.Z * GunAxesZ;

    GunRootLocation = Turret.Location + GunRootOffset.X * GunAxesX +
                                        GunRootOffset.Y * GunAxesY +
                                        GunRootOffset.Z * GunAxesZ;

    if(bCreateSparkParticlesWhenDamaged && FRand() < FlailSpazFactor)
        CreateMalfunctionSparks(1);
}

/*****************************************************************************
  FUNCTION      GetRandomizedTargetRotOffset
  DESCRIPTION:
  REVISIONS:    00-05-08 Simon  -started-
*****************************************************************************/
function rotator GetRandomizedTargetRotOffset()
{
    local vector NewTargetLocation;
    local rotator GunRelRandRot;

    if(Target != None)
    {
        NewTargetLocation = TargetLocation;
        NewTargetLocation.X += (FRand() - 0.5) * Target.CollisionRadius * 0.6;
        NewTargetLocation.Y += (FRand() - 0.5) * Target.CollisionRadius * 0.6;
        NewTargetLocation.Z += (FRand() - 0.5) * Target.CollisionHeight * 0.8;
        GunRelRandRot = rotator((NewTargetLocation - EndOfGunMuzzleLocation) << Gun.Rotation);
    }

    return GunRelRandRot;
}

/*****************************************************************************
  FUNCTION      TakeDamage
  DESCRIPTION:  udates Health, if Health drops below zero as a result we
                destroy our Turret child, our Gun child then ourself.
  REVISIONS:    99-07-21 Simon  -started-
*****************************************************************************/
function TakeDamage(int NDamage,
                    Actor instigatedBy,
                    Vector hitlocation,
                    Vector momentum,
                    name damageType)
{
    //
    // early bail checks, we can't be hurt if we're already dead!
    //
    if(Health <= 0)
        return;

    //
    // do the damage
    //
    Health -= NDamage;

    //
    // trigger an event if necessary
    //
    if(!bGoBackToBeingDormant &&
       (bTriggerEventAfterBeingAttacked || (Health <= 0 && bTriggerEventWhenDestroyed)))
    {
        //
        // Arghhhhhhhhh!!! SET THE ALARM... SET THE ALARM... QUICK!!!!!!!!!!!
        //
        Target = instigatedBy;

        if(Event != '')
    	    foreach AllActors(class'Actor', MatchingTagActor, Self.Event)
                MatchingTagActor.Trigger(Self, Self);

        if(Target == Level.Player)
            bThePlayerIsABadPerson = TRUE;
    }

    if(bAskClosePawnAIForHelp)
        AlertAIPawns(AskClosePawnAIForHelpRadius);

    //
    // destroy ourself & our children if we're dead as a result of this damage
    //
    if(Health <= LowHealthMalfunctionThreshold)
    {
        if(Health <= 0)
        {
            GunExplodedTimeSeconds = Level.TimeSeconds;

            Spawn(class'Explo.Corner_Explosion', self,, location, rotation);

            if(BaseBustedMesh != NONE)
                Mesh = BaseBustedMesh;
            else
                if(BaseBustedTexture != NONE)
                    MultiSkins[0] = BaseBustedTexture;
                else
                {
                    bUnlit = TRUE;
                    ColorFilter = vect(0.6, 0.5, 0.5);
                }

            if(TurretBustedMesh != NONE)
                Turret.Mesh = TurretBustedMesh;
            else
                if(TurretBustedTexture != NONE)
                    Turret.MultiSkins[0] = BaseBustedTexture;
                else
                {
                    bUnlit = TRUE;
                    Turret.ColorFilter = vect(0.5, 0.3, 0.3);
                }

            Gun.Destroy();
        }

        GotoState('FlailAround');
    }
}

/*****************************************************************************
  FUNCTION      IHeardANoiseLetsSeeWhatItIs
  DESCRIPTION:  If we hear something lets check it out.
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
function IHeardANoiseLetsSeeWhatItIs(float Loudness, actor Instigator)
{
    local Weapon NoisyWeapon;

    if(bCanHearUnauthorizedWeaponsFire && Instigator != None && Instigator.IsA('Weapon'))
    {
        NoisyWeapon = Weapon(Instigator);

        if(NoisyWeapon.Owner != None && NoisyWeapon.Owner.IsA('PlayerPawn'))    // it's the player!  we like to shoot at players...
        {
            Target = Level.Player;                                              // target the player
            TargetLocation = Level.Player.Location;
            GotoState('LookTowardsTarget');
        }
    }
}

/*****************************************************************************
  FUNCTION      TrackTarget
  DESCRIPTION:  Tracks pitch & yaw values towards the current target, if we
                can't get to face the target because we've reached a rotation
                constraint, we stop at that constraint.
  REVISIONS:    00-03-07 Simon  -started-
                00-04-06 Simon  Cleanup, minor optimizations.
                00-05-07 Simon  Total rewrite, now uses base relative
                                rotations which makes the Universe seem like
                                a much nicer place.
*****************************************************************************/
function TrackTarget()
{
    GunVectorToTarget = TargetLocation - EndOfGunMuzzleLocation;
    RotationToTarget = rotator(GunVectorToTarget);

    LookAt(TargetLocation);
}

/*****************************************************************************
  FUNCTION      LookAt
  DESCRIPTION:  Tracks pitch & yaw values towards the LocationLookAt, if we
                can't get to face the location because we've reached a
                rotation constraint, we stop at that constraint.
  REVISIONS:    00-05-07 Simon  -started-
*****************************************************************************/
function LookAt(vector LocationToLookAt)
{
    local rotator BaseRelTargetRot, BaseRelTurretRot;

    //
    // calculate base relative rotations for the target & our turret / gun
    //
	BaseRelTargetRot = rotator((LocationToLookAt - GunRootLocation) << Rotation);
	BaseRelTurretRot = rotator(GunAxesX << Rotation);

    //
    // ensure the target rotation yaw component is within the constraints
    //
    if(BaseRelTargetRot.Yaw < MinYaw)
        BaseRelTargetRot.Yaw = MinYaw;

    if(BaseRelTargetRot.Yaw > MaxYaw)
        BaseRelTargetRot.Yaw = MaxYaw;

    //
    // set the rotation to turn the yaw component to & the direction in which we should go to get there
    //
    Turret.DesiredRotation.Yaw = Rotation.Yaw + BaseRelTargetRot.Yaw;
    Turret.RotationRate.Yaw = TrackingYawVelocity * GetSign(BaseRelTargetRot.Yaw - BaseRelTurretRot.Yaw, 128.0);

    //
    // now handle the gun's rotation (if we've got one)
    //
    if(Gun != None)
    {
        //
        // use the same yaw values for the gun that we just calculated for the turret
        //
        Gun.RotationRate.Yaw = Turret.RotationRate.Yaw;
        Gun.DesiredRotation.Yaw = Turret.DesiredRotation.Yaw;

        //
        // ensure the target rotation pitch component is within the constraints
        //
        if(BaseRelTargetRot.Pitch < MinPitch)
            BaseRelTargetRot.Pitch = MinPitch;

        if(BaseRelTargetRot.Pitch > MaxPitch)
            BaseRelTargetRot.Pitch = MaxPitch;

        //
        // set the rotation to turn the pitch component to & the direction in which we should go to get there
        //
        Gun.DesiredRotation.Pitch = Rotation.Pitch + BaseRelTargetRot.Pitch;
        Gun.RotationRate.Pitch = TrackingPitchVelocity * GetSign(BaseRelTargetRot.Pitch - BaseRelTurretRot.Pitch, 128.0);
    }
}

/*****************************************************************************
  FUNCTION      FireAtWill
  DESCRIPTION:  if we're 'kind of facing' our current target (ie. within
                MinTargetAlignmentBeforeFire unreal rotation units) & the gun
                is loaded we fire it.
  REVISIONS:    99-07-16 Simon  -started-
                00-03-07 Simon  Moved out of state code, split tracking &
                                firing sections apart
                00-04-06 Simon  Bugfix - now correctly determines whether
                                the gun is really 'kind of facing' the target.
*****************************************************************************/
function FireAtWill()
{
    local rotator BaseRelTargetRot, BaseRelTurretRot;

    if(Target == None)
    {
        //
        // we lost the target we were tracking
        //
        GotoState('WaitForTargetToReturn');
        return;
    }

    //
    // bail out if the gun isn't loaded yet
    //
    if(NextOkayToFireTime > Level.TimeSeconds)
        return;

    //
    // fire the gun if we're "kind of facing" the target
    //
	BaseRelTargetRot = rotator((TargetLocation - Turret.Location) << Gun.Rotation);

    if(abs(BaseRelTargetRot.Yaw) < MinTargetAlignmentBeforeFire &&
       abs(BaseRelTargetRot.Pitch) < MinTargetAlignmentBeforeFire)
    {
        FireGunIfReloaded();
    }
}

/*****************************************************************************
  FUNCTION      FireGunIfReloaded
  DESCRIPTION:  Tries to fire the gun, whether we can or not depends upon when
                we last fired & how many shots are left in the current 'round'
                NOTE: Does no checking to see if the
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
function FireGunIfReloaded()
{
    if(ShotsLeftInRound > 0)
    {
        FireGun();
        NextOkayToFireTime = Level.TimeSeconds + DelayBetweenShotsInSeconds;

        ShotsLeftInRound--;

        if(ShotsLeftInRound < 1)
        {
            PlaySound(AudioGunEcho, SLOT_Talk, 10.0);
        }
    }
    else
    {
        NextOkayToFireTime = Level.TimeSeconds + MinDelayBetweenShotBatchesInSeconds + (Frand() * (MaxDelayBetweenShotBatchesInSeconds - MinDelayBetweenShotBatchesInSeconds));
        ShotsLeftInRound = 4 + Rand(12);
    }
}

/*****************************************************************************
  FUNCTION      FireGun
  DESCRIPTION:  fires the gun at the target location
  REVISIONS:    99-07-16 Simon  -started-
*****************************************************************************/
function FireGun()
{
    //
    // Overload this class in derrived objects & add the projectile spawn or
    // whatever is required
    //

	if( Level.DialogInput != None )
		Level.DialogInput.bTurretTriggered = true;
}

/*****************************************************************************
  FUNCTION      GetSign
  DESCRIPTION:  returns +1.0, -1.0 or 0.0 depending on the size & sign of the
                param passes
  REVISIONS:    00-04-23 Simon  -started-
*****************************************************************************/
function float GetSign(float Value, float Hysteresis)
{
    if(Value > Hysteresis)
        return 1.0;

    if(Value < -Hysteresis)
        return -1.0;

    return 0.0;
}

/*****************************************************************************
  FUNCTION      CreateMalfunctionSparks
  DESCRIPTION:
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
function CreateMalfunctionSparks(int Count)
{
    local CTVE_MultiMesh MM;
    local rotator TurretRotation;
    local vector TurretAxis;
    local int i;

    if(WhiteParticleBase == None)
        WhiteParticleBase = Spawn(class'CTV_ParticleWhite', self,, Location,);

    TurretRotation = Turret.Rotation;
    TurretRotation.Yaw -= 0x3FFF;
    TurretAxis = vector(TurretRotation);

    for(i = Count; i > 0; i--)
    {
        MM = WhiteParticleBase.NewMultiMesh();
        MM.Location = Location + VRand() * 8.0;
        MM.Lifespan = (FRand() * 0.4) + 0.6;
        MM.Velocity = TurretAxis * 70 + VRand() * 30.0;
        MM.Acceleration = vect(0.0, 0.0, -550.0);
        MM.DrawScale=0.3;

        MM.ColorFilter.X = (FRand() * 0.6) + 0.4;
        MM.ColorFilter.Y = 0.4;
        MM.ColorFilter.Z = 0.0;
    }
}

/*****************************************************************************
  STATE:        AlertAIPawns
  DESCRIPTION:
  REVISIONS:    00-08-01 Simon  Added function written by Matt.
*****************************************************************************/
function AlertAIPawns( float CallForHelpDistance )
{
	local pawn Next;

	Next = Level.PawnList;

	if ( Self.IsInState('Frozen') ) // protect the cinematics
		return;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') )
		if ( Next.Health > 0 )
		if ( Next != Self )
		if ( !Next.IsInState('ShutDown') )
		if ( !Next.IsA('DS9_ObsidianOrderScientist') )
		if ( !Next.IsA('DS9_Vorta') )
		if ( CTV_AiPawn(Next).bRespondsToHelp )
		if ( !CTV_AiPawn(Next).bIsAttacking )
		if ( VSize(Next.Location - Self.Location) < CallForHelpDistance )
		{
			CTV_AiPawn(Next).bInformed = TRUE;	// stop chaining
			CTV_AiPawn(Next).Orders = Hunter;	// set my enemy as thier enemy, work together to kill
			Next.GotoState('Hunting','Begin');
		}
		Next = Next.NextPawn;
	}
}

/*****************************************************************************
  STATE:        Dormant
  DESCRIPTION:  if we're supposed to wait until we're triggered that's exactly
                what we do, when triggered we go SearchForATarget.  If we're
                not supposed to be initially dormant we SearchForATarget
                immediately.
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
auto state Dormant
{
    /*****************************************************************************
      FUNCTION      BeginState
      DESCRIPTION:
      REVISIONS:    00-10-11 Simon  -started-
    *****************************************************************************/
    event BeginState()
    {
        bGoBackToBeingDormant = TRUE;
    }

    /*****************************************************************************
      FUNCTION      EndState
      DESCRIPTION:
      REVISIONS:    00-05-09 Simon  -started-
    *****************************************************************************/
    event EndState()
    {
        Turret.SetPhysics(PHYS_Rotating);
        if(Gun != None)
            Gun.SetPhysics(PHYS_Rotating);
    }

    /*****************************************************************************
      FUNCTION      Trigger
      DESCRIPTION:
      REVISIONS:    99-10-06 Simon  -started-
    *****************************************************************************/
	function Trigger(actor Other, pawn EventInstigator)
	{
        local DS9_TurretController OtherTurret;

        if(EventInstigator != NONE &&
           DS9_PawnAI(Other) != NONE)
        {
            //
            // We don't exit the dormant state as a result of DS9_PawnAI's asking for help
            //
            return;
        }

        OtherTurret = DS9_TurretController(EventInstigator);
        if(OtherTurret != None)
            Target = OtherTurret.Target;

        bGoBackToBeingDormant = FALSE;
        GoToState('SearchForATarget');
	}

Begin:

//broadcastmessage("Dormant");

    Turret.SetPhysics(PHYS_None);
    if(Gun != None)
		Gun.SetPhysics(PHYS_None);

    Turret.SetPhysics(PHYS_None);
    if(Gun != None)
		Gun.SetPhysics(PHYS_None);

    if(!bDormantUntilTriggered)
    {
        bGoBackToBeingDormant = FALSE;
        GotoState('SearchForATarget');
    }
}

/*****************************************************************************
  STATE:        SearchForATarget
  DESCRIPTION:  We don't currently have a target selected so we're constantly
                looking around for one, once we've found one we'll go to the
                StayOnTargetAndShoot state
  REVISIONS:    00-03-03 Simon  -started-
*****************************************************************************/
state SearchForATarget
{
    /*****************************************************************************
      FUNCTION      BeginState
      DESCRIPTION:
      REVISIONS:    00-04-20 Simon  -started-
    *****************************************************************************/
    function BeginState()
    {
        SearchForTargetIndex  = SetNewSearchForTarget(0);

        if(bTriggerEventWhenAttackedIfSearchingForTarget)
            bTriggerEventAfterBeingAttacked = TRUE;
    }

    /*****************************************************************************
      FUNCTION      EndState
      DESCRIPTION:
      REVISIONS:    00-08-24 Simon  -started-
    *****************************************************************************/
    function EndState()
    {
        if(bTriggerEventWhenAttackedIfSearchingForTarget)
            bTriggerEventAfterBeingAttacked = FALSE;
    }

    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:  checks for enemies we should be targeting & to get a new track
                    on an existing target
      REVISIONS:    00-03-06 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        UpdateEndOfGunMuzzleLocation();
        if(UpdateBestTarget(FALSE))
            GotoState('StayOnTargetAndShoot');
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:
      REVISIONS:    00-03-03 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        SearchForTargetIndex  = SetNewSearchForTarget(SearchForTargetIndex);
    }

    /*****************************************************************************
      FUNCTION      HearNoise
      DESCRIPTION:  If we hear something lets check it out.
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
	event HearNoise(float Loudness, actor Instigator)
	{
        TrackingYawVelocity = TrackingPitchVelocityInDegrees * 182.0444444;
        TrackingPitchVelocity = TrackingPitchVelocityInDegrees * 182.0444444;

        IHeardANoiseLetsSeeWhatItIs(Loudness, Instigator);
	}

    /*****************************************************************************
      FUNCTION:     SetNewSearchForTarget
      DESCRIPTION:
      REVISIONS:    00-03-03 Simon  -started-
    *****************************************************************************/
    function int SetNewSearchForTarget(int Index)
    {
        local rotator NewLookAtRotation;

        TrackingYawVelocity   = SearchTrackingPitchVelocityInDegrees * 182.0444444;
        TrackingPitchVelocity = SearchTrackingYawVelocityInDegrees   * 182.0444444;

        NewLookAtRotation.Roll  = 0.0;
        NewLookAtRotation.Pitch = Rotation.Pitch + (MaxPitchMovementRangeInDegrees  * 182.0444444 * SearchForTargetPitchFactorList[Index]);
        NewLookAtRotation.Yaw   = Rotation.Yaw + (MaxYawMovementRangeInDegrees  * 182.0444444 * SearchForTargetYawFactorList[Index]);
        LookAt(vector(NewLookAtRotation) * 1000.0 + Location);

    	SetTimer(SearchForTargetDelayList[Index], FALSE);

        return SearchForTargetNextIndexList[Index];
    }

Begin:

//broadcastmessage("SearchForATarget");
}

/*****************************************************************************
  STATE:        WaitForTargetToReturn
  DESCRIPTION:  We recently lost track of our target, but we're gonna keep
                looking in roughly the same direction for a while to see if it
                returns before going into the full on SearchForATarget mode.
                If we hear something interesting in the meantime, we'll look
                see what it is.
  REVISIONS:    00-03-06 Simon  -started-
*****************************************************************************/
state WaitForTargetToReturn
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:  checks for enemies we should be targeting & to get a new track
                    on an existing target
      REVISIONS:    00-03-06 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        UpdateEndOfGunMuzzleLocation();
        if(UpdateBestTarget(FALSE))
        {
            TargetWeHopeReturns = None;
            GotoState('StayOnTargetAndShoot');
        }
    }

    /*****************************************************************************
      FUNCTION      HearNoise
      DESCRIPTION:  If we hear something lets check it out.
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
	event HearNoise(float Loudness, actor Instigator)
	{
        IHeardANoiseLetsSeeWhatItIs(Loudness, Instigator);
	}

Begin:

//broadcastmessage("WaitForTargetToReturn");

    //
    // stop ourself from rotating
    //
    Turret.DesiredRotation = Turret.Rotation;
    Gun.DesiredRotation = Gun.Rotation;

    Turret.RotationRate.Yaw = 0.0;
    Gun.RotationRate.Yaw = 0.0;
    Gun.RotationRate.Pitch = 0.0;

    //
    // wait for the target, if it doesn't come back start searching for a new one
    //
    TargetWeHopeReturns = PrevTarget;
    Sleep(CoolDownPeriodAfterTargetLost);
    TargetWeHopeReturns = None;
    bThePlayerIsABadPerson = FALSE;

    if(bTriggerEventWhenForgettingAboutTarget && Event != '')
    	foreach AllActors(class'Actor', MatchingTagActor, Self.Event)
            MatchingTagActor.Trigger(Self, Self);

    GotoState('SearchForATarget');
}

/*****************************************************************************
  STATE:        LookTowardsTarget
  DESCRIPTION:  There's a target we should be trying to look at, turn as far
                as we can to try to see it.  If we still can't see it after a
                'while' go SearchForATarget
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
state LookTowardsTarget
{
    /*****************************************************************************
      FUNCTION      HearNoise
      DESCRIPTION:  If we hear something lets check it out.
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
	event HearNoise(float Loudness, actor Instigator)
	{
        IHeardANoiseLetsSeeWhatItIs(Loudness, Instigator);
	}

    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:  checks for enemies we should be targeting & to get a new track
                    on an existing target
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        //
        // if we've already got an enemy, get a new track on it
        //
        if(Target != None)
        {
            if(Target.bDeleteMe)
            {
                //
                // our current target is "dead", clear it out & return so we'll pick a new one next time
                //
                ShotsLeftInRound = 8;
                Target = None;
                GotoState('SearchForATarget');
                return;
            }

            UpdateEndOfGunMuzzleLocation();

            if(UpdateBestTarget(TRUE))
                GotoState('StayOnTargetAndShoot');

            TrackTarget();
        }
    }

Begin:

//broadcastmessage("LookTowardsTarget");

    TrackingYawVelocity = TrackingPitchVelocityInDegrees * 182.0444444;
    TrackingPitchVelocity = TrackingPitchVelocityInDegrees * 182.0444444;

    Sleep(CoolDownPeriodAfterTargetLost);
    GotoState('SearchForATarget');
}

/*****************************************************************************
  STATE:        StayOnTargetAndShoot
  DESCRIPTION:  We've got a target lock, try to stay on it & fire the gun
                whenever we can, if we lose the target we go back to the
                SearchForATarget state
  REVISIONS:    00-03-03 Simon  -started-
*****************************************************************************/
state StayOnTargetAndShoot
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:  checks for enemies we should be targeting & to get a new track
                    on an existing target
      REVISIONS:    99-07-19 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        //
        // if we've already got an enemy, get a new track on it
        //
        if(Target != None)
        {
            if(Target.bDeleteMe)
            {
                //
                // our current target is "dead", clear it out & return so we'll pick a new one next time
                //
                ShotsLeftInRound = 8;
                Target = None;
                GotoState('SearchForATarget');
                return;
            }

            UpdateEndOfGunMuzzleLocation();
            UpdateBestTarget(FALSE);
            TrackTarget();
            FireAtWill();
        }
    }

Begin:

//broadcastmessage("StayOnTargetAndShoot");

    NextOkayToFireTime = Level.TimeSeconds + DelayBeforeFiringFirstShotInSeconds;

    TrackingYawVelocity = TrackingPitchVelocityInDegrees * 182.0444444;
    TrackingPitchVelocity = TrackingPitchVelocityInDegrees * 182.0444444;

    if(bTriggerEventAfterSeeingTarget)
    {
        //
        // we've seen something 'suspicious', hang around for a short while then set the alarm(s)!
        //
        Sleep(DelayBeforeTriggeringEventAfterSeeingTargetInSeconds);

        if(Event != '')
    	    foreach AllActors(class'Actor', MatchingTagActor, Self.Event)
                MatchingTagActor.Trigger(Self, Self);

        if(bAskClosePawnAIForHelp)
            AlertAIPawns(AskClosePawnAIForHelpRadius);
    }
}

/*****************************************************************************
  STATE:        FlailAround
  DESCRIPTION:
  REVISIONS:    00-03-07 Simon  -started-
*****************************************************************************/
state FlailAround
{
    /*****************************************************************************
      FUNCTION      Tick
      DESCRIPTION:
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        UpdateEndOfGunMuzzleLocation();
    }

    /*****************************************************************************
      FUNCTION:     Timer
      DESCRIPTION:  marks the end of our current spaz flail session, go search for
                    a target
      REVISIONS:    00-03-07 Simon  -started-
    *****************************************************************************/
    function Timer()
    {
        local float NewYaw;

        if(Health > 0.0)
        {
            if(EndFlailSpazTime < Level.TimeSeconds)
            {
                if(bGoBackToBeingDormant)
                    GotoState('Dormant');
                else
                    GotoState('SearchForATarget');

                SetTimer(0.0, FALSE);
                return;
            }

            if(FRand() < 0.90)
                FireGunIfReloaded();

            SetTimer(0.05 + FRand () * 0.05, FALSE);
        }
        else
        {
            if((Level.TimeSeconds - GunExplodedTimeSeconds) > 8.0)
            {
                GotoState('DeadButBaseAndTurretStillDisplayed');
                return;
            }

            SetTimer(0.3 + FRand () * 0.5, FALSE);
        }

        if(Target == None || FRand() < 0.80)
        {
            //
            // sometimes we choose some random target point...
            //
            LookAt(Location + (VRand() * 1000.0));
        }
        else
        {
            //
            // ...but every once in a while we'll aim straight for the target & hope it's the player, muhhhahahaaaaahhhahaaahaha!
            //
            UpdateBestTarget(TRUE);
            TrackTarget();
        }
    }

Begin:

    FlailSpazFactor = (LowHealthMalfunctionThreshold - Health) / LowHealthMalfunctionThreshold;
    EndFlailSpazTime = Level.TimeSeconds + ((FlailSpazFactor * FlailSpazFactor) * 6.0);
    SetTimer(0.01, FALSE);

//broadcastmessage("FlailAround");
}

/*****************************************************************************
  STATE:        DeadButBaseAndTurretStillDisplayed
  DESCRIPTION:
  REVISIONS:    00-03-12 Simon  -started-
*****************************************************************************/
state DeadButBaseAndTurretStillDisplayed
{

Begin:

//broadcastmessage("DeadButBaseAndTurretStillDisplayed");
}

