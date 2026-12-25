/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianWallTurret
*
*  Author        Michel de Messieres
*
*  Date          99-09-10
*********************************************************************************/

class DS9_CardassianWallTurret expands DS9_TurretGun;

#exec MESH C3DIMPORT MESH=TurretBase C3DFILE=MODELS\DS9_CardassianWallTurret.c3d

var() float  MaxAttackRange;                    // Max Range to target enemy
var() float  MaxFieldOfViewInDegrees;			// gun can only fire within this field of view
var() float  Health;                            // initial health (modified as we get damaged)
var() float  OpenToFireDelay;
var() float  MinFireSpacing;
var() float  MaxFireSpacing;
var() int	 NumFiresInBurst;
var() float  AverageBurstSpacing;
var() float  WaitToCloseDelay;
var() bool   bShootsEveryone;

var   float	 FireTimeout;                       // how many seconds until we try to fire the gun
var   float	 CosMaxFieldOfView;                 // cosine of MaxFieldOfViewInDegrees
var   float	 WaitScan;							// max = ScanDelay and counts down
var   float  ScanDelay;							// seconds between scans finding none
var	  vector FireLeft;							// offset to left muzzle
var   vector FireRight;							// offset to right muzzle
var	  bool   bRightFire;						// are we firing from right - if not use left
var	  float  Waiting;							// how long we have been waiting doing nothing
var   int	 FireCount;							// how many shots taken in this burst
var   int    LightFirePhase;					// tracks if this shot gets a light
var	  pawn	 Target;
var   int	 optimize;
var	  bool	 bActive;

var sound FireSnd[5], In, Out, Scan;
var bool bDidEvent;

#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Fire_1.wav	NAME=Fire1Sound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Fire_2.wav	NAME=Fire2Sound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Fire_3.wav	NAME=Fire3Sound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Fire_4.wav	NAME=Fire4Sound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Fire_5.wav	NAME=Fire5Sound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_In.wav		NAME=InSound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Out.wav		NAME=OutSound	GROUP="CardassianWallTurret"
#exec AUDIO IMPORT FILE=Sounds\DS9_CardassianWallTurret_Scan.wav	NAME=ScanSound	GROUP="CardassianWallTurret"

function PostBeginPlay()
{
	Multiskins[1] = Multiskins[0];
	Multiskins[2] = Multiskins[0];
	Multiskins[3] = Multiskins[0];	
	Super.PostBeginPlay();

    CosMaxFieldOfView = Cos(MaxFieldOfViewInDegrees * 0.5 * 0.017453292);               // second const converts degrees into radians

	GetFirePoints();
}

function Trigger( actor Other, pawn EventInstigator )
{
	bActive = ! bActive;
	GotoState( 'Dormant' );
}

function DoEvent()
{
	local Actor A;

	if( bDidEvent )
		return;

	bDidEvent = true;

	if( Event == '' )
		return;

	if ( Event != '' )
		foreach AllActors( class'Actor', A, Event )
			A.Trigger( self, Level.Player );
}

function GetFirePoints()
{
	local vector X, Y, Z, left, right;

	GetAxes( Rotation, X, Y, Z );

	left  = Vect( 5, -4, 14 ) * DrawScale;	// x is forward, y to right and left
	right = Vect( 5,  4, 14 ) * DrawScale;

	fireLeft	= Location + left.X  * X	+ left.Y  * Y	+ left.Z  * Z;
	fireRight	= Location + right.X * X	+ right.Y * Y	+ right.Z * Z; 
}

auto state Dormant
{
	event BeginState()
	{
		AmbientSound = None;
	}

	function Tick( float deltaTime )
	{
		if( bActive && SeeTarget() )
			GotoState( 'Firing' );
	}
}

