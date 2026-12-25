/*=============================================================================
	DS9SmoothMesh.h: the characters' models at full detail and rounder (Engine.DS9Settings.ModelDetail, Options > Video).
	Included by DS9ActorDraw.h: DS9DrawActor sets it up for each actor, the DrawGouraudTriangles wrapper refines the triangles.

	0 = the original: 469e (as the original) thins a mesh out with its distance: a few metres away a monk was 30 of his 336
	    vertices and Kira, in the game's own third-person view, 285 of her 388, with a flat-cornered head. The menu's and
	    the communicator's Kira is the same mesh (PLYR.DS9_Kira, the only one of her in uniform), seen whole.
	1 = full: every mesh whole at any distance (Actor.LODBias raised while it is drawn).
	2 = smooth (the default): full, and the triangles of the two-legged characters (a C3D mesh with a Bip01_Head bone) are
	    replaced by small curved patches through the same vertices: PN triangles (Vlachos et al., "Curved PN Triangles",
	    2001), from the vertices and the vertex normals the renderer lit them with. The pose, the skeleton, the facial
	    animation, the scale, the texture mapping and the light at the vertices are the mesh's own; only the silhouette and
	    the surface between the vertices are rounder. An edge's curve depends on its two ends alone, so neighbouring
	    triangles meet without gaps. As many pieces per edge (2..4) as the character's size on the screen deserves.
	    The renderer leaves out the triangles that face away before the device sees them, but a piece of such a triangle's
	    patch can face the eye (at the silhouette, where its absence showed as slits): the mesh's materials are two-sided
	    while a character is drawn, and the pieces that face away are left out here instead (the renderer turns a
	    backward triangle's vertices round, which shows against the vertex normals; it is turned back first).
=============================================================================*/

static INT GSmoothLevel = 1;                                   // pieces per edge for the actor being drawn (1: as it is)

static UBOOL GSmoothBoth = 0;                                  // the mesh's materials were made two-sided for the drawing
static UBOOL GSmoothKeepBack = 0;                              // and its triangles that face away are drawn too (DS9FoldMesh)

// Triangles a pose folds inside out, which the renderer leaves out as facing away. DS9_FOLD_MESHES=all draws every character
// (a C3D mesh with a head bone) two-sided with every triangle kept (the depth buffer hides those facing away; in Smooth they
// stay flat); =<name,name> these meshes only. Off by default: tried for the holes found in the cutscenes (2026-12-07), it
// closed none of them: Garak's lap in CM_Defiant's briefing is the seat's cushion drawn over him (DS9MapFix.h lifts him),
// Sisko's cupped palms in CM04_Lab are open in the mesh itself.
static UBOOL SmoothIsCharacter( UMesh* M );
static UBOOL DS9FoldMesh( UMesh* M )
{
	static FString List; static UBOOL Read = 0, All = 0, None = 0;
	if( !Read++ ) { const char* E = getenv( "DS9_FOLD_MESHES" ); List = FString( TEXT(",") ) + (E && *E ? FString( ANSI_TO_TCHAR( E ) ) : FString( TEXT("none") )) + TEXT(","); All = List==TEXT(",all,"); None = List==TEXT(",none,"); }
	if( !M || None ) return 0;
	if( All ) return SmoothIsCharacter( M );
	return appStrfind( *List, *(FString( TEXT(",") ) + M->GetName() + TEXT(",")) )!=NULL;
}

// The mesh's materials two-sided (On) or as they were; not a mesh with a two-sided material of its own.
static void SmoothBothSides( UMesh* Mesh, UBOOL On )
{
	if( !Mesh->IsA( ULodMesh::StaticClass() ) ) return;
	ULodMesh* M = (ULodMesh*)Mesh;
	if( On )
	{
		GSmoothBoth = 1;
		for( INT i=0; i<M->Materials.Num(); i++ ) if( M->Materials(i).PolyFlags & PF_TwoSided ) GSmoothBoth = 0;
	}
	if( GSmoothBoth ) for( INT i=0; i<M->Materials.Num(); i++ ) { if( On ) M->Materials(i).PolyFlags |= PF_TwoSided; else M->Materials(i).PolyFlags &= ~PF_TwoSided; }
	if( !On ) GSmoothBoth = 0;
}

