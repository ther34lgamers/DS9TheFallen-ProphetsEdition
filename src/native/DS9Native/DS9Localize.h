/*=============================================================================
	DS9Localize.h: an actor's localized text read as the original reads it.

	The original's AActor::PostLoad (Engine.dll 0x103d5a90), for an actor of a class with localized text, follows Unreal's
	own LoadLocalized with two passes of its own; its ULevel::SpawnActor (0x103fc3d0) runs the two for a new actor that has
	not begun play (Actor.bHasBegunPlay; a copy of one that has skips them with its BeginPlay calls), before its first event:
	  * AActor::LocalizeGeneral (0x10378a20): the actor's classes with localized text, up to eight from its own class
	    upwards, the highest first: every localized variable of the class (element "Name[i]" of an array) read from the
	    class's section of ..\int\Classes.int; a value that is there and not empty is imported into the actor itself, so
	    over what the map stored;
	  * AActor::LocalizeSpecial (0x10378680): when the actor names both a section (Actor.TextInfo) and a file
	    (Actor.FileName, the extension dropped), every localized variable of its class read from that section of
	    ..\int\<file>.int, the same way.
	469e localizes class defaults (the install splits Classes.int by package, scripts/install-localization.sh) and a map's
	actors from [<actor name>] of <map>.int only: the 130 map actors whose text lies in a named section (tricorder readings
	of consoles, crates and people, SpecialEvent and trigger messages; 169 name one, 13 a file that does not exist) showed
	the map's own text or nothing (M10's exhaust port: "Thoronide Exhaust Port" and empty lines instead of EXHAUST PORT /
	WASTE VENTING SYSTEM / CAUTION: THORONIDE GAS / TECHNOLOGY: CARDASSIAN). The files are read with DS9Document.h's
	reader (the first value of a key; keys without regard to case). Not in the editor (a map saved there would keep the text).
	DS9_469E_LOCALIZE=1: 469e's only.
=============================================================================*/

static UBOOL DS9LocalizeOff() { static INT O = -1; if( O<0 ) O = (getenv( "DS9_469E_LOCALIZE" ) && atoi( getenv( "DS9_469E_LOCALIZE" ) )==1) || GIsEditor; return O; }

// Localize( Section, Key, File ) for every localized variable of Props (and its parents), imported into A when not empty.
static INT DS9LocalizeFrom( AActor* A, UClass* Props, const FString& File, const FString& Section )
{
	FDS9IntFile* F = DS9IntFile( File ); FDS9IntFile::FSection* S = F ? F->Find( *Section ) : NULL;
	if( !S ) return 0;
	INT Set = 0;
	for( TFieldIterator<UProperty> It( Props ); It; ++It )
	{
		if( !(It->PropertyFlags & CPF_Localized) ) continue;
		for( INT i=0; i<It->ArrayDim; i++ )
		{
			const FString Key = It->ArrayDim==1 ? FString( It->GetName() ) : FString::Printf( TEXT("%s[%i]"), It->GetName(), i );
			const FString* V = NULL;
			for( INT k=0; k<S->Keys.Num() && !V; k++ ) if( !appStricmp( *S->Keys(k), *Key ) ) V = &S->Values(k);
			if( V && V->Len() )
			{
				It->ImportText( **V, (BYTE*)A + It->Offset + i*It->ElementSize, 0 ); Set++;
				if( NativeLog()>2 ) debugf( TEXT("DS9Localize: %s.%s = %s ([%s] of %s)"), A->GetName(), *Key, **V, *Section, *File );
			}
		}
	}
	return Set;
}

static void DS9LocalizeActor( AActor* A )
{
	if( !A || A->bDeleteMe || DS9LocalizeOff() || !(A->GetClass()->ClassFlags & CLASS_Localized) ) return;
	// LocalizeGeneral: the localized classes, eight at most from the actor's own upwards, the highest first
	UClass* Chain[8]; INT N = 0;
	for( UClass* C = A->GetClass(); C && N<8; C = C->GetSuperClass() ) if( C->ClassFlags & CLASS_Localized ) Chain[N++] = C;
	INT General = 0, Special = 0;
	for( INT i=N-1; i>=0; i-- ) General += DS9LocalizeFrom( A, Chain[i], TEXT("Classes.int"), Chain[i]->GetName() );
	// LocalizeSpecial: Actor.TextInfo of Actor.FileName
	static UStrProperty *TextInfo = NULL, *FileName = NULL; static UBOOL Looked = 0;
	if( !Looked++ ) { TextInfo = FindField<UStrProperty>( AActor::StaticClass(), TEXT("TextInfo") ); FileName = FindField<UStrProperty>( AActor::StaticClass(), TEXT("FileName") ); }
	if( TextInfo && FileName )
	{
		const FString& Sec = *(FString*)((BYTE*)A + TextInfo->Offset); const FString& File = *(FString*)((BYTE*)A + FileName->Offset);
		if( Sec.Len() && File.Len() ) Special = DS9LocalizeFrom( A, A->GetClass(), DS9StripExtension( File ) + TEXT(".int"), Sec );
	}
	if( NativeLog()>1 && (General || Special) ) debugf( TEXT("DS9Localize: %s: %i from Classes.int, %i from its section"), A->GetName(), General, Special );
}

// SpawnActor's pass: a new actor that has not begun play (DS9InitOrder.h calls it at the actor's first event, Spawned).
static void DS9LocalizeSpawned( AActor* A )
{
	static UBoolProperty* Begun = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) Begun = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bHasBegunPlay") );
	if( A && !(Begun && (*(DWORD*)((BYTE*)A + Begun->Offset) & Begun->BitMask)) ) DS9LocalizeActor( A );
}

// AActor::PostLoad: 469e's, then the original's two passes (maps and saved games).
typedef void (DS9_CC *FActorPostLoadABI)( AActor* This DS9_EDX );
#if DS9_WIN
static FActorPostLoadABI GRealActorPostLoad = NULL;
static void DS9_CC DS9ActorPostLoad( AActor* This DS9_EDXP )
{
	GRealActorPostLoad( This DS9_EDXA );
	DS9LocalizeActor( This );
	if( This && This->IsA( ALevelInfo::StaticClass() ) ) DS9PathNodeListsClear();         // a level loaded: its lists start empty (DS9Native.cpp)
}
__attribute__((constructor)) static void DS9ActorPostLoadInit()
{
	GRealActorPostLoad = (FActorPostLoadABI)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?PostLoad@AActor@@UAEXXZ" ), (void*)DS9ActorPostLoad );
	if( !GRealActorPostLoad ) fprintf( stderr, "DS9Localize: AActor::PostLoad not hooked\n" );
}
#else
extern "C" void DS9ActorPostLoad( AActor* This ) __asm__( "_ZN6AActor8PostLoadEv" );
DS9_MAC_REPLACE( "_ZN6AActor8PostLoadEv", DS9ActorPostLoad )
extern "C" void DS9ActorPostLoad( AActor* This )
{
	static FActorPostLoadABI Real = (FActorPostLoadABI)DS9Next( "_ZN6AActor8PostLoadEv" );
	if( Real ) Real( This );
	DS9LocalizeActor( This );
	if( This && This->IsA( ALevelInfo::StaticClass() ) ) DS9PathNodeListsClear();         // a level loaded: its lists start empty (DS9Native.cpp)
}
#endif
