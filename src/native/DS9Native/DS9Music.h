/*=============================================================================
	DS9Music.h: The Fallen's MP3 music on 469e, and the title music setting.

	The game's music Sounds (sounds\Music.uax: Music.Trks_Action.ulys_actn_trk, ...) are stubs: FileType "wav" and the
	four bytes "X \r\n" as data. The original engine played <game>\mp3\<sound name>.mp3 in their place (the scripts play
	them as ordinary sounds: CTVE_MusicEvent, CTVE_Director, CTVE_FillerMusic, CTV_Player through HUD.PlaySound). On 469e a
	stub is four bytes of nothing, so there was no music. Here USound::PostLoad (its vtable slot) gives every stub the
	bytes of ..\mp3\<name>.mp3 before the audio subsystem can see it; 469e's ALAudio decodes MP3 (libmpg123).

	A sound can reach the audio subsystem before its PostLoad: after a level change (the audio device exists then) 469e
	registers the level's sounds while it loads them, and the stubs went to OpenAL empty, for good (the main menu's
	federation_thme was silent after the title intro; started directly, CM_SpaceStation had its music). So the audio
	subsystem's RegisterSound is wrapped as well (its vtable slot, from the level tick once USound::Audio exists) and
	fills a stub first.

	Menu music (new, Engine.DS9Settings.TitleMusic; Options > Audio, and the Android app's setup screen): a music file
	(MP3, Ogg Vorbis, FLAC, WAV) instead of the main menu's track.
	  native(745) static final function Sound TitleMusicSound( string File )  a transient Sound holding the file (None if
	                                                                          it cannot be read); one per file, kept
	  native(746) static final function string MusicFile( int Index )         the Index-th music file of ..\mp3 and
	                                                                          ..\CustomMusic (name order; "" past the end)
=============================================================================*/


static const TCHAR* DS9MusicDir = TEXT("../mp3");
static const TCHAR* DS9CustomMusicDir = TEXT("../CustomMusic");

// The music file types ALAudio decodes (Ogg Vorbis itself, MP3 with mpg123, FLAC and WAV with libsndfile) by the file's
// extension ("" for any other); .oga is Ogg.
static const TCHAR* DS9MusicType( const TCHAR* File )
{
	const TCHAR* Dot = NULL; for( const TCHAR* c=File; *c; c++ ) if( *c=='.' ) Dot = c; else if( *c=='/' || *c=='\\' ) Dot = NULL;
	if( !Dot ) return TEXT("");
	if( !appStricmp( Dot+1, TEXT("mp3") ) ) return TEXT("mp3");
	if( !appStricmp( Dot+1, TEXT("ogg") ) || !appStricmp( Dot+1, TEXT("oga") ) ) return TEXT("ogg");
	if( !appStricmp( Dot+1, TEXT("flac") ) ) return TEXT("flac");
	if( !appStricmp( Dot+1, TEXT("wav") ) ) return TEXT("wav");
	return TEXT("");
}

// Puts a music file's bytes into a Sound (at most 128 MB: the file stays in memory and ALAudio decodes it whole).
static UBOOL DS9SoundFromFile( USound* S, const TCHAR* File )
{
	TArray<BYTE> Bytes;
	INT Size = GFileManager->FileSize( File );
	if( Size<16 || Size>128*1024*1024 || !appLoadFileToArray( Bytes, File ) || Bytes.Num()<16 )
		return 0;
	S->Data.Empty(); S->Data.Add( Bytes.Num() ); appMemcpy( &S->Data(0), &Bytes(0), Bytes.Num() );
	const TCHAR* Type = DS9MusicType( File );
	S->FileType = FName( *Type ? Type : TEXT("mp3") ); S->OriginalSize = Bytes.Num(); S->Duration = -1.f;
	return 1;
}

// A music stub of the game's packages gets the MP3 it stands for.
static UBOOL DS9FillMusicStub( USound* S )
{
	// a stub's export is 11 bytes (no tagged properties, FileType, the lazy array of 4): other sounds are not loaded here
	ULinkerLoad* L = S ? S->GetLinker() : NULL;
	if( !L || S->GetLinkerIndex()<0 || S->GetLinkerIndex()>=L->ExportMap.Num() || L->ExportMap( S->GetLinkerIndex() ).SerialSize>32 )
		return 0;
	S->Data.Load();
	if( S->Data.Num()!=4 || appMemcmp( &S->Data(0), "X \r\n", 4 )!=0 )
		return 0;
	FString File = FString::Printf( TEXT("%s/%s.mp3"), DS9MusicDir, S->GetName() );
	UBOOL Ok = DS9SoundFromFile( S, *File );
	if( NativeLog() || !Ok )
		debugf( TEXT("DS9Music: %s %s"), S->GetPathName(), Ok ? *FString::Printf( TEXT("plays %s"), *File ) : *FString::Printf( TEXT("has no %s"), *File ) );
	return Ok;
}

