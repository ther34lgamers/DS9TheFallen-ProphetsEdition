
//=============================================================================
//
//	DS9_PhaseGrenade
//
//=============================================================================

class DS9_PhaseGrenade expands Projectile;


//=============================================================================
//
//	Resources
//
//=============================================================================

//<NOTE><WIP> ALL RESOURCES ARE TEMPORARY

// Audio
#exec AUDIO IMPORT FILE="Sounds\DS9_GrenadeBounce_1.wav" NAME=Bounce1Snd GROUP="Grenade"
#exec AUDIO IMPORT FILE="Sounds\DS9_GrenadeBounce_2.wav" NAME=Bounce2Snd GROUP="Grenade"
#exec AUDIO IMPORT FILE="Sounds\DS9_GrenadeBounce_3.wav" NAME=Bounce3Snd GROUP="Grenade"


// ART - model+textures

#exec MESH C3DIMPORT MESH=DS9_PhaseGrenade C3DFILE=MODELS\DS9_PhaseGrenade.c3d

/*
#exec MESH IMPORT MESH=DS9_PhotonGrenade ANIVFILE=MODELS\DS9_PhotonGrenade_a.3d DATAFILE=MODELS\DS9_PhotonGrenade_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=DS9_PhotonGrenade X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=DS9_PhotonGrenade SEQ=All                      STARTFRAME=0 NUMFRAMES=100
#exec MESH SEQUENCE MESH=DS9_PhotonGrenade SEQ=DS9_PhotonGrenade        STARTFRAME=0 NUMFRAMES=100

#exec MESHMAP NEW   MESHMAP=DS9_PhotonGrenade MESH=DS9_PhotonGrenade
#exec MESHMAP SCALE MESHMAP=DS9_PhotonGrenade X=2.0 Y=2.0 Z=2.0

#exec TEXTURE IMPORT NAME=JDS9_PhotonGrenade_01 FILE=Textures\DS9_PhotonGrenade_01.PCX GROUP=Skins FLAGS=2	//Material #25

#exec MESHMAP SETTEXTURE MESHMAP=DS9_PhotonGrenade NUM=1 TEXTURE=JDS9_PhotonGrenade_01
*/

//=============================================================================
//
//	Global Variables ( Global to this class )
//
//=============================================================================
// Audio
var sound Bounce1, Bounce2, Bounce3;

// General
var bool	bHitActor;
var vector	InitialDir;
var float	MagnitudeVel,Count;

var bool	bOnGround;
var bool	SurfaceNormal;
var float	WallTime;
var float	BaseOffset;
var	int		TotalFragments;
var int		Fragments;

var bool	bCanHitOwner;
var bool    bFirstBounceSound;

var rotator Spin;

var vector	startVec;
//=============================================================================
//
//	Function Definitions
//
//=============================================================================
simulated function PostBeginPlay()
{
	local Vector	X,Y,Z;
	local Rotator	RandRot;

	SearchForObjectsToAlert();

	StartVec = location;

	// call the super before anything else is done
	Super.PostBeginPlay();

	if( Pawn( Instigator ) != None )
	{
		GetAxes(Pawn( Instigator ).ViewRotation,X,Y,Z);
		Velocity = X * (Instigator.Velocity Dot X)*0.4 + Vector(Rotation) * Speed + FRand() * 100 * Vector(Rotation);
		Velocity.z += 210;
	}

	SetTimer((LifeSpan + FRand()) * 0.25, FALSE);		// Grenade starts out not armed
	RandRot.Pitch = FRand() * 1400 - 700;
	RandRot.Yaw = FRand() * 1400 - 700;
	RandRot.Roll = FRand() * 1400 - 700;
//	BroadCastMessage("Velocity = "$Velocity);
	Velocity = Velocity >> RandRot;
//	BroadCastMessage("Velocity >> = "$Velocity);

	if( DS9_PawnAI(Owner) != None &&  DS9_PawnAI(Owner).Enemy != None )
	{
		Velocity.X = Velocity.X * (Vsize(DS9_PawnAI(Owner).Enemy.Location - Location ) / 600 );
		Velocity.Y = Velocity.Y * (Vsize(DS9_PawnAI(Owner).Enemy.Location - Location ) / 600 );
	}

	RandSpin(50000);
	bCanHitOwner = FALSE;						// can't throw the grenade into yourself

	Spin = RandRot;
	Spin.Roll = 0; // 2 axes is enough, 3 too much
}

