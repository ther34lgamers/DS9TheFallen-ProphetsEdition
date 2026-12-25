//=============================================================================
// Fragment.
//=============================================================================
class Fragment extends Projectile;

var() MESH Fragments[11];
var int numFragmentTypes;
var bool bFirstHit;
var int NumHits;
var float lastZ;		// CTV

function PostBeginPlay()
{
	if ( Region.Zone.bDestructive )
		Destroy();
	else
		Super.PostBeginPlay();

	Mesh = Fragments[int(FRand()*numFragmentTypes)];
}

simulated function CalcVelocity(vector Momentum, float ExplosionSize)
{
	Velocity = VRand()*(ExplosionSize+FRand()*150.0+100.0 + VSize(Momentum)/80); 
}

simulated function HitWall (vector HitNormal, actor HitWall)
{
	Velocity = 0.5*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping

	Speed = VSize(Velocity);

	// CTV addition
	if( Speed > 0 && ( ( Velocity / Speed ) Dot HitNormal ) < 0.2 )	// sometimes frags get stuck on a wall from multiple bounces
	{
		Speed = 60;
		Velocity = hitNormal * Speed;	// push fragment away from wall		
	}

	// CTV addition
	if( HitNormal.Z <= 0.7 ) // fragment is on wall but might be stuck on a sloped wall
	{
		if( Speed < 20 )
		{
			Speed = 20;
			Velocity = hitNormal * Speed;	// push fragment away from wall
		}
	}
	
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

	if( NumHits < 3 )
	PlayImpactSound( Speed );

	++NumHits;

	if ( (Speed < 60) && (HitNormal.Z > 0.7) )
	{
		SetPhysics(PHYS_none);
		bBounce = false;
		GoToState('Dying');
	}
}

/***********************
Added by Michel
************************/
function PlayImpactSound( float Speed )
{
	if( FRand() < 0.5 ) 
		PlaySound(ImpactSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
	else 
		PlaySound(MiscSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
}

auto state Flying
{
	//ctve
	function Tick( float deltaTime )
	{
		SetRotation( Rotation + RotationRate * deltaTime );
	}

	simulated function timer()
	{
		GoToState('Dying');
	}


	simulated function Touch(actor Other)
	{
		if( Mover( Other ) != None )
			Destroy(); // we can't have collision with mover without colliding with actors 

		if (Pawn(Other)==None) Return;

		// begin ctv to make explodng walls cause damage
		if( Damage > 0 && NumHits == 0 )
			Pawn(Other).TakeDamage( Damage, instigator, Location, Vect(0,0,0), '');
		else
		// end ctv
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
		
		// ctv - moved mesh set to postbeginplay so that I can call this state again and not change the mesh
		SetTimer(15.0,True);			// CTV - changed this from 5 to 15 so everything has time to fall
		lastZ = Location.Z;
	}
}

state Dying
{
	simulated function HitWall (vector HitNormal, actor HitWall)
	{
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
		//	SetPhysics(PHYS_none);
			bBounce = false;
		}
		else If (Speed > 80) 
		{
			if (FRand()<0.5) PlaySound(ImpactSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
			else PlaySound(MiscSound, SLOT_None, 0.5+FRand()*0.5,, 300, 0.85+FRand()*0.3);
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
		SetTimer(6 + FRand(),True);
		SetCollision(true, false, false);
	}

	begin:
		// ctve so fragment will flatten out
		DesiredRotation.Yaw = 0;
		DesiredRotation.Roll = 0;
		DesiredRotation.Pitch = 0;
		RotationRate.Yaw = 60000;
		RotationRate.Roll = 60000;
		RotationRate.Pitch = 60000;
		SetPhysics( PHYS_Rotating );
}

defaultproperties
{
      Fragments(0)=None
      Fragments(1)=None
      Fragments(2)=None
      Fragments(3)=None
      Fragments(4)=None
      Fragments(5)=None
      Fragments(6)=None
      Fragments(7)=None
      Fragments(8)=None
      Fragments(9)=None
      Fragments(10)=None
      numFragmentTypes=0
      bFirstHit=True
      bNetTemporary=False
      bNetOptional=True
      Physics=PHYS_Falling
      RemoteRole=ROLE_SimulatedProxy
      CollisionRadius=3.000000
      CollisionHeight=3.000000
      bCollideActors=False
      bBounce=True
      bFixedRotationDir=True
      NetPriority=1.400000
      bDestroyOnShutDown=True
}
