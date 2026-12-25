/*=============================================================================
	DS9Native: experiment E2 of docs/GATE3_DESIGN.md, and the place the
	game's native code will live. Linked into the same preloaded library as DS9Layout.

	1. The game's indexed natives (105 that 469e does not have; the list is generated from the
	   merged sources into DS9Natives.inc by scripts/build-layout.sh). Until a native is
	   implemented here it has a generic stand-in that reads its parameters as the function's
	   declaration says, returns zero, and reports its first call (DS9_NATIVE_LOG=1).
	2. C++ classes for script classes of package Engine, registered from this library
	   (the experiment: does `Engine.u` bind a native class that 469e's own Engine library
	   does not contain?). They declare no C++ members: the game's variables are script
	   variables and are reached by name, so their layout stays the linker's.
=============================================================================*/
#include <stddef.h>   /* offsetof, which Engine.h uses without including it */
#include "Engine.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
#if !defined(_WIN32)
#include <strings.h>
#include <sys/mman.h>
#include <dlfcn.h>
#include <unistd.h>
#endif

// The vtable slot of a virtual member function, from a pointer to member (Itanium C++ ABI). x86-64 stores 1 + the vtable
// offset in the pointer; AArch64 stores the plain offset (its "is virtual" bit lives in the adjustment word).
#if defined(__aarch64__)
#define VSLOT(Ptr) ((*(size_t*)&(Ptr)) / sizeof(void*))
#else
#define VSLOT(Ptr) ((*(size_t*)&(Ptr) - 1) / sizeof(void*))
#endif
#include "DS9Platform.h"
#include "MacStaticModule.h"          // (macOS: the classes made for OldUnreal's static app; empty elsewhere)

// Replaces one vtable entry with Fn and returns the old one. The store goes through a volatile pointer: clang (the ARM64 build)
// knows a class's vtable symbol (_ZTV...) as constant data and drops a plain store into it, which left the GetFrame hook
// silently unset on Android while g++ (the x86-64 build) kept it.
static void* DS9SwapSlot( void** Table, size_t Slot, void* Fn )
{
	void* volatile* At = (void* volatile*)&Table[Slot];
	DS9MakeWritable( (void*)At, sizeof(void*) );
	void* Old = *At; *At = Fn; return Old;
}

const TCHAR* GPackage = TEXT("Engine");        // classes below register under package Engine (the symbol is local: see the version script)

static int GNativeLog = -1;
static int NativeLog() { if( GNativeLog<0 ) GNativeLog = getenv( "DS9_NATIVE_LOG" ) ? atoi( getenv( "DS9_NATIVE_LOG" ) ) : 0; return GNativeLog; }

/*-----------------------------------------------------------------------------
	Stand-ins for natives not implemented yet.
-----------------------------------------------------------------------------*/

#define MAX_NATIVE 4096
static UFunction* GStandIn[MAX_NATIVE];
static INT        GStandInCalls[MAX_NATIVE];

static void BringupOnce();
static void StandIn( UObject* Obj, INT N, FFrame& Stack, void* Result )
{
	BringupOnce();
	UFunction* F = GStandIn[N];
	if( !F )
	{
		for( TObjectIterator<UFunction> It; It; ++It ) if( It->iNative==N && (It->FunctionFlags & FUNC_Native) ) { F = *It; break; }
		if( !F ) appErrorf( TEXT("DS9Native: native %i has no function declaration"), N );
		GStandIn[N] = F;
		if( NativeLog() ) fprintf( stderr, "DS9Native: stand-in for native %d %ls.%ls\n", N, F->GetOuter()->GetName(), F->GetName() );
	}
	GStandInCalls[N]++;
	UProperty* Return = NULL;
	for( TFieldIterator<UProperty> It(F); It; ++It )
	{
		if( !(It->PropertyFlags & CPF_Parm) ) break;                       // parameters come first, then locals
		if( It->PropertyFlags & CPF_ReturnParm ) { Return = *It; continue; }
		if( It->PropertyFlags & CPF_OutParm ) { GPropAddr = NULL; Stack.Step( Stack.Object, NULL ); continue; }
		INT   Size = It->GetSize();
		BYTE* Buf  = (BYTE*)appAlloca( Size + 16 ); appMemzero( Buf, Size + 16 );
		Stack.Step( Stack.Object, Buf );
		It->DestroyValue( Buf );
	}
	if( *Stack.Code != EX_EndFunctionParms ) appErrorf( TEXT("DS9Native: native %i (%s): parameters do not end where the declaration says"), N, F->GetName() );
	Stack.Code++;
	if( (F->FunctionFlags & FUNC_Latent) && Obj && Obj->IsA( AActor::StaticClass() ) && Obj->GetStateFrame() )
	{
		// a latent function that finishes at once turns `loop: Play; Finish; goto loop` into a runaway loop:
		// the stand-in waits a quarter of a second, as Sleep does
		Obj->GetStateFrame()->LatentAction = EPOLL_Sleep; ((AActor*)Obj)->LatentFloat = 0.25f;
	}
	if( F->FunctionFlags & FUNC_Iterator )
	{
		// an iterator that yields nothing: skip the loop body (what a real iterator does when it runs out)
		INT wEndOffset = Stack.ReadWord();
		Stack.Code = &Stack.Node->Script( wEndOffset + 1 );
		return;
	}
	if( Return && Result && !(Return->PropertyFlags & CPF_NeedCtorLink) ) appMemzero( Result, Return->GetSize() );
}

struct FDS9Host : public UObject
{
	template<int N> void execStandIn( FFrame& Stack, RESULT_DECL ) { StandIn( this, N, Stack, Result ); }
};
#define DS9_NATIVE(n) static BYTE GDS9Reg##n = GRegisterNative( n, (Native)&FDS9Host::execStandIn<n> );
#include "DS9Natives.inc"
#undef DS9_NATIVE

/*-----------------------------------------------------------------------------
	Natives implemented for real. DS9_IMPLEMENTED(index) keeps the index out of the stand-in
	list (scripts/build-layout.sh reads these lines).

	Each says where its behaviour comes from: "Original (address)" = read from the game's
	Engine.dll; otherwise written from the declaration, in the way the engine's own iterators
	work, and still to be compared with the original.
	No stand-ins are left (2026-12-01: DS9Extras.h held the last six).
-----------------------------------------------------------------------------*/

// One iterator body for "every actor of the level that passes a test". Test may use A (the candidate) and This.
#define DS9_ACTOR_ITERATOR(Test) \
	AActor* This = (AActor*)this; ULevel* XLevel = This->XLevel; INT iActor = 0; \
	PRE_ITERATOR; \
		*OutActor = NULL; \
		while( XLevel && iActor<XLevel->Actors.Num() && *OutActor==NULL ) \
		{ AActor* A = XLevel->Actors(iActor++); if( A && !A->bDeleteMe && (!BaseClass || A->IsA(BaseClass)) && (Test) ) *OutActor = A; } \
		if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; } \
	POST_ITERATOR;

/*-----------------------------------------------------------------------------
	The path nodes near a place, nearest first: the original's ULevel::GetClosestPathNodeList (Engine.dll 0x10409070, a
	virtual the game added; its only users are the iterators RadiusPathNodes 0x1037b010 and RadiusVisiblePathNodes
	0x1037b3d0, which look at the first eight entries). The level keeps eight lists (ULevel+0x184, 0x2c bytes each: the place
	it was made for, the place last asked, the radius, the time last used, TArray of { distance, stale, node }):
	  * the first list with entries made within 250 units of Loc is taken: asked within 50 units of its last place, Loc
	    becomes that place; else the place moves to Loc and every entry is marked stale. A radius no larger than the list's
	    returns the list as it is (nodes further than the radius stay in it); a larger one adds the level's navigation points
	    within the radius (Level.NavigationPointList, distance < radius), each inserted before the first entry further away,
	    one already listed being given its new distance in place (only when it comes before that point: else it is listed
	    twice, as in the original);
	  * else a new list replaces the least recently used list with entries that is not near (the first one when none is:
	    as empty lists are never chosen, the original only ever uses its first list), built the same way;
	  * then the time is noted, and when the place moved the stale entries get their distance anew and the list is sorted
	    with appQsort by (INT)(a - b), so entries less than a unit apart count as equal.
	469e's ULevel has no such lists: they are kept here, cleared when a level's LevelInfo is loaded (maps and saved games)
	and when a map's GameInfo is spawned; an entry whose node is no longer the object of its index is dropped first.
	DS9_469E_PATHNODES=1: the port's earlier iterators (every navigation point in actor order; a list of its own).
-----------------------------------------------------------------------------*/
struct FDS9PathNodeEntry { FLOAT Dist; INT Stale; ANavigationPoint* Node; INT Index; };
struct FDS9PathNodeList { FVector Made, Last; FLOAT Radius, Time; TArray<FDS9PathNodeEntry> List; };
struct FDS9PathNodeLists { ULevel* Level; FDS9PathNodeList L[8]; };
static FDS9PathNodeLists GDS9PathNodeLists[4];
static UBOOL DS9PathNodesOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_PATHNODES" ) && atoi( getenv( "DS9_469E_PATHNODES" ) )==1; return O; }
static void DS9PathNodeListsClear()
{
	for( INT k=0; k<4; k++ ) { GDS9PathNodeLists[k].Level = NULL; for( INT i=0; i<8; i++ ) { GDS9PathNodeLists[k].L[i].List.Empty(); GDS9PathNodeLists[k].L[i].Radius = GDS9PathNodeLists[k].L[i].Time = 0.f; GDS9PathNodeLists[k].L[i].Made = GDS9PathNodeLists[k].L[i].Last = FVector( 0, 0, 0 ); } }
}
static INT DS9PathNodeCompare( const void* A, const void* B ) { return (INT)( ((FDS9PathNodeEntry*)A)->Dist - ((FDS9PathNodeEntry*)B)->Dist ); }   // the original's (0x10409040): truncated
static TArray<FDS9PathNodeEntry>* DS9ClosestPathNodeList( ULevel* Level, FVector Loc, FLOAT Radius )
{
	FDS9PathNodeLists* Lists = NULL;
	for( INT k=0; k<4 && !Lists; k++ ) if( GDS9PathNodeLists[k].Level==Level ) Lists = &GDS9PathNodeLists[k];
	for( INT k=0; k<4 && !Lists; k++ ) if( !GDS9PathNodeLists[k].Level ) { Lists = &GDS9PathNodeLists[k]; Lists->Level = Level; }
	if( !Lists ) { DS9PathNodeListsClear(); Lists = &GDS9PathNodeLists[0]; Lists->Level = Level; }
	// entries whose node is gone (a level unloaded under them) are dropped
	for( INT i=0; i<8; i++ ) for( INT j=Lists->L[i].List.Num()-1; j>=0; j-- )
	{
		FDS9PathNodeEntry& E = Lists->L[i].List(j);
		if( UObject::GetIndexedObject( E.Index )!=(UObject*)E.Node || !E.Node->IsA( ANavigationPoint::StaticClass() ) ) Lists->L[i].List.Remove( j );
	}
	FLOAT Best = 9999999.f; INT Pick = 0, Found = -1;
	for( INT i=0; i<8 && Found<0; i++ )
	{
		FDS9PathNodeList& C = Lists->L[i];
		if( C.List.Num()<1 ) continue;
		if( (C.Made - Loc).SizeSquared()<62500.f ) Found = i;
		else if( C.Time<Best ) { Best = C.Time; Pick = i; }
	}
	UBOOL Update = 0, Moved = 0; FDS9PathNodeList* C;
	if( Found>=0 )
	{
		C = &Lists->L[Found];
		if( (C->Last - Loc).SizeSquared()<=2500.f ) Loc = C->Last;
		else { C->Last = Loc; Moved = 1; for( INT j=0; j<C->List.Num(); j++ ) C->List(j).Stale = 1; }
		if( !(C->Radius<Radius) ) goto Done;
		Update = 1;
	}
	else
	{
		C = &Lists->L[Pick]; C->List.Empty(); C->Made = Loc;
	}
	C->Last = Loc; C->Radius = Radius;
	{
		const FLOAT R2 = Radius * Radius;
		for( ANavigationPoint* N = Level->GetLevelInfo()->NavigationPointList; N; N = N->nextNavigationPoint )
		{
			const FLOAT D2 = (Loc - N->Location).SizeSquared();
			if( !(D2<R2) ) continue;
			const FLOAT D = appSqrt( D2 ); INT j = 0; UBOOL Had = 0;
			for( ; j<C->List.Num(); j++ )
			{
				if( Update && C->List(j).Node==N ) { C->List(j).Dist = D; C->List(j).Stale = 0; Had = 1; break; }
				if( D<C->List(j).Dist ) break;
			}
			if( Had ) continue;
			C->List.Insert( j ); C->List(j).Dist = D; C->List(j).Node = N; C->List(j).Stale = 0; C->List(j).Index = N->GetIndex();
		}
	}
Done:
	C->Time = Level->TimeSeconds.GetFloat();
	if( Moved )
	{
		for( INT j=0; j<C->List.Num(); j++ ) if( C->List(j).Stale ) C->List(j).Dist = appSqrt( (Loc - C->List(j).Node->Location).SizeSquared() );
		appQsort( &C->List(0), C->List.Num(), sizeof(FDS9PathNodeEntry), DS9PathNodeCompare );
	}
	return &C->List;
}

