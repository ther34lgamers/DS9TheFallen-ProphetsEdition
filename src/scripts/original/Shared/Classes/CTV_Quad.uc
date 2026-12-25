/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_Quad
*
*  Author        Lee Cooper
*
*  Date          99-08-09
*
*  Portability   Platform dependent (unreal)
*
*  Description   Quad object.
*
*********************************************************************************/

class CTV_Quad expands Effects
	abstract;

#exec MESH IMPORT MESH=CTV_Quad ANIVFILE=MODELS\CTV_Quad_a.3d DATAFILE=MODELS\CTV_Quad_d.3d X=0 Y=0 Z=0 ZEROTEX=1
#exec MESH ORIGIN MESH=CTV_Quad X=0 Y=0 Z=0 YAW=-64

#exec MESH SEQUENCE MESH=CTV_Quad SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=CTV_Quad SEQ=base                     STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=CTV_Quad MESH=CTV_Quad
#exec MESHMAP SCALE MESHMAP=CTV_Quad X=0.1 Y=0.1 Z=0.2

//-------------------------------------------

var bool bStickToOwner;

var bool bFadeWhenDying;
var bool bScaleWhenDying;

//-------------------------------------------

//*******************
auto state Alive
//*******************
{
	function Tick(float DeltaTime)
	{
		if ( bStickToOwner )
			SetLocation( Owner.Location );
	}

Begin:
}

//*******************
state Die
//*******************
{
	function Tick(float DeltaTime)
	{
		if ( bStickToOwner && Owner != None )
			SetLocation( Owner.Location );

		if ( bScaleWhenDying ) DrawScale *= 0.5;
		if ( bFadeWhenDying ) ScaleGlow *= 0.5;

		if ( (DrawScale < 0.001) || (ScaleGlow < 0.001) )
			Destroy();
	}

Begin:
	if ( !bScaleWhenDying && !bFadeWhenDying ) Destroy();
}

//-------------------------------------------