static INT SmoothSetting()
{
	static UClass* C = NULL; static UIntProperty* P = NULL; static INT Env = -2;
	if( Env==-2 ) Env = getenv( "DS9_MODEL_DETAIL" ) ? atoi( getenv( "DS9_MODEL_DETAIL" ) ) : -1;
	if( GDS9TourModel>=0 ) return GDS9TourModel;
	if( Env>=0 ) return Env;
	if( !C ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("DS9Settings") ); if( C ) P = FindField<UIntProperty>( C, TEXT("ModelDetail") ); }
	UObject* D = C ? C->GetDefaultObject() : NULL;
	return D && P ? *(INT*)((BYTE*)D + P->Offset) : 2;
}

// A character: its C3D skeleton has a head.
static UBOOL SmoothIsCharacter( UMesh* M )
{
	static TMap<TDS9Key<UC3DData>,INT> Known;             // by the mesh's C3D data: that is never freed, meshes are
	UC3DData* D = C3DDataOf( M ); if( !D ) return 0;
	INT* K = Known.Find( D ); if( K ) return *K;
	INT Yes = DS9MeshHasBone( M, "Bip01_Head" );
	Known.Set( D, Yes );
	return Yes;
}

static INT SmoothLevelFor( FSceneNode* Frame, AActor* A )
{
	if( !Frame || !A || A->DrawType!=DT_Mesh || !A->Mesh || !SmoothIsCharacter( A->Mesh ) ) return 1;
	FLOAT Z = A->Location.TransformPointBy( Frame->Coords ).Z;
	if( Z<-100.f ) return 1;
	FLOAT Px = 2.f * Max( A->CollisionHeight, 30.f ) * Frame->Proj.Z / Max( Z, 30.f );     // about its height in pixels
#if defined(__aarch64__)
	return Px>500.f ? 3 : Px>140.f ? 2 : 1;                                             // (Android)
#else
	return Px>1100.f ? 4 : Px>450.f ? 3 : Px>110.f ? 2 : 1;
#endif
}

// (not inlined: the two triangles of an edge must get the same bits from it wherever they ask)
#if defined(_MSC_VER) && !defined(__clang__)
__declspec(noinline)
#else
__attribute__((noinline))
#endif
static FVector SmoothEdge( const FVector& P1, const FVector& N1, const FVector& P2, FLOAT Bulge )      // the control point next to P1 on the edge to P2
{
	FVector D = P2 - P1; FLOAT W = D | N1, Max = 0.22f * D.Size();                        // how far the tangent plane lifts it, within bounds
	W = Clamp( W, -Max, Max ) * Bulge;
	return (P1 * 2.f + P2 - N1 * W) * (1.f / 3.f);
}

// The point at share i / Level from P1 to P2 along their edge's curve, worked out from the same end whichever triangle asks, so
// the two triangles of an edge get the same numbers to the last bit (else single pixels of what is behind show through).
// C1, C2: the edge's control points next to P1 and P2 (SmoothEdge), which the triangle has already.
static FVector SmoothOnEdge( const FVector& P1, const FVector& C1, const FVector& P2, const FVector& C2, INT i, INT Level )
{
	UBOOL Swap = P1.X!=P2.X ? P1.X>P2.X : P1.Y!=P2.Y ? P1.Y>P2.Y : P1.Z>P2.Z;
	const FVector &A = Swap ? P2 : P1, &B = Swap ? P1 : P2, &Ca = Swap ? C2 : C1, &Cb = Swap ? C1 : C2;
	FLOAT t = (FLOAT)(Swap ? Level - i : i) / Level, s = 1.f - t;
	return A * (s*s*s) + (Ca * (s*s*t) + Cb * (s*t*t)) * 3.f + B * (t*t*t);
}

