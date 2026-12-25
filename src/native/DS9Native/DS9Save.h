/*=============================================================================
	DS9Save.h: the game's save files on 469e.

	The original names its saves (Engine.dll):
	* UGameEngine::SaveGame( const TCHAR* Name ) (0x103f8e40), reached by the console command
	  SAVEGAME [name] (UGameEngine::Exec, 0x103f09c5): with a name the file is
	  <SavePath>\<name>.dsa (QuickSave); without one it is <SavePath>\<title>-<seconds>.dsa, the
	  title being LevelInfo.Title (LevelInfo.LevelName when empty) with spaces as '_', the
	  seconds the player's CTVE_PlayerPawn.GamePlayedTime (truncated), counted up until the name
	  is free. Then the level is saved as 469e's numbered SaveGame does it.
	* Loading: ClientTravel( "?load=QuickSave.dsa" ) or "?load=<file name>" (DS9_Hud.HudLoadFile).
	* CTVE_Hud natives 844 DrawLoadGameList (0x10342e60), 845 LoadByFileID (0x103437b0),
	  846 DeleteByFileID (0x10343b00): the files ..\Save\*.dsa, numbered from 1 in the order the
	  file manager lists them; for each, the event DrawLoadGameFile( id, name, time ): the file
	  name without extension cut at its last '-', '_' shown as spaces; QuickSave gets no time,
	  others the digits after the '-' (seconds) as "H:MM.SS". LoadByFileID sends HudLoadFile( file
	  name ); DeleteByFileID deletes the file.

	469e saves only to numbered slots (<SavePath>/Save<n>.usa, "?load=<n>"). Here:
	* native 760 DS9SaveGame( name ) (new; CTVE_PlayerPawn's exec SaveGame calls it, so the
	  scripts' ConsoleCommand("SaveGame ...") reaches it before the engine's own command) builds
	  the original's file name, lets 469e save to slot 9999 and moves that file to the name;
	* UGameEngine::Browse (vtable slot) maps "?load=<name>" (not a number) to a copy in slot
	  9998 and "load=9998";
	* the save list sorts the file names (the original took the Windows directory order, which
	  is alphabetical on NTFS) and uses SavePath.
=============================================================================*/

static const INT DS9SaveSlot = 9999, DS9LoadSlot = 9998;
static TCHAR* DS9LastChar( TCHAR* S, TCHAR C ) { TCHAR* R = NULL; for( ; *S; S++ ) if( *S==C ) R = S; return R; }
static FString DS9SaveDir() { return GSys ? FString( *GSys->SavePath ) : FString( TEXT("../Save") ); }
static FString DS9SlotFile( INT Slot ) { return FString::Printf( TEXT("%s/Save%i.usa"), *DS9SaveDir(), Slot ); }

// The .dsa files of the save folder, in name order.
static TArray<FString> DS9SaveFiles()
{
	TArray<FString> Files = GFileManager->FindFiles( *(DS9SaveDir() + TEXT("/*.dsa")), 1, 0 );
	for( INT i=0; i<Files.Num(); i++ ) for( INT j=i+1; j<Files.Num(); j++ )
		if( appStricmp( *Files(j), *Files(i) )<0 ) { FString T = Files(i); Files(i) = Files(j); Files(j) = T; }
	return Files;
}

