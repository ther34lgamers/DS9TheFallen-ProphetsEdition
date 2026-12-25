/*=============================================================================
	DS9Audio.h: the game's audio settings on 469e's ALAudio.

	The original ran Miles (Miles.MilesAudioSubsystem; Default.ini: MasterVolume=160, MusicVolume=255, SFXVolume=190,
	SpeechVolume=255, all 0..255) and its scripts talk to it through console commands:
	* the Audio page of the options (UMenu.DS9_AudioClientWindow): `get/set ini:Engine.Engine.AudioDevice MasterVolume`,
	  SFXVolume, MusicVolume, SpeechVolume, UseStereo, ReverseStereo, UseReverb; `SetMasterVolume <v>`;
	  `GetSoundProviders` (space-separated list), `GetCurrentSoundProvider`, `SetSoundProvider <name>`;
	* every level change fades out (DS9_Hud.FadingOut, CTVE_EndLevel.FadingOut): `get ... MasterVolume`, then
	  `SetMasterVolume <v>` each tick down to 0, `KillSound`, `set ... MasterVolume <the value read>`;
	* the old DS9.DS9_OptionsMenu: `get/set ... SoundVolume`, MusicVolume.
	469e's ALAudio has SoundVolume, MusicVolume, SpeechVolume (0..255) and none of the rest, so the master and SFX sliders,
	the providers list and the fade did nothing.

	Here a wrapper on UGameEngine::Exec (its vtable slot; the scripts' ConsoleCommand reaches it) answers those commands:
	* the four volumes live in Engine.DS9Settings (config MasterVolume, SFXVolume, MusicVolume, SpeechVolume; the
	  defaults are the Miles section's); `get` returns them, `set` stores and saves them (SoundVolume = SFXVolume);
	* ALAudio gets SoundVolume = SFX * Master / 255, MusicVolume = Music * Master / 255, SpeechVolume = Speech * Master
	  / 255 (master as a factor on each channel: an assumption, the Miles mixer was not checked); written into the
	  device's properties (saved in its section when a setting changes, so the next start begins with the mix), at the
	  first level tick, and at a new level's first tick if a fade left a passing master (DS9AudioLevelTick);
	* `SetMasterVolume <v>` is a passing master (the fade; not saved), ended by a `set ... MasterVolume`;
	* `GetSoundProviders`/`GetCurrentSoundProvider` name the one device ("OpenAL"); `SetSoundProvider` keeps it;
	* `get ... UseStereo` is True (OpenAL mixes stereo; `set` ignored);
	* `get/set ... ReverseStereo` is kept in the game ini ([DS9Audio] ReverseStereo) and done by wrapping OpenAL's
	  alListenerfv (this library is preloaded, ALAudio.so imports the function): with it on, the listener's up vector is
	  negated, which mirrors left and right of every positional sound (the right axis is at x up). Not reversed: stereo
	  music and other non-positional stereo buffers; with HRTF (headphones) above and below are mirrored too.
=============================================================================*/

