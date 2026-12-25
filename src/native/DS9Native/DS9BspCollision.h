/*=============================================================================
	DS9BspCollision.h: box (extent) line checks against BSP models, as the game's engine does them.

	469e's UModel::LineCheck with an extent (its FBoxCheckInfo, rewritten for SIMD) hits phantom
	surfaces in the game's maps: a (5,5,1) box traced down stops 20.5 units above the floor a line
	finds (every spline node of Title, M01_KiraL1A, M03_KiraL2), sideways a (1,1,1) box stops
	hundreds of units short of the wall. The model data read the same in both engines (hull lists
	at LeafHulls(iCollisionBound): node indices, 0x40000000 = flipped, -1, then the hull's box as
	six floats; node flags; NumVertices), so the difference is in 469e's code, not in the data.
	Here the original's box line check is used instead, for every box check against a model:
	  UModel::LineCheck, box path      Engine.dll 0x10461740 (thunk 0x10303cd8)
	  setup                            0x1045f1f0
	  recursive check                  0x10461ea0 (thunk 0x10302374)
	  clip to a plane                  0x104638d0
	  push-out                         0x10464300 (|N.X E.X| + |N.Y E.Y| + |N.Z E.Z|)
	  plane intersection (bevels)      0x10464370
	  node is CSG                      0x10464620 (NumVertices != 0, NodeFlags & 0x21 clear)
	The descent uses the extent x 1.1; at a leaf reached from inside solid, the node's hull planes,
	its box (six axis planes, 0.1 inside/outside as the original sets them; only for the level, not
	for movers) and the edge bevels between hull planes clip the swept box; the earliest entry wins.
	The result's time is pulled back by 0.1 / trace length (0x10461740).
	The box point check (UModel::PointCheck 0x1045ee50, thunk 0x10301b45; the same descent 0x1045f2c0, one plane test
	0x10460a70) is the original's too: the box is inside a leaf's hull unless one of its planes, the box's faces or the bevels has
	it wholly outside. Its bevels share the line check's gap: none along an edge where one plane is level, so a thin wedge (a slab
	with a slanted top) blocks a box far out past its sharp edge. FindSpot (DS9Walk.h) depends on it: in CM01a_SW the raised
	floor behind O'Brien's chair on the Defiant's bridge (node 1219's hull, a plate 2 units thick) reaches over the floor in front
	of the chair, where the original finds no room for him; 469e's check, without the gap, let him move there.
	Line and point checks without an extent stay 469e's. DS9_BOX_469E=1 uses 469e's box checks (for comparison).
=============================================================================*/

struct FDS9BoxCheck
{
	FCheckResult* Hit; UModel* Model; AActor* Owner; FCoords Coords; FVector Extent;
	INT NumHulls; FVector BestNormal; FLOAT Box[6]; FLOAT T0, T1; FPlane Hulls[64]; DWORD HullFlags[64]; INT* HullList;
	FVector End, Start; INT BestItem; UBOOL Found;

	static FLOAT PushOut( const FVector& N, const FVector& E ) { return Abs( N.X*E.X ) + Abs( N.Y*E.Y ) + Abs( N.Z*E.Z ); }
	FPlane NodePlane( INT i ) const { const FPlane& P = Model->Nodes(i).Plane; return Owner ? P.TransformPlaneByOrtho( Coords ) : P; }
	static UBOOL IsCsg( const FBspNode& N ) { return N.NumVertices!=0 && !(N.NodeFlags & 0x21); }