// A save is asked for from the HUD's menu while the frame is being drawn (the viewport is locked), and UGameEngine::SaveGame draws
// a progress frame of its own: the render device is locked a second time. XOpenGLDrv stops there ("Assertion failed: LockCount ==
// 0", History: Lock <- ... <- PaintProgress <- UGameEngine::SaveGame: no save could be made with it; the player, 2026-11-30). So
// the request is only noted here and the save is made from the next level tick, between frames (DS9SaveTick).
static UBOOL GDS9SavePending = 0; static FString GDS9SavePendingName;
static void DS9SaveGameNow( UGameEngine* G, const TCHAR* Name );
static void DS9SaveGame( AActor* Who, const TCHAR* Name )
{
	UGameEngine* G = Cast<UGameEngine>( Who->XLevel ? Who->XLevel->Engine : NULL );
	if( !G ) G = Cast<UGameEngine>( Who->GetLevel() ? Who->GetLevel()->Engine : NULL );
	if( !G || !G->GLevel ) { debugf( TEXT("DS9SaveGame: no game engine") ); return; }
	if( !G->Client || !G->Client->Viewports.Num() ) { DS9SaveGameNow( G, Name ); return; }       // nothing is drawn (a server): at once
	GDS9SavePending = 1; GDS9SavePendingName = Name;
}
static void DS9SaveTick( ULevel* Level )
{
	if( !GDS9SavePending ) return;
	UGameEngine* G = Cast<UGameEngine>( Level->Engine ); if( !G || G->GLevel!=Level ) return;      // the level being played (Entry ticks too)
	GDS9SavePending = 0; FString Name = GDS9SavePendingName; DS9SaveGameNow( G, *Name );
}
static void DS9SaveGameNow( UGameEngine* G, const TCHAR* Name )
{
	GFileManager->MakeDirectory( *DS9SaveDir(), 1 );
	FString File;
	if( *Name ) File = FString::Printf( TEXT("%s/%s.dsa"), *DS9SaveDir(), Name );
	else
	{
		ALevelInfo* Info = G->GLevel->GetLevelInfo();
		FString Title = Info ? FString( *Info->Title ) : FString();
		if( !Title.Len() && Info )
		{
			UStrProperty* P = FindField<UStrProperty>( ALevelInfo::StaticClass(), TEXT("LevelName") );
			if( P ) Title = *(FString*)((BYTE*)Info + P->Offset);
		}
		TCHAR T[256]; appStrncpy( T, *Title, 64 ); for( TCHAR* C = T; *C; C++ ) if( *C==' ' ) *C = '_';
		INT Seconds = 0;
		APlayerPawn* P = G->Client && G->Client->Viewports.Num() ? G->Client->Viewports(0)->Actor : NULL;
		UClass* Ctve = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") );
		UFloatProperty* Played = Ctve ? FindField<UFloatProperty>( Ctve, TEXT("GamePlayedTime") ) : NULL;
		if( P && Ctve && P->IsA( Ctve ) && Played ) Seconds = (INT)*(FLOAT*)((BYTE*)P + Played->Offset);
		for( ;; Seconds++ )
		{
			File = FString::Printf( TEXT("%s/%s-%i.dsa"), *DS9SaveDir(), T, Seconds );
			if( GFileManager->FileSize( *File )<1 ) break;
		}
	}
	debugf( TEXT("DS9SaveGame: %s"), *File );
	FString Slot = DS9SlotFile( DS9SaveSlot );
	GFileManager->Delete( *Slot, 0, 1 );
	// The menu's save (DS9_Hud.ExecuteSaveGame) pauses, saves and unpauses, so the level was saved paused and a loaded game
	// came back showing PAUSED (seen on the tablet). The pause is left out of the file: Pauser is empty while it is written.
	ALevelInfo* LI = G->GLevel ? G->GLevel->GetLevelInfo() : NULL;
	FString Pauser; if( LI ) { Pauser = LI->Pauser; LI->Pauser = TEXT(""); }
	G->SaveGame( DS9SaveSlot );
	if( LI ) LI->Pauser = Pauser;
	if( GFileManager->FileSize( *Slot )<1 ) { debugf( TEXT("DS9SaveGame: the engine wrote no %s"), *Slot ); return; }
	if( !GFileManager->Move( *File, *Slot, 1, 1, 0 ) ) debugf( TEXT("DS9SaveGame: cannot move %s to %s"), *Slot, *File );
}

// UGameEngine::Browse( FURL URL, const TMap<FString,FString>* TravelInfo, FString& Error ): FURL is passed by reference to
// the callee's copy in both builds (it has FString members), so the copy can be changed in place.
typedef UBOOL (DS9_CC *FBrowseABI)( UGameEngine* This DS9_EDX, DS9_BYVAL(FURL) URL, const TMap<FString,FString>* TravelInfo, FString* Error );
static FBrowseABI GRealBrowse = NULL;
static UBOOL DS9_CC DS9Browse( UGameEngine* This DS9_EDXP, DS9_BYVAL(FURL) URLV, const TMap<FString,FString>* TravelInfo, FString* Error )
{
	FURL* URL = DS9_BV_PTR(URLV);
	for( INT i=0; URL && i<URL->Op.Num(); i++ )
	{
		const TCHAR* O = *URL->Op(i);
		if( appStrnicmp( O, TEXT("load="), 5 )!=0 ) continue;
		const TCHAR* Name = O + 5; UBOOL Number = *Name!=0;
		for( const TCHAR* C = Name; *C; C++ ) if( !appIsDigit( *C ) ) Number = 0;
		if( Number ) break;
		FString Src = FString::Printf( TEXT("%s/%s"), *DS9SaveDir(), Name );
		if( GFileManager->FileSize( *Src )<1 ) Src += TEXT(".dsa");
		FString Dst = DS9SlotFile( DS9LoadSlot );
		if( !GFileManager->Copy( *Dst, *Src, 1, 1, 0, NULL ) )
		{
			debugf( TEXT("DS9 load: no save %s"), *Src );
			// the original tells the HUD (UGameEngine::Browse 0x103f0f90: HudEvent( 1010 )) and stays where it is
			APlayerPawn* P = This->Client && This->Client->Viewports.Num() ? This->Client->Viewports(0)->Actor : NULL;
			UFunction* F = P && P->myHUD ? P->myHUD->FindFunction( FName( TEXT("HudEvent") ) ) : NULL;
			if( F && F->ParmsSize<=64 )
			{
				BYTE Parms[64]; appMemzero( Parms, sizeof Parms ); for( TFieldIterator<UProperty> It(F); It && (It->PropertyFlags & CPF_Parm); ++It ) if( It->IsA( UIntProperty::StaticClass() ) ) { *(INT*)(Parms + It->Offset) = 1010; break; }
				P->myHUD->ProcessEvent( F, Parms ); return 1;
			}
			break;
		}
		debugf( TEXT("DS9 load: %s as slot %i"), *Src, DS9LoadSlot );
		URL->Op(i) = FString::Printf( TEXT("load=%i"), DS9LoadSlot );
		break;
	}
	return GRealBrowse( This DS9_EDXA, URLV, TravelInfo, Error );
}
DS9_DECLARE_VTABLE( _ZTV11UGameEngine )
__attribute__((constructor)) static void DS9SaveInit()
{
	typedef UBOOL (UGameEngine::*FPtr)( FURL, const TMap<FString,FString>*, FString& );
	FPtr Ptr = &UGameEngine::Browse; size_t Slot = VSLOT(Ptr);
	GRealBrowse = (FBrowseABI)DS9SwapSlot( DS9_VTABLE( UGameEngine, _ZTV11UGameEngine ), Slot, (void*)DS9Browse );
}