// Engine functions that take an FVector by value cannot be called through the SDK's declarations from a mod build (the
// engine passes a pointer to a copy; see C3DGetFrame below). They are called through a pointer of the real shape.
static FPointRegion ModelPointRegion( UModel* Model, AZoneInfo* Zone, const FVector& Location )
{
	typedef FPointRegion (UModel::*FMember)( AZoneInfo*, FVector ) const;
	typedef FPointRegion (*FReal)( const UModel*, AZoneInfo*, FVector* );
	FMember Member = &UModel::PointRegion; FVector Copy = Location;
#if DS9_WIN
	return (Model->*Member)( Zone, Copy );
#else
	return ((FReal)(*(void**)&Member))( Model, Zone, &Copy );
#endif
}

static UBOOL ModelFastLineCheck( UModel* Model, FVector End, FVector Start )      // 1: nothing of the BSP between
{
	typedef BYTE (UModel::*FMember)( FVector, FVector ); typedef BYTE (*FReal)( UModel*, FVector*, FVector* ); FMember M = &UModel::FastLineCheck;
#if DS9_WIN
	return (Model->*M)( End, Start )!=0;
#else
	return ((FReal)(*(void**)&M))( Model, &End, &Start )!=0;
#endif
}

// FCoords arithmetic in floats, as the engine's inline operators do it (UnMath.h), without the SDK's FVector members:
// those that return an FVector by value are imported from Core and are not safe to call from a mod build.
struct FDS9Coords { FLOAT O[3], X[3], Y[3], Z[3]; };
static FDS9Coords DS9UnitCoords() { FDS9Coords C = { { 0, 0, 0 }, { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }; return C; }
static inline FLOAT DS9Dot( const FLOAT* A, const FLOAT* B ) { return A[0]*B[0] + A[1]*B[1] + A[2]*B[2]; }
static void DS9Transform( FDS9Coords& C, const FDS9Coords& T )            // FCoords::operator*=
{
	FLOAT* V[4] = { C.O, C.X, C.Y, C.Z };
	for( INT k=0; k<4; k++ )
	{
		FLOAT In[3] = { V[k][0], V[k][1], V[k][2] };
		if( k==0 ) for( INT i=0; i<3; i++ ) In[i] -= T.O[i];
		V[k][0] = DS9Dot( In, T.X ); V[k][1] = DS9Dot( In, T.Y ); V[k][2] = DS9Dot( In, T.Z );
	}
}
static void DS9Unrotate( FDS9Coords& C, INT Pitch, INT Yaw, INT Roll )     // FCoords::operator/=( FRotator ): roll, pitch, yaw
{
	FLOAT S, Co;
	S = GMath.SinTab( Roll ); Co = GMath.CosTab( Roll );
	{ FDS9Coords T = { { 0, 0, 0 }, { 1, 0, 0 }, { 0, Co, S }, { 0, -S, Co } }; DS9Transform( C, T ); }
	S = GMath.SinTab( Pitch ); Co = GMath.CosTab( Pitch );
	{ FDS9Coords T = { { 0, 0, 0 }, { Co, 0, -S }, { 0, 1, 0 }, { S, 0, Co } }; DS9Transform( C, T ); }
	S = GMath.SinTab( Yaw ); Co = GMath.CosTab( Yaw );
	{ FDS9Coords T = { { 0, 0, 0 }, { Co, -S, 0 }, { S, Co, 0 }, { 0, 0, 1 } }; DS9Transform( C, T ); }
}
static void DS9OrthoRotation( const FDS9Coords& C, INT* Rot )              // FCoords::OrthoRotation
{
	Rot[0] = (INT)(appAtan2( C.X[2], appSqrt( Square( C.X[0] ) + Square( C.X[1] ) ) ) * 32768.f / PI);
	Rot[1] = (INT)(appAtan2( C.X[1], C.X[0] ) * 32768.f / PI); Rot[2] = 0;
	FDS9Coords S = DS9UnitCoords(); DS9Unrotate( S, Rot[0], Rot[1], 0 );
	Rot[2] = (INT)(appAtan2( DS9Dot( C.Z, S.Y ), DS9Dot( C.Y, S.Y ) ) * 32768.f / PI);
}

class UC3DData; static UC3DData* C3DDataOf( UObject* Mesh );
struct FDS9Natives : public UObject
{
	// native(292) static final operator(16) rotator * ( rotator A, rotator B );
	// Original (Core.dll execMultiply_RotatorRotator, 0x10101aa0): OrthoRotation( GMath.UnitCoords / B / A ): operator/ with
	// B first (0x10139671), then A's roll, pitch and yaw applied by hand without the zero checks of operator/ (the same
	// result). So B turns in A's own frame: the third-person camera's ViewRotation * (FocusPitch, 0, 0) looks down whatever
	// the yaw. (Until 2026-11-27 the port applied A first: the pitch then turned about the world's Y axis, and the camera
	// looked up at most yaws.)
	void execMultiply_RotatorRotator( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ROTATOR(A); P_GET_ROTATOR(B); P_FINISH;
		FDS9Coords C = DS9UnitCoords(); DS9Unrotate( C, B.Pitch, B.Yaw, B.Roll ); DS9Unrotate( C, A.Pitch, A.Yaw, A.Roll );
		INT R[3]; DS9OrthoRotation( C, R ); *(FRotator*)Result = FRotator( R[0], R[1], R[2] );
	}
	// rotator * float (287), float * rotator (288), rotator / float (289), *= (290), /= (291). Original (Core.dll 0x10139420,
	// 0x10139510, 0x101399b0, 0x10139aa0, 0x10139bb0): each component is fild x float on the x87 stack, then MSVCRT's _ftol,
	// which truncates; the divisions multiply by 1.0 / B (a double). 469e's round to nearest (its UnMath.h's FRotator operator*
	// uses appRound): RotationRate * DeltaTime and the like came out up to a unit larger. Computed here in double (the x87's
	// default 53-bit precision on Windows); out of range or NaN gives 0x80000000 as _ftol does. DS9_469E_ROTSCALE=1: 469e's.
	static INT Ftol( DOUBLE X ) { return (X==X && X<2147483648.0 && X>-2147483649.0) ? (INT)X : (INT)0x80000000; }
	static FRotator RotScale( const FRotator& A, DOUBLE S )
	{
		const FRotator R( Ftol( A.Pitch * S ), Ftol( A.Yaw * S ), Ftol( A.Roll * S ) );
		static INT Log = -1, Calls = 0, Diff = 0; if( Log<0 ) Log = getenv( "DS9_ROTSCALE_LOG" ) ? 1 : 0;   // DS9_ROTSCALE_LOG=1: where 469e's rounding differs
		if( Log && !(++Calls & 1023) ) fprintf( stderr, "DS9RotScale: %d calls, %d differ from 469e's\n", Calls, Diff );
		if( Log && (R.Pitch!=appRound( A.Pitch * (FLOAT)S ) || R.Yaw!=appRound( A.Yaw * (FLOAT)S ) || R.Roll!=appRound( A.Roll * (FLOAT)S )) )
			Diff++, fprintf( stderr, "DS9RotScale: (%d %d %d) x %.6f = (%d %d %d), 469e's (%d %d %d)\n", A.Pitch, A.Yaw, A.Roll, S, R.Pitch, R.Yaw, R.Roll,
				appRound( A.Pitch * (FLOAT)S ), appRound( A.Yaw * (FLOAT)S ), appRound( A.Roll * (FLOAT)S ) );
		return R;
	}
	void execMultiply_RotatorFloat( FFrame& Stack, RESULT_DECL ) { P_GET_ROTATOR(A); P_GET_FLOAT(B); P_FINISH; *(FRotator*)Result = RotScale( A, B ); }
	void execMultiply_FloatRotator( FFrame& Stack, RESULT_DECL ) { P_GET_FLOAT(A); P_GET_ROTATOR(B); P_FINISH; *(FRotator*)Result = RotScale( B, A ); }
	void execDivide_RotatorFloat( FFrame& Stack, RESULT_DECL ) { P_GET_ROTATOR(A); P_GET_FLOAT(B); P_FINISH; *(FRotator*)Result = RotScale( A, 1.0 / (DOUBLE)B ); }
	void execMultiplyEqual_RotatorFloat( FFrame& Stack, RESULT_DECL ) { P_GET_ROTATOR_REF(A); P_GET_FLOAT(B); P_FINISH; *(FRotator*)Result = (*A = RotScale( *A, B )); }
	void execDivideEqual_RotatorFloat( FFrame& Stack, RESULT_DECL ) { P_GET_ROTATOR_REF(A); P_GET_FLOAT(B); P_FINISH; *(FRotator*)Result = (*A = RotScale( *A, 1.0 / (DOUBLE)B )); }
	// native(550) static final function SetFlags( int A );  native(551) static final function ClearFlags( int A );
	// Original (Core.dll 0x1012e700, 0x1012e7b0): ObjectFlags |= A, ObjectFlags &= ~A. 469e has its colour operators
	// (color * float, color + color) at these indices, which read other arguments: the game's only call, Actor.ScriptDebug
	// (the console's StartScriptDebug), ran them. Flag 128 is the original's script trace (its interpreter logs the object's
	// state changes, events and function calls, "** [-.--][%d] STATE: ..."), in 469e RF_WindowInit: it is kept out of
	// 469e's flags here, and the trace itself is not ported (a developer tool).
	void execSetFlags( FFrame& Stack, RESULT_DECL ) { P_GET_INT(A); P_FINISH; SetFlags( (DWORD)A & ~(DWORD)0x80 ); }
	void execClearFlags( FFrame& Stack, RESULT_DECL ) { P_GET_INT(A); P_FINISH; ClearFlags( (DWORD)A & ~(DWORD)0x80 ); }
	// native(228) static final function float VSize2D( vector A );
	void execVSize2D( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(A); P_FINISH;
		*(FLOAT*)Result = appSqrt( A.X*A.X + A.Y*A.Y );
	}
	// native(602) final function GetRegion( vector Pos, out PointRegion Region );
	void execGetRegion( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Pos); P_GET_STRUCT_REF(FPointRegion,Region); P_FINISH;
		AActor* This = (AActor*)this;
		if( This->XLevel && This->XLevel->Model ) *Region = ModelPointRegion( This->XLevel->Model, This->Level, Pos );
	}
	// native(413) final function bool C3DUsesC3DMesh();      (true for a mesh of the C3DMesh class; declared further down)
	void execC3DUsesC3DMesh( FFrame& Stack, RESULT_DECL );
	// native(906) final function string GetMapTitle();
	// Original (0x1037384e): LevelInfo.LevelName (original offset 0x830), which the map load sets (DS9Document.h).
	void execGetMapTitle( FFrame& Stack, RESULT_DECL );
	// native(353) final iterator function AllPawns( class<actor> BaseClass, out actor Actor, optional name MatchTag );
	// Original (0x1037b8xx): walks Level.PawnList by nextPawn; BaseClass defaults to Actor; MatchTag compares Tag.
	void execAllPawns( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_NAME_OPTX(MatchTag,NAME_None); P_FINISH;
		AActor* This = (AActor*)this; APawn* P = This->Level ? This->Level->PawnList : NULL;
		PRE_ITERATOR;
			*OutActor = NULL;
			for( ; P && *OutActor==NULL; P=P->nextPawn )
				if( (!BaseClass || P->IsA(BaseClass)) && (MatchTag==NAME_None || P->Tag==MatchTag) ) *OutActor = P;
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
	// native(354) final iterator function RadiusPawns( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
	// Original (0x1037bcxx): the pawn list again; a pawn passes when |Location - Loc|^2 < (Radius + its CollisionRadius)^2.
	void execRadiusPawns( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_FLOAT(Radius); P_GET_VECTOR_OPTX(Loc,((AActor*)this)->Location); P_FINISH;
		AActor* This = (AActor*)this; APawn* P = This->Level ? This->Level->PawnList : NULL;
		PRE_ITERATOR;
			*OutActor = NULL;
			for( ; P && *OutActor==NULL; P=P->nextPawn )
				if( (!BaseClass || P->IsA(BaseClass)) && (P->Location-Loc).SizeSquared() < Square(Radius+P->CollisionRadius) ) *OutActor = P;
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
	// native(350) final iterator function ListActors( class<actor> BaseClass, out actor Actor, out ActorListEntry ListEntry, actor inActor );
	// native(351) final iterator function EnemyActors( class<actor> BaseClass, out actor Actor, out EnemyListEntry ListEntry, actor inActor );
	// Original (0x10450axx, 0x10450dxx): BaseClass is not used. Actor is set to inActor, and ListEntry receives a COPY of each
	// element of inActor's ActorList (EnemyList) in turn: every element, empty ones included, all but the last of the array
	// (the original copies the last one too and then leaves without running the body for it).
	void ListIterator( FFrame& Stack, const TCHAR* ListName )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor);
		BYTE Temp[64]; appMemzero( Temp, sizeof Temp ); GPropAddr = NULL; Stack.Step( Stack.Object, Temp ); BYTE* Entry = GPropAddr ? GPropAddr : Temp;
		P_GET_ACTOR(InActor); P_FINISH;
		// FindField once per class, list and level (it was once per call: a few percent of a busy frame)
		struct FListCache { ULevel* Level; UClass* Class; const TCHAR* Name; UProperty* Prop; };
		static FListCache Cache[8]; static INT Next = 0; UProperty* List = NULL;
		if( InActor )
		{
			INT k = 0; for( ; k<8; k++ ) if( Cache[k].Level==InActor->XLevel && Cache[k].Class==InActor->GetClass() && Cache[k].Name==ListName ) break;
			if( k<8 ) List = Cache[k].Prop;
			else { List = FindField<UProperty>( InActor->GetClass(), ListName ); FListCache& E = Cache[Next++ & 7]; E.Level = InActor->XLevel; E.Class = InActor->GetClass(); E.Name = ListName; E.Prop = List; }
		}
		INT Count = List ? List->ArrayDim - 1 : 0, Size = List ? List->ElementSize : 0, i = 0;
		PRE_ITERATOR;
			if( i>=Count ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
			*OutActor = InActor;
			appMemcpy( Entry, (BYTE*)InActor + List->Offset + i*Size, Min<INT>( Size, sizeof Temp ) ); i++;
		POST_ITERATOR;
	}
	void execListActors( FFrame& Stack, RESULT_DECL ) { ListIterator( Stack, TEXT("ActorList") ); }
	void execEnemyActors( FFrame& Stack, RESULT_DECL ) { ListIterator( Stack, TEXT("EnemyList") ); }
	// native(355) final iterator function AllPathNodes( class<actor> BaseClass, out actor Actor, optional name MatchTag );
	void execAllPathNodes( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_NAME_OPTX(MatchTag,NAME_None); P_FINISH;
		DS9_ACTOR_ITERATOR( A->IsA(ANavigationPoint::StaticClass()) && (MatchTag==NAME_None || A->Tag==MatchTag) )
	}
	// native(356) final iterator function RadiusPathNodes( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
	void execRadiusPathNodes( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_FLOAT(Radius); P_GET_VECTOR_OPTX(Loc,((AActor*)this)->Location); P_FINISH;
		if( DS9PathNodesOff() ) { DS9_ACTOR_ITERATOR( A->IsA(ANavigationPoint::StaticClass()) && (A->Location-Loc).SizeSquared() < Square(Radius) ) return; }
		// Original (0x1037b010): of the first eight of GetClosestPathNodeList( Loc, Radius ), those of BaseClass whose listed
		// distance is at most Radius, in the list's order; the list is taken once, the count of eight each time.
		AActor* This = (AActor*)this; TArray<FDS9PathNodeEntry>* L = This->XLevel ? DS9ClosestPathNodeList( This->XLevel, Loc, Radius ) : NULL; INT i = 0;
		PRE_ITERATOR;
			*OutActor = NULL;
			const INT Count = L ? Min( L->Num(), 8 ) : 0;
			for( ; i<Count && *OutActor==NULL; i++ )
			{
				FDS9PathNodeEntry& E = (*L)(i);
				if( (!BaseClass || E.Node->IsA( BaseClass )) && E.Dist<=Radius ) *OutActor = E.Node;
			}
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
};
#define DS9_IMPLEMENTED(n,func) static BYTE GDS9Impl##n = GRegisterNative( n, (Native)&FDS9Natives::func );
DS9_IMPLEMENTED(228,execVSize2D)
DS9_IMPLEMENTED(292,execMultiply_RotatorRotator)
// over 469e's colour operators (GRegisterNative would stop the engine: "Duplicate native registered")
__attribute__((constructor)) static void DS9FlagNativesInit() { GNatives[550] = (Native)&FDS9Natives::execSetFlags; GNatives[551] = (Native)&FDS9Natives::execClearFlags; }
// over 469e's rotator scaling (it rounds; the original truncates)
__attribute__((constructor)) static void DS9RotScaleInit()
{
	if( getenv( "DS9_469E_ROTSCALE" ) && atoi( getenv( "DS9_469E_ROTSCALE" ) )==1 ) return;
	GNatives[287] = (Native)&FDS9Natives::execMultiply_RotatorFloat; GNatives[288] = (Native)&FDS9Natives::execMultiply_FloatRotator;
	GNatives[289] = (Native)&FDS9Natives::execDivide_RotatorFloat; GNatives[290] = (Native)&FDS9Natives::execMultiplyEqual_RotatorFloat;
	GNatives[291] = (Native)&FDS9Natives::execDivideEqual_RotatorFloat;
}
DS9_IMPLEMENTED(602,execGetRegion)
DS9_IMPLEMENTED(413,execC3DUsesC3DMesh)
DS9_IMPLEMENTED(906,execGetMapTitle)
DS9_IMPLEMENTED(350,execListActors)
DS9_IMPLEMENTED(351,execEnemyActors)
DS9_IMPLEMENTED(353,execAllPawns)
DS9_IMPLEMENTED(354,execRadiusPawns)
DS9_IMPLEMENTED(355,execAllPathNodes)
DS9_IMPLEMENTED(356,execRadiusPathNodes)

/*-----------------------------------------------------------------------------
	Bring-up aid (DS9_BRINGUP=1, off otherwise): FinishAnim, MoveTo and MoveToward always
	take at least one tick.

	The game's AI state code is built from `play; FinishAnim(); MoveToward(); goto ...` loops
	that rely on animations and movement taking time. Until the C3D animation natives and the
	game's physics modes exist here, the engine's own FinishAnim and MoveToward return at once
	for these actors and the loops trip the engine's runaway-loop guard, which is fatal. With
	the aid, a call that set no latent action waits for the next tick instead, so the rest of
	a level can be brought up. It changes timing by one tick where the original returns at
	once, which is why it is not the default.
-----------------------------------------------------------------------------*/

static Native GOrigLatent[3]; static const INT GLatentIndex[3] = { 261, 500, 502 };
struct FDS9Bringup : public UObject
{
	void Yielding( INT Which, FFrame& Stack, RESULT_DECL )
	{
		(this->*GOrigLatent[Which])( Stack, Result );
		FStateFrame* Frame = GetStateFrame();
		if( Frame && !Frame->LatentAction && IsA( AActor::StaticClass() ) ) { Frame->LatentAction = EPOLL_Sleep; ((AActor*)this)->LatentFloat = 0.f; }
	}
	void execFinishAnim( FFrame& Stack, RESULT_DECL ) { Yielding( 0, Stack, Result ); }
	void execMoveTo( FFrame& Stack, RESULT_DECL )     { Yielding( 1, Stack, Result ); }
	void execMoveToward( FFrame& Stack, RESULT_DECL ) { Yielding( 2, Stack, Result ); }
};
// Called from the first stand-in or native that runs (the engine's natives are registered by then).
static void BringupOnce()
{
	static int Done = 0; if( Done++ ) return;
	if( !getenv( "DS9_BRINGUP" ) || !atoi( getenv( "DS9_BRINGUP" ) ) ) return;
	static const Native Wrap[3] = { (Native)&FDS9Bringup::execFinishAnim, (Native)&FDS9Bringup::execMoveTo, (Native)&FDS9Bringup::execMoveToward };
	for( int i=0; i<3; i++ ) { GOrigLatent[i] = GNatives[GLatentIndex[i]]; GNatives[GLatentIndex[i]] = Wrap[i]; }
	fprintf( stderr, "DS9Native: bring-up aid on: FinishAnim, MoveTo and MoveToward wait at least one tick\n" );
}

/*-----------------------------------------------------------------------------
	Classes of package Engine implemented here.
-----------------------------------------------------------------------------*/

static void Constructed( const char* Name, int& Count ) { if( !Count++ && NativeLog() ) fprintf( stderr, "DS9Native: first %s constructed by this library\n", Name ); }

// CTVE_Engine: abstract base of the game's helper actors (script: `expands Actor abstract native`).
class ACTVE_Engine : public AActor
{
	DECLARE_CLASS(ACTVE_Engine,AActor,CLASS_Abstract,Engine)
	ACTVE_Engine() { static int n = 0; Constructed( "CTVE_Engine", n ); }
};
IMPLEMENT_CLASS(ACTVE_Engine);
MAC_MODULE_CLASS(ACTVE_Engine);

// CTVE_RenderConstraint: a native class below another native class of this library.
class ACTVE_RenderConstraint : public ACTVE_Engine
{
	DECLARE_CLASS(ACTVE_RenderConstraint,ACTVE_Engine,0,Engine)
	ACTVE_RenderConstraint() { static int n = 0; Constructed( "CTVE_RenderConstraint", n ); }
};
IMPLEMENT_CLASS(ACTVE_RenderConstraint);
MAC_MODULE_CLASS(ACTVE_RenderConstraint);

// Not possible: a C++ class whose script superclass has no C++ class (CTVE_Weather expands Effects, a script-only class).
// The compiler insists that the C++ superclass is the script superclass ("superclass must be Engine.Actor, not
// Engine.Effects"), so every class between a native class and the engine's own classes needs a C++ class as well.

/*-----------------------------------------------------------------------------
	C3DData: the game's C3D block of one mesh, carried verbatim.

	tools/convert_pkg.py puts the block the game stores inside a mesh into an object of this
	class with the mesh's name and outer. The layout of the block is the schema the Python
	decoder uses (tools/c3d_schema.json, derived from the game's serializer); C3DSchema.inc is
	generated from it by scripts/build-layout.sh, and the reader below interprets it.
	`ucc Engine.DS9C3DCheck <Package>` prints a digest of every block as this reader sees it;
	tools/c3d_digest.py prints the same from the Python decoder, and the two must agree.
-----------------------------------------------------------------------------*/

enum { C3DF_Scalar, C3DF_String, C3DF_Struct, C3DF_Array, C3DF_ArrayMaybe, C3DF_TArray };
struct FC3DField { BYTE Kind; INT Size; INT Type; };       // Type: index of the record type, or -1 for a 4-byte builtin
struct FC3DType  { const char* Name; INT First, Num; };
#include "C3DSchema.inc"                                   // GC3DFields[], GC3DTypes[], C3DT_<NAME> indices

// A visitor walks a block in schema order. The digest (FNV-1a, 64 bit) covers scalars, strings with their length, and
// array counts; the two ints after an array count, which the game writes and no reader uses, are left out.
struct FC3DWalk
{
	const BYTE* P; const BYTE* End; QWORD Hash; INT Records; UBOOL Bad;
	FC3DWalk( const BYTE* InP, INT Len ) : P(InP), End(InP+Len), Hash(0xcbf29ce484222325ULL), Records(0), Bad(0) {}
	void Mix( const BYTE* B, INT N ) { for( INT i=0; i<N; i++ ) { Hash ^= B[i]; Hash *= 0x100000001b3ULL; } }
	const BYTE* Take( INT N ) { if( Bad || N<0 || P+N>End ) { Bad = 1; return NULL; } const BYTE* B = P; P += N; return B; }
	void Array( INT Type )
	{
		const BYTE* C = Take( 12 ); if( !C ) return;
		INT Count = *(INT*)C; Mix( C, 4 );
		if( Count<0 || Count>10000000 ) { Bad = 1; return; }
		if( Type<0 ) { const BYTE* B = Take( Count*4 ); if( B ) Mix( B, Count*4 ); return; }
		for( INT i=0; i<Count && !Bad; i++ ) Record( Type );
	}
	void Record( INT Type )
	{
		Records++;
		const FC3DType& T = GC3DTypes[Type];
		for( INT f=T.First; f<T.First+T.Num && !Bad; f++ )
		{
			const FC3DField& F = GC3DFields[f];
			switch( F.Kind )
			{
				case C3DF_Scalar: { const BYTE* B = Take( F.Size ); if( B ) Mix( B, F.Size ); break; }
				case C3DF_String: { const BYTE* L = Take( 2 ); if( !L ) break; INT N = *(_WORD*)L; Mix( L, 2 ); const BYTE* B = Take( N ); if( B ) Mix( B, N ); break; }
				case C3DF_Struct: Record( F.Type ); break;
				case C3DF_TArray: Take( 4 ); Array( F.Type ); break;
				case C3DF_Array:  Array( F.Type ); break;
				case C3DF_ArrayMaybe:                    // an array whose element layout was never seen non-empty
					if( F.Type==-2 ) { const BYTE* C = Take( 12 ); if( C ) { Mix( C, 4 ); if( *(INT*)C ) Bad = 1; } }
					else Array( F.Type );
					break;
			}
		}
	}
};

// The parsed block: records with one value per schema field. Scalars and strings point into the block. An array of a
// "flat" type (scalars only, also through nested structs: vectors, keys, matrices) is not split into records: P points
// at the first element and Stride is the element size.
struct FC3DRec;
struct FC3DVal { const BYTE* P; INT N; INT Stride; FC3DRec* Recs; };       // N: string length or element count
struct FC3DRec { INT Type; FC3DVal* F; };

static INT C3DFlatSize( INT Type )          // bytes of a record made of scalars only, 0 otherwise
{
	static INT Cache[64]; static UBOOL Init = 0;
	if( !Init ) { for( INT i=0; i<64; i++ ) Cache[i] = -1; Init = 1; }
	if( Cache[Type]>=0 ) return Cache[Type];
	INT Size = 0; const FC3DType& T = GC3DTypes[Type];
	for( INT f=T.First; f<T.First+T.Num; f++ )
	{
		const FC3DField& F = GC3DFields[f];
		if( F.Kind==C3DF_Scalar ) Size += F.Size;
		else if( F.Kind==C3DF_Struct && C3DFlatSize( F.Type ) ) Size += C3DFlatSize( F.Type );
		else { Size = 0; break; }
	}
	return Cache[Type] = Size;
}

struct FC3DParser
{
	const BYTE* P; const BYTE* End; UBOOL Bad; TArray<void*>& Blocks;
	FC3DParser( const BYTE* InP, INT Len, TArray<void*>& InBlocks ) : P(InP), End(InP+Len), Bad(0), Blocks(InBlocks) {}
	void* Alloc( INT Bytes ) { void* M = appMalloc( Max( Bytes, 1 ), TEXT("C3D") ); appMemzero( M, Max( Bytes, 1 ) ); Blocks.AddItem( M ); return M; }
	const BYTE* Take( INT N ) { if( Bad || N<0 || P+N>End ) { Bad = 1; return NULL; } const BYTE* B = P; P += N; return B; }
	void Array( FC3DVal& V, INT Type )
	{
		const BYTE* C = Take( 12 ); if( !C ) return;
		V.N = *(INT*)C; if( V.N<0 || V.N>10000000 ) { Bad = 1; V.N = 0; return; }
		INT Flat = Type<0 ? 4 : (Type>=0 ? C3DFlatSize( Type ) : 0);
		if( Flat ) { V.Stride = Flat; V.P = Take( V.N*Flat ); if( !V.P ) V.N = 0; return; }
		V.Recs = (FC3DRec*)Alloc( sizeof(FC3DRec)*V.N );
		for( INT i=0; i<V.N && !Bad; i++ ) Record( V.Recs[i], Type );
	}
	void Record( FC3DRec& R, INT Type )
	{
		const FC3DType& T = GC3DTypes[Type]; R.Type = Type; R.F = (FC3DVal*)Alloc( sizeof(FC3DVal)*T.Num );
		for( INT i=0; i<T.Num && !Bad; i++ )
		{
			const FC3DField& F = GC3DFields[T.First+i]; FC3DVal& V = R.F[i];
			switch( F.Kind )
			{
				case C3DF_Scalar: V.P = Take( F.Size ); V.N = F.Size; break;
				case C3DF_String: { const BYTE* L = Take( 2 ); if( L ) { V.N = *(_WORD*)L; V.P = Take( V.N ); } break; }
				case C3DF_Struct:
					if( C3DFlatSize( F.Type ) ) { V.Stride = C3DFlatSize( F.Type ); V.N = 1; V.P = Take( V.Stride ); }
					else { V.N = 1; V.Recs = (FC3DRec*)Alloc( sizeof(FC3DRec) ); Record( V.Recs[0], F.Type ); }
					break;
				case C3DF_TArray: Take( 4 ); Array( V, F.Type ); break;
				case C3DF_Array:  Array( V, F.Type ); break;
				case C3DF_ArrayMaybe:
					if( F.Type==-2 ) { const BYTE* C = Take( 12 ); if( C && *(INT*)C ) Bad = 1; }
					else Array( V, F.Type );
					break;
			}
		}
	}
};

#include "C3DEval.h"                                       // UC3DData and the evaluation of a pose
IMPLEMENT_CLASS(UC3DData);
MAC_MODULE_CLASS(UC3DData);

// Vertex positions (C3D axes, 3 doubles each, NumVerts of Mesh) for animation Anim of Source at Time seconds; Anim<0 gives
// matrix2 alone. Which kind of animation plays is the original's rule for an actor whose AnimType is 0, "auto", as every
// actor's is (C3DGetAnimState, Engine.dll 0x10329e..: FUN_104a0980 counts the vertex keys of that animation in the mesh
// that holds it): the vertex animation if it has vertex keys, the skeleton otherwise. The meshes animations are borrowed
// from (shared.Male, shared.Female) have no vertex keys, so in practice: an own animation with vertex keys.
// Checked against the original for both kinds on the same mesh (PAWNAI.AdRoss: BaseReference, and Idle1 of shared.Male).
static void C3DPose( UC3DData* Mesh, UC3DData* Source, INT Anim, DOUBLE Time, DOUBLE* Out )
{
	if( !Source ) Source = Mesh;
	if( Source==Mesh && Mesh->VertexKeys( Anim ) ) { C3DVertexAnim( Mesh, Anim, Time, Out ); return; }
	FC3DPoseState S; S.Init( Mesh ); S.BuildAnim( Source, Anim, Time ); S.Skin( Out );
}
// The pose a mesh has without any animation playing: its own first animation at its first key (the rig pose).
static void C3DRestPose( UC3DData* Mesh, DOUBLE* Out )
{
	C3DPose( Mesh, NULL, (Mesh->VertexKeys( 0 ) || Mesh->Bones(0).Rec->F[C3DB_Anims].N) ? 0 : -1, -1.0, Out );
}

// The C3D data of a mesh: the C3DData object with the mesh's name in the mesh's outer (loaded on demand: a package that is
// opened for one mesh does not bring its other objects along). Found objects are rooted; a mesh without one is remembered.
static UC3DData* C3DDataOf( UObject* Mesh )
{
	// A mesh is remembered by address, name and package: the garbage collector frees meshes at a level change and the next
	// mesh can land on the address. With the address alone it got the old mesh's data: the menu's Sisko in the stock pose, its
	// first vertices at those of some prop (a Windows player's photo, 2026-11-30).
	struct FKnown { UC3DData* Data; FName Name; UObject* Outer; };
	static TMap<TDS9Key<UObject>,FKnown> Known;
	FKnown* Have = Known.Find( Mesh );
	if( Have && Have->Name==Mesh->GetFName() && Have->Outer==Mesh->GetOuter() ) return Have->Data;
	if( Have && NativeLog() ) fprintf( stderr, "DS9Native: %s now at the address of %s\n", TCHAR_TO_ANSI(Mesh->GetName()), TCHAR_TO_ANSI(*Have->Name) );
	UC3DData* D = (UC3DData*)UObject::StaticFindObject( UC3DData::StaticClass(), Mesh->GetOuter(), Mesh->GetName() );
	if( !D && Mesh->GetLinker() ) D = (UC3DData*)UObject::StaticLoadObject( UC3DData::StaticClass(), Mesh->GetOuter(), Mesh->GetName(), NULL, LOAD_NoWarn | LOAD_Quiet, NULL );
	if( D ) D->AddToRoot();
	FKnown New; New.Data = D; New.Name = Mesh->GetFName(); New.Outer = Mesh->GetOuter();
	Known.Set( Mesh, New ); return D;
}

// ucc Engine.DS9C3DPose <Pkg.Mesh> <Anim> <Frames> <OutFile> [<Pkg.Mesh> of the mesh that holds the animation]
// Writes what tools/c3d_pose.py writes (the bind pose, then <Frames> poses of the animation, Unreal axes), from the C++
// evaluation: scripts/c3d-check.sh compares the two files, and scripts/e3-test.sh can play either.
// The C3D data named by an alternate-mesh entry ("shared.Male"), loaded on demand and remembered.
static UC3DData* C3DDataByPath( const FC3DVal& Name )
{
	static TMap<FString,UC3DData*> Known;
	TCHAR Path[128]; INT n = 0; for( ; n<Name.N && n<127; n++ ) Path[n] = (TCHAR)Name.P[n]; Path[n] = 0;
	UC3DData** Have = Known.Find( Path ); if( Have ) return *Have;
	UC3DData* D = (UC3DData*)UObject::StaticLoadObject( UC3DData::StaticClass(), NULL, Path, NULL, LOAD_NoWarn | LOAD_Quiet, NULL );
	if( D ) D->AddToRoot();
	Known.Set( Path, D ); return D;
}

static void (*GC3DHookCheck)() = NULL;                     // diagnostics of the GetFrame hook (DS9_NATIVE_LOG=2, at level ticks)
#include "C3DRuntime.h"                                    // per-actor animation state and the C3D natives
#include "Splines.h"                                       // CTVE_Spline.GetSplineData (cinematics)
#include "DS9Audio.h"                                      // the game's audio settings and fade commands on ALAudio (Exec hook)
#include "DS9LipSync.h"                                    // mouths moving with the speech (the phnm chunks; PlaySound and level tick hooks)
#include "DS9Materials.h"                                  // normal maps and reflections (the level tick hook sweeps the loaded textures)
#include "DS9HD.h"                                         // the larger textures (tools/gen_hd.py): CompMips given to the loaded textures
#include "DS9Fullscreen.h"                                 // Windows: full screen or window remembered
#include "DS9MapFix.h"                                    // the shipped maps' flaws mended at level load (CM05_Kira's impacts, Garak's seat)
#include "DS9Dialog.h"                                     // the dialogue engine and its natives
#include "UnLinker.h"                                      // ULinkerLoad: export sizes (DS9Ghosts.h, DS9Music.h)
#include "DS9Ghosts.h"                                     // MakeGhost and the GhostActors iterator
#include "DS9SaveState.h"                                  // C3D states and conversations in saved games
#include "DS9InitOrder.h"                                  // SetInitialState before PreBeginPlay, as the original
#include "DS9Document.h"                                   // documents, objectives, the level name
#include "DS9Localize.h"                                   // actors' localized text from Classes.int and their own section
#include "DS9World.h"                                      // ResizeActor, water line, surface textures
#include "DS9MultiMesh.h"                                  // drawing Actor.MultiMesh (interposes two functions of Render.so)
#include "DS9MeshLight.h"                                  // softer mesh shading (replaces FLightManager::Light, Render.so)
#include "DS9Physics.h"                                    // the game's physics modes (particles, sparks, ...), native 835
#include "DS9Climb.h"                                      // the player's ladder and ledge movement
#include "DS9Weather.h"                                    // CTVE_Weather: natives 900/901, PHYS_Weather
#include "DS9ChainSpark.h"                                 // CTVE_ChainSpark: natives 911-913, PHYS_Spark
#include "DS9Flic.h"                                       // FliTexture: FLIC playback (FliData companions)
#include "DS9Music.h"                                     // the MP3 music behind the game's stub sounds, title music (745, 746)
#include "DS9Mixer.h"                                      // the original's mixing over ALAudio: gain, loops, occlusion, rooms, pause
#include "DS9Gamepad.h"                                   // gamepad natives 741-743 (NAB RePumped's backend)
#include "DS9Player.h"                                     // the character: the level's CTVE_PlayerStart.Player (SpawnPlayActor hook)
#include "DS9BspCollision.h"                               // box line checks against BSP models as the original (UModel::LineCheck hook)
#include "DS9Save.h"                                       // save files by name (native 760, Browse hook), the save list (844-846)
#include "DS9Window.h"                                     // Linux: the window's title (DS9.int's Product) and icon (SDL_CreateWindow)

class UDS9C3DPoseCommandlet : public UCommandlet
{
	DECLARE_CLASS(UDS9C3DPoseCommandlet,UCommandlet,CLASS_Transient,Engine)
	void StaticConstructor() { LogToStdout = 1; IsClient = 0; IsEditor = 1; IsServer = 0; LazyLoad = 0; ShowErrorCount = 0; }
	static UC3DData* Load( const TCHAR* Path )
	{
		UC3DData* D = (UC3DData*)UObject::StaticLoadObject( UC3DData::StaticClass(), NULL, Path, NULL, LOAD_NoWarn, NULL );
		if( !D || !D->Parse() ) appErrorf( TEXT("no readable C3D data for %s"), Path );
		return D;
	}
	INT Main( const TCHAR* Parms )
	{
		FString MeshName, AnimName, FramesStr, OutFile, AltName;
		if( !ParseToken( Parms, MeshName, 0 ) || !ParseToken( Parms, AnimName, 0 ) || !ParseToken( Parms, FramesStr, 0 ) || !ParseToken( Parms, OutFile, 0 ) )
			appErrorf( TEXT("usage: ucc Engine.DS9C3DPose <Pkg.Mesh> <Anim> <Frames> <OutFile> [<Pkg.Mesh> holding the animation]") );
		ParseToken( Parms, AltName, 0 );
		UC3DData* Mesh = Load( *MeshName ); UC3DData* Source = NULL;
		char Anim[128]; INT n = 0; for( const TCHAR* C=*AnimName; *C && n<127; C++ ) Anim[n++] = (char)*C; Anim[n] = 0;
		char Out[1024]; n = 0; for( const TCHAR* C=*OutFile; *C && n<1023; C++ ) Out[n++] = (char)*C; Out[n] = 0;
		FLOAT Duration = 0; INT Index = Mesh->FindAnim( Anim, &Duration );
		if( Index<0 && AltName.Len() ) { Source = Load( *AltName ); Index = Source->FindAnim( Anim, &Duration ); }
		if( Index<0 ) appErrorf( TEXT("animation %s not found"), *AnimName );
		INT Frames = appAtoi( *FramesStr ), NV = Mesh->NumVerts; DOUBLE* V = (DOUBLE*)appMalloc( sizeof(DOUBLE)*3*NV, TEXT("Pose") );
		FILE* f = fopen( Out, "w" ); if( !f ) appErrorf( TEXT("cannot write %s"), *OutFile );
		fprintf( f, "%d %d\n", NV, Frames );
		for( INT k=-1; k<Frames; k++ )
		{
			if( k<0 ) C3DRestPose( Mesh, V );                                                         // the bind pose: own animation 0, first key
			else C3DPose( Mesh, Source, Index, (DOUBLE)k / Frames * (DOUBLE)Duration, V );
			for( INT i=0; i<NV; i++ ) fprintf( f, "%.5f %.5f %.5f\n", -V[3*i+2], -V[3*i+0], V[3*i+1] );       // C3D (x, y, z) -> Unreal (-z, -x, y)
		}
		fclose( f ); appFree( V );
		fprintf( stderr, "DS9C3DPose: %d vertices, %d poses of %s (%.2f s)\n", NV, Frames, Anim, Duration );
		GIsRequestingExit = 1; return 0;
	}
};
IMPLEMENT_CLASS(UDS9C3DPoseCommandlet);
MAC_MODULE_CLASS(UDS9C3DPoseCommandlet);

// ucc Engine.DS9C3DEval <ScenarioFile> <OutDir>
// Runs the cases of a scenario file through the evaluation and writes <OutDir>/<tag>.txt for each; tools/c3d_cases.py
// writes the scenario and compares the results with dumps of the original engine (scripts/c3d-check.sh).
// A case is one line: a tag, then operations `name=a,b,...` carried out in order:
//   mesh=Pkg.Mesh                      the character (first)
//   actor=x,y,z,pitch,yaw,roll,scale,px,py,pz      Location, Rotation, DrawScale, PrePivot
//   anim=Name,f|t,value                one animation, at a fraction of its length (f) or a time in seconds (t): the vertex animation
//                                      where the mesh's own animation has vertex keys, the skeleton otherwise (the engine's rule)
//   group=g,Name,time                  animation group g plays Name at a time (seconds, or f<fraction>);  tween=g,From,fromTime,To,toTime,weight
//   groups                             build the pose from the groups given so far
//   rot=Bone,axis,degrees  wrot=Bone,p,y,r  rm=Bone,yaw,pitch,roll  inherit=Bone,yaw,pitch,roll,weight      bone overrides
//   ikpos=Chain,x,y,z,blend,fromBase   position target in the world;  ikposrel=Chain,tx,ty,tz,tp,tyaw,tr,ox,oy,oz,blend
//   ikrot=Chain,p,y,r,blend            orientation target in the world;  ikrotrel=Chain,tp,ty,tr,p,y,r,blend (relative to a target actor)
//   ik                                 solve the targets given so far, in the order of the chain list
//   vanim=Name,f,value                 a vertex animation;  skin=Name,time,weight   facial animation on the skinned vertices
//   query=Native,Name                  a joint or attachment query ("Q" line);  attach=Pkg.Mesh,ObjPt,ThisPt ("P" and "B" lines)
// Output: "V x y z" per vertex in the world, as GetFrame gives them.
class UDS9C3DEvalCommandlet : public UCommandlet
{
	DECLARE_CLASS(UDS9C3DEvalCommandlet,UCommandlet,CLASS_Transient,Engine)
	void StaticConstructor() { LogToStdout = 1; IsClient = 0; IsEditor = 1; IsServer = 0; LazyLoad = 0; ShowErrorCount = 0; }
	static UC3DData* Load( const char* Path )
	{
		TCHAR W[256]; INT n = 0; for( ; Path[n] && n<255; n++ ) W[n] = (TCHAR)(BYTE)Path[n]; W[n] = 0;
		UC3DData* D = (UC3DData*)UObject::StaticLoadObject( UC3DData::StaticClass(), NULL, W, NULL, LOAD_NoWarn, NULL );
		if( !D || !D->Parse() ) appErrorf( TEXT("no readable C3D data for %s"), W );
		return D;
	}
	struct FIkTarget { UBOOL Set, Orientation, FromBase, HaveTarget; DOUBLE Pos[3], Blend; INT Rot[3], TargetRot[3]; };
	static void Case( char* Line, const char* OutDir )
	{
		char* Save = NULL; const char* Tag = strtok_r( Line, " \t\r\n", &Save ); if( !Tag || Tag[0]=='#' ) return;
		char Path[1200]; snprintf( Path, sizeof Path, "%s/%s.txt", OutDir, Tag ); FILE* Out = fopen( Path, "w" ); if( !Out ) appErrorf( TEXT("cannot write the result file") );
		UC3DData* Mesh = NULL; FC3DPoseState S; FC3DActor Actor; TArray<DOUBLE> V; UBOOL HaveVerts = 0;
		FC3DGroupPose Groups[8]; appMemzero( Groups, sizeof Groups ); TArray<DOUBLE> FromQ[8], FromP[8];
		FIkTarget Ik[32]; appMemzero( Ik, sizeof Ik );
		for( char* Op; (Op = strtok_r( NULL, " \t\r\n", &Save ))!=NULL; )
		{
			char* Eq = strchr( Op, '=' ); const char* Name = Op; char* a[16]; INT na = 0;
			if( Eq ) { *Eq = 0; for( char* p = Eq+1; na<16; ) { a[na++] = p; p = strchr( p, ',' ); if( !p ) break; *p++ = 0; } }
			#define NUM(i) ((i)<na ? atof( a[i] ) : 0.0)
			#define NEED(n) if( na<(n) || !Mesh ) appErrorf( TEXT("scenario: bad operation in case %s"), ANSI_TO_TCHAR(Tag) )
			#define SKINNED if( !HaveVerts ) { S.Skin( &V(0) ); HaveVerts = 1; }
			if( !strcmp( Name, "mesh" ) ) { Mesh = Load( a[0] ); S.Init( Mesh ); V.Add( 3*Max( Mesh->NumVerts, 1 ) ); }
			else if( !strcmp( Name, "actor" ) ) { NEED(10); for( INT i=0; i<3; i++ ) { Actor.Location[i] = NUM(i); Actor.Rotation[i] = atoi( a[3+i] ); Actor.PrePivot[i] = NUM(7+i); } Actor.DrawScale = NUM(6); }
			else if( !strcmp( Name, "anim" ) || !strcmp( Name, "vanim" ) )
			{
				NEED(3); UC3DData* Src; FLOAT Dur = 0; INT Index = C3DFindAnim( Mesh, a[0], Src, &Dur ); if( Index<0 ) appErrorf( TEXT("scenario: no such animation") );
				DOUBLE Time = a[1][0]=='f' ? NUM(2)*(DOUBLE)Dur : NUM(2);
				if( Name[0]=='v' || (Src==Mesh && Mesh->VertexKeys( Index )) ) { C3DVertexAnim( Mesh, Index, Time, &V(0) ); HaveVerts = 1; } else { S.BuildAnim( Src, Index, Time ); HaveVerts = 0; }
			}
			else if( !strcmp( Name, "group" ) || !strcmp( Name, "tween" ) )
			{
				UBOOL Tw = Name[0]=='t'; NEED( Tw ? 6 : 3 ); INT g = atoi( a[0] ); FC3DGroupPose& G = Groups[g]; G.Set = 1; G.Tween = Tw;
				#define TIME(i,Dur) (a[i][0]=='f' ? atof( a[i]+1 )*(DOUBLE)(Dur) : atof( a[i] ))      /* seconds, or f<fraction of the animation> */
				FLOAT Dur = 0;
				if( Tw )
				{
					UC3DData* Src; INT From = C3DFindAnim( Mesh, a[1], Src, &Dur ); DOUBLE FromTime = TIME(2,Dur);
					FromQ[g].Empty(); FromQ[g].Add( 4*S.NB ); FromP[g].Empty(); FromP[g].Add( 3*S.NB );
					for( INT b=0; b<S.NB; b++ ) S.Keys( b, Src, From, FromTime, &FromQ[g](4*b), &FromP[g](3*b) );
					G.FromQ = &FromQ[g](0); G.FromP = &FromP[g](0); G.Weight = NUM(5);
				}
				G.Anim = C3DFindAnim( Mesh, a[Tw ? 3 : 1], G.Source, &Dur ); G.Time = TIME( Tw ? 4 : 2, Dur );
				#undef TIME
			}
			else if( !strcmp( Name, "groups" ) ) { S.BuildGroups( Groups, 8 ); HaveVerts = 0; }
			else if( !strcmp( Name, "rot" ) ) { NEED(3); S.ApplyRotation( Mesh->BoneIndex( a[0] ), !strcasecmp( a[1], "pitch" ) ? 0 : (!strcasecmp( a[1], "yaw" ) ? 1 : 2), NUM(2) ); HaveVerts = 0; }
			else if( !strcmp( Name, "wrot" ) ) { NEED(4); S.ApplyWorldRotation( Mesh->BoneIndex( a[0] ), atoi( a[1] ), atoi( a[2] ), atoi( a[3] ) ); HaveVerts = 0; }
			else if( !strcmp( Name, "rm" ) ) { NEED(4); S.RemoveRotation( Mesh->BoneIndex( a[0] ), atoi( a[1] ), atoi( a[2] ), atoi( a[3] ) ); HaveVerts = 0; }
			else if( !strcmp( Name, "inherit" ) ) { NEED(5); S.InheritBone( Mesh->BoneIndex( a[0] ), atoi( a[1] ), atoi( a[2] ), atoi( a[3] ), NUM(4) ); HaveVerts = 0; }
			else if( !strncmp( Name, "ik", 2 ) && Name[2] )
			{
				NEED(5); UC3DData* Owner = C3DChainOwner( Mesh ); INT c = Owner ? Owner->FindIn( C3DM_IkChains, a[0] ) : -1; if( c<0 || c>=32 ) appErrorf( TEXT("scenario: no such IK chain") );
				FIkTarget& T = Ik[c]; appMemzero( &T, sizeof T ); T.Set = 1;
				if( !strcmp( Name, "ikpos" ) ) { NEED(6); for( INT i=0; i<3; i++ ) T.Pos[i] = NUM(1+i); T.Blend = NUM(4); T.FromBase = atoi( a[5] ); }
				else if( !strcmp( Name, "ikposrel" ) )
				{
					// C3DSetIkTargetPosition(chain, Target, Offset): Target.Location + R(Target.Rotation) . Offset (the sine table)
					NEED(11); DOUBLE R[9], O[3] = { NUM(7), NUM(8), NUM(9) }, W[3]; C3DRotatorMatrix( atoi( a[4] ), atoi( a[5] ), atoi( a[6] ), 1, R ); C3DVec3( R, O, W );
					for( INT i=0; i<3; i++ ) T.Pos[i] = NUM(1+i) + W[i]; T.Blend = NUM(10); T.FromBase = 1;
				}
				else if( !strcmp( Name, "ikrot" ) ) { T.Orientation = 1; for( INT i=0; i<3; i++ ) T.Rot[i] = atoi( a[1+i] ); T.Blend = NUM(4); }
				else { NEED(8); T.Orientation = T.HaveTarget = 1; for( INT i=0; i<3; i++ ) { T.TargetRot[i] = atoi( a[1+i] ); T.Rot[i] = atoi( a[4+i] ); } T.Blend = NUM(7); }
			}
			else if( !strcmp( Name, "ik" ) )
			{
				UC3DData* Owner = C3DChainOwner( Mesh ); const FC3DVal& Chains = Owner->Root.F[C3DM_IkChains];
				for( INT c=0; c<Chains.N && c<32; c++ )
				{
					if( !Ik[c].Set ) continue;
					if( Ik[c].Orientation ) S.IkOrientation( Chains.Recs[c], Ik[c].Rot, Ik[c].Blend, Actor.Rotation, Ik[c].HaveTarget ? Ik[c].TargetRot : NULL );
					else { DOUBLE T[3]; C3DWorldToC3D( Ik[c].Pos, Actor, T ); S.IkPosition( Owner, Chains.Recs[c], T, Ik[c].Blend, Ik[c].FromBase ); }
				}
				HaveVerts = 0;
			}
			else if( !strcmp( Name, "skin" ) ) { NEED(3); SKINNED; S.SkinAnim( &V(0), Mesh->FindAnim( a[0], NULL ), NUM(1), NUM(2) ); }
			else if( !strcmp( Name, "query" ) )
			{
				NEED(2); SKINNED; const char* Nat = a[0]; UBOOL Joint = strstr( Nat, "Joint" )!=NULL; FC3DM Frame; const DOUBLE* Rel = NULL;
				if( Joint ) { INT b = Mesh->BoneIndex( a[1] ); Frame = S.W(b); INT L = strlen( Nat ); if( L>3 && !strcmp( Nat+L-3, "Rel" ) ) Rel = Mesh->Bones(b).Bind.R; }
				else Frame = S.AttachFrame( &V(0), Mesh->FindIn( C3DM_AttachPts, a[1] ) );
				DOUBLE Pos[3]; INT Rot[3];
				C3DQuery( Frame, Actor, strstr( Nat, "World" ) || !strcmp( Nat, "C3DGetAttachPtCoords" ), Rel, !strcmp( Nat, "C3DGetAttachPtOffset" ), Pos, Rot );
				fprintf( Out, "Q %.6f %.6f %.6f %d %d %d\n", Pos[0], Pos[1], Pos[2], Rot[0], Rot[1], Rot[2] );
			}
			else if( !strcmp( Name, "attach" ) )
			{
				NEED(3); SKINNED; UC3DData* Other = Load( a[0] ); FC3DPoseState So; So.Init( Other ); TArray<DOUBLE> Vo; Vo.Add( 3*Max( Other->NumVerts, 1 ) ); C3DRestPose( Other, &Vo(0) );
				FC3DActor At; C3DAttachPlacement( S.AttachFrame( &V(0), Mesh->FindIn( C3DM_AttachPts, a[1] ) ), Actor, So.AttachFrame( &Vo(0), Other->FindIn( C3DM_AttachPts, a[2] ) ), At.Location, At.Rotation );
				fprintf( Out, "P %.6f %.6f %.6f %d %d %d\n", At.Location[0], At.Location[1], At.Location[2], At.Rotation[0], At.Rotation[1], At.Rotation[2] );
				TArray<DOUBLE> Wo; Wo.Add( Vo.Num() ); C3DMeshToWorld( &Vo(0), Other->NumVerts, At, &Wo(0) );
				for( INT i=0; i<Other->NumVerts; i++ ) fprintf( Out, "B %.6f %.6f %.6f\n", Wo(3*i), Wo(3*i+1), Wo(3*i+2) );
			}
			else appErrorf( TEXT("scenario: unknown operation in case %s"), ANSI_TO_TCHAR(Tag) );
			#undef NUM
			#undef NEED
		}
		if( Mesh )
		{
			SKINNED; TArray<DOUBLE> Wv; Wv.Add( V.Num() ); C3DMeshToWorld( &V(0), Mesh->NumVerts, Actor, &Wv(0) );
			for( INT i=0; i<Mesh->NumVerts; i++ ) fprintf( Out, "V %.6f %.6f %.6f\n", Wv(3*i), Wv(3*i+1), Wv(3*i+2) );
		}
		#undef SKINNED
		fclose( Out );
	}
	INT Main( const TCHAR* Parms )
	{
		FString File, Dir; if( !ParseToken( Parms, File, 0 ) || !ParseToken( Parms, Dir, 0 ) ) appErrorf( TEXT("usage: ucc Engine.DS9C3DEval <ScenarioFile> <OutDir>") );
		FILE* f = fopen( TCHAR_TO_ANSI(*File), "r" ); if( !f ) appErrorf( TEXT("cannot read %s"), *File );
		char OutDir[1024]; strncpy( OutDir, TCHAR_TO_ANSI(*Dir), sizeof OutDir - 1 ); OutDir[sizeof OutDir - 1] = 0;
		static char Line[8192]; INT Cases = 0;
		while( fgets( Line, sizeof Line, f ) ) { Case( Line, OutDir ); Cases++; }
		fclose( f ); fprintf( stderr, "DS9C3DEval: %d lines\n", Cases );
		GIsRequestingExit = 1; return 0;
	}
};
IMPLEMENT_CLASS(UDS9C3DEvalCommandlet);
MAC_MODULE_CLASS(UDS9C3DEvalCommandlet);

class UDS9C3DCheckCommandlet : public UCommandlet
{
	DECLARE_CLASS(UDS9C3DCheckCommandlet,UCommandlet,CLASS_Transient,Engine)
	void StaticConstructor() { LogToStdout = 1; IsClient = 0; IsEditor = 1; IsServer = 0; LazyLoad = 0; ShowErrorCount = 0; }
	INT Main( const TCHAR* Parms )
	{
		FString PkgName; if( !ParseToken( Parms, PkgName, 0 ) ) appErrorf( TEXT("usage: ucc Engine.DS9C3DCheck <Package>") );
		UObject* Pkg = UObject::LoadPackage( NULL, *PkgName, LOAD_NoWarn );
		if( !Pkg ) appErrorf( TEXT("cannot load %s"), *PkgName );
		INT Seen = 0, All = 0;
		for( FObjectIterator It; It; ++It ) if( It->IsIn( Pkg ) ) { All++; if( It->IsA( UC3DData::StaticClass() ) ) Seen++; }
		fprintf( stderr, "DS9C3DCheck: %d objects in the package, %d of class C3DData\n", All, Seen );
		for( FObjectIterator Obj; Obj; ++Obj )
		{
			if( !Obj->IsIn( Pkg ) || !Obj->IsA( UC3DData::StaticClass() ) ) continue;
			UC3DData* It = (UC3DData*)*Obj;
			FC3DWalk W( &It->Data(0), It->Data.Num() ); W.Record( C3DT_C3DMESH );
			char Name[128]; INT n = 0; for( const TCHAR* C=It->GetName(); *C && n<127; C++ ) Name[n++] = (char)*C; Name[n] = 0;      // %ls needs a locale
			fprintf( stderr, "C3D %s %d %016llx %d %s\n", Name, It->Data.Num(), (unsigned long long)W.Hash, W.Records, (W.Bad || W.P!=W.End) ? "BAD" : "ok" );
		}
		GIsRequestingExit = 1; return 0;      // (the lines go to stderr: the engine does not pass printf output through)
	}
};
IMPLEMENT_CLASS(UDS9C3DCheckCommandlet);
MAC_MODULE_CLASS(UDS9C3DCheckCommandlet);

/*-----------------------------------------------------------------------------
	C3DMesh (experiment E3): a LodMesh whose vertices come from the C3D evaluation.

	The stock part of the object (faces, wedges, materials, LOD tables, one stored frame) is what
	the renderer draws; GetFrame supplies the vertex positions. For the experiment the positions
	are poses computed ahead by tools/c3d_pose.py (DS9_C3D_POSE=<file>), played back in a loop;
	the real class evaluates the skeleton here.
	The class has no script declaration, like Mesh and LodMesh. A package gets a C3DMesh by
	naming that class for the object: for a LodMesh compiled by UCC, the name `LodMesh` in the
	package's name table is replaced by `C3DMesh` (same length).
-----------------------------------------------------------------------------*/

class UC3DMesh : public ULodMesh
{
	DECLARE_CLASS(UC3DMesh,ULodMesh,0,Engine)
	UC3DMesh() {}
	// GetFrame is not overridden in C++: see C3DGetFrame.
};
IMPLEMENT_CLASS(UC3DMesh);
MAC_MODULE_CLASS(UC3DMesh);

void FDS9Natives::execC3DUsesC3DMesh( FFrame& Stack, RESULT_DECL )
{
	P_FINISH;
	AActor* This = (AActor*)this;
	*(DWORD*)Result = This->Mesh && C3DDataOf( This->Mesh )!=NULL;
}

struct FC3DPoses { INT NumVerts, NumPoses; FVector* Bind; FVector* Poses; INT* Map; ULodMesh* Mesh; INT Calls; FLOAT WorstMap, WorstStock; };
static FC3DPoses GPoses;

static const char* DS9PoseFile() { static const char* P = getenv( "DS9_C3D_POSE" ); return P; }      // testing: a pose from a file
static FC3DPoses* PosesFor( ULodMesh* Mesh )
{
	static int Tried = 0;
	if( !Tried++ )
	{
		const char* Path = getenv( "DS9_C3D_POSE" ); FILE* f = Path ? fopen( Path, "r" ) : NULL;
		if( !f ) return NULL;
		int N = 0, K = 0; if( fscanf( f, "%d %d", &N, &K )!=2 || N!=Mesh->FrameVerts ) { fprintf( stderr, "DS9Native: C3DMesh: pose file has %d vertices, the mesh %d\n", N, Mesh->FrameVerts ); fclose( f ); return NULL; }
		FVector* All = (FVector*)appMalloc( sizeof(FVector)*N*(K+1), TEXT("C3DPoses") );
		for( int i=0; i<N*(K+1); i++ ) { float x, y, z; if( fscanf( f, "%f %f %f", &x, &y, &z )!=3 ) break; All[i] = FVector( x, y, z ); }
		fclose( f );
		GPoses.NumVerts = N; GPoses.NumPoses = K; GPoses.Bind = All; GPoses.Poses = All + N; GPoses.Mesh = Mesh;
		// UCC reorders vertices when it builds the LOD tables: find each stored vertex in the bind pose (the stored frame is
		// the bind pose, quantised). Stored value x mesh scale = C3D position; (x, y, z) -> (-z, -x, y) = the file's axes.
		GPoses.Map = (INT*)appMalloc( sizeof(INT)*N, TEXT("C3DMap") ); GPoses.WorstMap = 0.f;
		Mesh->Verts.Load();
		for( int i=0; i<N; i++ )
		{
			FVector C = Mesh->Verts(i).Vector() * Mesh->Scale, U( -C.Z, -C.X, C.Y );
			INT Best = 0; FLOAT BestD = 1e30f;
			for( int j=0; j<N; j++ ) { FLOAT D = (GPoses.Bind[j]-U).SizeSquared(); if( D<BestD ) { BestD = D; Best = j; } }
			GPoses.Map[i] = Best; if( BestD>GPoses.WorstMap ) GPoses.WorstMap = BestD;
		}
		int Same = 0; for( int i=0; i<N; i++ ) if( GPoses.Map[i]==i ) Same++;
		fprintf( stderr, "DS9Native: C3DMesh %ls: %d vertices, %d poses; stored order = C3D order for %d; worst match %.3f units\n", Mesh->GetName(), N, K, Same, appSqrt( GPoses.WorstMap ) );
	}
	return GPoses.Mesh==Mesh ? &GPoses : NULL;
}

// ULodMesh::GetFrame( FVector* Verts, INT Size, FCoords Coords, AActor* Owner, INT& LODRequest ) as the engine calls it.
// The SDK's headers cannot express that on Linux x64: with MOD_BUILD, FVector has no copy constructor, FCoords is trivially
// copyable and the compiler passes it by value on the stack, while the engine, built without MOD_BUILD, passes a pointer
// to a copy (the override then reads Owner and LODRequest from the wrong registers). So the vtable slot is filled by hand
// with a function that has the engine's convention, and the superclass is called the same way.
static FRotator C3DPreRotate( AActor* A )
{
	static UStructProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) P = FindField<UStructProperty>( AActor::StaticClass(), TEXT("PreRotate") );
	return P ? *(FRotator*)((BYTE*)A + P->Offset) : FRotator( 0, 0, 0 );
}
static FVector C3DAxisScale( AActor* A )
{
	static UStructProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) P = FindField<UStructProperty>( AActor::StaticClass(), TEXT("AxisScale") );
	return P ? *(FVector*)((BYTE*)A + P->Offset) : FVector( 1, 1, 1 );
}
static UBOOL DS9MeshHasBone( UObject* Mesh, const char* Bone )
{
	UC3DData* D = C3DDataOf( Mesh );
	return D && D->Parse() && D->BoneIndex( Bone )>=0;
}

