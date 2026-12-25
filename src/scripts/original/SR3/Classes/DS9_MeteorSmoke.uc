/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_MeteorSmoke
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
class DS9_MeteorSmoke expands CTVE_Generator;

#exec TEXTURE IMPORT NAME=DS9_MeteorSmoke1 FILE=Textures\SR3Meteorsmoke03.PCX GROUP=Skins
#exec TEXTURE IMPORT NAME=DS9_MeteorSmoke2 FILE=Textures\SR3Meteorsmoke04.PCX GROUP=Skins
#exec TEXTURE IMPORT NAME=DS9_MeteorSmoke3 FILE=Textures\SR3Meteorsmoke05.PCX GROUP=Skins

var int Count;

/*****************************************************************************
  FUNCTION:     SetUpMultiMesh   
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	local float ran;

	ran = FRand();

	MM.Velocity = Vect( 0, 0, 0 );

	if( ran < 0.33 )
		MM.Texture = Texture'DS9_MeteorSmoke1';
	else if( ran < 0.66 )
		MM.Texture = Texture'DS9_MeteorSmoke2';
	else
		MM.Texture = Texture'DS9_MeteorSmoke3';

	if( MM.LifeSpan > LifeSpan && LifeSpan != 0 )
		MM.LifeSpan = LifeSpan;

	MM.ScaleGlow = 1.0;
}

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
	//		++Count;
	//		if( Count > 1 )
	//		{
				Generate();
	//			Count = 0;
	//		}
		}
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties   
*****************************************************************************/
