/*=============================================================================
	DS9Sight.h: bumps, movement constraints and lines of sight as the original's engine.

	* ULevel::MoveActor (Engine.dll 0x10400c30): when a move touches an actor that stops it (not the level, not its base), both
	  get the event Bump2( Other, HitLocation, HitNormal ) before Bump: the touched one with the mover and the normal turned
	  round, the mover with the touched one. Force fields (DS9_ForceField_Mover: damage, flicker, the impact) and the
	  projectiles they reflect need it. Here a hook on MoveActor keeps the move's hit, and the first Bump event of the move (seen
	  by the ProcessEvent wrapper of DS9Stasis.h) is preceded by the two.
	* The same function refuses a pawn's move out of (into) the cylinder of its MovementConstraintActor (0x10400440) unless
	  CanIExitMovementConstraint (CanIEnterMovementConstraint) allows it.
	* APawn::LineOfSightTo (0x10422150) asks for movers as well as the level (SingleLineCheck, flags 6); UT's and 469e's ask the
	  BSP alone, and doors are not in it. Here FastLineCheck, inside LineOfSightTo only, also asks for movers.
	* AActor::TestCanSeeMe (0x1041d770; PlayerCanSeeMe): for a CTVE_PlayerPawn with a Camera, one line from the camera's place
	  (movers and level), without angle or distance.
	DS9_469E_SIGHT=1 and DS9_469E_BUMP=1 keep 469e's behaviour.
=============================================================================*/

