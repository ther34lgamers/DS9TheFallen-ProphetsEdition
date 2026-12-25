/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Meteor
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description
*
*********************************************************************************/

class DS9_Meteor expands CTVE_Generator;

var( DS9_Meteor ) float Speed;			// how fast we fly
var( DS9_Meteor ) float Distance;		// how far it flies before burn up
var( DS9_Meteor ) float MaxDamage;		
var( DS9_Meteor ) float DamageRadius;	
var( DS9_Meteor ) bool  bEarthquakes;	
var( DS9_Meteor ) float EarthquakeRadius;	
var( DS9_Meteor ) bool  bTriggered;
var( DS9_Meteor ) float GrowthRate;		// adjusts the rate speed increases up to maximum
var( DS9_Meteor ) bool  bLight;			// do we have a light

#exec TEXTURE IMPORT NAME=DS9_Meteor FILE=Textures\SR3Meteor03.PCX GROUP=Skins
#exec TEXTURE IMPORT NAME=DS9_Meteor_Trail FILE=Textures\SR3Meteor04.PCX GROUP=Skins
#exec TEXTURE IMPORT NAME=DS9_Meteor_Trail2 FILE=Textures\SR3MeteorTrail02.PCX GROUP=Skins
#exec TEXTURE IMPORT NAME=DS9_Meteor_Trail3 FILE=Textures\SR3MeteorTrail03.PCX GROUP=Skins

//<Simon 00-06-16> #exec AUDIO IMPORT NAME=Meteor_ProjectileClose	FILE=sounds\meteor_prjctl_close.wav
#exec AUDIO IMPORT NAME=Meteor_ProjectileFar	FILE=sounds\meteor_prjctl_far.wav
#exec AUDIO IMPORT NAME=Meteor_Explode			FILE=sounds\explsn_meteor.wav
#exec AUDIO IMPORT NAME=Meteor_HitSoon			FILE=sounds\incoming_meteor_2.wav
var sound Explosion, ProjectileFar, ProjectileNear, HitSoon;

var float Length;
var vector DeltaVelocity;
var bool bAccelerating;
var float ImpactTime;

var DS9_MeteorSmoke smoke;
var DS9_MeteorFire fire;
var DS9_MeteorShower shower;

var vector StartLocation;
var bool bFade;

auto state Start
{
	function BeginState()
	{
		if( DS9_MeteorShower( Owner ) != None )
			bTriggered = false;
		else
			FindTarget();

//		if( ! PlayerCanSeeMe() )
//		{
//			bFade = false;
//			ScaleGlow = 1.0;		// don't fade in
//		}
//		else 
//			bFade = True;

		ScaleGlow = 1.0;
	}

	begin:
		Sleep( 0.001 ); // wait a tick

		if( ! bTriggered )
		{
			Create();
			GotoState( 'Generating' );
		}
		else
			GotoState( 'Waiting' );
}

/*****************************************************************************
  STATE:     Waiting
*****************************************************************************/
state Waiting
{
	ignores Bump, Touch, HitWall;

	function Trigger(actor Other, pawn EventInstigator)
	{	
		Create();
		GotoState( 'Generating' );
	}
}

/*****************************************************************************
  STATE:     CreateInitialActor
*****************************************************************************/
function CreateInitialActor()
{
	Super.CreateInitialActor();
	if( InitialActor != None )
		InitialActor.bWakeWhenSeeZone = True;
}

/*****************************************************************************
  STATE:     Create
*****************************************************************************/
function Create()
{
	local int i;

	LifeSpan = 7;

	StartLocation = Location;

	AmbientSound=Sound'Meteor_ProjectileFar';

	SetPhysics( PHYS_Projectile );

	shower = DS9_MeteorShower( Owner );

	if( shower != None )
	{
		MaxDamage = shower.MaxDamage;
		DamageRadius = shower.DamageRadius;
		bEarthquakes = shower.bEarthquakes;
		EarthquakeRadius = shower.EarthquakeRadius;
		Distance = shower.Distance;
		GrowthRate = shower.GrowthRate;
		bAccelerating = False;
	}

	Velocity = Vector( Rotation )  * Speed;

	DeltaVelocity = Velocity * 0.01;

	if( shower == None ) // is it a special meteor
		Velocity = Vect( 0,0,0 );	// acclerates to hit

	LoadTrail();
}

function LoadTrail()
{
	if( Level.bHighDetailMode == false )
		return;

	if( smoke == None )
	{
		smoke = Spawn( class'DS9_MeteorSmoke', self,, Location );
		smoke.MaxScaleGlow = ScaleGlow;
		if( ScaleGlow > 0.5 )
		{
			smoke.DeltaSize = 4.0;
			smoke.Size = 2.0;
		}
	}
	
	if( fire == None )
	{
		fire = Spawn( class'DS9_MeteorFire', self,, Location );
		fire.MaxScaleGlow = ScaleGlow;
		if( ScaleGlow > 0.5 )
		{
			fire.DeltaSize = 4.0;
			fire.Size = 2.0;
		}
	}
}