typedef void (DS9_CC *FGetFrameABI)( ULodMesh* This DS9_EDX, FVector* Verts, INT Size, DS9_BYVAL(FCoords) Coords, AActor* Owner, INT* LODRequest );
static FGetFrameABI GLodMeshGetFrame = NULL;

static void DS9_CC C3DGetFrame( ULodMesh* This DS9_EDXP, FVector* Verts, INT Size, DS9_BYVAL(FCoords) CoordsV, AActor* Owner, INT* LODRequestPtr )
{
	FCoords* CoordsPtr = DS9_BV_PTR(CoordsV);
	INT& LODRequest = *LODRequestPtr; FCoords Coords = *CoordsPtr;
	INT Asked = LODRequest;
	{ FCoords Copy = Coords; GLodMeshGetFrame( This DS9_EDXA, Verts, Size, DS9_BV_ARG(Copy), Owner, LODRequestPtr ); }      // LOD bookkeeping, the tween cache and the stock positions
	if( !Owner ) return;
	static INT LodLog = -1; if( LodLog<0 ) LodLog = getenv( "DS9_LOD_LOG" ) ? 1 : 0;
	if( LodLog ) { static TMap<TDS9Key<AActor>,INT> Seen; INT* N = Seen.Find( Owner ); if( !N || (++*N % 200)==0 ) { if( !N ) Seen.Set( Owner, 0 ); fprintf( stderr, "DS9Lod: %s %s asked %i got %i of %i verts (strength %.2f min %i morph %.2f, faces %i)\n", TCHAR_TO_ANSI(Owner->GetName()), TCHAR_TO_ANSI(This->GetName()), Asked, LODRequest, This->ModelVerts, This->LODStrength, This->LODMinVerts, This->LODMorph, This->Faces.Num() ); } }
	UC3DData* Data = C3DDataOf( This );
	static TArray<AActor*> LoggedOwners;
	if( NativeLog()>1 && LoggedOwners.FindItemIndex( Owner )==INDEX_NONE && LoggedOwners.Num()<400 )
		{ LoggedOwners.AddItem( Owner ); fprintf( stderr, "DS9Native: GetFrame %ls for %ls (%ls, anim %ls): C3D data %p, animation state %p\n", This->GetName(), Owner->GetName(), Owner->GetClass()->GetName(), *Owner->AnimSequence, Data, Data ? C3DStateOf( Owner ) : NULL ); }
	if( Data && !DS9PoseFile() )
	{
		// The actor's pose from the animation runtime (C3DRuntime.h): rebuilt once per level time, as the original's
		// C3DGetActorAnimState does for the renderer, unless a native already did it this tick (the player's
		// C3DUpdateAnimationState, then its bone overrides, which must survive into the drawing).
		FC3DActorState* S = C3DStateOf( Owner ); if( !S ) return;
		if( S->PoseTime!=C3DNow( Owner ) ) { C3DUpdate( S ); C3DFinish( S ); C3DPlaceAttached( S ); }
		else if( C3DFinish( S ) ) C3DPlaceAttached( S );      // a player's IK and attachments: when it is drawn
		const DOUBLE* V = C3DSkinned( S ); S->Drawn = 1;
		// the original's composition (FUN_1032b5a0 at 0x1032b619): Location + PrePivot, Rotation, the game's PreRotate, then
		// the 3D scale AxisScale x DrawScale, DrawScale taken as 1 when the actor that animates it (the Owner with
		// bAnimByOwner) has bParticles. AxisScale stretches beam sections and sparks (CTVE_MultiMesh elements).
		AActor* AnimActor = Owner->bAnimByOwner && Owner->Owner ? Owner->Owner : Owner;
		FCoords C = Coords * (Owner->Location + Owner->PrePivot) * Owner->Rotation * C3DPreRotate( Owner )
			* FScale( C3DAxisScale( Owner ) * (AnimActor->bParticles ? 1.f : Owner->DrawScale), 0.f, SHEER_None );
		INT Num = Min<INT>( Min<INT>( Max( Asked, LODRequest ) + This->SpecialVerts, This->FrameVerts ), S->Mesh->NumVerts );
		for( INT i=0; i<Num; i++ )      // C3D vertex i is stock vertex i; C3D (x, y, z) -> Unreal (-z, -x, y)
			*(FVector*)((BYTE*)Verts + i*Size) = FVector( -V[3*i+2], -V[3*i+0], V[3*i+1] ).TransformPointBy( C );
		return;
	}
	if( !Data )
	{
		// a stock mesh: the original's UMesh::GetFrame (Engine.dll 0x10411780) composes Location + PrePivot, Rotation, the
		// game's PreRotate, the mesh's RotOrigin and then the scale Scale x AxisScale x DrawScale per axis (in the mesh's
		// axes); 469e's has neither PreRotate nor AxisScale. Its vertices are taken back into the mesh's axes and redone
		// with both: the transporter beam's strips (CTV_Quad, AxisScale 0.1 wide) were drawn as whole 80-unit quads.
		FVector AS = C3DAxisScale( Owner ); FRotator PR = C3DPreRotate( Owner );
		if( AS!=FVector( 1, 1, 1 ) || PR!=FRotator( 0, 0, 0 ) )
		{
			FCoords Base = Coords * (Owner->Location + Owner->PrePivot) * Owner->Rotation;
			FCoords Inv = (Base * This->RotOrigin).Inverse(), Redo = Base * PR * This->RotOrigin;
			INT Num = Min<INT>( Max( Asked, LODRequest ) + This->SpecialVerts, This->FrameVerts );
			for( INT i=0; i<Num; i++ )
			{
				FVector& V = *(FVector*)((BYTE*)Verts + i*Size); FVector P = V.TransformPointBy( Inv );
				V = FVector( P.X*AS.X, P.Y*AS.Y, P.Z*AS.Z ).TransformPointBy( Redo );
			}
		}
	}
	if( !DS9PoseFile() || !(This->IsA( UC3DMesh::StaticClass() ) || Data) ) return;
	FC3DPoses* P = PosesFor( This ); if( !P ) return;
	INT FrameVerts = This->FrameVerts, SpecialVerts = This->SpecialVerts;
	INT Num = Min<INT>( Max( Asked, LODRequest ) + SpecialVerts, FrameVerts );
	// the pose is in the actor's own axes already: no rotation origin, no mesh scale
	FCoords C = Coords * (Owner->Location + Owner->PrePivot) * Owner->Rotation * FScale( FVector(1,1,1) * Owner->DrawScale, 0.f, SHEER_None );
	if( !P->Calls++ )
	{
		// what the stock path made of the stored frame against the bind pose through this path: checks the import's
		// rotation origin and scale (c3d_to_3d.py), which collision and bounding boxes rely on
		FLOAT Worst = 0.f;
		for( INT i=0; i<Num; i++ ) { FVector Stock = *(FVector*)((BYTE*)Verts + i*Size), Mine = P->Bind[P->Map[i]].TransformPointBy( C ); Worst = Max( Worst, (Stock-Mine).Size() ); }
		P->WorstStock = Worst;
		fprintf( stderr, "DS9Native: C3DMesh::GetFrame called by the renderer: %d of %d vertices; stock path vs bind pose: worst %.3f units\n", Num, FrameVerts, Worst );
	}
	INT Pose = P->NumPoses ? ((INT)(Owner->Level->TimeSeconds * 24.f)) % P->NumPoses : 0;
	const FVector* Src = P->NumPoses ? P->Poses + Pose*P->NumVerts : P->Bind;
	for( INT i=0; i<Num; i++ ) *(FVector*)((BYTE*)Verts + i*Size) = Src[P->Map[i]].TransformPointBy( C );
}

