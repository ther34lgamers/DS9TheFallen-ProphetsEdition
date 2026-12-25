/*=============================================================================
	DS9Climb.h: the player's ladder and ledge movement (the original's ACTVE_PlayerPawn physics, Engine.dll
	0x10368c80 and on).

	469e moves the player with its own APawn physics; the original's ACTVE_PlayerPawn::performPhysics had a function of
	its own for every mode. Here the walking and falling of 469e are kept (swimming is ported: "Water" below), and APawn::performPhysics is
	replaced in the vtables (as DS9Physics.h does for AActor's) for CTVE_PlayerPawn only:
	  * modes 13 Clambering, 14 Climbing (ladders), 15 Hanging run their ports (Hanging written functionally), then 469e's
	    function with Physics none for its tail (turning, MoveTimer, AvgPhysicsTime);
	  * after 469e's walking or falling, a probe in the direction of the player's acceleration does what the original's
	    physWalking (0x1036c0e0) and physFalling (0x1036f990) do when their move hits a wall: a ledge within reach starts
	    clambering (TestForLedge, eventChangePhysics(13)), falling past a ledge at hand height hangs on it (15), a ladder
	    surface starts climbing (CheckClimbing, (14)), the player turned to face the wall.
	Ported from the decompiles: CheckClimbing (0x1036e280), GetSurfaceInfo (0x10369280), GetNodeXOffsets (0x10369050),
	physClimbing (0x1036eb40), physClambering (0x1036dde0). TestForLedge (0x1036b1c0) is written from what the script and
	the other functions expect of it (LedgeHeight, HeadRoom, LedgeNormal, LedgeItem): its decompile loses most of its
	arguments. DS9_469E_CLIMB=1 keeps 469e's physics (comparisons); DS9_CLIMB_LOG=1 logs each start and end.

	A ladder is a BSP surface whose texture has TexTag 1 (TT_Ladder; the merged Texture class has the property;
	GetSurfaceInfo 0x10369280 calls such a hit "type 4").
	DS9_LADDER_LIST=1 logs every ladder surface of a level once (centre, normal, size), to place tests.
=============================================================================*/

static UByteProperty* DS9TexTagProp()
{
	static UByteProperty* P = NULL; static UBOOL T = 0;
	if( !T && FName::GetInitialized() ) { T = 1; P = FindField<UByteProperty>( UTexture::StaticClass(), TEXT("TexTag") ); }
	return P;
}
static BYTE DS9TexTag( UTexture* Tex )
{
	UByteProperty* P = DS9TexTagProp();
	return ( P && Tex ) ? *((BYTE*)Tex + P->Offset) : 0;
}

static void DS9ListLadders( ULevel* Level )
{
	static const char* On = getenv( "DS9_LADDER_LIST" ); if( !On ) return;
	static ULevel* Done = NULL; if( Done==Level || !Level->Model ) return; Done = Level;
	UModel* M = Level->Model; INT Count = 0;
	for( INT s=0; s<M->Surfs.Num(); s++ )
	{
		FBspSurf& S = M->Surfs(s); if( DS9TexTag( S.Texture )!=1 ) continue;
		FVector Lo( 1e9f, 1e9f, 1e9f ), Hi( -1e9f, -1e9f, -1e9f ); FVector Sum( 0, 0, 0 ); INT N = 0;
		for( INT k=0; k<S.Nodes.Num(); k++ )
		{
			FBspNode& Node = M->Nodes( S.Nodes(k) );
			for( INT v=0; v<Node.NumVertices; v++ )
			{
				FVector P = M->Points( M->Verts( Node.iVertPool + v ).pVertex );
				Lo.X = Min( Lo.X, P.X ); Lo.Y = Min( Lo.Y, P.Y ); Lo.Z = Min( Lo.Z, P.Z );
				Hi.X = Max( Hi.X, P.X ); Hi.Y = Max( Hi.Y, P.Y ); Hi.Z = Max( Hi.Z, P.Z ); Sum += P; N++;
			}
		}
		FVector Nrm = M->Vectors( S.vNormal ); FVector C = N ? Sum / N : FVector( 0, 0, 0 );
		fprintf( stderr, "DS9Ladder: surf %d %ls centre %.0f %.0f %.0f normal %.2f %.2f %.2f box %.0f..%.0f %.0f..%.0f %.0f..%.0f\n", s, S.Texture->GetName(),
			C.X, C.Y, C.Z, Nrm.X, Nrm.Y, Nrm.Z, Lo.X, Hi.X, Lo.Y, Hi.Y, Lo.Z, Hi.Z );
		Count++;
	}
	fprintf( stderr, "DS9Ladder: %d ladder surfaces in %ls\n", Count, Level->GetOuter()->GetName() );
}

// DS9_SURF_SCAN=<texture name part> (testing): the level's BSP surfaces whose texture name contains it, with their flags and
// every other surface on the same plane (coplanar surfaces fight in a depth-buffered renderer). Once per level.
static void DS9ScanSurfs( ULevel* Level )
{
	static const char* On = getenv( "DS9_SURF_SCAN" ); if( !On ) return;
	static ULevel* Done = NULL; if( Done==Level || !Level->Model ) return; Done = Level;
	UModel* M = Level->Model; INT N = 0;
	for( INT s=0; s<M->Surfs.Num() && N<40; s++ )
	{
		FBspSurf& S = M->Surfs(s); if( !S.Texture || !strstr( TCHAR_TO_ANSI(S.Texture->GetName()), On ) ) continue;
		const FVector Nm = M->Vectors( S.vNormal ); const FLOAT Dist = Nm | M->Points( S.pBase );
		fprintf( stderr, "DS9Surf: %d %ls flags 0x%08x nodes %d normal %.3f %.3f %.3f dist %.2f actor %ls\n", s, S.Texture->GetName(), (DWORD)S.PolyFlags, S.Nodes.Num(), Nm.X, Nm.Y, Nm.Z, Dist, S.Actor ? S.Actor->GetName() : TEXT("-") );
		for( INT k=0; k<S.Nodes.Num(); k++ )               // the node's coplanar chain (iPlane), from its head
		{
			const INT Me = S.Nodes(k); INT Head = Me;
			for( INT Guard=0; Guard<64; Guard++ ) { INT Prev = INDEX_NONE; for( INT j=0; j<M->Nodes.Num(); j++ ) if( M->Nodes(j).iPlane==Head ) { Prev = j; break; } if( Prev==INDEX_NONE ) break; Head = Prev; }
			fprintf( stderr, "DS9Surf:    node %d chain:", Me );
			for( INT j=Head, Pos=0; j!=INDEX_NONE && Pos<16; j = M->Nodes(j).iPlane, Pos++ )
			{ FBspSurf& C = M->Surfs( M->Nodes(j).iSurf ); fprintf( stderr, " [%d %d %ls]", Pos, j, C.Texture ? C.Texture->GetName() : TEXT("None") ); }
			fprintf( stderr, "\n" );
		}
		for( INT t=0; t<M->Surfs.Num(); t++ )
		{
			if( t==s ) continue; FBspSurf& T = M->Surfs(t); const FVector Tn = M->Vectors( T.vNormal );
			if( (Tn | Nm)<0.9999f || Abs( (Tn | M->Points( T.pBase )) - Dist )>0.5f ) continue;
			fprintf( stderr, "DS9Surf:    coplanar %d %ls flags 0x%08x dist %.3f\n", t, T.Texture ? T.Texture->GetName() : TEXT("None"), (DWORD)T.PolyFlags, (Tn | M->Points( T.pBase )) - Dist );
		}
		N++;
	}
}

// DS9_STAIR_SCAN=1 (testing): stairs between navigation points less than 400 apart and 40-250 apart in height: the floor
// sampled every 4 units along the line rises or falls in at least three steps of 6-24 units. Printed with a DS9_DEBUG_START
// value at the lower point facing up. Once per level.
static void DS9ScanStairs( ULevel* Level )
{
	static const char* On = getenv( "DS9_STAIR_SCAN" ); if( !On ) return;
	static ULevel* Done = NULL; if( Done==Level ) return; Done = Level;
	TArray<AActor*> Nav; INT Found = 0;
	for( INT i=0; i<Level->Actors.Num(); i++ ) { AActor* A = Level->Actors(i); if( A && A->IsA( ANavigationPoint::StaticClass() ) ) Nav.AddItem( A ); }
	for( INT i=0; i<Nav.Num() && Found<30; i++ )
		for( INT j=0; j<Nav.Num() && Found<30; j++ )
		{
			AActor* Lo = Nav(i); AActor* Hi = Nav(j); const FVector D = Hi->Location - Lo->Location;
			const FLOAT H = FVector( D.X, D.Y, 0 ).Size();
			if( D.Z<40.f || D.Z>250.f || H>400.f || H<D.Z * 0.8f ) continue;
			INT Steps = 0, Bad = 0; FLOAT Prev = 0.f; UBOOL HavePrev = 0;
			for( FLOAT t=0.f; t<=1.f; t += 4.f / H )
			{
				const FVector P = Lo->Location + D * t; FCheckResult F( 1.f );
				DS9LineCheck( Level, F, NULL, P - FVector( 0, 0, 160 ), P + FVector( 0, 0, 40 ), TRACE_Level );
				if( F.Time>=1.f ) { Bad++; continue; }
				if( HavePrev ) { const FLOAT S = F.Location.Z - Prev; if( S>=6.f && S<=24.f ) Steps++; else if( Abs( S )>24.f ) Bad++; }
				Prev = F.Location.Z; HavePrev = 1;
			}
			if( Steps<3 || Bad>2 ) continue;
			fprintf( stderr, "DS9Stairs: %ls (%.0f %.0f %.0f) up to %ls (%.0f %.0f %.0f), %d steps: DS9_DEBUG_START=\"%.0f %.0f %.0f %d\"\n", Lo->GetName(), Lo->Location.X, Lo->Location.Y, Lo->Location.Z,
				Hi->GetName(), Hi->Location.X, Hi->Location.Y, Hi->Location.Z, Steps, Lo->Location.X, Lo->Location.Y, Lo->Location.Z, (INT)(appAtan2( D.Y, D.X ) * 65536.f / (2.f * PI)) & 65535 );
			Found++;
		}
	fprintf( stderr, "DS9Stairs: %d navigation points, %d stairs\n", Nav.Num(), Found );
}

// DS9_LOWSPOT_SCAN=1 (testing): path nodes whose free height (floor to ceiling) fits a ducking player (66) but not a
// standing one (100), once per level
static void DS9ScanLowSpots( ULevel* Level, const FVector& Around )
{
	static const char* On = getenv( "DS9_LOWSPOT_SCAN" ); if( !On ) return;
	static ULevel* Done = NULL; if( Done==Level ) return; Done = Level; INT N = 0, Nodes = 0;
	for( INT i=0; i<Level->Actors.Num() && N<40; i++ )
	{
		AActor* A = Level->Actors(i); if( !A || !A->IsA( ANavigationPoint::StaticClass() ) ) continue; Nodes++;
		FCheckResult D( 1.f ), U( 1.f );
		DS9LineCheck( Level, D, NULL, A->Location - FVector( 0, 0, 200 ), A->Location, TRACE_Movers | TRACE_Level );
		DS9LineCheck( Level, U, NULL, A->Location + FVector( 0, 0, 200 ), A->Location, TRACE_Movers | TRACE_Level );
		if( D.Time>=1.f || U.Time>=1.f ) continue;
		FLOAT Free = U.Location.Z - D.Location.Z;
		if( Free>66.f && Free<100.f ) { fprintf( stderr, "DS9LowSpot: %ls at %.0f %.0f %.0f free %.0f (floor %.0f)\n", A->GetName(), A->Location.X, A->Location.Y, A->Location.Z, Free, D.Location.Z ); N++; }
	}
	fprintf( stderr, "DS9LowSpot: %d navigation points, %d low\n", Nodes, N );
	// then a grid over the level (64 units), points inside the world only
	UModel* M = Level->Model; if( !M || !M->Points.Num() ) return;
	FVector Lo( 1e9f, 1e9f, 1e9f ), Hi( -1e9f, -1e9f, -1e9f );
	Lo = Around - FVector( 1500, 1500, 400 ); Hi = Around + FVector( 1500, 1500, 400 );       // (around the player: a whole level takes too long)
	INT G = 0;
	for( FLOAT X = Lo.X; X<Hi.X && G<20; X += 32.f )
		for( FLOAT Y = Lo.Y; Y<Hi.Y && G<20; Y += 32.f )
			for( FLOAT Z = Lo.Z + 32.f; Z<Hi.Z && G<20; Z += 64.f )
			{
				FVector C( X, Y, Z ); FCheckResult D( 1.f ), U( 1.f );
				DS9LineCheck( Level, D, NULL, C - FVector( 0, 0, 120 ), C, TRACE_Level );
				if( D.Time<=0.f || D.Time>=1.f || D.Normal.Z<0.9f ) continue;
				DS9LineCheck( Level, U, NULL, C + FVector( 0, 0, 120 ), C, TRACE_Level );
				if( U.Time<=0.f || U.Time>=1.f ) continue;
				const FLOAT Free = U.Location.Z - D.Location.Z;
				if( Free>70.f && Free<95.f ) { fprintf( stderr, "DS9LowSpot: grid %.0f %.0f floor %.0f free %.0f\n", X, Y, D.Location.Z, Free ); G++; }
			}
	fprintf( stderr, "DS9LowSpot: grid done, %d\n", G );
	if( getenv( "DS9_LOWSPOT_ROW" ) )                        // "Y Z": the same along X at Y (testing)
	{
		FLOAT CY, CZ; if( sscanf( getenv( "DS9_LOWSPOT_ROW" ), "%f %f", &CY, &CZ )==2 )
			for( FLOAT X = Around.X - 1500.f; X<Around.X + 1500.f; X += 16.f )
			{
				FVector C( X, CY, CZ ); FCheckResult D( 1.f ), U( 1.f );
				DS9LineCheck( Level, D, NULL, C - FVector( 0, 0, 300 ), C, TRACE_Level ); DS9LineCheck( Level, U, NULL, C + FVector( 0, 0, 300 ), C, TRACE_Level );
				fprintf( stderr, "DS9Row: x %.0f floor %.0f ceil %.0f (d %.2f u %.2f)\n", X, D.Location.Z, U.Location.Z, D.Time, U.Time );
			}
	}
	if( getenv( "DS9_LOWSPOT_COLUMN" ) )                     // "X Z": free height along Y at X, from Z down (testing)
	{
		FLOAT CX, CZ; if( sscanf( getenv( "DS9_LOWSPOT_COLUMN" ), "%f %f", &CX, &CZ )==2 )
			for( FLOAT Y = Around.Y - 1500.f; Y<Around.Y + 1500.f; Y += 32.f )
			{
				FVector C( CX, Y, CZ ); FCheckResult D( 1.f ), U( 1.f );
				DS9LineCheck( Level, D, NULL, C - FVector( 0, 0, 300 ), C, TRACE_Level ); DS9LineCheck( Level, U, NULL, C + FVector( 0, 0, 300 ), C, TRACE_Level );
				fprintf( stderr, "DS9Column: y %.0f floor %.0f ceil %.0f (d %.2f u %.2f)\n", Y, D.Location.Z, U.Location.Z, D.Time, U.Time );
			}
	}
}

