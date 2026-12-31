/*=============================================================================
	DS9Document.h: the game's document natives (CTVE_Document 841-843: the PDA documents, the
	mission objectives and the save-game title) and the map-load step that names the level.

	Data: ini-style sections in `..\int\Document.int` (Document_<n>: the PDA documents) and
	`..\int\<map>.int` (Objective_<n>, SaveGameString, MissionUpdate, ...). Read here with a
	small reader of its own instead of GConfig: duplicate keys must stay in file order (a
	document is a run of Text=/Color=/IMAGE= lines), and map and file names differ in case on
	Linux (M04_WorfL1a.dsm, M04_WorfL1A.int).

	The original (Engine.dll):
	  * execFindDocument 0x1030225c: if the section exists in "..\int\Document.int" (GConfig
	    GetSection), call event FoundDocument(Section).
	  * execLoadDocument 0x1030259a: GetSection(Doc, "..\int\" + StripExtension(File) + ".int")
	    and hand each "Key=Value" line, in order, to DocumentLine.
	  * DocumentLine 0x103010dc: TEXT -> event LoadText(rest after '='); then, on what is left
	    of the line, TITLE -> SetTitle, else COLOR -> SetColor, else SIZE -> SetFontSize(atoi),
	    else Parse "IMAGE=" -> DefineImage(image, justify, style): justify Left 1, Right 2,
	    Center 3 (the default); style 2 if "STYLE=" is present, else 1.
	  * execLocalizeDocument 0x1030325b: both strings non-empty, then for every localized
	    property of the actor's class (CPF_Localized, superclasses included), each element
	    (key "Name" or "Name[i]"): Localize(Doc, key, "..\int\" + StripExtension(File)),
	    optional; a non-empty value is imported into the property.
	Localize, like GConfig's lookups, finds the last of duplicate keys (TMultiMap::Find walks
	its hash chain newest first); FindDocument/LoadDocument see the lines in file order.

	The level name: the original's LoadMap (0x103f2c30, after "Bringing %s up for play" and
	before the actors' BeginPlay; then it logs "LEVEL NAME: %s" and loads the dialogue tables)
	sets LevelInfo.LevelName (original offset 0x830) to the level's package name (its full name
	after "Level ", cut at the '.'), except that loading "Autoplay" keeps a name already set.
	GetMapTitle returns it; CTVE_Document opens "<LevelName>.int", the weather and the HUD
	compare it. 469e's LoadMap calls ULevel::SetActorCollision(1) before BeginPlay, so the
	name is set from a hook there (vtable patch, like the Tick hook) for a level not yet begun.
=============================================================================*/

#if !defined(_WIN32)
#include <dirent.h>
#endif

static FString* DS9LevelName( ALevelInfo* Info )
{
	static UStrProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) P = FindField<UStrProperty>( ALevelInfo::StaticClass(), TEXT("LevelName") );
	return P && Info ? (FString*)((BYTE*)Info + P->Offset) : NULL;
}
void FDS9Natives::execGetMapTitle( FFrame& Stack, RESULT_DECL )
{
	P_FINISH;
	AActor* This = (AActor*)this; FString* Name = DS9LevelName( This->Level );
	*(FString*)Result = Name ? *Name : FString();
}

struct FDS9IntFile
{
	struct FSection { FString Name; TArray<FString> Keys, Values; };
	TArray<FSection> Sections;
	FSection* Find( const TCHAR* Name ) { for( INT i=0; i<Sections.Num(); i++ ) if( !appStricmp( *Sections(i).Name, Name ) ) return &Sections(i); return NULL; }
};
static TMap<FString,FDS9IntFile*> GDS9IntFiles;

