/*=============================================================================
	C3DEval.h: the C3D data of a mesh and the evaluation of a pose from it.
	Included by DS9Native.cpp after the block reader (FC3DVal, FC3DRec, FC3DParser).

	Everything here is a port of tools/c3d_skin.py, function by function;
	that file reproduces the original engine (checked in the emulator, docs/FORMAT.md) and
	carries the addresses of the original routines. scripts/c3d-check.sh compares this code
	with dumps of the original for the same inputs.

	Conventions: C3D axes and character space unless a name says Unreal; matrices are a 3x3
	rotation (row-major) and a translation, x' = R.x + T; a bone's local transform is
	matrix2 . A, where A is its animation transform (the original's runtime bone holds the
	same A); angles of rotators are Unreal units (65536 per turn).
=============================================================================*/

struct FC3DM { DOUBLE R[9]; DOUBLE T[3]; };

static inline FC3DM C3DIdent() { FC3DM M; for( INT i=0; i<9; i++ ) M.R[i] = (i%4)==0; M.T[0] = M.T[1] = M.T[2] = 0; return M; }
static inline void C3DMul3( const DOUBLE* A, const DOUBLE* B, DOUBLE* O )          // O = A . B (O is neither A nor B)
{
	for( INT r=0; r<3; r++ ) for( INT c=0; c<3; c++ ) O[r*3+c] = A[r*3+0]*B[0+c] + A[r*3+1]*B[3+c] + A[r*3+2]*B[6+c];
}
static inline void C3DTr3( const DOUBLE* A, DOUBLE* O ) { for( INT r=0; r<3; r++ ) for( INT c=0; c<3; c++ ) O[r*3+c] = A[c*3+r]; }
static inline void C3DVec3( const DOUBLE* M, const DOUBLE* V, DOUBLE* O ) { for( INT r=0; r<3; r++ ) O[r] = M[r*3+0]*V[0] + M[r*3+1]*V[1] + M[r*3+2]*V[2]; }
static inline void C3DPoint( const FC3DM& M, const DOUBLE* V, DOUBLE* O ) { C3DVec3( M.R, V, O ); for( INT i=0; i<3; i++ ) O[i] += M.T[i]; }
static inline FC3DM operator*( const FC3DM& A, const FC3DM& B )
{
	FC3DM O; C3DMul3( A.R, B.R, O.R ); C3DVec3( A.R, B.T, O.T ); for( INT i=0; i<3; i++ ) O.T[i] += A.T[i]; return O;
}
static void C3DInv3( const DOUBLE* M, DOUBLE* O )
{
	DOUBLE C[9] = { M[4]*M[8]-M[5]*M[7], M[2]*M[7]-M[1]*M[8], M[1]*M[5]-M[2]*M[4],
	                M[5]*M[6]-M[3]*M[8], M[0]*M[8]-M[2]*M[6], M[2]*M[3]-M[0]*M[5],
	                M[3]*M[7]-M[4]*M[6], M[1]*M[6]-M[0]*M[7], M[0]*M[4]-M[1]*M[3] };
	DOUBLE D = M[0]*C[0] + M[1]*C[3] + M[2]*C[6];
	for( INT i=0; i<9; i++ ) O[i] = C[i] / D;
}
static FC3DM C3DInv( const FC3DM& M )
{
	FC3DM O; C3DInv3( M.R, O.R ); C3DVec3( O.R, M.T, O.T ); for( INT i=0; i<3; i++ ) O.T[i] = -O.T[i]; return O;
}
static inline void C3DCross( const DOUBLE* A, const DOUBLE* B, DOUBLE* O ) { O[0] = A[1]*B[2]-A[2]*B[1]; O[1] = A[2]*B[0]-A[0]*B[2]; O[2] = A[0]*B[1]-A[1]*B[0]; }
static inline DOUBLE C3DLen( const DOUBLE* A ) { return sqrt( A[0]*A[0] + A[1]*A[1] + A[2]*A[2] ); }
static inline DOUBLE C3DClamp( DOUBLE X, DOUBLE Lo, DOUBLE Hi ) { return X<Lo ? Lo : (X>Hi ? Hi : X); }
// A C3DTRMATRIX of the file: 9 rotation values column-major, then the translation.
static FC3DM C3DFileMatrix( const BYTE* P )
{
	const FLOAT* M = (const FLOAT*)P; FC3DM O;
	for( INT r=0; r<3; r++ ) for( INT c=0; c<3; c++ ) O.R[r*3+c] = M[c*3+r];
	for( INT i=0; i<3; i++ ) O.T[i] = M[9+i];
	return O;
}

// Field positions (names as in tools/c3d.py).
enum { C3DM_Scale = 2, C3DM_Tris = 5, C3DM_TriVerts = 6, C3DM_AnimInfo = 8, C3DM_MeshAnims = 9, C3DM_SkinAnims = 10, C3DM_RootBone = 12,
       C3DM_AnimGroups = 13, C3DM_IkChains = 15, C3DM_AttachPts = 16, C3DM_AltMeshes = 17, C3DM_PreAttach = 18, C3DM_CharScale = 19 };
enum { C3DA_Name = 0, C3DA_Duration = 1 };
enum { C3DB_Name = 0, C3DB_Groups = 1, C3DB_Offsets = 2, C3DB_Weights = 3, C3DB_Verts = 4, C3DB_Matrix2 = 6, C3DB_Anims = 7, C3DB_Children = 8, C3DB_Limits = 10 };
enum { C3DK_PosKeys = 0, C3DK_RotKeys = 1 };
enum { C3DI_Name = 0, C3DI_Root = 1, C3DI_End = 2, C3DI_Matrix = 3, C3DI_Steps = 4, C3DI_Passes = 5, C3DI_Threshold = 6 };
enum { C3DP_Name = 0, C3DP_Kind = 1, C3DP_Tri = 2, C3DP_Matrix = 3 };

static UBOOL C3DNameIs( const FC3DVal& N, const char* Name ) { INT Len = strlen( Name ); return N.N==Len && !strncasecmp( (const char*)N.P, Name, Len ); }
static UBOOL C3DSameName( const FC3DVal& A, const FC3DVal& B ) { return A.N==B.N && !strncasecmp( (const char*)A.P, (const char*)B.P, A.N ); }

struct FC3DBone
{
	const FC3DRec* Rec; INT Parent;
	FC3DM M2;            // matrix2: the bone's transform relative to its parent before animation
	FC3DM Bind;          // the matrix2 chain down to this bone (the "bind" pose the Rel queries and RemoveRotation refer to)
	INT   Group;         // the animation group the bone follows: the highest in its list
};

