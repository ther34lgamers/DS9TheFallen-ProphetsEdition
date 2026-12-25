/*=============================================================================
	DS9Mixer.h: the original's mixing of sounds over 469e's ALAudio.

	The original (Miles.dll; the audit's docs/audit/A3-audio.md) recomputes every playing sound at each update
	(UMilesAudioSubsystem::Update 0x106088c0, SetItVolume 0x10605850):
	* 0 to 100 from volume x ( 1 - distance / radius ) x 100 (the product is cut at 100: 0x106095c4; music: without distance),
	  the distance from the game's camera to the maker;
	* x slider / 255, music twice that, at most 127; of 127, x half the master volume of 127 (Mss32.dll 0x21114f50);
	* the pan table (Mss32.dll 0x21146124): left min( 1, 2 (127 - p) / 127 ), right min( 1, 2 p / 127 ), p = 127 - 127 / pi x the angle
	  from the right (mssfast.m3d 0x22603890): a mono sound ahead is at its full level in both channels, where OpenAL gives each
	  0.707: the gain here makes up the power, sqrt( left^2 + right^2 ). Stereo sounds are not panned by either;
	* behind a wall (BSP line from the camera to a maker with ObstructionFactor f > 0): gain f < 0.5 ? 1 - f : 1.5 - f, and a
	  low-pass at (1 - f)(rate / 2 - 100) + 100 Hz;
	* sounds of Keypoint makers x LevelInfo.AmbientBus / 128;
	* behind the listener x 0.71 (mssfast.m3d 0x22601260; here not for makers within 64 units of the camera: what speaks over the
	  communicator is placed at the camera, and 469e's listener is a step behind it);
	* a maker's LowPass and HighPass (Hz) filter its sounds (StartSample 0x10605f50);
	* a sound that loops (its WAV's marker or loop points, or LOOPING in its path: LoadSample 0x10606bd0) loops under
	  PlaySound too;
	* the camera zone's ZoneRoomType as the EAX environment at the level ZoneRoomFactor; a water zone: 22 at 0.5 (0x10608790);
	* music (PlaySound 0x10607e40, Update, StopSound 0x10604820): a track that plays is not started again; a new one fades the
	  others out over 3 s, rises from nothing in 3 s and, unless it is an ambient sound, becomes the player's CurrentMusic (an
	  ambient one only plays when it is the louder and no other kind plays); music that is not CurrentMusic fades out; a track
	  that ends clears CurrentMusic (CTVE_FillerMusic and CTVE_MusicEvent read it);
	* while the level is paused every sound that plays is paused (AudioPauseOutput 0x106045b0), and goes on afterwards.

	Here: ALAudio plays the sounds; this library, which is preloaded, stands between it and OpenAL (Windows: ALAudio.dll's
	imports are replaced). PlaySound's wrapper (both of its slots) knows maker, sound, volume and radius; the alSourcePlay inside
	it tells the source, which goes into a table (a voice). From then on ALAudio's AL_GAIN is the base that the factors above
	scale, its distance model (AL_ROLLOFF_FACTOR) and its own muffling (AL_DIRECT_FILTER) are off for that source, and a paused
	source says it is playing (ALAudio drops sources that do not). DS9MixerTick updates the voices once a frame.
	Different from the original: changes of the muffling and of front and back take a quarter of a second (the original's are at
	once); a looping sound stops when its maker is destroyed (the original's goes on at the last place until its voice is
	needed); ALAudio stops the automatic ambient sounds in a pause and starts them again after it; panning and Doppler are
	OpenAL's. DS9_MIXER=0: off (ALAudio alone, with the distance rule gone: for comparisons).
=============================================================================*/
#include <unordered_map>
#include <map>
#include <vector>
#include "DS9Reverb.inc"

struct FDS9Voice
{
	unsigned Src; AActor* Actor; USound* Sound; INT Slot; FLOAT Volume, Radius, Base, Muffle, Back, Occl; FVector Place; UBOOL Auto, Loop, Music, Speech, Paused, Filtered, Mono, Past; INT Tick; FLOAT Pitch, Doppler; FLOAT Level, Rate, Pan;      // Pan: sqrt( left^2 + right^2 ) of the original's pan table, 1 to 1.414; Level: music's fade, 0 to 1; Rate: a second
};
static FVector GDS9CamVelocity( 0, 0, 0 );               // of the actor the player looks from
static FVector GDS9Cam( 0, 0, 0 ); static UBOOL GDS9CamKnown = 0;
static FDS9Voice GDS9Voices[256];                        // a fixed table: ALAudio's music thread passes through the hooks too
static FDS9Voice* DS9FindVoice( unsigned Src )
{
	if( Src ) for( INT i=0; i<ARRAY_COUNT(GDS9Voices); i++ ) if( GDS9Voices[i].Src==Src ) return &GDS9Voices[i];
	return NULL;
}
static UBOOL DS9MixerOn() { static INT V = -1; if( V<0 ) V = !(getenv( "DS9_MIXER" ) && getenv( "DS9_MIXER" )[0]=='0'); return V; }

