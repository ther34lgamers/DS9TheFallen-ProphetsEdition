//=============================================================================
// PatrolPoint.
//=============================================================================
class PatrolPoint extends NavigationPoint;

#exec Texture Import File=Textures\Pathnode.pcx Name=S_Patrol Mips=Off Flags=2

var()	Name		Nextpatrol;		//next point to go to, ie-> tag of next patrol point
var()	float		pausetime;		//how long to pause here 
var		vector		lookdir;		//direction to look while stopped
var()	name		PatrolAnim;		//what anim to play at this point, if stopped
var()	sound		PatrolSound;	//what sound to play at this point
var()	byte		numAnims;		//how many times to play this anim
var()	Name		UserTag;		//who will use this patrol point.  This indicates the start of the route
var		int			AnimCount;		//how many times an anim has been played here
var		PatrolPoint	NextPatrolPoint;//what the actual next patrol point is
var()	float		PatrolSoundVol;	//what volume the sound should be played at
var()	float		PatrolSoundRad;	//radius of sound when played
var()	Name		PatrolEvent;	//event to send when at this patrol point	
var()	bool		bTricorderScan;	//indicates that a tricorder scan is to happen, only applicable to pawns with tricorders

function PreBeginPlay()
{
	if (pausetime > 0.0)
		lookdir = 200 * vector(Rotation);

	//find the patrol point with the tag specified by Nextpatrol
	foreach AllActors(class 'PatrolPoint', NextPatrolPoint, Nextpatrol)
		break; 
	
	Super.PreBeginPlay();
}

