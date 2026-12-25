/*=============================================================================
	DS9Coronas.h: coronas hidden by the meshes in front of them (2026-12-07, a playtest report: on the title menu's flight past
	the station the lights of the pylons were seen through the docked ships).

	469e's Render decides whether a light's corona is seen with one line check from the eye to the light (GUpdateCoronas, Render.so
	0x2ffa0: ULevel::SingleLineCheck through its vtable, no source actor, TRACE_Movers | TRACE_Level, no extent), which meets the
	level's BSP and movers but no mesh: a ship, a character or a decoration between the eye and the light left the corona on top
	of it. The line check is wrapped here: while the world is drawn (DS9DrawWorldClipped sets GDS9CoronaFrame for the top frame),
	a check of exactly that form from the frame's eye that meets nothing is tried against the triangles of the meshes being drawn
	(posed as the soft shadows pose them, GetFrame at full detail, once a frame for each mesh met); a hit counts as the level's,
	and the corona fades out as it does behind a wall. Hits within 2% of the distance (at least 24 units) of the light are not
	counted: a light set on a hull's surface, or a little inside it, stays seen. Meshes that are hidden, translucent or modulated,
	or that hold the eye, never hide one.
	DS9_CORONA_MESHES=0: 469e's check alone. DS9_CORONA_LOG=1: counts every 300 hidden; 2: also every 60th light hidden and the mesh.
=============================================================================*/

struct FDS9CoronaMesh { AActor* A; FBox Box; INT Posed; TArray<FVector> Verts; TArray<INT> Tris; };
static TArray<FDS9CoronaMesh> GDS9CoronaMeshes;
static INT GDS9CoronaFrameNo = -1; static ULevel* GDS9CoronaLevel = NULL;
static INT GDS9CoronaStat[4];       // checks, hidden by a mesh, meshes posed, meshes listed

static void DS9CoronaList( FSceneNode* Frame )
{
	GDS9CoronaMeshes.Empty(); ULevel* L = Frame->Level; if( !L ) return;
	for( INT i=0; i<L->Actors.Num(); i++ )
	{
		AActor* A = L->Actors(i);
		if( !A || A->bDeleteMe || A->bHidden || A->DrawType!=DT_Mesh || !A->Mesh || !A->Mesh->IsA( ULodMesh::StaticClass() ) ) continue;
		if( A->Style==STY_Translucent || A->Style==STY_Modulated || A->ScaleGlow<=0.f ) continue;
		ULodMesh* M = (ULodMesh*)A->Mesh; if( !M->Faces.Num() || !M->Wedges.Num() || M->FrameVerts<=0 || M->Faces.Num()>30000 ) continue;
		FBox B = M->GetRenderBoundingBox( A, 0 ); if( !B.IsValid ) continue;
		const FVector& O = Frame->Coords.Origin;
		if( O.X>=B.Min.X && O.X<=B.Max.X && O.Y>=B.Min.Y && O.Y<=B.Max.Y && O.Z>=B.Min.Z && O.Z<=B.Max.Z ) continue;     // holds the eye
		FDS9CoronaMesh* E = new( GDS9CoronaMeshes )FDS9CoronaMesh; E->A = A; E->Box = B; E->Posed = 0;
	}
	GDS9CoronaStat[3] += GDS9CoronaMeshes.Num();
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_CORONA_LOG" ) ? atoi( getenv( "DS9_CORONA_LOG" ) ) : 0;
	if( Log>2 && Frame->Viewport && Frame->Viewport->FrameCount%600==0 )
		for( INT i=0; i<L->Actors.Num(); i++ ) if( AActor* A = L->Actors(i) ) if( A->DrawType==DT_Mesh && A->Mesh && !A->bHidden )
		{
			UBOOL In = 0; for( INT j=0; j<GDS9CoronaMeshes.Num(); j++ ) if( GDS9CoronaMeshes(j).A==A ) In = 1;
			fprintf( stderr, "DS9Coronas: mesh %ls (%ls, %ls) style %d %s\n", A->GetName(), A->Mesh->GetName(), A->Mesh->GetClass()->GetName(), A->Style, In ? "listed" : "not listed" );
		}
}

