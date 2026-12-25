class DS9_PlasmaThrower_Steam expands CTVE_Generator;

/*** Sound ***/
#exec AUDIO IMPORT FILE=Sounds\plsma_lp_1.wav		NAME=DS9_PlasmaThrower_Loop	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_1.wav	NAME=DS9_PlasmaThrower_A	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_2.wav	NAME=DS9_PlasmaThrower_B	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_3.wav	NAME=DS9_PlasmaThrower_C	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_4.wav	NAME=DS9_PlasmaThrower_D	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_5.wav	NAME=DS9_PlasmaThrower_E	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_on.wav	NAME=DS9_PlasmaThrower_On	GROUP="DS9_PlasmaThrower"
#exec AUDIO IMPORT FILE=Sounds\plsma_throw_off.wav	NAME=DS9_PlasmaThrower_Off	GROUP="DS9_PlasmaThrower"

var sound Loop;
var sound Overlay[5];	// played with directional changes
var sound PlasmaOn;
var sound PlasmaOff;

/*** Internal ***/
var vector path;
var CTV_Earthquake shake;
var DS9_PlasmaThrower_Ignition ignition;
var vector oldPath;
var float RingTime;
var CTV_Weapon wpn;
var bool bKilled;
var float harmWait;

/*** Script Edit ***/
var float HurtRange;	// the max distance from source that pawn can be hurt
var float MaxDamage;	// max damage received per harmInterval
var float MaxMomentum;	// max momentum delivered to objects and pawns
var float HarmInterval;	// time between hurts


/*****************************************************************************
  FUNCTION:     FindHitPoint
*****************************************************************************/
function FindHitPoint()
{
	local Actor A;
	local Vector HitLocation, HitNormal;
	local vector p;

	p = Vector( Rotation );

	A = Trace( HitLocation, HitNormal, Location + p * 1000, Location + p * 10, False );

	if( A != None )
	{
		WindDir = HitNormal;
		MMEventLocation = HitLocation;
	}
	else
	{
		MMEventLocation = Location + p * 1000;
		WindDir = MMEventLocation - Location;
		WindDir /= VSize( WindDir );
	}
}