// CTVE_PlayerPawn's variables, by name
struct FClimbVars { UClass* Class; INT LedgeItem, LedgeHeight, LedgeDepth, HeadRoom, LedgeNormal, FloorNormal, LocationOffset, PivotOffset, DodgeClickTimer, StandCollisionHeight, DuckCollisionHeight, ArmCollisionHeight, HandCollisionHeight, CollisionHeightOverride, ForceDuckLocation; UBOOL Ok; };
static const FClimbVars* ClimbVars()
{
	static FClimbVars V; static UBOOL Tried = 0;
	if( !Tried && FName::GetInitialized() )
	{
		V.Class = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") ); if( !V.Class ) return NULL;
		Tried = 1; V.Ok = 1;
		struct L { static INT Off( FClimbVars& V, const TCHAR* N ) { UProperty* P = FindField<UProperty>( V.Class, N ); if( !P ) { V.Ok = 0; fprintf( stderr, "DS9Climb: no %ls\n", N ); return 0; } return P->Offset; } };
		V.LedgeItem = L::Off( V, TEXT("LedgeItem") ); V.LedgeHeight = L::Off( V, TEXT("LedgeHeight") ); V.LedgeDepth = L::Off( V, TEXT("LedgeDepth") );
		V.HeadRoom = L::Off( V, TEXT("HeadRoom") ); V.LedgeNormal = L::Off( V, TEXT("LedgeNormal") ); V.FloorNormal = L::Off( V, TEXT("FloorNormal") );
		V.LocationOffset = L::Off( V, TEXT("LocationOffset") ); V.PivotOffset = L::Off( V, TEXT("PivotOffset") ); V.DodgeClickTimer = L::Off( V, TEXT("DodgeClickTimer") );
		V.StandCollisionHeight = L::Off( V, TEXT("StandCollisionHeight") ); V.DuckCollisionHeight = L::Off( V, TEXT("DuckCollisionHeight") );
		V.ArmCollisionHeight = L::Off( V, TEXT("ArmCollisionHeight") ); V.HandCollisionHeight = L::Off( V, TEXT("HandCollisionHeight") );
		V.CollisionHeightOverride = L::Off( V, TEXT("CollisionHeightOverride") ); V.ForceDuckLocation = L::Off( V, TEXT("ForceDuckLocation") );
	}
	return V.Ok ? &V : NULL;
}
template<class T> static T& CV( AActor* A, INT Off ) { return *(T*)((BYTE*)A + Off); }
static INT ClimbLog() { static INT L = -1; if( L<0 ) L = getenv( "DS9_CLIMB_LOG" ) ? atoi( getenv( "DS9_CLIMB_LOG" ) ) : 0; return L; }

// SingleLineCheck with an extent, in the engine's convention (DS9LineCheck in Splines.h has none)
static UBOOL DS9LineCheckExtent( ULevel* Level, FCheckResult& Hit, AActor* Source, const FVector& End, const FVector& Start, DWORD Flags, FVector Extent )
{
	typedef UBOOL (ULevel::*FMember)( FCheckResult&, AActor*, const FVector&, const FVector&, DWORD, FVector, BYTE );
	typedef UBOOL (*FReal)( ULevel*, FCheckResult*, AActor*, const FVector*, const FVector*, DWORD, FVector*, BYTE );
	FMember M = &ULevel::SingleLineCheck;
#if DS9_WIN
	return (Level->*M)( Hit, Source, End, Start, Flags, Extent, 0 );
#else
	return ((FReal)(*(void***)Level)[VSLOT(M)])( Level, &Hit, Source, &End, &Start, Flags, &Extent, 0 );
#endif
}

// GetSurfaceInfo (0x10369280): 0 nothing, 1 an actor, 2 a mover, 3 the level, 4 a ladder (a BSP surface with TexTag 1)
static INT DS9SurfaceType( AActor* P, const FCheckResult& Hit )
{
	if( !Hit.Actor || Hit.Item<0 ) return 0;
	if( Hit.Actor->IsA( ALevelInfo::StaticClass() ) )
	{
		UModel* M = P->XLevel ? P->XLevel->Model : NULL; if( !M || Hit.Item>=M->Nodes.Num() ) return 3;
		INT S = M->Nodes( Hit.Item ).iSurf; if( S<0 || S>=M->Surfs.Num() ) return 3;
		return DS9TexTag( M->Surfs( S ).Texture )==1 ? 4 : 3;
	}
	return Hit.Actor->IsA( AMover::StaticClass() ) ? 2 : 1;
}

// eventChangePhysics (the player script's ChangePhysics( EPhysics ): SetPhysics and the state that goes with it)
static UBOOL DS9ChangePhysics( APawn* P, BYTE NewPhysics )
{
	static FName N( TEXT("ChangePhysics") ); UFunction* F = P->FindFunction( N );
	if( ClimbLog() ) fprintf( stderr, "DS9Climb: %.3f %ls ChangePhysics(%d) from %d at %.0f %.0f %.0f\n", P->Level->TimeSeconds, P->GetName(), NewPhysics, P->Physics, P->Location.X, P->Location.Y, P->Location.Z );
	if( !F ) { P->setPhysics( NewPhysics ); return 1; }
	struct { BYTE NewPhysics; BITFIELD ReturnValue; } Parms = { NewPhysics, 0 };
	P->ProcessEvent( F, &Parms ); return Parms.ReturnValue!=0;
}

// GetNodeXOffsets (0x10369050): the hit node's vertices along the wall's side axis, relative to the player
static void DS9NodeXOffsets( AActor* P, const FCheckResult& Hit, FLOAT& Lo, FLOAT& Hi )
{
	Lo = 99999.f; Hi = -99999.f;
	UModel* M = P->XLevel->Model; if( Hit.Item<0 || Hit.Item>=M->Nodes.Num() ) return;
	FVector HN = Hit.Normal; FVector Y = (GMath.UnitCoords / HN.Rotation()).YAxis;
	FBspNode& N = M->Nodes( Hit.Item );
	for( INT v=0; v<N.NumVertices; v++ )
	{
		FLOAT D = (M->Points( M->Verts( N.iVertPool + v ).pVertex ) - P->Location) | Y;
		Lo = Min( Lo, D ); Hi = Max( Hi, D );
	}
}

// a ladder surface CollisionRadius x 1.6 ahead (Dir) at height Dz from the centre (CheckClimbing's traces: level and movers)
static UBOOL DS9LadderAhead( AActor* P, const FVector& Dir, FLOAT Dz )
{
	FCheckResult H( 1.f ); FVector Start = P->Location + FVector( 0, 0, Dz );
	DS9LineCheck( P->XLevel, H, P, Start + Dir, Start, TRACE_Movers | TRACE_Level );
	return H.Time<1.f && DS9SurfaceType( P, H )==4;
}

// CheckClimbing (0x1036e280): bUseHit - a wall the player ran into: a vertical ladder surface faced and moved into, the
// player brought to it and centred on it (12 units of ladder on each side); otherwise ahead along the facing. bFeet,
// bMid, bHead: a ladder must be there at the feet (CollisionHeight - 4 below the centre), the centre, the head.
static UBOOL DS9CheckClimbing( APawn* P, const FCheckResult& Hit, FVector Delta, UBOOL bUseHit, UBOOL bFeet, UBOOL bMid, UBOOL bHead )
{
	if( ((APlayerPawn*)P)->bIsCrouching ) return 0;
	const FVector Fwd = (GMath.UnitCoords / P->Rotation).XAxis; FVector Dir;
	if( !bUseHit ) Dir = Fwd * (P->CollisionRadius * 1.6f);
	else
	{
		if( DS9SurfaceType( P, Hit )!=4 ) return 0;
		if( Hit.Normal.Z<-0.1f || Hit.Normal.Z>0.1f ) return 0;
		if( (Delta.SafeNormal() | Hit.Normal)>0.85f ) return 0;
		if( (Fwd | Hit.Normal)>0.85f ) return 0;
		Dir = -Hit.Normal * (P->CollisionRadius * 1.6f);
	}
	const FLOAT Off = P->CollisionHeight - 4.f;
	if( bFeet && !DS9LadderAhead( P, Dir, -Off ) ) return 0;
	if( bMid && !DS9LadderAhead( P, Dir, 0.f ) ) return 0;
	if( bHead && !DS9LadderAhead( P, Dir, Off ) ) return 0;
	if( bUseHit )
	{
		const FClimbVars* V = ClimbVars();
		FCheckResult H( 1.f ); DS9MoveActor( P, Dir, P->Rotation, H );
		FLOAT Lo, Hi; DS9NodeXOffsets( P, Hit, Lo, Hi );
		FLOAT Corr = 0.f; if( Lo>-12.f ) Corr = Lo + 12.f; else if( Hi<12.f ) Corr = Hi - 12.f;
		Corr = -Corr;
		FVector Move = Hit.Normal * 2.f + FVector( Hit.Normal.Y, -Hit.Normal.X, 0.f ) * Corr;
		FVector Before = P->Location, Old = P->OldLocation;
		DS9FarMoveActor( P, P->Location + Move, 0, 0 );
		P->OldLocation = Old;
		if( V && P->Location!=Before ) CV<FVector>( P, V->LocationOffset ) += Before - P->Location;     // the view eases over the jump
	}
	return 1;
}

// processLanded (0x1036f850), without the rest of the tick's walk: FloorNormal, Landed, walking
static void DS9ClimbLanded( APawn* P, const FVector& N, AActor* HitActor )
{
	const FClimbVars* V = ClimbVars(); if( V ) CV<FVector>( P, V->FloorNormal ) = N;
	P->eventLanded( N ); if( P->bDeleteMe ) return;
	P->setPhysics( PHYS_Walking, HitActor );
}

// TestForLedge (0x1036b1c0), functionally: a wall ahead (vertical, pushed into, faced) whose top is a floor above the
// player's step height and within the clamber's reach, with standing or ducking room above it, footing a radius deep, and
// a clear way up. Sets LedgeHeight (the top), HeadRoom (half the free height there, as the collision heights), LedgeNormal,
// LedgeItem, LedgeDepth.
static UBOOL LedgeNo( INT Why, APawn* P ) { if( ClimbLog()>1 ) fprintf( stderr, "DS9Climb: %.3f no ledge (%d) at %.0f %.0f %.0f\n", P->Level->TimeSeconds, Why, P->Location.X, P->Location.Y, P->Location.Z ); return 0; }
static UBOOL DS9TestForLedge( APawn* P, const FCheckResult& Hit, const FVector& Dir )
{
	const FClimbVars* V = ClimbVars(); if( !V || ((APlayerPawn*)P)->bIsCrouching ) return LedgeNo( 1, P );
	const FVector N = Hit.Normal; if( N.Z<-0.1f || N.Z>0.1f ) return LedgeNo( 2, P );
	FVector D2 = Dir; if( (D2.SafeNormal() | N)>-0.85f ) return LedgeNo( 3, P );
	if( ((GMath.UnitCoords / P->Rotation).XAxis | N)>-0.85f ) return LedgeNo( 4, P );
	const FLOAT R = P->CollisionRadius, H = P->CollisionHeight, Feet = P->Location.Z - H;
	const FLOAT Reach = 110.f, Step = Max( P->MaxStepHeight, 4.f );
	const FVector In = FVector( -N.X, -N.Y, 0.f ).SafeNormal();
	// the top, two radii ahead (as the original's: twice the class's default CollisionRadius; a ladder can stand a few
	// units in front of the floor it leads to)
	const FVector Over = P->Location + In * (2.f * P->GetClass()->GetDefaultActor()->CollisionRadius);
	FCheckResult T( 1.f );
	DS9LineCheck( P->XLevel, T, P, FVector( Over.X, Over.Y, Feet + Step ), FVector( Over.X, Over.Y, Feet + Reach + 2.f ), TRACE_Movers | TRACE_Level );
	if( T.Time>=1.f || T.Time<=0.f || T.Normal.Z<0.7f )
	{
		if( ClimbLog()>2 ) fprintf( stderr, "DS9Climb: top trace at %.0f %.0f from %.0f to %.0f: time %.2f normal %.2f %.2f %.2f hit %.0f; N %.2f %.2f %.2f feet %.0f\n", Over.X, Over.Y, Feet + Reach + 2.f, Feet + Step,
			T.Time, T.Normal.X, T.Normal.Y, T.Normal.Z, T.Location.Z, N.X, N.Y, N.Z, Feet );
		return LedgeNo( 5, P );
	}
	const FLOAT Top = T.Location.Z; if( Top - Feet<=Step + 1.f ) return LedgeNo( 6, P );
	// footing a radius further in, at the same height
	FCheckResult F( 1.f ); const FVector Deep = Over + In * R;
	DS9LineCheck( P->XLevel, F, P, FVector( Deep.X, Deep.Y, Top - 8.f ), FVector( Deep.X, Deep.Y, Top + 8.f ), TRACE_Movers | TRACE_Level );
	if( F.Time>=1.f || F.Time<=0.f || F.Normal.Z<0.7f ) return LedgeNo( 7, P );
	// room above the top
	FCheckResult C( 1.f ); const FLOAT Want = 2.f * CV<FLOAT>( P, V->StandCollisionHeight ) + 2.f;
	DS9LineCheck( P->XLevel, C, P, FVector( Deep.X, Deep.Y, Top + Want ), FVector( Deep.X, Deep.Y, Top + 1.f ), TRACE_Movers | TRACE_Level );
	const FLOAT Room = C.Time<1.f ? C.Location.Z - Top : Want;
	if( Room * 0.5f<CV<FLOAT>( P, V->DuckCollisionHeight ) ) return LedgeNo( 8, P );
	// the way up beside the wall
	FCheckResult U( 1.f );
	DS9LineCheckExtent( P->XLevel, U, P, FVector( P->Location.X, P->Location.Y, Top + H + 1.f ), P->Location, TRACE_Movers | TRACE_Level, FVector( R, R, H ) );
	if( U.Time<1.f ) return LedgeNo( 9, P );
	CV<FLOAT>( P, V->LedgeHeight ) = Top; CV<FLOAT>( P, V->HeadRoom ) = Room * 0.5f; CV<FVector>( P, V->LedgeNormal ) = N;
	CV<INT>( P, V->LedgeItem ) = Hit.Item; CV<FLOAT>( P, V->LedgeDepth ) = R;
	if( ClimbLog() ) fprintf( stderr, "DS9Climb: ledge %.0f above the feet, room %.0f\n", Top - Feet, Room );
	return 1;
}

// The top of a ledge just past a wall's face (In: into the wall) from Pos, between Lo and Hi: a floor (normal up)
static UBOOL DS9LedgeTopAt( APawn* P, const FVector& Pos, const FVector& In, FLOAT Lo, FLOAT Hi, FLOAT& Top )
{
	const FVector Over = Pos + In * (P->CollisionRadius + 6.f); FCheckResult T( 1.f );
	DS9LineCheck( P->XLevel, T, P, FVector( Over.X, Over.Y, Lo ), FVector( Over.X, Over.Y, Hi ), TRACE_Movers | TRACE_Level );
	if( T.Time>=1.f || T.Time<=0.f || T.Normal.Z<0.7f ) return 0;
	Top = T.Location.Z; return 1;
}

