/*=============================================================================
	DS9SoftShadow.h: soft character shadows, the port's own (Engine.DS9Settings.bSoftShadows); the original's projected
	shadows (DS9Shadow.h) are the other choice. Included by DS9Shadow.h, whose DS9DrawShadow calls DS9DrawSoftShadow.

	What differs from the original's: every light that reaches the character and is not behind a wall counts (the
	original's only those with bActorShadows), weighted by brightness and distance, so the shadow falls away from where
	the light comes from and is stronger the more it comes from one side; the silhouette is drawn once into a 128x128
	mask and blurred (no double darkening, soft edges); the mask is projected along the light onto the level's own
	polygons and movers inside its reach, so it bends over steps and up walls.

	Per character (SoftState): the light direction and strength, chosen anew a few times a second (six strongest lights,
	a line check each) and eased towards, so nothing pops; the mask texture. Per frame: the mesh posed in the world
	(GetFrame), its faces filled into the mask from the light's side, blurred; then the receivers: BSP polygons met by
	the box around the swept silhouette (a walk down the node tree) and near movers' polygons, facing the light, clipped
	to the silhouette's square and to the reach, drawn PF_Modulated (as the original's) a little above the surface.
=============================================================================*/

enum { SOFT_N = 128, SOFT_POOL = 24, SOFT_BLUR = 2 };
struct FSoftState { FVector Dir; FLOAT Strength; FVector WantDir; FLOAT WantStrength, NextPick, LastDrawn, Extent; INT Slot; UBOOL Init; };
struct FSoftSlot { UTexture* Tex; AActor* Owner; INT Frame; FLOAT Time, Ext, TLow; INT Dark; FVector Dir; };      // Time and on: what the mask was made with
static TMap<TDS9Key<AActor>,FSoftState> GSoftStates;
static FSoftSlot GSoftPool[SOFT_POOL];
static ULevel* GSoftLevel = NULL; static FLOAT GSoftListTime = -1.f;
static TArray<AActor*> GSoftLights, GSoftMovers;

static void SoftLists( ULevel* L, FLOAT Now )
{
	if( L!=GSoftLevel ) { GSoftLevel = L; GSoftListTime = -1.f; GSoftStates.Empty(); for( INT i=0; i<SOFT_POOL; i++ ) GSoftPool[i].Owner = NULL; }
	if( GSoftListTime>=0.f && Now>=GSoftListTime && Now<GSoftListTime + 1.f ) return;
	GSoftListTime = Now; GSoftLights.Empty(); GSoftMovers.Empty();
	for( INT i=0; i<L->Actors.Num(); i++ )
	{
		AActor* A = L->Actors(i); if( !A || A->bDeleteMe ) continue;
		if( A->IsA( AMover::StaticClass() ) && A->Brush && A->Brush->Polys && !A->bHidden ) GSoftMovers.AddItem( A );
		if( A->LightType!=LT_None && A->LightBrightness && A->LightRadius && !A->bSpecialLit && A->LightEffect!=15 ) GSoftLights.AddItem( A );
	}
}

