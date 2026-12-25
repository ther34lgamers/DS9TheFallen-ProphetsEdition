/*=============================================================================
	DS9Ghosts.h: the game's ghost system: MakeGhost (838) and the GhostActors iterator (352).

	The original (Engine.dll ULevel::MakeGhostActor 0x10304381, ULevel::ReviveGhostActor
	0x10304624, AActor::execMakeGhost 0x103041a1): a ghost is an actor taken out of the level
	without being deleted. MakeGhostActor runs the game's DestroyActor with a "ghost" flag and,
	if that succeeds, sets bIsGhost and appends the actor to a list the level keeps (ULevel
	+0x100; saved with the map in the level tail, empty in every shipped map). ReviveGhostActor
	spawns the same object back through the game's SpawnActor (template = the actor itself),
	clears bIsGhost and removes it from the list. CTVE_GhostTrigger uses MakeGhost(true); the
	scripts iterate GhostActors, which revives each actor it yields unless asked not to
	(Actor.uc: `GhostActors( BaseClass, out Actor, optional MatchTag, optional
	bDontUnghostAutomatically )`).

	469e has neither variant, so a ghost is made here from 469e's pieces: the actor's slot in
	the level's actor list is cleared (as 469e's DestroyActor does: such holes are normal), it
	leaves the collision hash, and it waits on a per-level list; reviving puts it back in the
	list and the hash. Not reproduced: whatever else the game's DestroyActor variant does for
	ghosts (touching lists), and lights' LastRenderTime stamp.

	Ghosts saved with a map. The shipped maps mark actors with bIsGhost (M01_KiraL1A: the Kahl-taan
	fanatics, the strike fighter and the impulse ship of the cinematic's ambush, ...) and keep them
	in the level's actor list; the original's map loader (Engine.dll 0x103f4bc4, after the dialogue
	files are read and before the actors begin play) clears the flag of each and ghosts it with
	MakeGhostActor. Here: DS9GhostsAtLoad, from a hook on 469e's ULevel::SpawnActor when it
	spawns the level's GameInfo, before 469e initializes the actors' scripts and sends them
	PreBeginPlay/BeginPlay. Without it, those actors were live from the start (the fanatics
	fought through Kira's opening cinematic, which then never handed over to gameplay).
	A ghost revived by the original goes back through its SpawnActor (0x103fc3d0) with itself as
	the template: an actor that has not begun play (Actor.bHasBegunPlay, the bit next to bIsGhost)
	gets SetInitialState, Spawned, PreBeginPlay, BeginPlay, its zone, PostBeginPlay, and
	bHasBegunPlay is set. Here the same for the actors ghosted at load (469e never sets
	bHasBegunPlay, so the list of those actors stands in for it).

	Saved games. The original's ULevel::Serialize (0x10405640) ends with the ghost list (file versions
	above 68). 469e saves what it reaches from the level, so ghosts, being in no actor list, were left out
	of every save and gone after loading it (found 2026-11-30: 0 of 22 in a save of M07_KiraL1). Here a hook
	on ULevel::Serialize adds the list after 469e's own data: a mark, a version, and per ghost the actor and
	whether it has yet to begin play. When loading, the mark is looked for only if the level's export is
	longer than what 469e read (maps and older saves have none). The same hook shows the ghosts to the
	garbage collector and to the code that clears references to destroyed actors. One list per level
	(Entry ticks beside the level that is played).
=============================================================================*/

struct FDS9GhostList { ULevel* Level; TArray<AActor*> Ghosts, NotBegun; };     // NotBegun: ghosted at load, they begin play when revived
static TArray<FDS9GhostList*> GGhostLists;
static FDS9GhostList* DS9GhostList( ULevel* Level, UBOOL Create )
{
	for( INT i=0; i<GGhostLists.Num(); i++ ) if( GGhostLists(i)->Level==Level ) return GGhostLists(i);
	if( !Create ) return NULL;
	FDS9GhostList* L = new FDS9GhostList; L->Level = Level; GGhostLists.AddItem( L );
	return L;
}
static TArray<AActor*>& GhostsOf( ULevel* Level ) { return DS9GhostList( Level, 1 )->Ghosts; }
static UBoolProperty* GhostFlag()
{
	static UBoolProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) P = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bIsGhost") );
	return P;
}
static UBOOL IsGhost( AActor* A ) { UBoolProperty* P = GhostFlag(); return P && (*(DWORD*)((BYTE*)A + P->Offset) & P->BitMask); }
static void SetGhostFlag( AActor* A, UBOOL On ) { UBoolProperty* P = GhostFlag(); if( !P ) return; DWORD& D = *(DWORD*)((BYTE*)A + P->Offset); D = On ? (D | P->BitMask) : (D & ~P->BitMask); }
static UBOOL DS9BeginPlayRevived( AActor* A );

