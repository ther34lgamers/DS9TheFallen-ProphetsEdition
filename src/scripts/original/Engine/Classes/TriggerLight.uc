//=============================================================================
// TriggerLight.
// A lightsource which can be triggered on or off.
//=============================================================================
class TriggerLight extends Light
	native;

/*
	USAGE:

		RampUpTime - Time it takes light to fade from on to off & vice versa. (Seconds)

		bInitiallyOn - Whether the light is initially on or off. (true = on)

		RemainOnTime - Time for light to remain on after being triggered& vice versa (seconds)

		bUnTriggerToggles - Whether Untriggering the trigger toggles the light switch.
							ie. if the player touches the trigger the light turns on,
							when he untouches the trigger it turns off.
*/

//-----------------------------------------------------------------------------
// Variables.

var() float RampUpTime;        // Time light takes to change from off to on.
var() float RampDownTime;		// Time light takes to turn from on to off (if negative, uses RampUpTime, legacy reasons)
var() bool  bInitiallyOn;      // Whether it's initially on.
var() float RemainOnTime;      // How long to stay on before turning off again
var() bool	bUnTriggerToggles; // Whether the Untrigger event toggle the light state

var   float InitialBrightness; // Initial brightness.
var   float Alpha;

//-----------------------------------------------------------------------------
// Engine functions.

// Called at start of gameplay.
//--------------------------------
simulated function PostBeginPlay()
//--------------------------------
{
	Disable( 'Tick' );

	// Set initial brightness
	InitialBrightness = LightBrightness;
	if( !bInitiallyOn )
	{
		LightBrightness = 0;
		Alpha = 0.0;
	}
	else
	{
		Alpha = 1.0;
	}
}

// Called whenever time passes and the light is turning on or off.
//--------------------------------
function Tick( float DeltaTime )
//--------------------------------
{
	local float LightDelta;

	LightDelta = 1.0;

	// ramping up
	if ( bInitiallyOn )
	{
		if ( RampUpTime > 0.0 )
			LightDelta = DeltaTime / RampUpTime;
		Alpha += LightDelta;
		if ( Alpha >= 1.0 )
		{
			Alpha = 1.0;
			Disable( 'Tick' );
		}
	}
	else
	{
		if ( RampDownTime > 0.0 )
			LightDelta = DeltaTime / RampDownTime;
		else if ( RampUpTime > 0.0 )
			LightDelta = DeltaTime / RampUpTime;
		Alpha -= LightDelta;
		if ( Alpha <= 0.0 )
		{
			Alpha = 0.0;
			Disable( 'Tick' );
		}
	}

	LightBrightness = InitialBrightness * Alpha;

	// Tell the light manager to consider this light dynamic because it has changed
	LastRenderTime = Level.TimeSeconds;
//	bLightChanged = true;
}

// Hit the switch
//--------------------------------
function FlickSwitch()
//--------------------------------
{
	if ( TimerRate > 0.0 )
		return;

	// Toggle after a certain amount of time?
	if ( RemainOnTime > 0.0 )
		SetTimer( RemainOnTime, false );
	bInitiallyOn = !bInitiallyOn;
	Enable( 'Tick' );
}

//--------------------------------
function Trigger( actor Other, pawn EventInstigator )
//--------------------------------
{
	FlickSwitch();
}

//--------------------------------
function UnTrigger( actor Other, pawn EventInstigator )
//--------------------------------
{
	if ( bUnTriggerToggles )
		FlickSwitch();
}

//--------------------------------
function Timer () 
//--------------------------------
{
	FlickSwitch();
	SetTimer( 0.0, False);
}

// Legacy code
//--------------------------------
state() TriggerTurnsOn
//--------------------------------
{
}

//--------------------------------