class UC3DData : public UObject
{
	DECLARE_CLASS(UC3DData,UObject,0,Engine)
	INT Format; TArray<BYTE> Data;
	FC3DRec Root; TArray<void*> Blocks; TArray<FC3DBone> Bones; UBOOL Parsed, ParseOk; INT NumVerts;
	UC3DData() : Format(1), Parsed(0), ParseOk(0), NumVerts(0) {}
	void Serialize( FArchive& Ar ) { UObject::Serialize( Ar ); Ar << Format << Data; }
	void Destroy() { for( INT i=0; i<Blocks.Num(); i++ ) appFree( Blocks(i) ); Blocks.Empty(); UObject::Destroy(); }
	void AddBone( const FC3DRec* B, INT Parent )
	{
		INT k = Bones.Add(); Bones(k).Rec = B; Bones(k).Parent = Parent;
		Bones(k).M2 = C3DFileMatrix( B->F[C3DB_Matrix2].P );
		Bones(k).Bind = Parent<0 ? Bones(k).M2 : Bones(Parent).Bind * Bones(k).M2;
		const FC3DVal& G = B->F[C3DB_Groups]; INT Group = 0;
		for( INT i=0; i<G.N; i++ ) Group = Max( Group, ((const INT*)G.P)[i] );
		Bones(k).Group = Group;
		const FC3DVal& V = B->F[C3DB_Verts];
		for( INT i=0; i<V.N; i++ ) NumVerts = Max( NumVerts, ((const INT*)V.P)[i] + 1 );
		const FC3DVal& Ch = B->F[C3DB_Children];
		for( INT i=0; i<Ch.N; i++ ) AddBone( &Ch.Recs[i], k );      // (Bones may move: nothing above keeps a reference across this)
	}
	UBOOL Parse()
	{
		if( Parsed ) return ParseOk;
		Parsed = 1; if( !Data.Num() ) return 0;
		FC3DParser Ps( &Data(0), Data.Num(), Blocks ); Ps.Record( Root, C3DT_C3DMESH );
		ParseOk = !Ps.Bad && Ps.P==Ps.End;
		if( ParseOk )
		{
			AddBone( &Root.F[C3DM_RootBone].Recs[0], -1 );
			const FC3DVal& MA = Root.F[C3DM_MeshAnims];              // a vertex-animated mesh: the vertex count is that of its keys
			for( INT i=0; i<MA.N; i++ ) { const FC3DVal& K = MA.Recs[i].F[0]; if( K.N ) NumVerts = Max( NumVerts, K.Recs[0].F[1].N ); }
		}
		return ParseOk;
	}
	FLOAT CharScale() { return *(const FLOAT*)Root.F[C3DM_CharScale].P; }
	// Index of an animation by name (animation info list), its duration in *Duration.
	INT FindAnim( const char* Name, FLOAT* Duration )
	{
		const FC3DVal& A = Root.F[C3DM_AnimInfo];
		for( INT i=0; i<A.N; i++ )
			if( C3DNameIs( A.Recs[i].F[C3DA_Name], Name ) ) { if( Duration ) *Duration = *(const FLOAT*)A.Recs[i].F[C3DA_Duration].P; return i; }
		return -1;
	}
	FLOAT Duration( INT Anim ) { const FC3DVal& A = Root.F[C3DM_AnimInfo]; return Anim>=0 && Anim<A.N ? *(const FLOAT*)A.Recs[Anim].F[C3DA_Duration].P : 0.f; }
	const FC3DBone* FindBone( const FC3DVal& Name )          // exact spelling: how a borrowed animation finds its bone
	{
		for( INT i=0; i<Bones.Num(); i++ ) { const FC3DVal& N = Bones(i).Rec->F[C3DB_Name]; if( N.N==Name.N && !memcmp( N.P, Name.P, N.N ) ) return &Bones(i); }
		return NULL;
	}
	INT BoneIndex( const char* Name ) { for( INT i=0; i<Bones.Num(); i++ ) if( C3DNameIs( Bones(i).Rec->F[C3DB_Name], Name ) ) return i; return -1; }
	INT BoneIndex( const FC3DVal& Name ) { for( INT i=0; i<Bones.Num(); i++ ) if( C3DSameName( Bones(i).Rec->F[C3DB_Name], Name ) ) return i; return -1; }
	INT FindIn( INT Field, const char* Name )                // index of a named record in one of the mesh's lists (groups, chains, attachment points)
	{
		const FC3DVal& L = Root.F[Field];
		for( INT i=0; i<L.N; i++ ) if( C3DNameIs( L.Recs[i].F[0], Name ) ) return i;
		return -1;
	}
	// The number of keys of the vertex animation with this index (0: the animation is skeletal, or there is none).
	INT VertexKeys( INT Anim ) { const FC3DVal& MA = Root.F[C3DM_MeshAnims]; return Anim>=0 && Anim<MA.N ? MA.Recs[Anim].F[0].N : 0; }
};

static UC3DData* C3DDataByPath( const FC3DVal& Name );

// The mesh that holds a named animation: the mesh itself, or the first of its alternate meshes that has it (in list order).
// The mesh is parsed first: callers such as C3DFixAnimRates (after 469e's PlayAnim/LoopAnim/TweenAnim) can come before the
// mesh was ever drawn, and an unparsed mesh has no records to search (CM04_Lab crashed there, 2026-11-27).
static INT C3DFindAnim( UC3DData* Mesh, const char* Name, UC3DData*& Source, FLOAT* Duration )
{
	Source = Mesh; if( !Mesh || !Mesh->Parse() ) return -1;
	INT Index = Mesh->FindAnim( Name, Duration );
	const FC3DVal& Alt = Mesh->Root.F[C3DM_AltMeshes];
	for( INT a=0; a<Alt.N && Index<0; a++ )
	{
		UC3DData* S = C3DDataByPath( Alt.Recs[a].F[0] );
		if( S && S->Parse() ) { Index = S->FindAnim( Name, Duration ); if( Index>=0 ) Source = S; }
	}
	return Index;
}
// The mesh whose IK chains a mesh uses: its own, or those of the first alternate mesh that has any (the humans' are in shared.Male).
static UC3DData* C3DChainOwner( UC3DData* Mesh )
{
	if( Mesh->Root.F[C3DM_IkChains].N ) return Mesh;
	const FC3DVal& Alt = Mesh->Root.F[C3DM_AltMeshes];
	for( INT a=0; a<Alt.N; a++ ) { UC3DData* S = C3DDataByPath( Alt.Recs[a].F[0] ); if( S && S->Parse() && S->Root.F[C3DM_IkChains].N ) return S; }
	return NULL;
}

/*-----------------------------------------------------------------------------
	Keys, quaternions, Euler angles.
-----------------------------------------------------------------------------*/