// the segment S + t (E - S), 0 <= t <= TMax, meets the box
static UBOOL DS9CoronaBox( const FBox& B, const FVector& S, const FVector& D, FLOAT TMax )
{
	FLOAT T0 = 0.f, T1 = TMax;
	for( INT k=0; k<3; k++ )
	{
		const FLOAT s = (&S.X)[k], d = (&D.X)[k], lo = (&B.Min.X)[k], hi = (&B.Max.X)[k];
		if( Abs( d )<1e-6f ) { if( s<lo || s>hi ) return 0; continue; }
		FLOAT a = (lo - s) / d, b = (hi - s) / d; if( a>b ) Exchange( a, b );
		T0 = Max( T0, a ); T1 = Min( T1, b ); if( T0>T1 ) return 0;
	}
	return 1;
}

static void DS9CoronaPose( FDS9CoronaMesh& E )
{
	E.Posed = 1; ULodMesh* Mesh = (ULodMesh*)E.A->Mesh; GDS9CoronaStat[2]++;
	static TArray<FVector> Verts; if( Verts.Num()<Mesh->FrameVerts + 16 ) { Verts.Empty(); Verts.Add( Mesh->FrameVerts + 16 ); }
	typedef void (ULodMesh::*FPtr)( FVector*, INT, FCoords, AActor*, INT& );
	FPtr Ptr = &ULodMesh::GetFrame;
	FCoords World = GMath.UnitCoords; INT LOD = Mesh->ModelVerts;
	((FShadowGetFrameABI)(*(void***)Mesh)[VSLOT(Ptr)])( Mesh DS9_EDXA, &Verts(0), sizeof(FVector), DS9_BV_ARG(World), E.A, &LOD );
	if( LOD<=0 || LOD>Mesh->ModelVerts ) LOD = Mesh->ModelVerts;
	E.Verts.Empty( LOD ); E.Verts.Add( LOD ); appMemcpy( &E.Verts(0), &Verts( Mesh->SpecialVerts ), LOD * sizeof(FVector) );
	const INT Faces = Mesh->Faces.Num(), Wedges = Mesh->Wedges.Num(); E.Tris.Empty( Faces * 3 );
	for( INT f=0; f<Faces; f++ )
	{
		if( f<Mesh->FaceLevel.Num() && Mesh->FaceLevel(f)>LOD ) continue;
		const FMeshFace& F = Mesh->Faces(f); INT I[3]; UBOOL Bad = 0;
		for( INT k=0; k<3 && !Bad; k++ )
		{
			INT W = F.iWedge[k];
			for( INT Guard=0; W<Wedges && Mesh->Wedges(W).iVertex>=LOD && Guard<64; Guard++ ) W = W<Mesh->CollapseWedgeThus.Num() ? Mesh->CollapseWedgeThus(W) : Wedges;
			if( W>=Wedges || Mesh->Wedges(W).iVertex>=LOD ) { Bad = 1; break; }
			I[k] = Mesh->Wedges(W).iVertex;
		}
		if( !Bad && I[0]!=I[1] && I[1]!=I[2] && I[0]!=I[2] ) { E.Tris.AddItem( I[0] ); E.Tris.AddItem( I[1] ); E.Tris.AddItem( I[2] ); }
	}
}

// a mesh's triangle meets the segment (either side; Moller-Trumbore)
static UBOOL DS9CoronaTris( const FDS9CoronaMesh& E, const FVector& S, const FVector& D, FLOAT TMax )
{
	const FVector* V = &E.Verts(0);
	for( INT i=0; i + 2<E.Tris.Num(); i+=3 )
	{
		const FVector& A = V[E.Tris(i)]; const FVector E1 = V[E.Tris(i+1)] - A, E2 = V[E.Tris(i+2)] - A;
		const FVector P = D ^ E2; const FLOAT Det = E1 | P; if( Abs( Det )<1e-8f ) continue;
		const FLOAT Inv = 1.f / Det; const FVector T = S - A;
		const FLOAT U = (T | P) * Inv; if( U<0.f || U>1.f ) continue;
		const FVector Q = T ^ E1; const FLOAT W = (D | Q) * Inv; if( W<0.f || U + W>1.f ) continue;
		const FLOAT t = (E2 | Q) * Inv; if( t>0.f && t<TMax ) return 1;
	}
	return 0;
}

