/*=============================================================================
	DS9MapFix.h: DS9-on-469e. Flaws of the shipped maps mended at level load (the original shows them too; the player asked
	for the fixes, 2026-12-07).

	Textures fitted to the BSP surfaces that carry them, where a map maps only part of a picture onto a surface that
	should show all of it:

	CM05_Kira (the Jem'Hadar attack on the Defiant): the meteor impacts on the planet, ds9skybox.SR3.SR3meteorImp01 (32x32,
	a whole flash), cover only a quarter of the picture on their surfaces, so the planet shows a red square cut from the
	flash's corner; the original game shows the same square (the map's texture coordinates; the player asked for the whole
	picture, 2026-12-07). Each surface with a listed texture gets its own texture axes (new vectors: UnrealEd shares them
	between surfaces), scaled so that the picture spans the surface once, and pans that start the picture at its edge.

	DS9_SURF_FIT=0 leaves the surfaces as the map has them; DS9_NATIVE_LOG=1 logs each surface (flags, texture span before
	and after).
=============================================================================*/

// the textures fitted (name, matched without the package)
static const TCHAR* GDS9FitTextures[] = { TEXT("SR3meteorImp01"), NULL };

static UBOOL DS9FitListed( UTexture* T )
{
	if( !T ) return 0;
	for( INT i=0; GDS9FitTextures[i]; i++ ) if( appStricmp( T->GetName(), GDS9FitTextures[i] )==0 ) return 1;
	return 0;
}

// the texture coordinates of a surface's vertices (all its nodes): their range in texels
static UBOOL DS9FitSpan( UModel* M, INT s, const FVector& U, const FVector& V, FLOAT& U0, FLOAT& U1, FLOAT& V0, FLOAT& V1, INT& Verts )
{
	const FBspSurf& S = M->Surfs( s ); const FVector& B = M->Points( S.pBase );
	U0 = V0 = 1e30f; U1 = V1 = -1e30f; Verts = 0;
	for( INT i=0; i<M->Nodes.Num(); i++ )
	{
		const FBspNode& N = M->Nodes( i );
		if( N.iSurf!=s ) continue;
		for( INT k=0; k<N.NumVertices; k++ )
		{
			const FVector& P = M->Points( M->Verts( N.iVertPool + k ).pVertex );
			FLOAT u = ((P - B) | U) + S.PanU, v = ((P - B) | V) + S.PanV;
			U0 = Min( U0, u ); U1 = Max( U1, u ); V0 = Min( V0, v ); V1 = Max( V1, v ); Verts++;
		}
	}
	return Verts>=3 && U1-U0 > 0.5f && V1-V0 > 0.5f;
}

// Once per level: the levels done (a level and Entry tick in turn, so the last one alone would not do)
static UBOOL DS9MapFixOnce( void* Key, void** Done, INT N, INT& Next )
{
	if( !Key ) return 0;
	for( INT k=0; k<N; k++ ) if( Done[k]==Key ) return 0;
	Done[Next] = Key; Next = (Next + 1) % N;
	return 1;
}

static void DS9SurfFit( ULevel* L )
{
	static void* Done[8] = { NULL }; static INT Next = 0;
	UModel* M = L ? L->Model : NULL;
	if( !M || !DS9MapFixOnce( M, Done, 8, Next ) ) return;
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_SURF_FIT" ) && atoi( getenv( "DS9_SURF_FIT" ) )==0;
	for( INT s=0; s<M->Surfs.Num(); s++ )
	{
		FBspSurf& S = M->Surfs( s );
		if( !DS9FitListed( S.Texture ) ) continue;
		const FVector U = M->Vectors( S.vTextureU ), V = M->Vectors( S.vTextureV );
		FLOAT U0, U1, V0, V1; INT Verts;
		if( !DS9FitSpan( M, s, U, V, U0, U1, V0, V1, Verts ) )
		{
			if( NativeLog() ) fprintf( stderr, "DS9SurfFit: surf %d (%ls): %d vertices, nothing to fit\n", s, S.Texture->GetName(), Verts );
			continue;
		}
		const FLOAT KU = S.Texture->USize / (U1 - U0), KV = S.Texture->VSize / (V1 - V0);
		if( NativeLog() ) fprintf( stderr, "DS9SurfFit: surf %d (%ls %dx%d) flags %08x, %d vertices: u %.1f..%.1f v %.1f..%.1f pan %d %d%s\n",
			s, S.Texture->GetName(), S.Texture->USize, S.Texture->VSize, S.PolyFlags, Verts, U0, U1, V0, V1, S.PanU, S.PanV, Off ? " (left as it is)" : "" );
		if( Off ) continue;
		// u' = ((P-B)|U)*KU + PanU' = (u - PanU)*KU + PanU' : PanU' = (PanU - U0)*KU starts the picture at the surface's edge
		S.vTextureU = M->Vectors.AddItem( U * KU );
		S.vTextureV = M->Vectors.AddItem( V * KV );
		S.PanU = (SWORD)appRound( (S.PanU - U0) * KU );
		S.PanV = (SWORD)appRound( (S.PanV - V0) * KV );
		if( NativeLog() && DS9FitSpan( M, s, M->Vectors( S.vTextureU ), M->Vectors( S.vTextureV ), U0, U1, V0, V1, Verts ) )
			fprintf( stderr, "DS9SurfFit:   now u %.1f..%.1f v %.1f..%.1f\n", U0, U1, V0, V1 );
	}
}

// Actors placed so that a seat hides part of them. CM_Defiant's briefing: Garak (DS9_Garak, DrawScale 1.2, SitIdle) sits
// with his hips below the seat of his chair, whose cushion then covers his lap (the chair seen between his shirt and his
// thighs). He is drawn higher by PrePivot (the place and the collision stay). DS9_GARAK_LIFT=<units>: another height (testing).
struct FDS9ActorLift { const TCHAR* Map; const TCHAR* Tag; FLOAT Z; };
static void DS9ActorLift( ULevel* L )
{
	static void* Done[8] = { NULL }; static INT Next = 0;
	if( !L || !L->GetOuter() || !DS9MapFixOnce( L, Done, 8, Next ) ) return;
	static FLOAT GarakZ = getenv( "DS9_GARAK_LIFT" ) ? (FLOAT)atof( getenv( "DS9_GARAK_LIFT" ) ) : 4.f;
	const FDS9ActorLift Lifts[] = { { TEXT("CM_Defiant"), TEXT("CM10b_Garak"), GarakZ } };
	for( INT k=0; k<ARRAY_COUNT(Lifts); k++ )
	{
		if( appStricmp( L->GetOuter()->GetName(), Lifts[k].Map ) ) continue;
		for( INT i=0; i<L->Actors.Num(); i++ )
		{
			AActor* A = L->Actors(i);
			if( !A || A->Tag!=FName( Lifts[k].Tag, FNAME_Find ) ) continue;
			A->PrePivot.Z += Lifts[k].Z;
			if( NativeLog() ) fprintf( stderr, "DS9MapFix: %ls drawn %.1f higher\n", A->GetName(), Lifts[k].Z );
		}
	}
}
