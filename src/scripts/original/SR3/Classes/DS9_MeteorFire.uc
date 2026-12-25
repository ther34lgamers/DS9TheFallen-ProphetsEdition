/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MeteorFire
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/
class DS9_MeteorFire expands CTVE_Generator;

//#exec TEXTURE IMPORT NAME=DS9_MeteorFire FILE=Textures\SR3MeteorTrail02.PCX GROUP=Skins

var int Count;

/*****************************************************************************
  STATE:		Generating   
*****************************************************************************/
state Generating
{
	function Tick( float DeltaTime )
	{
		Global.Tick( DeltaTime );
		if( Generated < MaxGenerated || MaxGenerated == 0 )
		{
			++Count;
			if( Count > 1 )
			{
				Generate();
				Count = 0;
			}
		}
	}
}

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh   
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float ran;

	ran = FRand();

	MM.Velocity = Vect( 0, 0, 0 );

	MM.Texture = Texture'DS9_Meteor_Trail2';

	if( MM.LifeSpan > LifeSpan && LifeSpan != 0 )
		MM.LifeSpan = LifeSpan;

	MM.ScaleGlow = 1.0;
}

/*****************************************************************************
  FUNCTION:     defaultproperties   
*****************************************************************************/