static void C3DRotKey( const BYTE* K, DOUBLE Q[4] )          // 4-byte time, then the 6-byte packed quaternion (Engine.dll 0x104b3e70)
{
	DWORD V = *(const DWORD*)(K+4); _WORD W = *(const _WORD*)(K+8);
	Q[0] = (V & 0x7FF) / 1023.0 - 1; Q[1] = ((V >> 11) & 0x7FF) / 1023.0 - 1; Q[2] = (V >> 22) / 511.0 - 1; Q[3] = W / 32767.0 - 1;
}
// Which two keys bracket Time, and the fraction between them (sample() of c3d_skin.py). The key's time is its first field.
static void C3DSample( const FC3DVal& Keys, DOUBLE Time, INT& A, INT& B, DOUBLE& Frac )
{
	#define KEYTIME(i) ((DOUBLE)*(const FLOAT*)(Keys.P + (i)*Keys.Stride))
	A = B = 0; Frac = 0;
	if( Keys.N==1 || Time<=KEYTIME(0) ) return;
	for( INT i=0; i+1<Keys.N; i++ )
		if( Time<KEYTIME(i+1) ) { A = i; B = i+1; DOUBLE T0 = KEYTIME(i), T1 = KEYTIME(i+1); Frac = T1>T0 ? (Time-T0)/(T1-T0) : 0; return; }
	A = B = Keys.N-1;
	#undef KEYTIME
}
// The game's interpolation (FUN_104b4540 after the hemisphere flip of FUN_104b38a0): raw quaternions in, no normalising.
static void C3DSlerp( const DOUBLE* A, const DOUBLE* InB, DOUBLE F, DOUBLE* Q )
{
	DOUBLE B[4] = { InB[0], InB[1], InB[2], InB[3] }, D = A[0]*B[0] + A[1]*B[1] + A[2]*B[2] + A[3]*B[3], O[4];
	if( D<0 ) { for( INT i=0; i<4; i++ ) B[i] = -B[i]; D = -D; }
	if( 1.0-D<=1e-6 ) { for( INT i=0; i<4; i++ ) O[i] = (1-F)*A[i] + F*B[i]; }
	else { DOUBLE Th = acos( D<1.0 ? D : 1.0 ), S = sin( Th ), Wa = sin( (1-F)*Th )/S, Wb = sin( F*Th )/S; for( INT i=0; i<4; i++ ) O[i] = Wa*A[i] + Wb*B[i]; }
	for( INT i=0; i<4; i++ ) Q[i] = O[i];
}
static void C3DQuatMatrix( const DOUBLE* InQ, DOUBLE* M )       // 3x3 row-major, from the normalised quaternion
{
	DOUBLE L = sqrt( InQ[0]*InQ[0] + InQ[1]*InQ[1] + InQ[2]*InQ[2] + InQ[3]*InQ[3] ), x = InQ[0]/L, y = InQ[1]/L, z = InQ[2]/L, w = InQ[3]/L;
	M[0] = 1-2*(y*y+z*z); M[1] = 2*(x*y-z*w);   M[2] = 2*(x*z+y*w);
	M[3] = 2*(x*y+z*w);   M[4] = 1-2*(x*x+z*z); M[5] = 2*(y*z-x*w);
	M[6] = 2*(x*z-y*w);   M[7] = 2*(y*z+x*w);   M[8] = 1-2*(x*x+y*y);
}
static void C3DMatrixQuat( const DOUBLE* R, DOUBLE* Q )         // the inverse of C3DQuatMatrix
{
	DOUBLE t = R[0] + R[4] + R[8];
	if( t>0 ) { DOUBLE s = sqrt( t+1 )*2; Q[0] = (R[7]-R[5])/s; Q[1] = (R[2]-R[6])/s; Q[2] = (R[3]-R[1])/s; Q[3] = s/4; return; }
	INT i = 0; if( R[4]>R[i*4] ) i = 1; if( R[8]>R[i*4] ) i = 2;
	INT j = (i+1)%3, k = (i+2)%3; DOUBLE s = sqrt( 1 + R[i*4] - R[j*4] - R[k*4] )*2;
	Q[i] = s/4; Q[j] = (R[j*3+i] + R[i*3+j])/s; Q[k] = (R[k*3+i] + R[i*3+k])/s; Q[3] = (R[k*3+j] - R[j*3+k])/s;
}
// R <- the rotation part way from R0 to R1 (slerp of their quaternions by Weight).
static void C3DBlendRotation( const DOUBLE* R0, const DOUBLE* R1, DOUBLE Weight, DOUBLE* R )
{
	DOUBLE Q0[4], Q1[4], Q[4]; C3DMatrixQuat( R0, Q0 ); C3DMatrixQuat( R1, Q1 ); C3DSlerp( Q0, Q1, Weight, Q ); C3DQuatMatrix( Q, R );
}
static void C3DRx( DOUBLE t, DOUBLE* M ) { DOUBLE c = cos(t), s = sin(t); DOUBLE R[9] = { 1,0,0, 0,c,-s, 0,s,c }; appMemcpy( M, R, sizeof R ); }
static void C3DRy( DOUBLE t, DOUBLE* M ) { DOUBLE c = cos(t), s = sin(t); DOUBLE R[9] = { c,0,s, 0,1,0, -s,0,c }; appMemcpy( M, R, sizeof R ); }
static void C3DRz( DOUBLE t, DOUBLE* M ) { DOUBLE c = cos(t), s = sin(t); DOUBLE R[9] = { c,-s,0, s,c,0, 0,0,1 }; appMemcpy( M, R, sizeof R ); }
static void C3DEulerCompose( DOUBLE a, DOUBLE b, DOUBLE c, DOUBLE* M )       // FUN_104ac820: Ry(a) . Rx(b) . Rz(c)
{
	DOUBLE Y[9], X[9], Z[9], YX[9]; C3DRy( a, Y ); C3DRx( b, X ); C3DRz( c, Z ); C3DMul3( Y, X, YX ); C3DMul3( YX, Z, M );
}
static void C3DEulerDecompose( const DOUBLE* R, DOUBLE& a, DOUBLE& b, DOUBLE& c )      // FUN_104ad170
{
	b = asin( C3DClamp( -R[5], -1, 1 ) );
	DOUBLE d = sqrt( R[8]*R[8] + R[2]*R[2] );
	if( d>=1e-4 )
	{
		DOUBLE a0 = asin( C3DClamp( R[2]/d, -1, 1 ) );
		a = R[8]>=0 ? a0 : (R[2]>=0 ? M_PI - a0 : -M_PI - a0);
	}
	else a = 0;
	DOUBLE cc = cos( a )*R[0] - sin( a )*R[6];
	if( cc>=0.9999 ) { c = 0; return; }
	c = acos( C3DClamp( cc, -1, 1 ) );
	DOUBLE Y[9], X[9], YX[9], E[3] = { 0, 1, 0 }, V[3]; C3DRy( a, Y ); C3DRx( b, X ); C3DMul3( Y, X, YX ); C3DVec3( YX, E, V );
	if( R[0]*V[0] + R[3]*V[1] + R[6]*V[2] < 0 ) c = -c;
}
static void C3DAxisAngle( const DOUBLE* Ax, DOUBLE Angle, DOUBLE* M )
{
	DOUBLE x = Ax[0], y = Ax[1], z = Ax[2], c = cos( Angle ), s = sin( Angle ), C = 1-c;
	DOUBLE R[9] = { c+x*x*C, x*y*C-z*s, x*z*C+y*s,  y*x*C+z*s, c+y*y*C, y*z*C-x*s,  z*x*C-y*s, z*y*C+x*s, c+z*z*C };
	appMemcpy( M, R, sizeof R );
}
// FUN_104ad3e0 (InheritBone): remove components of a rotation by a swing-twist split; yaw is about y, pitch about x, roll about z.
static void C3DClearRotation( const DOUBLE* Rel, UBOOL Yaw, UBOOL Pitch, UBOOL Roll, DOUBLE* Out )
{
	INT n = (Yaw!=0) + (Pitch!=0) + (Roll!=0);
	if( n==0 ) { appMemcpy( Out, Rel, sizeof(DOUBLE)*9 ); return; }
	if( n==3 ) { FC3DM I = C3DIdent(); appMemcpy( Out, I.R, sizeof I.R ); return; }
	UBOOL Want = n==1; INT k = (Yaw!=0)==Want ? 1 : ((Pitch!=0)==Want ? 0 : 2);        // the one flag set, or the one flag not set
	DOUBLE Col[3] = { Rel[k], Rel[3+k], Rel[6+k] }, E[3] = { 0, 0, 0 }, Ax[3]; E[k] = 1;
	if( Col[k] < -0.99 ) { appMemcpy( Out, Rel, sizeof(DOUBLE)*9 ); return; }
	C3DCross( Col, E, Ax ); DOUBLE sl = C3DLen( Ax ); DOUBLE Q[9], T[9];
	if( sl<1e-12 ) { FC3DM I = C3DIdent(); appMemcpy( Q, I.R, sizeof Q ); }
	else { for( INT i=0; i<3; i++ ) Ax[i] /= sl; C3DAxisAngle( Ax, asin( sl<1.0 ? sl : 1.0 ), Q ); }
	C3DMul3( Q, Rel, T );
	if( n==2 ) { appMemcpy( Out, T, sizeof T ); return; }
	DOUBLE Tt[9]; C3DTr3( T, Tt ); C3DMul3( Tt, Rel, Out );
}

