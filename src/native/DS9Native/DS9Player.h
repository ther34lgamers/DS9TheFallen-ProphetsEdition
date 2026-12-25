/*=============================================================================
	DS9Player.h: which character the player is.

	The original's ULevel::SpawnPlayActor (Engine.dll 0x103fe600) looks at the level's CTVE_PlayerStart actors before it
	reads the URL: a start that names a Player class (CTVE_PlayerStart.Player, set in each mission: Kira, Sisko, Worf)
	decides the character; a start that is not enabled counts only when its Tag is the URL's portal. The URL's Class=
	(the ini's, PLYR.DS9_Sisko) is the fallback, then PLYR.DS9_Sisko itself. 469e reads only the URL, so every map
	started as Sisko, and Kira's and Worf's scripting then ran with the wrong player (M01_KiraL1A: the opening went
	another way and never handed over to gameplay).

	Here a hook on 469e's ULevel::SpawnPlayActor (its vtable slot) makes the same choice and passes 469e a copy of the
	URL with Class= set to it. The rule, from the original:
	  for each CTVE_PlayerStart with a Player class (or any, when the URL has a Class=):
	    enabled, or (the URL has a portal and it is the start's Tag): take its Player class (or the URL's);
	      stop if the URL has no portal or the portal is the start's Tag.
=============================================================================*/

typedef APlayerPawn* (DS9_CC *FSpawnPlayActorABI)( ULevel* This DS9_EDX, UPlayer* Viewport, BYTE RemoteRole, const FURL* URL, FString* Error );
static FSpawnPlayActorABI GRealSpawnPlayActor = NULL;

static APlayerPawn* DS9_CC DS9SpawnPlayActor( ULevel* This DS9_EDXP, UPlayer* Viewport, BYTE RemoteRole, const FURL* URL, FString* Error )
{
	static UClass* StartClass = NULL; static UObjectProperty* PlayerP = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) { StartClass = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerStart") ); PlayerP = StartClass ? FindField<UObjectProperty>( StartClass, TEXT("Player") ) : NULL; }
	if( !StartClass || !PlayerP ) return GRealSpawnPlayActor( This DS9_EDXA, Viewport, RemoteRole, URL, Error );
	const TCHAR* ClassOpt = URL->GetOption( TEXT("CLASS="), NULL );
	UBOOL HasPortal = URL->Portal.Len()>0;
	UClass* Chosen = NULL; FString ChosenName;
	for( INT i=0; i<This->Actors.Num(); i++ )
	{
		APlayerStart* S = Cast<APlayerStart>( This->Actors(i) );
		if( !S || !S->IsA( StartClass ) ) continue;
		UClass* P = *(UClass**)((BYTE*)S + PlayerP->Offset);
		if( !P && !ClassOpt ) continue;
		UBOOL TagMatch = HasPortal && appStricmp( *URL->Portal, *S->Tag )==0;
		if( !S->bEnabled && !TagMatch ) continue;
		if( P ) { Chosen = P; ChosenName = P->GetPathName(); }
		else { Chosen = NULL; ChosenName = ClassOpt; }
		if( !HasPortal || TagMatch ) break;
	}
	if( const char* Force = getenv( "DS9_PLAYER_CLASS" ) ) ChosenName = ANSI_TO_TCHAR(Force);      // testing aid: another character on any map (PLYR.DS9_Worf)
	if( !ChosenName.Len() ) return GRealSpawnPlayActor( This DS9_EDXA, Viewport, RemoteRole, URL, Error );
	FURL Copy( *URL ); Copy.AddOption( *FString::Printf( TEXT("Class=%s"), *ChosenName ) );
	if( NativeLog() ) debugf( TEXT("DS9Player: the level's player start chooses %s"), *ChosenName );
	return GRealSpawnPlayActor( This DS9_EDXA, Viewport, RemoteRole, &Copy, Error );
}
__attribute__((constructor)) static void DS9SpawnPlayActorInit()
{
	typedef APlayerPawn* (ULevel::*FPtr)( UPlayer*, ENetRole, const FURL&, FString& );
	FPtr Ptr = &ULevel::SpawnPlayActor; size_t Slot = VSLOT(Ptr);
	GRealSpawnPlayActor = (FSpawnPlayActorABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9SpawnPlayActor );
}

// DS9_STATE_LOG=1 (debugging): every state change of the local player, with the script frames that led to it (469e's
// FFrameTracker list, which its BACKTRACE command uses). A hook on UObject::GotoState in APlayerPawn's vtable.
#if DS9_WIN
#define DS9FrameTrackers (*(FFrameTracker**)DS9Sym( NULL, "Core.dll", "?GFrameTracker@FFrameTracker@@0PAU1@A" ))
#elif DS9_MAC
#define DS9FrameTrackers DS9_MAC_SYMBOL( FFrameTracker*, "_ZN13FFrameTracker13GFrameTrackerE" )        // (not exported)
#else
extern FFrameTracker* DS9FrameTrackers __asm__( "_ZN13FFrameTracker13GFrameTrackerE" );   // FFrameTracker::GFrameTracker (private)
#endif
typedef EGotoState (DS9_CC *FGotoStateABI)( UObject* This DS9_EDX, FName State );
static FGotoStateABI GRealGotoState = NULL;
static EGotoState DS9_CC DS9GotoState( UObject* This DS9_EDXP, FName State )
{
	APlayerPawn* P = (APlayerPawn*)This;
	if( P->Player )
	{
		FName Old = P->GetStateFrame() && P->GetStateFrame()->StateNode ? P->GetStateFrame()->StateNode->GetFName() : NAME_None;
		fprintf( stderr, "DS9State: %.3f %ls: %ls -> %ls\n", P->Level ? P->Level->TimeSeconds : -1.f, P->GetName(), *Old, *State );
		INT n = 0;
		for( FFrameTracker* T = DS9FrameTrackers; T && n<12; T = T->Next, n++ )
			if( T->Stack && T->Stack->Node ) fprintf( stderr, "DS9State:    in %ls (%ls)\n", T->Stack->Node->GetPathName(), T->Stack->Object ? T->Stack->Object->GetName() : TEXT("-") );
	}
	return GRealGotoState( This DS9_EDXA, State );
}
__attribute__((constructor)) static void DS9GotoStateInit()
{
	if( !getenv( "DS9_STATE_LOG" ) ) return;
	typedef EGotoState (UObject::*FPtr)( FName ); FPtr Ptr = &UObject::GotoState; size_t Slot = VSLOT(Ptr);
	DS9_DECLARE_VTABLE( _ZTV11APlayerPawn )
	GRealGotoState = (FGotoStateABI)DS9SwapSlot( DS9_VTABLE( APlayerPawn, _ZTV11APlayerPawn ), Slot, (void*)DS9GotoState );
}