// The light at a character: the direction it comes from and how much of it does (0..1).
static void SoftPickLight( ULevel* Level, AActor* S, FVector& Dir, FLOAT& Strength )
{
	static UBoolProperty* Ghost = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) Ghost = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bIsGhost") );
	enum { MAXL = 6 }; AActor* Best[MAXL]; FLOAT W[MAXL]; INT Num = 0;
	FVector At = S->Location;
	for( INT i=0; i<GSoftLights.Num(); i++ )
	{
		AActor* L = GSoftLights(i); if( !L || L->bDeleteMe || L==S || L->Owner==S || L->LightType==LT_None ) continue;
		if( Ghost && (*(DWORD*)((BYTE*)L + Ghost->Offset) & Ghost->BitMask) ) continue;
		FLOAT R = 25.f * ((INT)L->LightRadius + 1), D2 = (L->Location - At).SizeSquared(); if( D2>=R * R ) continue;
		FLOAT F = 1.f - appSqrt( D2 ) / R, V = L->LightBrightness / 255.f * F * F; if( V<0.004f ) continue;
		INT k = Num; while( k>0 && W[k-1]<V ) k--;
		if( k>=MAXL ) continue;
		for( INT j=Min<INT>( Num, MAXL - 1 ); j>k; j-- ) { W[j] = W[j-1]; Best[j] = Best[j-1]; }
		W[k] = V; Best[k] = L; if( Num<MAXL ) Num++;
	}
	FVector Sum( 0, 0, 0 ); FLOAT Total = 0.f;
	for( INT i=0; i<Num; i++ )
	{
		FCheckResult Hit( 1.f ); FVector To = Best[i]->Location, From = At;
		FVector D = To - From; FLOAT Len = D.Size(); if( Len<1.f ) continue;
		D *= 1.f / Len; To = To - D * Min( Len * 0.5f, 24.f );                        // a lamp sits in its fitting: stop short of it
		DS9LineCheck( Level, Hit, S, To, From, TRACE_Level );
		if( Hit.Actor ) continue;
		Sum += D * W[i]; Total += W[i];
	}
	FLOAT Ambient = S->Region.Zone ? S->Region.Zone->AmbientBrightness / 255.f * 0.5f : 0.f;
	if( Total>0.f ) Dir = Sum * (1.f / Total);
	else Dir = FVector( 0, 0, 0.5f );
	FLOAT One = Dir.Size();                                                          // 1 = all from one side
	Strength = Total>0.f ? Clamp( One * Total / (Total + Ambient + 0.02f), 0.5f, 1.f ) : 0.4f;
	if( One<0.05f ) Dir = FVector( 0, 0, 1 ); else Dir *= 1.f / One;
	// from above: at least 32 degrees up, so shadows keep to a length and to the floor
	FLOAT Flat = appSqrt( Dir.X * Dir.X + Dir.Y * Dir.Y );
	if( Dir.Z<0.53f ) { FLOAT K = Flat>0.01f ? 0.848f / Flat : 0.f; Dir = FVector( Dir.X * K, Dir.Y * K, Flat>0.01f ? 0.53f : 1.f ); }
	Dir.Normalize();
}

// Fill a triangle of the silhouette (mask space) into the mask.
static void SoftFill( BYTE* Mask, const FLOAT* X, const FLOAT* Y )
{
	INT T = 0, M = 1, B = 2, S;
	if( Y[M]<Y[T] ) { S = M; M = T; T = S; }
	if( Y[B]<Y[T] ) { S = B; B = T; T = S; }
	if( Y[B]<Y[M] ) { S = B; B = M; M = S; }
	INT Y0 = Max( 0, appCeil( Y[T] - 0.5f ) ), Y1 = Min<INT>( SOFT_N - 1, appCeil( Y[B] - 0.5f ) - 1 );
	if( Y[B] - Y[T]<0.001f ) return;
	for( INT y=Y0; y<=Y1; y++ )
	{
		FLOAT P = y + 0.5f, Xa = X[T] + (X[B] - X[T]) * (P - Y[T]) / (Y[B] - Y[T]), Xb;
		if( P<Y[M] ) Xb = Y[M] - Y[T]>0.0001f ? X[T] + (X[M] - X[T]) * (P - Y[T]) / (Y[M] - Y[T]) : X[M];
		else Xb = Y[B] - Y[M]>0.0001f ? X[M] + (X[B] - X[M]) * (P - Y[M]) / (Y[B] - Y[M]) : X[M];
		if( Xb<Xa ) { FLOAT Q = Xa; Xa = Xb; Xb = Q; }
		INT A = Max( 0, appCeil( Xa - 0.5f ) ), E = Min<INT>( SOFT_N - 1, appCeil( Xb - 0.5f ) - 1 );
		if( E>=A ) memset( Mask + y * SOFT_N + A, 255, E - A + 1 );
	}
}
// A box blur of radius R along rows, the result transposed: twice = both ways.
static void SoftBlur( const BYTE* In, BYTE* Out, INT R )
{
	INT Div = 2 * R + 1;
	for( INT y=0; y<SOFT_N; y++ )
	{
		const BYTE* I = In + y * SOFT_N; INT Sum = 0;
		for( INT x=0; x<R; x++ ) Sum += I[x];
		for( INT x=0; x<SOFT_N; x++ )
		{
			if( x + R<SOFT_N ) Sum += I[x + R];
			if( x - R - 1>=0 ) Sum -= I[x - R - 1];
			Out[x * SOFT_N + y] = (BYTE)(Sum / Div);
		}
	}
}

