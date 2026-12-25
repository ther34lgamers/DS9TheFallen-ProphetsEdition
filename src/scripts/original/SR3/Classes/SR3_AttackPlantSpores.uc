/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_AttackPlantSpores
*
*  Author        Michel de Messieres
*
*  Date          99-11-20
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class SR3_AttackPlantSpores expands CTVE_Generator;

/************************************
** Editable Variables
*************************************/

var float CloudRadius;	// size of cloud
var int CloudDamage;	// damage from cloud

/************************************
** Internal Variables
*************************************/

var float HurtWaitTime;
var int	  TickWait;

/*****************************************************************************
  FUNCTION:		Tick
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function Tick( float DeltaTime )
{
	++TickWait;

	if( TickWait == 4 )
	{
		TickMultiMeshes( DeltaTime );
		TickWait = 0;
	}

	if( HurtWaitTime <= 0 )
	{
//		BroadCastMessage( "A" );
		if( VSize( Level.Player.Location - Location ) < CloudRadius + 40 )
		{
			Instigator = Level.Player;
			HurtRadius( CloudDamage, CloudRadius + 40, 'Exploded', 0, Location );
			HurtWaitTime = 0.5;
//			BroadCastMessage( "B" );
		}
		else
			HurtWaitTime = 0.25;
	}
	else
		HurtWaitTime -= deltaTime;
}

/*****************************************************************************
  FUNCTION      SetUpMultiMesh
  DESCRIPTION:  
  REVISIONS:    99-11-06 Michel  -started-
*****************************************************************************/
function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Acceleration = VRand() * 30;
	MM.Velocity = VRand() * 2250;
}

/*****************************************************************************
  FUNCTION:		TickMultiMeshes
  DESCRIPTION:	
  REVISIONS:    99-11-20 Michel  -started-
*****************************************************************************/
function TickMultiMeshes( float DeltaTime )
{
	local CTVE_MultiMesh MM;
	local vector offset;

	MM = InitialActor.MultiMesh.GetFirst();

	while( MM != None )
	{
		/**************************************************************/
		/*********************** Tick MM ******************************/	
			
		MM.Acceleration = Location - MM.Location + ( VRand() * 100 );

		offset = MM.Location - Location;

		if( VSize( offset ) > CloudRadius )
			MM.Velocity = -offset * 0.1;

		/**************************************************************/

		MM = InitialActor.MultiMesh.GetNext();
	}
} 

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
