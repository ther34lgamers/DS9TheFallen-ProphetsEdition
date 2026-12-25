//=============================================================================
// CTV_MovementConstraint
//=============================================================================
class CTV_MovementConstraint expands NavigationPoint;

//#exec Texture Import File=Textures\HidePoint.pcx Name=S_HideOut Mips=Off Flags=2
  
function PreBeginPlay()
{
	// Turn off collision. Is turned on in default properties so radius can be viewed in editor
	SetCollision(false,false,false);
}

 
