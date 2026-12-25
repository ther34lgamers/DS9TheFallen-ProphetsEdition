/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Communication
*
*  Author        Michel de Messieres
*
*  Description   Handles hailing
*
*********************************************************************************/

class CTVE_Communication expands CTVE_Engine;

#exec TEXTURE IMPORT NAME=CTVE_CommunicationIcon FILE=Textures\EI_Hail.pcx

var(Communicate) name Sisko_Tag;
var(Communicate) name Worf_Tag;
var(Communicate) name Kira_Tag;
var(Communicate) name Obrien_Tag;
var(Communicate) name Dax_Tag;
var(Communicate) name Bashir_Tag;
var(Communicate) name Odo_Tag;
var(Communicate) name Garak_Tag;
var(Communicate) name Obanak_Tag;

var() bool bValidIfPlayerInSameZone;

var name TalkTo;

//-------------------
function bool IsValid()
//-------------------
{
	local vector v;

	if( bValidIfPlayerInSameZone )
	{
		if( Region.Zone == Level.Player.Region.Zone )
			return true;
	}
	else
	{
		v = Level.Player.Location - Location;

		if( v.Z < CollisionHeight + Level.Player.CollisionHeight && v.Z > -CollisionHeight - Level.Player.CollisionHeight )
		{
			if( VSize2D( v ) < CollisionRadius + Level.Player.CollisionRadius )
				return true;
		}
	}

	return false;
}

/*****************************************************************************
  FUNCTION:     Execute   
*****************************************************************************/
function Execute( name targetName )
{
	TalkTo = targetName;
	SetTimer( 0.4, false );
}

function Timer()
{
	switch( TalkTo )
	{
		case 'SKO':
			Level.Player.PlayDialog( "HAL", Sisko_Tag,	TalkTo );
			break;
		case 'WRF':
			Level.Player.PlayDialog( "HAL", Worf_Tag,	TalkTo );
			break;
		case 'KRA':
			Level.Player.PlayDialog( "HAL", Kira_Tag,	TalkTo );
			break;
		case 'OBN':
			Level.Player.PlayDialog( "HAL", Obrien_Tag,	TalkTo );
			break;
		case 'DAX':
			Level.Player.PlayDialog( "HAL", Dax_Tag,	TalkTo );
			break;		
		case 'BSR':
			Level.Player.PlayDialog( "HAL", Bashir_Tag,	TalkTo );
			break;		
		case 'ODO':
			Level.Player.PlayDialog( "HAL", Odo_Tag,	TalkTo );
			break;		
		case 'GRK':
			Level.Player.PlayDialog( "HAL", Garak_Tag,	TalkTo );
			break;			
		case 'OBK':
			Level.Player.PlayDialog( "HAL", Obanak_Tag,	TalkTo );
			break;
	}
}

/*****************************************************************************
  FUNCTION:        DefaultProperties
*****************************************************************************/

defaultproperties
{
      bHidden=True
      Style=2
      Texture=Texture'Engine.CTVE_CommunicationIcon'
      CollisionRadius=128.000000
      bCollideActors=True
}