// The render bounds of a mesh with C3D data, from the pose C3DGetFrame draws (world space). 469e's take the stock mesh's frame
// boxes, which for a skinned C3D mesh hold only the converter's placeholder pose (c3d_to_3d.py), and while an animation tweens
// (AnimFrame < 0) frame 0's: the comms portrait (DS9_Hud_Mesh_Actor, its camera on the head bone) was culled for 50-100 ms each
// time its idle animation looped (the box ended below the head), the portrait box black 5-6 times a conversation. The original
// evaluated C3D meshes itself. NULL: not a C3D mesh or no state (469e's own bounds).
static UBOOL C3DRenderBox( ULodMesh* This, const AActor* ConstOwner, FBox& Out )
{
	AActor* Owner = (AActor*)ConstOwner;
	if( !Owner || DS9PoseFile() || !C3DDataOf( This ) ) return 0;
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_BOUNDS" ) ? 1 : 0; if( Off ) return 0;
	FC3DActorState* S = C3DStateOf( Owner ); if( !S || S->Mesh->NumVerts<=0 ) return 0;
	// The renderer asks for the bounds of every actor it considers, drawn or not: the pose is not evaluated here. The bounds of the
	// latest posed vertices are kept (for a drawn actor the frame before's, as C3DGetFrame poses it after this test); an actor
	// never posed yet is posed once.
	if( S->BoxTime<0.0 && !S->Skinned ) { if( S->PoseTime!=C3DNow( Owner ) ) { C3DUpdate( S ); C3DFinish( S ); C3DPlaceAttached( S ); } C3DSkinned( S ); }
	if( S->Skinned && S->BoxTime!=S->PoseTime )
	{
		const DOUBLE* V = &S->Verts(0); const INT N = S->Mesh->NumVerts;
		const UBOOL First = S->BoxTime<0.0; DOUBLE Was[6]; for( INT k=0; k<3; k++ ) { Was[k] = S->BoxWas[k]; Was[k+3] = S->BoxWas[k+3]; }
		for( INT k=0; k<3; k++ ) S->BoxLo[k] = S->BoxHi[k] = V[k];
		for( INT i=1; i<N; i++ ) for( INT k=0; k<3; k++ ) { const DOUBLE x = V[3*i+k]; if( x<S->BoxLo[k] ) S->BoxLo[k] = x; if( x>S->BoxHi[k] ) S->BoxHi[k] = x; }
		// (C3DGetFrame 0x1032c3a0: each side that moved outwards since the last frame is moved that far again)
		for( INT k=0; k<3; k++ )
		{
			const DOUBLE Lo = S->BoxLo[k], Hi = S->BoxHi[k];
			if( !First && Lo<Was[k] ) S->BoxLo[k] += Lo - Was[k];
			if( !First && Hi>Was[k+3] ) S->BoxHi[k] += Hi - Was[k+3];
			S->BoxWas[k] = Lo; S->BoxWas[k+3] = Hi;
		}
		S->BoxTime = S->PoseTime;
	}
	if( S->BoxTime<0.0 ) return 0;
	const DOUBLE* Lo = S->BoxLo; const DOUBLE* Hi = S->BoxHi;
	AActor* AnimActor = Owner->bAnimByOwner && Owner->Owner ? Owner->Owner : Owner;
	FCoords C = GMath.UnitCoords * (Owner->Location + Owner->PrePivot) * Owner->Rotation * C3DPreRotate( Owner )
		* FScale( C3DAxisScale( Owner ) * (AnimActor->bParticles ? 1.f : Owner->DrawScale), 0.f, SHEER_None );
	Out = FBox( 0 );
	for( INT c=0; c<8; c++ )      // the corners, C3D (x, y, z) -> Unreal (-z, -x, y) as in C3DGetFrame
	{
		const DOUBLE x = c&1 ? Hi[0] : Lo[0], y = c&2 ? Hi[1] : Lo[1], z = c&4 ? Hi[2] : Lo[2];
		Out += FVector( -z, -x, y ).TransformPointBy( C );
	}
	Out.Min -= FVector( 4, 4, 4 ); Out.Max += FVector( 4, 4, 4 );        // (bone overrides may re-skin after the bounds were kept)
	return 1;
}
#if DS9_WIN
typedef FBox* (DS9_CC *FRenderBoxABI)( ULodMesh* This DS9_EDX, FBox* Ret, const AActor* Owner, UBOOL Exact );
typedef FSphere* (DS9_CC *FRenderSphereABI)( ULodMesh* This DS9_EDX, FSphere* Ret, const AActor* Owner, UBOOL Exact );
static FRenderBoxABI GRealRenderBox = NULL; static FRenderSphereABI GRealRenderSphere = NULL;
static FBox* DS9_CC C3DGetRenderBoundingBox( ULodMesh* This DS9_EDXP, FBox* Ret, const AActor* Owner, UBOOL Exact )
	{ FBox B; if( C3DRenderBox( This, Owner, B ) ) { *Ret = B; return Ret; } return GRealRenderBox( This DS9_EDXA, Ret, Owner, Exact ); }