static UTexture* SoftTexture( INT i )
{
	static UPalette* Pal = NULL;
	if( GSoftPool[i].Tex ) return GSoftPool[i].Tex;
	if( !Pal )
	{
		Pal = new( UObject::GetTransientPackage(), TEXT("DS9SoftShadowPalette"), RF_Transient ) UPalette;
		for( INT k=0; k<256; k++ ) { BYTE G = (BYTE)appRound( (255 - k) / 255.f * 127.5f ); Pal->Colors.AddItem( FColor( G, G, G, 255 ) ); }
		Pal->AddToRoot();
	}
	UTexture* T = new( UObject::GetTransientPackage(), *FString::Printf( TEXT("DS9SoftShadow%i"), i ), RF_Transient ) UTexture;
	T->Format = TEXF_P8; T->Palette = Pal; T->Init( SOFT_N, SOFT_N );
	if( !T->Mips.Num() ) return NULL;
	T->Mips(0).DataArray.Load(); if( T->Mips(0).DataArray.Num()<SOFT_N * SOFT_N ) return NULL;
	T->bRealtime = 1;
	T->AddToRoot(); GSoftPool[i].Tex = T;
	return T;
}

// Clip a polygon to Coord . K >= D (Coord = u, v or t of each vertex).
struct FSoftVert { FVector P; FLOAT C[3]; };
static INT SoftClip( const FSoftVert* In, INT Num, FSoftVert* Out, INT Axis, FLOAT Sign, FLOAT Limit )
{
	INT N = 0;
	for( INT i=0; i<Num; i++ )
	{
		const FSoftVert &A = In[i], &B = In[(i + 1) % Num];
		FLOAT Da = Sign * A.C[Axis] - Limit, Db = Sign * B.C[Axis] - Limit;
		if( Da>=0.f && N<31 ) Out[N++] = A;
		if( (Da>=0.f)!=(Db>=0.f) && N<31 )
		{
			FLOAT F = Da / (Da - Db); FSoftVert& O = Out[N++];
			O.P = A.P + (B.P - A.P) * F; for( INT k=0; k<3; k++ ) O.C[k] = A.C[k] + (B.C[k] - A.C[k]) * F;
		}
	}
	return N;
}

