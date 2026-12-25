//=============================================================================
// DS9_Inductor - Michel
//
//=============================================================================
class DS9_Inductor expands PickUp;

#exec TEXTURE IMPORT NAME=I_DS9_Inductor FILE=TEXTURES\PM3.flc GROUP="Icons" MIPS=OFF

#exec TEXTURE IMPORT NAME=DS9_Inductor_On FILE=TEXTURES\M3InductorTpOn.pcx 

#exec MESH C3DIMPORT MESH=DS9_Inductor C3DFILE=MODELS\DS9_Inductor.c3d

var( DS9_Inductor ) float CloseEnough;

var localized string PlacedInductor;
var localized string NoInductorClose;

var vector BeginSlide, EndSlide;
var float percent;
var DS9_InductorSlot theSlot;

function PlaceInductor( vector Loc, Rotator Rot )
{
	// become one with the inductor
	DropFrom( Level.Player.Location );		// player no longer has inductor
	SetPhysics( PHYS_None );				// we are fully controlled
	BeginSlide = Loc;
	EndSlide = Loc - Vector( Rot ) * 18;
	SetRotation( Rot );
	GotoState( 'Sliding' );					// can't be picked up again
}


state Sliding
{
	function Tick( float deltaTime )
	{
		SetLocation( BeginSlide + ( EndSlide - BeginSlide ) * percent );
		percent += deltaTime * 0.33;
		if( percent > 1.0 )
			GotoState( 'Finished' );
	}
}

state Finished
{
	function Tick( float deltaTime )
	{

	}

	function BeginState()
	{
		theSlot.DoTrigger();
		MultiSkins[1] = Texture'DS9_Inductor_On';

	}
}

function Activate()
{
	local DS9_InductorSlot A,B;

	RenderDetail = RD_Low_HardWareOnly;

	ForEach RadiusActors( class'DS9_InductorSlot', B, CloseEnough, Level.Player.Location )
	{
		A = B;	// dummy line or foreach fails to execute and I get a none, curses!
	}

	if( A == None )
	{
		HudMessage( NoInductorClose );
		return;
	}

	HudMessage( PlacedInductor );

	theSlot = A;

	PlaceInductor( A.Location, A.Rotation );
}

