//////////////////////////////////////////////////////////////////////////
//
//	CTV_NestPoint 
//
//////////////////////////////////////////////////////////////////////////
// used by Jer_PrairieDogs to indicate thier nest location

//<NOTE>
//	Tag ( under Event ) of this object must be equal to the NestTag of the 
//	creature which wishes to use this point 

class CTV_NestPoint expands NavigationPoint;

#exec Texture Import File=Textures\ladrpt.pcx Name=S_Ladder Mips=Off Flags=2

var()	float		DistToHome;