struct FSoftDraw
{
	FSceneNode* Frame; FVector Org, AxU, AxV, Dir; FLOAT Extent, TMin, TMax, Lift; FVector BoxMin, BoxMax; TArray<FTransTexture>* Pts;
};
static void SoftReceive( FSoftDraw& D, const FVector* V, INT Num, const FVector& Nrm )
{
	if( Num<3 || Num>24 || (Nrm | D.Dir)<0.12f ) return;
	FSoftVert A[32], B[32];
	for( INT i=0; i<Num; i++ )
	{
		FVector R = V[i] - D.Org; A[i].P = V[i];
		A[i].C[0] = R | D.AxU; A[i].C[1] = R | D.AxV; A[i].C[2] = -(R | D.Dir);     // t: how far down the light
	}
	FLOAT E = D.Extent;
	Num = SoftClip( A, Num, B, 0, 1.f, -E ); if( Num<3 ) return;
	Num = SoftClip( B, Num, A, 0, -1.f, -E ); if( Num<3 ) return;
	Num = SoftClip( A, Num, B, 1, 1.f, -E ); if( Num<3 ) return;
	Num = SoftClip( B, Num, A, 1, -1.f, -E ); if( Num<3 ) return;
	Num = SoftClip( A, Num, B, 2, 1.f, D.TMin ); if( Num<3 ) return;
	Num = SoftClip( B, Num, A, 2, -1.f, -D.TMax ); if( Num<3 ) return;
	FTransTexture T[32];
	for( INT i=0; i<Num; i++ )
	{
		FTransTexture& O = T[i]; appMemzero( &O, sizeof(O) );
		FVector P = A[i].P; FVector C = P.TransformPointBy( D.Frame->Coords );
		P += Nrm * (0.3f + Max( C.Z, 0.f ) * 0.002f);
		O.Point = P.TransformPointBy( D.Frame->Coords );
		if( O.Point.Z<1.f ) O.Point.Z = 1.f;
		O.Project( D.Frame ); O.ComputeOutcode( D.Frame );
		O.Light = FPlane( 1.f, 1.f, 1.f, 1.f ); O.Fog = FPlane( 0.f, 0.f, 0.f, 0.f );
		O.U = (A[i].C[0] / E * 0.5f + 0.5f) * SOFT_N; O.V = (A[i].C[1] / E * 0.5f + 0.5f) * SOFT_N;
	}
	for( INT i=1; i + 1<Num; i++ )
	{
		if( T[0].Flags & T[i].Flags & T[i+1].Flags ) continue;
		D.Pts->AddItem( T[0] ); D.Pts->AddItem( T[i] ); D.Pts->AddItem( T[i+1] );
	}
}
static void SoftWalk( FSoftDraw& D, UModel* M, INT iNode, INT Depth )
{
	while( iNode!=INDEX_NONE && Depth<2000 )
	{
		const FBspNode& N = M->Nodes( iNode ); const FPlane& Pl = N.Plane;
		FVector C = (D.BoxMin + D.BoxMax) * 0.5f, H = (D.BoxMax - D.BoxMin) * 0.5f;
		FLOAT Dist = Pl.X * C.X + Pl.Y * C.Y + Pl.Z * C.Z - Pl.W, R = Abs( Pl.X ) * H.X + Abs( Pl.Y ) * H.Y + Abs( Pl.Z ) * H.Z;
		if( Abs( Dist )<=R )
			for( INT i=iNode; i!=INDEX_NONE; i=M->Nodes(i).iPlane )
			{
				const FBspNode& Q = M->Nodes( i ); if( Q.NumVertices<3 || Q.NumVertices>24 || Q.iSurf<0 || Q.iSurf>=M->Surfs.Num() ) continue;
				const FBspSurf& Sf = M->Surfs( Q.iSurf );
				if( Sf.PolyFlags & (PF_Invisible | PF_FakeBackdrop | PF_Translucent | PF_Modulated | PF_Portal | PF_Unlit) ) continue;
				FVector V[24], Mn( 1e9f, 1e9f, 1e9f ), Mx( -1e9f, -1e9f, -1e9f );
				for( INT k=0; k<Q.NumVertices; k++ )
				{
					V[k] = M->Points( M->Verts( Q.iVertPool + k ).pVertex );
					Mn.X = Min( Mn.X, V[k].X ); Mn.Y = Min( Mn.Y, V[k].Y ); Mn.Z = Min( Mn.Z, V[k].Z );
					Mx.X = Max( Mx.X, V[k].X ); Mx.Y = Max( Mx.Y, V[k].Y ); Mx.Z = Max( Mx.Z, V[k].Z );
				}
				if( Mn.X>D.BoxMax.X || Mn.Y>D.BoxMax.Y || Mn.Z>D.BoxMax.Z || Mx.X<D.BoxMin.X || Mx.Y<D.BoxMin.Y || Mx.Z<D.BoxMin.Z ) continue;
				SoftReceive( D, V, Q.NumVertices, FVector( Q.Plane.X, Q.Plane.Y, Q.Plane.Z ) );
			}
		if( Dist>R ) iNode = N.iFront;
		else if( Dist<-R ) iNode = N.iBack;
		else { if( N.iFront!=INDEX_NONE ) SoftWalk( D, M, N.iFront, Depth + 1 ); iNode = N.iBack; }
		Depth++;
	}
}

