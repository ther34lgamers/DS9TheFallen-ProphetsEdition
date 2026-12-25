/*****************************************************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_TortureMachineBase
*
*  Author        Michel de Messieres
*
*  Date          00-02-25
*****************************************************************************************************************/

/*****************************************************************************************************************
				
									Instructions

			Do not spawn the ARD_TortureMachine, just this class.

			bActive
				Is the torture machine on, defaults true

			Use Trigger event to toggle the torture machine's state.

*****************************************************************************************************************/


class ARD_TortureMachineBase expands Decoration;

/******************************************************************************************************************
					
	Note: This class spawns the torture machine automatically.

*******************************************************************************************************************/

#exec MESH C3DIMPORT MESH=ARD_TortureMachineBase C3DFILE=MODELS\TortureMachineBase.c3d

#exec OBJ LOAD FILE=..\textures\ds9enviromaps.utx

var( ARD_TortureMachine ) int Damage;	// how much damage each hit inflicts
var( ARD_TortureMachine ) bool bActive;	// how much damage each hit inflicts

var ARD_TortureMachine machine;		// the machine mesh

/******************************************************************************************************************
  FUNCTION: PostBeginPlay
******************************************************************************************************************/
function PostBeginPlay()
{
	machine = Spawn( class'ARD_TortureMachine', self, , Location, Rotation );

	if( machine != None )
	{
		machine.Damage = Damage;	
		if( !bActive )
			machine.Off();
	}
}

/******************************************************************************************************************
  FUNCTION: Destroyed
******************************************************************************************************************/
function Destroyed()
{
	machine.Destroy();
	Super.Destroyed();	
}

/******************************************************************************************************************
  FUNCTION: Trigger
******************************************************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	bActive = !bActive;

	if( bActive )
		machine.On();
	else
		machine.Off();
}

