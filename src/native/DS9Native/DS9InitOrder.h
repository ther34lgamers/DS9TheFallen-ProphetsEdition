/*=============================================================================
	DS9InitOrder.h: actors get SetInitialState before PreBeginPlay, as in the original.

	The original's UGameEngine::LoadMap (Engine.dll 0x103f2c30) sends the level's actors SetInitialState first
	(0x103f4d98), then PreBeginPlay, BeginPlay, their zones and PostBeginPlay; its SpawnActor (0x103fc3d0) does the same
	(SetInitialState, Spawned, PreBeginPlay, BeginPlay, zone, PostBeginPlay). 469e, as UT, sends SetInitialState LAST,
	after PostBeginPlay. SetInitialState is a GotoState (InitialState, or the auto state), and a GotoState sets the
	state's probe mask anew, so whatever the game's PreBeginPlay/BeginPlay/PostBeginPlay did to the state or the probe
	mask was undone on 469e: CTVE_PlaySpeech's PostBeginPlay `Disable('Tick')` came back on, the speech actors ticked
	with no line playing and their UnLockControl put the player into PlayerWalking at once. In M10_SiskoL1a that
	cancelled the beam-in timer of the player start (InitPlayerStart: bHidden, Frozen, SetTimer; Frozen's EndState
	clears the timer), so Sisko stayed hidden for the whole level (found by the cutscene audit through CM_Defiant).

	Here AActor::ProcessEvent (469e's override of UObject's) is wrapped (this library is preloaded; Engine.so's vtables bind the symbol through
	relocations): the first Spawned or PreBeginPlay an actor gets is preceded by SetInitialState, and 469e's own later
	SetInitialState for that actor is dropped. An actor that is sent SetInitialState first anyway (DS9Ghosts.h revives
	ghosts in the original's order) counts as initialized. Entries are per level and dropped on Destroyed.
	DS9_469E_INIT_ORDER=1 keeps 469e's order (comparisons).
=============================================================================*/

