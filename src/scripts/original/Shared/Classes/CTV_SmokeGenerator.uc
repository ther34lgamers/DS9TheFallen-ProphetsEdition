//=============================================================================
// CTV_SmokeGenerator.
//=============================================================================
class CTV_SmokeGenerator extends CTVE_Generator;

// See CTVE_Generator for a description of workings

var() bool bOptimized;	// to turn on a simpler physics state for smoke which doesn't use all generator options- Michel

function CreateInitialActor()
{
	Super.CreateInitialActor();

	if( bOptimized )
		InitialActor.SetPhysics( PHYS_Smoke );	// doesn't use all generator options
}


function Tick( float deltaTime )
{
	if( Lifespan > 0 )
		MaxScaleGlow = LifeSpan - 1.0;
}