// Hanging (mode 15), functionally (the original's TestForHangLedge 0x1036eff0 and TestForHandHold 0x1036ac80 are not
// read): while falling (not rising), a wall faced and pushed into whose top is within the hands' reach (from the head up
// to ArmCollisionHeight + HandCollisionHeight above it) is grabbed: the player hangs with its hands on the top, facing the
// wall; LedgeHeight, LedgeNormal, LedgeDepth (footing a radius deep: R, else 0) and HeadRoom are set for the pull-up
// (the script's PlayerHanging: forward clambers when LedgeDepth > 0.7 R and there is room, back or jump lets go).
static UBOOL DS9TestForHang( APawn* P, const FCheckResult& Hit, const FVector& Dir )
{
	const FClimbVars* V = ClimbVars(); if( !V || ((APlayerPawn*)P)->bIsCrouching || P->Velocity.Z>0.f ) return 0;
	const FVector N = Hit.Normal; if( N.Z<-0.1f || N.Z>0.1f ) return 0;
	FVector D2 = Dir; if( (D2.SafeNormal() | N)>-0.7f ) return 0;
	if( ((GMath.UnitCoords / P->Rotation).XAxis | N)>-0.7f ) return 0;
	const FVector In = FVector( -N.X, -N.Y, 0.f ).SafeNormal();
	const FLOAT Head = P->Location.Z + P->CollisionHeight, Arms = CV<FLOAT>( P, V->ArmCollisionHeight ) + CV<FLOAT>( P, V->HandCollisionHeight );
	FLOAT Top; if( !DS9LedgeTopAt( P, P->Location, In, Head - 2.f, Head + Arms + 4.f, Top ) ) return 0;
	// footing and room on top
	FLOAT Foot; const FVector Deep = P->Location + In * P->CollisionRadius;
	const UBOOL Deep2 = DS9LedgeTopAt( P, Deep, In, Top - 8.f, Top + 8.f, Foot );
	FCheckResult C( 1.f ); const FVector Over = P->Location + In * (2.f * P->CollisionRadius + 6.f); const FLOAT Want = 2.f * CV<FLOAT>( P, V->StandCollisionHeight ) + 2.f;
	DS9LineCheck( P->XLevel, C, P, FVector( Over.X, Over.Y, Top + Want ), FVector( Over.X, Over.Y, Top + 1.f ), TRACE_Movers | TRACE_Level );
	const FLOAT Room = C.Time<1.f ? C.Location.Z - Top : Want;
	// hands on the top
	FCheckResult M( 1.f ); DS9MoveActor( P, FVector( 0, 0, Top - CV<FLOAT>( P, V->ArmCollisionHeight ) - P->CollisionHeight - P->Location.Z ), P->Rotation, M );
	CV<FLOAT>( P, V->LedgeHeight ) = Top; CV<FVector>( P, V->LedgeNormal ) = N; CV<INT>( P, V->LedgeItem ) = Hit.Item;
	CV<FLOAT>( P, V->LedgeDepth ) = Deep2 ? P->CollisionRadius : 0.f; CV<FLOAT>( P, V->HeadRoom ) = Room * 0.5f;
	if( ClimbLog() ) fprintf( stderr, "DS9Climb: hang on a ledge at %.0f (head %.0f), depth %s, room %.0f\n", Top, Head, Deep2 ? "yes" : "no", Room );
	return 1;
}

// physHanging (0x1036f3f0), functionally: sideways (the script's PlayerHanging sets Acceleration from the strafe) where the
// ledge goes on at the same height; the ledge gone (a mover, say): Falling
static void DS9PhysHanging( APawn* P, FLOAT Dt )
{
	const FClimbVars* V = ClimbVars(); if( !V ) return;
	const FVector N = CV<FVector>( P, V->LedgeNormal ); const FVector In = FVector( -N.X, -N.Y, 0.f ).SafeNormal();
	const FLOAT Top = CV<FLOAT>( P, V->LedgeHeight ); FLOAT T;
	FVector Delta( P->Acceleration.X * Dt, P->Acceleration.Y * Dt, 0.f );
	if( !Delta.IsNearlyZero() && DS9LedgeTopAt( P, P->Location + Delta, In, Top - 6.f, Top + 6.f, T ) )
	{
		FCheckResult Hit( 1.f ); DS9MoveActor( P, Delta, P->Rotation, Hit );
	}
	else if( !DS9LedgeTopAt( P, P->Location, In, Top - 6.f, Top + 6.f, T ) ) { P->eventFalling(); return; }
	if( Dt>0.f ) P->Velocity = (P->Location - P->OldLocation) / Dt;
}

// The forced duck of TestForLedge (0x1036b1c0's other outcome), functionally: walking into something the standing
// player does not fit under but a ducking one does (a duct, a low door): bIsCrouching, CollisionHeightOverride (the
// standing height, kept if set), ForceDuckLocation (the ducked centre). The script's HandleCrouching ducks, and stands up
// by itself 20 units further on when there is room.
static UBOOL DS9TestForDuck( APawn* P, const FVector& Dir )
{
	const FClimbVars* V = ClimbVars(); APlayerPawn* PP = (APlayerPawn*)P; if( !V || PP->bIsCrouching ) return 0;
	const FLOAT R = P->CollisionRadius, H = P->CollisionHeight, DH = CV<FLOAT>( P, V->DuckCollisionHeight ); if( DH>=H - 1.f ) return 0;
	const FVector Low = P->Location - FVector( 0, 0, H - DH );
	FCheckResult D( 1.f );
	DS9LineCheckExtent( P->XLevel, D, P, Low + Dir * (R + 8.f), Low, TRACE_Movers | TRACE_Level, FVector( R, R, DH ) );
	if( D.Time<1.f ) return 0;                                                       // a ducking player is stopped too
	if( CV<FLOAT>( P, V->CollisionHeightOverride )==0.f ) CV<FLOAT>( P, V->CollisionHeightOverride ) = H;
	CV<FVector>( P, V->ForceDuckLocation ) = Low; PP->bIsCrouching = 1;
	if( ClimbLog() ) fprintf( stderr, "DS9Climb: %.3f %ls ducks under a low ceiling at %.0f %.0f %.0f\n", P->Level->TimeSeconds, P->GetName(), P->Location.X, P->Location.Y, P->Location.Z );
	return 1;
}

#include "DS9Ledge.h"

// physClimbing (0x1036eb40): the ladder; Acceleration (the script's PlayerClimbing sets it) x dt
static void DS9PhysClimbing( APawn* P, FLOAT Dt )
{
	const FVector Delta = P->Acceleration * Dt; FCheckResult Hit( 1.f );
	const UBOOL Up = Delta.Z>0.f, Down = Delta.Z<0.f;
	if( DS9CheckClimbing( P, Hit, Delta, 0, Down, 0, Up ) )
	{
		DS9MoveActor( P, Delta, P->Rotation, Hit );
		if( Hit.Time<1.f && Hit.Normal.Z>0.f ) { P->Velocity.Z = 0.f; DS9ClimbLanded( P, Hit.Normal, Hit.Actor ); return; }
	}
	else if( !Up ) { if( DS9ChangePhysics( P, PHYS_Falling ) ) return; }           // past the ladder's foot: off it
	else
	{
		const FVector Fwd = (GMath.UnitCoords / P->Rotation).XAxis;                 // past its top: into the wall, onto the ledge
		DS9MoveActor( P, Fwd * 4.f, P->Rotation, Hit );
		FLOAT Out;
		if( Hit.Time<1.f && (DS9LedgeFunctional() ? DS9TestForLedge( P, Hit, Fwd ) : DS9TestForLedgeOrig( P, Hit, Fwd * 4.f, Out )) ) { if( DS9ChangePhysics( P, 13 ) ) return; }
	}
	if( Dt>0.f ) P->Velocity = (P->Location - P->OldLocation) / Dt;
}

// physClambering (0x1036dde0): up at DodgeClickTimer units a second (the script's PlayClambering sets it) until the feet
// are above LedgeHeight, then onto the ledge
static void DS9PhysClambering( APawn* P, FLOAT Dt )
{
	const FClimbVars* V = ClimbVars(); if( !V ) return;
	P->Acceleration = FVector( 0, 0, 0 ); P->Velocity = FVector( 0, 0, 0 );
	const FLOAT Rate = CV<FLOAT>( P, V->DodgeClickTimer ); FCheckResult Hit( 1.f );
	if( Rate>0.f )
	{
		DS9MoveActor( P, FVector( 0, 0, Rate * Dt ), P->Rotation, Hit );
		if( Hit.Time<1.f ) { DS9ChangePhysics( P, PHYS_Falling ); return; }
	}
	const FLOAT Depth = P->Location.Z - P->CollisionHeight - CV<FLOAT>( P, V->LedgeHeight );
	if( Depth<0.f ) return;
	const FVector Fwd = (GMath.UnitCoords / P->Rotation).XAxis;
	if( Rate<=0.f )
	{
		DS9MoveActor( P, Fwd * (120.f * Dt), P->Rotation, Hit );
		if( Hit.Time>=1.f ) return;
		if( ClimbLog()>1 ) fprintf( stderr, "DS9Climb: clamber blocked at %.0f %.0f %.0f (height %.1f) by %ls, normal %.2f %.2f %.2f\n", P->Location.X, P->Location.Y, P->Location.Z, P->CollisionHeight,
			Hit.Actor ? Hit.Actor->GetName() : TEXT("none"), Hit.Normal.X, Hit.Normal.Y, Hit.Normal.Z );
		DS9ChangePhysics( P, PHYS_Walking );
	}
	else
	{
		DS9MoveActor( P, Fwd * 4.f, P->Rotation, Hit );
		if( ClimbLog()>1 ) fprintf( stderr, "DS9Climb: clamber top at %.0f %.0f %.0f (height %.1f, depth %.1f): forward hit %.2f %ls\n", P->Location.X, P->Location.Y, P->Location.Z, P->CollisionHeight, Depth, Hit.Time, Hit.Actor ? Hit.Actor->GetName() : TEXT("none") );
		if( Hit.Time<1.f && Depth<=4.f ) return;
		P->eventLanded( FVector( 0, 0, 0 ) );
	}
}

// After 469e's walking or falling: what the original's do when their move hits a wall
static void DS9ClimbProbe( APawn* P, FLOAT Dt, BYTE Mode )
{
	if( !DS9LedgeFunctional() )
	{
		// the original's: walking asks TestForLedge from the player's stepUp (DS9Walk.h -> DS9WalkBlocked); falling looks for a
		// ladder or a ledge to hang from with every move (physFalling 0x103700d8, here once a frame after 469e's falling)
		if( Mode==PHYS_Falling ) DS9FallHang( P, P->Velocity + (P->Region.Zone ? P->Region.Zone->ZoneVelocity : FVector( 0, 0, 0 )) );
		return;
	}
	FVector A( P->Acceleration.X, P->Acceleration.Y, 0.f ); if( A.SizeSquared()<1.f ) return;
	const FVector Dir = A.SafeNormal();
	FCheckResult Hit( 1.f );
	DS9LineCheckExtent( P->XLevel, Hit, P, P->Location + Dir * 4.f, P->Location, TRACE_Movers | TRACE_Level, FVector( P->CollisionRadius, P->CollisionRadius, P->CollisionHeight ) );
	if( Hit.Time>=1.f || !Hit.Actor ) return;
	const FVector Delta = Dir * (P->GroundSpeed * Dt);
	if( Mode==PHYS_Walking && DS9TestForLedge( P, Hit, Dir ) )
	{
		P->Rotation = (-Hit.Normal).Rotation(); P->Rotation.Pitch = 0; P->Rotation.Roll = 0;
		DS9ChangePhysics( P, 13 ); return;
	}
	if( Mode==PHYS_Walking && DS9TestForDuck( P, Dir ) ) return;
	if( Mode==PHYS_Falling && DS9TestForHang( P, Hit, Dir ) )
	{
		P->Velocity = FVector( 0, 0, 0 ); P->Rotation = (-Hit.Normal).Rotation(); P->Rotation.Pitch = 0; P->Rotation.Roll = 0;
		DS9ChangePhysics( P, 15 ); return;
	}
	if( Hit.Item>=0 && DS9CheckClimbing( P, Hit, Delta, 1, 0, 1, 1 ) )
	{
		P->Rotation = (-Hit.Normal).Rotation(); P->Rotation.Pitch = 0; P->Rotation.Roll = 0;
		DS9ChangePhysics( P, 14 );
	}
}

