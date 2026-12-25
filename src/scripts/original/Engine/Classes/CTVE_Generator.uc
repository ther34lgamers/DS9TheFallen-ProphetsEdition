/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Generator
*
*  Author        Gary : Michel
*
*  Date          99-10-07
*
*  Portability   Platform dependent (unreal)
*
*  Description   General support class for multi-mesh systems
*
*				 For simple generators, the setup can be automatic by determing proper settings
*                For more complex setups, call MultiMeshSetUp( MultiMesh MM, short index )
*
*********************************************************************************/

class CTVE_Generator extends effects
	native;

/*******************************
****** EDITABLE VARIABLES ******
********************************/

/*********************
* GENERAL CONTROL ****
**********************/

var() class<actor> Type;				// Actor type to generate (Default = CTVE_Particle)
var() bool		bUseMultiMesh;			// Whether to generate a single-multimeshed actor (default), or unique actors
var() bool		bMultiMeshProcessor;	// Should each Mesh get a processing function ( default = false )

/*************************
* GENERATION CONTROL *****
**************************/

var() int		MaxGenerated;			// The maximum amount that can be generated before stopping. 0 = infinite (default). - Note: If bSingleBurst = true this is the size of the burst and should not be 0
var() float		Rate;					// Amount of time between generating actor. In Seconds ( 0.1 = Default )
										// Values of 0.0 means all actors are generated immediately.
var() float		RateVariance;			// next generate after Rate + RateVariance * FRand()
var() bool		bIsRepeatable;			// Whether the generation process repeats after maxgenerated is reached
var() float		RepeatRate;				// The minimum amount of time to wait before repeating. In Seconds
var() float		RepeatRateVariance;		// Next Repeat Time = RepeatRate + RepeatRateVariance * FRand()

/*********************
* LIFESPAN CONTROL ***
**********************/

var() float		ActorLifespan;			// The lifespan of each generated actor ( Def: 1.0 )
var() float		ActorLifespanVariance;	// ActorLifespan = ActorLifespan + ActorLifeSpanVariance * FRand() ( Def: 0 )

/*********************
* VELOCITY CONTROL ***
**********************/

var() float		Speed;					// Speed of actors when generated
var() float		SpeedVariance;			// Speed = Speed + SpeedVariance * FRand() 
var() float		DeltaSpeed;				// Change in speed / second
var() float		DirectionVariance;		// The variance from the standard direction. In degrees

/*********************
* SIZE CONTROL *******
**********************/

var() float		Size;					// Size of generated actor ( 1.0 = default )
var() float		SizeVariance;			// Size = Size + SizeVariance * FRand()
var() float		DeltaSize;				// Change in Size / second
var() bool      bFadeSize;				// if true, particle will fade away for last second

/*********************
* EXTERNAL FORCES ****
**********************/

var() bool		bIsWindy;				// Special effect that adjusts "Forces" to simulate blustery wind
var() vector	Forces;					// External forces applied to generated actors every tick. (0,0,-1) = normal gravity.

/*********************
* POSITION CONTROL ***
**********************/

var() vector	LocationVariance;		// The variation of each elements starting location

/*********************
* TRANSLUCENCY CONTROL
**********************/

var() bool		bFadeGlow;				// Should the particle fade over time ( default = yes )
var() float     MaxScaleGlow;			// max glow we fade from as we die

/*********************
* TRIGGER CONTROL ****
**********************/

var() bool		bIsTriggeredOn;			// Whether this generator starts at game startup (default) or is triggered.
var() bool		bIsTriggeredOff;		// Whether this generator turns off when the trigger is released

/*********************
* OVERRIDES **********
**********************/

var() Mesh		OverrideMesh;			// Set this to override the mesh attached to the generated class
var() Texture	OverrideTexture;		// Set this to override the texture attached to the generated class
var() EDrawType OverrideDrawType;		// Set this to override the DrawType attached to the generated class
var() ERenderStyle OverrideStyle;		// Set this to override the Style attached to the generated class

/*********************
* SPECIAL * **********
**********************/

var() int		NumAnimTextures;		// how many animated textures
var() Texture	AnimTexture[8];			// stores a list of animated textures
var() Texture   SpecialTexture;			// can use this to store a change texture for mm - like bubbles change to rings
var() Vector	SeedLocation;			// use to store a possible critical location, such as original spawn point ( water surface )

