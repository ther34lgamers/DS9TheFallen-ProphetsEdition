//=============================================================================
// CTV_SparkBurst - MDM.
//=============================================================================
class CTV_SparkBurst expands CTVE_Sparks;

auto state run
{
	function Tick( float deltaTime )
	{
	}

begin:
	SparkTick( 0.1 ); // spawns 1 burst
	LifeSpan = SparkLife + SparkLifeVariance + 1.0;
	Sleep( 0.01 );
	LightType = LT_None; // shut off the light
}