struct FHudLoadParms { INT Id; FString Name, Time; };
class FDS9SaveNatives : public AActor
{
public:
	// native(760) final function DS9SaveGame( string SaveName );   (CTVE_PlayerPawn; new, see the header)
	void execDS9SaveGame( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Name); P_FINISH;
		DS9SaveGame( this, *Name );
	}
	// native(844) final function DrawLoadGameList();
	void execDrawLoadGameList( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		TArray<FString> Files = DS9SaveFiles();
		UFunction* F = FindFunction( FName( TEXT("DrawLoadGameFile") ) ); if( !F ) return;
		for( INT i=0; i<Files.Num(); i++ )
		{
			TCHAR Base[256]; appStrncpy( Base, *Files(i), 128 );
			TCHAR* Dot = DS9LastChar( Base, '.' ); if( Dot ) *Dot = 0;
			TCHAR Title[256]; appStrcpy( Title, Base );
			TCHAR* Dash = DS9LastChar( Title, '-' ); INT DashAt = Dash && Dash!=Title ? Dash - Title : -1;
			if( DashAt>0 ) Title[DashAt] = 0;
			for( TCHAR* C = Title; *C; C++ ) if( *C=='_' ) *C = ' ';
			FHudLoadParms Parms; Parms.Id = i + 1; Parms.Name = Title;
			if( appStricmp( Title, TEXT("QuickSave") )!=0 )
			{
				TCHAR Digits[16] = TEXT("00");
				if( DashAt>0 ) { appStrncpy( Digits, Base + DashAt + 1, 8 ); }
				INT S = appAtoi( Digits ), M = (S % 3600) / 60, Sec = (S % 3600) % 60;
				Parms.Time = FString::Printf( TEXT("%i:%s%i.%s%i"), S / 3600, M<10 ? TEXT("0") : TEXT(""), M, Sec<10 ? TEXT("0") : TEXT(""), Sec );
			}
			ProcessEvent( F, &Parms );
		}
	}
	// native(845) final function LoadByFileID( int id );
	void execLoadByFileID( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Id); P_FINISH;
		TArray<FString> Files = DS9SaveFiles(); if( Id<1 || Id>Files.Num() ) return;
		UFunction* F = FindFunction( FName( TEXT("HudLoadFile") ) ); if( !F ) return;
		FString Name = Files(Id - 1); ProcessEvent( F, &Name );
	}
	// native(846) final function DeleteByFileID( int id );
	void execDeleteByFileID( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Id); P_FINISH;
		TArray<FString> Files = DS9SaveFiles(); if( Id<1 || Id>Files.Num() ) return;
		FString Path = FString::Printf( TEXT("%s/%s"), *DS9SaveDir(), *Files(Id - 1) );
		debugf( TEXT("Deleting %s"), *Path );
		GFileManager->Delete( *Path, 0, 0 );
	}
};
#define DS9_SAVE_IMPLEMENTED(n,func) static BYTE GDS9Save##n = GRegisterNative( n, (Native)&FDS9SaveNatives::func );
DS9_SAVE_IMPLEMENTED(760,execDS9SaveGame)
DS9_SAVE_IMPLEMENTED(844,execDrawLoadGameList)
DS9_SAVE_IMPLEMENTED(845,execLoadByFileID)
DS9_SAVE_IMPLEMENTED(846,execDeleteByFileID)
