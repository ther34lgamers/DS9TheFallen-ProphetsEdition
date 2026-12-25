//=============================================================================
// PathNode.
//=============================================================================
class PathNode extends NavigationPoint
	native;

var(PathNode) bool bExitPoint;
var bool bJumpPoint;

 

defaultproperties
{
      Texture=Texture'Engine.S_Pickup'
      SoundVolume=128
      bJumpPoint=True
}
