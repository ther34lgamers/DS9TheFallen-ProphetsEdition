/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_CardassianAlarm
*
*  Author        Michel de Messieres
*
*  Date          00-03-31
*********************************************************************************/
  
class DS9_CardassianAlarm expands DS9_SecurityCardDevice;

#exec MESH C3DIMPORT MESH=DS9_CardassianAlarm C3DFILE=MODELS\DS9_CardassianAlarmBox.c3d
#exec TEXTURE IMPORT NAME=DS9_CardassianAlarm FILE=Textures\Cardalrmbx.flc
#exec TEXTURE IMPORT NAME=DS9_CardassianAlarmOff FILE=Textures\CardAlrmBoxLightsOff.pcx

#exec MESHMAP NEW MESHMAP=DS9_CardassianAlarm MESH=DS9_CardassianAlarm
#exec MESHMAP SETTEXTURE MESHMAP=DS9_CardassianAlarm NUM=0 TEXTURE=DS9_CardassianAlarmOff


var(DS9_CardassianLock) float OpenRange;

var int OptimizeTick;
var bool bOpen;
var float waitClose;

/*****************************************************************************
  FUNCTION:     GetReportText
*****************************************************************************/
function String GetReportText()
{
	return TricorderName;
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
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

function String GetBumpMessage()
{
	return Bump1;
}

function PostBeginPlay()
{
	Super.PostBeginPlay();

	OptimizeTick = Rand( 20 );

	SetFlickSpeed( Texture'DS9_CardassianAlarm', 0.33 );

	bOpen = true;	// so close animation will play for sure
	Close();

	MeshOff();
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

/*****************************************************************************
  FUNCTION:     MeshOn
*****************************************************************************/
function MeshOn()
{
	SetFlick( Texture'DS9_CardassianAlarm', Play_Loop );
	MultiSkins[0] = Texture'DS9_CardassianAlarm';
}

/*****************************************************************************
  FUNCTION:     MeshOff
*****************************************************************************/
function MeshOff()
{
	MultiSkins[0] = Texture'DS9_CardassianAlarmOff';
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