/*-----------------------------------------------------------------------------
	Unreal rotators and the actor's frame.
-----------------------------------------------------------------------------*/

// C3D axes -> Unreal axes: (x, y, z) -> (-z, -x, y).
static const DOUBLE GC3DToUnreal[9] = { 0, 0, -1,  -1, 0, 0,  0, 1, 0 };
static const DOUBLE GUnrealToC3D[9] = { 0, -1, 0,  0, 0, 1,  -1, 0, 0 };

// Rotator -> rotation whose columns are the X, Y, Z axes. Table: angles in multiples of 4 units, as GMath's sine table gives them
// (mesh drawing and GMath.UnitCoords / Rotation); otherwise exact (C3DGetWldToC3DTM).
static void C3DRotatorMatrix( INT Pitch, INT Yaw, INT Roll, UBOOL Table, DOUBLE* M )
{
	if( Table ) { Pitch = (Pitch >> 2) << 2; Yaw = (Yaw >> 2) << 2; Roll = (Roll >> 2) << 2; }
	DOUBLE k = M_PI / 32768, SP = sin( Pitch*k ), CP = cos( Pitch*k ), SY = sin( Yaw*k ), CY = cos( Yaw*k ), SR = sin( Roll*k ), CR = cos( Roll*k );
	DOUBLE R[9] = { CP*CY, SR*SP*CY - CR*SY, -(CR*SP*CY + SR*SY),   CP*SY, SR*SP*SY + CR*CY, CY*SR - CR*SP*SY,   SP, -SR*CP, CR*CP };
	appMemcpy( M, R, sizeof R );
}
// FCoords::OrthoRotation of the axes in R's columns (pitch and yaw from X; roll against the Y axis of the table rotation).
static void C3DOrthoRotation( const DOUBLE* R, INT* Rot )
{
	DOUBLE k = 32768 / M_PI;
	Rot[0] = (INT)rint( atan2( R[6], sqrt( R[0]*R[0] + R[3]*R[3] ) ) * k ); Rot[1] = (INT)rint( atan2( R[3], R[0] ) * k );
	INT i = (Rot[1] >> 2) & 16383; DOUBLE s = sin( i * 2 * M_PI / 16384 ), c = sin( ((i + 4096) & 16383) * 2 * M_PI / 16384 );
	DOUBLE SY[3] = { -s, c, 0 };
	Rot[2] = (INT)rint( atan2( R[2]*SY[0] + R[5]*SY[1] + R[8]*SY[2], R[1]*SY[0] + R[4]*SY[1] + R[7]*SY[2] ) * k );
}
// Where an actor puts its mesh. Rotation in Unreal units; everything else in Unreal units and axes.
struct FC3DActor
{
	DOUBLE Location[3], PrePivot[3], DrawScale; INT Rotation[3];
	FC3DActor() { for( INT i=0; i<3; i++ ) { Location[i] = PrePivot[i] = 0; Rotation[i] = 0; } DrawScale = 1; }
};
// A character-space frame -> Unreal position and rotation in the actor's world (actor_frame: exact sines).
static void C3DActorFrame( const FC3DM& M, const FC3DActor& Ac, DOUBLE* Pos, DOUBLE* Rot )
{
	DOUBLE Ra[9], Pt[3], V[3], T[9], U[9], Pinv[9];
	C3DRotatorMatrix( Ac.Rotation[0], Ac.Rotation[1], Ac.Rotation[2], 0, Ra );
	C3DVec3( GC3DToUnreal, M.T, Pt ); for( INT i=0; i<3; i++ ) Pt[i] *= Ac.DrawScale;
	C3DVec3( Ra, Pt, V ); for( INT i=0; i<3; i++ ) Pos[i] = Ac.Location[i] + Ac.PrePivot[i] + V[i];
	C3DMul3( Ra, GC3DToUnreal, T ); C3DMul3( T, M.R, U ); C3DTr3( GC3DToUnreal, Pinv ); C3DMul3( U, Pinv, Rot );
}
// C3DGetWldToC3DTM applied to a world position (world_to_c3d): how an IK position target reaches the solver.
static void C3DWorldToC3D( const DOUBLE* Point, const FC3DActor& Ac, DOUBLE* Out )
{
	DOUBLE Ra[9], Rat[9], D[3], V[3];
	C3DRotatorMatrix( Ac.Rotation[0], Ac.Rotation[1], Ac.Rotation[2], 0, Ra ); C3DTr3( Ra, Rat );
	for( INT i=0; i<3; i++ ) D[i] = Point[i] - Ac.Location[i] - Ac.PrePivot[i];
	C3DVec3( Rat, D, V ); C3DVec3( GUnrealToC3D, V, Out ); for( INT i=0; i<3; i++ ) Out[i] /= Ac.DrawScale;
}
// Posed vertices (C3D axes, 3 doubles each) as GetFrame returns them for an actor (mesh_to_world: the sine table).
static void C3DMeshToWorld( const DOUBLE* V, INT Num, const FC3DActor& Ac, DOUBLE* Out )
{
	DOUBLE Ra[9]; C3DRotatorMatrix( Ac.Rotation[0], Ac.Rotation[1], Ac.Rotation[2], 1, Ra );
	for( INT i=0; i<Num; i++ )
	{
		DOUBLE U[3] = { -V[3*i+2]*Ac.DrawScale, -V[3*i+0]*Ac.DrawScale, V[3*i+1]*Ac.DrawScale }, W[3]; C3DVec3( Ra, U, W );
		for( INT k=0; k<3; k++ ) Out[3*i+k] = W[k] + Ac.Location[k] + Ac.PrePivot[k];
	}
}

