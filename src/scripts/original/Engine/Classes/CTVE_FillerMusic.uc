//=============================================================================
// CTVE_FillerMusic.
//
// Michel de Messieres
//
// Plays music when no music has played for some time
//
//=============================================================================
class CTVE_FillerMusic extends CTVE_Engine;

#exec TEXTURE IMPORT NAME=CTVE_MusicIcon FILE=Textures\CTVE_MusicIcon.pcx

// Variables.
var() sound			SoundTrack[8];				// The music to play - picks one at random
var() byte			MusicVolume[8];				// The volume of the music
var() float			PlayTime[8];				// The time we play this one
var() float			AllowedDeadTime;			// after this dead time, reset
var() float			RampUpTime, RampDownTime;

var bool bActive;
var float deadTime;	// how much time since no music played
var float playingTime;
var float maxPlayTime; // copied from playtime[]
var int currentMusic;
var float scalar;
 
//--------------------------------
function Tick( float DeltaTime )
//--------------------------------
{
	local vector v;
	local float d;

	if( Level.Player.CurrentMusic != None )
		deadTime = 0;

	if( AmbientSound == None )
	{
		deadTime += deltaTime;
		playingTime = 0;
	
		if( deadTime > AllowedDeadTime )  
			PlayRandomTrack();
	}	
	else if( bActive )
	{
		playingTime += deltaTime;
		deadTime = 0;

		if( playingTime > maxPlayTime )
			bActive = false;
	}

	v = Level.Player.Location + Vect( 0,0,80 ) - Location;
	d = VSize( v );
	if( d > 0 )
		v /= d;
	else
		v = Vect( 0,0,1 );

	if( bActive )
	{
		// move to player
		if( d > 30 )
		{
			v *= 16 * SoundRadius * deltaTime / RampUpTime;
			v += Location;
			v.X = Level.Player.Location.X;
			v.Y = Level.Player.Location.Y;
			SetLocation( v );
		}
	}
	else 
	{
		// move away from player

		v *= -16 * SoundRadius * deltaTime / RampUpTime;
		v += Location;
		v.X = Level.Player.Location.X;
		v.Y = Level.Player.Location.Y;
		SetLocation( v );	// move away
		if( d > SoundRadius * scalar )
		{
			bActive = false;
			AmbientSound = None;
		}
	}
}

//--------------------------------
function PlayRandomTrack()
//--------------------------------
{
	local sound theMusic;
	local int numOptions;
	local int i, n;

	theMusic = SoundTrack[ currentMusic ];

	if( theMusic == None )
	{
		currentMusic = 0;
		theMusic = SoundTrack[currentMusic];
	}

	if( theMusic == None )
		return;

	maxPlayTime = PlayTime[currentMusic];

	AmbientSound = theMusic;

	SetLocation( Level.Player.Location + Vect(0,0,1) * SoundRadius * scalar );
	bActive = true; // start fading up

	SoundVolume = MusicVolume[ currentMusic ];

	++currentMusic; // next one for next time

	if( currentMusic >= 8 )
		currentMusic = 0;
}