static FSphere* DS9_CC C3DGetRenderBoundingSphere( ULodMesh* This DS9_EDXP, FSphere* Ret, const AActor* Owner, UBOOL Exact )
	{ FBox B; if( C3DRenderBox( This, Owner, B ) ) { *Ret = FSphere( (B.Min + B.Max) * 0.5f, (B.Max - B.Min).Size() * 0.5f ); return Ret; } return GRealRenderSphere( This DS9_EDXA, Ret, Owner, Exact ); }
#else
// Itanium ABI: a free function returning the struct by value receives its arguments as the member does (FBox: the result's
// address first, then this; FSphere: in registers)
typedef FBox (*FRenderBoxABI)( ULodMesh* This, const AActor* Owner, UBOOL Exact );
typedef FSphere (*FRenderSphereABI)( ULodMesh* This, const AActor* Owner, UBOOL Exact );
static FRenderBoxABI GRealRenderBox = NULL; static FRenderSphereABI GRealRenderSphere = NULL;
static FBox C3DGetRenderBoundingBox( ULodMesh* This, const AActor* Owner, UBOOL Exact )
	{ FBox B; if( C3DRenderBox( This, Owner, B ) ) return B; return GRealRenderBox( This, Owner, Exact ); }
static FSphere C3DGetRenderBoundingSphere( ULodMesh* This, const AActor* Owner, UBOOL Exact )
	{ FBox B; if( C3DRenderBox( This, Owner, B ) ) return FSphere( (B.Min + B.Max) * 0.5f, (B.Max - B.Min).Size() * 0.5f ); return GRealRenderSphere( This, Owner, Exact ); }
