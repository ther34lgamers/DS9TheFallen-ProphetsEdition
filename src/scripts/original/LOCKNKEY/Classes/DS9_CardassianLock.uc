/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianLock
*
*  Author        Michel de Messieres
*
*  Date          00-03-31
*********************************************************************************/

class DS9_CardassianLock expands DS9_SecurityCardDevice
	abstract;

#exec TEXTURE IMPORT NAME=DS9_CardassianLock FILE=Textures\Cardalrmbx.flc

var(DS9_CardassianLock) float OpenRange;

var int OptimizeTick;
var bool bOpen;
var float waitClose;

function String GetBumpMessage()
{
	local string str;

	str = Bump1 $ " ";

	if( levelCode >= 4 && levelCode <= 6 ) // science card
		str = str $ ( levelCode - 3 );
	else
		str = str $ levelCode;

	str = str $ " ";

	if( LevelCode <= 3 )
		str = str $ MilitaryPass;		// level 1,2,3
	else		
		str = str $ SciencePass;		// level 4,5,6
				
	str = str $ " ";
	str = str $ Bump2;

	return( str );
}

/*****************************************************************************
  FUNCTION:     GetLevelString
*****************************************************************************/
function String GetLevelString()
{
	local string str;
	str = TricorderBig1 $ " ";

	if( levelCode >= 4 && levelCode <= 6 ) // science card
		str = str $ ( levelCode - 3 );
	else
		str = str $ levelCode;
	str = str $ " ";

	if( LevelCode <= 3 )
		str = str $ MilitaryPass;		// level 1,2,3
	else		
		str = str $ SciencePass;		// level 4,5,6

	return ( str );
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	OptimizeTick = Rand( 20 );

	SetFlickSpeed( Texture'DS9_CardassianLock' , 0.33 );


	bOpen = true;
	Close();
}

function Tick( float deltaTime )
{
	local vector center;

	Super.Tick( deltaTime );

	++OptimizeTick;

	if( OptimizeTick > 20 )
	{
		OptimizeTick = 0;

		center = Location + Vector( Rotation ) * OpenRange;

		if( VSize( Level.Player.Location - center ) < OpenRange )
			Open();
		else if( waitClose <= 0 )
			Close();
	}

	if( waitClose > 0 )
		waitClose -= deltaTime;
}

function Activate()
{
	if( !bOpen )
		Open();

	Super.Activate();
}

function Open()
{
	if( bOpen )
		return;

	PlaySound( sound'DS9.DS9_FederationPhaserMine_ServoSound', Slot_None, 0.15 );

	FliTexture'DS9_CardassianLock'.Mode = Play_Loop;

	waitClose = 4.0;

	PlayAnim( 'Open', 1 );
	bOpen = true;
}

function Close()
{
	if( ! bOpen )
		return;

	PlaySound( sound'DS9.DS9_FederationPhaserMine_ServoSound', Slot_None, 0.1 );

	PlayAnim( 'Close', 1 );
	bOpen = false;
}