	// 0x104638d0: clip the sweep to one plane; 0 when the box cannot be inside it along the sweep.
	UBOOL ClipTo( const FPlane& P, INT Item )
	{
		FLOAT Push = PushOut( P, Extent );
		FLOAT Ds = P.PlaneDot( Start ), De = P.PlaneDot( End );
		FLOAT Num = Ds - Push;
		if( De<Ds && -Push<=Num && Num<0.f ) Num = 0.f;
		FLOAT Den = Ds - De, T = Num / Den;
		if( Den>=-1e-5f )
		{
			if( Den<=1e-5f ) { if( Push<Ds && Push<De ) return 0; }
			else if( T0<T ) { T0 = T; BestNormal = P; if( Item!=INDEX_NONE ) BestItem = Item; }
		}
		else if( T<T1 ) T1 = T;
		return T0<T1;
	}
	// an edge bevel between two hull planes along an axis (0x10461ea0, the bevel loops; 0x10464370 the intersection)
	UBOOL Bevel( const FPlane& PA, const FPlane& PB, const FVector& Axis )
	{
		FVector A( PA.X, PA.Y, PA.Z ), B( PB.X, PB.Y, PB.Z );
		if( ((Axis ^ A) | (Axis ^ B)) <= 0.001f ) return 1;
		FVector Dir = A ^ B; FLOAT D2 = Dir.SizeSquared(); FVector Point( 0, 0, 0 );
		if( D2>=1e-6f )
		{
			Point = ( (B ^ Dir) * PA.W + (Dir ^ A) * PB.W ) * (1.f / D2);
			Dir.Normalize();
		}
		else Dir = FVector( 0, 0, 0 );
		FVector N = (Axis ^ Dir).UnsafeNormal();
		if( (A | N) < 0.f ) N *= -1.f;
		return ClipTo( FPlane( Point, N ), INDEX_NONE );
	}
	void Leaf( INT iNode )
	{
		const FBspNode& Node = Model->Nodes(iNode);
		if( Node.iCollisionBound==INDEX_NONE ) return;
		HullList = &Model->LeafHulls( Node.iCollisionBound ); NumHulls = 0;
		while( HullList[NumHulls]!=INDEX_NONE && NumHulls<64 )
		{
			FPlane P = NodePlane( HullList[NumHulls] & ~0x40000000 );
			if( HullList[NumHulls] & 0x40000000 ) P = P.Flip();
			Hulls[NumHulls] = P;
			HullFlags[NumHulls] = (P.X<0.f ? 1 : 2) | (P.Y<0.f ? 4 : 8) | (P.Z<0.f ? 0x10 : P.Z>0.f ? 0x20 : 0);
			NumHulls++;
		}
		const FLOAT* B = (const FLOAT*)&HullList[NumHulls + 1];
		for( INT i=0; i<6; i++ ) Box[i] = B[i];
		T0 = -1.f; T1 = Hit->Time; BestNormal = FVector( 0, 0, 0 ); BestItem = INDEX_NONE;
		for( INT i=0; i<NumHulls; i++ ) if( !ClipTo( Hulls[i], HullList[i] & ~0x40000000 ) ) return;
		if( !Owner )
		{
			if( !ClipTo( FPlane( FVector( 0, 0,-1 ), 0.1f - Box[2] ), INDEX_NONE ) ) return;
			if( !ClipTo( FPlane( FVector( 0, 0, 1 ), Box[5] + 0.1f ), INDEX_NONE ) ) return;
			if( !ClipTo( FPlane( FVector(-1, 0, 0 ), 0.1f - Box[0] ), INDEX_NONE ) ) return;
			if( !ClipTo( FPlane( FVector( 1, 0, 0 ), Box[3] - 0.1f ), INDEX_NONE ) ) return;
			if( !ClipTo( FPlane( FVector( 0,-1, 0 ), 0.1f - Box[1] ), INDEX_NONE ) ) return;
			if( !ClipTo( FPlane( FVector( 0, 1, 0 ), Box[4] - 0.1f ), INDEX_NONE ) ) return;
		}
		for( INT i=0; i<NumHulls; i++ )
			for( INT j=0; j<i; j++ )
			{
				DWORD F = HullFlags[i] | HullFlags[j];
				if( (F & 3)==3 && !Bevel( Hulls[i], Hulls[j], FVector( 1, 0, 0 ) ) ) return;
				if( (F & 0xc)==0xc && !Bevel( Hulls[i], Hulls[j], FVector( 0, 1, 0 ) ) ) return;
				if( (F & 0x30)==0x30 && !Bevel( Hulls[i], Hulls[j], FVector( 0, 0, 1 ) ) ) return;
			}
		if( -1.f<T0 && T0<T1 && 0.f<T1 )
		{
			Hit->Time = T0; Hit->Normal = BestNormal; Hit->Actor = Owner; Hit->Primitive = Model;
			if( BestItem>=0 ) Hit->Item = BestItem; else if( Hit->Item==INDEX_NONE ) Hit->Item = iNode;
			Found = 1;
		}
	}
	// 0x10461ea0: descend to the leaves the swept box touches; Outside = the box is outside solid there.
	void Check( INT iParent, INT iNode, UBOOL Outside )
	{
		for( ;; )
		{
			if( iNode==INDEX_NONE ) { if( !Outside ) Leaf( iParent ); return; }
			const FBspNode& Node = Model->Nodes(iNode); FPlane P = NodePlane( iNode );
			FLOAT Ds = P.PlaneDot( Start ), De = P.PlaneDot( End );
			FLOAT Push = PushOut( P, Extent * 1.1f );
			UBOOL Reach[2] = { Ds<=Push || De<=Push, -Push<=Ds || -Push<=De };    // back, front
			INT First = De<=Ds ? 1 : 0; UBOOL Csg = IsCsg( Node );
			if( Reach[First] ) Check( iNode, First ? Node.iFront : Node.iBack, First ? (Outside || Csg) : (Outside && !Csg) );
			INT Second = 1 - First; if( !Reach[Second] ) return;
			iParent = iNode; iNode = Second ? Node.iFront : Node.iBack; Outside = Second ? (Outside || Csg) : (Outside && !Csg);
		}
	}
};