static UBOOL DS9SightOff() { static INT V = -1; if( V<0 ) V = getenv( "DS9_469E_SIGHT" ) && atoi( getenv( "DS9_469E_SIGHT" ) )==1; return V; }
static APawn* GDS9Looking = NULL;                        // the pawn whose LineOfSightTo is running
// DS9_NATIVE_LOG=3: once a level, lines through each mover's middle along the three axes: how many the BSP alone lets pass and the new
// check stops.
static void DS9SightCheck( ULevel* L, AActor* Src )
{
	static ULevel* Done = NULL; if( Done==L || NativeLog()<3 || !L->Model ) return; Done = L;
	INT Movers = 0, Lines = 0, Stops = 0;
	for( INT i=0; i<L->Actors.Num(); i++ )
	{
		AActor* M = L->Actors(i); if( !M || !M->IsA( AMover::StaticClass() ) || !M->Brush || !M->bCollideActors || !M->bBlockActors ) continue; Movers++;
		const FBox B = M->Brush->BoundingBox; const FVector C( (B.Min.X + B.Max.X) * 0.5f - M->PrePivot.X + M->Location.X, (B.Min.Y + B.Max.Y) * 0.5f - M->PrePivot.Y + M->Location.Y, (B.Min.Z + B.Max.Z) * 0.5f - M->PrePivot.Z + M->Location.Z );
		for( INT a=0; a<3; a++ )
		{
			FVector D( a==0 ? 150.f : 0.f, a==1 ? 150.f : 0.f, a==2 ? 150.f : 0.f ); const FVector S = C - D, E = C + D;
			if( !ModelFastLineCheck( L->Model, E, S ) ) continue;
			Lines++; FCheckResult H( 1.f ); FMemMark Mark( GMem ); DS9LineCheck( L, H, Src, E, S, TRACE_Movers | TRACE_Level ); if( H.Time<1.f ) Stops++; Mark.Pop();
		}
	}
	fprintf( stderr, "DS9Sight: check: %d movers, %d lines pass the BSP, %d of them stopped by a mover\n", Movers, Lines, Stops );
}
static UBOOL DS9MoverBetween( APawn* P, const FVector& End, const FVector& Start )
{
	if( !P->XLevel ) return 0;
	DS9SightCheck( P->XLevel, P );
	FCheckResult Hit( 1.f ); FMemMark Mark( GMem );
	DS9LineCheck( P->XLevel, Hit, P, End, Start, TRACE_Movers | TRACE_Level );
	const UBOOL Blocked = Hit.Time<1.f; Mark.Pop();
	if( Blocked && NativeLog()>1 ) { static INT n = 0; if( n++<20 ) fprintf( stderr, "DS9Sight: %s looks at a mover (%s)\n", TCHAR_TO_ANSI(P->GetName()), Hit.Actor ? TCHAR_TO_ANSI(Hit.Actor->GetName()) : "level" ); }
	return Blocked;
}
static UBOOL DS9CanSeeMe( AActor* A, APlayerPawn* P, UBOOL& Answer )      // 0: the engine's own test
{
	static UClass* C = NULL; static UObjectProperty* CamP = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") ); CamP = C ? FindField<UObjectProperty>( C, TEXT("Camera") ) : NULL; }
	if( !P || DS9SightOff() || !CamP || !P->IsA( C ) || !A->XLevel || P->ViewTarget==A ) return 0;
	AActor* Cam = *(AActor**)((BYTE*)P + CamP->Offset); FVector At;
	if( !Cam || !DS9CameraPos( A->XLevel, At ) ) return 0;
	FCheckResult Hit( 1.f ); FMemMark Mark( GMem );
	DS9LineCheck( A->XLevel, Hit, Cam, A->Location, At, TRACE_Movers | TRACE_Level );
	Answer = Hit.Time==1.f; Mark.Pop(); return 1;
}
#if DS9_WIN
typedef DWORD (DS9_CC *FLineOfSightABI)( APawn* This DS9_EDX, AActor* Other, INT bSeePawn );
typedef BYTE (DS9_CC *FFastLineABI)( UModel* This DS9_EDX, FVector End, FVector Start );
typedef UBOOL (DS9_CC *FCanSeeMeABI)( AActor* This DS9_EDX, APlayerPawn* P );
static FLineOfSightABI GRealLineOfSight = NULL; static FFastLineABI GRealFastLine = NULL; static FCanSeeMeABI GRealCanSeeMe = NULL;
static DWORD DS9_CC DS9LineOfSight( APawn* This DS9_EDXP, AActor* Other, INT bSeePawn )
{
	APawn* Was = GDS9Looking; GDS9Looking = DS9SightOff() ? NULL : This; DWORD R = GRealLineOfSight( This DS9_EDXA, Other, bSeePawn ); GDS9Looking = Was; return R;
}
static BYTE DS9_CC DS9FastLine( UModel* This DS9_EDXP, FVector End, FVector Start )
{
	BYTE R = GRealFastLine( This DS9_EDXA, End, Start ); APawn* P = GDS9Looking;
	if( R && P ) { GDS9Looking = NULL; if( DS9MoverBetween( P, End, Start ) ) R = 0; GDS9Looking = P; }
	return R;
}
static UBOOL DS9_CC DS9CanSeeMeHook( AActor* This DS9_EDXP, APlayerPawn* P ) { UBOOL A = 0; return DS9CanSeeMe( This, P, A ) ? A : GRealCanSeeMe( This DS9_EDXA, P ); }
__attribute__((constructor)) static void DS9SightInit()
{
	if( DS9SightOff() ) return;
	void* L = DS9Sym( NULL, "Engine.dll", "?LineOfSightTo@APawn@@QAEKPAVAActor@@H@Z" ); void* F = DS9Sym( NULL, "Engine.dll", "?FastLineCheck@UModel@@QAEEVFVector@@0@Z" ); void* T = DS9Sym( NULL, "Engine.dll", "?TestCanSeeMe@AActor@@QAEHPAVAPlayerPawn@@@Z" );
	if( L && F ) { GRealFastLine = (FFastLineABI)DS9InlineHook( F, (void*)DS9FastLine ); if( GRealFastLine ) GRealLineOfSight = (FLineOfSightABI)DS9InlineHook( L, (void*)DS9LineOfSight ); }
	if( T ) GRealCanSeeMe = (FCanSeeMeABI)DS9InlineHook( T, (void*)DS9CanSeeMeHook );
	if( !GRealFastLine || !GRealLineOfSight || !GRealCanSeeMe ) fprintf( stderr, "DS9Sight: not hooked (FastLineCheck %d, LineOfSightTo %d, TestCanSeeMe %d)\n", GRealFastLine!=NULL, GRealLineOfSight!=NULL, GRealCanSeeMe!=NULL );
}
#else
extern "C" DWORD DS9LineOfSight( APawn* This, AActor* Other, INT bSeePawn ) __asm__( "_ZN5APawn13LineOfSightToEP6AActori" );
DS9_MAC_REPLACE( "_ZN5APawn13LineOfSightToEP6AActori", DS9LineOfSight )
extern "C" DWORD DS9LineOfSight( APawn* This, AActor* Other, INT bSeePawn )
{
	typedef DWORD (*FReal)( APawn*, AActor*, INT ); static FReal Real = (FReal)DS9Next( "_ZN5APawn13LineOfSightToEP6AActori" );
	APawn* Was = GDS9Looking; GDS9Looking = DS9SightOff() ? NULL : This; DWORD R = Real( This, Other, bSeePawn ); GDS9Looking = Was; return R;
}
extern "C" BYTE DS9FastLine( UModel* This, FVector* End, FVector* Start ) __asm__( "_ZN6UModel13FastLineCheckE7FVectorS0_" );
DS9_MAC_REPLACE( "_ZN6UModel13FastLineCheckE7FVectorS0_", DS9FastLine )
extern "C" BYTE DS9FastLine( UModel* This, FVector* End, FVector* Start )
{
	typedef BYTE (*FReal)( UModel*, FVector*, FVector* ); static FReal Real = (FReal)DS9Next( "_ZN6UModel13FastLineCheckE7FVectorS0_" );
	APawn* P = GDS9Looking; if( !P ) return Real( This, End, Start );
	const FVector E = *End, S = *Start; BYTE R = Real( This, End, Start );      // (the callee owns the copies)
	if( R ) { GDS9Looking = NULL; if( DS9MoverBetween( P, E, S ) ) R = 0; GDS9Looking = P; }
	return R;
}
extern "C" UBOOL DS9CanSeeMeHook( AActor* This, APlayerPawn* P ) __asm__( "_ZN6AActor12TestCanSeeMeEP11APlayerPawn" );
DS9_MAC_REPLACE( "_ZN6AActor12TestCanSeeMeEP11APlayerPawn", DS9CanSeeMeHook )
extern "C" UBOOL DS9CanSeeMeHook( AActor* This, APlayerPawn* P )
{
	typedef UBOOL (*FReal)( AActor*, APlayerPawn* ); static FReal Real = (FReal)DS9Next( "_ZN6AActor12TestCanSeeMeEP11APlayerPawn" );
	UBOOL A = 0; return DS9CanSeeMe( This, P, A ) ? A : Real( This, P );
}
#endif