// The light at each vertex evened out with its neighbours' (half its own, half their mean): with a few hundred vertices per body,
// single odd normals (the middle of a forehead, the bridge of a nose) showed as dark or bright wedges across a face. Vertices on
// the border of this batch of triangles (one texture's part of the mesh) keep their own, so the parts meet as before.
// Light[i] for each of the NumPts points.
static __attribute__((noinline)) void SmoothLight( const FTransTexture* Pts, INT NumPts, TArray<FPlane>& Light )
{
	static TArray<INT> Id, First, Next; static TArray<FPlane> Own, Sum; static TArray<FLOAT> Num;
	if( Light.Num()<NumPts ) Light.Add( NumPts - Light.Num() );
	INT HashSize = 1; while( HashSize<NumPts * 2 ) HashSize <<= 1;
	if( Id.Num()<NumPts ) { INT A = NumPts - Id.Num(); Id.Add( A ); Next.Add( A ); Own.Add( A ); Sum.Add( A ); Num.Add( A ); }
	if( First.Num()<HashSize ) First.Add( HashSize - First.Num() );
	for( INT i=0; i<HashSize; i++ ) First(i) = -1;
	INT Verts = 0; static TArray<INT> Rep; if( Rep.Num()<NumPts ) Rep.Add( NumPts - Rep.Num() );
	for( INT i=0; i<NumPts; i++ )
	{
		const FVector& P = Pts[i].Point; const DWORD* D = (const DWORD*)&P.X; DWORD H = ((D[0] * 73856093u) ^ (D[1] * 19349663u) ^ (D[2] * 83492791u)); H ^= H >> 15; H &= HashSize - 1;
		INT k = First(H); while( k>=0 && !(Pts[Rep(k)].Point==P) ) k = Next(k);
		if( k<0 ) { k = Verts++; Rep(k) = i; Next(k) = First(H); First(H) = k; Own(k) = Pts[i].Light; Sum(k) = FPlane( 0, 0, 0, 0 ); Num(k) = 0.f; }
		Id(i) = k;
	}
	// each triangle adds its edges both ways; around an inner vertex every neighbour is then added once from each side
	for( INT t=0; t + 2<NumPts; t += 3 )
		for( INT k=0; k<3; k++ )
		{
			INT A = Id(t + k), B = Id(t + (k + 1) % 3); if( A==B ) continue;
			Sum(A) += Own(B); Num(A) += 1.f; Sum(B) += Own(A); Num(B) += 1.f;
		}
	static TArray<INT> Bal; if( Bal.Num()<Verts ) Bal.Add( Verts - Bal.Num() ); for( INT i=0; i<Verts; i++ ) Bal(i) = 0;
	for( INT t=0; t + 2<NumPts; t += 3 )
		for( INT k=0; k<3; k++ ) { INT A = Id(t + k), B = Id(t + (k + 1) % 3), C = Id(t + (k + 2) % 3); Bal(A) += B - C; }   // the ring of neighbours closes: each comes once as B and once as C
	for( INT i=0; i<NumPts; i++ )
	{
		INT k = Id(i);
		Light(i) = Bal(k)==0 && Num(k)>0.f ? Own(k) * 0.5f + Sum(k) * (0.5f / Num(k)) : Own(k);
		Light(i).W = Pts[i].Light.W;
	}
}