// OpenAL's own functions.
#if DS9_WIN
static void* DS9ALProc( const char* N ) { HMODULE M = GetModuleHandleA( "OpenAL32.dll" ); return M ? (void*)GetProcAddress( M, N ) : NULL; }
#else
static void* DS9ALProc( const char* N ) { return DS9Next( N ); }
#endif
#define DS9_AL( Ret, Name, Args ) typedef Ret (__cdecl *FT_##Name) Args; static FT_##Name R_##Name() { static FT_##Name F = NULL; if( !F ) F = (FT_##Name)DS9ALProc( #Name ); return F; }
DS9_AL( void, alSourcePlay, ( unsigned ) )
DS9_AL( void, alSourcePause, ( unsigned ) )
DS9_AL( void, alSourceStop, ( unsigned ) )
DS9_AL( void, alSourcef, ( unsigned, int, float ) )
DS9_AL( void, alSourcei, ( unsigned, int, int ) )
DS9_AL( void, alSource3i, ( unsigned, int, int, int, int ) )
DS9_AL( void, alGetSourcei, ( unsigned, int, int* ) )
DS9_AL( void, alGetSourcef, ( unsigned, int, float* ) )
DS9_AL( void, alDeleteSources, ( int, const unsigned* ) )
DS9_AL( int, alGetError, () )
DS9_AL( void, alGetBufferi, ( unsigned, int, int* ) )
DS9_AL( void, alGenBuffers, ( int, unsigned* ) )
DS9_AL( void, alBufferData, ( unsigned, int, const void*, int, int ) )
DS9_AL( void, alGenFilters, ( int, unsigned* ) )
DS9_AL( void, alFilteri, ( unsigned, int, int ) )
DS9_AL( void, alFilterf, ( unsigned, int, float ) )
DS9_AL( void, alGenEffects, ( int, unsigned* ) )
DS9_AL( void, alEffecti, ( unsigned, int, int ) )
DS9_AL( void, alEffectf, ( unsigned, int, float ) )
DS9_AL( void, alEffectfv, ( unsigned, int, const float* ) )
DS9_AL( void, alGenAuxiliaryEffectSlots, ( int, unsigned* ) )
DS9_AL( void, alAuxiliaryEffectSloti, ( unsigned, int, int ) )
DS9_AL( void, alAuxiliaryEffectSlotf, ( unsigned, int, float ) )
DS9_AL( void*, alcGetCurrentContext, () )
DS9_AL( void*, alcGetContextsDevice, ( void* ) )
DS9_AL( void, alcGetIntegerv, ( void*, int, int, int* ) )
enum { DAL_LOOPING = 0x1007, DAL_GAIN = 0x100A, DAL_MAX_GAIN = 0x100E, DAL_SOURCE_STATE = 0x1010, DAL_PLAYING = 0x1012, DAL_PAUSED = 0x1013, DAL_ROLLOFF = 0x1021,
       DAL_DIRECT_FILTER = 0x20005, DAL_AUX_SEND_FILTER = 0x20006, DALC_MAX_SENDS = 0x20003 };

static UBOOL DS9IsMusicSound( USound* S )
{
	static FName Mp3( TEXT("mp3") );
	return S && (S->FileType==Mp3 || !appStrnicmp( S->GetName(), TEXT("DS9TitleMusic"), 13 ));
}
// Does a sound loop: the DS9LOOP comment tools/ds9_sounds.py leaves in a converted sound, the marker at the end of a WAV, LOOPING
// in the path. (Loop points are taken as the whole sound: 469e's OpenAL buffers are shared with ALAudio.)
static UBOOL DS9SoundLoops( USound* S )
{
	static std::unordered_map<USound*,std::pair<INT,UBOOL> > Known;      // by object and index: an address can be used again
	std::unordered_map<USound*,std::pair<INT,UBOOL> >::iterator It = Known.find( S );
	if( It!=Known.end() && It->second.first==S->GetIndex() ) return It->second.second;
	FString Path = FString( S->GetFullName() ).Caps(); UBOOL Loop = Path.InStr( TEXT("LOOPING") )>=0;
	if( !Loop )
	{
		S->Data.Load(); const INT N = S->Data.Num(); const BYTE* D = N ? &S->Data(0) : NULL;
		if( N>64 && !appMemcmp( D, "OggS", 4 ) ) { for( INT i=0; i+8<N && i<16384; i++ ) if( D[i]=='D' && !appMemcmp( D+i, "DS9LOOP=", 8 ) ) { Loop = 1; break; } }
		else if( N>20 && !appMemcmp( D, "RIFF", 4 ) ) { const INT At = *(const INT*)(D+4); if( At>0 && At+4<=N && !strncasecmp( (const char*)D+At, "loop", 4 ) ) Loop = 1; }
	}
	Known[S] = std::pair<INT,UBOOL>( S->GetIndex(), Loop );
	return Loop;
}
static FLOAT DS9ActorFloat( AActor* A, const TCHAR* Name, UFloatProperty*& P, UBOOL& Tried )
{
	if( !Tried ) { Tried = 1; P = FindField<UFloatProperty>( AActor::StaticClass(), Name ); }
	return P ? *(FLOAT*)((BYTE*)A + P->Offset) : 0.f;
}
static FLOAT GDS9AmbientBus = 1.f;
static APlayerPawn* GDS9MixPlayer = NULL;                // the player as of the last tick
static USound** DS9CurrentMusic()
{
	static UObjectProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) { UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") ); P = C ? FindField<UObjectProperty>( C, TEXT("CurrentMusic") ) : NULL; }
	return P && GDS9MixPlayer && GDS9MixPlayer->IsA( P->GetOwnerClass() ) ? (USound**)((BYTE*)GDS9MixPlayer + P->Offset) : NULL;
}
static FLOAT DS9VoiceGain( const FDS9Voice& V )
{
	FLOAT Vol = V.Volume;
	if( V.Auto )                                         // an automatic ambient sound: ALAudio's volume of this moment, from its gain
	{
		const FLOAT Own = 0.5f * GDS9Mix[0] / 255.f, Adj = Own>0.f ? V.Base / Own : 0.f;
		Vol = Adj<=1.f ? Adj : 1.f + 5.f * (Adj * Adj - 1.f);
	}
	FLOAT Fade = 1.f;
	if( !V.Music && V.Radius>0.f && GDS9CamKnown ) Fade = Max( 1.f - (V.Place - GDS9Cam).Size() / V.Radius, 0.0001f );
	FLOAT G = Clamp( Vol * Fade * 100.f, 0.f, 100.f );
	if( V.Music ) G *= V.Level; else if( V.Actor && V.Actor->IsA( AKeypoint::StaticClass() ) ) G = Min( G * GDS9AmbientBus, 127.f );
	G *= (V.Music ? 2.f * GDS9MixRaw[2] : V.Speech ? GDS9MixRaw[3] : GDS9MixRaw[1]) / 255.f;
	G = Min( G, 127.f ) / 127.f * (GDS9MixRaw[0] * 0.5f / 127.f);
	if( V.Mono ) G *= V.Pan;
	if( V.Music || (!V.Auto && V.Slot==SLOT_Interface) ) return G;
	return G * V.Muffle * V.Back;
}