static const TCHAR* DS9AudioIni = TEXT("ini:Engine.Engine.AudioDevice");
static const TCHAR* DS9AudioProvider = TEXT("OpenAL");
static INT GDS9PassingMaster = -1;           // SetMasterVolume (the fade); -1 = the saved MasterVolume
static UBOOL (*GDS9DialogExec)( const TCHAR* Cmd, FOutputDevice& Ar ) = NULL;   // DS9Dialog.h's console commands (DS9SkipLine)
static INT GDS9ReverseStereo = -1;           // -1: not read from the ini yet
static UBOOL DS9ReverseStereo()
{
	if( GDS9ReverseStereo<0 && GConfig ) { UBOOL V = 0; GConfig->GetBool( TEXT("DS9Audio"), TEXT("ReverseStereo"), V ); GDS9ReverseStereo = V ? 1 : 0; }
	return GDS9ReverseStereo>0;
}
typedef void (__cdecl *FALListenerfv)( int, const float* );
static FVector GDS9ListenerUp( 0, 1, 0 );
static FVector GDS9ListenerAt( 0, 0, 0 );            // the listener's forward direction as OpenAL has it (z turned; DS9Mixer.h)
#if DS9_WIN
// Windows: ALAudio.dll's import of OpenAL32.dll's alListenerfv is replaced once ALAudio.dll is loaded (DS9WinAudioHooks, from the
// level tick).
static FALListenerfv GRealALListenerfv = NULL;
static void __cdecl DS9ALListenerfv( int Param, const float* Values )
{
	FALListenerfv Real = GRealALListenerfv;
#else
extern "C" void alListenerfv( int Param, const float* Values );
DS9_MAC_REPLACE( "alListenerfv", alListenerfv )
extern "C" void alListenerfv( int Param, const float* Values )
{
	static FALListenerfv Real = (FALListenerfv)DS9Next( "alListenerfv" );
#endif
	if( !Real ) return;
	if( Param==0x100F && Values ) { GDS9ListenerAt = FVector( Values[0], Values[1], Values[2] ); GDS9ListenerUp = FVector( Values[3], Values[4], Values[5] ); }
	if( Param==0x100F /*AL_ORIENTATION: at, up*/ && Values && DS9ReverseStereo() )
	{
		const float V[6] = { Values[0], Values[1], Values[2], -Values[3], -Values[4], -Values[5] };
		static UBOOL Told = 0; if( !Told++ && NativeLog() ) fprintf( stderr, "DS9Audio: reverse stereo: listener up %.2f %.2f %.2f -> %.2f %.2f %.2f\n", Values[3], Values[4], Values[5], V[3], V[4], V[5] );
		Real( Param, V ); return;
	}
	Real( Param, Values );
}
#if DS9_WIN
static void DS9WinMixerHooks( HMODULE A );            // DS9Mixer.h
static void DS9WinAudioHooks()
{
	static UBOOL Done = 0; if( Done ) return;
	HMODULE A = GetModuleHandleA( "ALAudio.dll" ); if( !A ) return;
	Done = 1;
	GRealALListenerfv = (FALListenerfv)DS9PatchImport( A, "OpenAL32.dll", "alListenerfv", (void*)DS9ALListenerfv );
	if( !GRealALListenerfv ) fprintf( stderr, "DS9Audio: ALAudio.dll's alListenerfv not hooked\n" );
	DS9WinMixerHooks( A );
}
#endif

// Engine.DS9Settings' four volume properties (0 Master, 1 SFX, 2 Music, 3 Speech) and its default object.
static UObject* DS9AudioSettings( UIntProperty** P )
{
	static UClass* C = NULL; static UIntProperty* Props[4]; static INT Tries = 0;
	if( !C && Tries<8 )
	{
		Tries++; C = FindObject<UClass>( ANY_PACKAGE, TEXT("DS9Settings") );
		const TCHAR* Names[4] = { TEXT("MasterVolume"), TEXT("SFXVolume"), TEXT("MusicVolume"), TEXT("SpeechVolume") };
		for( INT i=0; i<4; i++ ) Props[i] = C ? FindField<UIntProperty>( C, Names[i] ) : NULL;
		if( C && (!Props[0] || !Props[1] || !Props[2] || !Props[3]) ) { debugf( TEXT("DS9Audio: DS9Settings lacks the volumes") ); C = NULL; Tries = 8; }
	}
	if( !C ) return NULL;
	for( INT i=0; i<4; i++ ) P[i] = Props[i];
	return C->GetDefaultObject();
}
static INT DS9GetVolume( INT Which )
{
	UIntProperty* P[4]; UObject* D = DS9AudioSettings( P );
	const INT Miles[4] = { 160, 190, 255, 255 };
	return D ? Clamp( *(INT*)((BYTE*)D + P[Which]->Offset), 0, 255 ) : Miles[Which];
}
static void DS9SetVolume( INT Which, INT V )
{
	UIntProperty* P[4]; UObject* D = DS9AudioSettings( P ); if( !D ) return;
	*(INT*)((BYTE*)D + P[Which]->Offset) = Clamp( V, 0, 255 );
	D->SaveConfig();
}

static INT GDS9MixRaw[4] = { 160, 190, 255, 255 };   // master (a fade's passing one too), effects, music, speech as set (DS9Mixer.h)
static INT GDS9Mix[3] = { 119, 160, 160 };          // the mix as written: effects, music, speech (DS9Mixer.h)
// Write the mix into the audio device (ALAudio reads its volume properties as it plays).
static void DS9ApplyVolumes( UEngine* E, UBOOL bSave )
{
	UAudioSubsystem* A = E ? E->Audio : NULL; if( !A ) return;
	INT M = GDS9PassingMaster>=0 ? GDS9PassingMaster : DS9GetVolume( 0 );
	const TCHAR* Names[3] = { TEXT("SoundVolume"), TEXT("MusicVolume"), TEXT("SpeechVolume") };
	for( INT i=0; i<3; i++ )
	{
		UProperty* P = FindField<UProperty>( A->GetClass(), Names[i] ); if( !P ) continue;
		INT V = (DS9GetVolume( i+1 ) * M + 127) / 255;
		GDS9Mix[i] = V; GDS9MixRaw[0] = M; GDS9MixRaw[i+1] = DS9GetVolume( i+1 );
		P->ImportText( *FString::Printf( TEXT("%i"), V ), (BYTE*)A + P->Offset, 0 );
	}
	if( bSave ) A->SaveConfig();
	if( NativeLog() ) debugf( TEXT("DS9Audio: master %i%s sfx %i music %i speech %i"), M, GDS9PassingMaster>=0 ? TEXT(" (passing)") : TEXT(""),
		DS9GetVolume( 1 ), DS9GetVolume( 2 ), DS9GetVolume( 3 ) );
}

// "MasterVolume" -> 0 ... "SpeechVolume" -> 3, "SoundVolume" -> 1 (DS9_OptionsMenu); -1 otherwise.
static INT DS9VolumeIndex( const TCHAR* Name )
{
	if( appStricmp( Name, TEXT("MasterVolume") )==0 ) return 0;
	if( appStricmp( Name, TEXT("SFXVolume") )==0 || appStricmp( Name, TEXT("SoundVolume") )==0 ) return 1;
	if( appStricmp( Name, TEXT("MusicVolume") )==0 ) return 2;
	if( appStricmp( Name, TEXT("SpeechVolume") )==0 ) return 3;
	return -1;
}

typedef UBOOL (DS9_CC *FGameExecABI)( UGameEngine* This DS9_EDX, const TCHAR* Cmd, FOutputDevice& Ar );
static FGameExecABI GRealGameExec = NULL;
#if DS9_WIN
typedef UBOOL (DS9_CC *FGameExecWinABI)( FExec* This DS9_EDX, const TCHAR* Cmd, FOutputDevice& Ar );
static FGameExecWinABI GRealGameExecWin = NULL;
#endif
// The Android app's setup screen (Options > Game, "Setup screen"): DS9_APP_SETUP is set by the app. `DS9HasSetupScreen` answers
// 1 or 0; `DS9SetupScreen` tells the app (the log line "DS9APP: setup", which EngineActivity watches for in the engine output) and quits, and
// the app opens its setup screen instead of closing.
static UBOOL DS9SetupScreenExec( const TCHAR*& Str, FOutputDevice& Ar )
{
	const UBOOL Has = getenv( "DS9_APP_SETUP" )!=NULL;
	if( ParseCommand( &Str, TEXT("DS9HasSetupScreen") ) ) { Ar.Log( Has ? TEXT("1") : TEXT("0") ); return 1; }
	if( ParseCommand( &Str, TEXT("DS9SetupScreen") ) )
	{
		if( Has ) { debugf( TEXT("DS9APP: setup (quitting for the app's setup screen)") ); appRequestExit( 0 ); }
		return 1;
	}
	return 0;
}

static UBOOL DS9_CC DS9GameExec( UGameEngine* This DS9_EDXP, const TCHAR* Cmd, FOutputDevice& Ar )
{
	const TCHAR* Str = Cmd;
	if( DS9SetupScreenExec( Str, Ar ) )
		return 1;
	if( ParseCommand( &Str, TEXT("SetMasterVolume") ) )
	{
		GDS9PassingMaster = Clamp( appRound( appAtof( Str ) ), 0, 255 );
		DS9ApplyVolumes( This, 0 );
		return 1;
	}
	if( ParseCommand( &Str, TEXT("GetSoundProviders") ) || ParseCommand( &Str, TEXT("GetCurrentSoundProvider") ) )
	{
		Ar.Log( DS9AudioProvider );
		return 1;
	}
	if( ParseCommand( &Str, TEXT("SetSoundProvider") ) )
		return 1;
	UBOOL bGet = ParseCommand( &Str, TEXT("GET") ), bSet = !bGet && ParseCommand( &Str, TEXT("SET") );
	if( bGet || bSet )
	{
		TCHAR Class[256], Prop[256];
		if( ParseToken( Str, Class, ARRAY_COUNT(Class), 1 ) && appStricmp( Class, DS9AudioIni )==0 && ParseToken( Str, Prop, ARRAY_COUNT(Prop), 1 ) )
		{
			INT Which = DS9VolumeIndex( Prop );
			if( Which>=0 && bGet ) { Ar.Logf( TEXT("%i"), DS9GetVolume( Which ) ); return 1; }
			if( Which>=0 )
			{
				while( *Str==' ' ) Str++;
				DS9SetVolume( Which, appRound( appAtof( Str ) ) );
				if( Which==0 ) GDS9PassingMaster = -1;            // the fade's end restores the saved master
				DS9ApplyVolumes( This, 1 );
				return 1;
			}
			if( appStricmp( Prop, TEXT("UseStereo") )==0 ) { if( bGet ) Ar.Log( TEXT("True") ); return 1; }
			if( appStricmp( Prop, TEXT("ReverseStereo") )==0 )
			{
				if( bGet ) { Ar.Log( DS9ReverseStereo() ? TEXT("True") : TEXT("False") ); return 1; }
				while( *Str==' ' ) Str++;
				const UBOOL V = !appStricmp( Str, TEXT("True") ) || appAtoi( Str )!=0;
				GDS9ReverseStereo = V ? 1 : 0;
				if( GConfig ) { GConfig->SetBool( TEXT("DS9Audio"), TEXT("ReverseStereo"), V ); GConfig->Flush( 0 ); }
				return 1;
			}
		}
	}
	if( GDS9DialogExec && GDS9DialogExec( Cmd, Ar ) ) return 1;
#if DS9_WIN
	return GRealGameExecWin( static_cast<FExec*>( This ) DS9_EDXA, Cmd, Ar );
#else
	return GRealGameExec( This DS9_EDXA, Cmd, Ar );
#endif
}
#if DS9_WIN
// Windows: Exec overrides FExec's, so it lives in the vtable of UGameEngine's FExec part and is called with that part's address
static UBOOL DS9_CC DS9GameExecWin( FExec* Ex DS9_EDXP, const TCHAR* Cmd, FOutputDevice& Ar ) { return DS9GameExec( static_cast<UGameEngine*>( Ex ) DS9_EDXA, Cmd, Ar ); }
#endif
DS9_DECLARE_VTABLE( _ZTV11UGameEngine )
__attribute__((constructor)) static void DS9AudioInit()
{
	typedef UBOOL (UGameEngine::*FPtr)( const TCHAR*, FOutputDevice& );
	FPtr Ptr = &UGameEngine::Exec; size_t Slot = VSLOT(Ptr);
#if DS9_WIN
	GRealGameExecWin = (FGameExecWinABI)DS9SwapSlot( DS9WinVTable( "??_7UGameEngine@@6BFExec@@@" ), Slot, (void*)DS9GameExecWin );
#else
	GRealGameExec = (FGameExecABI)DS9SwapSlot( DS9_VTABLE( UGameEngine, _ZTV11UGameEngine ), Slot, (void*)DS9GameExec );
#endif
}
// Each level tick (DS9Dialog.h's ULevel::Tick hook). The first one writes the saved mix, also on a first start. A new level
// ends a passing master: the fade's state code restores the master after its Sleep, but ClientTravel happens on a later
// tick and the state's Tick sends one more SetMasterVolume of the faded value (0) before it, so every level reached
// through a fade (the main menu after the title intro, the next mission) stayed silent.
static void DS9AudioLevelTick( ULevel* Level )
{
	static ULevel* Last = NULL; static FLOAT LastTime = 0.f;
	if( !Level || !Level->GetLevelInfo() ) return;
	FLOAT T = Level->GetLevelInfo()->TimeSeconds;
	UBOOL New = Level!=Last || T<LastTime;
	Last = Level; LastTime = T;
	if( !New ) return;
	static UBOOL First = 1;
	if( First || GDS9PassingMaster>=0 ) { First = 0; GDS9PassingMaster = -1; DS9ApplyVolumes( Level->Engine, 0 ); }
}