#endif

/*-----------------------------------------------------------------------------
	DS9Assets commandlet (converter, second stage): the engine as the package writer.

	  ucc Engine.DS9Assets <Package> <OutFile>

	Loads a game package (the stage-1 copy 469e can read, tools/convert_pkg.py) and saves
	everything in it that is not script (classes, functions, properties, script text) to
	<OutFile>. The build then loads that file INTO the package it compiles
	(`#exec OBJ LOAD FILE=<OutFile> PACKAGE=<Package>`), so textures, palettes, procedural
	textures, sounds, meshes and fonts arrive as the game stored them, under their own names,
	instead of being re-imported from exported pictures and models.
-----------------------------------------------------------------------------*/

class UDS9AssetsCommandlet : public UCommandlet
{
	DECLARE_CLASS(UDS9AssetsCommandlet,UCommandlet,CLASS_Transient,Engine)
	void StaticConstructor() { LogToStdout = 1; IsClient = 0; IsEditor = 1; IsServer = 0; LazyLoad = 0; ShowErrorCount = 1; }
	INT Main( const TCHAR* Parms )
	{
		FString PkgName, OutFile;
		if( !ParseToken( Parms, PkgName, 0 ) || !ParseToken( Parms, OutFile, 0 ) ) appErrorf( TEXT("usage: ucc Engine.DS9Assets <Package> <OutFile>") );
		UObject* Pkg = UObject::LoadPackage( NULL, *PkgName, LOAD_NoWarn );
		if( !Pkg ) appErrorf( TEXT("cannot load %s"), *PkgName );
		INT Script = 0, Kept = 0; TMap<FString,INT> Kinds;
		for( FObjectIterator It; It; ++It )
		{
			if( !It->IsIn( Pkg ) ) continue;
			if( It->IsA( UField::StaticClass() ) || It->IsA( UTextBuffer::StaticClass() ) )
				{ It->ClearFlags( RF_Standalone | RF_Public ); It->SetFlags( RF_Transient ); Script++; }
			else if( !It->IsA( UPackage::StaticClass() ) )
				{ Kept++; INT* N = Kinds.Find( It->GetClass()->GetName() ); if( N ) (*N)++; else Kinds.Set( It->GetClass()->GetName(), 1 ); }
		}
		UBOOL Ok = Kept ? UObject::SavePackage( Pkg, NULL, RF_Standalone, *OutFile, GWarn ) : 0;
		FString List; for( TMap<FString,INT>::TIterator K(Kinds); K; ++K ) List += FString::Printf( TEXT(" %s %i"), *K.Key(), K.Value() );
		GWarn->Logf( TEXT("DS9Assets %s: %i script objects left out, %i objects kept (%s ) -> %s%s"), *PkgName, Script, Kept, *List, *OutFile, Kept ? (Ok ? TEXT("") : TEXT(" FAILED")) : TEXT(" (nothing to save)") );
		GIsRequestingExit = 1;
		return Ok || !Kept ? 0 : 1;
	}
};
IMPLEMENT_CLASS(UDS9AssetsCommandlet);
MAC_MODULE_CLASS(UDS9AssetsCommandlet);

