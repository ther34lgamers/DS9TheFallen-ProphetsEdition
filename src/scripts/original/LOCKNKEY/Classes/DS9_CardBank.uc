/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardBank
*
*  Author        Michel de Messieres
*
*  Date          99-12-12
*
*********************************************************************************/

class DS9_CardBank expands DS9_FedIsolinearChipBank
	abstract;

function SetUpChipSlide()
{ 
	local vector v;
	local vector align;

	align = Vector( Rotation );
	align /= VSize( align );

	v = Location; 

	chip.SetRotation( Rotation ); // only need to do this once here

	StartSlide = v;
	EndSlide = v - align * 22;	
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

