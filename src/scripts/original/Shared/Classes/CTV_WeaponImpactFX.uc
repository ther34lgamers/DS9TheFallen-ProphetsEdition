/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_WeaponImpactFX
*
*  Author        Lee Cooper, Simon Hallam
*
*  Date          99-09-16
*
*  Portability   Platform dependent (unreal)
*
*  Description   An impact effect that handles an impact glow, up to 3 different
*                types of particles, smoke & a lasting pock mark
*********************************************************************************/
//class CTV_WeaponImpactFX expands Effects;
class CTV_WeaponImpactFX expands CTV_Generator;

//
// variables
//
var  class<CTV_Quad> ImpactMarkClass;                       // impact 'pock mark' class type that will be used
var  class<actor> ImpactGlowClass;                          // impact glow class type that will be used
var  class<CTVE_Generator> ImpactSmokeClass;                // impact smoke class type that will be used
var  class<CTVE_Sprite> ImpactParticleAClass;               // first impact particle class type that will be used
var  class<CTVE_Sprite> ImpactParticleBClass;               // second impact particle class type that will be used
var  class<CTVE_Sprite> ImpactParticleCClass;               // third impact particle class type that will be used

var  CTV_Quad Mark;
var  actor Glow;
var  CTVE_Generator Smoke;
var  actor HitActor;
var  CTVE_PlayerPawn PlyrPwn;
var  bool bHitMesh;

/*****************************************************************************
  FUNCTION      Init
  DESCRIPTION:
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
function Init()
{
	local int i;

	if( HitActor != Level )
		bHitMesh = true;
	else
		bHitMesh = false;

    if(ImpactGlowClass != None)
	    Glow = Spawn(ImpactGlowClass,,, Location, Rotation);

	if(ImpactMarkClass != None && !bHitMesh )
		SpawnDecal( Location, Rotation, ImpactMarkClass.default.Skin, ImpactMarkClass.default.DrawScale ); // New Decal Code

    //
	// Spawn a bunch of particles as children of playerpawn's particle manager
    //
    if(ImpactParticleAClass != None)
    	for(i = 0; i < 6; i++)
//	        Spawn(ImpactParticleAClass, Level.Player.ParticleManager,,,);
	        Spawn(ImpactParticleAClass, owner,,,);

    if(ImpactParticleBClass != None)
    	for(i = 0; i < 6; i++)
//	        Spawn(ImpactParticleBClass, Level.Player.ParticleManager,,,);
	        Spawn(ImpactParticleBClass, owner,,,);

	if(ImpactSmokeClass != None && !bHitMesh)
	{
		Smoke = Spawn(ImpactSmokeClass);
		Smoke.SetBase(HitActor);
	}

    GotoState('SmokeAndParticles');
}

/*****************************************************************************
  STATE:        SmokeAndParticles
  DESCRIPTION:  Spawn a few more particles (if required) then destroy ourself
  REVISIONS:    99-09-16 Simon  -started-
*****************************************************************************/
state SmokeAndParticles
{
    Begin:

   		if(ImpactParticleCClass != None && !bHitMesh)
        {
            Sleep(FRand() * 0.1);
//            Spawn(ImpactParticleCClass, Level.Player.ParticleManager,,,);
            Spawn(ImpactParticleCClass, owner,,,);

            if(Frand() > 0.5)
            {
                Sleep(FRand() * 0.1);
//                Spawn(ImpactParticleCClass, Level.Player.ParticleManager,,,);
                Spawn(ImpactParticleCClass, owner,,,);
            }

            if(Frand() > 0.5)
            {
                Sleep(FRand() * 0.1);
//                Spawn(ImpactParticleCClass, Level.Player.ParticleManager,,,);
                Spawn(ImpactParticleCClass, owner,,,);
            }
        }

        Destroy();
}

