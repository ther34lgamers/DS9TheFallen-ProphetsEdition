//=============================================================================
// CTV_Spawnpoint.
//=============================================================================

//
// <99-07-12 Simon>
// Class used to define spawn locations & orientations in space where the SpawnManager will
// spawn objects at.
//

class CTV_SpawnPoint extends Keypoint;

#exec Texture Import File=Textures\SpwnAI.pcx Name=S_SpawnP Mips=Off Flags=2

var() name	SpawnGroupTag;	   					// tag given to all items within this spawn group
var Keypoint SpawnManager;

/*****************************************************************************
  FUNCTION      InitSpawnedActor
  DESCRIPTION:	transfer our location & rotation data into the actor
				referenced on entry
  REVISIONS:    99-07-07 Simon  -started-
*****************************************************************************/
function InitSpawnedActor(actor NewActor)
{
	local rotator NewRot;

	NewRot.Pitch = 0.0f;
	NewRot.Roll  = 0.0f;
	NewRot.Yaw   = rotation.Yaw;
	NewActor.SetRotation(NewRot);

	NewActor.SetLocation(location);
}

