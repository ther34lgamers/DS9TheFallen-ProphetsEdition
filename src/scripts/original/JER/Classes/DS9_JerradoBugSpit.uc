/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_JerradoBugSpit
*
*  Author        Michel de Messieres / Simon Hallam
*
*  Date          99-09-30
*
*  Portability   Platform dependent (unreal)
*
*  Description
*                SPECIAL NOTE: The player character never gets a weapon that will
*                              fire this projectile
*********************************************************************************/
class DS9_JerradoBugSpit expands Projectile;

//
// import the graphic resources we'll need
//
#exec OBJ LOAD FILE=textures\Jer_BugSpitFX.utx PACKAGE=JER.Jer_BugSpitFX

//
// variables
//
var actor   HitActor;
var vector  HitLocation;
var vector  HitNormal;
var float   FadeRate;
var rotator SplatRotation;
var texture SplatTexture;
var CTV_Quad Impact;
var vector  AttackLocation;
var DS9_JerradoBugStream stream;

function DeleteStream()
{
//	stream.MaxGenerated=1; // this will queue stream death
	stream.Destroy();
}

/*****************************************************************************
  FUNCTION:     start
  DESCRIPTION:  Secondary constructor
  REVISIONS:    99-09-30 Simon  -started-
*****************************************************************************/
auto state start
{
	function InitStream()
	{
		local rotator rot;
		local float dist;
		local vector adjustPos;

		if(DS9_CreatureAI(Owner) != None && DS9_CreatureAI(Owner).Enemy != None )
		{
			AttackLocation = DS9_CreatureAI(Owner).Enemy.Location;
		}
		else
		{
			AttackLocation = Vector( Rotation );
			AttackLocation += Location;
		}


		//	AttackLocation = Level.Player.Location + Vect( 400, 400, 0 );

		// adjust the location since we got pos queue 0.2 sec ago

		adjustPos = Vector( Owner.Rotation );
		adjustPos *= 20 / VSize( adjustPos );
		SetLocation( Location + Vect( 0,0,17 ) + adjustPos ); // head moved forward and up

		rot = Rotator( AttackLocation - Location );
		Velocity = AttackLocation - Location;
		Velocity *= Speed / VSize( Velocity );

		Acceleration = Vect( 0,0,-400 );

		dist = VSize( AttackLocation - Location );
		Velocity.Z += dist*0.1;		// projectile gets air drag and arcs so I'm hacking this in to reach target

		stream = Spawn( class'DS9_JerradoBugStream', self,, Location, rot );
	}

	begin:
		Sleep( 0.2 );
		bHidden=false;
		InitStream();
		GotoState( 'Flying' );
}

/*****************************************************************************
  STATE:        Flying
  DESCRIPTION:  When we're first spawned we're flying out of the mouth of
                some creature
  REVISIONS:    99-09-30 Simon  -started-
*****************************************************************************/
state Flying
{
    /*****************************************************************************
      FUNCTION:     HitWall
      DESCRIPTION:
      REVISIONS:    99-09-30 Simon  -started-
    *****************************************************************************/
    simulated function HitWall(vector HitNorm, actor Wall)
    {
        HitActor = Wall;
        HitLocation = Location;
        HitNormal = HitNorm;
        GotoState('Splat');
    }

	function Tick( float deltaTime )
	{
		if( FRand() < 0.4 )
			Spawn( class'DS9_AcidBits',,, Location + ( Velocity - Vect(0,0,25) ) * 0.05, Rotator(Velocity* -1) );
	}
}

/*****************************************************************************
  STATE:        Splat
  DESCRIPTION:  We were spat out, we've flown, now we've landed on something &
                we're gonna stick to it
  REVISIONS:    99-09-30 Simon  -started-
*****************************************************************************/
state Splat
{
    /*****************************************************************************
      FUNCTION:     Tick
      DESCRIPTION:
      REVISIONS:    99-09-30 Simon  -started-
    *****************************************************************************/
    function Tick(float DeltaTime)
    {
        ScaleGlow -= FadeRate * DeltaTime;
        if(ScaleGlow <= 0.0)
            Destroy();
    }

Begin:

    if(HitActor == None || !HitActor.IsA('Pawn'))
    {
        SetPhysics(PHYS_None);
        DrawType = DT_Mesh;
        Mesh     = Mesh'Shared.CTV_Quad';
        Texture  = SplatTexture;
    	bBlockPlayers = FALSE;
	    bBlockActors  = FALSE;
        SplatRotation = Rotator(HitNormal);
        SplatRotation.Roll = Rand(64000);
        SetRotation(SplatRotation);
        SetLocation(HitLocation);
        DrawScale = FRand() * 0.4 + 0.30;
        FadeRate  = FRand() * 0.5 + 0.5;

		DeleteStream();

		SpawnDecal( Location, Rotation, Texture'JerradoBugSpitDecal', 1 ); // New Decal Code

     //    Impact = Spawn(class'DS9_JerradoBugSpitDecal',
     //                 self,,
     //               Location,
     //             Rotation);

		// acid splatter
		Spawn( class'DS9_AcidBurst',,, HitLocation, Rotator(HitNormal * 1000) );

        //
        // <00-04-17 Simon> NOTE: removed spawning of a DS9_FederationPhaserRifleImpactFX here, it was being generated
        //                        to add a puff of smoke to the overall effect but that class was also leaving it's own
        //                        decal & doing a whole bunch of unnecessary crap.  If we still want smoke (assuming
        //                        anybody notices it's gone) we should spawn only the smoke effect.
        //
    }
    else
    {
        HitActor.TakeDamage(Damage,
                            Instigator,
                            HitLocation,
                            HitNormal,
                            MyDamageType);

		// acid splatter
		Spawn( class'DS9_AcidBurst',,, HitLocation, Rotator(HitNormal * 1000) );
		DeleteStream();
	    Destroy();
    }
}



//
// defaults
//
