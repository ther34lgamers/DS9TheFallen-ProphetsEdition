//*****************************************************************************
//*****************************************************************************
//
// CTV_LeadPoint.
//
//*****************************************************************************
//*****************************************************************************

class CTV_LeadPoint expands NavigationPoint;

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

var()	Name					UserTag;			//tag of pawn, using this point
var()	Name					NextLead;			//next point to go to
var()	Name					LeadAnim;			//if an animation should be played at this spot
var()	float					pausetime;			//how long to pause here
var()	sound					LeadSound;			//if a sound effect should be played at this spot
var()	byte					numAnims;			//how many times to play the anim

var		int						AnimCount;
var		vector					lookdir;			//direction to look while stopped
var		CTV_LeadPoint			NextLeadPoint;

//*****************************************************************************
//*****************************************************************************
//	Function Definitions
//*****************************************************************************
//*****************************************************************************

function PreBeginPlay()
{
	if (pausetime > 0.0)
		lookdir = 200 * vector(Rotation);
	
	if ( NextLead == '' )
	{
		Super.PreBeginPlay();
	}
	else
	{
		//find the Scavenge point with the tag specified by NextScavenge
		foreach AllActors(class 'CTV_LeadPoint', NextLeadPoint, NextLead)
			break; 
		
		Super.PreBeginPlay();
	}
}



//*****************************************************************************
//*****************************************************************************
//	Default Properties
//*****************************************************************************
//*****************************************************************************

