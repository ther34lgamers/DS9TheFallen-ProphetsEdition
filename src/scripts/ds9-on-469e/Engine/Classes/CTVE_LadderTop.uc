//--------------------
class CTVE_LadderTop expands CTVE_NavigationAssist;
//--------------------

#exec Texture Import File=Textures\CTVE_NaviMagnet.pcx Name=CTVE_NaviMagnet Mips=Off Flags=2

//-----------------------------

defaultproperties
{
      bCollideWhenPlacing=True
      CollisionRadius=30.000000
      CollisionHeight=30.000000
}