static UBOOL DS9MakeGhost( AActor* A )
{
	ULevel* L = A->XLevel; if( !L || IsGhost( A ) || A->bDeleteMe || A->IsA( ALevelInfo::StaticClass() ) ) return 0;
	INT i = L->Actors.FindItemIndex( A ); if( i==INDEX_NONE ) return 0;
	if( A->bCollideActors && L->Hash ) L->Hash->RemoveActor( A );
	L->Actors.ModifyItem( i ); L->Actors(i) = NULL;
	SetGhostFlag( A, 1 ); GhostsOf( L ).AddItem( A );
	return 1;
}
static UBOOL DS9ReviveGhost( AActor* A )
{
	ULevel* L = A->XLevel; if( !L || !IsGhost( A ) ) return 0;
	L->Actors.AddItem( A );
	if( A->bCollideActors && L->Hash ) L->Hash->AddActor( A );
	SetGhostFlag( A, 0 ); GhostsOf( L ).RemoveItem( A );
	TArray<AActor*>& NotBegun = DS9GhostList( L, 1 )->NotBegun;
	if( NotBegun.FindItemIndex( A )!=INDEX_NONE ) { NotBegun.RemoveItem( A ); DS9BeginPlayRevived( A ); }
	return 1;
}
static void DS9LocalizeSpawned( AActor* A );                // DS9Localize.h
static UBOOL DS9BeginPlayRevived( AActor* A )
{
	static UBoolProperty* Begun = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) Begun = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bHasBegunPlay") );
	if( NativeLog() ) debugf( TEXT("DS9Ghosts: %s begins play"), A->GetName() );
	DS9LocalizeSpawned( A );                                   // as the original's SpawnActor, before the actor's first event
	A->InitExecution();
	A->Spawned();
	A->eventSetInitialState(); if( A->bDeleteMe ) return 0;
	A->eventSpawned(); if( A->bDeleteMe ) return 0;
	A->eventPreBeginPlay(); if( A->bDeleteMe ) return 0;
	A->eventBeginPlay(); if( A->bDeleteMe ) return 0;
	if( A->XLevel ) A->XLevel->SetActorZone( A, 0, 1 );
	A->eventPostBeginPlay();
	if( Begun ) *(DWORD*)((BYTE*)A + Begun->Offset) |= Begun->BitMask;
	return !A->bDeleteMe;
}
// The map loader's pass: every actor saved as a ghost becomes one (flag cleared, then MakeGhost), before any actor begins play.
static void DS9GhostsAtLoad( ULevel* L )
{
	if( getenv( "DS9_HULL_DUMP" ) && L->Model )
	{
		UModel* M = L->Model; INT Shown = 0;
		debugf( TEXT("DS9Hull: %d nodes, %d hull entries, %d bounds, %d surfs, %d leaves"), M->Nodes.Num(), M->LeafHulls.Num(), M->Bounds.Num(), M->Surfs.Num(), M->Leaves.Num() );
		for( INT i=0; i<M->Nodes.Num() && Shown<12; i++ )
		{
			FBspNode& N = M->Nodes(i); if( N.iCollisionBound==INDEX_NONE ) continue; Shown++;
			FString S; for( INT k=N.iCollisionBound; k<M->LeafHulls.Num() && k<N.iCollisionBound+14; k++ ) { S += FString::Printf( TEXT(" %08x"), M->LeafHulls(k) ); if( M->LeafHulls(k)==INDEX_NONE ) break; }
			{ INT k=N.iCollisionBound; while( k<M->LeafHulls.Num() && M->LeafHulls(k)!=INDEX_NONE ) k++; k++;
			  if( k+6<=M->LeafHulls.Num() ) { FLOAT* F=(FLOAT*)&M->LeafHulls(k); debugf( TEXT("DS9Hull:   box floats %.1f %.1f %.1f | %.1f %.1f %.1f"), F[0],F[1],F[2],F[3],F[4],F[5] ); } }
			debugf( TEXT("DS9Hull: node %d plane (%.2f %.2f %.2f %.1f) iCollisionBound %d iRenderBound %d iLeaf %d %d flags %02x:%s"), i, N.Plane.X, N.Plane.Y, N.Plane.Z, N.Plane.W, N.iCollisionBound, N.iRenderBound, N.iLeaf[0], N.iLeaf[1], N.NodeFlags, *S );
		}
		INT Min=0x7fffffff, Max=-1; for( INT i=0; i<M->Nodes.Num(); i++ ) if( M->Nodes(i).iCollisionBound!=INDEX_NONE ) { Min=Min<M->Nodes(i).iCollisionBound?Min:M->Nodes(i).iCollisionBound; Max=Max>M->Nodes(i).iCollisionBound?Max:M->Nodes(i).iCollisionBound; }
		debugf( TEXT("DS9Hull: iCollisionBound range %d..%d"), Min, Max );
	}
	TArray<AActor*>& NotBegun = DS9GhostList( L, 1 )->NotBegun; NotBegun.Empty(); INT n = 0;
	for( INT i=0; i<L->Actors.Num(); i++ )
	{
		AActor* A = L->Actors(i);
		if( !A || !IsGhost( A ) ) continue;
		SetGhostFlag( A, 0 );
		if( DS9MakeGhost( A ) ) { NotBegun.AddItem( A ); n++; }
	}
	if( NativeLog() ) debugf( TEXT("DS9Ghosts: %d actors of %s saved as ghosts, out of the level until revived"), n, L->GetPathName() );
}
// 469e's Engine.so takes FVector by reference (its FVector has a copy constructor) and FRotator by value (in two registers, or two
// stack slots); this mod build would pass FVector by value, so the vtable entry is called with an FVector pointer and an FRotator.
typedef AActor* (DS9_CC *FSpawnActorABI)( ULevel* DS9_EDX, UClass*, FName, AActor*, APawn*, DS9_BYVAL(FVector), FRotator, AActor*, UBOOL, UBOOL );
static FSpawnActorABI GRealSpawnActor = NULL;
static AActor* DS9_CC DS9SpawnActor( ULevel* This DS9_EDXP, UClass* Class, FName InName, AActor* Owner, APawn* Instigator, DS9_BYVAL(FVector) Loc, FRotator Rot, AActor* Template, UBOOL bNoCollisionFail, UBOOL bRemoteOwned )
{
	if( Class && Class->IsChildOf( AGameInfo::StaticClass() ) ) DS9PathNodeListsClear();     // a map begins: GetClosestPathNodeList's lists start empty
	if( !GIsEditor && !getenv( "DS9_NO_LOAD_GHOSTS" ) && Class && Class->IsChildOf( AGameInfo::StaticClass() ) && This->Actors.Num() && This->Actors(0) && !This->GetLevelInfo()->bBegunPlay )
		DS9GhostsAtLoad( This );
	AActor* A = GRealSpawnActor( This DS9_EDXA, Class, InName, Owner, Instigator, Loc, Rot, Template, bNoCollisionFail, bRemoteOwned );
	if( A && A->Mesh && !A->bDeleteMe && C3DDataOf( A->Mesh ) ) C3DActorInit( A );      // as the original's SpawnActor (0x103fc7b0)
	if( A ) SetGhostFlag( A, 0 );                             // a new actor is never a ghost (0x103fc65c), a ghost template's clone included
	return A;
}
// native(278) final function actor Spawn( class<actor> SpawnClass, optional actor SpawnOwner, optional name SpawnTag,
//     optional vector SpawnLocation, optional rotator SpawnRotation, optional actor SpawnTemplate );
// The game's Spawn has a sixth parameter, the template (AActor::execSpawn 0x1044e6xx): CTVE_GhostFactory clones its ghosts with
// it. 469e's native reads five, so a call that passed a template left that argument's bytecode unread and the script ran on
// misaligned (M01_SiskoL1A crashed in CTVE_GhostFactory.SpawnGhost once its ghost templates existed). As the original: the
// level's SpawnActor with the template, location and rotation defaulting to the spawner's, Instigator the spawner's; the Tag set
// only when one is given (469e always set it, so GameInfo.Login's Spawn left the player without its class-name Tag, which the
// cinematics address her by); bScriptSpawned set on the spawner (sic: the original writes the spawner's flag).
struct FDS9SpawnNative : public UObject
{
	void execSpawn( FFrame& Stack, RESULT_DECL )
	{
		AActor* This = (AActor*)this;
		P_GET_OBJECT(UClass,SpawnClass); P_GET_ACTOR_OPTX(SpawnOwner,NULL); P_GET_NAME_OPTX(SpawnTag,NAME_None);
		P_GET_VECTOR_OPTX(SpawnLocation,This->Location); P_GET_ROTATOR_OPTX(SpawnRotation,This->Rotation); P_GET_ACTOR_OPTX(Template,NULL); P_FINISH;
		AActor* A = NULL;
		if( SpawnClass && This->XLevel )
		{
			typedef AActor* (ULevel::*FMember)( UClass*, FName, AActor*, APawn*, FVector, FRotator, AActor*, UBOOL, UBOOL );
			FMember M = &ULevel::SpawnActor; FVector L = SpawnLocation; FRotator R = SpawnRotation;
			A = ((FSpawnActorABI)(*(void***)This->XLevel)[VSLOT(M)])( This->XLevel DS9_EDXA, SpawnClass, NAME_None, SpawnOwner, This->Instigator, DS9_BV_ARG(L), R, Template, 0, 0 );
		}
		if( A )
		{
			static UBoolProperty* Spawned = NULL; static UBOOL Tried = 0;
			if( !Tried++ ) Spawned = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bScriptSpawned") );
			if( Spawned ) *(DWORD*)((BYTE*)This + Spawned->Offset) |= Spawned->BitMask;
			if( SpawnTag!=NAME_None ) A->Tag = SpawnTag;
		}
		*(AActor**)Result = A;
	}
};
// replaces 469e's entry (Engine.so, a dependency of this library, has registered its own by now; GRegisterNative would flag a duplicate)
__attribute__((constructor)) static void DS9SpawnNativeInit() { GNatives[278] = (Native)&FDS9SpawnNative::execSpawn; }
__attribute__((constructor)) static void DS9SpawnActorInit()
{
	typedef AActor* (ULevel::*FPtr)( UClass*, FName, AActor*, APawn*, FVector, FRotator, AActor*, UBOOL, UBOOL );
	FPtr Ptr = &ULevel::SpawnActor; size_t Slot = VSLOT(Ptr);
	GRealSpawnActor = (FSpawnActorABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9SpawnActor );
}