// ---- LowPass and HighPass: the decoded sound filtered once per pair of cutoffs (OpenAL's own filters are shelves at 5 kHz).
// The samples come from ALAudio itself: it registers a copy of the sound while its alBufferData is listened to.
static std::vector<BYTE>* GDS9Capture = NULL; static INT GDS9CaptureFormat = 0, GDS9CaptureRate = 0;
static void DS9HookBufferData( unsigned B, int Format, const void* Data, int Size, int Rate )
{
	if( GDS9Capture && Data && Size>0 ) { GDS9Capture->assign( (const BYTE*)Data, (const BYTE*)Data + Size ); GDS9CaptureFormat = Format; GDS9CaptureRate = Rate; }
	if( R_alBufferData() ) R_alBufferData()( B, Format, Data, Size, Rate );
}
template<class T> static void DS9Biquad( T* S, INT N, INT Ch, DOUBLE Rate, DOUBLE Hz, UBOOL High )
{
	if( Hz<=0.0 || Hz>=Rate * 0.49 ) return;
	const DOUBLE W = 2.0 * 3.14159265358979 * Hz / Rate, C = cos( W ), A = sin( W ) / (2.0 * 0.70710678), A0 = 1.0 + A;      // Butterworth, 2 poles
	const DOUBLE B1 = (High ? -(1.0 + C) : 1.0 - C) / A0, B0 = (High ? (1.0 + C) : (1.0 - C)) * 0.5 / A0, A1 = -2.0 * C / A0, A2 = (1.0 - A) / A0;
	const DOUBLE Top = sizeof(T)==2 ? 32767.0 : 1e9;
	for( INT c=0; c<Ch; c++ )
	{
		DOUBLE x1 = 0, x2 = 0, y1 = 0, y2 = 0; const INT Warm = Min<INT>( N, (INT)(Rate * 0.25) );
		for( INT i=N-Warm; i<N; i++ ) { const DOUBLE x = S[i*Ch+c], y = B0*x + B1*x1 + B0*x2 - A1*y1 - A2*y2; x2 = x1; x1 = x; y2 = y1; y1 = y; }      // so that a loop has no seam
		for( INT i=0; i<N; i++ ) { const DOUBLE x = S[i*Ch+c], y = B0*x + B1*x1 + B0*x2 - A1*y1 - A2*y2; x2 = x1; x1 = x; y2 = y1; y1 = y; S[i*Ch+c] = (T)(y>Top ? Top : y<-Top ? -Top : y); }
	}
}
static unsigned DS9FilteredBuffer( USound* S, FLOAT Low, FLOAT High )      // 0: none
{
	struct FKey { INT Sound, Low, High; bool operator<( const FKey& O ) const { return Sound!=O.Sound ? Sound<O.Sound : Low!=O.Low ? Low<O.Low : High<O.High; } };
	static std::map<FKey,unsigned> Made; static std::map<INT,FString> Names;
	const FKey K = { (INT)S->GetIndex(), (INT)Low, (INT)High };
	if( Names.count( K.Sound ) && Names[K.Sound]!=FString( S->GetPathName() ) )      // the index belongs to another sound now: its buffers are left
	{
		for( std::map<FKey,unsigned>::iterator It = Made.begin(); It!=Made.end(); ) { if( It->first.Sound==K.Sound ) Made.erase( It++ ); else ++It; }
	}
	Names[K.Sound] = S->GetPathName();
	std::map<FKey,unsigned>::iterator It = Made.find( K ); if( It!=Made.end() ) return It->second;
	Made[K] = 0;
	S->Data.Load(); if( !S->Data.Num() || !R_alGenBuffers() ) return 0;
	static INT n = 0;
	USound* Copy = (USound*)UObject::StaticConstructObject( USound::StaticClass(), UObject::GetTransientPackage(), FName( *FString::Printf( TEXT("DS9Filtered%i"), n++ ) ), RF_Transient );
	if( !Copy ) return 0;
	Copy->FileType = S->FileType; Copy->Data.Add( S->Data.Num() ); appMemcpy( &Copy->Data(0), &S->Data(0), S->Data.Num() );
	std::vector<BYTE> Pcm; GDS9Capture = &Pcm; USound::Audio->RegisterSound( Copy ); GDS9Capture = NULL;
	if( Copy->Handle && Copy->Handle!=(void*)-1 ) USound::Audio->UnregisterSound( Copy );
	const INT F = GDS9CaptureFormat, Ch = F==0x1103 || F==0x10011 ? 2 : 1; const UBOOL Float = F==0x10010 || F==0x10011;
	if( Pcm.empty() || (!Float && F!=0x1101 && F!=0x1103) ) { if( NativeLog() ) debugf( TEXT("DS9Mixer: %s cannot be filtered (format %x, %i bytes)"), S->GetPathName(), F, (INT)Pcm.size() ); return 0; }
	const INT N = (INT)Pcm.size() / (Ch * (Float ? 4 : 2));
	for( INT h=0; h<2; h++ )
	{
		const FLOAT Hz = h ? High : Low; if( Hz<=0.f ) continue;
		if( Float ) DS9Biquad( (FLOAT*)&Pcm[0], N, Ch, GDS9CaptureRate, Hz, h ); else DS9Biquad( (SWORD*)&Pcm[0], N, Ch, GDS9CaptureRate, Hz, h );
	}
	unsigned B = 0; R_alGenBuffers()( 1, &B ); if( B ) R_alBufferData()( B, F, &Pcm[0], (int)Pcm.size(), GDS9CaptureRate );
	if( R_alGetError()() ) B = 0;
	Made[K] = B;
	if( NativeLog() ) debugf( TEXT("DS9Mixer: %s filtered, low-pass %.0f, high-pass %.0f Hz (buffer %u, %i samples)"), S->GetPathName(), Low, High, B, N );
	return B;
}
static unsigned DS9FilterFor( AActor* A, USound* S )
{
	static UFloatProperty *LowP = NULL, *HighP = NULL; static UBOOL LT = 0, HT = 0; if( !A || !S || DS9IsMusicSound( S ) ) return 0;
	const FLOAT Low = DS9ActorFloat( A, TEXT("LowPass"), LowP, LT ), High = DS9ActorFloat( A, TEXT("HighPass"), HighP, HT );
	return Low>0.f || High>0.f ? DS9FilteredBuffer( S, Low, High ) : 0;
}