/*-----------------------------------------------------------------------------
	The pose of a mesh: one animation transform A per bone (local = matrix2 . A).
-----------------------------------------------------------------------------*/

// What an animation group contributes to an update (posed_groups of c3d_skin.py).
struct FC3DGroupPose
{
	UBOOL Set; UC3DData* Source; INT Anim; DOUBLE Time;
	UBOOL Tween; DOUBLE Weight; const DOUBLE* FromQ; const DOUBLE* FromP;       // a tween in progress: the keys it started from, per bone (4 and 3 values)
};

struct FC3DPoseState
{
	UC3DData* Mesh; INT NB;
	TArray<FC3DM> A, W;
	TArray<DOUBLE> Q, P;      // per bone, 4 and 3 values: the key values A was last built from (what a tween starts from)
	FC3DPoseState() : Mesh(NULL), NB(0) {}
	void Init( UC3DData* InMesh )
	{
		Mesh = InMesh; NB = Mesh->Bones.Num(); A.Empty(); W.Empty(); Q.Empty(); P.Empty(); A.Add( NB ); W.Add( NB ); Q.Add( 4*NB ); P.Add( 3*NB );
		for( INT b=0; b<NB; b++ ) SetKeys( b, NULL, NULL );
		Worlds();
	}
	// The keys of one bone for an animation of Source at a time (_local_parts): identity where the animation has no keys.
	// Position keys of another mesh's animation are scaled by this character's scale over the source's.
	void Keys( INT b, UC3DData* Source, INT Anim, DOUBLE Time, DOUBLE* OutQ, DOUBLE* OutP ) const
	{
		OutQ[0] = OutQ[1] = OutQ[2] = 0; OutQ[3] = 1; OutP[0] = OutP[1] = OutP[2] = 0;
		if( Anim<0 || !Source ) return;
		const FC3DBone& Bone = Mesh->Bones(b); const FC3DBone* S = Source==Mesh ? &Bone : Source->FindBone( Bone.Rec->F[C3DB_Name] );
		if( !S || Anim>=S->Rec->F[C3DB_Anims].N ) return;
		const FC3DRec& An = S->Rec->F[C3DB_Anims].Recs[Anim]; const FC3DVal& Rot = An.F[C3DK_RotKeys]; const FC3DVal& Pos = An.F[C3DK_PosKeys];
		if( Rot.N )
		{
			INT Ka, Kb; DOUBLE F, Qa[4], Qb[4]; C3DSample( Rot, Time, Ka, Kb, F );
			C3DRotKey( Rot.P + Ka*Rot.Stride, Qa ); C3DRotKey( Rot.P + Kb*Rot.Stride, Qb ); C3DSlerp( Qa, Qb, F, OutQ );
		}
		if( Pos.N )
		{
			INT Ka, Kb; DOUBLE F; C3DSample( Pos, Time, Ka, Kb, F ); DOUBLE Scale = Source==Mesh ? 1.0 : (DOUBLE)Mesh->CharScale() / (DOUBLE)Source->CharScale();
			const FLOAT* Pa = (const FLOAT*)(Pos.P + Ka*Pos.Stride + 4); const FLOAT* Pb = (const FLOAT*)(Pos.P + Kb*Pos.Stride + 4);
			for( INT i=0; i<3; i++ ) OutP[i] = ((DOUBLE)Pa[i] + F*((DOUBLE)Pb[i] - (DOUBLE)Pa[i])) * Scale;
		}
	}
	// A = [ R(q)^T | p ]: the position key is in the bone's own (matrix2) frame.
	void SetKeys( INT b, const DOUBLE* InQ, const DOUBLE* InP )
	{
		static const DOUBLE NoQ[4] = { 0, 0, 0, 1 }, NoP[3] = { 0, 0, 0 }; if( !InQ ) InQ = NoQ; if( !InP ) InP = NoP;
		for( INT i=0; i<4; i++ ) Q(4*b+i) = InQ[i]; for( INT i=0; i<3; i++ ) P(3*b+i) = A(b).T[i] = InP[i];
		DOUBLE R[9]; C3DQuatMatrix( InQ, R ); C3DTr3( R, A(b).R );
	}
	void Worlds( INT From=0 ) { for( INT b=From; b<NB; b++ ) { const FC3DBone& Bone = Mesh->Bones(b); FC3DM L = Bone.M2 * A(b); W(b) = Bone.Parent<0 ? L : W(Bone.Parent) * L; } }
	// One animation on every bone (bone_worlds): Anim<0 gives matrix2 alone.
	void BuildAnim( UC3DData* Source, INT Anim, DOUBLE Time )
	{
		for( INT b=0; b<NB; b++ ) { DOUBLE Kq[4], Kp[3]; Keys( b, Source, Anim, Time, Kq, Kp ); SetKeys( b, Kq, Kp ); }
		Worlds();
	}
	// Animation groups (posed_groups): a bone follows its group, or group 0 where that one plays nothing.
	void BuildGroups( const FC3DGroupPose* G, INT NG )
	{
		for( INT b=0; b<NB; b++ )
		{
			INT g = Mesh->Bones(b).Group; if( g>=NG || !G[g].Set ) g = 0;
			DOUBLE Kq[4], Kp[3]; Keys( b, G[g].Source, G[g].Anim, G[g].Time, Kq, Kp );
			if( G[g].Tween )
			{
				const DOUBLE* Fq = G[g].FromQ + 4*b; const DOUBLE* Fp = G[g].FromP + 3*b; DOUBLE Tq[4];
				C3DSlerp( Fq, Kq, G[g].Weight, Tq ); for( INT i=0; i<4; i++ ) Kq[i] = Tq[i];
				for( INT i=0; i<3; i++ ) Kp[i] = Fp[i] + G[g].Weight*(Kp[i] - Fp[i]);
			}
			SetKeys( b, Kq, Kp );
		}
		Worlds();
	}
	// vertex = sum over its bones of weight . world( offset ). Out: 3 doubles per vertex of the mesh.
	void Skin( DOUBLE* Out ) const
	{
		appMemzero( Out, sizeof(DOUBLE)*3*Mesh->NumVerts );
		for( INT b=0; b<NB; b++ )
		{
			const FC3DBone& Bone = Mesh->Bones(b); const FC3DM& M = W(b);
			const FC3DVal& Off = Bone.Rec->F[C3DB_Offsets]; const FC3DVal& Wt = Bone.Rec->F[C3DB_Weights]; const FC3DVal& Vt = Bone.Rec->F[C3DB_Verts];
			for( INT i=0; i<Vt.N; i++ )
			{
				const FLOAT* O = (const FLOAT*)(Off.P + i*Off.Stride); DOUBLE Weight = ((const FLOAT*)Wt.P)[i]; DOUBLE* V = Out + 3*((const INT*)Vt.P)[i];
				for( INT r=0; r<3; r++ ) V[r] += Weight * (M.R[r*3+0]*O[0] + M.R[r*3+1]*O[1] + M.R[r*3+2]*O[2] + M.T[r]);
			}
		}
	}

