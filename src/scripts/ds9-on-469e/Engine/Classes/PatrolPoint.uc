//=============================================================================
// PatrolPoint.
//=============================================================================
class PatrolPoint extends NavigationPoint;

#exec Texture Import File=Textures\Pathnode.pcx Name=S_Patrol Mips=Off Flags=2

var() name Nextpatrol;  //next point to go to
var() float pausetime;  //how long to pause here
var vector lookdir;  //direction to look while stopped
var() name PatrolAnim;
var() sound PatrolSound;
var() byte numAnims;
var int AnimCount;
var PatrolPoint NextPatrolPoint;
var() Name UserTag;  //who will use this patrol point.  This indicates the start of the route
var() float PatrolSoundVol;  //what volume the sound should be played at
var() float PatrolSoundRad;  //radius of sound when played
var() Name PatrolEvent;  //event to send when at this patrol point	
var() bool bTricorderScan;  //indicates that a tricorder scan is to happen, only applicable to pawns with tricorders

function PreBeginPlay()
{
	if (pausetime > 0.0)
		lookdir = 200 * vector(Rotation);

	//find the patrol point with the tag specified by Nextpatrol
	foreach AllActors(class 'PatrolPoint', NextPatrolPoint, Nextpatrol)
		break; 
	
	Super.PreBeginPlay();
}

defaultproperties
{
      Nextpatrol="None"
      pausetime=0.000000
      lookdir=(X=0.000000,Y=0.000000,Z=0.000000)
      PatrolAnim="None"
      PatrolSound=None
      numAnims=0
      AnimCount=0
      NextPatrolPoint=None
      bDirectional=True
      Texture=Texture'Engine.S_Patrol'
      SoundVolume=128
      PatrolSoundRad=256.000000
      PatrolSoundVol=1.000000
}