/*****************************************************************************
  FUNCTION:     GetImpactTime
*****************************************************************************/
function GetImpactTime()
{
	local vector HitLocation, HitNormal, EndTrace;
	local Actor TargetActor;

	EndTrace = Location + Velocity * 10;

    TargetActor = Trace( HitLocation, HitNormal, EndTrace, Location, false );

	if( TargetActor == Level )
		ImpactTime = VSize( HitLocation - Location ) / VSize( Velocity );
	else
		ImpactTime = 9999999; // not going to hit
}

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float time;
	local vector path;

	path = Velocity / VSize( Velocity );

	time = float( Index ) / float( MaxGenerated );

	MM.Location = Location - Length * path * time;
	MM.Velocity = Velocity;
	MM.DrawScale *= ( 1 - time );
	MM.ScaleGlow = ScaleGlow;
	MM.LifeSpan = LifeSpan;

	if( index < MaxGenerated/2.0 )
		MM.Texture = Texture'DS9_Meteor';
	else if( index < MaxGenerated / 4.0 )
		MM.Texture = Texture'DS9_Meteor_Trail2';
	else
		MM.Texture = Texture'DS9_Meteor_Trail3';
}

	/*****************************************************************************
	 EVENT:     HitWall
	*****************************************************************************/
	event HitWall( Vector HitNormal, Actor Wall )
	{
		Impact( HitNormal );
	}

	/*****************************************************************************
	  EVENT:     Bump
	*****************************************************************************/
	event Bump( Actor Other )
	{
		Impact( Vect(0,0,1) );
	}

	/*****************************************************************************
	 FUNCTION:     Tick
	*****************************************************************************/
	function Tick( float deltaTime )
	{
		local float currentSpeed, ratio;

//		if( LifeSpan < 1.0 )
//		{
//			LightRadius = 25 * LifeSpan;
//			LightBrightness = 255 * LifeSpan;
//		}

		if( fire != None )
			fire.SetLocation( Location );
		if( smoke != None )
			smoke.SetLocation( Location );

	if( shower == None || bFade )
	{
		if( ScaleGlow < 1.0 && IsInState( 'Destroying' ) == False )
		{
//			ScaleGlow = 0.5; // comment this out for smooth fade in
			ScaleGlow += DeltaTime;

			if( smoke != None )
			{
				smoke.MaxScaleGlow = ScaleGlow;
				smoke.Size = ScaleGlow * 2;
			}

			if( fire != None )
			{
				fire.MaxScaleGlow = ScaleGlow;
				fire.Size = ScaleGlow * 2;
			}

			FadeIn();
		}

		if( bAccelerating )
		{
			currentSpeed = VSize( Velocity );
			ratio = currentSpeed / Speed;
			Velocity += DeltaTime * GrowthRate * DeltaVelocity;
			DeltaVelocity += DeltaTime * GrowthRate * DeltaVelocity;
			SetSpeed();

			if( smoke != None )
			{
				smoke.DeltaSize = ratio * 4.0;
				smoke.Size = 2.0 * ratio;
			}	
			if( fire != None )
			{
				fire.DeltaSize = ratio * 4.0;
				fire.Size = 2.0 * ratio;
			}
			
			currentSpeed = VSize( Velocity );
			if( currentSpeed > Speed )
			{
				bAccelerating = false;
				GetImpactTime();
			}
		}
		else 
		{
			ImpactTime -= DeltaTime;

			if( ImpactTime < 0.6 && ImpactTime > -10000 )
			{
				ImpactTime = -10000;
				if( ! Level.Player.UnderWaterSounds() )
					PlaySound( HitSoon, Slot_None, 0.27, false, 15000  ,  );
			}
		}

	}

		if( Distance < 15000 )
		if( VSize( Location - StartLocation ) > Distance )
		{		
			BurnUp();
			LifeSpan = 1.0;
			GotoState( 'dying' );
		}
}	

state dying
{	
	function Tick( float deltaTime )
	{
		SoundVolume = 255 * LifeSpan;
		if( smoke != None )
		{
			smoke.DeltaSize -= smoke.DeltaSize * deltaTime;
			smoke.Size -= smoke.Size * deltaTime;
			smoke.ActorLifeSpan -= smoke.ActorLifeSpan * deltaTime;
		}
		if( fire != None )
		{
			fire.DeltaSize -= fire.DeltaSize * deltaTime;
			fire.Size -= fire.Size * deltaTime;
			fire.ActorLifeSpan -= fire.ActorLifeSpan * deltaTime;
		}
	}	
	
	begin:
}

/*****************************************************************************
  FUNCTION:     FadeIn
*****************************************************************************/
function FadeIn()
{
	local CTVE_MultiMesh MM;
	local int i;
	if( InitialActor == None || InitialActor.MultiMesh == None )
		return;
	MM = InitialActor.MultiMesh.GetFirst();

	while( MM != None )
	{
		MM.ScaleGlow = ScaleGlow;

//		MM.ScaleGlow = ScaleGlow * ( 1 - float(i++) / float(MaxGenerated) );
		MM = InitialActor.MultiMesh.GetNext();
	}
}


