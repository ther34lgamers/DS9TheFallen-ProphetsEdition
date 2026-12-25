/*=============================================================================
	DS9Walk.h: what the game's own walking for its pawns (ACTVE_Pawn, Engine.dll) does differently from the engine's.

	Read by comparing ACTVE_Pawn::physWalking (0x10363830) with APawn::physWalking (0x10429290) of the same DLL, and the path tests
	with UT's. The rest is the same code. (2026-12-01)
	* physWalking: a pawn that stands on another pawn (Base) is pushed off it: Acceleration += 100 x the direction away from its
	  middle. At most 3 partial steps a frame instead of 7 (not here: it matters below 7 frames a second only).
	* stepUp (0x10367270): the step height is MaxStepHeightOverride of a touched CTVE_NavigationAssist that sets one (27 maps do),
	  else MaxStepHeight.
	* processHitWall (0x10367bc0): the wall is judged against the way the pawn accelerates (the engine: against the way to its
	  Destination); no event for a pawn that does not accelerate.
	* walkMove (0x10354fa0, the path tests' step): the assist's step height too; a step that touches the goal still needs a floor.
	* pointReachable (0x10354090): the line to the point is checked against movers too (UT: the BSP only): a closed door is in the way.
	* ULevel::FindSpot (0x103ffbb0, for spawning, teleporting and every FarMoveActor of an actor that collides with the world; with
	  AdjustSpot 0x103ff9a0): the original's whole, in place of 469e's (DS9FindSpotHook).
	The engine's path search (findPathToward, MoveToward, PickWallAdjust) is UT's but for profiling and field places.
	DS9_469E_NPCWALK=1: all as 469e. DS9_WALK_STATS=1: counts each 10 s.
=============================================================================*/

