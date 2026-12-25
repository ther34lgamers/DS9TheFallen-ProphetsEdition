/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FireCenter
*
*  Author        Paul Im
*
*********************************************************************************/
class DS9_FireCenter expands Decoration;

#exec MESH C3DIMPORT MESH=DS9_SmallFireFx C3DFILE=MODELS\Smallfire.c3d
//#exec OBJ LOAD FILE=textures\DS9_FireFx.utx 

var float glowinc;
var float timerFireOut;
var float smokeTimer;

function PostbeginPlay()
{	
	MultiSkins[0] = Texture'Firep02';		
}


function FaceCamera()
{
	local rotator  NewRotation;	

	NewRotation = rotator(Location - Level.Player.OldCameraLocation);
	//NewRotation.Roll += 32768;
	NewRotation.Pitch = Rotation.Pitch;
	SetRotation(NewRotation);
}

auto state StartFrie
{
	function Trigger( actor Other, pawn EventInstigator )
	{		
		bhidden = !bhidden;
	}
	function Tick(float DeltaTime)
	{
		FaceCamera();		
	}
}		