DS9_DECLARE_VTABLE( _ZTV8UC3DMesh ) DS9_DECLARE_VTABLE( _ZTV8ULodMesh )
static size_t GC3DSlot = 0;
static void C3DHookCheck()
{
	void** T = DS9_VTABLE( ULodMesh, _ZTV8ULodMesh ); INT Lod = 0, Same = 0; void** Other = NULL;
	for( FObjectIterator It; It; ++It ) if( It->IsA( ULodMesh::StaticClass() ) ) { Lod++; void** V = *(void***)*It; if( V==T ) Same++; else if( !Other ) Other = V; }
#if DS9_WIN
	const char* Name = "?";
#else
	Dl_info I; const char* Name = dladdr( T[GC3DSlot], &I ) && I.dli_sname ? I.dli_sname : "?";
#endif
	fprintf( stderr, "DS9Native: GetFrame hook check: slot holds %s (%p %s); %d LodMeshes, %d with the patched vtable %p, another vtable %p (slot %p)\n",
		T[GC3DSlot]==(void*)C3DGetFrame ? "the hook" : "NOT the hook", T[GC3DSlot], Name, Lod, Same, T, Other, Other ? Other[GC3DSlot] : NULL );
}
__attribute__((constructor)) static void C3DMeshInit()
{
	typedef void (ULodMesh::*FPtr)( FVector*, INT, FCoords, AActor*, INT& );
	FPtr Ptr = &ULodMesh::GetFrame; size_t Slot = VSLOT(Ptr);
	// Every LodMesh goes through C3DGetFrame, which only acts on meshes that have C3D data (the game's meshes keep their
	// class, see tools/convert_pkg.py); the C3DMesh class of experiment E3 has its own copy of the vtable.
#if DS9_WIN
	void** Tables[1] = { DS9_VTABLE( ULodMesh, _ZTV8ULodMesh ) };      // (the C3DMesh class of experiment E3 is not used by the converted packages)
	for( int t=0; t<1; t++ )
#else
	void** Tables[2] = { DS9_VTABLE( ULodMesh, _ZTV8ULodMesh ), DS9_VTABLE( UC3DMesh, _ZTV8UC3DMesh ) };      // Itanium ABI: the address point follows offset-to-top and the type info
	for( int t=0; t<2; t++ )
#endif
	{
		void* Old = DS9SwapSlot( Tables[t], Slot, (void*)C3DGetFrame ); if( !GLodMeshGetFrame ) GLodMeshGetFrame = (FGetFrameABI)Old;
		typedef FBox (ULodMesh::*FBoxPtr)( const AActor*, UBOOL ); typedef FSphere (ULodMesh::*FSpherePtr)( const AActor*, UBOOL );
		FBoxPtr BP = &ULodMesh::GetRenderBoundingBox; FSpherePtr SP = &ULodMesh::GetRenderBoundingSphere;
		Old = DS9SwapSlot( Tables[t], VSLOT(BP), (void*)C3DGetRenderBoundingBox ); if( !GRealRenderBox ) GRealRenderBox = (FRenderBoxABI)Old;
		Old = DS9SwapSlot( Tables[t], VSLOT(SP), (void*)C3DGetRenderBoundingSphere ); if( !GRealRenderSphere ) GRealRenderSphere = (FRenderSphereABI)Old;
	}
	GC3DSlot = Slot; GC3DHookCheck = C3DHookCheck;
}

