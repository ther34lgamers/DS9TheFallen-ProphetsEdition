/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SecurityCardSpecial
*
*  Author        Michel de Messieres
*
*  Date          00-03-02
*
*  Portability   Platform dependent (unreal)
*
*  Description   This is the light component which is used in Kira's cell
*
*********************************************************************************/

class DS9_SecurityCardSpecial expands DS9_SecurityCard;

#exec MESH C3DIMPORT MESH=DS9_SecurityCardSpecial C3DFILE=MODELS\LightComponent.c3d

#exec TEXTURE IMPORT NAME=DS9_SecurityCardSpecial FILE=Textures\I_JemComponent.flc Mips=Off Mask=Off Flags=2

auto state FallingToGround
{
	function BeginState()
	{
		Velocity = Vector( Rotation ) * 50;
	}

	event Landed( Vector HitNormal )
	{
		SetPhysics( PHYS_None );
		GotoState( 'PickUp' );	// now we can pick it up
	}
}

function String GetReportText()
{
	return TricorderName;
}

function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return TricorderBig1;
			break;
		case 3:
			return TricorderBig2;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}

