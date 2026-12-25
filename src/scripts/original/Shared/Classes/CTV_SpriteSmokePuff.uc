//=============================================================================
// CTV_SpriteSmokePuff.
//=============================================================================
class CTV_SpriteSmokePuff extends CTVE_Particle;

#exec OBJ LOAD FILE=textures\SmokeGray.utx PACKAGE=Shared.SmokeGray

var() Texture SSprites[10];
var() int NumSets;
	
simulated function Spawned()
{
	Texture = SSPrites[int(FRand()*NumSets*0.97)];
	if (Texture == None) Texture = Texture'S_Actor';
}

