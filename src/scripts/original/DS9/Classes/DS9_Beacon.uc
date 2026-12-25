/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Beacon
*
*  Author        Michel de Messieres
*
*  Date          00-01-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   
* 
*********************************************************************************/

class DS9_Beacon expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_Beacon C3DFILE=MODELS\FedBeacon.c3d

#exec TEXTURE IMPORT NAME=DS9_Beacon_Flick1 FILE=Textures\FdBcn01.flc	 
#exec TEXTURE IMPORT NAME=DS9_Beacon_Flick2 FILE=Textures\BnLt.flc		

#exec MESHMAP NEW MESHMAP=DS9_Beacon MESH=DS9_Beacon
#exec MESHMAP SETTEXTURE MESHMAP=DS9_Beacon NUM=1 TEXTURE=DS9_Beacon_Flick1
#exec MESHMAP SETTEXTURE MESHMAP=DS9_Beacon NUM=2 TEXTURE=DS9_Beacon_Flick2

#exec AUDIO IMPORT FILE=Sounds\beacon_A.wav	NAME=DS9_Beacon_Loop

var int Health;
var() vector BeaconColor;
var bool bBeaconOn;

function bool ShowBeacon()
{
	return bBeaconOn;
}

function vector GetBeaconColor()
{
	return BeaconColor;
}

/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	// shut off the beacon
	FliTexture'DS9_Beacon_Flick1'.Rate = 0.001;
	FliTexture'DS9_Beacon_Flick2'.Rate = 0.001;

	AmbientSound = None;

	bBeaconOn = false;

	if( Level.Player.myHud != None )
	if( DS9_Hud( Level.Player.myHud ) != None )
		DS9_Hud( Level.Player.myHud ).ScanForSOSBeacons();
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	FliTexture'DS9_Beacon_Flick1'.Rate = 0.3333;
	FliTexture'DS9_Beacon_Flick2'.Rate = 0.3333;
}

/*****************************************************************************
  FUNCTION:     Spawned
*****************************************************************************/
function Spawned()
{
	if( Level.Player.myHud != None )
	if( DS9_Hud( Level.Player.myHud ) != None )
		DS9_Hud( Level.Player.myHud ).ScanForSOSBeacons();
}

/*****************************************************************************
  FUNCTION:     TakeDamage
*****************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation,
                                        Vector momentum, name damageType)
{
	return; // until lights are fixed

	switch( DamageType )
	{
		case 'stomped':
			return;
			break;
		default:
			Health -= NDamage;
			break;
	}

	if( Health <= 0 )
		BlowUp();
}

/*****************************************************************************
  FUNCTION:     BlowUp
*****************************************************************************/
function BlowUp()
{
	Spawn( class'DS9_ExplosionSound' );

	skinnedFrag( class'CTV_Fragment1', MultiSkins[0], Vect(20000,0,0), 0.2 + CollisionHeight / 100.0 + CollisionRadius / 100.0, 2 + CollisionHeight / 5 + CollisionRadius / 5 );

	if( Level.Player.myHud != None )
		Level.Player.myHud.HudEvent( 60 ); // tell hud beacons changed

	Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