static AActor* DS9CoronaHidden( FSceneNode* Frame, const FVector& Start, const FVector& End )
{
	const INT FrameNo = Frame->Viewport ? Frame->Viewport->FrameCount : 0;
	if( FrameNo!=GDS9CoronaFrameNo || Frame->Level!=GDS9CoronaLevel ) { GDS9CoronaFrameNo = FrameNo; GDS9CoronaLevel = Frame->Level; DS9CoronaList( Frame ); }
	const FVector D = End - Start; const FLOAT Len = D.Size(); if( Len<1.f ) return NULL;
	const FLOAT TMax = 1.f - Max( 24.f, 0.02f * Len ) / Len; if( TMax<=0.f ) return NULL;
	for( INT i=0; i<GDS9CoronaMeshes.Num(); i++ )
	{
		FDS9CoronaMesh& E = GDS9CoronaMeshes(i);
		if( !DS9CoronaBox( E.Box, Start, D, TMax ) ) continue;
		if( !E.Posed ) DS9CoronaPose( E );
		if( DS9CoronaTris( E, Start, D, TMax ) ) return E.A;
	}
	return NULL;
}

typedef UBOOL (DS9_CC *FCoronaSlcABI)( ULevel* This DS9_EDX, FCheckResult& Hit, AActor* Source, const FVector& End, const FVector& Start, DWORD TraceFlags, DS9_BYVAL(FVector) Extent, BYTE NodeFlags );
static FCoronaSlcABI GRealCoronaSlc = NULL;
static UBOOL DS9_CC DS9CoronaSlc( ULevel* This DS9_EDXP, FCheckResult& Hit, AActor* Source, const FVector& End, const FVector& Start, DWORD TraceFlags, DS9_BYVAL(FVector) Extent, BYTE NodeFlags )
{
	const UBOOL Clear = GRealCoronaSlc( This DS9_EDXA, Hit, Source, End, Start, TraceFlags, Extent, NodeFlags );
	FSceneNode* F = GDS9CoronaFrame;
	if( !Clear || !F || Source || TraceFlags!=(TRACE_Movers | TRACE_Level) || This!=F->Level || !DS9_BV_PTR(Extent)->IsZero() || Start!=F->Coords.Origin ) return Clear;
	GDS9CoronaStat[0]++;
	AActor* By = DS9CoronaHidden( F, Start, End ); if( !By ) return Clear;
	GDS9CoronaStat[1]++;
	Hit.Time = 0.5f; Hit.Location = Start + (End - Start) * 0.5f; Hit.Normal = FVector( 0, 0, 1 );
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_CORONA_LOG" ) ? atoi( getenv( "DS9_CORONA_LOG" ) ) : 0; static INT N = 0;
	if( Log>1 && N%10==0 ) fprintf( stderr, "DS9Coronas: %.2f the light at %.0f %.0f %.0f hidden by %ls\n", This->GetLevelInfo()->TimeSeconds, End.X, End.Y, End.Z, By->GetName() );
	if( Log && N++%300==0 ) fprintf( stderr, "DS9Coronas: %d checks, %d hidden by meshes, %d meshes posed, %d listed\n", GDS9CoronaStat[0], GDS9CoronaStat[1], GDS9CoronaStat[2], GDS9CoronaStat[3] );
	return 0;
}

__attribute__((constructor)) static void DS9CoronaInit()
{
	if( getenv( "DS9_CORONA_MESHES" ) && atoi( getenv( "DS9_CORONA_MESHES" ) )==0 ) return;
	typedef UBOOL (ULevel::*FPtr)( FCheckResult&, AActor*, const FVector&, const FVector&, DWORD, FVector, BYTE );
	FPtr Ptr = &ULevel::SingleLineCheck; size_t Slot = VSLOT(Ptr);
	GRealCoronaSlc = (FCoronaSlcABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9CoronaSlc );
}
