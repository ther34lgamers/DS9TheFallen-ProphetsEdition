/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FedIsolinearChipBank
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class DS9_FedIsolinearChipBank expands DS9_FedIsolinearChipDevice
	abstract;

var Texture NewTexture;

state EatChip
{
	function Tick( float deltaTime )
	{
	}

	function BeginState()
	{
			chip.GotoState( 'InBank' );
			GotoState( 'Finished' );		
	}
}

state Processing
{
	function BeginState()
	{
		SwapTexture();
		Super.BeginState();
	}
}

function SwapTexture()
{
	local vector source;
	local vector X, Y, Z;
	local vector shift;
	GetAxes( Rotation, X, Y, Z );

	shift = Y + Z;
	shift.Z = 0;
	shift *= 4;

	source = Location + Vector( Rotation ) * 50 + shift;	// have to move off hole

	SetSurfaceTexture( source, source - Vector( Rotation ) * 200, NewTexture, false );
}

function SetUpChipSlide()
{ 
	local vector v;
	local rotator r;
	local vector align;

	r = Rotation; 

	align = Vector( r );
	align /= VSize( align );

	v = Location; 

	r.Yaw += 65536/2;		// chip mesh was designed orientated incorrectly by yaw 180
	if( r.Yaw > 65535 )
		r.Yaw -= 65536;

	r.Roll += 65536 / 4;
	chip.SetRotation( r ); // only need to do this once here

	StartSlide = v;
	EndSlide = v - align * 15;	
}

/*****************************************************************************
  FUNCTION:     IKPosition	- So IK knows where to go
*****************************************************************************/
function bool IKPosition( out Vector loc, out Rotator rot )
{ 
	loc = Location;

	rot = Rotation;
	rot.Yaw += 65536/2;		
	if( rot.Yaw > 65535 )
		rot.Yaw -= 65536;

	return true;
}