simulated function BeginPlay()
{
	// set the smoke level
//	if ( Level.bHighDetailMode ) 
//		SmokeRate = 0.03;
//	else
//		SmokeRate = 0.15;	
}


function SearchForObjectsToAlert()
{
	local pawn		Next;
	local vector	T1;

	Next = Level.PawnList;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') )
		if ( Next.Health > 0 )
		{
			t1 = Next.Location - Self.Location;
			if ( t1.x*t1.x + t1.y*t1.y + t1.z*t1.z < 2048*2048 ) 
				CTV_AiPawn(Next).AddToHazardList(Self);
		}

		Next = Next.NextPawn;
	}
}


function SearchForObjectsToNotify()
{
	local pawn		Next;
	local vector	T1;

	Next = Level.PawnList;

	While ( Next != None )
	{
		if ( Next.IsA('CTV_AiPawn') )
		if ( Next.Health > 0 )
		{
			CTV_AiPawn(Next).RemoveFromHazardList(Self);
		}
		Next = Next.NextPawn;
	}
}

event Timer()
{
	SearchForObjectsToNotify();
	Explosion(Location+Vect(0,0,1)*16);
}

event Tick(float deltatime)
{
	Count += DeltaTime;

	SetRotation( Rotation + Spin );
}

event Landed( vector HitNormal )
{
	HitWall(HitNormal, None);
}

event ProcessTouch( actor Other, vector HitLocation )
{
//	BroadCastMessage("GRENADE : ProcessTouch");
//	log("GRENADE : ProcessTouch");
	if ( (Other != Instigator) || bCanHitOwner )
	{
		SearchForObjectsToNotify();
		Explosion(HitLocation);
	}
}

event HitWall( vector HitNormal, actor Wall)
{
	local float BounceVolume;

	bCanHitOwner = TRUE;
	Velocity = 0.5 * (( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);	// reflect off wall with dampening
	RandSpin(50000);
	Speed = VSize(Velocity);
	Mass += Mass*1.6;

	if ( Velocity.z > 400 )
		Velocity.z = 0.5 * (400 + Velocity.z);
	else if ( Speed < 20 )
	{
		bBounce = FALSE;
		SetPhysics(PHYS_None);
		Spin.Yaw=0;
		Spin.Pitch=0;
		Spin.Roll=0;
	}

	BounceVolume = Abs( Velocity.Z ) / 140;

	if( bFirstBounceSound )
		PlaySound( Bounce1, SLOT_None, BounceVolume );
	else
		PlaySound( Bounce2, SLOT_None, BounceVolume );

	bFirstBounceSound = !bFirstBounceSound;
}

function Explosion( Vector HitLocation )
{
//	BroadCastMessage("Grenade Travelled -"$VSize(Location - StartVec));

	if (FRand() < 0.01 )	// 1% chance of a dud
	{
		Destroy();
		return;
	}

//	Log("GRENADE : MomentumTransfer = "$MomentumTransfer);	
	HurtRadius(damage, 200, 'Exploded', MomentumTransfer, Location);

	Spawn( class'Explo.Grenade_Explosion',,, HitLocation, Rotator(HitLocation));

	Destroy();	// now destroy the grenade and create fragments

//	PlayExplosion();

//	BroadCastMessage("AFTER DESTROY");

}


event Bump( actor other )
{
//	BroadCastMessage("GRENADE BUMP");
//	log("GRENADE : Bump");
	if ( other != self && other != Owner )
	{
		SearchForObjectsToNotify();
		Explosion(other.location);
	}
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================