/*****************************************************************************
  FUNCTION:     BurnUp
*****************************************************************************/
function BurnUp()
{
	local CTVE_MultiMesh MM;
	local int i;
	if( InitialActor == None || InitialActor.MultiMesh == None )
		return;
	MM = InitialActor.MultiMesh.GetFirst();
	while( MM != None )
	{
		MM.LifeSpan = 1.0;
		MM = InitialActor.MultiMesh.GetNext();
	}
}

/*****************************************************************************
  FUNCTION:     SetSpeed
*****************************************************************************/
function SetSpeed()
{
	local float time;
	local vector path;
	local CTVE_MultiMesh MM;
	local int i;
	local float ratio;

	ratio = VSize( Velocity ) / Speed;

	if( InitialActor == None || InitialActor.MultiMesh == None )
		return;
	MM = InitialActor.MultiMesh.GetFirst();

	while( MM != None )
	{
		path = Velocity / VSize( Velocity );
		time = float( i ) / float( MaxGenerated );

		MM.Location = Location - Length * ratio * path * ( 1 - time ); // flipped since order is reversed

		MM.Velocity = Velocity;

		MM.DrawScale = 0.75 * time * ratio * 8; // *8 cuz of texture reduction

		++i;
		MM = InitialActor.MultiMesh.GetNext();
	}
}

/*****************************************************************************
  FUNCTION:     ImpactMeshes
*****************************************************************************/
function ImpactMeshes()
{
	local CTVE_MultiMesh MM;
	local int i;
	if( InitialActor == None || InitialActor.MultiMesh == None )
		return;
	MM = InitialActor.MultiMesh.GetFirst();
	while( MM != None )
	{
		MM.Velocity = ( float(i) / float( MaxGenerated ) ) * MM.Velocity + VRand() * 250;
		MM.LifeSpan = 1.0;
		++i;
		MM = InitialActor.MultiMesh.GetNext();
	}
}

/*****************************************************************************
  FUNCTION:     Impact
*****************************************************************************/
function Impact( Vector HitNormal )
{
	local CTV_Earthquake quake;
	local DS9_ExplosionSound theSound;

	if( bEarthquakes )
	{
		quake =	Spawn( class'CTV_Earthquake', self,, Location,  );
		quake.Duration = 0.9;
		quake.Magnitude = 1.0;
		quake.Speed = 250;
		quake.Radius = EarthquakeRadius;
	}

//	Spawn( class'DS9_MeteorImpact', self,, Location, Rotator( HitNormal ) );
//	Spawn( class'DS9_MeteorImpact', self,, Location, Rotator( Level.Player.OldCameraLocation - Location ) );
	
	if( ! Level.Player.UnderWaterSounds() )
	{
		if( shower == None )
		{
			theSound = Spawn( class'DS9_ExplosionSound', self,, Location, );
			theSound.PlayFar();
		}
		PlaySound( Explosion, Slot_None, 0.8, false, 20000  ,  );
	}
	else
		PlaySound( Explosion, Slot_None, 0.02, false, 3000  ,  );


	Instigator = Level.Player;

	HurtRadius( MaxDamage, DamageRadius, 'Exploded', 50000, Location );

	if( smoke != None )
	{		
		smoke.LifeSpan = 1.0;
		smoke = None;
	}
	if( fire != None )
	{		
		fire.Lifespan = 1.0;
		fire = None;
	}
	if( bTriggered )
	{
		Spawn( class'DS9_MeteorParticles', self,, Location, Rotator( HitNormal ) );
		
		if( bLight )
			SetLight();

		ImpactMeshes();
		LifeSpan=1.0;
	}
	else
	{
		Destroy();
	}

}

/*****************************************************************************
  FUNCTION:		SetLight
  DESCRIPTION:
  REVISIONS:    99-12-15 Michel  -started-
*****************************************************************************/
function SetLight()
{
	if( ! Level.bHighDetailMode )
		return;

	LightBrightness=200;
	LightHue=20;
	LightSaturation=116;
	LightPeriod=0;
	LightRadius=4;
	LightEffect=LE_NonIncidence;
	LightType=LT_Steady;
}

/*****************************************************************************
  FUNCTION:     FindTarget
*****************************************************************************/
function FindTarget()
{
	local Actor A;
	if( Event != '' )
	{
		ForEach AllActors( class'Actor', A )
		{
			if( A.Tag == Event )
			{
				SetRotation( Rotator( A.Location - Location ) );
				break;
			}
		}
	};
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	if( smoke != None )
		smoke.Lifespan = 1.0;
	if( fire != None )
		fire.Lifespan = 1.0;

	Super.Destroyed();

	AmbientSound = None;
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