state Firing
{
	event BeginState()
	{
		Waiting = 0;
	}

	function NewTimer()
	{
		SetTimer( MinFireSpacing + ( MaxFireSpacing - MinFireSpacing ) * FRand(), false );
	}

	function Tick( float deltaTime )
	{
		Waiting += deltaTime;

		if( Waiting > WaitToCloseDelay )
			GotoState( 'Firing', 'exit' );

		// if looking play some sporadic scanning sounds
		if( Waiting > 0.5 )
		{
			if( FRand() < 0.03 )
			{
				if( AmbientSound == None )
					AmbientSound = Scan;
				else
					AmbientSound = None;
			}
		}
		else // if tracking, play sounds when target moves
		{
			if( Target != none && VSize( Target.Velocity ) > 0 )
				AmbientSound = Scan;
			else
				AmbientSound = None;
		}
	 }

	function Timer()
	{
		if( SeeTarget() )
		{
			FireGun();
			Waiting = 0;
		}
	
		if( FireTimeOut == 0 )
			NewTimer();
		else
			SetTimer( FireTimeOut, false );
	}

	exit:
		Disable( 'Timer' );
		Waiting = -1000;	// so we don't repeat
		PlayAnim( 'On2Off' );
		PlaySound( In, Slot_None, 0.45, false, 1200, );
		FinishAnim();
		GotoState( 'Dormant' );

	begin:
		// tell the dlg input engine that we were triggered
		if( Level.DialogInput != None )
			Level.DialogInput.bTurretTriggered = true;
		

		Enable( 'Timer' );
		PlayAnim( 'Off2On' );
		PlaySound( Out, Slot_None, 0.45, false, 1200,  );
		Sleep( OpenToFireDelay ); // give a pause after open
		NewTimer();
}

function bool SeeTarget()
{
	local vector outVect;
	local Pawn A;

	// first check for player
	if( Level.Player.Health >= 0 )
	if ( CheckFOV( Location, Rotation, Level.Player, MaxAttackRange, CosMaxFieldOfView, outVect) > 0.0 )
	if( Level.Player.IsConspicuous > 0.0 || !Level.Player.IsA('DS9_KiraCard') || Target == Level.Player )
	{
		Target = Level.Player;
		DoEvent();
		return true;
	}

	if( Target == Level.Player )
		Target = None;

	if( ! bShootsEveryone )
	{
		Target = None;
		return false;
	}

	if( Target != None )
	{
		optimize = 20; // we always scan on next pass if we lose this pawn

		if( Target.Health <= 0 )
			Target = None;	// don't shoot dead player
		else if ( CheckFOV( Location, Rotation, Target, MaxAttackRange, CosMaxFieldOfView, outVect) > 0.0 )
			return true;	// in view
	}

	Target = None;

	// occasionally scan for a target
	++optimize;

	if( optimize > 20 )
	{
		optimize = 0;

		foreach RadiusActors( class'Pawn', A, MaxAttackRange )
		{
			if ( CheckFOV( Location, Rotation, A, MaxAttackRange, CosMaxFieldOfView, outVect) > 0.0 )
			{
				Target = A;
				break;
			}
		}
	}

	if( Target == None )
		return false;
	else
		return true;
}

function FireGun()
{	
	local Vector MuzzleLocation;
	local DS9_CardassianWallTurretFX theShot;

	if( Target == None )
		return;

	++LightFirePhase;

	if(LightFirePhase > 6 )
		LightFirePhase = 0;

	bRightFire = ! bRightFire; // alternate which muzzle we fire from

	// determine the location of the muzzle
	if( bRightFire )
		MuzzleLocation = FireRight;
	else
		MuzzleLocation = FireLeft;

    theShot = Spawn( Class'DS9_CardassianWallTurretFX', self,, MuzzleLocation, Rotator( Target.Location - MuzzleLocation ) );

	if( LightFirePhase != 0 )
	{
		theShot.LightType   = LT_None;
		theShot.LightEffect = LE_None;
	}

    Spawn( Class'DS9_CardassianWallTurretMuzzleFlash', self,, MuzzleLocation, Rotator( Target.Location - MuzzleLocation ) );

	PlayAnim( 'Revolve', 1.3 );  // turret muzzles revolve to load next charge

	PlaySound( FireSnd[ Rand( ArrayCount(FireSnd) ) ], Slot_None, 1.0, false, 2048 );

	++FireCount;

	if( FireCount >= NumFiresInBurst )
	{
		FireCount = 0;
		FireTimeOut = AverageBurstSpacing;
		NumFiresInBurst = 4 + 4 * FRand();
	}
	else
		FireTimeOut = 0;
}

function TakeDamage(int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentum, name damageType)
{
	DoEvent();

    Health -= NDamage;

    if(Health <= 0)
	{
		Spawn( class'Explo.Corner_Explosion', self,, Location + Vector( Rotation ) * 5, Rotation );	
        Destroy();
	}
}

function GetTricorderFOVData( out float theFov, out float theRange )
{
	theFOV = MaxFieldOfViewInDegrees;
	theRange = MaxAttackRange;
}



