class DS9_PlasmaThrower_Ignition expands Effects;

// #exec OBJ LOAD FILE=..\textures\DS9_GriPThrower.utx

#exec MESH C3DIMPORT MESH=DS9_PlasmaThrower_Ignition C3DFILE=MODELS\DS9_PlasmaThrower_Ignition.c3d
#exec MESHMAP NEW MESHMAP=DS9_PlasmaThrower_Ignition MESH=DS9_PlasmaThrower_Ignition
#exec MESHMAP SETTEXTURE MESHMAP=DS9_PlasmaThrower_Ignition NUM=0 TEXTURE=DS9_GriPThrower.Gri_PStart2

var float RotSpeed;

function PostBeginPlay()
{
	LoopAnim( 'GriPTignition3' );
}

function Tick( float deltaTime )
{
	local rotator r;
	r = Rotation;
	r.Roll += RotSpeed * deltaTime;
	SetRotation( r );
}