static INT GSoftStat[8];
static void DS9DrawSoftShadow( FSceneNode* Frame, AActor* A, AActor* S, const FShadowVars* SV, FLOAT Setting )
{
	UViewport* Vp = Frame->Viewport; URenderDevice* Dev = Vp->RenDev; ULevel* Level = A->XLevel; FLOAT Now = A->Level->TimeSeconds;
	SoftLists( Level, Now );
	FVector CamPos = S->Location.TransformPointBy( Frame->Coords );
	if( CamPos.Z<-200.f || CamPos.Z>2400.f ) return;
	FLOAT Far = Clamp( (2400.f - CamPos.Z) / 800.f, 0.f, 1.f );

	FSoftState* St = GSoftStates.Find( S );
	if( !St ) { FSoftState Z; appMemzero( &Z, sizeof(Z) ); Z.Slot = INDEX_NONE; GSoftStates.Set( S, Z ); St = GSoftStates.Find( S ); if( !St ) return; }
	if( A==S || !St->Init )
	{
		FLOAT Dt = St->Init ? Now - St->LastDrawn : 1000.f; St->LastDrawn = Now;
		if( !St->Init || Dt>1.f || Dt<0.f || Now>=St->NextPick || St->NextPick>Now + 2.f )
		{
			SoftPickLight( Level, S, St->WantDir, St->WantStrength );
			St->NextPick = Now + 0.15f + 0.1f * appFrand();
		}
		if( !St->Init || Dt>1.f || Dt<0.f ) { St->Dir = St->WantDir; St->Strength = St->WantStrength; St->Init = 1; }
		else if( Dt>0.f )
		{
			FLOAT K = 1.f - appExp( -Dt * 4.f );
			St->Dir += (St->WantDir - St->Dir) * K; if( !St->Dir.Normalize() ) St->Dir = St->WantDir;
			St->Strength += (St->WantStrength - St->Strength) * K;
		}
	}
	const FDrawVars* DV = DrawVars();
	FLOAT Glow = 1.f;                                                                 // fades with the disintegration and transporter effects
	if( DV && DrawBit( A, DV->MTOn, DV->MTOnMask ) && DrawField<BYTE>( A, DV->MTOneStyle )==5 ) Glow = Clamp( DrawField<FLOAT>( A, DV->MTOneGlow ), 0.f, 1.f );

	// how high above the floor: fainter the higher, and how far down the light the shadow reaches
	FCheckResult Hit( 1.f ); FVector Start = S->Location, End = Start - FVector( 0, 0, 5.f * S->CollisionHeight + 60.f );
	DS9LineCheck( Level, Hit, S, End, Start, TRACE_Level | TRACE_Movers );
	if( !Hit.Actor ) { GSoftStat[0]++; return; }
	FLOAT Above = Max( 0.f, Start.Z - Hit.Location.Z - S->CollisionHeight );
	FLOAT Dark = St->Strength * Glow * Far * Clamp( 1.f - Above / (3.f * S->CollisionHeight + 40.f), 0.f, 1.f ) * 0.8f * Setting;
	if( Dark<0.02f ) { GSoftStat[1]++; return; }
	Dark = Min( Dark, 0.92f );

	// the silhouette seen from the light
	ULodMesh* Mesh = (ULodMesh*)A->Mesh;
	if( !Mesh->Faces.Num() || !Mesh->Wedges.Num() || Mesh->FrameVerts<=0 ) return;
	FSoftState* Own = A==S ? St : NULL; INT Slot = Own ? Own->Slot : INDEX_NONE;
	if( Slot==INDEX_NONE || GSoftPool[Slot].Owner!=A )
	{
		Slot = INDEX_NONE;
		for( INT i=0; i<SOFT_POOL; i++ ) if( GSoftPool[i].Owner==A ) { Slot = i; break; }
		for( INT i=0; i<SOFT_POOL && Slot==INDEX_NONE; i++ ) if( !GSoftPool[i].Owner || Abs( Vp->FrameCount - GSoftPool[i].Frame )>30 ) Slot = i;
		if( Slot==INDEX_NONE ) { GSoftStat[2]++; return; }
		GSoftPool[Slot].Owner = A; GSoftPool[Slot].Frame = -1; if( Own ) Own->Slot = Slot;
	}
	UTexture* Tex = SoftTexture( Slot ); if( !Tex ) return;
	FSoftDraw D; D.Frame = Frame; D.Org = S->Location; D.Dir = St->Dir;
	FVector Up = Abs( D.Dir.Z )<0.99f ? FVector( 0, 0, 1 ) : FVector( 1, 0, 0 );
	D.AxU = Up ^ D.Dir; D.AxU.Normalize(); D.AxV = D.Dir ^ D.AxU;
	// A mask up to 1/40 s old is as good as a new one (the place on the floor follows every frame): at 60 frames a second and more it is
	// not made for each. DS9_SOFT_EACH=1: each frame, as until 2026-12-01.
	static INT Each = -1; if( Each<0 ) Each = getenv( "DS9_SOFT_EACH" ) ? 1 : 0;
	FSoftSlot& Sl = GSoftPool[Slot]; const INT K = appRound( Dark * 256.f );
	FLOAT Ext = Sl.Ext, TLow = Sl.TLow;
	const UBOOL Same = Sl.Frame==Vp->FrameCount, Old = !Same && !Each && Sl.Frame>=0 && Now>=Sl.Time && Now - Sl.Time<0.024f && Abs( K - Sl.Dark )<=8 && (Sl.Dir | D.Dir)>0.9995f;
	if( Same || Old ) { Sl.Frame = Vp->FrameCount; GSoftStat[5]++; }      // (Same: a mirror or portal view the same frame)
	else
	{
	static TArray<FVector> Verts; if( Verts.Num()<Mesh->FrameVerts + 16 ) { Verts.Empty(); Verts.Add( Mesh->FrameVerts + 16 ); }
	typedef void (ULodMesh::*FPtr)( FVector*, INT, FCoords, AActor*, INT& );
	FPtr Ptr = &ULodMesh::GetFrame;
	FCoords World = GMath.UnitCoords; INT LOD = Mesh->ModelVerts;
	((FShadowGetFrameABI)(*(void***)Mesh)[VSLOT(Ptr)])( Mesh DS9_EDXA, &Verts(0), sizeof(FVector), DS9_BV_ARG(World), A, &LOD );
	if( LOD<=0 || LOD>Mesh->ModelVerts ) LOD = Mesh->ModelVerts;
	const FVector* Model = &Verts( Mesh->SpecialVerts );
	static TArray<FLOAT> U, V; if( U.Num()<LOD ) { U.Empty(); V.Empty(); U.Add( LOD ); V.Add( LOD ); }
	Ext = 8.f; TLow = -1e9f;
	for( INT i=0; i<LOD; i++ )
	{
		FVector R = Model[i] - D.Org; U(i) = R | D.AxU; V(i) = R | D.AxV; FLOAT T = -(R | D.Dir);
		Ext = Max( Ext, Max( Abs( U(i) ), Abs( V(i) ) ) ); TLow = Max( TLow, T );
	}
	if( Ext>400.f ) return;
	Ext = appCeil( Ext * 1.14f / 8.f ) * 8.f;                                        // in steps, so the mask does not swim as limbs move
	const FLOAT Scale = SOFT_N * 0.5f / Ext;

		Sl.Frame = Vp->FrameCount; Sl.Time = Now; Sl.Ext = Ext; Sl.TLow = TLow; Sl.Dark = K; Sl.Dir = D.Dir; GSoftStat[6]++;
		static BYTE Mask[SOFT_N * SOFT_N], Tmp[SOFT_N * SOFT_N]; appMemzero( Mask, sizeof(Mask) );
		INT Faces = Mesh->Faces.Num(), Wedges = Mesh->Wedges.Num();
		for( INT f=0; f<Faces; f++ )
		{
			if( f<Mesh->FaceLevel.Num() && Mesh->FaceLevel(f)>LOD ) continue;
			const FMeshFace& F = Mesh->Faces(f); FLOAT X[3], Y[3]; UBOOL Bad = 0;
			for( INT k=0; k<3 && !Bad; k++ )
			{
				INT W = F.iWedge[k];
				for( INT Guard=0; W<Wedges && Mesh->Wedges(W).iVertex>=LOD && Guard<64; Guard++ ) W = W<Mesh->CollapseWedgeThus.Num() ? Mesh->CollapseWedgeThus(W) : Wedges;
				if( W>=Wedges || Mesh->Wedges(W).iVertex>=LOD ) { Bad = 1; break; }
				INT I = Mesh->Wedges(W).iVertex; X[k] = U(I) * Scale + SOFT_N * 0.5f; Y[k] = V(I) * Scale + SOFT_N * 0.5f;
			}
			if( !Bad ) SoftFill( Mask, X, Y );
		}
		SoftBlur( Mask, Tmp, SOFT_BLUR ); SoftBlur( Tmp, Mask, SOFT_BLUR ); SoftBlur( Mask, Tmp, SOFT_BLUR - 1 ); SoftBlur( Tmp, Mask, SOFT_BLUR - 1 );
		BYTE* Out = &Tex->Mips(0).DataArray(0);
		for( INT i=0; i<SOFT_N * SOFT_N; i++ ) Out[i] = (BYTE)((Mask[i] * K) >> 8);
		for( INT i=0; i<SOFT_N; i++ ) Out[i] = Out[(SOFT_N - 1) * SOFT_N + i] = Out[i * SOFT_N] = Out[i * SOFT_N + SOFT_N - 1] = 0;
		Tex->bRealtimeChanged = 1; Tex->RealtimeChangeCount++;
	}
	D.Extent = Ext;

	// the receivers: from the middle of the body to a little past the floor under it
	FLOAT Reach = 2.5f * S->CollisionHeight + Above + 48.f;
	D.TMin = -0.5f * S->CollisionHeight; D.TMax = Max( TLow, 0.f ) + Min( Reach, 260.f );
	FVector Far1 = D.Dir * -D.TMax, Side( Abs( D.AxU.X ) + Abs( D.AxV.X ), Abs( D.AxU.Y ) + Abs( D.AxV.Y ), Abs( D.AxU.Z ) + Abs( D.AxV.Z ) );
	Side *= Ext; FVector Near1 = D.Dir * -D.TMin;
	D.BoxMin = D.Org + FVector( Min( Far1.X, Near1.X ), Min( Far1.Y, Near1.Y ), Min( Far1.Z, Near1.Z ) ) - Side;
	D.BoxMax = D.Org + FVector( Max( Far1.X, Near1.X ), Max( Far1.Y, Near1.Y ), Max( Far1.Z, Near1.Z ) ) + Side;
	static TArray<FTransTexture> Pts; Pts.Empty(); D.Pts = &Pts;
	if( Level->Model && Level->Model->Nodes.Num() ) SoftWalk( D, Level->Model, 0, 0 );
	for( INT i=0; i<GSoftMovers.Num(); i++ )
	{
		AActor* Mv = GSoftMovers(i); if( !Mv || Mv->bDeleteMe || !Mv->Brush || !Mv->Brush->Polys ) continue;
		FVector C = (D.BoxMin + D.BoxMax) * 0.5f; if( (Mv->Location - C).SizeSquared()>Square( 1200.f + (D.BoxMax - D.BoxMin).Size() ) ) continue;
		FCoords W = ((ABrush*)Mv)->ABrush::ToWorld(); UPolys* Polys = Mv->Brush->Polys;
		for( INT p=0; p<Polys->Element.Num(); p++ )
		{
			const FPoly& Po = Polys->Element(p); if( Po.NumVertices<3 || Po.NumVertices>16 ) continue;
			if( Po.PolyFlags & (PF_Invisible | PF_FakeBackdrop | PF_Translucent | PF_Modulated | PF_Portal | PF_Unlit) ) continue;
			FVector Vt[16], Lo( 1e9f, 1e9f, 1e9f ), Hi( -1e9f, -1e9f, -1e9f );
			for( INT k=0; k<Po.NumVertices; k++ )
			{
				Vt[k] = Po.Vertex[k].TransformPointBy( W );
				Lo.X = Min( Lo.X, Vt[k].X ); Lo.Y = Min( Lo.Y, Vt[k].Y ); Lo.Z = Min( Lo.Z, Vt[k].Z ); Hi.X = Max( Hi.X, Vt[k].X ); Hi.Y = Max( Hi.Y, Vt[k].Y ); Hi.Z = Max( Hi.Z, Vt[k].Z );
			}
			if( Lo.X>D.BoxMax.X || Lo.Y>D.BoxMax.Y || Lo.Z>D.BoxMax.Z || Hi.X<D.BoxMin.X || Hi.Y<D.BoxMin.Y || Hi.Z<D.BoxMin.Z ) continue;
			FVector Nr = Po.Normal.TransformVectorBy( W ); if( !Nr.Normalize() ) continue;
			SoftReceive( D, Vt, Po.NumVertices, Nr );
		}
	}
	GSoftStat[3]++; GSoftStat[4] += Pts.Num() / 3;
	if( NativeLog() && GSoftStat[3] % 500==1 )
		fprintf( stderr, "DS9SoftShadow: no floor %d, faint %d, no mask %d, drawn %d (%d triangles; masks made %d, kept %d); %s dir %.2f %.2f %.2f strength %.2f dark %.2f extent %.0f, lights %d\n", GSoftStat[0], GSoftStat[1], GSoftStat[2], GSoftStat[3], GSoftStat[4], GSoftStat[6], GSoftStat[5],
			TCHAR_TO_ANSI( A->GetName() ), D.Dir.X, D.Dir.Y, D.Dir.Z, St->Strength, Dark, Ext, GSoftLights.Num() );
	if( !Pts.Num() ) return;
	FTextureInfo Info; Tex->Lock( Info, Vp->CurrentTime, 0, Dev );
	DWORD Flags = PF_Modulated | PF_TwoSided;
	if( Dev->IsA( URenderDeviceOldUnreal469::StaticClass() ) )
		((URenderDeviceOldUnreal469*)Dev)->DrawGouraudTriangles( Frame, Info, &Pts(0), Pts.Num(), Flags, 0, NULL );
	else
		for( INT t=0; t + 2<Pts.Num(); t += 3 )
		{
			if( Pts(t).Flags | Pts(t+1).Flags | Pts(t+2).Flags ) continue;
			FTransTexture* Tri[3] = { &Pts(t), &Pts(t+1), &Pts(t+2) };
			Dev->DrawGouraudPolygon( Frame, Info, Tri, 3, Flags, NULL );
		}
	Tex->Unlock( Info );
}