typedef void (DS9_CC *FProcessEventABI)( UObject* This DS9_EDX, UFunction* Function, void* Parms, void* Result );
struct FDS9InitEntry { ULevel* Level; BYTE Early; };      // Early: SetInitialState was sent by us, 469e's own is still to come
static TMap<TDS9Key<UObject>,FDS9InitEntry>* GDS9Init = NULL;
#if DS9_WIN
// Windows: an inline hook on Engine.dll's AActor::ProcessEvent (installed below), which also catches its vtable entries.
static FProcessEventABI GRealProcessEvent = NULL;
static void DS9_CC DS9ProcessEvent( UObject* This DS9_EDXP, UFunction* Function, void* Parms, void* Result )
{
	FProcessEventABI Real = GRealProcessEvent;
#else
extern "C" void DS9ProcessEvent( UObject* This, UFunction* Function, void* Parms, void* Result ) __asm__( "_ZN6AActor12ProcessEventEP9UFunctionPvS2_" );
DS9_MAC_REPLACE( "_ZN6AActor12ProcessEventEP9UFunctionPvS2_", DS9ProcessEvent )
extern "C" void DS9ProcessEvent( UObject* This, UFunction* Function, void* Parms, void* Result )
{
	static FProcessEventABI Real = (FProcessEventABI)DS9Next( "_ZN6AActor12ProcessEventEP9UFunctionPvS2_" );
#endif
	static INT Off = -1;
	static FName NSpawned, NPreBeginPlay, NSetInitialState, NDestroyed;
	if( Off<0 )
	{
		Off = getenv( "DS9_469E_INIT_ORDER" ) && atoi( getenv( "DS9_469E_INIT_ORDER" ) )==1;
		if( !Off && FName::GetInitialized() )
		{
			NSpawned = FName( TEXT("Spawned") ); NPreBeginPlay = FName( TEXT("PreBeginPlay") );
			NSetInitialState = FName( TEXT("SetInitialState") ); NDestroyed = FName( TEXT("Destroyed") );
		}
		else if( !Off ) Off = -1;                      // names not up yet: decide on a later call
	}
	// DS9Localize.h: a spawned actor's localized text before its first event (Spawned; revived ghosts are localized by DS9Ghosts.h)
	static FName NSpawnedL; if( NSpawnedL==NAME_None && FName::GetInitialized() ) NSpawnedL = FName( TEXT("Spawned") );
	if( Function && This && NSpawnedL!=NAME_None && Function->GetFName()==NSpawnedL && This->IsA( AActor::StaticClass() ) && !(GDS9Init && GDS9Init->Find( This )) ) DS9LocalizeSpawned( (AActor*)This );
	// The original's AActor::Tick (0x1040b7c0, at 0x1040c4f3): a player with a viewport gets OldLocation = Location right
	// before its PlayerTick (then the physics). 469e's Tick does not; its walking and falling set it themselves, the
	// player's own modes here (DS9Climb.h, DS9Ledge.h) do not. DS9_469E_OLDLOC=1: not set here.
	static FName NPlayerTick; static INT OldLocOff = -1;
	if( OldLocOff<0 && FName::GetInitialized() ) { OldLocOff = getenv( "DS9_469E_OLDLOC" ) && atoi( getenv( "DS9_469E_OLDLOC" ) )==1; NPlayerTick = FName( TEXT("PlayerTick") ); }
	if( OldLocOff==0 && Function && This && Function->GetFName()==NPlayerTick && This->IsA( APlayerPawn::StaticClass() ) && ((APlayerPawn*)This)->Player )
		((AActor*)This)->OldLocation = ((AActor*)This)->Location;
	if( Off!=0 || !Function || !This || !This->IsA( AActor::StaticClass() ) ) { Real( This DS9_EDXA, Function, Parms, Result ); return; }
	FName N = Function->GetFName();
	if( N!=NSpawned && N!=NPreBeginPlay && N!=NSetInitialState && N!=NDestroyed ) { Real( This DS9_EDXA, Function, Parms, Result ); return; }
	if( !GDS9Init ) GDS9Init = new TMap<TDS9Key<UObject>,FDS9InitEntry>;
	AActor* A = (AActor*)This;
	FDS9InitEntry* E = GDS9Init->Find( This ); if( E && E->Level!=A->XLevel ) { GDS9Init->Remove( This ); E = NULL; }
	if( N==NDestroyed ) { if( E ) GDS9Init->Remove( This ); Real( This DS9_EDXA, Function, Parms, Result ); return; }
	if( N==NSetInitialState )
	{
		if( E && E->Early ) { E->Early = 0; return; }   // 469e's late one: already done before PreBeginPlay
		FDS9InitEntry New = { A->XLevel, 0 }; GDS9Init->Set( This, New );
		Real( This DS9_EDXA, Function, Parms, Result ); return;
	}
	if( !E )                                              // Spawned or PreBeginPlay with no SetInitialState yet: send it first
	{
		FDS9InitEntry New = { A->XLevel, 1 }; GDS9Init->Set( This, New );
		UFunction* S = This->FindFunction( NSetInitialState );
		if( S ) Real( This DS9_EDXA, S, NULL, NULL );
		if( NativeLog()>2 ) fprintf( stderr, "DS9InitOrder: %ls: SetInitialState before %ls\n", This->GetName(), *N );
	}
	Real( This DS9_EDXA, Function, Parms, Result );
}
#if DS9_WIN
__attribute__((constructor)) static void DS9ProcessEventInit()
{
	GRealProcessEvent = (FProcessEventABI)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?ProcessEvent@AActor@@UAEXPAVUFunction@@PAX1@Z" ), (void*)DS9ProcessEvent );
	if( !GRealProcessEvent ) fprintf( stderr, "DS9InitOrder: AActor::ProcessEvent not hooked\n" );
}
#endif