// "../int/<Name>", matched without regard to case when the exact name is not there.
static FString DS9IntPath( const FString& Name )
{
	FString Exact = FString( TEXT("../int/") ) + Name;
	if( GFileManager->FileSize( *Exact )>=0 ) return Exact;
#if DS9_WIN
	return Exact;                                         // file names do not differ by case on Windows
#else
	DIR* D = opendir( "../int" ); FString Found;
	if( D ) { while( dirent* E = readdir( D ) ) if( !strcasecmp( E->d_name, TCHAR_TO_ANSI( *Name ) ) ) { Found = FString( TEXT("../int/") ) + FString( ANSI_TO_TCHAR( E->d_name ) ); break; } closedir( D ); }
	return Found.Len() ? Found : Exact;
#endif
}
static FDS9IntFile* DS9IntFile( const FString& Name )
{
	FString Key = Name.Caps();
	if( FDS9IntFile** F = GDS9IntFiles.Find( Key ) ) return *F;
	FDS9IntFile* F = new FDS9IntFile; GDS9IntFiles.Set( *Key, F );
	FString Text, Path = DS9IntPath( Name );
	if( !appLoadFileToString( Text, *Path ) ) { debugf( TEXT("DS9Document: cannot read %s"), *Path ); return F; }
	FDS9IntFile::FSection* Sec = NULL; const TCHAR* P = *Text;
	while( *P )
	{
		const TCHAR* E = P; while( *E && *E!='\n' && *E!='\r' ) E++;
		FString Line = Text.Mid( P - *Text, E - P ); P = E; while( *P=='\n' || *P=='\r' ) P++;
		while( Line.Len() && (Line[Line.Len()-1]==' ' || Line[Line.Len()-1]=='\t') ) Line = Line.Left( Line.Len()-1 );
		if( Line.Len()>=2 && Line[0]=='[' && Line[Line.Len()-1]==']' )
		{
			FString Name = Line.Mid( 1, Line.Len()-2 ); Sec = F->Find( *Name );
			if( !Sec ) { Sec = new(F->Sections) FDS9IntFile::FSection; Sec->Name = Name; }
			continue;
		}
		INT Eq = Line.InStr( TEXT("=") ); if( !Sec || Eq<0 || Line[0]==';' ) continue;
		FString V = Line.Mid( Eq+1 ); if( V.Len()>=2 && V[0]=='"' && V[V.Len()-1]=='"' ) V = V.Mid( 1, V.Len()-2 );
		Sec->Keys.AddItem( Line.Left( Eq ) ); Sec->Values.AddItem( V );
	}
	return F;
}
// AActor::StripExtension: the name without its last ".ext".
static FString DS9StripExtension( const FString& S )
{
	INT Dot = -1; for( INT i=0; i<S.Len(); i++ ) { if( S[i]=='.' ) Dot = i; else if( S[i]=='/' || S[i]=='\\' ) Dot = -1; }
	return Dot>=0 ? S.Left( Dot ) : S;
}