#include "DS9Shadow.h"                                    // projected character shadows (after C3DGetFrame, which poses them)
#include "DS9Coronas.h"                                   // coronas hidden by meshes (ULevel::SingleLineCheck hook, after DS9Shadow.h)
#include "DS9Sight.h"                                      // Bump2, movement constraints, sight lines that movers block
#include "DS9Walk.h"                                       // how the game's pawns walk: step heights, walls, reachable points
#include "DS9Extras.h"                                     // MoveTo2, the older dialogue scripts, the model viewer
#include "DS9Natives.h"                                    // the last natives that differ: MakeNoise, Visible(Colliding)Actors, Trace, actorReachable
#include "DS9Stasis.h"                                    // the original's actor shut-down when unseen (AActor::Tick)
// Menu size (the options windows): NAB RePumped's UI scaling, natives 747/748 here (Canvas.NabScaleBegin / NabScaleEnd):
// the UWindow tree draws on a virtual canvas and every 2D tile is scaled up (src/native/NabCompat/NabUIScale.cpp)
#define NAB_UISCALE_NATIVE_BEGIN 747
#define NAB_UISCALE_NATIVE_END   748
#include "NabUIScale.cpp"
#define DS9_UISCALE_IMPLEMENTED(n)            // (marks them implemented for build-layout.sh's stand-in list)
DS9_UISCALE_IMPLEMENTED(747)
DS9_UISCALE_IMPLEMENTED(748)

// Report at exit which stand-ins ran (the natives a test actually reached).
__attribute__((destructor)) static void DS9NativeReport()
{
	if( GPoses.Calls ) fprintf( stderr, "DS9Native: C3DMesh::GetFrame ran %d times\n", GPoses.Calls );
	if( NativeLog() ) for( int i=0; i<MAX_NATIVE; i++ ) if( GStandInCalls[i] && GStandIn[i] ) fprintf( stderr, "DS9Native: native %d called %d times\n", i, GStandInCalls[i] );
}
