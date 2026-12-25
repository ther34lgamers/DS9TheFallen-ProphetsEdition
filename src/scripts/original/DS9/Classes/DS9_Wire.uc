//=============================================================================
// DS9_Wire.
//
// Michel de Messieres
//=============================================================================
class DS9_Wire expands Effects;

#exec MESH C3DIMPORT MESH=DS9_Wire C3DFILE=MODELS\DS9_Wire.c3d

var( DS9_Wire ) byte SparkLightHue;				// sets the flashing light
var( DS9_Wire ) Vector SparkColor;				// sets the color filter

var CTVE_Sparks sparks;

var vector ZAxis;

function PostBeginPlay()
{
	local vector x, y, z;

	GetAxes( Rotation, x, y, zAxis );

	sparks = Spawn( class'CTVE_Sparks', self, , Location, Rotator( zAxis * -1 )  );

	if( sparks == none )
		return;

	sparks.RangeWidth = 1;
	sparks.RangeHeight = 1;
	sparks.Color = SparkColor;
	sparks.LightHue = SparkLightHue;
	sparks.Speed = 150;
	sparks.SparkLife = 0.4;
	sparks.MaxWaitTime = 0.4;
}

auto state Wiggle
{
	begin:
		LoopAnim( 'wire1' );
}

function Tick( float deltaTime )
{
	local vector v;
	local rotator r;
	C3DGetAttachPtCoords( 'Spark', v, r );

	if( sparks != None )
	{
		sparks.SeedLocation = v;
		sparks.SetLocation( v );
		sparks.NewAngle( Rotator( Vect( 0,0,-1 ) + VRand() ) );
	}
}

function Destroyed()
{
	if( sparks != none )
		sparks.Destroy();
}