struct FDS9DocumentNatives : public UObject
{
	void Event( const TCHAR* Name, void** Vals, INT N ) { FDialogEngine::CallRaw( this, Name, Vals, N ); }
	void DocumentLine( const TCHAR* Line )
	{
		const TCHAR* P = Line;
		if( ParseCommand( &P, TEXT("TEXT") ) ) { FString S = P+1; void* V[] = { &S }; Event( TEXT("LoadText"), V, 1 ); }
		if( ParseCommand( &P, TEXT("TITLE") ) ) { FString S = P+1; void* V[] = { &S }; Event( TEXT("SetTitle"), V, 1 ); }
		else if( ParseCommand( &P, TEXT("COLOR") ) ) { FString S = P+1; void* V[] = { &S }; Event( TEXT("SetColor"), V, 1 ); }
		else if( ParseCommand( &P, TEXT("SIZE") ) ) { INT Size = appAtoi( P+1 ); void* V[] = { &Size }; Event( TEXT("SetFontSize"), V, 1 ); }
		else
		{
			FString Image, Style, Just;
			if( Parse( P, TEXT("IMAGE="), Image ) )
			{
				BYTE StyleB = Parse( P, TEXT("STYLE="), Style ) ? 2 : 1, JustB = 3;
				if( Parse( P, TEXT("JUSTIFY="), Just ) )
				{
					if( !appStricmp( *Just, TEXT("Right") ) ) JustB = 2;
					else if( !appStricmp( *Just, TEXT("Left") ) ) JustB = 1;
					else if( !appStricmp( *Just, TEXT("Center") ) ) JustB = 3;
				}
				void* V[] = { &Image, &JustB, &StyleB }; Event( TEXT("DefineImage"), V, 3 );
			}
		}
	}
	// native(841) final function LoadDocument( String DocumentName, String theFileName );
	void execLoadDocument( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Doc); P_GET_STR(File); P_FINISH;
		FDS9IntFile::FSection* Sec = DS9IntFile( DS9StripExtension( File ) + TEXT(".int") )->Find( *Doc );
		if( !Sec ) return;
		TArray<FString> Lines; for( INT i=0; i<Sec->Keys.Num(); i++ ) Lines.AddItem( Sec->Keys(i) + TEXT("=") + Sec->Values(i) );   // a copy: events run script
		for( INT i=0; i<Lines.Num(); i++ ) DocumentLine( *Lines(i) );
	}
	// native(842) final function LocalizeDocument( String DocumentName, String theFileName );
	void execLocalizeDocument( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Doc); P_GET_STR(File); P_FINISH;
		if( !Doc.Len() || !File.Len() ) return;
		FDS9IntFile::FSection* Sec = DS9IntFile( DS9StripExtension( File ) + TEXT(".") + UObject::GetLanguage() )->Find( *Doc );
		if( !Sec ) return;
		INT Set = 0;
		for( TFieldIterator<UProperty> It( GetClass() ); It; ++It )
		{
			if( !(It->PropertyFlags & CPF_Localized) ) continue;
			for( INT i=0; i<It->ArrayDim; i++ )
			{
				FString Key = It->ArrayDim!=1 ? FString::Printf( TEXT("%s[%i]"), It->GetName(), i ) : FString( It->GetName() );
				const TCHAR* Value = NULL;
				for( INT k=Sec->Keys.Num()-1; k>=0 && !Value; k-- ) if( !appStricmp( *Sec->Keys(k), *Key ) ) Value = *Sec->Values(k);
				if( Value && *Value ) { It->ImportText( Value, (BYTE*)this + It->Offset + i*It->ElementSize, 0 ); Set++; }
			}
		}
		if( NativeLog()>1 ) fprintf( stderr, "DS9Document: [%s] of %s: %d values\n", TCHAR_TO_ANSI( *Doc ), TCHAR_TO_ANSI( *File ), Set );
	}
	// native(843) final function FindDocument( String theSectionName );
	void execFindDocument( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Section); P_FINISH;
		if( DS9IntFile( TEXT("Document.int") )->Find( *Section ) ) { void* V[] = { &Section }; Event( TEXT("FoundDocument"), V, 1 ); }
	}
};
#define DS9_DOC_IMPLEMENTED(n,func) static BYTE GDS9Doc##n = GRegisterNative( n, (Native)&FDS9DocumentNatives::func );
DS9_DOC_IMPLEMENTED(841,execLoadDocument)
DS9_DOC_IMPLEMENTED(842,execLocalizeDocument)
DS9_DOC_IMPLEMENTED(843,execFindDocument)

// The map-load step (see the top): LevelInfo.LevelName, then the dialogue tables, before BeginPlay.
typedef void (DS9_CC *FSetActorCollisionABI)( ULevel* This DS9_EDX, UBOOL bCollision );
static FSetActorCollisionABI GSetActorCollision = NULL;
static void DS9MeshLightInstall();                        // DS9MeshLight.h
static void DS9_CC DS9SetActorCollision( ULevel* This DS9_EDXP, UBOOL bCollision )
{
	GSetActorCollision( This DS9_EDXA, bCollision );
	ALevelInfo* Info = bCollision && This->Actors.Num() ? This->GetLevelInfo() : NULL;
	if( !Info || Info->bBegunPlay || GIsEditor ) return;
	DS9MeshLightInstall();                                // here: before the renderer's first frame
	if( FString* Name = DS9LevelName( Info ) )
	{
		FString Pkg = This->GetOuter() ? This->GetOuter()->GetName() : TEXT("");
		if( appStrnicmp( *Pkg, TEXT("Autoplay"), 8 ) || !Name->Len() ) *Name = Pkg;
		debugf( TEXT("DS9: LEVEL NAME: %s"), **Name );
	}
	DialogFor( Info );
}
__attribute__((constructor)) static void DS9SetActorCollisionInit()
{
	typedef void (ULevel::*FPtr)( UBOOL );
	FPtr Ptr = &ULevel::SetActorCollision; size_t Slot = VSLOT(Ptr);
	GSetActorCollision = (FSetActorCollisionABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9SetActorCollision );
}