static INT GDS9WalkStats[6], GDS9WalkCalls[4];        // steps with an assist's height, path steps with one, goals without a floor, points behind movers, wall events, pushes
static UBOOL DS9NpcWalkOff() { static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_NPCWALK" ) ? 1 : 0; return Off; }
static UClass* DS9CtvePawnClass() { static UClass* C = NULL; if( !C ) C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Pawn") ); return C; }
static UBOOL DS9IsCtvePawn( AActor* A ) { UClass* C = DS9CtvePawnClass(); return C && A && A->IsA( C ); }
// MaxStepHeightOverride of a touched assist, 0 when there is none
static FLOAT DS9AssistStep( APawn* P )
{
	static UClass* C = NULL; static UFloatProperty* H = NULL; static INT T = 0;
	if( !C && T++<1000 ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_NavigationAssist") ); H = C ? FindField<UFloatProperty>( C, TEXT("MaxStepHeightOverride") ) : NULL; if( !C ) return 0.f; }
	if( !H ) return 0.f;
	for( INT i=0; i<P->Touching.Num(); i++ ) if( AActor* A = P->Touching(i) ) if( !A->bDeleteMe && A->IsA( C ) ) { const FLOAT F = *(FLOAT*)((BYTE*)A + H->Offset); if( F>0.f ) return F; }
	return 0.f;
}
static void DS9PushOffPawn( APawn* P )                   // before a walking CTVE_Pawn's step
{
	static INT Log = -1; static FLOAT Next = 10.f; if( Log<0 ) Log = getenv( "DS9_WALK_STATS" ) ? 1 : 0;
	if( Log && P->Level && P->Level->TimeSeconds>=Next )
	{
		Next = P->Level->TimeSeconds + 10.f;
		fprintf( stderr, "DS9Walk: %.0f s: steps with an assist's height %d, path steps with one %d, goals without a floor %d, points behind movers %d, wall events %d, pushes off pawns %d (calls: stepUp %d, walkMove %d, pointReachable %d, processHitWall %d)\n", P->Level->TimeSeconds,
			GDS9WalkStats[0], GDS9WalkStats[1], GDS9WalkStats[2], GDS9WalkStats[3], GDS9WalkStats[4], GDS9WalkStats[5], GDS9WalkCalls[0], GDS9WalkCalls[1], GDS9WalkCalls[2], GDS9WalkCalls[3] );
	}
	if( DS9NpcWalkOff() || P->Physics!=PHYS_Walking || !P->Base || !P->Base->IsA( APawn::StaticClass() ) ) return;
	const FVector D( P->Location.X - P->Base->Location.X, P->Location.Y - P->Base->Location.Y, 0.f );
	P->Acceleration += D.SafeNormal() * 100.f; GDS9WalkStats[5]++;
}
static UBOOL DS9ProcessHitWallNpc( AActor* A, const FVector& N, AActor* Hit )      // 1: done
{
	GDS9WalkCalls[3]++;
	if( DS9NpcWalkOff() || A->Physics!=PHYS_Walking || !DS9IsCtvePawn( A ) ) return 0;
	APawn* P = (APawn*)A;
	if( !Hit || Hit->IsA( APawn::StaticClass() ) || P->Acceleration.IsZero() ) return 1;
	const FVector D = P->Acceleration.SafeNormal();
	if( N.X * D.X + N.Y * D.Y > P->MinHitWall ) return 1;
	static FName Ev; if( Ev==NAME_None ) Ev = FName( TEXT("HitWall") );
	if( P->IsProbing( Ev ) ) { FVector Nn = N; void* V[] = { &Nn, &Hit }; FDialogEngine::CallRaw( P, TEXT("HitWall"), V, 2 ); GDS9WalkStats[4]++; }
	else { P->MoveTimer = -1.f; P->bFromWall = 1; }
	return 1;
}

typedef void (DS9_CC *FWalkStepUp)( APawn* This DS9_EDX, DS9_BYVAL(FVector) G, DS9_BYVAL(FVector) Dir, DS9_BYVAL(FVector) Delta, FCheckResult* Hit );
typedef INT (DS9_CC *FWalkMove)( APawn* This DS9_EDX, DS9_BYVAL(FVector) Delta, FCheckResult* Hit, AActor* Goal, FLOAT Threshold, INT bAdjust );
typedef INT (DS9_CC *FPointReachable)( APawn* This DS9_EDX, DS9_BYVAL(FVector) Dest, INT bKnowVisible );
typedef void (DS9_CC *FHitWall)( AActor* This DS9_EDX, DS9_BYVAL(FVector) N, AActor* Hit );

// The player's step (ACTVE_PlayerPawn::physWalking 0x1036c0e0 has no stepUp: a blocked move asks TestForLedge 0x1036b1c0, which
// for a ledge no higher than MaxStepHeight + 1 above the feet moves the player up by that height (at least 1), then on, then
// down). 469e's stepUp always goes up the whole MaxStepHeight first: under a low lintel (the octagonal doors' sills, M01_WorfL1's
// second door) the raised box no longer fits and every player class stopped in the open doorway. Here 469e's stepUp runs with
// MaxStepHeight set to the ledge's height (+2: the move's pull-back) when one is found a few units past the face that was hit.
// DS9_469E_STEP=1: 469e's full-height step for the player too. DS9_STEP_LOG=1 logs each.
static FLOAT DS9PlayerStep( APawn* P, const FCheckResult& Hit )
{
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_STEP" ) ? 1 : 0;
	const FClimbVars* V = ClimbVars(); if( Off || !V || !P->IsA( V->Class ) || !P->XLevel || P->Physics!=PHYS_Walking ) return 0.f;
	if( Abs( Hit.Normal.Z )>=0.08f ) return 0.f;
	const FVector In = FVector( -Hit.Normal.X, -Hit.Normal.Y, 0.f ).SafeNormal(); if( In.IsZero() ) return 0.f;
	const FLOAT Feet = P->Location.Z - P->CollisionHeight; FLOAT Top = 0.f;
	if( !DS9LedgeTopAt( P, P->Location, In, Feet - 1.f, Feet + P->MaxStepHeight + 2.f, Top ) ) return 0.f;
	const FLOAT Step = Max( Top - Feet, 1.f );
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_STEP_LOG" ) ? 1 : 0;
	if( Log ) fprintf( stderr, "DS9Step: %.2f at %.1f %.1f %.1f: ledge %.1f above the feet (MaxStepHeight %.1f)\n", P->Level ? P->Level->TimeSeconds : 0.f, P->Location.X, P->Location.Y, P->Location.Z, Top - Feet, P->MaxStepHeight );
	return Step>P->MaxStepHeight + 1.f ? 0.f : Min( Step + 2.f, P->MaxStepHeight );
}
static void DS9WalkStepUp( FWalkStepUp Real, APawn* This DS9_EDX, DS9_BYVAL(FVector) G, DS9_BYVAL(FVector) Dir, DS9_BYVAL(FVector) Delta, FCheckResult* Hit )
{
	GDS9WalkCalls[0]++;
	{
		// the player: the original's blocked move (DS9Ledge.h), then 469e's stepUp only to slide along the wall
		static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_STEP" ) ? 1 : 0;
		const FClimbVars* V = ClimbVars();
		if( Hit && !Off && !DS9LedgeFunctional() && V && This->IsA( V->Class ) && This->XLevel && This->Physics==PHYS_Walking )
		{
			FVector D = *DS9_BV_PTR(Delta); const FLOAT Was = This->MaxStepHeight;
			if( DS9WalkBlocked( This, D, *Hit, 1 ) ) return;
			This->MaxStepHeight = 0.f;
			Real( This DS9_EDXA, G, Dir, DS9_BV_ARG(D), Hit );
			This->MaxStepHeight = Was;
			return;
		}
	}
	const FLOAT H = !DS9NpcWalkOff() && DS9IsCtvePawn( This ) ? DS9AssistStep( This ) : Hit ? DS9PlayerStep( This, *Hit ) : 0.f, Was = This->MaxStepHeight;
	if( H>0.f ) { This->MaxStepHeight = H; GDS9WalkStats[0]++; }
	Real( This DS9_EDXA, G, Dir, Delta, Hit );
	if( H>0.f ) This->MaxStepHeight = Was;
}
static INT DS9WalkMove( FWalkMove Real, APawn* This DS9_EDX, DS9_BYVAL(FVector) Delta, FCheckResult* Hit, AActor* Goal, FLOAT Threshold, INT bAdjust )
{
	GDS9WalkCalls[1]++;
	const FLOAT H = !DS9NpcWalkOff() ? DS9AssistStep( This ) : 0.f, Was = This->MaxStepHeight;
	if( H>0.f ) { This->MaxStepHeight = H; GDS9WalkStats[1]++; }
	INT R = Real( This DS9_EDXA, Delta, Hit, Goal, Threshold, bAdjust );
	if( H>0.f ) This->MaxStepHeight = Was;
	if( R==5 && !DS9NpcWalkOff() && !GIsEditor && This->XLevel )
	{
		const FLOAT Up = This->Region.Zone && This->Region.Zone->ZoneGravity.Z>0.f ? 1.f : -1.f; FCheckResult F( 1.f );
		DS9LineCheckExtent( This->XLevel, F, This, This->Location + FVector( 0, 0, Up * (This->MaxStepHeight + 2.f) ), This->Location, TRACE_VisBlocking, FVector( This->CollisionRadius, This->CollisionRadius, This->CollisionHeight ) );
		if( F.Time==1.f || Abs( F.Normal.Z )<0.7f ) { R = -1; GDS9WalkStats[2]++; }
	}
	return R;
}
static INT DS9PointReachable( FPointReachable Real, APawn* This DS9_EDX, DS9_BYVAL(FVector) Dest, INT bKnowVisible )
{
	GDS9WalkCalls[2]++;
	if( !DS9NpcWalkOff() && !bKnowVisible && This->XLevel )
	{
		const FVector To = *DS9_BV_PTR(Dest); FVector Eye = This->Location; Eye.Z += This->BaseEyeHeight; FCheckResult H( 1.f );
		DS9LineCheck( This->XLevel, H, This, To, Eye, TRACE_Movers );
		if( H.Time<1.f ) { GDS9WalkStats[3]++; return 0; }
	}
	return Real( This DS9_EDXA, Dest, bKnowVisible );
}
#if DS9_WIN
static FWalkStepUp GRealStepUp = NULL; static FWalkMove GRealWalkMove = NULL; static FPointReachable GRealPointReachable = NULL; static FHitWall GRealHitWall = NULL;
static void DS9_CC DS9WStepUp( APawn* This DS9_EDXP, FVector G, FVector Dir, FVector Delta, FCheckResult* Hit ) { DS9WalkStepUp( GRealStepUp, This DS9_EDXA, G, Dir, Delta, Hit ); }
static INT DS9_CC DS9WWalkMove( APawn* This DS9_EDXP, FVector Delta, FCheckResult* Hit, AActor* Goal, FLOAT Th, INT Adj ) { return DS9WalkMove( GRealWalkMove, This DS9_EDXA, Delta, Hit, Goal, Th, Adj ); }
static INT DS9_CC DS9WPointReachable( APawn* This DS9_EDXP, FVector Dest, INT Known ) { return DS9PointReachable( GRealPointReachable, This DS9_EDXA, Dest, Known ); }
static void DS9_CC DS9WHitWall( AActor* This DS9_EDXP, FVector N, AActor* Hit ) { if( !DS9ProcessHitWallNpc( This, N, Hit ) ) GRealHitWall( This DS9_EDXA, N, Hit ); }
__attribute__((constructor)) static void DS9WalkInit()
{
	GRealStepUp = (FWalkStepUp)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?stepUp@APawn@@AAEXVFVector@@00AAUFCheckResult@@@Z" ), (void*)DS9WStepUp );
	GRealWalkMove = (FWalkMove)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?walkMove@APawn@@QAEHVFVector@@AAUFCheckResult@@PAVAActor@@MH@Z" ), (void*)DS9WWalkMove );
	GRealPointReachable = (FPointReachable)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?pointReachable@APawn@@QAEHVFVector@@H@Z" ), (void*)DS9WPointReachable );
	GRealHitWall = (FHitWall)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?processHitWall@AActor@@QAEXVFVector@@PAV1@@Z" ), (void*)DS9WHitWall );
	if( !GRealStepUp || !GRealWalkMove || !GRealPointReachable || !GRealHitWall ) fprintf( stderr, "DS9Walk: not all hooked (%d %d %d %d)\n", GRealStepUp!=NULL, GRealWalkMove!=NULL, GRealPointReachable!=NULL, GRealHitWall!=NULL );
}
#else
// Engine.so calls these through its PLT: this library, loaded before it, defines them and reaches 469e's with dlsym
extern "C" void DS9XStepUp( APawn* This, FVector* G, FVector* Dir, FVector* Delta, FCheckResult* Hit ) __asm__( "_ZN5APawn6stepUpE7FVectorS0_S0_R12FCheckResult" );
DS9_MAC_REPLACE( "_ZN5APawn6stepUpE7FVectorS0_S0_R12FCheckResult", DS9XStepUp )
extern "C" void DS9XStepUp( APawn* This, FVector* G, FVector* Dir, FVector* Delta, FCheckResult* Hit )
{ static FWalkStepUp Real = (FWalkStepUp)DS9Next( "_ZN5APawn6stepUpE7FVectorS0_S0_R12FCheckResult" ); DS9WalkStepUp( Real, This, G, Dir, Delta, Hit ); }
extern "C" INT DS9XWalkMove( APawn* This, FVector* Delta, FCheckResult* Hit, AActor* Goal, FLOAT Th, INT Adj ) __asm__( "_ZN5APawn8walkMoveE7FVectorR12FCheckResultP6AActorfi" );
DS9_MAC_REPLACE( "_ZN5APawn8walkMoveE7FVectorR12FCheckResultP6AActorfi", DS9XWalkMove )
extern "C" INT DS9XWalkMove( APawn* This, FVector* Delta, FCheckResult* Hit, AActor* Goal, FLOAT Th, INT Adj )
{ static FWalkMove Real = (FWalkMove)DS9Next( "_ZN5APawn8walkMoveE7FVectorR12FCheckResultP6AActorfi" ); return DS9WalkMove( Real, This, Delta, Hit, Goal, Th, Adj ); }
extern "C" INT DS9XPointReachable( APawn* This, FVector* Dest, INT Known ) __asm__( "_ZN5APawn14pointReachableE7FVectori" );
DS9_MAC_REPLACE( "_ZN5APawn14pointReachableE7FVectori", DS9XPointReachable )
extern "C" INT DS9XPointReachable( APawn* This, FVector* Dest, INT Known )
{ static FPointReachable Real = (FPointReachable)DS9Next( "_ZN5APawn14pointReachableE7FVectori" ); return DS9PointReachable( Real, This, Dest, Known ); }
extern "C" void DS9XHitWall( AActor* This, FVector* N, AActor* Hit ) __asm__( "_ZN6AActor14processHitWallE7FVectorPS_" );
DS9_MAC_REPLACE( "_ZN6AActor14processHitWallE7FVectorPS_", DS9XHitWall )
extern "C" void DS9XHitWall( AActor* This, FVector* N, AActor* Hit )
{ static FHitWall Real = (FHitWall)DS9Next( "_ZN6AActor14processHitWallE7FVectorPS_" ); if( !DS9ProcessHitWallNpc( This, *N, Hit ) ) Real( This, N, Hit ); }
#endif

typedef UBOOL (DS9_CC *FFindSpotABI)( ULevel* This DS9_EDX, DS9_BYVAL(FVector) Extent, FVector* Location, UBOOL bCheckActors, UBOOL bAssumeFit );
static FFindSpotABI GRealFindSpot = NULL; static INT GDS9FindSpots = 0;
static UBOOL DS9PointFree( ULevel* L, FVector At, FVector Extent, UBOOL bActors )
{
	typedef UBOOL (ULevel::*FMember)( FCheckResult&, FVector, FVector, DWORD, ALevelInfo*, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, FCheckResult*, FVector*, FVector*, DWORD, ALevelInfo*, UBOOL );
	FMember M = &ULevel::SinglePointCheck; FCheckResult H( 1.f );
#if DS9_WIN
	return (L->*M)( H, At, Extent, 0, L->GetLevelInfo(), bActors );
#else
	return ((FReal)(*(void***)L)[VSLOT(M)])( L, &H, &At, &Extent, 0, L->GetLevelInfo(), bActors );
#endif
}
// ULevel::AdjustSpot (0x103ff9a0, vtable 0xc4 of the original's ULevel; 469e has none): a zero-extent line from the place
// (Adjusted) to Test (TRACE flags 6); on a hit the place moves off the surface by (1.05 - Time) x HitDist along its normal, kept
// whether it then fits or not; the answer is whether the actor fits there.
static UBOOL DS9AdjustSpot( ULevel* L, FVector& Adjusted, const FVector& Test, FLOAT HitDist, const FVector& Extent, UBOOL bActors )
{
	FCheckResult H( 1.f ); DS9LineCheckExtent( L, H, NULL, Test, Adjusted, 6, FVector( 0, 0, 0 ) );
	if( H.Time>=1.f ) return 0;
	Adjusted += H.Normal * ((1.05f - H.Time) * HitDist);
	return DS9PointFree( L, Adjusted, Extent, bActors );
}
// ULevel::FindSpot (0x103ffbb0), the original's, in place of 469e's: for spawning, teleporting and every FarMoveActor (SetLocation)
// of an actor that collides with the world. The point itself must be free; the actor fits where it is; else from the place:
// AdjustSpot towards -Z, -X, -Y, +Z, +X, +Y (Extent + 2 away, the extent's own size as the distance to move), then towards the
// eight corners (|Extent| + 2), the adjustments adding up; a place that moved less than sqrt(1.5) x |Extent| is taken if the
// actor fits there; last, up to three places 20 units higher that fit, the actor put on what is below on the way down
// (Location.Z only). With the original's box point check (DS9BspCollision.h) it refuses what the original refused: in CM01a_SW's
// Worf opening the bridge explosion sends O'Brien (CTVE_MoveIt2) to a point 40 units under the floor in front of his chair; each
// step there, lifted onto the floor, is inside the hull of the raised floor behind him, so he stays at his seat and his fall
// animation lays him on the floor beside the chair, as in the original (read from its memory: location unchanged, pitch -30
// towards the point). With 469e's FindSpot and box check he slid to the point, 40 units short, and the script turned him to face
// the rest of the way, straight down: stood on his head in the chair. DS9_469E_NPCWALK=1: 469e's.
static UBOOL DS9_CC DS9FindSpotHook( ULevel* This DS9_EDXP, DS9_BYVAL(FVector) ExtentArg, FVector* Location, UBOOL bCheckActors, UBOOL bAssumeFit )
{
	if( DS9NpcWalkOff() || GIsEditor ) return GRealFindSpot( This DS9_EDXA, ExtentArg, Location, bCheckActors, bAssumeFit );
	const FVector Extent = *DS9_BV_PTR(ExtentArg), Start = *Location;
	if( !DS9PointFree( This, Start, FVector( 0, 0, 0 ), bCheckActors ) ) return 0;
	if( Extent.IsZero() ) return 1;
	if( DS9PointFree( This, Start, Extent, bCheckActors ) ) return 1;      // (the original skips this only in the editor without bAssumeFit)
	FVector A = Start;
	for( INT i=-1; i<2; i+=2 )
	{
		if( DS9AdjustSpot( This, A, FVector( A.X, A.Y, A.Z + (Extent.Z + 2.f) * i ), Extent.Z, Extent, bCheckActors ) ) goto Found;
		if( DS9AdjustSpot( This, A, FVector( A.X + (Extent.X + 2.f) * i, A.Y, A.Z ), Extent.X, Extent, bCheckActors ) ) goto Found;
		if( DS9AdjustSpot( This, A, FVector( A.X, A.Y + (Extent.Y + 2.f) * i, A.Z ), Extent.Y, Extent, bCheckActors ) ) goto Found;
	}
	{
		const FLOAT Diag = Extent.Size() + 2.f;
		for( INT i=-1; i<2; i+=2 ) for( INT j=-1; j<2; j+=2 ) for( INT k=-1; k<2; k+=2 )
			if( DS9AdjustSpot( This, A, FVector( A.X + i * Extent.X, A.Y + j * Extent.Y, A.Z + k * Extent.Z ), Diag, Extent, bCheckActors ) ) goto Found;
	}
	if( (A - Start).SizeSquared() < Extent.SizeSquared() * 1.5f && DS9PointFree( This, A, Extent, bCheckActors ) ) goto Found;
	{
		FVector At = Start;
		for( INT i=0; i<3; i++ )
		{
			At.Z += 20.f; if( !DS9PointFree( This, At, Extent, bCheckActors ) ) continue;
			FCheckResult H( 1.f ); DS9LineCheckExtent( This, H, NULL, Start, At, 6, Extent );
			if( H.Time<1.f ) { Location->Z = At.Z + (Start.Z - At.Z) * H.Time; if( !GDS9FindSpots++ && NativeLog() ) debugf( TEXT("DS9Walk: a place found %.0f units higher"), Location->Z - Start.Z ); return 1; }
		}
	}
	return 0;
Found:
	*Location = A; return 1;
}
__attribute__((constructor)) static void DS9FindSpotInit()
{
	typedef UBOOL (ULevel::*FPtr)( FVector, FVector&, UBOOL, UBOOL ); FPtr Ptr = &ULevel::FindSpot; size_t Slot = VSLOT(Ptr);
	GRealFindSpot = (FFindSpotABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9FindSpotHook );
}

// The player's rotation by physics: ACTVE_PlayerPawn::physicsRotation (Engine.dll 0x10368fa0) is empty (ret 0x10), and the
// player's performPhysics (0x10368c80) calls only that one: physics never turns the player (the script and the view do).
// 469e's APawn::physicsRotation turns a pawn towards DesiredRotation (Pawn's bRotateToDesired defaults to True, and the
// game's player classes keep it). Here the player's is the original's. DS9_469E_PAWNROT=1: 469e's (DS9_ROT_LOG=1 then logs
// each turn it makes of the player; DS9_ROT_LOG=2: of every pawn).
typedef void (DS9_CC *FPawnRotation)( APawn* This DS9_EDX, FLOAT Dt, DS9_BYVAL(FVector) OldVelocity );
static void DS9PawnRotation( FPawnRotation Real, APawn* This DS9_EDX, FLOAT Dt, DS9_BYVAL(FVector) OldVelocity )
{
	static INT Off = -1, Log = -1; if( Off<0 ) { Off = getenv( "DS9_469E_PAWNROT" ) && atoi( getenv( "DS9_469E_PAWNROT" ) )==1; Log = getenv( "DS9_ROT_LOG" ) ? Max( atoi( getenv( "DS9_ROT_LOG" ) ), 1 ) : 0; }
	const FClimbVars* V = ClimbVars(); const UBOOL Player = V && This && This->IsA( V->Class );
	if( Player && !Off ) return;
	const FRotator Was = This ? This->Rotation : FRotator( 0, 0, 0 );
	Real( This DS9_EDXA, Dt, OldVelocity );
	if( (Player || Log>1) && Log && This->Rotation!=Was )
		fprintf( stderr, "DS9Rot: %.3f %ls physics %d state %ls turned %d %d %d -> %d %d %d (desired %d %d %d)\n", This->Level ? This->Level->TimeSeconds : 0.f, This->GetName(), This->Physics,
			(This->GetStateFrame() && This->GetStateFrame()->StateNode) ? This->GetStateFrame()->StateNode->GetName() : TEXT("-"), Was.Pitch, Was.Yaw, Was.Roll,
			This->Rotation.Pitch, This->Rotation.Yaw, This->Rotation.Roll, This->DesiredRotation.Pitch, This->DesiredRotation.Yaw, This->DesiredRotation.Roll ),
		fprintf( stderr, "DS9RotStep: %.9g %d\n", Dt, This->RotationRate.Yaw );
}
#if DS9_WIN
static FPawnRotation GRealPawnRotation = NULL;
static void DS9_CC DS9WPawnRotation( APawn* This DS9_EDXP, FLOAT Dt, FVector OldVelocity ) { DS9PawnRotation( GRealPawnRotation, This DS9_EDXA, Dt, OldVelocity ); }
__attribute__((constructor)) static void DS9PawnRotationInit()
{
	GRealPawnRotation = (FPawnRotation)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?physicsRotation@APawn@@QAEXMVFVector@@@Z" ), (void*)DS9WPawnRotation );
	if( !GRealPawnRotation ) fprintf( stderr, "DS9Walk: APawn::physicsRotation not hooked\n" );
}
#else
extern "C" void DS9XPawnRotation( APawn* This, FLOAT Dt, FVector* OldVelocity ) __asm__( "_ZN5APawn15physicsRotationEf7FVector" );
DS9_MAC_REPLACE( "_ZN5APawn15physicsRotationEf7FVector", DS9XPawnRotation )
extern "C" void DS9XPawnRotation( APawn* This, FLOAT Dt, FVector* OldVelocity )
{ static FPawnRotation Real = (FPawnRotation)DS9Next( "_ZN5APawn15physicsRotationEf7FVector" ); DS9PawnRotation( Real, This, Dt, OldVelocity ); }
#endif

// The player's start of swimming: ACTVE_PlayerPawn::startSwimming (Engine.dll 0x10370e60), which its physWalking and physFalling
// call when a move put the player in PHYS_Swimming, only runs findWaterLine from the chest at OldLocation to the chest at
// Location (ChestHeight x CollisionHeight above each), which sets WaterHeight; the move stays where it ended and the step ends.
// 469e's (UT's) backs the pawn out to the water line, changes its Velocity and swims the rest of the step with 469e's
// physSwimming. Swimming starts by the script's ChestZoneChange, which the port sends after the mode (DS9Climb.h runs the
// original's startSwimming there); this catches the other ways (a script that sets PHYS_Swimming during the move).
// DS9_469E_STARTSWIM=1 (or DS9_469E_SWIM=1): 469e's. DS9_SWIM_LOG=1 logs each call.
typedef void (DS9_CC *FStartSwimming)( APawn* This DS9_EDX, DS9_BYVAL(FVector) OldVelocity, FLOAT TimeTick, FLOAT Remaining, INT Iterations );
static void DS9StartSwimming( FStartSwimming Real, APawn* This DS9_EDX, DS9_BYVAL(FVector) OldVelocity, FLOAT TimeTick, FLOAT Remaining, INT Iterations )
{
	static INT Off = -1; if( Off<0 ) Off = (getenv( "DS9_469E_STARTSWIM" ) && atoi( getenv( "DS9_469E_STARTSWIM" ) )==1) || DS9SwimOff();
	const FClimbVars* C = ClimbVars(); const FSwimVars* V = SwimVars();
	const UBOOL Player = C && V && This && This->IsA( C->Class ) && This->XLevel;
	if( Player && DS9SwimLog() && Off ) fprintf( stderr, "DS9Swim: %.3f startSwimming (469e) at %.0f %.0f %.0f, remaining %.3f\n", This->Level ? This->Level->TimeSeconds : 0.f,
		This->Location.X, This->Location.Y, This->Location.Z, Remaining );
	if( !Player || Off ) { Real( This DS9_EDXA, OldVelocity, TimeTick, Remaining, Iterations ); return; }
	DS9StartSwimmingOrig( This );
}
#if DS9_WIN
static FStartSwimming GRealStartSwimming = NULL;
static void DS9_CC DS9WStartSwimming( APawn* This DS9_EDXP, FVector OldVelocity, FLOAT TimeTick, FLOAT Remaining, INT Iterations ) { DS9StartSwimming( GRealStartSwimming, This DS9_EDXA, OldVelocity, TimeTick, Remaining, Iterations ); }
__attribute__((constructor)) static void DS9StartSwimmingInit()
{
	GRealStartSwimming = (FStartSwimming)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?startSwimming@APawn@@QAEXVFVector@@MMH@Z" ), (void*)DS9WStartSwimming );
	if( !GRealStartSwimming ) fprintf( stderr, "DS9Walk: APawn::startSwimming not hooked\n" );
}
#else
extern "C" void DS9XStartSwimming( APawn* This, FVector* OldVelocity, FLOAT TimeTick, FLOAT Remaining, INT Iterations ) __asm__( "_ZN5APawn13startSwimmingE7FVectorffi" );
DS9_MAC_REPLACE( "_ZN5APawn13startSwimmingE7FVectorffi", DS9XStartSwimming )
extern "C" void DS9XStartSwimming( APawn* This, FVector* OldVelocity, FLOAT TimeTick, FLOAT Remaining, INT Iterations )
{ static FStartSwimming Real = (FStartSwimming)DS9Next( "_ZN5APawn13startSwimmingE7FVectorffi" ); DS9StartSwimming( Real, This, OldVelocity, TimeTick, Remaining, Iterations ); }
#endif