/*********************
* MM EVENT * *********
**********************/
var Vector	MMEventLocation;			// this only applies if the
var bool    bMMEvent;					// physics state manages it, currently only PHYS_Bubble

/*******************************
****** INTERNAL VARIABLES ******
********************************/

var   int		Generated;				// tracks the total particles generated
var   float		TimeToGenerate;			// tracks time to next generation
var   float		TimeToChangeWindDir;	// tracks time between wind changes
var   vector	WindDir;				// stores the current wind direction
var   vector	WindForce;				// stores the current wind force

var   actor		InitialActor;			// the actor which is multi-meshed

#exec TEXTURE IMPORT NAME=GeneratorIcon FILE=Textures\Generator.pcx GROUP=Effects // this is only a default purpose

/*****************************************************************************
  FUNCTION:     Tick
  DESCRIPTION:  Global Tick for Generator.   
*****************************************************************************/
function Tick( float DeltaTime )
{
	UpdateWind( DeltaTime );

	if( bMultiMeshProcessor )
		MultiMeshProcessor( DeltaTime );
}

/*****************************************************************************
  FUNCTION:     UpdateWind
  DESCRIPTION:  Update wind if time to do so.   
*****************************************************************************/
function UpdateWind( float DeltaTime )
{
	local vector WindDiff;

	if ( bIsWindy )
	{
		TimeToChangeWindDir -= DeltaTime;
		if ( TimeToChangeWindDir < 0 )
		{
			TimeToChangeWindDir = FRand() * 0.5;
			WindDir = VRand() * 100.0;
			WindDir.Z = 0.0;
		}
		WindDiff = (WindDir - WindForce) * FMax(1.0,TimeToChangeWindDir);
		WindForce += WindDiff;
	}
}

/*****************************************************************************
  FUNCTION:     CreateInitialActor
  DESCRIPTION:  Spawn the seed actor for the multi meshes.   
*****************************************************************************/
function CreateInitialActor()
{
	InitialActor = Spawn( Type, self,, Location );
	InitialActor.LifeSpan = 0.0;	// immortal
	InitialActor.bMultiMeshSlowFilter = bMultiMeshSlowFilter;
	InitialActor.bMultiMeshRenderInitial = bMultiMeshRenderInitial;
	InitialActor.ColorFilter = ColorFilter;

	if (OverrideMesh != None) 
		InitialActor.Mesh = OverrideMesh;
	if (OverrideTexture != None) 
		InitialActor.Texture = OverrideTexture;
	if (OverrideDrawType != DT_None ) 
		InitialActor.DrawType = OverrideDrawType;
	if (OverrideStyle != STY_None ) 
		InitialActor.Style = OverrideStyle;
}

/*****************************************************************************
  FUNCTION:     Generate   
  DESCRIPTION:  Creates 1 new element
*****************************************************************************/
function Generate()
{
	local actor a;
	local CTVE_MultiMesh MM;
	local rotator r;
	local vector StartOffset;
	local float DirVar;

	// Determine the Location Offset
	StartOffset.X = LocationVariance.X * (FRand() - 0.5) * 2;
	StartOffset.Y = LocationVariance.Y * (FRand() - 0.5) * 2;
	StartOffset.Z = LocationVariance.Z * (FRand() - 0.5) * 2;

	// Determine the Rotation which dictates particle's direction
	DirVar = DirectionVariance / 90 * 16384 * 2;
	r.Pitch = DirVar * (FRand() - 0.5);
	r.Roll  = DirVar * (FRand() - 0.5);
	r.Yaw   = DirVar * (FRand() - 0.5);

	if ( bUseMultiMesh )
	{
		if ( InitialActor == None )
			CreateInitialActor();

		MM = InitialActor.NewMultiMesh();
		MM.Location = Location + StartOffset;
		MM.DrawScale = Size + SizeVariance * FRand();
		MM.Velocity = vector( Rotation + r ) * (Speed + SpeedVariance * FRand());
		MM.Acceleration = Forces;
		MM.LifeSpan = ActorLifespan + FRand() * ActorLifespanVariance;
		MM.ScaleGlow = MaxScaleGlow;

		SetUpMultiMesh( MM, Generated );
	}
	else
	{
		a = Spawn( Type,self,, Location + StartOffset );
		a.DrawScale = Size + SizeVariance * FRand();
		a.Velocity = vector( Rotation + r ) * (Speed + SpeedVariance * FRand());
		a.Acceleration = Forces;
		a.LifeSpan = ActorLifespan + FRand() * ActorLifespanVariance;
		
		if (OverrideMesh != None) a.Mesh = OverrideMesh;
		if (OverrideTexture != None) a.Texture = OverrideTexture;
		if (OverrideDrawType != DT_None ) a.DrawType = OverrideDrawType;
		if (OverrideStyle != STY_None ) a.Style = OverrideStyle;
	}

	Generated++;

	TimeToGenerate = Rate + RateVariance * FRand();
}

