/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         ARD_ArachnidPath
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

/***************************************************************************

				Instructions

		See ARD_Arachnid for Spider Manual

****************************************************************************/

class ARD_ArachnidPath expands Effects;

/************************************
** Editable Variables
*************************************/

var( ARD_ArachnidPath ) int		PathID;			// pathID is the same for all nodes
var( ARD_ArachnidPath ) int		Segment;		// the node of the path
var( ARD_ArachnidPath )	float	Speed;			// how fast we move over this segment
var( ARD_ArachnidPath ) bool    bTrigger;		// don't move until triggered
var( ARD_ArachnidPath ) bool    bDestroy;		// destroy spider if not interuppted

#exec MESH C3DIMPORT MESH=ARD_ArachnidPath C3DFILE=MODELS\ARD_Arachnid.c3d

/*****************************************************************************
  FUNCTION:     StartUp
  DESCRIPTION:	Find our path and load a spider
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
auto state StartUp
{
	begin:
		if( Segment == 0 ) // are we the first
		{
			// BroadCastMessage( bTrigger );
			LoadPath();
		}
}

/*****************************************************************************
  FUNCTION:     LoadPath
  DESCRIPTION:	Find our path and load a spider
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
function LoadPath()
{
	local ARD_Arachnid arachnid;
	local ARD_ArachnidPath A;

	arachnid = Spawn( class'ARD_Arachnid', self,, Location, Rotation );	

	if( arachnid == None )
	{
		BroadCastMessage( "Arachnid Path failed to spawn Spider" );
		return;
	}

	arachnid.bPathTrigger = bTrigger;
	arachnid.bSavePathTrigger = bTrigger;
	arachnid.AttackRange = -1;
	arachnid.Behavior = BEHAVIOR_XXX;
	arachnid.Tag = Tag;
	arachnid.Event = Event; // link in the events so we can script individual spiders
	arachnid.bDestroy = bDestroy;

	ForEach AllActors( class'ARD_ArachnidPath', A )
	{
		if( A.pathID == pathID ) // is it the same path
		{
			if( A.Segment < arachnid.MaxPathNodes )
			{
				// DS9-on-469e: was direct writes to arachnid.Path.Node[...] and arachnid.Path.NumNodes. With 469e's 16-byte vectors
				// the Path struct is 272 bytes, more than a context expression can carry (255); the owner writes it itself.
				arachnid.SetPathNode( A.Segment, A.Location, A.Rotation, A.Speed );
	
				if( A != self ) // best not to destroy self until done with loading
					A.Destroy(); // we store it locally, so we can delete the info
			}
			else
			{
				BroadCastMessage( "Too many nodes in path. Max Nodes: " $arachnid.MaxPathNodes );
				BroadCastMessage( "From Segment: " $A.Segment );
			}
		}
	}

	Destroy(); // spider has all the necessary info now so we can die
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-10-11 Michel  -started-
*****************************************************************************/