// ---- what ALAudio calls
struct FDS9Playing { UBOOL Active; unsigned Buffer; AActor* Actor; INT Id; USound* Sound; FVector Place; FLOAT Volume, Radius; UBOOL World; };
static FDS9Playing GDS9Playing;
static unsigned GDS9ReverbSlot = 0; static INT GDS9ReverbSend = 0;
static void DS9AddVoice( unsigned Src )
{
	FDS9Voice* V = DS9FindVoice( Src ); if( !V ) for( INT i=0; i<ARRAY_COUNT(GDS9Voices) && !V; i++ ) if( !GDS9Voices[i].Src ) V = &GDS9Voices[i];
	if( !V ) return;
	const FDS9Playing& P = GDS9Playing; appMemzero( V, sizeof *V );
	V->Actor = P.Actor; V->Sound = P.Sound; V->Slot = (P.Id & 14) >> 1; V->Volume = P.Volume; V->Radius = P.Radius; V->Place = P.Actor ? P.Actor->Location : P.Place;
	V->Muffle = V->Back = V->Occl = 1.f; V->Rate = 1.f / 3.f; V->Music = DS9IsMusicSound( P.Sound );
	V->Level = V->Slot==SLOT_Ambient ? 0.f : 1.f;            // PlaySound 0x10607e40: a track in the ambient slot rises from 0 in 3 s, any other is there at once
	V->Past = 0; V->Speech = V->Slot==SLOT_Talk && !V->Music;
	V->Auto = V->Slot==SLOT_Ambient && P.Actor && P.Actor->AmbientSound==P.Sound; V->Loop = !V->Auto && DS9SoundLoops( P.Sound );
	if( V->Loop && V->Actor ) for( INT i=0; i<ARRAY_COUNT(GDS9Voices); i++ )      // the same loop of the same maker again (SLOT_None): in its place, not on top of it
		if( &GDS9Voices[i]!=V && GDS9Voices[i].Src && GDS9Voices[i].Actor==V->Actor && GDS9Voices[i].Sound==V->Sound && R_alSourceStop() ) R_alSourceStop()( GDS9Voices[i].Src );
	{
		int B = (int)P.Buffer, Ch = 1; if( !B && R_alGetSourcei() ) R_alGetSourcei()( Src, 0x1009, &B );
		if( B && R_alGetBufferi() ) R_alGetBufferi()( (unsigned)B, 0x2003, &Ch );      // AL_CHANNELS
		V->Mono = Ch<2; V->Pan = 1.41421356f;
		if( V->Music && R_alSourcei() ) R_alSourcei()( Src, 0x1214, 0 );               // AL_SOURCE_SPATIALIZE_SOFT: music is not in a place
	}
	float Base = 0.f; if( R_alGetSourcef() ) R_alGetSourcef()( Src, DAL_GAIN, &Base );
	V->Base = Base; V->Src = Src;
	V->Pitch = V->Doppler = 1.f; if( R_alGetSourcef() ) R_alGetSourcef()( Src, 0x1003, &V->Pitch );      // AL_PITCH
	R_alSourcef()( Src, DAL_ROLLOFF, 0.f ); R_alSourcef()( Src, DAL_MAX_GAIN, 2.f ); R_alSourcef()( Src, DAL_GAIN, DS9VoiceGain( *V ) );
	R_alSourcei()( Src, DAL_DIRECT_FILTER, 0 );
	if( P.Buffer ) R_alSourcei()( Src, 0x1009, (int)P.Buffer );      // AL_BUFFER: the filtered sound
	if( V->Loop ) R_alSourcei()( Src, DAL_LOOPING, 1 );
	// Actor.StartTimeOffset: seconds into the sound it starts at (PlaySound: start time = now - offset; StartSample 0x10605f50 sets that
	// place for streams (music) and for 2D samples). The music events set it on the HUD while they play (CTVE_MusicEvent.Trigger).
	// Past the end: nothing is heard (the music it replaces fades out all the same).
	if( V->Actor && (V->Music || P.Buffer) && R_alGetBufferi() )
	{
		static UFloatProperty* OffP = NULL; static UBOOL OffT = 0; const FLOAT Off = DS9ActorFloat( V->Actor, TEXT("StartTimeOffset"), OffP, OffT );
		static INT No = -1; if( No<0 ) No = getenv( "DS9_NO_MUSIC_OFFSET" ) ? 1 : 0;
		int B = 0; if( Off>0.f && !No ) R_alGetSourcei()( Src, 0x1009, &B );
		if( B )
		{
			int Freq = 0, Bits = 0, Ch = 0, Size = 0; R_alGetBufferi()( (unsigned)B, 0x2001, &Freq ); R_alGetBufferi()( (unsigned)B, 0x2002, &Bits ); R_alGetBufferi()( (unsigned)B, 0x2003, &Ch ); R_alGetBufferi()( (unsigned)B, 0x2004, &Size );
			const FLOAT Len = Freq>0 && Bits>0 && Ch>0 ? (FLOAT)Size / ((FLOAT)Freq * Ch * Bits / 8.f) : 0.f;
			if( Len>0.f && Off>=Len ) V->Past = !V->Loop;
			else if( Len>0.f ) R_alSourcef()( Src, 0x1024, Off );      // AL_SEC_OFFSET
			if( NativeLog() ) debugf( TEXT("DS9Mixer: %s starts at %.1f of %.1f s%s"), V->Sound->GetPathName(), Off, Len, V->Past ? TEXT(": past its end, not heard") : TEXT("") );
		}
	}
	if( GDS9ReverbSlot && !V->Music && V->Slot!=SLOT_Interface && R_alSource3i() ) R_alSource3i()( Src, DAL_AUX_SEND_FILTER, (int)GDS9ReverbSlot, GDS9ReverbSend, 0 );
	if( R_alGetError() ) R_alGetError()();               // ALAudio asks for errors after its own calls only
	if( V->Loop && NativeLog() ) debugf( TEXT("DS9Mixer: %s loops (%s, slot %i)"), P.Sound->GetPathName(), P.Actor ? P.Actor->GetName() : TEXT("nobody"), V->Slot );
}
static void DS9HookSourcePlay( unsigned Src ) { if( GDS9Playing.Active && DS9MixerOn() && GDS9Playing.Sound ) { DS9AddVoice( Src ); GDS9Playing.Active = 0; } if( R_alSourcePlay() ) R_alSourcePlay()( Src );  if( FDS9Voice* V = DS9FindVoice( Src ) ) if( V->Past && R_alSourceStop() ) R_alSourceStop()( Src ); }
static void DS9HookSourcef( unsigned Src, int Param, float Value )
{
	if( FDS9Voice* V = Param==DAL_GAIN || Param==DAL_MAX_GAIN || Param==DAL_ROLLOFF || Param==0x1003 ? DS9FindVoice( Src ) : NULL )
	{
		if( Param==DAL_GAIN ) { V->Base = Value; Value = DS9VoiceGain( *V ); }
		else if( Param==0x1003 ) { V->Pitch = Value; Value *= V->Doppler; }
		else Value = Param==DAL_ROLLOFF ? 0.f : 2.f;
	}
	if( R_alSourcef() ) R_alSourcef()( Src, Param, Value );
}
static void DS9HookSourcei( unsigned Src, int Param, int Value )
{
	if( Param==DAL_DIRECT_FILTER && DS9FindVoice( Src ) ) return;
	if( R_alSourcei() ) R_alSourcei()( Src, Param, Value );
}
static void DS9HookGetSourcei( unsigned Src, int Param, int* Value )
{
	if( R_alGetSourcei() ) R_alGetSourcei()( Src, Param, Value );
	if( Param==DAL_SOURCE_STATE && Value && *Value==DAL_PAUSED ) { FDS9Voice* V = DS9FindVoice( Src ); if( V && V->Paused ) *Value = DAL_PLAYING; }
}
static void DS9HookDeleteSources( int N, const unsigned* Srcs )
{
	for( INT i=0; i<N; i++ ) if( FDS9Voice* V = DS9FindVoice( Srcs[i] ) )
	{
		if( V->Music && V->Slot!=SLOT_Ambient ) { USound** C = DS9CurrentMusic(); if( C && *C==V->Sound ) *C = NULL; }      // a track that ended
		V->Src = 0;
	}
	if( R_alDeleteSources() ) R_alDeleteSources()( N, Srcs );
}
#if DS9_WIN
static void __cdecl DS9WBufferData( unsigned B, int F, const void* D, int S, int R ) { DS9HookBufferData( B, F, D, S, R ); }
static void __cdecl DS9WSourcePlay( unsigned S ) { DS9HookSourcePlay( S ); }
static void __cdecl DS9WSourcef( unsigned S, int P, float V ) { DS9HookSourcef( S, P, V ); }
static void __cdecl DS9WSourcei( unsigned S, int P, int V ) { DS9HookSourcei( S, P, V ); }
static void __cdecl DS9WGetSourcei( unsigned S, int P, int* V ) { DS9HookGetSourcei( S, P, V ); }
static void __cdecl DS9WDeleteSources( int N, const unsigned* S ) { DS9HookDeleteSources( N, S ); }
static void DS9WinMixerHooks( HMODULE A )
{
	const char* Dll = "OpenAL32.dll"; INT n = 0;
	n += DS9PatchImport( A, Dll, "alSourcePlay", (void*)DS9WSourcePlay )!=NULL; n += DS9PatchImport( A, Dll, "alSourcef", (void*)DS9WSourcef )!=NULL;
	n += DS9PatchImport( A, Dll, "alSourcei", (void*)DS9WSourcei )!=NULL; n += DS9PatchImport( A, Dll, "alGetSourcei", (void*)DS9WGetSourcei )!=NULL;
	n += DS9PatchImport( A, Dll, "alDeleteSources", (void*)DS9WDeleteSources )!=NULL;
	n += DS9PatchImport( A, Dll, "alBufferData", (void*)DS9WBufferData )!=NULL;
	if( n!=6 ) fprintf( stderr, "DS9Mixer: %d of ALAudio.dll's 6 OpenAL calls hooked\n", n );
}
#else
extern "C" void alBufferData( unsigned B, int F, const void* D, int S, int R ) { DS9HookBufferData( B, F, D, S, R ); }
extern "C" void alSourcePlay( unsigned S ) { DS9HookSourcePlay( S ); }
extern "C" void alSourcef( unsigned S, int P, float V ) { DS9HookSourcef( S, P, V ); }
extern "C" void alSourcei( unsigned S, int P, int V ) { DS9HookSourcei( S, P, V ); }
extern "C" void alGetSourcei( unsigned S, int P, int* V ) { DS9HookGetSourcei( S, P, V ); }
extern "C" void alDeleteSources( int N, const unsigned* S ) { DS9HookDeleteSources( N, S ); }
DS9_MAC_REPLACE( "alBufferData", alBufferData ) DS9_MAC_REPLACE( "alSourcePlay", alSourcePlay ) DS9_MAC_REPLACE( "alSourcef", alSourcef )
DS9_MAC_REPLACE( "alSourcei", alSourcei ) DS9_MAC_REPLACE( "alGetSourcei", alGetSourcei ) DS9_MAC_REPLACE( "alDeleteSources", alDeleteSources )
#endif