// ULevel::Serialize and ULevel::Destroy (see the header: saved games).
typedef void (DS9_CC *FLevelSerializeABI)( ULevel* This DS9_EDX, FArchive* Ar );
typedef void (DS9_CC *FLevelDestroyABI)( ULevel* This DS9_EDX );
static FLevelSerializeABI GRealLevelSerialize = NULL;
static FLevelDestroyABI GRealLevelDestroy = NULL;
static const INT DS9SaveMark = 0x53395344, DS9SaveVersion = 2;                   // "DS9S"; 2: DS9SaveState.h's data after the ghosts
static void DS9SaveExtra( ULevel* Level, FArchive& Ar );                       // DS9SaveState.h
static void DS9LevelState( ULevel* This, FArchive& Ar )
{
	FDS9GhostList* L = DS9GhostList( This, Ar.IsLoading() );
	if( !Ar.IsLoading() && !Ar.IsSaving() )                                      // references only
	{
		if( L ) for( INT i=0; i<L->Ghosts.Num(); i++ ) Ar << *(UObject**)&L->Ghosts(i);
		if( L ) for( INT i=0; i<L->NotBegun.Num(); i++ ) Ar << *(UObject**)&L->NotBegun(i);
		return;
	}
	if( Ar.IsSaving() )
	{
		if( GIsEditor || !This->GetLevelInfo() || !This->GetLevelInfo()->bBegunPlay ) return;
		L = DS9GhostList( This, 1 );
		for( INT i=L->Ghosts.Num()-1; i>=0; i-- ) if( !L->Ghosts(i) || L->Ghosts(i)->bDeleteMe ) L->Ghosts.Remove( i );
	}
	INT Mark = DS9SaveMark, Version = DS9SaveVersion, Num = L->Ghosts.Num();
	Ar << Mark << Version;
	if( Ar.IsLoading() && (Mark!=DS9SaveMark || Version<1 || Version>DS9SaveVersion) ) { debugf( TEXT("DS9Ghosts: unknown state at the end of %s (%08x, %d)"), This->GetPathName(), Mark, Version ); return; }
	Ar << Num;
	if( Ar.IsLoading() ) { L->Ghosts.Empty(); L->NotBegun.Empty(); }
	for( INT i=0; i<Num; i++ )
	{
		AActor* A = Ar.IsLoading() ? NULL : L->Ghosts(i); BYTE NotBegun = !Ar.IsLoading() && L->NotBegun.FindItemIndex( A )!=INDEX_NONE;
		Ar << *(UObject**)&A << NotBegun;
		if( !Ar.IsLoading() || !A ) continue;
		A->XLevel = This;                                                        // transient: 469e sets it for the actors in the list
		L->Ghosts.AddItem( A ); if( NotBegun ) L->NotBegun.AddItem( A );
	}
	if( Version>=2 ) DS9SaveExtra( This, Ar );
	if( NativeLog() && Ar.IsLoading() ) debugf( TEXT("DS9Ghosts: %d ghosts of %s loaded, %d have yet to begin play"), L->Ghosts.Num(), This->GetPathName(), L->NotBegun.Num() );
}
static void DS9_CC DS9LevelSerialize( ULevel* This DS9_EDXP, FArchive* Ar )
{
	GRealLevelSerialize( This DS9_EDXA, Ar );
	if( GIsEditor ) return;
	if( Ar->IsLoading() )
	{
		ULinkerLoad* Linker = This->GetLinker(); INT i = This->GetLinkerIndex();
		if( !Linker || i<0 || i>=Linker->ExportMap.Num() ) return;
		if( Ar->Tell() >= Linker->ExportMap(i).SerialOffset + Linker->ExportMap(i).SerialSize ) return;
	}
	DS9LevelState( This, *Ar );
}
static void DS9_CC DS9LevelDestroy( ULevel* This DS9_EDXP )
{
	if( !GIsEditor ) { FDS9GhostList* G = DS9GhostList( This, 0 ); C3DForgetLevel( This, G ? &G->Ghosts : NULL ); }
	for( INT i=GGhostLists.Num()-1; i>=0; i-- ) if( GGhostLists(i)->Level==This ) { delete GGhostLists(i); GGhostLists.Remove( i ); }
	GRealLevelDestroy( This DS9_EDXA );
}
__attribute__((constructor)) static void DS9LevelStateInit()
{
	typedef void (ULevel::*FSer)( FArchive& ); typedef void (ULevel::*FDes)();
	FSer Ser = &ULevel::Serialize; FDes Des = &ULevel::Destroy; size_t SerSlot = VSLOT(Ser), DesSlot = VSLOT(Des);
	GRealLevelSerialize = (FLevelSerializeABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), SerSlot, (void*)DS9LevelSerialize );
	GRealLevelDestroy = (FLevelDestroyABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), DesSlot, (void*)DS9LevelDestroy );
}