/*****************************************************************************
  FUNCTION:     MultiMeshProcessor   
*****************************************************************************/
function MultiMeshProcessor( float DeltaTime )
{
	local CTVE_MultiMesh MM;

	if( InitialActor == None )
		return;
	if( InitialActor.MultiMesh == None )
		return;

	MM = InitialActor.MultiMesh.GetFirst();

	while( MM != None )
	{
		TickMultiMesh( MM, DeltaTime ); // general processing of each individual mesh		
		MM = InitialActor.MultiMesh.GetNext();
	}
}

/*****************************************************************************
  FUNCTION:     TickMultiMesh   
*****************************************************************************/
function TickMultiMesh( CTVE_MultiMesh MM, float DeltaTime )
{
	// this function may be defined by derived class
}

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh   
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	// this function may be defined by derived class
}

/*****************************************************************************
  EVENT:		Destroyed   
*****************************************************************************/
event Destroyed()
{
	if ( InitialActor != None )
		InitialActor.Destroy(); 
}

/*****************************************************************************
  STATE:		Start   
*****************************************************************************/
auto state Start
{
	function BeginState()
	{
		if ( !bIsTriggeredOn )
			GotoState('Generating');		// Start immediately if not triggered
		else
			GotoState('Dormant');			// Wait for a trigger
	}
}

/*****************************************************************************
  STATE:		Generating   
*****************************************************************************/
state Generating
{
	function Tick( float DeltaTime )
	{
		Global.Tick( DeltaTime );

		if( InitialActor != None )
			InitialActor.DisableShutdownForSomeTime( 3.0 ); // keep our child actor alive with us

		while ( MaxGenerated == 0 || Generated < MaxGenerated )
		{
			DeltaTime -= TimeToGenerate;
			if ( DeltaTime > 0.0 )
				Generate();
			else
			{
				TimeToGenerate = -DeltaTime;
				break;
			} 
		}
		
		if( Generated >= MaxGenerated && MaxGenerated != 0 )	
		{
			if ( bIsRepeatable )
				GotoState('Repeating');
			else
				GotoState('Destroying');
		}
	}

	function UnTrigger( actor Other, pawn EventInstigator )
	{
		Global.Untrigger( Other, EventInstigator );

		if ( bIsTriggeredOff )
			GotoState('Dormant');
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState('Dormant');	
	}

	function BeginState()
	{
		Generated = 0;	// start a new generation sequence
	}
}

/*****************************************************************************
  STATE:		Repeating   
*****************************************************************************/
state Repeating
{
	function Timer()
	{
		GotoState('Generating');
	}

	function UnTrigger( actor Other, pawn EventInstigator )
	{
		Global.Untrigger( Other, EventInstigator );

		if ( bIsTriggeredOff )
			GotoState('Dormant');
	}

	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState('Dormant');	
	}

	function BeginState()
	{
		SetTimer( RepeatRate + RepeatRateVariance * FRand(), false);
	}
}

/*****************************************************************************
  STATE:		Dormant   
*****************************************************************************/
state Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		Global.Trigger( Other, EventInstigator );

		if ( bIsTriggeredOn )
			GotoState('Generating');	
	}

	function BeginState()
	{
		SetTimer( 0.0, false);
	}
}

/*****************************************************************************
  STATE:		Destroying   
*****************************************************************************/
state Destroying
{
	function BeginState()
	{
		if( LifeSpan == 0 ) // if we already set it, leave it, don't recall
			LifeSpan = ActorLifeSpan + ActorLifespanVariance; // max possible life of remaining elements
	}
}

/*****************************************************************************
  FUNCTION:		defaultproperties   
*****************************************************************************/
