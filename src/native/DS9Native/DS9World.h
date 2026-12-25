/*=============================================================================
	DS9World.h: the game's natives about collision size and the level's surfaces, read from its
	Engine.dll: ResizeActor (600), GetWaterLine (603), SetSurfaceTexture (604), GetSurfaceTexture (605).
	The player's duck, crawl, climb and ledge moves resize its cylinder through ResizeActor; ladders
	are found by GetSurfaceTexture; texture changers, isolinear chip banks and Bajoran devices swap
	wall textures with SetSurfaceTexture.

	469e functions that take an FVector or FRotator by value are called through pointers of the real
	shape (see ModelPointRegion in DS9Native.cpp).
=============================================================================*/

static UBOOL DS9ModelLineCheck( UModel* Model, FCheckResult& Hit, const FVector& End, const FVector& Start, DWORD ExtraNodeFlags )
{
	typedef UBOOL (UPrimitive::*FMember)( FCheckResult&, AActor*, FVector, FVector, FVector, DWORD );
	typedef UBOOL (*FReal)( UPrimitive*, FCheckResult*, AActor*, FVector*, FVector*, FVector*, DWORD );
	FMember M = &UPrimitive::LineCheck; FVector E = End, S = Start, X( 0, 0, 0 );
#if DS9_WIN
	return (Model->*M)( Hit, NULL, E, S, X, ExtraNodeFlags );
#else
	return ((FReal)(*(void***)Model)[VSLOT(M)])( Model, &Hit, NULL, &E, &S, &X, ExtraNodeFlags );
#endif
}
static UBOOL DS9SinglePointCheck( ULevel* L, FCheckResult& Hit, const FVector& Loc, const FVector& Extent, DWORD ExtraNodeFlags, ALevelInfo* Info, UBOOL bActors )
{
	typedef UBOOL (ULevel::*FMember)( FCheckResult&, FVector, FVector, DWORD, ALevelInfo*, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, FCheckResult*, FVector*, FVector*, DWORD, ALevelInfo*, UBOOL );
	FMember M = &ULevel::SinglePointCheck; FVector P = Loc, X = Extent;
#if DS9_WIN
	return (L->*M)( Hit, P, X, ExtraNodeFlags, Info, bActors );
#else
	return ((FReal)(*(void***)L)[VSLOT(M)])( L, &Hit, &P, &X, ExtraNodeFlags, Info, bActors );
#endif
}
static UBOOL DS9FindSpot( ULevel* L, const FVector& Extent, FVector& Loc, UBOOL bCheckActors, UBOOL bAssumeFit )
{
	typedef UBOOL (ULevel::*FMember)( FVector, FVector&, UBOOL, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, FVector*, FVector*, UBOOL, UBOOL );
	FMember M = &ULevel::FindSpot; FVector X = Extent;
#if DS9_WIN
	return (L->*M)( X, Loc, bCheckActors, bAssumeFit );
#else
	return ((FReal)(*(void***)L)[VSLOT(M)])( L, &X, &Loc, bCheckActors, bAssumeFit );
#endif
}
static UBOOL DS9CheckEncroachment( ULevel* L, AActor* A, const FVector& Loc, const FRotator& Rot, UBOOL bTouchNotify )
{
	typedef UBOOL (ULevel::*FMember)( AActor*, FVector, FRotator, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, AActor*, FVector*, FRotator, UBOOL );          // FRotator by value (DS9Ghosts.h)
	FMember M = &ULevel::CheckEncroachment; FVector P = Loc; FRotator R = Rot;
#if DS9_WIN
	return (L->*M)( A, P, R, bTouchNotify );
#else
	return ((FReal)(*(void***)L)[VSLOT(M)])( L, A, &P, R, bTouchNotify );
#endif
}

// The original's surface search (0x10454180): from a BSP node, along its coplanar list (iPlane), the first node whose
// polygon contains Point (Point on the same side of every edge: (Point - v) | (Normal ^ edge), no sign change); its iSurf,
// or INDEX_NONE. A node without vertices is passed over. Corrects the line check's node, which may be a coplanar neighbour.
static INT DS9FindSurf( UModel* M, INT iNode, const FVector& P )
{
	for( INT Depth=0; iNode!=INDEX_NONE && Depth<4096; Depth++ )
	{
		FBspNode& Node = M->Nodes( iNode ); INT n = Node.NumVertices;
		if( n )
		{
			const FVector& N = M->Vectors( M->Surfs( Node.iSurf ).vNormal );
			const FVector* Prev = &M->Points( M->Verts( Node.iVertPool + n - 1 ).pVertex ); FLOAT Last = 0.f; INT i;
			for( i=0; i<n; i++ )
			{
				const FVector& V = M->Points( M->Verts( Node.iVertPool + i ).pVertex );
				FVector Side = N ^ (V - *Prev);
				FLOAT D = (P - V) | Side;
				if( (D<0.f && Last>0.f) || (D>0.f && Last<0.f) ) break;
				Prev = &V; Last = D;
			}
			if( i==n ) return Node.iSurf;
		}
		iNode = Node.iPlane;
	}
	return INDEX_NONE;
}
// The surface a line from Start to End hits (GetSurfaceTexture/SetSurfaceTexture): the model's line check, then, for a hit
// node above 0, the point where the line meets that node's surface plane, then the surface search from the node.
static INT DS9TraceSurf( ULevel* L, const FVector& Start, const FVector& End, DWORD ExtraNodeFlags, INT* HitNode=NULL )
{
	UModel* M = L ? L->Model : NULL; if( !M ) return INDEX_NONE;
	FCheckResult Hit( 1.f );
	if( DS9ModelLineCheck( M, Hit, End, Start, ExtraNodeFlags ) || Hit.Item<=0 ) return INDEX_NONE;
	FBspSurf& S = M->Surfs( M->Nodes( Hit.Item ).iSurf );
	const FVector& N = M->Vectors( S.vNormal ); const FVector& Base = M->Points( S.pBase );
	FLOAT T = ((Base - Start) | N) / ((End - Start) | N);
	if( HitNode ) *HitNode = Hit.Item;
	return DS9FindSurf( M, Hit.Item, Start + (End - Start) * T );
}