// UModel::PointCheck with an extent (0x1045ee50): whether a box at Point is inside solid. The descent is the line check's for a
// sweep of no length (0x1045f2c0, with the ExtraNodeFlags in the CSG test); at a leaf: the hull planes, the hull's box (the level
// only) and the bevels, any of which with the box wholly outside clears it (0x10460a70). Each plane the point is in front of,
// nearer than any before, sets the result (the box pushed out of it by 1.02 x the overlap; its normal; the node, INDEX_NONE for
// the box's faces and the bevels), whether that leaf turns out to block or not, as the original's does.
struct FDS9BoxPoint
{
	FCheckResult* Hit; UModel* Model; AActor* Owner; FCoords Coords; FVector Extent, Point; DWORD Extra; FLOAT BestDist;

	FPlane NodePlane( INT i ) const { const FPlane& P = Model->Nodes(i).Plane; return Owner ? P.TransformPlaneByOrtho( Coords ) : P; }
	UBOOL Clear( const FPlane& P, INT Item )
	{
		const FLOAT Push = FDS9BoxCheck::PushOut( P, Extent ), D = P.PlaneDot( Point );
		if( 0.f<D && D<BestDist )
		{
			if( Push<=D ) return 1;
			BestDist = D;
			Hit->Location = Point + FVector( P.X, P.Y, P.Z ) * (1.02f * (Push - D)); Hit->Normal = FVector( P.X, P.Y, P.Z );
			Hit->Actor = Owner; Hit->Primitive = Model; Hit->Item = Item; Hit->Time = 0.f;
		}
		return Push<=D;
	}
	UBOOL Bevel( const FPlane& PA, const FPlane& PB, const FVector& Axis )
	{
		FVector A( PA.X, PA.Y, PA.Z ), B( PB.X, PB.Y, PB.Z );
		if( ((Axis ^ A) | (Axis ^ B)) <= 0.001f ) return 0;
		FVector Dir = A ^ B; FLOAT D2 = Dir.SizeSquared(); FVector At( 0, 0, 0 );
		if( D2>=1e-6f ) { At = ( (B ^ Dir) * PA.W + (Dir ^ A) * PB.W ) * (1.f / D2); Dir.Normalize(); }
		else Dir = FVector( 0, 0, 0 );
		FVector N = (Axis ^ Dir).UnsafeNormal();
		if( (A | N) < 0.f ) N *= -1.f;
		return Clear( FPlane( At, N ), INDEX_NONE );
	}
	UBOOL Blocks( INT iNode )
	{
		const FBspNode& Node = Model->Nodes(iNode);
		if( Node.iCollisionBound==INDEX_NONE ) return 0;
		const INT* List = &Model->LeafHulls( Node.iCollisionBound ); FPlane Hulls[64]; DWORD Flags[64]; INT n = 0;
		for( ; List[n]!=INDEX_NONE && n<64; n++ )
		{
			FPlane P = NodePlane( List[n] & ~0x40000000 ); if( List[n] & 0x40000000 ) P = P.Flip();
			Hulls[n] = P; Flags[n] = (P.X<0.f ? 1 : 2) | (P.Y<0.f ? 4 : 8) | (P.Z<0.f ? 0x10 : P.Z>0.f ? 0x20 : 0);
		}
		const FLOAT* Box = (const FLOAT*)&List[n + 1];
		for( INT i=0; i<n; i++ ) if( Clear( Hulls[i], List[i] & ~0x40000000 ) ) return 0;
		if( !Owner &&
			(Clear( FPlane( FVector( 0, 0,-1 ), 0.1f - Box[2] ), INDEX_NONE ) || Clear( FPlane( FVector( 0, 0, 1 ), Box[5] + 0.1f ), INDEX_NONE ) ||
			 Clear( FPlane( FVector(-1, 0, 0 ), 0.1f - Box[0] ), INDEX_NONE ) || Clear( FPlane( FVector( 1, 0, 0 ), Box[3] - 0.1f ), INDEX_NONE ) ||
			 Clear( FPlane( FVector( 0,-1, 0 ), 0.1f - Box[1] ), INDEX_NONE ) || Clear( FPlane( FVector( 0, 1, 0 ), Box[4] - 0.1f ), INDEX_NONE )) )
			return 0;
		for( INT i=0; i<n; i++ )
			for( INT j=0; j<i; j++ )
			{
				DWORD F = Flags[i] | Flags[j];
				if( (F & 3)==3 && Bevel( Hulls[i], Hulls[j], FVector( 1, 0, 0 ) ) ) return 0;
				if( (F & 0xc)==0xc && Bevel( Hulls[i], Hulls[j], FVector( 0, 1, 0 ) ) ) return 0;
				if( (F & 0x30)==0x30 && Bevel( Hulls[i], Hulls[j], FVector( 0, 0, 1 ) ) ) return 0;
			}
		return 1;
	}
	// 0x1045f2c0: 1 when no leaf the box reaches blocks it (every branch is walked, as the result depends on the planes seen).
	UBOOL Check( INT iParent, INT iNode, UBOOL Outside )
	{
		UBOOL Free = 1;
		while( iNode!=INDEX_NONE )
		{
			iParent = iNode; const FBspNode& Node = Model->Nodes(iNode); const FPlane P = NodePlane( iNode );
			const FLOAT Push = FDS9BoxCheck::PushOut( P, Extent * 1.1f ), D = P.PlaneDot( Point );
			const UBOOL Csg = Node.NumVertices!=0 && !(Node.NodeFlags & (Extra | 0x21));
			if( -Push<D && !Check( iNode, Node.iFront, Outside || Csg ) ) Free = 0;
			Outside = Outside && !Csg;
			if( Push<D ) return Free;
			iNode = Node.iBack;
		}
		if( !Outside && Blocks( iParent ) ) Free = 0;
		return Free;
	}
};
typedef UBOOL (DS9_CC *FModelPointCheckABI)( UModel* DS9_EDX, FCheckResult&, AActor*, DS9_BYVAL(FVector), DS9_BYVAL(FVector), DWORD );
static FModelPointCheckABI GRealModelPointCheck = NULL;
static UBOOL DS9_CC DS9ModelBoxPointCheck( UModel* This DS9_EDXP, FCheckResult& Result, AActor* Owner, DS9_BYVAL(FVector) VLocation, DS9_BYVAL(FVector) VExtent, DWORD ExtraNodeFlags )
{
	static INT Use469 = -1; if( Use469<0 ) Use469 = getenv( "DS9_BOX_469E" ) ? 1 : 0;
	const FVector Location = *DS9_BV_PTR(VLocation), Extent = *DS9_BV_PTR(VExtent);
	if( Extent.IsZero() || Use469 || !This->Nodes.Num() ) return GRealModelPointCheck( This DS9_EDXA, Result, Owner, VLocation, VExtent, ExtraNodeFlags );
	Result.Actor = Owner; Result.Primitive = This; Result.Location = Location; Result.Normal = FVector( 0, 0, 0 ); Result.Time = 0.f;
	FDS9BoxPoint C; C.Hit = &Result; C.Model = This; C.Owner = Owner; C.Coords = Owner ? Owner->ToWorld() : GMath.UnitCoords;
	C.Extent = Extent; C.Point = Location; C.Extra = ExtraNodeFlags; C.BestDist = 100000.f;
	return C.Check( 0, 0, This->RootOutside );
}
// 469e's Engine.so takes the FVector parameters by reference (its FVector has a copy constructor; this mod build's does not,
// which would pass them in registers): the vtable entry is called with pointers.
typedef UBOOL (DS9_CC *FModelLineCheckABI)( UModel* DS9_EDX, FCheckResult&, AActor*, DS9_BYVAL(const FVector), DS9_BYVAL(const FVector), DS9_BYVAL(const FVector), DWORD );
static FModelLineCheckABI GRealModelLineCheck = NULL;
static UBOOL DS9_CC DS9ModelBoxLineCheck( UModel* This DS9_EDXP, FCheckResult& Result, AActor* Owner, DS9_BYVAL(const FVector) VEnd, DS9_BYVAL(const FVector) VStart, DS9_BYVAL(const FVector) VExtent, DWORD ExtraNodeFlags )
{
	const FVector* PEnd = DS9_BV_PTR(VEnd); const FVector* PStart = DS9_BV_PTR(VStart); const FVector* PExtent = DS9_BV_PTR(VExtent);
	static INT Use469 = -1; if( Use469<0 ) Use469 = getenv( "DS9_BOX_469E" ) ? 1 : 0;
	if( PExtent->IsZero() || Use469 || !This->Nodes.Num() ) return GRealModelLineCheck( This DS9_EDXA, Result, Owner, VEnd, VStart, VExtent, ExtraNodeFlags );
	FVector End = *PEnd, Start = *PStart, Extent = *PExtent;
	FDS9BoxCheck C; C.Hit = &Result; C.Model = This; C.Owner = Owner; C.Coords = Owner ? Owner->ToWorld() : GMath.UnitCoords;
	C.Extent = Extent; C.End = End; C.Start = Start; C.Found = 0;
	Result.Time = 2.f; Result.Item = INDEX_NONE;
	C.Check( 0, 0, This->RootOutside );
	if( !C.Found ) return 1;
	FLOAT Size = (End - Start).Size();
	Result.Time = Clamp( Result.Time - (Size>0.f ? 0.1f / Size : 0.f), 0.f, 1.f );
	Result.Location = Start + (End - Start) * Result.Time;
	return Result.Time==1.f;
}
DS9_DECLARE_VTABLE( _ZTV6UModel )
__attribute__((constructor)) static void DS9ModelLineCheckInit()
{
	typedef UBOOL (UModel::*FPtr)( FCheckResult&, AActor*, FVector, FVector, FVector, DWORD );
	FPtr Ptr = &UModel::LineCheck; size_t Slot = VSLOT(Ptr);
	GRealModelLineCheck = (FModelLineCheckABI)DS9SwapSlot( DS9_VTABLE( UModel, _ZTV6UModel ), Slot, (void*)DS9ModelBoxLineCheck );
	typedef UBOOL (UModel::*FPointPtr)( FCheckResult&, AActor*, FVector, FVector, DWORD );
	FPointPtr PPtr = &UModel::PointCheck; size_t PSlot = VSLOT(PPtr);
	GRealModelPointCheck = (FModelPointCheckABI)DS9SwapSlot( DS9_VTABLE( UModel, _ZTV6UModel ), PSlot, (void*)DS9ModelBoxPointCheck );
}