/*-----------------------------------------------------------------------------
	The original's walking feel (session 23): ACTVE_PlayerPawn::calcVelocity (0x1036d5xx, export 0x103048cc) and the
	acceleration steps at the start of physWalking (0x1036c0e0). 469e's physWalking, physSwimming and physFlying call
	calcVelocity (Linux: through the PLT, so the symbol is interposed; Windows: an inline hook); for CTVE_PlayerPawn it is
	the original's, every other pawn keeps 469e's. The original's differs from UT's:
	  * the speed limit: pure strafing (left or right, neither forward nor back) 0.8 (walking or crouching 0.5), backing up
	    0.8, crawling (bIsCrawling) 0.75 on top;
	  * the acceleration cap: AccelRate, walking or crouching 0.3 AccelRate (UT caps the speed at 0.3 instead);
	  * walking or crouching above 0.3 of the limit: the speed eases down (1 - 2 friction dt) to it, not clamped;
	  * braking (no acceleration): Velocity -= 2 Velocity dt friction, stopped when it reverses or |V|^2 < 5.
	physWalking's first steps, before 469e's walking runs: a touched CTVE_NavigationAssist with bNarrowOpening (a narrow
	doorway) keeps the player on its X axis (the acceleration projected on it, plus the offset to the axis line / dt);
	standing on a pawn pushes off it (100 away from it); Acceleration.Z = 0. Not ported (469e's are used): physWalking's
	own move/step-down loop and floor rules, physFalling, physSwimming. DS9_469E_WALK=1 keeps 469e's for the player too.
-----------------------------------------------------------------------------*/
static INT DS9OriginalWalkOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_WALK" ) && atoi( getenv( "DS9_469E_WALK" ) )==1; return O; }
static INT DS9StairPopOn() { static INT O = -1; if( O<0 ) O = getenv( "DS9_STAIR_POP" ) && atoi( getenv( "DS9_STAIR_POP" ) )==1; return O; }   // 1: no step smoothing (comparisons)
static void DS9PlayerCalcVelocity( APawn* P, const FVector& AccelDir, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake )
{
	APlayerPawn* PP = (APlayerPawn*)P;
	static UBoolProperty* Crawl = NULL; static INT T = 0;
	if( !T++ ) { const FClimbVars* V = ClimbVars(); Crawl = V ? FindField<UBoolProperty>( V->Class, TEXT("bIsCrawling") ) : NULL; }
	const UBOOL Slow = PP->bIsWalking || PP->bIsCrouching;
	if( (!PP->bWasLeft && !PP->bWasRight) || PP->bWasForward || PP->bWasBack ) { if( !PP->bWasForward && PP->bWasBack ) MaxSpeed *= 0.8f; }
	else MaxSpeed *= Slow ? 0.5f : 0.8f;
	if( Crawl && (*(DWORD*)((BYTE*)P + Crawl->Offset) & Crawl->BitMask) ) MaxSpeed *= 0.75f;
	const FLOAT Fluid = (FLOAT)bFluid, Effective = Max( Fluid, Friction );
	if( bBrake && P->Acceleration.IsZero() )
	{
		const FVector Old = P->Velocity;
		P->Velocity = P->Velocity - P->Velocity * 2.f * Dt * Effective;
		if( (Old | P->Velocity) < 0.f || P->Velocity.SizeSquared() < 5.f ) P->Velocity = FVector( 0, 0, 0 );
	}
	else
	{
		const FLOAT VelSize = P->Velocity.Size();
		if( !Slow ) { if( P->Acceleration.SizeSquared() > P->AccelRate * P->AccelRate ) P->Acceleration = AccelDir * P->AccelRate; }
		else if( P->Acceleration.SizeSquared() > P->AccelRate * P->AccelRate * 0.09f ) P->Acceleration = AccelDir * P->AccelRate * 0.3f;
		P->Velocity = P->Velocity - (P->Velocity - AccelDir * VelSize) * Dt * Effective;
	}
	P->Velocity = P->Velocity * (1.f - Fluid * Dt * Friction) + P->Acceleration * Dt;
	if( !Slow || P->Velocity.SizeSquared() <= MaxSpeed * MaxSpeed * 0.09f )
	{
		if( P->Velocity.SizeSquared() > MaxSpeed * MaxSpeed ) P->Velocity = P->Velocity.SafeNormal() * MaxSpeed;
	}
	else
	{
		const FLOAT Speed = P->Velocity.Size();
		P->Velocity = P->Velocity / Speed * Max( (1.f - 2.f * Effective * Dt) * Speed, MaxSpeed * 0.3f );
	}
}
typedef void (DS9_CC *FCalcVelocityABI)( APawn* This DS9_EDX, DS9_BYVAL(FVector) AccelDir, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake, INT bBuoyant );
#if DS9_WIN
static FCalcVelocityABI GRealCalcVelocity = NULL;
static void DS9_CC DS9CalcVelocity( APawn* This DS9_EDXP, DS9_BYVAL(FVector) AccelDir, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake, INT bBuoyant )
{
	FCalcVelocityABI Real = GRealCalcVelocity;
#else
extern "C" void DS9CalcVelocity( APawn* This, FVector* AccelDir, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake, INT bBuoyant ) __asm__( "_ZN5APawn12calcVelocityE7FVectorfffiii" );
DS9_MAC_REPLACE( "_ZN5APawn12calcVelocityE7FVectorfffiii", DS9CalcVelocity )
extern "C" void DS9CalcVelocity( APawn* This, FVector* AccelDir, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake, INT bBuoyant )
{
	static FCalcVelocityABI Real = (FCalcVelocityABI)DS9Next( "_ZN5APawn12calcVelocityE7FVectorfffiii" );
#endif
	const FClimbVars* V = DS9OriginalWalkOff() ? NULL : ClimbVars();
	if( V && This->IsA( V->Class ) ) { DS9PlayerCalcVelocity( This, *DS9_BV_PTR(AccelDir), Dt, MaxSpeed, Friction, bFluid, bBrake ); return; }
	Real( This DS9_EDXA, AccelDir, Dt, MaxSpeed, Friction, bFluid, bBrake, bBuoyant );
}
#if DS9_WIN
__attribute__((constructor)) static void DS9CalcVelocityInit()
{
	GRealCalcVelocity = (FCalcVelocityABI)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?calcVelocity@APawn@@AAEXVFVector@@MMMHHH@Z" ), (void*)DS9CalcVelocity );
	if( !GRealCalcVelocity ) fprintf( stderr, "DS9Climb: APawn::calcVelocity not hooked\n" );
}
#endif
// physWalking's acceleration steps (0x1036c0e0, before its move). Returns 1 when a touched assist has bNarrowOpening (the
// original's walking then slides along walls without HitWall).
static UBOOL DS9WalkSteering( APawn* P, FLOAT Dt )
{
	UBOOL Narrowed = 0;
	static UClass* Assist = NULL; static UBoolProperty* Narrow = NULL; static INT T = 0;
	if( !T++ ) { Assist = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_NavigationAssist") ); Narrow = Assist ? FindField<UBoolProperty>( Assist, TEXT("bNarrowOpening") ) : NULL; }
	for( INT i=0; Narrow && i<P->Touching.Num(); i++ )
	{
		AActor* N = P->Touching(i);
		if( !N || !N->IsA( Assist ) || !(*(DWORD*)((BYTE*)N + Narrow->Offset) & Narrow->BitMask) ) continue;
		Narrowed = 1;
		const FVector Step = P->Acceleration * Dt;
		if( Step.Size()<=0.f ) continue;
		const FVector D = N->Location - P->Location;
		if( FVector( D.X, D.Y, 0 ).Size()>0.1f && D.X * Step.X + D.Y * Step.Y > 0.f )
		{
			const FCoords C = GMath.UnitCoords / N->Rotation; const FVector Ax = C.XAxis;
			const FLOAT A = Ax | P->Acceleration; P->Acceleration = Ax * A;                 // only along the opening
			const FLOAT Along = Ax.X * D.X + Ax.Y * D.Y;
			const FVector OnLine( P->Location.X + Ax.X * Along, P->Location.Y + Ax.Y * Along, P->Location.Z + Ax.Z * Along );
			const FVector Off = N->Location - OnLine;
			P->Acceleration.X += Off.X / Dt; P->Acceleration.Y += Off.Y / Dt;
		}
	}
	if( P->Base && P->Base->IsA( APawn::StaticClass() ) )
		P->Acceleration += FVector( P->Location.X - P->Base->Location.X, P->Location.Y - P->Base->Location.Y, 0 ).SafeNormal() * 100.f;
	P->Acceleration.Z = 0.f;
	return Narrowed;
}

/*-----------------------------------------------------------------------------
	Water (2026-11-30). The original gives ACTVE_PlayerPawn a ChestRegion and sends ChestZoneChange from ULevel::SetActorZone
	(0x10403810, at 0x10403bbf: the region of GetChestLocation( Location ) 0x103719f0 = Location + (0, 0, ChestHeight x the
	collision height: the actor's while swimming, StandCollisionHeight otherwise); the script enters PlayerSwimming there and
	nowhere else. 469e knows neither, so a player in water stayed in PlayerWalking with 469e's own water rules (stuck).
	Ported: the region and its event (after every physics step of the player), and the player's physSwimming (0x10371a60)
	with findWaterLine (export 0x10304043: a bisection that sets WaterHeight) and AdjustToWaterSurface (export 0x103019fb,
	written from its readable parts: a chest that left the water is pushed back down to the water line; if a floor stops
	that, the script's Landed ends the swimming):
	  * within 100 units under the surface the acceleration's Z is at least the chest's depth (the player floats up) unless
	    it is under -240; with the chest less than 1 below the line bOnWaterSurface is set: no upward move then (but along a
	    floor, normal Z >= 0.65) and Velocity.Z = 0 at the end;
	  * calcVelocity( WaterSpeed, the chest zone's ZoneFluidFriction, fluid ), the move by Velocity + ZoneVelocity, three
	    slides at most; at the surface a blocked move tries a ledge (clamber), a floor (walk out) and a ladder.
	DS9_469E_SWIM=1: 469e's swimming and no chest events. DS9_SWIM_LOG=1 logs changes of physics, state, chest zone and
	surface flag (2: also twice a second); DS9_WATER_LIST=1 lists the level's water zones once.
-----------------------------------------------------------------------------*/
struct FSwimVars { INT ChestHeight, ChestRegion, WaterHeight; UBoolProperty* Surface; UBOOL Ok; };
static const FSwimVars* SwimVars()
{
	static FSwimVars V; static UBOOL Tried = 0; const FClimbVars* C = ClimbVars(); if( !C ) return NULL;
	if( !Tried )
	{
		Tried = 1; UProperty* A = FindField<UProperty>( C->Class, TEXT("ChestHeight") ); UProperty* B = FindField<UProperty>( C->Class, TEXT("ChestRegion") );
		UProperty* W = FindField<UProperty>( C->Class, TEXT("WaterHeight") ); V.Surface = FindField<UBoolProperty>( C->Class, TEXT("bOnWaterSurface") );
		V.Ok = A && B && W && V.Surface; if( V.Ok ) { V.ChestHeight = A->Offset; V.ChestRegion = B->Offset; V.WaterHeight = W->Offset; }
		else fprintf( stderr, "DS9Swim: the player's water variables are missing\n" );
	}
	return V.Ok ? &V : NULL;
}
static INT DS9SwimOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_SWIM" ) && atoi( getenv( "DS9_469E_SWIM" ) )==1; return O; }
static INT DS9SwimLog() { static INT O = -1; if( O<0 ) O = getenv( "DS9_SWIM_LOG" ) ? atoi( getenv( "DS9_SWIM_LOG" ) ) : 0; return O; }
static FPointRegion DS9RegionAt( AActor* P, const FVector& At )
{
	UModel* M = P->XLevel ? P->XLevel->Model : NULL; if( !M || !P->Level ) { FPointRegion None; appMemzero( &None, sizeof None ); return None; }
	return ModelPointRegion( M, P->Level, At );
}
static UBOOL DS9InWater( AActor* P, const FVector& At ) { FPointRegion R = DS9RegionAt( P, At ); return R.Zone && R.Zone->bWaterZone; }
static FVector DS9ChestLocation( APawn* P, const FVector& At )
{
	const FClimbVars* C = ClimbVars(); const FSwimVars* V = SwimVars();
	const FLOAT H = P->Physics==PHYS_Swimming ? P->CollisionHeight : CV<FLOAT>( P, C->StandCollisionHeight );
	return FVector( At.X, At.Y, At.Z + H * CV<FLOAT>( P, V->ChestHeight ) );
}
static UBOOL DS9GetSurface( APawn* P ) { const FSwimVars* V = SwimVars(); return (*(DWORD*)((BYTE*)P + V->Surface->Offset) & V->Surface->BitMask)!=0; }
static void DS9SetSurface( APawn* P, UBOOL On ) { const FSwimVars* V = SwimVars(); DWORD& W = *(DWORD*)((BYTE*)P + V->Surface->Offset); if( On ) W |= V->Surface->BitMask; else W &= ~V->Surface->BitMask; }
// The chest's region, and the event when its zone changed (SetActorZone, 0x10403bbf..0x10403cc1). Returns "in water".
static UBOOL DS9UpdateChest( APawn* P, UBOOL bEvent=1 )
{
	const FSwimVars* V = SwimVars(); if( !V || !P->XLevel || !P->Level ) return 0;
	FPointRegion New = DS9RegionAt( P, DS9ChestLocation( P, P->Location ) ); FPointRegion& Cur = CV<FPointRegion>( P, V->ChestRegion );
	AZoneInfo* Old = Cur.Zone; Cur = New;
	if( New.Zone!=Old && bEvent )
	{
		if( DS9SwimLog() ) fprintf( stderr, "DS9Swim: %.3f chest zone %ls -> %ls (water %d) physics %d at %.0f %.0f %.0f\n", P->Level->TimeSeconds, Old ? Old->GetName() : TEXT("None"), New.Zone ? New.Zone->GetName() : TEXT("None"), New.Zone && New.Zone->bWaterZone, P->Physics, P->Location.X, P->Location.Y, P->Location.Z );
		static FName N( TEXT("ChestZoneChange") ); UFunction* F = P->FindFunction( N );
		if( F ) { struct { AZoneInfo* Z; } Parms = { New.Zone }; P->ProcessEvent( F, &Parms ); }
	}
	AZoneInfo* Z = CV<FPointRegion>( P, V->ChestRegion ).Zone; return Z && Z->bWaterZone;
}
// findWaterLine( Start, End ): the point between them where the water ends, by bisection; WaterHeight is its Z when Start is
// in water and End is not, else "none" (-10000000). End becomes that point.
static void DS9FindWaterLine( APawn* P, FVector Start, FVector& End )
{
	const FSwimVars* V = SwimVars();
	for( INT i=0; i<64 && (End - Start).SizeSquared()>=0.1f; i++ ) { const FVector Mid = (Start + End) * 0.5f; if( DS9InWater( P, Mid ) ) Start = Mid; else End = Mid; }
	FLOAT& Height = CV<FLOAT>( P, V->WaterHeight ); Height = -10000000.f;
	if( DS9InWater( P, Start ) && !DS9InWater( P, End ) ) Height = Start.Z;
	End = Start;
}
// ACTVE_PlayerPawn::startSwimming (0x10370e60): findWaterLine from the chest at OldLocation to the chest at Location, the chest
// ChestHeight x CollisionHeight above each (CollisionHeight as it is, not the standing one): it only sets WaterHeight.
static void DS9StartSwimmingOrig( APawn* P )
{
	const FSwimVars* V = SwimVars(); if( !V || !P->XLevel ) return;
	const FLOAT Chest = CV<FLOAT>( P, V->ChestHeight ) * P->CollisionHeight;
	FVector End( P->Location.X, P->Location.Y, P->Location.Z + Chest );
	DS9FindWaterLine( P, FVector( P->OldLocation.X, P->OldLocation.Y, P->OldLocation.Z + Chest ), End );
	if( DS9SwimLog() ) fprintf( stderr, "DS9Swim: %.3f startSwimming at %.0f %.0f %.0f from %.0f %.0f %.0f: water line %.1f\n", P->Level ? P->Level->TimeSeconds : 0.f,
		P->Location.X, P->Location.Y, P->Location.Z, P->OldLocation.X, P->OldLocation.Y, P->OldLocation.Z, CV<FLOAT>( P, V->WaterHeight ) );
}
// AdjustToWaterSurface: 1 = the swimming ended (Landed sent, or the chest event's script changed the physics).
static UBOOL DS9AdjustToWaterSurface( APawn* P, const FVector& OldLocation )
{
	const FSwimVars* V = SwimVars(); const FClimbVars* C = ClimbVars();
	if( !DS9UpdateChest( P ) )
	{
		if( P->Physics!=PHYS_Swimming || P->bDeleteMe ) return 1;
		const FVector Chest = DS9ChestLocation( P, P->Location ); FVector Line = Chest;
		FVector From = DS9ChestLocation( P, OldLocation ); if( !DS9InWater( P, From ) ) From = P->Location - FVector( 0, 0, P->CollisionHeight );
		DS9FindWaterLine( P, From, Line );
		const FLOAT Z0 = P->Location.Z, Height = CV<FLOAT>( P, V->WaterHeight );
		if( Height>-100000.f && Height - 0.1f<Chest.Z )
		{
			FVector Delta( 0, 0, Height - 0.1f - Chest.Z ); FCheckResult Hit( 1.f ); DS9MoveActor( P, Delta, P->Rotation, Hit );
			if( P->bDeleteMe ) return 1;
			if( Hit.Time<1.f && Hit.Normal.Z<0.65f )       // a slope too steep to stand on: down along it
			{
				FVector Slide = (Delta - Hit.Normal * (Delta | Hit.Normal)) * (1.f - Hit.Time);
				if( Slide.Z!=0.f ) { Slide *= Abs( (Height - 0.1f - DS9ChestLocation( P, P->Location ).Z) / Slide.Z ) + 0.1f; FCheckResult H2( 1.f ); DS9MoveActor( P, Slide, P->Rotation, H2 ); }
			}
		}
		if( P->bDeleteMe ) return 1;
		if( !DS9UpdateChest( P ) )
		{
			if( DS9SwimLog() ) fprintf( stderr, "DS9Swim: %.3f out of the water at %.0f %.0f %.0f: Landed\n", P->Level->TimeSeconds, P->Location.X, P->Location.Y, P->Location.Z );
			if( P->Physics==PHYS_Swimming ) P->eventLanded( FVector( 0, 0, 1 ) );
			return 1;
		}
		CV<FVector>( P, C->PivotOffset ).Z -= P->Location.Z - Z0; CV<FVector>( P, C->LocationOffset ).Z -= P->Location.Z - Z0;
	}
	FVector End = P->Location + FVector( 0, 0, P->CollisionHeight + 100.f ); DS9FindWaterLine( P, P->Location, End );
	return 0;
}
static void DS9PhysSwimming( APawn* P, FLOAT Dt )
{
	const FSwimVars* V = SwimVars();
	if( DS9AdjustToWaterSurface( P, P->Location ) ) return;
	UBOOL Surface = 0; const FLOAT Height = CV<FLOAT>( P, V->WaterHeight );
	if( Height>-100000.f )
	{
		const FLOAT Depth = Clamp( Height - DS9ChestLocation( P, P->Location ).Z, 0.f, 100.f );
		if( Depth<100.f && P->Acceleration.Z>-240.f ) { P->Acceleration.Z = Max( P->Acceleration.Z, Depth ); if( Depth<1.f ) Surface = 1; }
	}
	DS9SetSurface( P, Surface );
	const FVector AccelDir = P->Acceleration.IsZero() ? P->Acceleration : P->Acceleration.SafeNormal();
	AZoneInfo* ChestZone = CV<FPointRegion>( P, V->ChestRegion ).Zone;
	DS9PlayerCalcVelocity( P, AccelDir, Dt, P->WaterSpeed, ChestZone ? ChestZone->ZoneFluidFriction : 1.f, 1, 0 );
	FVector Delta = (P->Velocity + (P->Region.Zone ? P->Region.Zone->ZoneVelocity : FVector( 0, 0, 0 ))) * Dt;
	const FVector MoveDir = Delta.SafeNormal(); FVector LastNormal( 0, 0, -1 ); FLOAT Remaining = 1.f;
	for( INT Iter=0; Iter<3 && Remaining>0.01f; Iter++ )
	{
		const FVector Old = P->Location;
		if( Surface && Delta.Z>0.f && LastNormal.Z<0.65f ) Delta.Z = 0.f;
		FCheckResult Hit( 1.f ); DS9MoveActor( P, Delta, P->Rotation, Hit );
		if( P->bDeleteMe || P->Physics!=PHYS_Swimming ) return;
		if( !Surface ) { if( DS9AdjustToWaterSurface( P, Old ) ) return; }
		else if( Hit.Time<1.f )
		{
			FVector Dir( Delta.X, Delta.Y, 0.f ); Dir = Dir.SafeNormal();
			if( !DS9LedgeFunctional() )
			{
				// the original's (0x10371e84..0x103721e2): the hit's node checked, a ledge (clamber), a step it took (out of
				// the water when the chest is then dry), else a ladder
				FLOAT Out;
				DS9TestHitIntegrity( P, Hit, P->Location, P->CollisionRadius, P->CollisionHeight );
				if( DS9TestForLedgeOrig( P, Hit, FVector( Delta.X, Delta.Y, 0.f ), Out ) )
				{
					P->Rotation = (-Hit.Normal).Rotation();
					if( DS9ChangePhysics( P, 13 ) ) return;
				}
				if( P->bDeleteMe || P->Physics!=PHYS_Swimming ) return;
				if( Out>0.f )
				{
					FCheckResult Down( 1.f ); DS9MoveActor( P, FVector( 0, 0, -(P->MaxStepHeight + 2.f) ), P->Rotation, Down );
					if( P->bDeleteMe ) return;
					if( !DS9UpdateChest( P ) && P->Physics==PHYS_Swimming )
					{
						if( DS9SwimLog() ) fprintf( stderr, "DS9Swim: %.3f walks out at %.0f %.0f %.0f\n", P->Level->TimeSeconds, P->Location.X, P->Location.Y, P->Location.Z );
						P->OldLocation = P->Location; P->eventLanded( Hit.Normal );
						if( !P->bDeleteMe && P->Physics==PHYS_Swimming ) P->setPhysics( PHYS_Walking );
						return;
					}
				}
				else if( Hit.Item>=0 && DS9CheckClimbing( P, Hit, Delta, 1, 0, 1, 1 ) )
				{
					P->Rotation = (-Hit.Normal).Rotation();
					if( DS9ChangePhysics( P, 14 ) ) return;
				}
			}
			else
			{
				if( !Dir.IsZero() && Abs( Hit.Normal.Z )<0.65f && DS9TestForLedge( P, Hit, Dir ) )
				{
					P->Rotation = (-Hit.Normal).Rotation(); P->Rotation.Pitch = 0; P->Rotation.Roll = 0;
					if( DS9ChangePhysics( P, 13 ) ) return;
				}
				// a floor within a step under the feet and the chest out of the water: the player walks (0x10372147..)
				if( !DS9UpdateChest( P ) && P->Physics==PHYS_Swimming )
				{
					FCheckResult Down( 1.f ); DS9MoveActor( P, FVector( 0, 0, -(P->MaxStepHeight + 2.f) ), P->Rotation, Down );
					if( P->bDeleteMe ) return;
					if( !DS9UpdateChest( P ) && P->Physics==PHYS_Swimming )
					{
						if( DS9SwimLog() ) fprintf( stderr, "DS9Swim: %.3f walks out at %.0f %.0f %.0f\n", P->Level->TimeSeconds, P->Location.X, P->Location.Y, P->Location.Z );
						P->OldLocation = P->Location; P->eventLanded( Down.Time<1.f ? Down.Normal : FVector( 0, 0, 1 ) );
						if( !P->bDeleteMe && P->Physics==PHYS_Swimming ) P->setPhysics( PHYS_Walking );
						return;
					}
				}
				if( P->Physics!=PHYS_Swimming ) return;
				if( Hit.Item>=0 && !Dir.IsZero() && DS9CheckClimbing( P, Hit, Delta, 1, 0, 1, 1 ) )
				{
					P->Rotation = (-Hit.Normal).Rotation(); P->Rotation.Pitch = 0; P->Rotation.Roll = 0;
					if( DS9ChangePhysics( P, 14 ) ) return;
				}
			}
		}
		if( P->Physics!=PHYS_Swimming ) return;
		Remaining -= Hit.Time * Remaining;
		if( Hit.Time<1.f )
		{
			if( Iter==0 || (Hit.Normal | LastNormal)>0.999f ) Delta = (Delta - Hit.Normal * (Delta | Hit.Normal)) * (1.f - Hit.Time);
			else if( (LastNormal | Hit.Normal)<=0.f )
			{	// two walls facing each other (AActor::TwoWallAdjust): along their crease
				FVector Crease = (Hit.Normal ^ LastNormal).SafeNormal(); Delta = Crease * (Delta | Crease) * (1.f - Hit.Time);
				if( (MoveDir | Delta)<0.f ) Delta = -Delta;
			}
			else { Delta = (Delta - Hit.Normal * (Delta | Hit.Normal)) * (1.f - Hit.Time); if( (Delta | MoveDir)<=0.f ) Delta = FVector( 0, 0, 0 ); }
			LastNormal = Hit.Normal;
		}
	}
	if( DS9GetSurface( P ) ) P->Velocity.Z = 0.f;
}
static void DS9ListWater( ULevel* Level )
{
	static const char* On = getenv( "DS9_WATER_LIST" ); if( !On || !Level ) return;
	static TArray<FString> Done; if( Done.FindItemIndex( FString( Level->GetOuter()->GetName() ) )!=INDEX_NONE ) return; Done.AddItem( FString( Level->GetOuter()->GetName() ) );
	for( INT i=0; i<Level->Actors.Num(); i++ )
	{
		AZoneInfo* Z = Cast<AZoneInfo>( Level->Actors(i) ); if( !Z || !Z->bWaterZone ) continue;
		fprintf( stderr, "DS9Water: %ls at %.0f %.0f %.0f (pain %d, damage %d)\n", Z->GetName(), Z->Location.X, Z->Location.Y, Z->Location.Z, Z->bPainZone, Z->DamagePerSec );
	}
}
// Testing aid: DS9_ACTOR_LIST=<part of a class name>[,<part>...] lists a level's actors of such classes once (name, place, tag, event).
static void DS9ListActors( ULevel* Level )
{
	static const char* Spec = getenv( "DS9_ACTOR_LIST" ); if( !Spec || !Level ) return;
	static TArray<FString> Done; if( Done.FindItemIndex( FString( Level->GetOuter()->GetName() ) )!=INDEX_NONE ) return; Done.AddItem( FString( Level->GetOuter()->GetName() ) );
	for( INT i=0; i<Level->Actors.Num(); i++ )
	{
		AActor* A = Level->Actors(i); if( !A ) continue;
		char Parts[256]; strncpy( Parts, Spec, 255 ); Parts[255] = 0; UBOOL Hit = 0; char Name[128]; strncpy( Name, TCHAR_TO_ANSI(A->GetClass()->GetName()), 127 ); Name[127] = 0;
		for( char* T=strtok( Parts, "," ); T && !Hit; T=strtok( NULL, "," ) ) Hit = strstr( Name, T )!=NULL;
		if( Hit ) fprintf( stderr, "DS9Actor: %ls at %.0f %.0f %.0f yaw %d tag %ls event %ls radius %.0f height %.0f\n", A->GetName(), A->Location.X, A->Location.Y, A->Location.Z, A->Rotation.Yaw, *A->Tag, *A->Event, A->CollisionRadius, A->CollisionHeight );
	}
}
static void DS9SwimWatch( APawn* P, const TCHAR* When )
{
	if( !DS9SwimLog() || !SwimVars() ) return;
	static BYTE LastPhys = 255; static FName LastState( NAME_None ); static INT LastSurf = -1;
	const FName State = P->GetStateFrame() && P->GetStateFrame()->StateNode ? P->GetStateFrame()->StateNode->GetFName() : FName( NAME_None ); const INT Surf = DS9GetSurface( P );
	static FLOAT Next = 0.f; const UBOOL Timed = DS9SwimLog()>1 && P->Level->TimeSeconds>=Next;
	if( P->Physics==LastPhys && State==LastState && Surf==LastSurf && !Timed ) return;
	LastPhys = P->Physics; LastState = State; LastSurf = Surf; Next = P->Level->TimeSeconds + 0.5f;
	fprintf( stderr, "DS9Swim: %.3f %ls physics %d state %ls surface %d water height %.1f at %.1f %.1f %.1f vel %.0f %.0f %.0f accel %.0f %.0f %.0f height %.1f centre in water %d chest %d\n", P->Level->TimeSeconds, When, P->Physics, *State, Surf, CV<FLOAT>( P, SwimVars()->WaterHeight ),
		P->Location.X, P->Location.Y, P->Location.Z, P->Velocity.X, P->Velocity.Y, P->Velocity.Z, P->Acceleration.X, P->Acceleration.Y, P->Acceleration.Z, P->CollisionHeight, DS9InWater( P, P->Location ), DS9InWater( P, DS9ChestLocation( P, P->Location ) ) );
}

static UBOOL DS9IsCtvePawn( AActor* A ); static void DS9PushOffPawn( APawn* P );      // DS9Walk.h
typedef void (DS9_CC *FPawnPerformPhysicsABI)( APawn* This DS9_EDX, FLOAT Dt );
static FPawnPerformPhysicsABI GPawnPerformPhysics = NULL;
// ACTVE_Pawn::performPhysics (Engine.dll 0x10363310): a walking CTVE_Pawn's change of height in this step goes into PivotOffset.Z,
// which fades by 10 a second; PrePivot = OriginalPrePivot + PivotOffset (its body glides up and down stairs).
static void DS9EaseSteps( APawn* P, FLOAT OldZ, FLOAT Dt )
{
	static UClass* C = NULL; static UStructProperty *OrgP = NULL, *OffP = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Pawn") ); OrgP = C ? FindField<UStructProperty>( C, TEXT("OriginalPrePivot") ) : NULL; OffP = C ? FindField<UStructProperty>( C, TEXT("PivotOffset") ) : NULL; }
	if( !OrgP || !OffP || P->bDeleteMe || !P->IsA( C ) ) return;
	FLOAT* Off = (FLOAT*)((BYTE*)P + OffP->Offset); const FLOAT* Org = (const FLOAT*)((BYTE*)P + OrgP->Offset);
	if( P->Physics==PHYS_Walking && OldZ!=P->Location.Z ) Off[2] += OldZ - P->Location.Z;
	if( Off[2]==0.f ) return;
	Off[2] -= Off[2] * Min( Dt * 10.f, 1.f );
	P->PrePivot = FVector( Org[0] + Off[0], Org[1] + Off[1], Org[2] + Off[2] );
}
/*-----------------------------------------------------------------------------
	The pawn modes 469e lacks (APawn::performPhysics 0x10361a70): PHYS_Newtonian (17: DS9_ObanakWraith, ARD_Arachnid, SR3_Bird),
	PHYS_SimpleWalking (32: SR3_Leech) and PHYS_Fish (35: DS9_SmallFish, SR3_Leech). 469e's function does nothing in them, so such
	pawns stood still. DS9_469E_PAWNPHYS=1: as before; DS9_PAWNPHYS_LOG=1 (or a part of a name) says who moves, four times a second.
-----------------------------------------------------------------------------*/
typedef void (DS9_CC *FStepUpABI)( APawn* This DS9_EDX, DS9_BYVAL(FVector) GravDir, DS9_BYVAL(FVector) DesiredDir, DS9_BYVAL(FVector) Delta, FCheckResult* Hit );
static void DS9StepUp( APawn* P, FVector GravDir, FVector DesiredDir, FVector Delta, FCheckResult& Hit )
{
	static FStepUpABI F = (FStepUpABI)DS9Sym( "_ZN5APawn6stepUpE7FVectorS0_S0_R12FCheckResult", "Engine.dll", "?stepUp@APawn@@AAEXVFVector@@00AAUFCheckResult@@@Z" );
	if( F ) F( P DS9_EDXA, DS9_BV_ARG(GravDir), DS9_BV_ARG(DesiredDir), DS9_BV_ARG(Delta), &Hit );
}
// APawn::findWaterLine (0x10367ee0): the last point in the water on the way from Start to End.
static void DS9PawnWaterLine( APawn* P, FVector Start, FVector& End )
{
	for( INT i=0; i<64 && (End - Start).SizeSquared()>=0.1f; i++ ) { const FVector Mid = (Start + End) * 0.5f; if( DS9InWater( P, Mid ) ) Start = Mid; else End = Mid; }
	End = Start;
}
// APawn::Swim (0x103680c0): one move; a pawn whose middle left the water is put back to the surface and moves on level; along what
// it hit. Delta becomes the rest of the move. 1: stop (a wall met head on, HitWall sent).
static UBOOL DS9PawnSwim( APawn* P, FVector& Delta, FCheckResult& Hit )
{
	const FVector Start = P->Location;
	DS9MoveActor( P, Delta, P->Rotation, Hit ); if( P->bDeleteMe ) return 1;
	Delta *= 1.f - Hit.Time;
	if( P->Region.Zone && !P->Region.Zone->bWaterZone )
	{
		FVector Line = P->Location; DS9PawnWaterLine( P, Start, Line );
		FCheckResult H2( 1.f ); DS9MoveActor( P, Line - P->Location, P->Rotation, H2 ); if( P->bDeleteMe ) return 1;
		if( H2.Time<1.f )
		{
			FCheckResult H3( 1.f ); H3.Normal = H2.Normal; DS9MoveActor( P, Start - P->Location, P->Rotation, H3 ); if( P->bDeleteMe ) return 1;
			FVector N = H3.Normal; N.Z = 0.f; Hit.Normal = N.SafeNormal(); Hit.Time = 0.f; Delta.Z = 0.f;
		}
	}
	if( Hit.Time>=1.f ) return 0;
	if( (Delta.SafeNormal() | Hit.Normal)<P->MinHitWall )
	{
		if( P->IsProbing( NAME_HitWall ) ) { FVector N = Hit.Normal; AActor* Wall = Hit.Actor; void* V[] = { &N, &Wall }; FDialogEngine::CallRaw( P, TEXT("HitWall"), V, 2 ); }
		return 1;
	}
	Delta -= Hit.Normal * (Delta | Hit.Normal);
	return 0;
}
typedef void (DS9_CC *FPawnCalcVelABI)( APawn* This DS9_EDX, DS9_BYVAL(FVector) AccelDir, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake, INT bBuoyant );
static void DS9PawnCalcVelocity( APawn* P, FLOAT Dt, FLOAT MaxSpeed, FLOAT Friction, INT bFluid, INT bBrake, INT bBuoyant )
{
	static FPawnCalcVelABI F = (FPawnCalcVelABI)DS9Sym( "_ZN5APawn12calcVelocityE7FVectorfffiii", "Engine.dll", "?calcVelocity@APawn@@AAEXVFVector@@MMMHHH@Z" );
	FVector Dir = P->Acceleration.IsZero() ? P->Acceleration : P->Acceleration.SafeNormal();
	if( F ) F( P DS9_EDXA, DS9_BV_ARG(Dir), Dt, MaxSpeed, Friction, bFluid, bBrake, bBuoyant );
}
// APawn::physNewtonian (0x10362260): UT's flying without friction (calcVelocity with friction 0, fluid, AirSpeed).
static void DS9PawnNewtonian( APawn* P, FLOAT Dt )
{
	if( P->bCollideWorld && P->Region.ZoneNumber==0 )
	{
		debugf( TEXT("%s flew out of the world!"), P->GetName() );
		if( !P->bIsPlayer ) P->XLevel->DestroyActor( P );
		return;
	}
	DS9PawnCalcVelocity( P, Dt, P->AirSpeed, 0.f, 1, 0, 0 );
	P->OldLocation = P->Location; P->bJustTeleported = 0;
	const FVector Delta = P->Velocity * Dt; FCheckResult Hit( 1.f );
	DS9MoveActor( P, Delta, P->Rotation, Hit ); if( P->bDeleteMe ) return;
	if( Hit.Time<1.f )
	{
		const FVector GravDir( 0, 0, P->Region.Zone && P->Region.Zone->ZoneGravity.Z>0.f ? 1.f : -1.f ), DesiredDir = Delta.SafeNormal();
		const FLOAT UpDown = GravDir | P->Velocity.SafeNormal();
		if( Abs( Hit.Normal.Z )<0.2f && UpDown<0.5f && UpDown>-0.2f )
		{
			const FLOAT StepZ = P->Location.Z;
			DS9StepUp( P, GravDir, DesiredDir, Delta * (1.f - Hit.Time), Hit ); if( P->bDeleteMe ) return;
			P->OldLocation.Z = P->Location.Z + (P->OldLocation.Z - StepZ);
		}
		else
		{
			DS9ProcessHitWall( P, Hit.Normal, Hit.Actor ); if( P->bDeleteMe ) return;
			const FVector OldNormal = Hit.Normal; FVector Slide = (Delta - Hit.Normal * (Delta | Hit.Normal)) * (1.f - Hit.Time);
			if( (Slide | Delta)>=0.f )
			{
				DS9MoveActor( P, Slide, P->Rotation, Hit ); if( P->bDeleteMe ) return;
				if( Hit.Time<1.f )
				{
					DS9ProcessHitWall( P, Hit.Normal, Hit.Actor ); if( P->bDeleteMe ) return;
					DS9TwoWallAdjust( DesiredDir, Slide, Hit.Normal, OldNormal, Hit.Time );
					DS9MoveActor( P, Slide, P->Rotation, Hit ); if( P->bDeleteMe ) return;
				}
			}
		}
	}
	if( !P->bJustTeleported ) P->Velocity = (P->Location - P->OldLocation) * (1.f / Dt);
}
// APawn::newtonianRotation (0x10361f00): turning by RotationRate towards DesiredRotation on all three axes, EndedRotation at the end.
static void DS9NewtonianRotation( APawn* P, FLOAT Dt )
{
	if( !P->bRotateToDesired && !P->bFixedRotationDir ) return;
	if( P->bRotateToDesired && P->Rotation==P->DesiredRotation ) return;
	const FRotator Old = P->Rotation, Want = P->DesiredRotation; FRotator R = Old;
	const INT dR = (INT)( P->RotationRate.Roll * Dt ), dY = (INT)( P->RotationRate.Yaw * Dt ), dP = (INT)( P->RotationRate.Pitch * Dt );
	if( dY && (!P->bRotateToDesired || Want.Yaw!=R.Yaw) ) R.Yaw = P->fixedTurn( R.Yaw, Want.Yaw, dY );
	if( dP && (!P->bRotateToDesired || Want.Pitch!=R.Pitch) ) R.Pitch = P->fixedTurn( R.Pitch, Want.Pitch, dP );
	if( dR && (!P->bRotateToDesired || Want.Roll!=R.Roll) ) R.Roll = P->fixedTurn( R.Roll, Want.Roll, dR );
	if( !(R==Old) ) { FCheckResult Hit( 1.f ); DS9MoveActor( P, FVector( 0, 0, 0 ), R, Hit ); if( P->bDeleteMe ) return; }
	if( P->bRotateToDesired && P->Rotation==P->DesiredRotation && P->IsProbing( FName( TEXT("EndedRotation") ) ) ) FDialogEngine::CallRaw( P, TEXT("EndedRotation"), NULL, 0 );
}
static void DS9PawnFalls( APawn* P ) { P->setPhysics( PHYS_Falling ); FDialogEngine::CallRaw( P, TEXT("Falling"), NULL, 0 ); }
// APawn::physSimpleWalking (0x103629e0): straight ahead at GroundSpeed, the floor found by a box dropped 20 units at the place ahead.
static void DS9PawnSimpleWalking( APawn* P, FLOAT Dt )
{
	P->Velocity.Z = P->Acceleration.Z = 0.f; P->AccelRate = 300.f;
	DS9PawnCalcVelocity( P, Dt, P->GroundSpeed, P->Region.Zone ? P->Region.Zone->ZoneGroundFriction : 4.f, 0, 1, 0 );
	P->OldLocation = P->Location;
	P->Velocity = P->Rotation.Vector() * P->GroundSpeed;
	const FVector Dest = P->Location + P->Velocity * Dt, Box( P->CollisionRadius, P->CollisionRadius, P->CollisionHeight );
	FCheckResult Hit( 1.f );
	DS9LineCheckExtent( P->XLevel, Hit, P, Dest - FVector( 0, 0, 10 ), Dest + FVector( 0, 0, 10 ), 6, Box );
	if( Hit.Time==1.f ) { DS9PawnFalls( P ); if( P->bDeleteMe ) return; }
	else
	{
		const FVector To = Dest + FVector( 0, 0, 10.f - 20.f * Hit.Time + 2.f );
		P->Velocity = (To - P->Location).SafeNormal() * P->GroundSpeed;
		FCheckResult M( 1.f ); DS9MoveActor( P, P->Velocity * Dt, P->Rotation, M ); if( P->bDeleteMe ) return;
		if( M.Time!=1.f )
		{
			FVector Rest;
			if( Dest.Z<=To.Z )
			{
				FCheckResult Up( 1.f ); DS9MoveActor( P, FVector( 0, 0, Dt * 60.f ), P->Rotation, Up ); if( P->bDeleteMe ) return;
				Rest = FVector( P->Velocity.X * Dt, P->Velocity.Y * Dt, 0.f );
			}
			else Rest = Dest - P->Location;
			FCheckResult H2( 1.f ); DS9MoveActor( P, Rest, P->Rotation, H2 ); if( P->bDeleteMe ) return;
		}
	}
	FCheckResult Floor( 1.f );
	DS9LineCheckExtent( P->XLevel, Floor, P, P->Location - FVector( 0, 0, 10 ), P->Location, 6, Box );
	if( Floor.Time==1.f ) DS9PawnFalls( P );
	else if( Floor.Normal.Z<0.6f ) { FVector N = Floor.Normal; AActor* Wall = Floor.Actor; void* V[] = { &N, &Wall }; FDialogEngine::CallRaw( P, TEXT("HitWall"), V, 2 ); }
}
// what physFish and physSwimming share: the velocity, and up to three moves
static void DS9SwimMoves( APawn* P, FLOAT Dt )
{
	P->OldLocation = P->Location; P->bJustTeleported = 0;
	AZoneInfo* Z = P->Region.Zone;
	DS9PawnCalcVelocity( P, Dt, P->WaterSpeed, Z ? Z->ZoneFluidFriction : 0.f, 1, 0, 1 );
	FVector Delta = (P->Velocity + (Z ? Z->ZoneVelocity : FVector( 0, 0, 0 ))) * Dt; FLOAT Left = 1.f;
	for( INT i=0; i<3 && Left>0.01f; i++ )
	{
		FCheckResult Hit( 1.f );
		if( DS9PawnSwim( P, Delta, Hit ) || P->bDeleteMe ) break;
		Left -= Left * Hit.Time;
	}
}
// APawn::physFish (0x103687f0): swims on, pulled towards Destination with AccelRate, at most WaterSpeed, facing its velocity.
static void DS9PawnFish( APawn* P, FLOAT Dt )
{
	DS9SwimMoves( P, Dt );
	if( P->bDeleteMe ) return;
	const FVector D = P->Destination - P->Location; const FLOAT L = D.Size();
	if( L>20.f ) P->Velocity += D * (P->AccelRate / L * Dt);
	const FLOAT S = P->Velocity.Size(); if( S>P->WaterSpeed ) P->Velocity *= P->WaterSpeed / S;
	P->Rotation = P->Velocity.Rotation();
}
// APawn::physSwimming (0x10368520): as physFish without the pull and the turn: up to three moves, the velocity from the way gone; a
// pawn at the surface stays in the water (UT's falls out of it, steps up and slides off walls by its own rules).
static void DS9PawnSwimming( APawn* P, FLOAT Dt )
{
	DS9SwimMoves( P, Dt );
	if( !P->bDeleteMe ) P->Velocity = (P->Location - P->OldLocation) / Dt;
}
static UBOOL DS9PawnModes( APawn* This, FLOAT Dt, FPawnPerformPhysicsABI Tail )
{
	const BYTE Mode = This->Physics; if( Mode!=17 && Mode!=32 && Mode!=35 && Mode!=PHYS_Swimming ) return 0;
	if( Mode==PHYS_Swimming ) { const FClimbVars* V = ClimbVars(); if( V && This->IsA( V->Class ) ) return 0; }      // the player's own swimming
	static INT Off = -1, Log = 0; if( Off<0 ) { Off = getenv( "DS9_469E_PAWNPHYS" ) ? 1 : 0; Log = getenv( "DS9_PAWNPHYS_LOG" ) ? 1 : 0; }
	if( Off || !This->XLevel || This->bDeleteMe || Dt<=0.f ) return 0;
	const FVector Was = This->Location;
	if( Mode==17 ) DS9PawnNewtonian( This, Dt ); else if( Mode==32 ) DS9PawnSimpleWalking( This, Dt ); else if( Mode==35 ) DS9PawnFish( This, Dt ); else DS9PawnSwimming( This, Dt );
	if( This->bDeleteMe ) return 1;
	static FLOAT Next = 0.f;
	static const char* Only = getenv( "DS9_PAWNPHYS_LOG" ); static const UBOOL All = Only && (*Only=='1' || !*Only);
	if( Log && (All || strstr( TCHAR_TO_ANSI(This->GetName()), Only )) && This->Level && (This->Level->TimeSeconds>=Next || Next>This->Level->TimeSeconds + 2.f) )
	{
		Next = This->Level->TimeSeconds + 0.25f;
		fprintf( stderr, "DS9PawnPhys: %.2f %s mode %d moved %.2f at %.0f %.0f %.0f speed %.0f accel %.0f\n", This->Level->TimeSeconds, TCHAR_TO_ANSI(This->GetName()), Mode,
			(This->Location - Was).Size(), This->Location.X, This->Location.Y, This->Location.Z, This->Velocity.Size(), This->Acceleration.Size() );
	}
	if( This->Physics!=Mode ) return 1;
	// the tail of performPhysics (turning, MoveTimer, AvgPhysicsTime, PendingTouch) is 469e's, run with no mode; Newtonian turns by its
	// own rule, so 469e finds nothing to turn
	FRotator Want = This->DesiredRotation; const INT Roll = This->RotationRate.Roll;
	if( Mode==17 ) { DS9NewtonianRotation( This, Dt ); if( This->bDeleteMe || This->Physics!=Mode ) return 1; Want = This->DesiredRotation; This->DesiredRotation = This->Rotation; This->RotationRate.Roll = 0; }
	This->Physics = PHYS_None; Tail( This DS9_EDXA, Dt );
	if( Mode==17 ) { This->DesiredRotation = Want; This->RotationRate.Roll = Roll; }
	if( !This->bDeleteMe && This->Physics==PHYS_None ) This->Physics = Mode;
	return 1;
}
// The end of the player's performPhysics (0x10368e28..0x10368e76), after every mode, changed or not: physicsRotation (empty,
// DS9Walk.h), MoveTimer -= dt, AvgPhysicsTime = 0.8 AvgPhysicsTime + 0.2 dt. (469e's APawn::performPhysics adds PendingTouch's
// PostTouch, which nothing of the game sets.)
static void DS9PlayerPhysicsTail( APawn* P, FLOAT Dt )
{
	P->MoveTimer -= Dt;
	P->AvgPhysicsTime = P->AvgPhysicsTime * 0.8f + Dt * 0.2f;
}

/*-----------------------------------------------------------------------------
	ACTVE_PlayerPawn::physWalking (Engine.dll 0x1036c0e0), translated. The player's walking is this, not 469e's (UT's).
	  * bStepped cleared; the steering (DS9WalkSteering: narrow doorways, off a pawn, Acceleration.Z 0); bJustTeleported
	    cleared; PushToAutoDuckTimer += dt; calcVelocity( Acceleration's direction, dt, GroundSpeed, ZoneGroundFriction,
	    0, 1, 0 ) (the original's, DS9PlayerCalcVelocity);
	  * the move: (Velocity + ZoneVelocity, at most ZoneTerminalVelocity long) x dt, minus its part along FloorNormal;
	    up to 3 moves (Iterations counts them; performPhysics starts it at 0) while more than 1% of the step remains and
	    the move is not nearly zero (every component under 0.0001). A move that hits: the static "last stepped item"
	    (0x1054aa40, -2 at first) = -2; TestForLedge with the rest of the move: true -> facing the wall and
	    ChangePhysics(13), which ends the walk when the script takes it; Out > 0 (TestStepUp stepped up): the step's fraction
	    and the rest of the move shrink by Out, bStepped, last stepped item = the hit's item, on to the next move; else a
	    ladder (CheckClimbing( Hit, Delta, 1, 0, 1, 1 ) -> facing it and ChangePhysics(14)); else the rest slides along
	    the wall (minus its part along the normal); in a narrow doorway that is all, else HitWall( (cos of the angle between
	    the move and the normal, the 2D speed, the slide's 2D length x the step's rest / dt), the hit actor ) - the player's
	    script reads it as (Angle, ImpactSpeed, SlideSpeed): grunts and hand impacts at Angle < -0.8, and walking against
	    the wall stops "trying to move" - and the moves end when the angle is under -0.8;
	  * the floor: a move down MaxStepHeight + 2; a BSP hit (item > 0) sets FloorTexture; a floor too steep (normal Z under
	    0.65), not stepped this step and not the last stepped item: the rest slides down along it, and if that ends on a
	    steep floor too, bStepped. Any floor hit: SetBase to its actor, FloorNormal = its normal;
	  * walking on: a floor with normal Z >= 0.65, or bStepped, or the hit's item the last stepped item (not -1); not
	    teleported: Velocity = (Location - OldLocation) / dt unless bStepped (AActor::Tick sets OldLocation before
	    PlayerTick), PushToAutoDuckTimer 0 when faster than 10, LocationOffset.Z and PivotOffset.Z += OldLocation.Z -
	    Location.Z (the view and the mesh ease over steps);
	  * else falling: FloorNormal 0, the down move undone, Falling, PHYS_Falling if still walking, PushToAutoDuckTimer 0;
	  * swimming at the end (the script's ChestZoneChange inside a move): startSwimming.
	The physics is not looked at between the moves (a script's fall from a move takes the floor's velocity: a force field
	knocks the player down in place). DS9_469E_PHYSWALK=1: 469e's physWalking with the port's pieces (as before).
-----------------------------------------------------------------------------*/
static INT DS9PhysWalkOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_PHYSWALK" ) && atoi( getenv( "DS9_469E_PHYSWALK" ) )==1; return O; }
static INT GDS9LastStepItem = -2;
static UBOOL DS9NearlyZero4( const FVector& V ) { return Abs( V.X )<0.0001f && Abs( V.Y )<0.0001f && Abs( V.Z )<0.0001f; }
static UBOOL DS9GetStepped( APawn* P ) { const FLedgeVars* LV = LedgeVars(); return LV && (*(DWORD*)((BYTE*)P + LV->Stepped->Offset) & LV->Stepped->BitMask)!=0; }
static void DS9PhysWalkingOrig( APawn* P, FLOAT Dt, INT Iterations )
{
	const FClimbVars* V = ClimbVars(); const FLedgeVars* LV = LedgeVars(); if( !V || !LV || !P->XLevel || Dt<=0.f ) return;
	static UObjectProperty* FloorTex = NULL; static UBOOL Looked = 0;
	if( !Looked++ ) FloorTex = FindField<UObjectProperty>( AActor::StaticClass(), TEXT("FloorTexture") );
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_PHYSWALK_LOG" ) ? atoi( getenv( "DS9_PHYSWALK_LOG" ) ) : 0;
	FCheckResult Hit( 1.f ); Hit.Item = -1;
	*(DWORD*)((BYTE*)P + LV->Stepped->Offset) &= ~LV->Stepped->BitMask;
	const UBOOL Narrow = DS9WalkSteering( P, Dt );
	P->bJustTeleported = 0;
	CV<FLOAT>( P, LV->PushToAutoDuckTimer ) += Dt;
	const FVector AccelDir = P->Acceleration.IsZero() ? P->Acceleration : P->Acceleration.SafeNormal();
	AZoneInfo* Z = P->Region.Zone;
	DS9PlayerCalcVelocity( P, AccelDir, Dt, P->GroundSpeed, Z ? Z->ZoneGroundFriction : 8.f, 0, 1 );
	FVector Desired = P->Velocity + (Z ? Z->ZoneVelocity : FVector( 0, 0, 0 ));
	const FLOAT Size = Desired.Size();
	if( Z && Z->ZoneTerminalVelocity<=Size ) Desired *= Z->ZoneTerminalVelocity / Size;
	FVector Delta = Desired * Dt; FLOAT Remaining = 1.f;
	FVector& FloorNormal = CV<FVector>( P, V->FloorNormal );
	Delta -= FloorNormal * (Delta | FloorNormal);
	INT Walls = 0, Steps = 0;
	for( ;; )
	{
		if( DS9NearlyZero4( Delta ) || Remaining<=0.01f || Iterations>=3 ) break;
		Iterations++;
		DS9MoveActor( P, Delta, P->Rotation, Hit );
		Remaining -= Hit.Time * Remaining;
		Delta *= 1.f - Hit.Time;
		if( Hit.Time>=1.f ) continue;
		GDS9LastStepItem = -2;
		FLOAT Out = 0.f;
		if( DS9TestForLedgeOrig( P, Hit, Delta, Out ) )
		{
			P->Rotation = (-Hit.Normal).Rotation();
			if( DS9ChangePhysics( P, 13 ) ) return;
		}
		if( Out>0.f )
		{
			Remaining -= Out * Remaining; DS9SetStepped( P ); GDS9LastStepItem = Hit.Item; Steps++;
			Delta *= 1.f - Out;
			continue;
		}
		const FVector N = Hit.Normal;
		if( Hit.Item>=0 && DS9CheckClimbing( P, Hit, Delta, 1, 0, 1, 1 ) )
		{
			P->Rotation = (-N).Rotation();
			if( DS9ChangePhysics( P, 14 ) ) return;
		}
		if( DS9NearlyZero4( Delta ) ) break;
		const FLOAT Len = Delta.Size(); const FLOAT Dot = (Delta * (1.f / Len)) | N;
		const FLOAT Speed2D = FVector( P->Velocity.X, P->Velocity.Y, 0 ).Size();
		Delta -= N * (Dot * Len);
		if( Narrow ) continue;
		const FVector Params( Dot, Speed2D, FVector( Delta.X, Delta.Y, 0 ).Size() * Remaining / Dt );
		Walls++;
		if( Log ) fprintf( stderr, "DS9PhysWalk: %.3f HitWall angle %.3f speed %.1f slide %.1f actor %ls\n", P->Level->TimeSeconds, Params.X, Params.Y, Params.Z, Hit.Actor ? Hit.Actor->GetName() : TEXT("-") );
		P->eventHitWall( Params, Hit.Actor );
		if( Dot<-0.8f ) break;
	}
	FVector Down( 0, 0, -(P->MaxStepHeight + 2.f) );
	DS9MoveActor( P, Down, P->Rotation, Hit );
	if( Hit.Item>0 && FloorTex && P->XLevel->Model && Hit.Item<P->XLevel->Model->Nodes.Num() )
	{
		UModel* M = P->XLevel->Model; const INT S = M->Nodes( Hit.Item ).iSurf;
		if( S>=0 && S<M->Surfs.Num() ) *(UTexture**)((BYTE*)P + FloorTex->Offset) = M->Surfs( S ).Texture;
	}
	if( Hit.Time<1.f && Hit.Normal.Z<0.65f && !DS9GetStepped( P ) && GDS9LastStepItem!=Hit.Item )
	{
		const FLOAT K = Down.Z * Hit.Normal.Z;
		Down = FVector( -(K * Hit.Normal.X), -(K * Hit.Normal.Y), Down.Z - K * Hit.Normal.Z );
		DS9MoveActor( P, Down, P->Rotation, Hit );
		if( Hit.Time<1.f && Hit.Normal.Z<0.65f ) DS9SetStepped( P );
	}
	if( Hit.Time<1.f )
	{
		if( Hit.Actor!=P->Base ) P->SetBase( Hit.Actor, 1 );
		FloorNormal = Hit.Normal;
	}
	const UBOOL Stepped = DS9GetStepped( P );
	if( (Hit.Time<1.f && FloorNormal.Z>=0.65f) || Stepped || (GDS9LastStepItem!=-1 && GDS9LastStepItem==Hit.Item) )
	{
		if( !P->bJustTeleported )
		{
			if( !Stepped ) P->Velocity = (P->Location - P->OldLocation) * (1.f / Dt);
			if( P->Velocity.Size()>10.f ) CV<FLOAT>( P, LV->PushToAutoDuckTimer ) = 0.f;
			if( !DS9StairPopOn() ) { const FLOAT Dz = P->OldLocation.Z - P->Location.Z; CV<FVector>( P, V->LocationOffset ).Z += Dz; CV<FVector>( P, V->PivotOffset ).Z += Dz; }
		}
	}
	else
	{
		FloorNormal = FVector( 0, 0, 0 );
		DS9MoveActor( P, Down * -Hit.Time, P->Rotation, Hit );
		P->eventFalling();
		if( P->Physics==PHYS_Walking ) P->setPhysics( PHYS_Falling );
		CV<FLOAT>( P, LV->PushToAutoDuckTimer ) = 0.f;
	}
	if( Log>1 || (Log && (Walls || Steps)) ) fprintf( stderr, "DS9PhysWalk: %.3f at %.1f %.1f %.1f moves %d steps %d walls %d floor %.2f stepped %d physics %d vel %.0f %.0f %.0f\n", P->Level->TimeSeconds,
		P->Location.X, P->Location.Y, P->Location.Z, Iterations, Steps, Walls, FloorNormal.Z, Stepped, P->Physics, P->Velocity.X, P->Velocity.Y, P->Velocity.Z );
	if( P->Physics==PHYS_Swimming && !P->bDeleteMe ) DS9StartSwimmingOrig( P );
}

/*-----------------------------------------------------------------------------
	ACTVE_PlayerPawn::physFalling (Engine.dll 0x1036f990) and processLanded (0x1036f850), translated.
	  * bJustTeleported cleared; the air control: the acceleration at most AirControl x AccelRate (plus (10 - the 2D speed)
	    / dt when slower than 10);
	  * feet out of water (FootRegion's zone): Velocity += (1.4 ZoneGravity + Acceleration) x clamp( 1 - 2.2 dt, 0.5, 1 )
	    x dt; feet in water: Velocity x (1 - dt x the feet zone's ZoneFluidFriction), then += (1.4 ZoneGravity +
	    Acceleration) x dt. At most ZoneTerminalVelocity long;
	  * up to 4 moves (Iterations; performPhysics starts it at 0) while more than 1% of the step remains: the move is
	    (Velocity + ZoneVelocity) x dt; swimming after a move -> startSwimming, done; a hit: its item is noted (a second
	    hit on an item seen this step counts); a floor (normal Z > 0.65) -> processLanded; else, on the 4th move with
	    Velocity.Z <= 1 and an item hit twice, processLanded when more than 99% of the step remains; else on the 1st move
	    HitWall( (cos of the angle between the move and the normal, the 2D speed, 0), the actor ) and the rest slides
	    along the wall, on later moves TwoWallAdjust (the original's, DS9TwoWallAdjustOrig); then the ladder and ledge
	    grab (DS9FallHang, DS9Ledge.h) after every move;
	  * the moves done: Velocity = (Location - OldLocation) / dt.
	processLanded: FloorNormal, Landed, PHYS_Walking on the hit actor, the acceleration made a unit vector, and the
	step's rest (over 0.01 s) walked (DS9PhysWalkingOrig with the same Iterations).
	DS9_469E_PHYSFALL=1: 469e's physFalling with the port's pieces (as before).
-----------------------------------------------------------------------------*/
static INT DS9PhysFallOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_PHYSFALL" ) && atoi( getenv( "DS9_469E_PHYSFALL" ) )==1; return O; }
static void DS9ProcessLandedOrig( APawn* P, FVector N, AActor* HitActor, FLOAT Rest, INT Iterations )
{
	const FClimbVars* V = ClimbVars(); if( V ) CV<FVector>( P, V->FloorNormal ) = N;
	P->eventLanded( N ); if( P->bDeleteMe ) return;
	P->setPhysics( PHYS_Walking, HitActor );
	P->Acceleration = P->Acceleration.SafeNormal();
	if( Rest>0.01f ) DS9PhysWalkingOrig( P, Rest, Iterations );
}
// AActor::TwoWallAdjust (0x1034d760): UT's, without 469e's 0.002 push off the wall.
static void DS9TwoWallAdjustOrig( const FVector& DesiredDir, FVector& Delta, const FVector& HitNormal, const FVector& OldHitNormal, FLOAT HitTime )
{
	if( (HitNormal | OldHitNormal)>0.f )
	{
		Delta = (Delta - HitNormal * (Delta | HitNormal)) * (1.f - HitTime);
		if( (DesiredDir | Delta)<=0.f ) Delta = FVector( 0, 0, 0 );
	}
	else
	{
		const FVector NewDir = (HitNormal ^ OldHitNormal).SafeNormal();
		Delta = NewDir * ((1.f - HitTime) * (NewDir | Delta));
		if( (DesiredDir | Delta)<0.f ) Delta *= -1.f;
	}
}
static void DS9PhysFallingOrig( APawn* P, FLOAT Dt, INT Iterations )
{
	if( !P->XLevel || Dt<=0.f ) return;
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_PHYSFALL_LOG" ) ? atoi( getenv( "DS9_PHYSFALL_LOG" ) ) : 0;
	AZoneInfo* Z = P->Region.Zone; if( !Z ) return;
	FCheckResult Hit( 1.f ); Hit.Item = -1;
	FVector OldHitNormal( 0, 0, 0 ); INT Items[4]; INT NumItems = 0; UBOOL Again = 0;
	FLOAT MaxAccel = P->AirControl * P->AccelRate;
	P->bJustTeleported = 0;
	const FLOAT Speed2D = FVector( P->Velocity.X, P->Velocity.Y, 0 ).Size();
	if( Speed2D<10.f ) MaxAccel += (10.f - Speed2D) / Dt;
	if( MaxAccel * MaxAccel < P->Acceleration.SizeSquared() ) P->Acceleration = P->Acceleration.SafeNormal() * MaxAccel;
	AZoneInfo* Feet = P->FootRegion.Zone;
	if( !(Feet && Feet->bWaterZone) )
	{
		const FLOAT K = Clamp( 1.f - Dt * 2.2f, 0.5f, 1.f ) * Dt;
		P->Velocity += (Z->ZoneGravity * 1.4f + P->Acceleration) * K;
	}
	else
	{
		P->Velocity *= 1.f - Dt * Feet->ZoneFluidFriction;
		P->Velocity += (Z->ZoneGravity * 1.4f + P->Acceleration) * Dt;
	}
	const FLOAT Speed = P->Velocity.Size();
	if( Z->ZoneTerminalVelocity<=Speed ) P->Velocity *= Z->ZoneTerminalVelocity / Speed;
	const FVector Adjusted = P->Velocity + Z->ZoneVelocity;
	FVector DesiredDir = Adjusted.SafeNormal();
	FVector Delta = Adjusted * Dt; FLOAT Remaining = 1.f;
	for( ;; )
	{
		if( Remaining<=0.01f || Iterations>3 ) { P->Velocity = (P->Location - P->OldLocation) * (1.f / Dt); return; }
		Iterations++;
		DS9MoveActor( P, Delta, P->Rotation, Hit ); if( P->bDeleteMe ) return;
		Remaining -= Hit.Time * Remaining;
		if( P->Physics==PHYS_Swimming ) { DS9StartSwimmingOrig( P ); return; }
		if( Hit.Time<1.f )
		{
			INT i = 0; while( i<NumItems && Items[i]!=Hit.Item ) i++;
			if( i==NumItems ) { if( NumItems<4 ) Items[NumItems++] = Hit.Item; } else Again = 1;
			if( Log ) fprintf( stderr, "DS9PhysFall: %.3f move %d hit item %d normal %.2f %.2f %.2f time %.3f at %.1f %.1f %.1f\n", P->Level->TimeSeconds, Iterations, Hit.Item, Hit.Normal.X, Hit.Normal.Y, Hit.Normal.Z, Hit.Time, P->Location.X, P->Location.Y, P->Location.Z );
			if( Hit.Normal.Z>0.65f ) { DS9ProcessLandedOrig( P, Hit.Normal, Hit.Actor, Remaining * Dt, Iterations ); return; }
			if( P->Velocity.Z>1.f || !Again || Iterations!=4 )
			{
				if( Iterations==1 )
				{
					const FLOAT Dot = Hit.Normal | Delta.SafeNormal();
					P->eventHitWall( FVector( Dot, FVector( P->Velocity.X, P->Velocity.Y, 0 ).Size(), 0.f ), Hit.Actor ); if( P->bDeleteMe ) return;
					Delta = (Delta - Hit.Normal * (Hit.Normal | Delta)) * (1.f - Hit.Time);
				}
				else DS9TwoWallAdjustOrig( DesiredDir, Delta, Hit.Normal, OldHitNormal, Hit.Time );
			}
			else
			{
				if( Remaining>0.99f ) { DS9ProcessLandedOrig( P, Hit.Normal, Hit.Actor, Remaining * Dt, Iterations ); return; }
				DS9TwoWallAdjustOrig( DesiredDir, Delta, Hit.Normal, OldHitNormal, Hit.Time );
			}
			OldHitNormal = Hit.Normal;
		}
		if( DS9FallHang( P, Adjusted ) ) return;
		if( P->bDeleteMe || P->Physics!=PHYS_Falling ) return;
	}
}

static void DS9_CC DS9PawnPerformPhysics( APawn* This DS9_EDXP, FLOAT Dt )
{
	{ const FLOAT Z = This->Location.Z; if( DS9PawnModes( This, Dt, GPawnPerformPhysics ) ) { DS9EaseSteps( This, Z, Dt ); return; } }
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_CLIMB" ) && atoi( getenv( "DS9_469E_CLIMB" ) )==1;
	const FClimbVars* V = Off ? NULL : ClimbVars();
	if( !V || !This->IsA( V->Class ) || This->bDeleteMe ) { const FLOAT Z = This->Location.Z; if( !This->bDeleteMe && DS9IsCtvePawn( This ) ) DS9PushOffPawn( This ); GPawnPerformPhysics( This DS9_EDXA, Dt ); DS9EaseSteps( This, Z, Dt ); return; }
	const UBOOL Swim = !DS9SwimOff() && SwimVars() && This->XLevel;
	DS9ListActors( This->XLevel );
	if( Swim ) { DS9ListWater( This->XLevel ); DS9UpdateChest( This ); if( This->bDeleteMe ) return; DS9SwimWatch( This, TEXT("before") ); }
	const BYTE Mode = This->Physics;
	if( Mode==PHYS_Swimming && Swim )
	{
		DS9PhysSwimming( This, Dt );
		if( This->bDeleteMe ) return;
		DS9PlayerPhysicsTail( This, Dt );
		DS9SwimWatch( This, TEXT("swum") );
		return;
	}
	if( Mode==13 || Mode==14 || Mode==15 )
	{
		if( Mode==14 ) DS9PhysClimbing( This, Dt ); else if( Mode==13 ) DS9PhysClambering( This, Dt ); else if( DS9LedgeFunctional() ) DS9PhysHanging( This, Dt ); else DS9PhysHangingOrig( This, Dt );
		if( !This->bDeleteMe ) DS9PlayerPhysicsTail( This, Dt );
		return;
	}
	const UBOOL OrigWalk = Mode==PHYS_Walking && !DS9OriginalWalkOff() && !DS9PhysWalkOff();
	if( Mode==PHYS_Walking && !DS9OriginalWalkOff() && !OrigWalk ) DS9WalkSteering( This, Dt );
	const UBOOL OrigFall = Mode==PHYS_Falling && !DS9OriginalWalkOff() && !DS9PhysFallOff();
	AZoneInfo* FallZone = Mode==PHYS_Falling && !DS9OriginalWalkOff() && !OrigFall ? This->Region.Zone : NULL;
	if( FallZone && FallZone->bWaterZone ) FallZone = NULL;
	FVector SavedGravity( 0, 0, 0 ), SavedAccel( 0, 0, 0 );
	if( FallZone )
	{
		// physFalling (0x1036f990): the air-control cap as UT's, then Velocity += (1.4 ZoneGravity + Acceleration) dt x
		// clamp( 1 - 2.2 dt, 0.5, 1 ). 469e's falling integrates ZoneGravity + Acceleration over dt: it runs with both scaled
		// for this step (the zone's gravity restored at once), its move and landing unchanged.
		FLOAT MaxAccel = This->AirControl * This->AccelRate, Speed2D = FVector( This->Velocity.X, This->Velocity.Y, 0 ).Size();
		if( Speed2D<10.f ) MaxAccel += (10.f - Speed2D) / Dt;
		if( This->Acceleration.SizeSquared() > MaxAccel * MaxAccel ) This->Acceleration = This->Acceleration.SafeNormal() * MaxAccel;
		const FLOAT Damp = Clamp( 1.f - Dt * 2.2f, 0.5f, 1.f );
		SavedGravity = FallZone->ZoneGravity; FallZone->ZoneGravity = SavedGravity * (1.4f * Damp); SavedAccel = This->Acceleration;
		This->Acceleration *= Damp;
	}
	const FLOAT StartZ = This->Location.Z;
	const UBOOL Step = Mode==PHYS_Walking && !DS9KnockOff() && !OrigWalk; AActor* OuterStep = GDS9PlayerStep; // DS9Physics.h: a fall asked
	if( Step ) { GDS9PlayerStep = This; GDS9PlayerFallDeferred = 0; }                                           // for from the step's moves
	if( OrigWalk || OrigFall ) { if( OrigWalk ) DS9PhysWalkingOrig( This, Dt, 0 ); else DS9PhysFallingOrig( This, Dt, 0 ); if( This->bDeleteMe ) return; DS9PlayerPhysicsTail( This, Dt ); }
	else GPawnPerformPhysics( This DS9_EDXA, Dt );
	if( Step )
	{
		GDS9PlayerStep = OuterStep; const UBOOL Fall = GDS9PlayerFallDeferred; GDS9PlayerFallDeferred = 0;
		if( Fall && !This->bDeleteMe && This->Physics==PHYS_Walking ) This->setPhysics( PHYS_Falling );
	}
	if( FallZone ) { FallZone->ZoneGravity = SavedGravity; This->Acceleration = SavedAccel; }   // the original keeps the capped acceleration
	if( Swim && !This->bDeleteMe )
	{
		const BYTE Before = This->Physics;
		DS9UpdateChest( This ); if( This->bDeleteMe ) return;
		// the original's chest event comes inside the move (SetActorZone), and physWalking and physFalling end with startSwimming
		// when the physics is swimming then (0x1036d0ae, 0x1036fe17): here the event comes after the mode
		if( (Mode==PHYS_Walking || Mode==PHYS_Falling) && Before!=PHYS_Swimming && This->Physics==PHYS_Swimming && !DS9SwimOff() ) DS9StartSwimmingOrig( This );
		DS9SwimWatch( This, TEXT("after") );
	}
	// The end of physWalking (0x1036c0e0, from 0x1036cb9a): still on a floor and not teleported, the step's height change
	// goes into LocationOffset.Z (+0xc10) and PivotOffset.Z (+0xbfc), which UpdateEyeHeight eases back to 0 (4/s, 10/s): the
	// camera's focus and the mesh glide over stairs instead of jumping with each step (469e's stepUp and floor snap).
	if( !OrigWalk && Mode==PHYS_Walking && This->Physics==PHYS_Walking && !This->bJustTeleported && !This->bDeleteMe && !DS9OriginalWalkOff() && !DS9StairPopOn() )
	{
		const FLOAT Dz = StartZ - This->Location.Z;
		CV<FVector>( This, V->LocationOffset ).Z += Dz; CV<FVector>( This, V->PivotOffset ).Z += Dz;
	}
	static const char* WalkLog = getenv( "DS9_WALK_LOG" ); static FLOAT NextWalkLog = 0.f;          // DS9_WALK_LOG=1: speed twice a second
	if( WalkLog && This->Level && This->Level->TimeSeconds>=NextWalkLog )
	{
		NextWalkLog = This->Level->TimeSeconds + (This->Physics==PHYS_Falling ? 0.05f : 0.5f); APlayerPawn* PP = (APlayerPawn*)This;
		fprintf( stderr, "DS9Walk: %.2f z %.1f vz %.1f mode %d speed %.1f (ground %.0f) accel %.0f fwd %d back %d left %d right %d walking %d crouching %d\n", This->Level->TimeSeconds, This->Location.Z, This->Velocity.Z, This->Physics,
			FVector( This->Velocity.X, This->Velocity.Y, 0 ).Size(), This->GroundSpeed, This->Acceleration.Size(), PP->bWasForward, PP->bWasBack, PP->bWasLeft, PP->bWasRight, PP->bIsWalking, PP->bIsCrouching );
	}
	static const char* BlockLog = getenv( "DS9_BLOCK_LOG" ); static FLOAT NextBlockLog = 0.f;      // DS9_BLOCK_LOG=1: what a probe ahead hits, twice a second
	if( BlockLog && This->Level && This->XLevel && This->Level->TimeSeconds>=NextBlockLog && This->Acceleration.SizeSquared()>1.f )
	{
		NextBlockLog = This->Level->TimeSeconds + 0.5f; const FVector Dir = FVector( This->Acceleration.X, This->Acceleration.Y, 0 ).SafeNormal();
		for( INT k=0; k<2; k++ )
		{
			FCheckResult Hit( 1.f ); const FVector Ext = k ? FVector( 0, 0, 0 ) : FVector( This->CollisionRadius, This->CollisionRadius, This->CollisionHeight );
			DS9LineCheckExtent( This->XLevel, Hit, This, This->Location + Dir * 40.f, This->Location, TRACE_Pawns | TRACE_Movers | TRACE_Level, Ext );
			fprintf( stderr, "DS9Block: %.2f at %.1f %.1f %.1f r %.1f h %.1f %s: time %.3f actor %ls normal %.2f %.2f %.2f at %.1f %.1f %.1f\n", This->Level->TimeSeconds, This->Location.X, This->Location.Y, This->Location.Z,
				This->CollisionRadius, This->CollisionHeight, k ? "line" : "box", Hit.Time, Hit.Actor ? Hit.Actor->GetName() : TEXT("-"), Hit.Normal.X, Hit.Normal.Y, Hit.Normal.Z, Hit.Location.X, Hit.Location.Y, Hit.Location.Z );
			if( !k && Hit.Time<1.f && atoi( BlockLog )>1 )
			{
				for( INT dz=-20; dz<=20; dz+=10 ) for( INT dx=-24; dx<=24; dx+=6 )
				{
					FCheckResult H2( 1.f ); const FVector O = This->Location + FVector( dx, 0, dz );
					DS9LineCheckExtent( This->XLevel, H2, This, O + Dir * 40.f, O, TRACE_Pawns | TRACE_Movers | TRACE_Level, Ext );
					fprintf( stderr, "%c", H2.Time<1.f ? '#' : '.' ); if( dx==24 ) fprintf( stderr, "  dz %d\n", dz );
				}
				for( INT r=18; r>=8; r-=2 ) for( INT h=51; h>=31; h-=10 )
				{
					FCheckResult H2( 1.f ); DS9LineCheckExtent( This->XLevel, H2, This, This->Location + Dir * 40.f, This->Location, TRACE_Pawns | TRACE_Movers | TRACE_Level, FVector( r, r, h ) );
					fprintf( stderr, "DS9Block:   r %d h %d time %.3f\n", r, h, H2.Time );
				}
			}
			if( Hit.Actor && Hit.Actor->IsA( AMover::StaticClass() ) )
			{
				AMover* M = (AMover*)Hit.Actor;
				fprintf( stderr, "DS9Block:   mover at %.1f %.1f %.1f rot %d %d %d key %d prev %d interp %d alpha %.2f basepos %.1f %.1f %.1f brush %d\n", M->Location.X, M->Location.Y, M->Location.Z, M->Rotation.Pitch, M->Rotation.Yaw, M->Rotation.Roll,
					M->KeyNum, M->PrevKeyNum, M->bInterpolating, M->PhysAlpha, M->BasePos.X, M->BasePos.Y, M->BasePos.Z, M->Brush!=NULL );
			}
		}
	}
	DS9ScanLowSpots( This->XLevel, This->Location ); DS9ScanStairs( This->XLevel ); DS9ScanSurfs( This->XLevel );
	if( (Mode==PHYS_Walking || Mode==PHYS_Falling) && This->Physics==Mode && !This->bDeleteMe && This->XLevel && !OrigFall ) DS9ClimbProbe( This, Dt, Mode );
}

// Replace APawn::performPhysics in every vtable of Engine.so and of this library that holds it (as DS9PhysicsInit).
__attribute__((constructor)) static void DS9ClimbInit()
{
	void* Real = DS9Sym( "_ZN5APawn14performPhysicsEf", "Engine.dll", "?performPhysics@APawn@@UAEXM@Z" );
	if( !Real ) { fprintf( stderr, "DS9Climb: APawn::performPhysics not found\n" ); return; }
	INT Patched = DS9ReplaceInVTables( Real, (void*)DS9PawnPerformPhysics );
	GPawnPerformPhysics = (FPawnPerformPhysicsABI)Real;      // only now: the scan covers this library's own data, this variable included
	if( getenv( "DS9_NATIVE_LOG" ) ) fprintf( stderr, "DS9Climb: APawn::performPhysics replaced in %d vtable slots\n", Patched );
}