struct FDS9WorldNatives : public UObject
{
	// native(600) final function bool ResizeActor( float NewRadius, float NewHeight, optional bool bAlignToFloor,
	//     optional bool bAdjustToFit, optional bool bAdjustToTop );
	// Original (worker 0x10373de0): false for a static actor, true if the size is already that. Otherwise out of the collision
	// hash, the new size, the location raised (bAlignToFloor) or lowered (bAdjustToTop) by the change of height; for an actor
	// that collides with the world (bCollideWorld or bCollideWhenPlacing) the new cylinder must fit: a point check of the
	// level (node flags 1, no actors) or, with bAdjustToFit, FindSpot (no actors, assume fit), then no encroachment
	// (CheckEncroachment with touch notification); if it fits the actor moves there with bJustTeleported, else the old size
	// comes back and the result is false. Back into the hash; on success OldLocation = the new location when aligning, and
	// the zone is set again. (An actor that does not collide with the world keeps its Location even when aligning.)
	void execResizeActor( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(NewR); P_GET_FLOAT(NewH); P_GET_UBOOL_OPTX(bFloor,0); P_GET_UBOOL_OPTX(bFit,0); P_GET_UBOOL_OPTX(bTop,0); P_FINISH;
		AActor* A = (AActor*)this; ULevel* L = A->XLevel; *(DWORD*)Result = 0;
		if( A->bStatic || !L ) return;
		if( A->CollisionRadius==NewR && A->CollisionHeight==NewH ) { *(DWORD*)Result = 1; return; }
		FVector NewLoc = A->Location; FLOAT OldR = A->CollisionRadius, OldH = A->CollisionHeight;
		if( A->bCollideActors && L->Hash ) L->Hash->RemoveActor( A );
		A->CollisionRadius = NewR; A->CollisionHeight = NewH;
		if( bFloor ) NewLoc.Z += NewH - OldH;
		if( bTop ) NewLoc.Z -= NewH - OldH;
		UBOOL Ok = 1;
		if( A->bCollideWorld || A->bCollideWhenPlacing )
		{
			FVector Extent( NewR, NewR, NewH ); FCheckResult Hit( 1.f );
			UBOOL Found = bFit ? DS9FindSpot( L, Extent, NewLoc, 0, 1 ) : DS9SinglePointCheck( L, Hit, NewLoc, Extent, 1, L->GetLevelInfo(), 0 );
			Ok = Found && !DS9CheckEncroachment( L, A, NewLoc, A->Rotation, 1 );
			if( Ok ) { A->bJustTeleported = 1; A->Location = NewLoc; }
			else { A->CollisionRadius = OldR; A->CollisionHeight = OldH; }
		}
		if( A->bCollideActors && L->Hash ) L->Hash->AddActor( A );
		if( Ok )
		{
			if( bFloor || bTop ) A->OldLocation = NewLoc;
			L->SetActorZone( A, 0, 0 );
		}
		*(DWORD*)Result = Ok;
		if( NativeLog()>2 ) fprintf( stderr, "DS9World: ResizeActor %ls %.1f,%.1f -> %.1f,%.1f floor %d fit %d top %d: %d, Z %.1f, physics %d, state %ls, time %.2f\n", A->GetName(), OldR, OldH, NewR, NewH, bFloor, bFit, bTop, Ok, A->Location.Z, A->Physics, (A->GetStateFrame() && A->GetStateFrame()->StateNode) ? A->GetStateFrame()->StateNode->GetName() : TEXT("-"), A->Level ? A->Level->TimeSeconds : 0.f );
	}
	// native(603) final function GetWaterLine( vector Start, out Vector End );
	// Original (0x10301b13 thunk): halves the segment until its ends are less than 1 apart, keeping Start in a water zone and
	// End out of one (the midpoint's zone decides), then End = Start: the last point found under the surface.
	void execGetWaterLine( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Start); P_GET_VECTOR_REF(End); P_FINISH;
		AActor* A = (AActor*)this; UModel* M = A->XLevel ? A->XLevel->Model : NULL;
		for( INT i=0; M && i<64; i++ )
		{
			FVector Mid = (Start + *End) * 0.5f;
			FPointRegion R = ModelPointRegion( M, A->Level, Mid );
			if( R.Zone && R.Zone->bWaterZone ) Start = Mid; else *End = Mid;
			if( (*End - Start).SizeSquared()<1.f ) break;
		}
		*End = Start;
	}
	// native(604) final function SetSurfaceTexture( vector Start, vector End, Texture NewTexture, optional bool bReplaceAllWorld,
	//     optional int XORPolyFlags );
	// Original (0x10302068 thunk): the surface a line from Start to End hits (node flags 6: shoot-through and not
	// vis-blocking nodes count); its texture goes into Actor.HitTexture; nothing more if it has none or already has
	// NewTexture. Then every surface with that texture gets NewTexture and PolyFlags ^= XORPolyFlags: along the hit node's
	// coplanar list, or with bReplaceAllWorld in the level's model and every brush (and their FPolys' textures).
	void execSetSurfaceTexture( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Start); P_GET_VECTOR(End); P_GET_OBJECT(UTexture,NewTex); P_GET_UBOOL_OPTX(bAll,0); P_GET_INT_OPTX(XorFlags,0); P_FINISH;
		AActor* A = (AActor*)this; ULevel* L = A->XLevel; INT iNode = INDEX_NONE;
		INT s = DS9TraceSurf( L, Start, End, 6, &iNode );
		if( NativeLog()>2 || getenv( "DS9_SURF_LOG" ) ) fprintf( stderr, "DS9World: SetSurfaceTexture by %ls to %ls (all %d): node %d surf %d texture %ls\n", A->GetName(), NewTex ? NewTex->GetPathName() : TEXT("None"), bAll, iNode, s, s>=0 && L->Model->Surfs( s ).Texture ? L->Model->Surfs( s ).Texture->GetPathName() : TEXT("None") );
		if( s<0 ) return;
		UModel* M = L->Model; UTexture* Old = M->Surfs( s ).Texture;
		static UObjectProperty* HitTex = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) HitTex = FindField<UObjectProperty>( AActor::StaticClass(), TEXT("HitTexture") );
		if( HitTex ) *(UTexture**)((BYTE*)A + HitTex->Offset) = Old;
		if( !Old || Old==NewTex ) return;
		if( !bAll )
		{
			for( INT i=iNode; i!=INDEX_NONE; i=M->Nodes( i ).iPlane )
			{
				FBspSurf& S = M->Surfs( M->Nodes( i ).iSurf );
				if( S.Texture==Old ) { S.Texture = NewTex; S.PolyFlags ^= XorFlags; }
			}
			return;
		}
		for( INT a=0; a<L->Actors.Num(); a++ )
		{
			AActor* B = L->Actors( a ); if( !B ) continue;
			UModel* BM = B->IsA( ALevelInfo::StaticClass() ) ? L->Model : B->Brush; if( !BM ) continue;
			for( INT i=0; i<BM->Surfs.Num(); i++ ) if( BM->Surfs( i ).Texture==Old ) { BM->Surfs( i ).Texture = NewTex; BM->Surfs( i ).PolyFlags ^= XorFlags; }
			if( BM->Polys ) for( INT i=0; i<BM->Polys->Element.Num(); i++ ) if( BM->Polys->Element( i ).Texture==Old ) BM->Polys->Element( i ).Texture = NewTex;
		}
	}
	// native(605) final function texture GetSurfaceTexture( vector Start, vector End );
	// Original (0x10304764 thunk): the texture of the surface a line from Start to End hits (node flags 0), or None.
	void execGetSurfaceTexture( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Start); P_GET_VECTOR(End); P_FINISH;
		AActor* A = (AActor*)this; INT s = DS9TraceSurf( A->XLevel, Start, End, 0 );
		*(UTexture**)Result = s>=0 ? A->XLevel->Model->Surfs( s ).Texture : NULL;
		if( NativeLog()>2 ) fprintf( stderr, "DS9World: GetSurfaceTexture by %ls: %ls\n", A->GetName(), *(UTexture**)Result ? (*(UTexture**)Result)->GetPathName() : TEXT("None") );
	}
};
#define DS9_WORLD_IMPLEMENTED(n,func) static BYTE GDS9World##n = GRegisterNative( n, (Native)&FDS9WorldNatives::func );
DS9_WORLD_IMPLEMENTED(600,execResizeActor)
DS9_WORLD_IMPLEMENTED(603,execGetWaterLine)
DS9_WORLD_IMPLEMENTED(604,execSetSurfaceTexture)
DS9_WORLD_IMPLEMENTED(605,execGetSurfaceTexture)