struct FDS9GhostNatives : public UObject
{
	// native(838) final function MakeGhost( bool bGhost );
	void execMakeGhost( FFrame& Stack, RESULT_DECL )
	{
		P_GET_UBOOL(bGhost); P_FINISH;
		AActor* A = (AActor*)this; if( bGhost ) DS9MakeGhost( A ); else DS9ReviveGhost( A );
	}
	// native(352) final iterator function GhostActors( class<actor> BaseClass, out actor Actor, optional name MatchTag, optional bool bDontUnghostAutomatically );
	void execGhostActors( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_NAME_OPTX(MatchTag,NAME_None); P_GET_UBOOL_OPTX(bDont,0); P_FINISH;
		AActor* This = (AActor*)this; TArray<AActor*> List; if( This->XLevel ) List = GhostsOf( This->XLevel );     // a copy: reviving edits the list
		if( NativeLog()>1 && MatchTag!=NAME_None )
		{
			INT Tagged = 0, Flagged = 0; for( INT k=0; k<List.Num(); k++ ) if( List(k) && List(k)->Tag==MatchTag ) { Tagged++; Flagged += IsGhost( List(k) )!=0; }
			debugf( TEXT("DS9Ghosts: %s looks for ghosts tagged %s: %d of %d in the list of %s, %d flagged"), This->GetName(), *MatchTag, Tagged, List.Num(), This->XLevel ? This->XLevel->GetPathName() : TEXT("-"), Flagged );
		}
		INT i = 0;
		PRE_ITERATOR;
			*OutActor = NULL;
			while( i<List.Num() && *OutActor==NULL )
			{
				AActor* A = List(i++);
				if( A && !A->bDeleteMe && IsGhost( A ) && (!BaseClass || A->IsA( BaseClass )) && (MatchTag==NAME_None || A->Tag==MatchTag) )
				{
					if( !bDont ) DS9ReviveGhost( A );
					*OutActor = A;
				}
			}
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
};
#define DS9_GHOST_IMPLEMENTED(n,func) static BYTE GDS9Ghost##n = GRegisterNative( n, (Native)&FDS9GhostNatives::func );
DS9_GHOST_IMPLEMENTED(838,execMakeGhost)
DS9_GHOST_IMPLEMENTED(352,execGhostActors)

/*-----------------------------------------------------------------------------
	Objects inside a destroyed actor. The maps keep each actor's C3DMESHSTATE (Actor.C3DOurMeshState)
	as an object inside the actor, and scripts make more with `new(self)` (Actor.NewMultiMesh's
	CTVE_MultiMesh). 469e hashes objects by name and outer index, and its cleanup of destroyed
	actors clears every reference to them, an inner object's Outer included, without rehashing it.
	Such an object then cannot be unhashed when it is deleted (UnhashObject asserts Removed!=0: seen
	at exit after a Bajoran fanatic blew itself up in M03_KiraL2, and for a spark's multimesh in
	M07_WorfL3). So when an actor is destroyed, the objects inside it move to the transient package,
	rehashed, and are collected as any unreferenced object. (The original keeps the mesh state in
	C++, UC3DMESHSTATE, with its own Destroy; how it ends with the actor is not read.)
-----------------------------------------------------------------------------*/
// UObject::Outer's slot (pointer-sized words from the object's start): found once, as the word that holds GetOuter() in
// every one of many objects (a search per object failed for multimeshes, whose first property also points at their actor:
// two matches, and the object was left where it was).
static UObject** DS9OuterField( UObject* Obj )
{
	static INT Slot = -1;
	if( Slot<0 )
	{
		INT Hits[12] = { 0 }, Seen = 0;
		for( FObjectIterator It; It && Seen<200; ++It )
		{
			UObject* O = It->GetOuter(); if( !O ) continue;
			UObject** W = (UObject**)*It; Seen++;
			for( INT i=1; i<12; i++ ) if( W[i]==O ) Hits[i]++;
		}
		for( INT i=1; i<12; i++ ) if( Seen>=20 && Hits[i]==Seen ) { Slot = i; break; }
		if( Slot<0 ) { debugf( TEXT("DS9Ghosts: UObject::Outer not found (%d objects)"), Seen ); return NULL; }
		if( NativeLog() ) debugf( TEXT("DS9Ghosts: UObject::Outer is word %d"), Slot );
	}
	UObject** W = (UObject**)Obj;
	return Obj->GetOuter() && W[Slot]==Obj->GetOuter() ? &W[Slot] : NULL;
}
// Move an object out of the actor it is inside, to the transient package (rehashed).
static UBOOL DS9MoveToTransient( UObject* Inner, AActor* Actor )
{
	UObject** Outer = DS9OuterField( Inner ); if( !Outer ) return 0;
	Inner->UnhashObject( Actor->GetIndex() );
	*Outer = UObject::GetTransientPackage();
	Inner->HashObject();
	return 1;
}
static void DS9MixerForget( AActor* A );                 // DS9Mixer.h: a destroyed maker (NULL: makers about to be collected)
typedef UBOOL (DS9_CC *FDestroyActorABI)( ULevel* This DS9_EDX, AActor* Actor, UBOOL bNetForce );
static FDestroyActorABI GDestroyActor = NULL;
static UBOOL DS9_CC DS9DestroyActor( ULevel* This DS9_EDXP, AActor* Actor, UBOOL bNetForce )
{
	UBOOL Ok = GDestroyActor( This DS9_EDXA, Actor, bNetForce );
	if( Ok && Actor ) DS9MixerForget( Actor );           // DS9Mixer.h
	if( Ok && Actor && !GIsEditor )
	{
		TArray<UObject*> Inner;
		for( FObjectIterator It; It; ++It ) if( It->GetOuter()==Actor ) Inner.AddItem( *It );
		for( INT i=0; i<Inner.Num(); i++ ) DS9MoveToTransient( Inner(i), Actor );
	}
	return Ok;
}
// Objects made inside an actor AFTER it was destroyed (its script runs on in the frame it calls Destroy: EXP_Cinder keeps
// spawning `new(self)` multimesh particles) missed the move above. The garbage collector then freed the actor while such an
// object, still referenced, lived on with its Outer pointing at freed memory: at the next collection 469e's
// FArchiveTagUsed::PropagateDeleteTag followed that pointer (SIGSEGV after the title intro on the tablet, 2026-11-28) or
// UnhashObject asserted Removed!=0 (open item 6; reproduced on the desktop when the intro was skipped). So before every
// collection the objects inside destroyed actors move to the transient package too. UObject::CollectGarbage is wrapped by
// symbol (this library is preloaded; Engine.so calls it through its PLT: LoadMap's level change, the engine's periodic
// collection).
typedef void (*FCollectGarbageABI)( DWORD );
#if DS9_WIN
// Windows: an inline hook on Core.dll's UObject::CollectGarbage (installed below).
static FCollectGarbageABI GRealCollectGarbage = NULL;
static void DS9CollectGarbage( DWORD KeepFlags )
{
	FCollectGarbageABI Real = GRealCollectGarbage;
#else
extern "C" void DS9CollectGarbage( DWORD KeepFlags ) __asm__( "_ZN7UObject14CollectGarbageEj" );
DS9_MAC_REPLACE( "_ZN7UObject14CollectGarbageEj", DS9CollectGarbage )
extern "C" void DS9CollectGarbage( DWORD KeepFlags )
{
	static FCollectGarbageABI Real = (FCollectGarbageABI)DS9Next( "_ZN7UObject14CollectGarbageEj" );
#endif
	if( !GIsEditor )
	{
		// UGameEngine::LoadMap marks every actor of the old and the new level's package RF_EliminateObject, takes the mark off
		// the ones in the new level's actor list and collects: ghosts loaded with a saved game would be eliminated. Their mark
		// goes too when their level is the one that stays (its LevelInfo, always in the list, is not marked).
		for( INT i=0; i<GGhostLists.Num(); i++ )
		{
			ULevel* L = GGhostLists(i)->Level; AActor* Info = L->Actors.Num() ? L->Actors(0) : NULL;
			if( !Info || (Info->GetFlags() & RF_EliminateObject) ) continue;
			TArray<AActor*>& G = GGhostLists(i)->Ghosts; for( INT j=0; j<G.Num(); j++ ) if( G(j) ) G(j)->ClearFlags( RF_EliminateObject );
		}
		DS9MixerForget( NULL );
		TArray<UObject*> Inner; TArray<AActor*> Owner;
		for( FObjectIterator It; It; ++It )
		{
			AActor* A = Cast<AActor>( It->GetOuter() );
			if( A && A->bDeleteMe ) { Inner.AddItem( *It ); Owner.AddItem( A ); }
		}
		INT Moved = 0; for( INT i=0; i<Inner.Num(); i++ ) Moved += DS9MoveToTransient( Inner(i), Owner(i) );
		if( Moved && NativeLog() ) debugf( TEXT("DS9Ghosts: collecting garbage: %d of %d objects inside destroyed actors moved to the transient package"), Moved, Inner.Num() );
	}
	Real( KeepFlags );
	if( !GIsEditor ) C3DForgetFreed();
}
#if DS9_WIN
__attribute__((constructor)) static void DS9CollectGarbageInit()
{
	GRealCollectGarbage = (FCollectGarbageABI)DS9InlineHook( DS9Sym( NULL, "Core.dll", "?CollectGarbage@UObject@@SAXK@Z" ), (void*)DS9CollectGarbage );
	if( !GRealCollectGarbage ) fprintf( stderr, "DS9Ghosts: UObject::CollectGarbage not hooked\n" );
}
#endif
__attribute__((constructor)) static void DS9DestroyActorInit()
{
	typedef UBOOL (ULevel::*FPtr)( AActor*, UBOOL );
	FPtr Ptr = &ULevel::DestroyActor; size_t Slot = VSLOT(Ptr);
	GDestroyActor = (FDestroyActorABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9DestroyActor );
}