static UBOOL DS9PlayerSees( AActor* A, APlayerPawn* P ) { UBOOL R = 0; if( DS9CanSeeMe( A, P, R ) ) return R; typedef UBOOL (AActor::*FM)( APlayerPawn* ); FM M = &AActor::TestCanSeeMe; return (A->*M)( P ); }

// ---- Bump2 and the movement constraint
struct FDS9Move { AActor* A; FCheckResult* Hit; UBOOL Test, Sent; FDS9Move* Up; };
static FDS9Move* GDS9Move = NULL;
static void DS9SendBump2( AActor* To, AActor* Other, const FVector& Location, const FVector& Normal )
{
	static FName Bump2( TEXT("Bump2") );
	UFunction* F = To->FindFunction( Bump2 ); if( !F || To->bDeleteMe ) return;
	BYTE Parms[256]; if( F->ParmsSize>(INT)sizeof Parms ) return;
	appMemzero( Parms, sizeof Parms ); INT n = 0;
	for( TFieldIterator<UProperty> It( F ); It && (It->PropertyFlags & CPF_Parm); ++It, ++n )      // by the function's own offsets
	{
		if( n==0 ) *(AActor**)(Parms + It->Offset) = Other;
		else if( n==1 ) appMemcpy( Parms + It->Offset, &Location, 12 );
		else if( n==2 ) appMemcpy( Parms + It->Offset, &Normal, 12 );
	}
	To->ProcessEvent( F, Parms );
}
static void DS9BeforeEvent( AActor* To, UFunction* F )       // from the ProcessEvent wrapper
{
	FDS9Move* M = GDS9Move; if( !M || M->Sent || M->Test ) return;
	static FName Bump( TEXT("Bump") );
	if( F->GetFName()!=Bump ) return;
	AActor* T = M->Hit->Actor; if( !T || (To!=T && To!=M->A) || (M->A->XLevel && T==M->A->XLevel->GetLevelInfo()) ) return;
	M->Sent = 1;
	const FVector L = M->Hit->Location, N = M->Hit->Normal; AActor* A = M->A;
	if( NativeLog()>1 ) { static INT n = 0; if( n++<40 ) fprintf( stderr, "DS9Sight: Bump2 %s and %s\n", TCHAR_TO_ANSI(A->GetName()), TCHAR_TO_ANSI(T->GetName()) ); }
	DS9SendBump2( T, A, L, N * -1.f ); DS9SendBump2( A, T, L, N );
}
static UBOOL DS9AskBool( AActor* A, const TCHAR* Name )
{
	UFunction* F = A->FindFunction( FName( Name ) ); if( !F ) return 1;
	BYTE Parms[64]; if( F->ParmsSize>(INT)sizeof Parms ) return 1;
	appMemzero( Parms, sizeof Parms ); A->ProcessEvent( F, Parms );
	UProperty* R = F->GetReturnProperty(); return R ? *(DWORD*)(Parms + R->Offset)!=0 : 1;
}
static UBOOL DS9Constrained( APawn* P, const FVector& To )
{
	static UObjectProperty* ActorP = NULL; static UBoolProperty* OutP = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) { ActorP = FindField<UObjectProperty>( APawn::StaticClass(), TEXT("MovementConstraintActor") ); OutP = FindField<UBoolProperty>( APawn::StaticClass(), TEXT("bOutsideConstraint") ); }
	if( !ActorP || !OutP ) return 0;
	AActor* C = *(AActor**)((BYTE*)P + ActorP->Offset); if( !C || C->bDeleteMe ) return 0;
	DWORD& Bits = *(DWORD*)((BYTE*)P + OutP->Offset); const UBOOL Was = (Bits & OutP->BitMask)!=0;
	const UBOOL Out = C->Location.Z + C->CollisionHeight<=To.Z || To.Z<=C->Location.Z - C->CollisionHeight || (To - C->Location).Size()>=C->CollisionRadius;
	if( Out==Was ) return 0;
	if( !DS9AskBool( P, Out ? TEXT("CanIExitMovementConstraint") : TEXT("CanIEnterMovementConstraint") ) ) return 1;
	if( Out ) Bits |= OutP->BitMask; else Bits &= ~OutP->BitMask;
	return 0;
}
typedef UBOOL (DS9_CC *FMoveActorABI)( ULevel* This DS9_EDX, AActor* A, DS9_BYVAL(FVector) Delta, FRotator Rot, FCheckResult* Hit, UBOOL Test, UBOOL IgnorePawns, UBOOL IgnoreBases, UBOOL NoFail );
static FMoveActorABI GRealMoveActor = NULL;
static UBOOL DS9_CC DS9HookMoveActor( ULevel* This DS9_EDXP, AActor* A, DS9_BYVAL(FVector) Delta, FRotator Rot, FCheckResult* Hit, UBOOL Test, UBOOL IgnorePawns, UBOOL IgnoreBases, UBOOL NoFail )
{
	if( !Test && A && A->bIsPawn && !A->bDeleteMe && DS9Constrained( (APawn*)A, A->Location + *DS9_BV_PTR(Delta) ) ) return 1;
	FDS9Move M = { A, Hit, Test, 0, GDS9Move }; GDS9Move = &M;
	const UBOOL Step = !Test && A && A==GDS9PlayerStep; if( Step ) GDS9PlayerStepMoves++;           // DS9Physics.h: the player's step
	UBOOL R = GRealMoveActor( This DS9_EDXA, A, Delta, Rot, Hit, Test, IgnorePawns, IgnoreBases, NoFail );
	if( Step ) GDS9PlayerStepMoves--;
	GDS9Move = M.Up; return R;
}
// ULevel::FarMoveActor (0x10400600): the same question before a pawn is put somewhere else (not for a test); a refused move returns 1.
typedef UBOOL (DS9_CC *FFarMoveABI)( ULevel* This DS9_EDX, AActor* A, DS9_BYVAL(FVector) Dest, UBOOL Test, UBOOL NoCheck );
static FFarMoveABI GRealFarMove = NULL;
static UBOOL DS9_CC DS9HookFarMove( ULevel* This DS9_EDXP, AActor* A, DS9_BYVAL(FVector) Dest, UBOOL Test, UBOOL NoCheck )
{
	if( !Test && A && A->bIsPawn && !A->bDeleteMe && DS9Constrained( (APawn*)A, *DS9_BV_PTR(Dest) ) ) return 1;
	return GRealFarMove( This DS9_EDXA, A, Dest, Test, NoCheck );
}
__attribute__((constructor)) static void DS9MoveActorInit()
{
	if( getenv( "DS9_469E_BUMP" ) && atoi( getenv( "DS9_469E_BUMP" ) )==1 ) return;
	typedef UBOOL (ULevel::*FPtr)( AActor*, FVector, FRotator, FCheckResult&, UBOOL, UBOOL, UBOOL, UBOOL );
	FPtr Ptr = &ULevel::MoveActor; size_t Slot = VSLOT(Ptr);
	GRealMoveActor = (FMoveActorABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9HookMoveActor );
	typedef UBOOL (ULevel::*FFar)( AActor*, FVector, UBOOL, UBOOL ); FFar FP = &ULevel::FarMoveActor; size_t FS = VSLOT(FP);
	GRealFarMove = (FFarMoveABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), FS, (void*)DS9HookFarMove );
}