// ---- PlaySound, both slots (469e's engine calls the long one; the short one leads to it)
typedef UBOOL (DS9_CC *FAudioPlay7)( UAudioSubsystem* This DS9_EDX, AActor*, INT, USound*, DS9_BYVAL(FVector), FLOAT, FLOAT, FLOAT );
typedef UBOOL (DS9_CC *FAudioPlay10)( UAudioSubsystem* This DS9_EDX, AActor*, INT, USound*, DS9_BYVAL(FVector), DS9_BYVAL(FVector), FLOAT, FLOAT, FLOAT, FLOAT, UBOOL );
static UBOOL GDS9MusicDecided = 0;
static FAudioPlay7 GRealAudioPlay7 = NULL; static FAudioPlay10 GRealAudioPlay10 = NULL;
// Music: 0 when the track is not to be started; the others begin to fade out.
static UBOOL DS9MusicMayStart( INT Id, USound* S, const FVector& L, FLOAT Volume, FLOAT Radius )
{
	if( !DS9MixerOn() || !S || S==(USound*)-1 || Volume<=0.f || !DS9IsMusicSound( S ) ) return 1;
	const UBOOL Amb = ((Id & 14) >> 1)==SLOT_Ambient; const FLOAT Loud = Volume * (Radius>0.f && GDS9CamKnown ? Max( 1.f - (L - GDS9Cam).Size() / Radius, 0.0001f ) : 1.f);
	for( INT i=0; i<ARRAY_COUNT(GDS9Voices); i++ )
	{
		FDS9Voice& V = GDS9Voices[i]; if( !V.Src || !V.Music || V.Rate<0.f ) continue;
		if( V.Sound==S ) return 0;
		if( Amb && (V.Slot!=SLOT_Ambient || Loud<V.Volume * (V.Radius>0.f && GDS9CamKnown ? Max( 1.f - (V.Place - GDS9Cam).Size() / V.Radius, 0.0001f ) : 1.f)) ) return 0;
		V.Rate = -1.f / 3.f;
	}
	if( !Amb ) if( USound** C = DS9CurrentMusic() ) *C = S;
	if( NativeLog() ) debugf( TEXT("DS9Mixer: music %s%s"), S->GetPathName(), Amb ? TEXT(" (ambient)") : TEXT("") );
	return 1;
}
static void DS9BeginPlay( AActor* A, INT Id, USound* S, const FVector& L, FLOAT Volume, FLOAT Radius )
{
	if( GDS9TrueRadius>0.f ) Radius = GDS9TrueRadius;
	GDS9Playing.Active = 0; GDS9Playing.Buffer = A && S && S!=(USound*)-1 && Volume>0.f ? DS9FilterFor( A, S ) : 0;
	GDS9Playing.Active = 1; GDS9Playing.Actor = A; GDS9Playing.Id = Id; GDS9Playing.Sound = S; GDS9Playing.Place = L; GDS9Playing.Volume = Volume; GDS9Playing.Radius = Radius;
}
static UBOOL DS9_CC DS9AudioPlay7( UAudioSubsystem* This DS9_EDXP, AActor* A, INT Id, USound* S, DS9_BYVAL(FVector) L, FLOAT Volume, FLOAT Radius, FLOAT Pitch )
{
	if( !GDS9MusicDecided && !DS9MusicMayStart( Id, S, *DS9_BV_PTR(L), Volume, Radius ) ) return 0;
	const UBOOL Was = GDS9MusicDecided; GDS9MusicDecided = 1;
	DS9BeginPlay( A, Id, S, *DS9_BV_PTR(L), Volume, Radius );
	UBOOL R = GRealAudioPlay7( This DS9_EDXA, A, Id, S, L, Volume, Radius, Pitch ); GDS9Playing.Active = 0; GDS9MusicDecided = Was; return R;
}
static UBOOL DS9_CC DS9AudioPlay10( UAudioSubsystem* This DS9_EDXP, AActor* A, INT Id, USound* S, DS9_BYVAL(FVector) L, DS9_BYVAL(FVector) Vel, FLOAT Volume, FLOAT Radius, FLOAT Pitch, FLOAT Priority, UBOOL World )
{
	if( !GDS9MusicDecided && !DS9MusicMayStart( Id, S, *DS9_BV_PTR(L), Volume, Radius ) ) return 0;
	const UBOOL Was = GDS9MusicDecided; GDS9MusicDecided = 1;
	DS9BeginPlay( A, Id, S, *DS9_BV_PTR(L), Volume, Radius );
	UBOOL R = GRealAudioPlay10( This DS9_EDXA, A, Id, S, L, Vel, Volume, Radius, Pitch, Priority, World ); GDS9Playing.Active = 0; GDS9MusicDecided = Was; return R;
}
static void DS9MixerHook( void** VTable )
{
	if( !DS9MixerOn() || !USound::Audio || !USound::Audio->IsA( UAudioSubsystemOldUnreal469::StaticClass() ) ) return;
	typedef UBOOL (UAudioSubsystem::*P7)( AActor*, INT, USound*, FVector, FLOAT, FLOAT, FLOAT );
	typedef UBOOL (UAudioSubsystemOldUnreal469::*P10)( AActor*, INT, USound*, FVector, FVector, FLOAT, FLOAT, FLOAT, FLOAT, UBOOL );
	P7 A = &UAudioSubsystem::PlaySound; P10 B = &UAudioSubsystemOldUnreal469::PlaySound; size_t SA = VSLOT(A), SB = VSLOT(B);
	if( VTable[SA]!=(void*)DS9AudioPlay7 ) GRealAudioPlay7 = (FAudioPlay7)DS9SwapSlot( VTable, SA, (void*)DS9AudioPlay7 );
	if( VTable[SB]!=(void*)DS9AudioPlay10 ) GRealAudioPlay10 = (FAudioPlay10)DS9SwapSlot( VTable, SB, (void*)DS9AudioPlay10 );
	if( NativeLog() ) debugf( TEXT("DS9Mixer: PlaySound wrapped (slots %i and %i)"), (INT)SA, (INT)SB );
}
static void DS9MixerForget( AActor* A )                  // NULL: every maker that is not in the player's level any more
{
	if( !A || A==GDS9MixPlayer ) GDS9MixPlayer = NULL;
	for( INT i=0; i<ARRAY_COUNT(GDS9Voices); i++ )
	{
		FDS9Voice& V = GDS9Voices[i]; if( !V.Src || !V.Actor ) continue;
		if( A ? V.Actor!=A : !(V.Actor->GetFlags() & RF_EliminateObject) && !V.Actor->bDeleteMe ) continue;
		V.Actor = NULL;
		if( V.Loop && R_alSourceStop() ) R_alSourceStop()( V.Src );
	}
}

