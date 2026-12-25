//=============================================================================
// CTV_AlarmPoint
//=============================================================================
class CTV_AlarmPoint expands NavigationPoint;

#exec Texture Import File=Textures\S_Alarm.pcx Name=S_Alarm Mips=Off Flags=2
  
var(AlarmPoint)	Name		OwnerTag;			// who should go to this cover spot
var(AlarmPoint) Name		NextAlarmPoint;		// the next alarm point in the sequence
var(AlarmPoint) float		PauseTime;			// amount of time the pawn should pause at this alarm point
var(AlarmPoint) Name		Anim;				// which anim to play
var(AlarmPoint) byte		numAnims;			// how many times to play this anim
var(AlarmPoint) Sound		AlarmSound;			// which sound effect to play
var(AlarmPoint) Name		ShootAtTarget;		// which object the will be shot at while at the alarm point
var(AlarmPoint) bool		bDestroyRunner;		// kills the runner, that arrives at this alarm point, when this is set to true

var	 vector lookdir; //direction to look while stopped

var				bool		bOccupied;			// indicates whether or not this cover spot is occupied
var				int			AnimCount;			// number of times the anim has been played
var				actor		ShootTarget;		// target to be shot at while at this alarm point

var				CTV_AlarmPoint	NextAlarm;		

function PreBeginPlay()
{
	if (pausetime > 0.0)
		lookdir = 200 * vector(Rotation);

	//find the patrol point with the tag specified by Nextpatrol
	foreach AllActors(class 'CTV_AlarmPoint', NextAlarm, NextAlarmPoint)
		break; 

	foreach AllActors(class'Actor', ShootTarget, ShootAtTarget)
		break;
	
	Super.PreBeginPlay();
}

