/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ExplosionFragment
*
*  Author        Michel de Messieres
*
*  Date          99-10-03
*
*  Portability   Platform dependent (unreal)
*
*  Description   like unreal fragments but meshes - smoke trails
*
*********************************************************************************/

class CTV_ExplosionFragment expands Projectile;

/********************
Editable Variables
********************/
var	float	Bounciness;		// % bounce of walls ( Def: 0.5 )
var	float	Momentum;		// speed particles are thrown out ( Def: 20000 )
var bool	bSmokeTrail;	// spawn a smoke trail	( Def: false )

var class<actor> ExplosionClass;	// which explosion to use if any - on destroy ( so set lifespan too )

/********************
Internal Variables
********************/
var bool	bFirstHit;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:	
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
event PostBeginPlay()
{
	if ( Region.Zone.bDestructive )
		Destroy();	// die now

	Velocity = VRand()*(50+FRand()*150.0+100.0 + Momentum/80);
}


/*****************************************************************************
  FUNCTION:     Destroyed
  DESCRIPTION:	
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
event Destroyed()
{
	if( ExplosionClass != None )
		Spawn( ExplosionClass, self,, Location, );
}

/*****************************************************************************
  FUNCTION:     HitWall
  DESCRIPTION:	bounce of the walls
  REVISIONS:    99-09-22 Michel  -started-
*****************************************************************************/
simulated function HitWall (vector HitNormal, actor HitWall)
{
	local float Speed;

	Velocity = Bounciness*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
	Speed = VSize(Velocity);	
	if (bFirstHit && Speed<400) 
	{
		bFirstHit=False;
		bRotatetoDesired=True;
		bFixedRotationDir=False;
		DesiredRotation.Pitch=0;	
		DesiredRotation.Yaw=FRand()*65536;
		DesiredRotation.roll=0;
	}
	RotationRate.Yaw = RotationRate.Yaw*0.75;
	RotationRate.Roll = RotationRate.Roll*0.75;
	RotationRate.Pitch = RotationRate.Pitch*0.75;
	if ( (Speed < 60) && (HitNormal.Z > 0.7) )
	{
		SetPhysics(PHYS_none);
		bBounce = false;
		GoToState('Dying');
	}
	else If (Speed > 50) 
	{
//		if (FRand()<0.5) PlaySound(ImpactSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
//		else PlaySound(MiscSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
	}
}

/*****************************************************************************
  STATE:        Flying
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
auto state Flying
{
	simulated function timer()
	{
		GoToState('Dying');
	}


	simulated function Touch(actor Other)
	{
		if (Pawn(Other)==None) Return;
		if (!Pawn(Other).bIsPlayer) Destroy();
	}


	simulated singular function ZoneChange( ZoneInfo NewZone )
	{
		local float splashsize;
		local actor splash;

		if ( NewZone.bWaterZone )
		{
			Velocity = 0.2 * Velocity;
			splashSize = 0.0005 * (250 - 0.5 * Velocity.Z);
			if ( Level.NetMode != NM_DedicatedServer )
			{
				if ( NewZone.EntrySound != None )
					PlaySound(NewZone.EntrySound, SLOT_Interact, splashSize);
				if ( NewZone.EntryActor != None )
				{
					splash = Spawn(NewZone.EntryActor); 
					if ( splash != None )
						splash.DrawScale = 4 * splashSize;
				}
			}
			if (bFirstHit) 
			{
				bFirstHit=False;
				bRotatetoDesired=True;
				bFixedRotationDir=False;
				DesiredRotation.Pitch=0;	
				DesiredRotation.Yaw=FRand()*65536;
				DesiredRotation.roll=0;
			}
			
			RotationRate = 0.2 * RotationRate;
			GotoState('Dying');
		}
		if ( NewZone.bPainZone && (NewZone.DamagePerSec > 0) )
			Destroy();
	}

	simulated function BeginState()
	{
		RandSpin(125000);
		if (RotationRate.Pitch>-10000&&RotationRate.Pitch<10000) 
			RotationRate.Pitch=10000;
		if (RotationRate.Roll>-10000&&RotationRate.Roll<10000) 
			RotationRate.Roll=10000;				
	}
}

/*****************************************************************************
  STATE:        Dying
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
state Dying
{
	simulated function HitWall (vector HitNormal, actor HitWall)
	{
		local float Speed;

		Velocity = 0.5*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
		Speed = VSize(Velocity);	
		if (bFirstHit && Speed<400) 
		{
			bFirstHit=False;
			bRotatetoDesired=True;
			bFixedRotationDir=False;
			DesiredRotation.Pitch=0;	
			DesiredRotation.Yaw=FRand()*65536;
			DesiredRotation.roll=0;
		}
		RotationRate.Yaw = RotationRate.Yaw*0.75;
		RotationRate.Roll = RotationRate.Roll*0.75;
		RotationRate.Pitch = RotationRate.Pitch*0.75;
		if ( (Velocity.Z < 50) && (HitNormal.Z > 0.7) )
		{
			SetPhysics(PHYS_none);
			bBounce = false;
		}
		else If (Speed > 80) 
		{
//			if (FRand()<0.5) PlaySound(ImpactSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
//			else PlaySound(MiscSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
		}
	}

	function TakeDamage( int Dam, Actor instigatedBy, Vector hitlocation, 
							Vector momentum, name damageType)
	{
		Destroy();
	}

	simulated function timer()
	{
		if (!PlayerCanSeeMe()) 
			Destroy();
	}

	simulated function BeginState()
	{
		local rotator rot;

		SetRotation( rot );
		SetTimer(1.5,True);
		SetCollision(true, false, false);
	}
}
/*****************************************************************************
  STATE:        DefaultProperties
  DESCRIPTION:
  REVISIONS:    99-10-03 Michel  -started-
*****************************************************************************/