// ---- the room (reverb)
static void DS9MixerRoom( ULevel* Level )
{
	static INT State = 0, Room = -2; static FLOAT Factor = -1.f; static unsigned Effect = 0; static UByteProperty* TypeP = NULL; static UFloatProperty* FactorP = NULL; static UBoolProperty* UseP = NULL;
	if( State<0 ) return;
	if( !State )
	{
		if( !R_alcGetCurrentContext() || !R_alcGetCurrentContext()() ) return;
		State = -1;
		TypeP = FindField<UByteProperty>( AZoneInfo::StaticClass(), TEXT("ZoneRoomType") ); FactorP = FindField<UFloatProperty>( AZoneInfo::StaticClass(), TEXT("ZoneRoomFactor") );
		UseP = USound::Audio ? FindField<UBoolProperty>( USound::Audio->GetClass(), TEXT("UseReverb") ) : NULL;
		int Sends = 0; if( R_alcGetIntegerv() ) R_alcGetIntegerv()( R_alcGetContextsDevice()( R_alcGetCurrentContext()() ), DALC_MAX_SENDS, 1, &Sends );
		if( !TypeP || !FactorP || Sends<1 || !R_alGenEffects() || !R_alGenAuxiliaryEffectSlots() || !R_alAuxiliaryEffectSlotf() ) { debugf( TEXT("DS9Mixer: no room effects (%i sends)"), Sends ); return; }
		GDS9ReverbSend = Sends>1 ? 1 : 0; R_alGetError()();
		R_alGenEffects()( 1, &Effect ); R_alGenAuxiliaryEffectSlots()( 1, &GDS9ReverbSlot );
		R_alEffecti()( Effect, 0x8001, 0x8000 );         // AL_EFFECT_TYPE, AL_EFFECT_EAXREVERB
		if( R_alGetError()() || !GDS9ReverbSlot ) { debugf( TEXT("DS9Mixer: no EAX reverb") ); GDS9ReverbSlot = 0; return; }
		State = 1;
	}
	INT Want = -1; FLOAT F = 0.f;
	if( GDS9CamKnown && Level->Model && (!UseP || (*(DWORD*)((BYTE*)USound::Audio + UseP->Offset) & UseP->BitMask)) )
	{
		AZoneInfo* Z = ModelPointRegion( Level->Model, Level->GetLevelInfo(), GDS9Cam ).Zone;
		if( Z ) { Want = *((BYTE*)Z + TypeP->Offset); F = *(FLOAT*)((BYTE*)Z + FactorP->Offset); if( Z->bWaterZone ) { Want = 22; F = 0.5f; } }
		if( Want>25 || F<=0.f ) Want = -1;
	}
	if( Want==Room && F==Factor ) return;
	if( Want>=0 && Want!=Room )
	{
		const FLOAT* P = DS9ReverbPresets[Want]; static const INT Id[27] = { 1,2,3,4,5,6,7,8,9,10, 11,-1,-1, 12,13, 14,-1,-1, 15,16,17,18,19,20,21,22,23 };
		for( INT i=0; i<27; i++ )
		{
			if( Id[i]<0 ) continue;
			if( Id[i]==11 || Id[i]==14 ) { if( R_alEffectfv() ) R_alEffectfv()( Effect, Id[i], P+i ); }
			else if( Id[i]==23 ) R_alEffecti()( Effect, 23, P[i]!=0.f ); else R_alEffectf()( Effect, Id[i], P[i] );
		}
		R_alAuxiliaryEffectSloti()( GDS9ReverbSlot, 1, (int)Effect );      // AL_EFFECTSLOT_EFFECT: the parameters are copied
	}
	R_alAuxiliaryEffectSlotf()( GDS9ReverbSlot, 2, Want>=0 ? Clamp( F, 0.f, 1.f ) : 0.f );
	const int E = R_alGetError()(); Room = Want; Factor = F;
	if( NativeLog() ) debugf( TEXT("DS9Mixer: room type %i, level %f (OpenAL error %x)"), Want, F, E );
}