	/*--- bone overrides: each changes one bone's A; the bones below follow ---*/

	// C3DApplyRotation: the local transform is post-multiplied by a rotation about the bone's own axis (0 pitch x, 1 yaw y, 2 roll z), degrees.
	void ApplyRotation( INT b, INT Axis, DOUBLE Degrees )
	{
		DOUBLE R[9], O[9], t = Degrees * M_PI / 180;
		if( Axis==0 ) C3DRx( t, R ); else if( Axis==1 ) C3DRy( t, R ); else C3DRz( t, R );
		C3DMul3( A(b).R, R, O ); appMemcpy( A(b).R, O, sizeof O ); Worlds( b );
	}
	// The bone's world rotation becomes NewR (C3D axes, character space); its place stays. Weight<1: A's rotation goes part of the way.
	void SetWorldRotation( INT b, const DOUBLE* NewR, DOUBLE Weight=1.0 )
	{
		const FC3DBone& Bone = Mesh->Bones(b); FC3DM Pw = Bone.Parent<0 ? C3DIdent() : W(Bone.Parent);
		FC3DM Wn = W(b); appMemcpy( Wn.R, NewR, sizeof Wn.R );
		FC3DM A1 = C3DInv( Bone.M2 ) * (C3DInv( Pw ) * Wn);
		if( Weight>=1.0 ) A(b) = A1;
		else { DOUBLE R[9]; C3DBlendRotation( A(b).R, A1.R, Weight, R ); appMemcpy( A(b).R, R, sizeof R ); }
		Worlds( b );
	}
	// C3DApplyWorldRotation: the world rotation is pre-multiplied by the rotator taken into C3D axes (the sine table).
	void ApplyWorldRotation( INT b, INT Pitch, INT Yaw, INT Roll )
	{
		DOUBLE R[9], T[9], Rc[9], N[9]; C3DRotatorMatrix( Pitch, Yaw, Roll, 1, R );
		C3DMul3( GUnrealToC3D, R, T ); C3DMul3( T, GC3DToUnreal, Rc ); C3DMul3( Rc, W(b).R, N ); SetWorldRotation( b, N );
	}
	// The bone's rotation relative to its bind pose (W . B^-1), for the two functions below.
	void RelativeToBind( INT b, DOUBLE* Rel ) const { DOUBLE Bt[9]; C3DTr3( Mesh->Bones(b).Bind.R, Bt ); C3DMul3( W(b).R, Bt, Rel ); }
	// C3DRemoveRotation (FUN_10497260): that rotation as Euler angles Ry(a) Rx(b) Rz(c); yaw zeroes a, pitch b, roll c.
	void RemoveRotation( INT b, UBOOL Yaw, UBOOL Pitch, UBOOL Roll )
	{
		DOUBLE Rel[9], a, e, c, N[9], O[9]; RelativeToBind( b, Rel ); C3DEulerDecompose( Rel, a, e, c );
		C3DEulerCompose( Yaw ? 0 : a, Pitch ? 0 : e, Roll ? 0 : c, N ); C3DMul3( N, Mesh->Bones(b).Bind.R, O ); SetWorldRotation( b, O );
	}
	// InheritBone with ClearYaw/ClearPitch/ClearRoll (FUN_104974b0): the swing-twist split, blended in by the group's weight.
	void InheritBone( INT b, UBOOL Yaw, UBOOL Pitch, UBOOL Roll, DOUBLE Weight )
	{
		DOUBLE Rel[9], N[9], O[9]; RelativeToBind( b, Rel ); C3DClearRotation( Rel, Yaw, Pitch, Roll, N );
		C3DMul3( N, Mesh->Bones(b).Bind.R, O ); SetWorldRotation( b, O, Weight );
	}

	/*--- IK (C3DApplyIK, FUN_1048d930) ---*/

