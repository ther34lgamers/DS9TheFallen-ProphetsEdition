//--------------------
class CTVE_MultiMesh expands CTVE_DllObject
//--------------------
	native;

// A Dynamically linked object that represents a drawable instance of an actor mesh or sprite
// Used primarily for particles

var float	Lifespan;
var Vector	Location;
var Rotator	Rotation;
var Vector	Velocity;
var Vector	Acceleration;
var float	DrawScale;
var float	ScaleGlow;
var Texture	Texture;
var vector  AxisScale;
var vector	ColorFilter;
var int		Style;

//var float	Persp,ScreenX,ScreenY,Z;
//var bool	Visible;

// these are variables to be used by TickMultiMesh for anything needed
var float   Phase;		
var float   Angle;
var float   Use1, Use2, Use3;
var vector  Vect1, Vect2;
var bool	bUse;	

// flag multimesh object as always visible
var bool bAlwaysVisible;	


// Creat a new MultiMesh object and initialize.
//----------------------------
function CTVE_MultiMesh New()
//----------------------------
{
	local Actor Owner;
	local CTVE_MultiMesh MM;

	MM = CTVE_MultiMesh(Create(class'CTVE_MultiMesh'));

	Owner = Actor(MM.Outer);
	if ( Owner != None )
	{
		MM.LifeSpan = Owner.LifeSpan;
		MM.Location = Owner.Location;
		MM.Rotation = Owner.Rotation;
		MM.Velocity = Owner.Velocity;
		MM.Acceleration = Owner.Acceleration;
		MM.DrawScale = Owner.DrawScale;
		MM.ScaleGlow = Owner.ScaleGlow;
		MM.Texture = Owner.Texture;
		MM.AxisScale = Owner.AxisScale;
		MM.ColorFilter = Owner.ColorFilter;
		MM.Style = Owner.Style;
	}
	else
		log("ERROR: Outer of DllObject is not an Actor" $self );

	return MM;
}

//----------------------------
function CTVE_MultiMesh NewUninitialized()	// use simple version for optimizations
//----------------------------
{
	local CTVE_MultiMesh MM;
	MM = CTVE_MultiMesh(Create(class'CTVE_MultiMesh'));
	return MM;
}

// Get the first object in the list. (Must ONLY be called on the head-dummy object)
//----------------------------
function CTVE_MultiMesh GetFirst()
//----------------------------
{
	return CTVE_MultiMesh(GetFirstObject());
}

// Get the next object in the list. (Must ONLY be called on the head-dummy object)
//----------------------------
function CTVE_MultiMesh GetNext()
//----------------------------
{
	return CTVE_MultiMesh(GetNextObject());
}

//TODO Give Z Sort option if software rendering (span buffering)

defaultproperties
{
      AxisScale=(X=1.000000,Y=1.000000,Z=1.000000)
      ColorFilter=(X=1.000000,Y=1.000000,Z=1.000000)
}
