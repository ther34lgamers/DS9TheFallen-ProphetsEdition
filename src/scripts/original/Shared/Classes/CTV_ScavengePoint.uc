//*****************************************************************************
//*****************************************************************************
//
// CTV_ScavengePoint.
//
//*****************************************************************************
//*****************************************************************************

class CTV_ScavengePoint expands NavigationPoint;

//*****************************************************************************
//*****************************************************************************
//	Resources
//*****************************************************************************
//*****************************************************************************

#exec Texture Import File=Textures\Pathnode.pcx Name=S_Patrol Mips=Off Flags=2

//*****************************************************************************
//*****************************************************************************
//	Variables ( Global to this Class )
//*****************************************************************************
//*****************************************************************************

var() Name					UserTag;			//tag of pawn, using this point
var() Name					NextScavenge;		//next point to go to
var() Name					ScavengeAnim;		//if an animation should be played at this spot
var() float					pausetime;			//how long to pause here
var() sound					ScavengeSound;		//if a sound effect should be played at this spot
var() byte					numAnims;			//how many times to play the anim
var() bool					bDropItem;			//if a scavenged piece should be droped at this point
var() Name					ScavengePieceTag;	//the tag of the piece to scavenge 
												//	NOTE-if ScavengePieceTag != None, it will not attempt to
												//	get the piece
var		int					AnimCount;
var		vector				lookdir;			//direction to look while stopped
var		CTV_ScavengePoint	NextScavengePoint;


//*****************************************************************************
//*****************************************************************************
//	Function Definitions
//*****************************************************************************
//*****************************************************************************

function PreBeginPlay()
{
	if (pausetime > 0.0)
		lookdir = 200 * vector(Rotation);

	//find the Scavenge point with the tag specified by NextScavenge
	foreach AllActors(class 'CTV_ScavengePoint', NextScavengePoint, NextScavenge)
		break; 
	
	Super.PreBeginPlay();
}



//*****************************************************************************
//*****************************************************************************
//	Default Properties
//*****************************************************************************
//*****************************************************************************