	FC3DM WorldOf( INT i ) const { FC3DM M = Mesh->Bones(i).M2 * A(i); for( INT p=Mesh->Bones(i).Parent; p>=0; p=Mesh->Bones(p).Parent ) M = Mesh->Bones(p).M2 * A(p) * M; return M; }
	// A position chain: cyclic coordinate descent towards Target (character space). Chain is a C3DIKCHAIN of Owner, whose
	// bones carry the joint limits.
	void IkPosition( UC3DData* Owner, const FC3DRec& Chain, const DOUBLE* Target, DOUBLE Blend, UBOOL FromBasePose )
	{
		INT Root = Mesh->BoneIndex( Chain.F[C3DI_Root] ), End = Mesh->BoneIndex( Chain.F[C3DI_End] ); if( Root<0 || End<0 ) return;
		INT Path[64], NP = 0; for( INT i=End; i>=0 && NP<64; i=Mesh->Bones(i).Parent ) { Path[NP++] = i; if( i==Root ) break; }
		if( !NP || Path[NP-1]!=Root ) return;
		FC3DM Saved[64]; for( INT i=0; i<NP; i++ ) { Saved[i] = A(Path[i]); if( FromBasePose ) A(Path[i]) = C3DIdent(); }
		FC3DM F3 = C3DFileMatrix( Chain.F[C3DI_Matrix].P ); const DOUBLE* Eff = F3.T;
		INT Passes = *(const INT*)Chain.F[C3DI_Passes].P; DOUBLE Thresh = *(const FLOAT*)Chain.F[C3DI_Threshold].P;
		const FC3DVal& Steps = Chain.F[C3DI_Steps]; UBOOL Done = 0;
		for( INT Pass=0; Pass<Passes && !Done; Pass++ )
			for( INT s=0; s<Steps.N && !Done; s++ )
			{
				INT k = Mesh->BoneIndex( Steps.Recs[s].F[0] ); if( k<0 ) continue;
				INT Axis = *(const INT*)Steps.Recs[s].F[1].P;
				FC3DM T = C3DIdent(); for( INT j=End; j!=k && j>=0; j=Mesh->Bones(j).Parent ) T = Mesh->Bones(j).M2 * A(j) * T;
				DOUBLE E[3]; C3DPoint( T, Eff, E );
				DOUBLE a, b, c; C3DEulerDecompose( A(k).R, a, b, c );
				if( Axis==0 ) a = 0; else if( Axis==1 ) b = 0; else c = 0;
				A(k) = C3DIdent(); C3DEulerCompose( a, b, c, A(k).R );
				DOUBLE Tt[3]; C3DPoint( C3DInv( WorldOf( k ) ), Target, Tt );
				DOUBLE Pre[9], X[9], Z[9];
				if( Axis==0 ) { C3DRx( b, X ); C3DRz( c, Z ); C3DMul3( X, Z, Pre ); } else if( Axis==1 ) C3DRz( c, Pre ); else { FC3DM I = C3DIdent(); appMemcpy( Pre, I.R, sizeof Pre ); }
				DOUBLE Ep[3], Tp[3]; C3DVec3( Pre, E, Ep ); C3DVec3( Pre, Tt, Tp );
				static const INT Plane[3][2] = { { 2, 0 }, { 1, 2 }, { 0, 1 } };
				// FUN_104b8b80: the angle that turns one 2D direction onto the other
				DOUBLE e0 = Ep[Plane[Axis][0]], e1 = Ep[Plane[Axis][1]], t0 = Tp[Plane[Axis][0]], t1 = Tp[Plane[Axis][1]];
				DOUBLE el = sqrt( e0*e0 + e1*e1 ), tl = sqrt( t0*t0 + t1*t1 ); e0 /= el; e1 /= el; t0 /= tl; t1 /= tl;
				DOUBLE Ang = acos( C3DClamp( e0*t0 + e1*t1, -1, 1 ) ); if( e0*t1 - e1*t0 < 0 ) Ang = -Ang;
				DOUBLE Lo = -M_PI, Hi = M_PI; INT Lb = Owner ? Owner->BoneIndex( Mesh->Bones(k).Rec->F[C3DB_Name] ) : -1;
				if( Lb>=0 ) { Lo = *(const FLOAT*)Owner->Bones(Lb).Rec->F[C3DB_Limits + 2*Axis].P; Hi = *(const FLOAT*)Owner->Bones(Lb).Rec->F[C3DB_Limits + 2*Axis + 1].P; }
				Ang = Min( Max( Ang, Lo ), Hi ); if( Axis==1 ) Ang = Min( Max( Ang, -M_PI/2 ), M_PI/2 );
				if( Axis==0 ) a = Ang; else if( Axis==1 ) b = Ang; else c = Ang;
				C3DEulerCompose( a, b, c, A(k).R );
				DOUBLE Now[3]; C3DPoint( WorldOf( End ), Eff, Now ); DOUBLE D[3] = { Now[0]-Target[0], Now[1]-Target[1], Now[2]-Target[2] };
				if( C3DLen( D ) < Thresh ) Done = 1;
			}
		for( INT i=0; i<NP; i++ )      // blend with the rotation before the IK; the translation before the IK comes back
		{
			DOUBLE R[9]; C3DBlendRotation( Saved[i].R, A(Path[i]).R, Blend, R ); A(Path[i]) = Saved[i]; appMemcpy( A(Path[i]).R, R, sizeof R );
		}
		Worlds( Root );
	}
	// An orientation chain: the end bone's world rotation becomes
	//   Pt . Rat . R(Rotation) . P . F3t                       (Rotation given in the world; HaveTarget false)
	//   Pt . Rat . R(TargetRotation) . P . R(Rotation) . F3t   (Rotation relative to a target actor; applied raw, in C3D axes)
	// with Ra the actor's own rotation (exact sines) and the rotators from the sine table; then blended in.
	void IkOrientation( const FC3DRec& Chain, const INT* Rotation, DOUBLE Blend, const INT* ActorRotation, const INT* TargetRotation )
	{
		INT b = Mesh->BoneIndex( Chain.F[C3DI_End] ); if( b<0 ) return;
		FC3DM F3 = C3DFileMatrix( Chain.F[C3DI_Matrix].P ); DOUBLE F3t[9], Ra[9], Rat[9], Rac[9], R[9], T1[9], T2[9], Rn[9];
		C3DTr3( F3.R, F3t ); C3DRotatorMatrix( ActorRotation[0], ActorRotation[1], ActorRotation[2], 0, Ra ); C3DTr3( Ra, Rat ); C3DMul3( GUnrealToC3D, Rat, Rac );
		if( !TargetRotation ) { C3DRotatorMatrix( Rotation[0], Rotation[1], Rotation[2], 1, R ); C3DMul3( Rac, R, T1 ); C3DMul3( T1, GC3DToUnreal, T2 ); C3DMul3( T2, F3t, Rn ); }
		else
		{
			DOUBLE Rt[9], T3[9]; C3DRotatorMatrix( TargetRotation[0], TargetRotation[1], TargetRotation[2], 1, Rt ); C3DRotatorMatrix( Rotation[0], Rotation[1], Rotation[2], 1, R );
			C3DMul3( Rac, Rt, T1 ); C3DMul3( T1, GC3DToUnreal, T2 ); C3DMul3( T2, R, T3 ); C3DMul3( T3, F3t, Rn );
		}
		// (as the reference: the new A keeps the old translation, also at full blend)
		const FC3DBone& Bone = Mesh->Bones(b); FC3DM Pw = Bone.Parent<0 ? C3DIdent() : W(Bone.Parent); FC3DM Wn = W(b); appMemcpy( Wn.R, Rn, sizeof Rn );
		FC3DM A1 = C3DInv( Bone.M2 ) * (C3DInv( Pw ) * Wn); DOUBLE O[9]; C3DBlendRotation( A(b).R, A1.R, Blend, O ); appMemcpy( A(b).R, O, sizeof O );
		Worlds( b );
	}

	/*--- attachment points, facial animation, queries ---*/