// In (NumPts / 3 triangles) refined into Out; returns the number of points.
// Only what is near the silhouette is refined: a triangle that faces the eye looks the same whole, its light and texture are linear
// in it either way. Each vertex has a bulge, 0 when its normal is within 70 degrees of the eye (cosine 0.35) to 1 from 81 degrees on
// (0.15); an edge bulges as the greater of its two ends (so both triangles at it agree), and edges without one stay straight and
// undivided: a refined triangle's points on such an edge are put on its ends. DS9_SMOOTH_ALL=1: everything, as until 2026-12-01.
static UBOOL GSmoothProject = 0;                               // also screen places and outcodes (no device that is given refined triangles needs them)
static INT GSmoothStat[2];                                     // triangles left whole, refined
static INT SmoothRefine( const FSceneNode* Frame, const FTransTexture* In, INT NumPts, INT Level, TArray<FTransTexture>& Out )
{
	INT Tris = NumPts / 3, Want = Tris * Level * Level * 3, Used = 0;
	if( Out.Num()<Want ) Out.Add( Want - Out.Num() );
	FSceneNode* F = (FSceneNode*)Frame;
	static INT All = -1; if( All<0 ) All = getenv( "DS9_SMOOTH_ALL" ) ? 1 : 0;
	// the way round the triangles on the screen are (all the same one; the other in a mirror), and the backward ones turned back
	static TArray<FTransTexture> Turned; const FTransTexture* Pts = In; FLOAT Way = 0.f;
	if( GSmoothBoth )
	{
		if( Turned.Num()<Tris * 3 ) Turned.Add( Tris * 3 - Turned.Num() );
		for( INT t=0; t<Tris; t++ )
		{
			FVector A = In[t*3].Point, B = In[t*3+1].Point, C = In[t*3+2].Point; Way += ((B - A) ^ (C - A) | A)>0.f ? 1.f : -1.f;
		}
		Way = Way>=0.f ? 1.f : -1.f;
		for( INT t=0; t<Tris; t++ )
		{
			const FTransTexture* V = In + t * 3; FTransTexture* O = &Turned( t * 3 );
			FVector A = V[0].Point, G = (V[1].Point - A) ^ (V[2].Point - A), N( V[0].Normal.X + V[1].Normal.X + V[2].Normal.X, V[0].Normal.Y + V[1].Normal.Y + V[2].Normal.Y, V[0].Normal.Z + V[1].Normal.Z + V[2].Normal.Z );
			UBOOL Back = (G | N) * Way>0.15f * G.Size() * N.Size();
			O[0] = V[0]; O[1] = V[Back ? 2 : 1]; O[2] = V[Back ? 1 : 2];
		}
		Pts = &Turned(0);
	}
	static TArray<FPlane> Li; SmoothLight( Pts, Tris * 3, Li );
	struct FWeight { FLOAT w, u, v, B[10]; }; static FWeight Wt[5][15]; static UBOOL WtDone[5] = { 0, 0, 0, 0, 0 };
	if( !WtDone[Level] )
	{
		WtDone[Level] = 1; INT n = 0;
		for( INT i=0; i<=Level; i++ ) for( INT j=0; j<=i; j++, n++ )
		{
			FWeight& W = Wt[Level][n]; FLOAT w = W.w = 1.f - (FLOAT)i / Level, v = W.v = (FLOAT)j / Level, u = W.u = 1.f - w - v;
			W.B[0] = w*w*w; W.B[1] = u*u*u; W.B[2] = v*v*v; W.B[3] = 3.f*w*w*u; W.B[4] = 3.f*w*u*u; W.B[5] = 3.f*u*u*v; W.B[6] = 3.f*u*v*v; W.B[7] = 3.f*v*v*w; W.B[8] = 3.f*v*w*w; W.B[9] = 6.f*w*u*v;
		}
	}
	for( INT t=0; t<Tris; t++ )
	{
		const FTransTexture *V = Pts + t * 3;
		if( V[0].Flags & V[1].Flags & V[2].Flags ) continue;                             // off one side of the screen (a patch bulges too little to matter)
		if( GSmoothBoth )                                                                 // every corner faces well away: no piece faces the eye
		{
			UBOOL Away = 1;
			for( INT k=0; k<3 && Away; k++ ) { FVector Nk( V[k].Normal.X, V[k].Normal.Y, V[k].Normal.Z ), Pk = V[k].Point; FLOAT D = Nk | Pk; if( D<=0.f || D * D<0.06f * Nk.SizeSquared() * Pk.SizeSquared() ) Away = 0; }
			if( Away && GSmoothKeepBack ) { for( INT k=0; k<3; k++ ) { FTransTexture& O = Out( Used++ ); O = V[k]; O.Light = Li(t * 3 + k); } continue; }      // kept flat (a fold)
			if( Away ) continue;
		}
		FVector P[3], N[3];
		for( INT k=0; k<3; k++ )
		{
			P[k] = FVector( V[k].Point.X, V[k].Point.Y, V[k].Point.Z ); N[k] = FVector( V[k].Normal.X, V[k].Normal.Y, V[k].Normal.Z );
			FLOAT L = N[k].SizeSquared(); if( L<0.25f || L>4.f ) { N[k] = FVector( 0, 0, 0 ); } else N[k] *= 1.f / appSqrt( L );
		}
		FLOAT Bu[3], Be[3];      // the vertices' bulges; the edges': 01, 12, 20
		for( INT k=0; k<3; k++ )
		{
			const FLOAT L = P[k].SizeSquared(); Bu[k] = 1.f;
			if( !All && L>0.f && !N[k].IsZero() ) Bu[k] = Clamp( (0.35f + (N[k] | P[k]) / (FLOAT)appSqrt( L )) * 5.f, 0.f, 1.f );
		}
		Be[0] = Max( Bu[0], Bu[1] ); Be[1] = Max( Bu[1], Bu[2] ); Be[2] = Max( Bu[2], Bu[0] );
		if( Be[0]==0.f && Be[1]==0.f && Be[2]==0.f )
		{
			GSmoothStat[0]++;
			if( GSmoothBoth && !GSmoothKeepBack && ((V[1].Point - V[0].Point) ^ (V[2].Point - V[0].Point) | V[0].Point) * Way<=0.f ) continue;      // (kept: drawn as it is)
			for( INT k=0; k<3; k++ ) { FTransTexture& O = Out( Used++ ); O = V[k]; O.Light = Li(t * 3 + k); }
			continue;
		}
		GSmoothStat[1]++;
		FVector B[10];      // 300 030 003 | 210 120 021 012 102 201 | 111
		B[0] = P[0]; B[1] = P[1]; B[2] = P[2];
		B[3] = SmoothEdge( P[0], N[0], P[1], Be[0] ); B[4] = SmoothEdge( P[1], N[1], P[0], Be[0] );
		B[5] = SmoothEdge( P[1], N[1], P[2], Be[1] ); B[6] = SmoothEdge( P[2], N[2], P[1], Be[1] );
		B[7] = SmoothEdge( P[2], N[2], P[0], Be[2] ); B[8] = SmoothEdge( P[0], N[0], P[2], Be[2] );
		FVector E = (B[3] + B[4] + B[5] + B[6] + B[7] + B[8]) * (1.f / 6.f), C = (P[0] + P[1] + P[2]) * (1.f / 3.f);
		B[9] = E + (E - C) * 0.5f;
		FTransTexture G[15]; INT Row[6], n = 0;
		for( INT i=0; i<=Level; i++ )
		{
			Row[i] = n;
			for( INT j=0; j<=i; j++, n++ )
			{
				const FWeight& W = Wt[Level][n]; FLOAT w = W.w, u = W.u, v = W.v;                       // w at V0, u at V1, v at V2
				FTransTexture& O = G[n];
				INT c = i==0 ? 0 : i==Level && j==0 ? 1 : i==Level && j==Level ? 2 : -1;
				// on a straight edge: the nearer of its ends
				if( c<0 && j==0 && Be[0]==0.f ) c = i * 2<=Level ? 0 : 1;
				else if( c<0 && j==i && Be[2]==0.f ) c = i * 2<=Level ? 0 : 2;
				else if( c<0 && i==Level && Be[1]==0.f ) c = j * 2<=Level ? 1 : 2;
				if( c>=0 ) { O = V[c]; O.Light = Li(t * 3 + c); continue; }
				FVector Q;
				if( j==0 ) Q = SmoothOnEdge( P[0], B[3], P[1], B[4], i, Level );                      // on an edge: exactly as its neighbour
				else if( j==i ) Q = SmoothOnEdge( P[0], B[8], P[2], B[7], i, Level );
				else if( i==Level ) Q = SmoothOnEdge( P[1], B[5], P[2], B[6], j, Level );
				else { Q = B[0] * W.B[0]; for( INT b=1; b<10; b++ ) Q += B[b] * W.B[b]; }
				O.Point = Q;
				FVector Nm = FVector( V[0].Normal.X, V[0].Normal.Y, V[0].Normal.Z ) * w + FVector( V[1].Normal.X, V[1].Normal.Y, V[1].Normal.Z ) * u + FVector( V[2].Normal.X, V[2].Normal.Y, V[2].Normal.Z ) * v;
				Nm.Normalize(); O.Normal = FPlane( Nm.X, Nm.Y, Nm.Z, w * V[0].Normal.W + u * V[1].Normal.W + v * V[2].Normal.W );
				O.Light = Li(t*3) * w + Li(t*3+1) * u + Li(t*3+2) * v;
				O.Fog = V[0].Fog * w + V[1].Fog * u + V[2].Fog * v;
				O.U = V[0].U * w + V[1].U * u + V[2].U * v; O.V = V[0].V * w + V[1].V * u + V[2].V * v;
				if( GSmoothProject ) { O.Project( F ); O.ComputeOutcode( F ); } else O.Flags = 0;
			}
		}
		for( INT i=0; i<Level; i++ )
			for( INT j=0; j<=i; j++ )
			{
				const FTransTexture *A = &G[Row[i] + j], *B = &G[Row[i+1] + j], *C = &G[Row[i+1] + j + 1], *E2 = &G[Row[i] + j + 1];
				const FVector Ga = (B->Point - A->Point) ^ (C->Point - A->Point);                // (nothing left of a piece on a straight edge)
				if( !Ga.IsZero() && (!GSmoothBoth || GSmoothKeepBack || (Ga | A->Point) * Way>0.f) ) { Out( Used++ ) = *A; Out( Used++ ) = *B; Out( Used++ ) = *C; }
				if( j>=i ) continue;
				const FVector Gb = (C->Point - A->Point) ^ (E2->Point - A->Point);
				if( !Gb.IsZero() && (!GSmoothBoth || GSmoothKeepBack || (Gb | A->Point) * Way>0.f) ) { Out( Used++ ) = *A; Out( Used++ ) = *C; Out( Used++ ) = *E2; }
			}
	}
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_SMOOTH_STATS" ) ? 1 : 0;
	if( Log ) { static INT n = 0; if( ++n%5000==0 ) fprintf( stderr, "DS9Smooth: triangles whole %d, refined %d\n", GSmoothStat[0], GSmoothStat[1] ); }
	return Used;
}