/*****************************************************************************
  FUNCTION:     SetRate
*****************************************************************************/
function SetRate()
{
	local vector camPath, jetPath;
	local float dot;
	local float dist;
	local float distp;

	dist = VSize( Level.Player.Location - Location );

	if( dist > 500 )
		distp = 1.0;
	else
	{
		dist = 250 / distp;
		dist += 0.5; 
	}

	camPath = Vector( Level.Player.OldCameraRotation );
	jetPath = Vector( Rotation );

	camPath /= VSize( camPath );

	dot = Abs( camPath DOT jetPath );

	if( wpn != None )
		rate = 0.004 + dot * dot * dot * dot * 0.01; // + distp * 0.01;
	else
		rate = 0.005 + dot * dot * 0.02;
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick( float deltaTime )
{
	local vector v;
	local rotator r;

	if( wpn != None )
	{
		SetRotation( wpn.WeaponTipRotation );
		SetLocation( wpn.WeaponTipLocation );
	}
	else if( Pawn( Owner ) != None )
	{
		// Owner.C3DGetAttachPtCoords( 'GunTip', v, r );
		// SetLocation( v );
		// SetRotation( Rotator( DS9_PawnAi(Owner).FireVector ) );

		// if( Pawn( Owner ).Health <= 0 )
		//	Kill();
	}
	else	// demo purposes
	{
		r = Rotation;
		r.Yaw += 500;
		SetRotation( r );
	}

	path = Vector( Rotation );
	SoundFX();
	RingFX( deltaTime );
	FindHitPoint();
	SetRate();
	IgnitionFX();

	if( harmWait > 0 )
	{
		harmWait -= deltaTime;
		return;
	}
	else
	{
		harmWait = HarmInterval;
		HarmObjects();
	}

	Super.Tick( deltaTime );
}

/*****************************************************************************
  FUNCTION:     HarmObjects
*****************************************************************************/
function HarmObjects()
{
	local Actor A;
	local vector dir, sourceDir;
	local float power;
	local float dot;
	local float lift;
	local float dam;
	local rotator r;

	local DS9_PlasmaDisintigrationFX disin;

	local Pawn theInstigator;
		
	if( Owner != None )
	{
		if( Pawn( Owner ) != None )
			theInstigator = Pawn( Owner );
		else if( Pawn( Owner.Owner ) != None )
			theInstigator = Pawn( Owner.Owner ); 
	}
		
	ForEach RadiusActors( class'Actor', A, HurtRange )
	{
		if( DS9_Drum( A ) != None )
			DS9_Drum( A ).PushHard( Location, Vector( Rotation ) );
		else if( Fragment( A ) != None )
		{
			if( Fragment( A ).IsInState( 'Flying' ) == False )
			{
				sourceDir = Vector( Rotation );
				dir = A.Location - Location;
				dir /= VSize( dir );
				sourceDir /= VSize( sourceDir );
				dot = sourceDir DOT dir;
				A.Velocity += dir * 200 + VRand() * 100;
				A.Velocity.Z += 70000 / VSize( A.Location - Location );
				if( A.Velocity.Z > 400 )
					A.Velocity.Z = 400;
				Fragment(A).SetPhysics( PHYS_Falling );
				Fragment(A).bFixedRotationDir = True;
				Fragment(A).bRotateToDesired = False;
				Fragment(A).bBounce = True;
				Fragment(A).bFirstHit = True;
				Fragment(A).Speed = VSize(A.Velocity);	
				Fragment(A).GotoState( 'Flying' );
			}
			else
			{
				Fragment(A).Velocity += dir * 20 + VRand() * 20;
			}
		}
		else if( Pawn( A ) != None && ( A != Level.Player || wpn == None ) && DS9_Hud_Mesh_Actor( A ) == None )
		{
			sourceDir = Vector( Rotation );
			dir = A.Location - Location;
			dir /= VSize( dir );
			sourceDir /= VSize( sourceDir );
			dot = sourceDir DOT dir;
			if( dot >= 0.8 )
			{
				dam = MaxDamage * ( 1 -  VSize( A.location - Location ) / HurtRange );
				power = MaxMomentum * ( 1 -  VSize( A.location - Location ) / HurtRange );
			
				if( dam < 1 )
					dam = 1;


				if( A != Level.Player )
					power = 51;
				else if( power > 1000 )
					power = 1000;

				if( Pawn(A).Health <= 10 )
				if( A.bMultiTextureOn == False )
				{
					disin = Spawn( class'DS9_PlasmaDisintigrationFX', A, , , Rotation );
					disin.Rate = 0.001;
				}

				A.TakeDamage( dam, theInstigator, A.Location - dir * A.CollisionRadius, dir * power, 'grigariPlasma' );
				
			//	if( A == Level.Player )
			//	{
			//		Pawn(A).AddVelocity( Vect( 0, 0, 4 ) + VRand() * 8 );
			//	}
			//	else
			//	{
			//		Pawn(A).AddVelocity( Vect( 0, 0, 150 ) + VRand() * 50 );
			//		Pawn(A).DesiredRotation = A.Rotation;
			//		Pawn(A).DesiredRotation.Yaw = FRand() * 65536;
			//	}
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	if( wpn != None )
		MM.Location += MM.Velocity * ( FRand() * 0.1 - 0.12 ); // random start
	else
		MM.Location += MM.Velocity * FRand() * 0.1;

	MM.Location += Vector( Rotation ) * 65;

	MM.Velocity += VRand() * 300;
	MM.ColorFilter = Vect( 0, 1, 0 );
	MM.bUse = false;
	MM.Use1 = 0.0;
	MM.DrawScale = 0.1;

	MM.Vect1 = VRand() * 1500;
}

/*****************************************************************************
  FUNCTION:     IgnitionFX
*****************************************************************************/
function IgnitionFX() 
{
	if( ignition != None && wpn != None )
	{
		ignition.SetLocation( wpn.WeaponTipLocation );
		ignition.SetRotation( wpn.WeaponTipRotation );
	}
}

/****************************************************************************
  FUNCTION:     SpawnIgnition
*****************************************************************************/
function SpawnIgnition()
{
	if( wpn != None )
		ignition = Spawn( class'DS9_PlasmaThrower_Ignition', owner );
}

/*****************************************************************************
  FUNCTION:     KillIgnition
*****************************************************************************/
function KillIgnition()
{
	if( ignition != None )
		ignition.Destroy();
	ignition = None;
}

/*****************************************************************************
  FUNCTION:     RingFX
*****************************************************************************/
function RingFX( float deltaTime )
{
	RingTime -= deltaTime;

	if( RingTime < 0 )
	{
		RingTime = 0.1;
		SpawnRing();
	}
}

/*****************************************************************************
  FUNCTION:     SpawnRing
*****************************************************************************/
function SpawnRing()
{
	if( wpn != None && !bKilled )
		Spawn( class'DS9_PlasmaThrower_Ring', wpn, , wpn.WeaponTipLocation, wpn.WeaponTipRotation );
}

/*****************************************************************************
  FUNCTION:     SoundFX
*****************************************************************************/
function SoundFX()
{	
	local float shift;
	local vector tempPath;

	tempPath = Vector( Rotation );
	shift = VSize( oldPath - tempPath );
	oldPath = tempPath;

	if( shift > 0.001 ) 
	if( FRand() < 0.3 )
		PlaySound( Overlay[ Rand( ArrayCount(Overlay) ) ], SLOT_NONE, 1.0, false, 1024 ,0.9 + FRand() * 0.2  );	
}

/*****************************************************************************
  FUNCTION:     SpawnSoundFX
*****************************************************************************/
function SpawnSoundFX()
{
	AmbientSound = Loop;
	PlaySound( PlasmaOn, SLOT_NONE, 1.0, false, 1024 ,1.0  ); 
}

/*****************************************************************************
  FUNCTION:     KillSoundFX
*****************************************************************************/
function KillSoundFX()
{
	AmbientSound = None;
	PlaySound( PlasmaOff, SLOT_NONE, 1.0, false, 1024,1.0  ); 
}

/*****************************************************************************
  FUNCTION:     SpawnShake
*****************************************************************************/
function SpawnShake()
{
	if( shake != None )
		return;
	shake = Spawn( class'CTV_Earthquake', self,, Location, );
	shake.Duration = 999999.0; // keep going till we specifically kill it
	shake.Magnitude = 0.4;
	shake.Radius = 50;
}

/*****************************************************************************
  FUNCTION:     Timer
*****************************************************************************/
function Timer()
{
	Kill();
}

/*****************************************************************************
  FUNCTION:     Kill
*****************************************************************************/
function Kill()
{
	if( bKilled )
		return;

	bKilled = True;
	MaxGenerated = Generated;
	LifeSpan = 0.5;
	KillRings();
	KillIgnition();
}

/*****************************************************************************
  FUNCTION:     KillShake
*****************************************************************************/
function KillShake()
{
	if( shake == None )
		return;
	shake.Destroy();
	shake = None;
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	wpn = CTV_Weapon( owner );

	SpawnIgnition();
	SpawnSoundFX();

	if( Pawn( Owner ) != None ) // if owned by a pawn
		SetTimer( 0.5, false );	// kill it quick - just a burst
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	KillShake();	
	KillSoundFX();

	if( !bKilled )
	{
		KillIgnition();
		KillRings();
	}

	Super.Destroyed();
}

/*****************************************************************************
  FUNCTION:     KillRings
*****************************************************************************/
function KillRings()
{
	local DS9_PlasmaThrower_Ring A;
	ForEach RadiusActors( class'DS9_PlasmaThrower_Ring', A, 200 )
		A.GotoState( 'QuickDeath' );
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/

