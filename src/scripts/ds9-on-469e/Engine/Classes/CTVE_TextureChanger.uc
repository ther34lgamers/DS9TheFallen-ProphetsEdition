/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_TextureChanger
*
*  Author        Michel de Messieres
*
*  Date          00-03-16
*********************************************************************************/

/*********************************************************************************
						Instructions

	Set SwitchTexture to the texture you want to change to.

	Position the CTVE_TextureChanger so it points at the texture to change.
	( Note: You don't have to position the actor right against the wall - it can be as far away as you want )

	You can also alter the polyflags of the surface(s). Set the variable
	"XORPolyFlags" to the value that represents the bitmask of the PolyFlags that
	you need to alter. The most common values are:

	PF_Masked			= 2,		// Poly should be drawn masked.
	PF_Translucent	 	= 4,		// Poly is transparent.
	PF_AutoUPan		 	= 512,		// Automatically pans in U direction.
	PF_AutoVPan 		= 1024,		// Automatically pans in V direction.
	PF_BigWavy 			= 4096,		// Poly has a big wavy pattern in it.
	PF_SmallWavy		= 8192,		// Small wavy pattern (for water/enviro reflection).
	PF_SpecialLit		= 1048576,	// Only speciallit lights apply to this poly.
	PF_Unlit			= 4194304,	// Unlit.
	PF_Mirrored			= 134217728 // Reflective surface.

	If you want to toggle more than one of these, add the two numbers together and
	enter this value in XORPolyFlags.

*********************************************************************************/

class CTVE_TextureChanger expands CTVE_Engine;
	
var( CTVE_TextureChanger ) Texture SwitchTexture;
var( CTVE_TextureChanger ) bool bReplaceAllWorld;
var( CTVE_TextureChanger ) int	XORPolyFlags;

var bool bSwitched;	// did we do the switch

var Texture OldTexture;

function Trigger( actor Other, pawn EventInstigator )
{
	if( bSwitched )
	{
		bSwitched = False;
		SetSurfaceTexture( Location, Location + Vector( Rotation ) * 65535, OldTexture, bReplaceAllWorld, XORPolyFlags );
	}
	else
	{
		bSwitched = True;
		SetSurfaceTexture( Location, Location + Vector( Rotation ) * 65535, SwitchTexture, bReplaceAllWorld, XORPolyFlags );
		OldTexture = HitTexture;
	}
}

defaultproperties
{
      bHidden=True
      bDirectional=True
}
