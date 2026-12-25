/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         SR3_FireFly
*
*  Author        Lee Cooper - Michel de Messieres
*
*  Date          99-10-19
*		
*		See SR3_FireFlySwarm for list/explanation of editable parameters.
*
*********************************************************************************/

class SR3_FireFly expands SR3_SwarmObject;

var int MMIndex;

/*****************************************************************************
  FUNCTION:     SpawnHalo
*****************************************************************************/
function SpawnHalo()
{
	local SR3_FireFlyHalo	 Halo;
	local CTVE_MultiMesh MM;
	local int n;

	if( MultiMesh == None )
		return;

	MM = MultiMesh.GetFirst();

	while( MM != None )
	{
		if( MMIndex == n )
		{
			Halo = Spawn( class'SR3_FireFlyHalo',self , , MM.Location,);
			Halo.SetSource( MM );
			break;
		}

		MM = MultiMesh.GetNext();
		++n;
	}

	++MMIndex;

	if( CTVE_Generator( Owner ) == None )
		Destroy();		// bad

	if( MMIndex >= CTVE_Generator( Owner ).Default.MaxGenerated )
		MMIndex = 0;
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
event Tick( float DeltaTime )
{
	Super.Tick( DeltaTime );

	if ( FRand() < 0.5 * DeltaTime )
		SpawnHalo();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
