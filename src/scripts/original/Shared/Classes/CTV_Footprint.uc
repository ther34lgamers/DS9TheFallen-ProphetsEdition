/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_Footprint
*
*  Author        Michel de Messieres
*
*********************************************************************************/

class CTV_Footprint expands CTV_Quad;

#exec TEXTURE IMPORT NAME=CTV_Footprint_Right FILE=Textures\RFootSnowPrint.pcx 
#exec TEXTURE IMPORT NAME=CTV_Footprint_Left  FILE=Textures\LFootSnowPrint.pcx 

auto state Alive
{
}

state Die
{
}

function RightFoot()
{
//	Skin = Texture'CTV_Footprint_Right';

	Skin = Texture'CTV_Footprint_Left';	// temp till I work out why CTVE_Quad casues huge CLI lag
}

function LeftFoot()
{
//	Skin = Texture'CTV_Footprint_Left';

	Skin = Texture'CTV_Footprint_Right';	// temp till I work out why CTVE_Quad causes huge CLI lag
}