// ---- once a frame
static void DS9MixerTick( ULevel* Level, FLOAT DeltaSeconds )
{
	if( !DS9MixerOn() || !USound::Audio || !R_alSourcef() ) return;
	GDS9CamKnown = DS9CameraPos( Level, GDS9Cam );
	GDS9CamVelocity = FVector( 0, 0, 0 );
	if( UClient* C = Level->Engine ? Level->Engine->Client : NULL )
		for( INT i=0; i<C->Viewports.Num(); i++ )
			if( APlayerPawn* P = C->Viewports(i) ? C->Viewports(i)->Actor : NULL ) { AActor* From = P->ViewTarget ? P->ViewTarget : P; GDS9CamVelocity = From->Velocity; break; }
	ALevelInfo* LI = Level->GetLevelInfo();
	GDS9MixPlayer = NULL; if( UClient* Cl = Level->Engine ? Level->Engine->Client : NULL ) for( INT i=0; i<Cl->Viewports.Num(); i++ ) if( Cl->Viewports(i) && Cl->Viewports(i)->Actor && Cl->Viewports(i)->Actor->XLevel==Level ) GDS9MixPlayer = Cl->Viewports(i)->Actor;
	{ static UByteProperty* P = NULL; static UIntProperty* Pi = NULL; static UFloatProperty* Pf = NULL; static UBOOL T = 0;
	  if( !T++ ) { P = FindField<UByteProperty>( ALevelInfo::StaticClass(), TEXT("AmbientBus") ); Pi = FindField<UIntProperty>( ALevelInfo::StaticClass(), TEXT("AmbientBus") ); Pf = FindField<UFloatProperty>( ALevelInfo::StaticClass(), TEXT("AmbientBus") ); }
	  const FLOAT B = P ? *((BYTE*)LI + P->Offset) : Pi ? *(INT*)((BYTE*)LI + Pi->Offset) : Pf ? *(FLOAT*)((BYTE*)LI + Pf->Offset) : 128.f; GDS9AmbientBus = B / 128.f; }
	static UBOOL WasPaused = 0; const UBOOL Paused = LI->Pauser.Len()>0;
	if( Paused!=WasPaused )
	{
		WasPaused = Paused; INT n = 0;
		for( INT i=0; i<ARRAY_COUNT(GDS9Voices); i++ )
		{
			FDS9Voice& V = GDS9Voices[i]; if( !V.Src ) continue;
			if( Paused ) { int St = 0; R_alGetSourcei()( V.Src, DAL_SOURCE_STATE, &St ); if( St==DAL_PLAYING ) { V.Paused = 1; R_alSourcePause()( V.Src ); n++; } }
			else if( V.Paused ) { V.Paused = 0; R_alSourcePlay()( V.Src ); n++; }
		}
		if( NativeLog() ) debugf( TEXT("DS9Mixer: %s, %i sounds"), Paused ? TEXT("paused") : TEXT("going on"), n );
	}
	DS9MixerRoom( Level );
	static unsigned Filter = 0; static UBOOL FilterTried = 0;
	if( !FilterTried && R_alGenFilters() ) { FilterTried = 1; R_alGenFilters()( 1, &Filter ); if( Filter ) R_alFilteri()( Filter, 0x8001, 1 ); }     // AL_FILTER_LOWPASS
	static INT Ticks = 0; Ticks++;
	const FLOAT Step = Clamp( DeltaSeconds * 4.f, 0.f, 1.f );
	for( INT i=0; i<ARRAY_COUNT(GDS9Voices); i++ )
	{
		FDS9Voice& V = GDS9Voices[i]; if( !V.Src || V.Paused ) continue;
		int St = 0; R_alGetSourcei()( V.Src, DAL_SOURCE_STATE, &St ); if( St!=DAL_PLAYING ) continue;      // ALAudio deletes it soon
		if( V.Actor ) V.Place = V.Actor->Location;
		if( V.Music )
		{
			USound** C = DS9CurrentMusic(); if( C && V.Slot!=SLOT_Ambient && *C!=V.Sound ) V.Rate = -1.f / 3.f;
			V.Level = Clamp( V.Level + V.Rate * DeltaSeconds, 0.f, 1.f );
			if( V.Level==0.f && V.Rate<0.f ) { if( NativeLog() ) debugf( TEXT("DS9Mixer: music %s faded out"), V.Sound->GetPathName() ); R_alSourceStop()( V.Src ); continue; }
		}
		if( V.Auto && V.Actor ) V.Radius = V.Actor->WorldSoundRadius();
		FLOAT Muffle = 1.f, HF = 1.f, Back = 1.f;
		if( !V.Music && V.Slot!=SLOT_Interface && GDS9CamKnown )
		{
			static UFloatProperty* ObP = NULL; static UBOOL ObT = 0;
			const FLOAT f = V.Actor ? DS9ActorFloat( V.Actor, TEXT("ObstructionFactor"), ObP, ObT ) : 0.f;
			if( f>0.f && Level->Model )
			{
				if( (Ticks + i) % 4==0 || !V.Tick ) { V.Occl = ModelFastLineCheck( Level->Model, GDS9Cam, V.Place ) ? 1.f : 0.f; V.Tick = 1; }
				if( V.Occl==0.f ) { Muffle = f<0.5f ? 1.f - f : 1.5f - f; const FLOAT Cut = (1.f - f) * (11025.f - 100.f) + 100.f; HF = 1.f / appSqrt( 1.f + Square( 5000.f / Max( Cut, 100.f ) ) ); }
			}
			const FVector D( V.Place.X - GDS9Cam.X, V.Place.Y - GDS9Cam.Y, -(V.Place.Z - GDS9Cam.Z) );      // as OpenAL has it
			const FLOAT L = D.Size(); if( L>64.f ) { const FLOAT Dot = (D | GDS9ListenerAt) / L; Back = 0.855f + 0.145f * Clamp( Dot * 10.f, -1.f, 1.f ); }
			const FVector Right = GDS9ListenerAt ^ GDS9ListenerUp; const FLOAT RL = Right.Size(); FLOAT Pan = 1.41421356f;
			if( L>1.f && RL>0.01f )
			{
				const FLOAT p = 1.f - appAcos( Clamp( (D | Right) / (L * RL), -1.f, 1.f ) ) / 3.14159265f, Le = Min( 2.f * (1.f - p), 1.f ), Ri = Min( 2.f * p, 1.f );
				Pan = appSqrt( Le * Le + Ri * Ri ); if( L<64.f ) Pan += (1.41421356f - Pan) * (1.f - L / 64.f);
			}
			V.Pan = V.Tick<2 ? Pan : V.Pan + Clamp( Pan - V.Pan, -Step, Step );
		}
		if( V.Tick<2 ) { V.Tick = 2; V.Muffle = Muffle; V.Back = Back; }
		else { V.Muffle += Clamp( Muffle - V.Muffle, -Step, Step ); V.Back += Clamp( Back - V.Back, -Step, Step ); }
		R_alSourcef()( V.Src, DAL_GAIN, DS9VoiceGain( V ) );
		// Doppler (Miles.dll Update 0x106088c0: the maker's velocity less the view's, none for speech; x 0.01905 as places, x 0.0003 in SetItVolume;
		// mssfast.m3d 0x22601260: rate x 0.355 / (0.355 + that speed), the speed negative when they come closer): 1% at 600 units
		// a second, as recorded from the original (a velocity set on DS9_Ops's Keypoints: x 1.0098). Here 0.5 to 2 at most.
		static INT NoDoppler = -1; if( NoDoppler<0 ) NoDoppler = getenv( "DS9_NO_DOPPLER" ) ? 1 : 0;
		if( !NoDoppler && !V.Music && !V.Speech && V.Actor && V.Slot!=SLOT_Interface && GDS9CamKnown )
		{
			const FVector Vel = V.Actor->Velocity - GDS9CamVelocity; FLOAT s = Vel.Size() * (0.01905f * 0.0003f);
			if( ((V.Place - GDS9Cam) | Vel)<0.f ) s = -s;
			const FLOAT D = 0.355f + s<0.1775f ? 2.f : Max( 0.355f / (0.355f + s), 0.5f );
			const FLOAT Now = V.Doppler + Clamp( D - V.Doppler, -Step, Step );
			if( Abs( Now - V.Doppler )>0.0005f || (Now!=V.Doppler && D==1.f) ) { V.Doppler = Now; R_alSourcef()( V.Src, 0x1003, V.Pitch * V.Doppler ); }
		}
		if( Filter && V.Filtered!=(HF<1.f) )
		{
			V.Filtered = HF<1.f;
			if( V.Filtered ) { R_alFilterf()( Filter, 1, 1.f ); R_alFilterf()( Filter, 2, HF ); }
			R_alSourcei()( V.Src, DAL_DIRECT_FILTER, V.Filtered ? (int)Filter : 0 );
		}
	}
	if( R_alGetError() ) R_alGetError()();
}