// The length of an Ogg Vorbis sound (tools/convert_pkg.py converts the game's IMA ADPCM sounds to it): 469e's
// USound::GetDuration reads WAV headers only and gave 0, which cut every dialogue line short. The identification header
// has the rate, the last page's granule position the sample count.
static void DS9OggDuration( USound* S )
{
	if( !S || S->FileType!=FName( TEXT("ogg") ) ) return;
	S->Data.Load(); INT N = S->Data.Num(); if( N<64 ) return;
	const BYTE* D = &S->Data(0);
	if( appMemcmp( D, "OggS", 4 ) ) return;
	INT Rate = 0;
	for( INT i=0; i+16<N && i<512; i++ ) if( D[i]==1 && !appMemcmp( D+i+1, "vorbis", 6 ) ) { Rate = *(const INT*)(D+i+12); break; }
	QWORD Granule = 0;
	for( INT i=N-27; i>=0; i-- ) if( !appMemcmp( D+i, "OggS", 4 ) ) { Granule = *(const QWORD*)(D+i+6); break; }
	if( Rate>0 && Granule>0 && Granule<(QWORD)Rate*3600 ) S->Duration = (FLOAT)((DOUBLE)Granule / Rate);
}

typedef void (DS9_CC *FSoundPostLoadABI)( USound* This DS9_EDX );
static FSoundPostLoadABI GRealSoundPostLoad = NULL;
static void DS9_CC DS9SoundPostLoad( USound* This DS9_EDXP )
{
	DS9FillMusicStub( This );
	DS9OggDuration( This );
	GRealSoundPostLoad( This DS9_EDXA );
}
// UAudioSubsystem::RegisterSound: a stub gets its MP3 before the subsystem buffers it.
typedef void (DS9_CC *FRegisterSoundABI)( UAudioSubsystem* This DS9_EDX, USound* Sound );
static FRegisterSoundABI GRealRegisterSound = NULL;
static void DS9_CC DS9RegisterSound( UAudioSubsystem* This DS9_EDXP, USound* Sound )
{
	if( Sound && !Sound->Handle ) DS9FillMusicStub( Sound );
	GRealRegisterSound( This DS9_EDXA, Sound );
}
static void DS9MixerHook( void** VTable );               // DS9Mixer.h
// From the level tick (DS9Dialog.h): wraps the slot once the audio subsystem exists (469e makes it after the first level).
static void DS9AudioRegisterHook()
{
	static void** Done = NULL;
	UAudioSubsystem* A = USound::Audio;
	if( !A || *(void***)A==Done ) return;
	Done = *(void***)A;
	typedef void (UAudioSubsystem::*FPtr)( USound* );
	FPtr Ptr = &UAudioSubsystem::RegisterSound; size_t Slot = VSLOT(Ptr);
	if( Done[Slot]==(void*)DS9RegisterSound ) return;
	GRealRegisterSound = (FRegisterSoundABI)DS9SwapSlot( Done, Slot, (void*)DS9RegisterSound );
	DS9MixerHook( Done );                                // DS9Mixer.h
	if( NativeLog() ) debugf( TEXT("DS9Music: %s's RegisterSound wrapped (slot %i)"), A->GetClass()->GetName(), (INT)Slot );
}

DS9_DECLARE_VTABLE( _ZTV6USound )
__attribute__((constructor)) static void DS9MusicInit()
{
	typedef void (UObject::*FPtr)();
	FPtr Ptr = &UObject::PostLoad; size_t Slot = VSLOT(Ptr);
	GRealSoundPostLoad = (FSoundPostLoadABI)DS9SwapSlot( DS9_VTABLE( USound, _ZTV6USound ), Slot, (void*)DS9SoundPostLoad );
}

static TArray<FString> DS9MusicFiles()
{
	TArray<FString> Out; const TCHAR* Dirs[2] = { DS9MusicDir, DS9CustomMusicDir };
	for( INT d=0; d<2; d++ )
	{
		TArray<FString> F = GFileManager->FindFiles( *FString::Printf( TEXT("%s/*"), Dirs[d] ), 1, 0 );
		for( INT i=0; i<F.Num(); i++ ) for( INT j=i+1; j<F.Num(); j++ )
			if( appStricmp( *F(j), *F(i) )<0 ) { FString T = F(i); F(i) = F(j); F(j) = T; }
		for( INT i=0; i<F.Num(); i++ ) if( *DS9MusicType( *F(i) ) ) Out.AddItem( FString::Printf( TEXT("%s/%s"), Dirs[d], *F(i) ) );
	}
	return Out;
}

class FDS9MusicNatives : public UObject
{
public:
	// native(745) static final function Sound TitleMusicSound( string File );
	void execTitleMusicSound( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(File); P_FINISH;
		static TMap<FString,USound*> Made;
		*(USound**)Result = NULL;
		if( !File.Len() ) return;
		if( USound** S = Made.Find( File ) ) { *(USound**)Result = *S; return; }
		USound* S = (USound*)StaticConstructObject( USound::StaticClass(), GetTransientPackage(), FName( *FString::Printf( TEXT("DS9TitleMusic%i"), Made.Num() ) ), RF_Transient );
		if( !S || !DS9SoundFromFile( S, *File ) ) { debugf( TEXT("DS9Music: title music %s cannot be read"), *File ); return; }
		S->AddToRoot(); Made.Set( *File, S );
		debugf( TEXT("DS9Music: title music %s"), *File );
		*(USound**)Result = S;
	}
	// native(746) static final function string MusicFile( int Index );
	void execMusicFile( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Index); P_FINISH;
		TArray<FString> F = DS9MusicFiles();
		*(FString*)Result = Index>=0 && Index<F.Num() ? F(Index) : FString();
	}
};
#define DS9_MUSIC_IMPLEMENTED(n,func) static BYTE GDS9Music##n = GRegisterNative( n, (Native)&FDS9MusicNatives::func );
DS9_MUSIC_IMPLEMENTED(745,execTitleMusicSound)
DS9_MUSIC_IMPLEMENTED(746,execMusicFile)
