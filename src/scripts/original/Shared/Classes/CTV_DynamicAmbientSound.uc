//=============================================================================
// CTV_DynamicAmbientSound.
//=============================================================================
class CTV_DynamicAmbientSound extends Keypoint;

var() bool       bInitiallyOn;   	// Initial state
var() sound      Sounds[16];      	// What to play (must be at least one sound)
var() float      playProbability;	// The chance of the sound effect playing
var() float      minReCheckTime;   // Try to restart the sound after (min amount)
var() float      maxReCheckTime;   // Try to restart the sound after (max amount)
var() bool       bDontRepeat;		// Never play two of the same sound in a row
var() float		 SoundRadius;
var() float		 SoundPitch;

var() bool       bUseRandomShifts;
var() float      MaxSoundPitch;		// sound pitch is between SoundPitch and MaxSoundPitch
var() byte       MaxSoundVolume;

var() bool		 bNoPlayIfPlayerDifferentZone;
var() bool		 bNoPlayIfPlayerUnderWater;

var   bool       soundPlaying;   	// Is it currently playing it?
var   float      rePlayTime;
var   int        numSounds;		// The number of sounds available
var   int        lastSound;		// Which sound was played most recently?

// some data to allow weather system to control fade up and down of wind when player goes indoors
// NOTE: To avoid tick, the volume gets updated at each timer call. - Michel
var byte	InitialSoundVolume;
var()  bool bLinkToWeather;		// if linked to weather sounds fade out when player goes indoors
var CTVE_Weather theWeather;
var byte RateVolumeChange;

function PostBeginPlay()
{
	local CTVE_Weather A;

	InitialSoundVolume = SoundVolume;

	if( bLinkToWeather )
	{
		// find the weather system and link to it
		foreach AllActors( class'CTVE_Weather', A )
		{
			theWeather = A;
			break;
		}

		// we want the total fade to last about a second
		RateVolumeChange = InitialSoundVolume * (maxReCheckTime+minReCheckTime) * 0.5;
		if( RateVolumeChange < 1 )
			RateVolumeChange = 1;
	}
}

// michel - added trigger to make activation work
function Trigger( actor Other, pawn EventInstigator )
{
	Toggle();
}

function Toggle()
{
	bInitiallyOn = !bInitiallyOn;

	if( bInitiallyOn )
		SetTimer( rePlayTime / 2, False);
}

function bool ValidPlay() 
{
	if( Level.Player == None || Level.Player.Camera == None )
		return true; 

	if( bNoPlayIfPlayerUnderWater && ! Region.Zone.bWaterZone )
	if( Level.Player.Camera.Region.Zone.bWaterZone )
		return false;

	if( bNoPlayIfPlayerDifferentZone )
	if( Level.Player.Camera.Region.Zone != Region.Zone )
		return false;

	return true;
}

function BeginPlay () 
{
	
	local int i;
	
	// Calculate how many sounds the user specified
	numSounds=6;
	for (i=0; i<16; i++) 
	{
		if (Sounds[i] == None) 
		{
			numSounds=i;
			break;
		}
	}

	lastSound=-1;
	if (bInitiallyOn) 
	{
		// Which sound should be played?
		i = Rand(numSounds);

		PlaySound (Sounds[i], Slot_None,GetVolume(),,SoundRadius,GetPitch() );

		lastSound = i;
	}

	rePlayTime = (maxReCheckTime-minReCheckTime)*FRand() + minReCheckTime;
	SetTimer(rePlayTime, False);
}

function float GetPitch()
{
	local float p;

	if( ! bUseRandomShifts )
		return SoundPitch;

	p = SoundPitch + ( MaxSoundPitch - SoundPitch ) * FRand();

	return p;
}

function float GetVolume()
{
	local float v;

	if( ! bUseRandomShifts || SoundVolume < InitialSoundVolume ) // don't do random shifts if we're in the middle of a fade
		return (float(SoundVolume)/128);

	v = (float(SoundVolume)/128.0) + float( MaxSoundVolume - SoundVolume ) / 128.0 * FRand();

	return v;
}

function Timer () 
{
	local int i;
	
	if( ! bInitiallyOn )
		return;

	if (FRand() <= playProbability) 
	{
	
		// Play the sound
		// Which sound should be played?
		i = Rand(numSounds);
		while( i == lastSound && bDontRepeat && numSounds > 1 )
			i = Rand(numSounds);
		
		if( ValidPlay() )
			PlaySound (Sounds[i], Slot_None,GetVolume(),,SoundRadius,GetPitch());
		lastSound = i;
	}

	rePlayTime = (maxReCheckTime-minReCheckTime)*FRand() + minReCheckTime;
	SetTimer(rePlayTime, False);

	if( bLinkToWeather && theWeather != None )
	{
		if( theWeather.bPlayerSheltered )
		{
			if( RateVolumeChange > SoundVolume )
				SoundVolume = 0;
			else
				SoundVolume -= RateVolumeChange;
		}
		else	// bring volume back up
		{
			if( InitialSoundVolume - SoundVolume > RateVolumeChange )
				SoundVolume += RateVolumeChange;
			else
				SoundVolume = InitialSoundVolume;
		}
	}
}