	// The frame of attachment point k of the posed mesh (Verts: posed vertices). Kind 2: the stored matrix. Kind 1: the point
	// sits on a triangle: origin at corner 0, x towards corner 2, n = (c2 - c0) x (c1 - c0); columns x, -n, n x x; then the matrix.
	FC3DM AttachFrame( const DOUBLE* Verts, INT k ) const
	{
		const FC3DRec& Ap = Mesh->Root.F[C3DM_AttachPts].Recs[k]; FC3DM Local = C3DFileMatrix( Ap.F[C3DP_Matrix].P );
		if( *(const INT*)Ap.F[C3DP_Kind].P==2 || !Verts ) return Local;
		const FC3DVal& Tris = Mesh->Root.F[C3DM_Tris]; const FC3DVal& Tv = Mesh->Root.F[C3DM_TriVerts];
		const INT* Tri = (const INT*)(Tris.P + *(const INT*)Ap.F[C3DP_Tri].P * Tris.Stride); const DOUBLE* Pt[3];
		for( INT i=0; i<3; i++ ) Pt[i] = Verts + 3 * *(const INT*)(Tv.P + Tri[i]*Tv.Stride);
		DOUBLE X[3], E1[3], N[3], Z[3];
		for( INT i=0; i<3; i++ ) { X[i] = Pt[2][i] - Pt[0][i]; E1[i] = Pt[1][i] - Pt[0][i]; }
		C3DCross( X, E1, N ); DOUBLE xl = C3DLen( X ), nl = C3DLen( N ); for( INT i=0; i<3; i++ ) { X[i] /= xl; N[i] /= nl; }
		C3DCross( N, X, Z ); FC3DM F;
		for( INT i=0; i<3; i++ ) { F.R[i*3+0] = X[i]; F.R[i*3+1] = -N[i]; F.R[i*3+2] = Z[i]; F.T[i] = Pt[0][i]; }
		return F * Local;
	}
	// Facial (skin) animation on posed vertices (FUN_1048ffb0): the vertices the animation lists move towards its keys, which
	// are positions in an attachment point's frame, by Weight. Time in seconds, clamped to the keys.
	void SkinAnim( DOUBLE* Verts, INT Anim, DOUBLE Time, DOUBLE Weight ) const
	{
		const FC3DVal& SA = Mesh->Root.F[C3DM_SkinAnims]; if( Anim<0 || Anim>=SA.N ) return;
		const FC3DRec& S = SA.Recs[Anim]; const FC3DVal& Idx = S.F[1]; const FC3DVal& Keys = S.F[2]; if( !Idx.N || !Keys.N ) return;
		#define KT(i) ((DOUBLE)*(const FLOAT*)Keys.Recs[i].F[0].P)
		INT Ka = Keys.N-1, Kb = Keys.N-1; DOUBLE F = 0;
		if( Time<=KT(0) ) Ka = Kb = 0;
		else for( INT i=0; i+1<Keys.N; i++ ) if( Time<KT(i+1) ) { Ka = i; Kb = i+1; F = (Time-KT(i)) / (KT(i+1)-KT(i)); break; }
		#undef KT
		FC3DM Frame = AttachFrame( Verts, *(const INT*)S.F[0].P );
		const FC3DVal& Va = Keys.Recs[Ka].F[1]; const FC3DVal& Vb = Keys.Recs[Kb].F[1];
		for( INT i=0; i<Idx.N && i<Va.N && i<Vb.N; i++ )
		{
			const FLOAT* Pa = (const FLOAT*)(Va.P + i*Va.Stride); const FLOAT* Pb = (const FLOAT*)(Vb.P + i*Vb.Stride);
			DOUBLE K[3], T[3]; for( INT c=0; c<3; c++ ) K[c] = (DOUBLE)Pa[c] + F*((DOUBLE)Pb[c] - (DOUBLE)Pa[c]);
			C3DPoint( Frame, K, T ); DOUBLE* V = Verts + 3*((const INT*)Idx.P)[i];
			for( INT c=0; c<3; c++ ) V[c] += Weight*(T[c] - V[c]);
		}
	}
};

// Vertex (mesh) animation at a time in seconds (FUN_104ae360): packed keys (x bits 0..10, y 11..21, z 22..31, signed) times
// the mesh scale / 8, / 8, / 4; linear between the keys around the time, clamped at both ends.
static void C3DVertexAnim( UC3DData* Mesh, INT Anim, DOUBLE Time, DOUBLE* Out )
{
	const FC3DVal& Keys = Mesh->Root.F[C3DM_MeshAnims].Recs[Anim].F[0]; DOUBLE S = *(const FLOAT*)Mesh->Root.F[C3DM_Scale].P;
	#define KT(i) ((DOUBLE)*(const FLOAT*)Keys.Recs[i].F[0].P)
	INT Ka = Keys.N-1, Kb = Keys.N-1; DOUBLE F = 0;
	if( Time<=KT(0) ) Ka = Kb = 0;
	else for( INT i=0; i+1<Keys.N; i++ ) if( Time<KT(i+1) ) { Ka = i; Kb = i+1; F = (Time-KT(i)) / (KT(i+1)-KT(i)); break; }
	#undef KT
	const FC3DVal& Va = Keys.Recs[Ka].F[1]; const FC3DVal& Vb = Keys.Recs[Kb].F[1];
	for( INT i=0; i<Mesh->NumVerts; i++ )
	{
		DOUBLE P[2][3];
		for( INT k=0; k<2; k++ )
		{
			const FC3DVal& V = k ? Vb : Va; DWORD v = i<V.N ? ((const DWORD*)V.P)[i] : 0;
			INT x = v & 0x7FF, y = (v >> 11) & 0x7FF, z = (v >> 22) & 0x3FF; if( x & 0x400 ) x -= 0x800; if( y & 0x400 ) y -= 0x800; if( z & 0x200 ) z -= 0x400;
			P[k][0] = x*S/8; P[k][1] = y*S/8; P[k][2] = z*S/4;
		}
		for( INT c=0; c<3; c++ ) Out[3*i+c] = P[0][c] + F*(P[1][c] - P[0][c]);
	}
}

// What a C3D query native returns for a posed actor (query of c3d_skin.py; FUN_1032d3d0). Frame: a bone's world matrix or an
// attachment point's frame. World: through the actor (exact sines); otherwise the actor at the origin, unrotated, unscaled.
// RelBind: the rotation is taken relative to this bind rotation (the Rel natives). RawRotation: C3DGetAttachPtOffset, whose
// rotator is OrthoRotation of the C3D-axis matrix as it is.
static void C3DQuery( const FC3DM& Frame, const FC3DActor& Actor, UBOOL World, const DOUBLE* RelBind, UBOOL RawRotation, DOUBLE* Pos, INT* Rot )
{
	static const FC3DActor Origin; DOUBLE R[9];
	C3DActorFrame( Frame, World ? Actor : Origin, Pos, R );
	if( RelBind )
	{
		FC3DM B = C3DIdent(); appMemcpy( B.R, RelBind, sizeof B.R ); DOUBLE Bp[3], Br[9], Brt[9], O[9];
		C3DActorFrame( B, Origin, Bp, Br ); C3DTr3( Br, Brt ); C3DMul3( R, Brt, O ); appMemcpy( R, O, sizeof O );
	}
	C3DOrthoRotation( RawRotation ? Frame.R : R, Rot );
}
// Where C3DGetAttachmentsState puts an actor attached with Attached.C3DAttach(Holder, ObjPt, ThisPt): its ThisPt frame
// coincides with the holder's ObjPt frame. HolderFrame, ThisFrame: the two attachment frames, each in its own character space.
static void C3DAttachPlacement( const FC3DM& HolderFrame, const FC3DActor& Holder, const FC3DM& ThisFrame, DOUBLE* Location, INT* Rotation )
{
	static const FC3DActor Origin; DOUBLE Hp[3], Rh[9], Tp[3], Rt[9], Rtt[9], R2[9], V[3];
	C3DActorFrame( HolderFrame, Holder, Hp, Rh ); C3DActorFrame( ThisFrame, Origin, Tp, Rt );
	C3DTr3( Rt, Rtt ); C3DMul3( Rh, Rtt, R2 ); C3DVec3( R2, Tp, V );
	for( INT i=0; i<3; i++ ) Location[i] = Hp[i] - Holder.DrawScale*V[i];      // the point's offset is scaled by the HOLDER's DrawScale
	C3DOrthoRotation( R2, Rotation );
}
