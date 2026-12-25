/*=============================================================================
	DS9Ledge.h: the original's ledge functions of ACTVE_PlayerPawn, translated from Engine.dll's code (not its
	decompile, which loses most of their arguments):
	  * TestForLedge (0x1036b1c0): called by physWalking (0x1036c8b2: the hit and the rest of the blocked move),
	    physClimbing (0x1036ede5: four units ahead past a ladder's top) and physSwimming (0x10371efb: at the surface).
	    True: a ledge to clamber onto (LedgeHeight above MaxStepHeight + 1, deep enough, a strong footing and hand holds).
	    False with Out > 0: a step it took itself (up, ahead, back down if blocked), or a ducked crawl under a low
	    ceiling (bIsCrouching, CollisionHeightOverride, ForceDuckLocation) it set up;
	  * TestStepUp (0x10369b50): climbs a box (the collision cylinder's extent) up and ahead along a wall, node by node
	    (GetNodeHighPoint 0x10368fc0), then down onto the top: LedgeHeight, LedgeNormal, LedgeItem, HeadRoom; returns the
	    share of the way ahead it got;
	  * TestHitIntegrity (0x10369610): a hit's BSP node set to the coplanar node the box really touches (ClipNodeToBox
	    0x103693c0), its normal to the node's plane (or no node when they differ by more than 0.1);
	  * TestForStrongLedgeFooting (0x1036a750), TestForHandHold (0x1036ac80; sets the player's Base to what the hands
	    hold), TestForHangLedge (0x1036eff0);
	  * physFalling's hanging check (0x103700d8..0x10370970) and physHanging (0x1036f3f0).
	The radius TestForLedge scales by is the class default's (Engine.dll's 0x1055a49c points to ACTVE_PlayerPawn's
	default object: 17, read in the running original). The two debug fields of UModel it writes (0x710, 0x714: a node
	Render colours in a debug view) are left out. 469e's walking and falling still move the player: its walking calls
	stepUp for a blocked move, where the player's (DS9Walk.h) runs DS9WalkBlocked, the original's; the grab while falling
	runs once a frame after 469e's falling (DS9Climb.h's probe), the original's after each of its moves.
	DS9_LEDGE_FUNCTIONAL=1: the functional versions written before (DS9Climb.h), for comparisons.
=============================================================================*/

static INT DS9LedgeFunctional() { static INT O = -1; if( O<0 ) O = getenv( "DS9_LEDGE_FUNCTIONAL" ) && atoi( getenv( "DS9_LEDGE_FUNCTIONAL" ) )==1; return O; }

struct FLedgeVars { INT PushToAutoDuckTimer, DuckStage, SurfaceHitType; UBoolProperty* Stepped; UBOOL Ok; };
static const FLedgeVars* LedgeVars()
{
	static FLedgeVars V; static UBOOL Tried = 0; const FClimbVars* C = ClimbVars(); if( !C ) return NULL;
	if( !Tried )
	{
		Tried = 1;
		UProperty* A = FindField<UProperty>( C->Class, TEXT("PushToAutoDuckTimer") ); UProperty* B = FindField<UProperty>( C->Class, TEXT("DuckStage") );
		UProperty* S = FindField<UProperty>( C->Class, TEXT("SurfaceHitType") ); V.Stepped = FindField<UBoolProperty>( C->Class, TEXT("bStepped") );
		V.Ok = A && B && S && V.Stepped;
		if( V.Ok ) { V.PushToAutoDuckTimer = A->Offset; V.DuckStage = B->Offset; V.SurfaceHitType = S->Offset; }
		else fprintf( stderr, "DS9Ledge: the player's ledge variables are missing\n" );
	}
	return V.Ok ? &V : NULL;
}
static UBOOL DS9NoActionLevel( AActor* P )
{
	ALevelInfo* L = P->Level; if( !L ) return 0;
	static UClass* Cls = NULL; static UBoolProperty* B = NULL;
	if( Cls!=L->GetClass() ) { Cls = L->GetClass(); B = FindField<UBoolProperty>( Cls, TEXT("bNoActionLevel") ); }
	return B && (*(DWORD*)((BYTE*)L + B->Offset) & B->BitMask);
}
static void DS9SetStepped( APawn* P )
{
	const FLedgeVars* LV = LedgeVars(); if( LV ) *(DWORD*)((BYTE*)P + LV->Stepped->Offset) |= LV->Stepped->BitMask;
}
static FLOAT DS9LedgeRadius()
{
	const FClimbVars* V = ClimbVars(); AActor* D = V ? V->Class->GetDefaultActor() : NULL;
	return D ? D->CollisionRadius : 17.f;
}

// GetNodeHighPoint (0x10368fc0): the highest vertex of a node of the level
static FLOAT DS9NodeHighPoint( APawn* P, INT iNode )
{
	FLOAT Hi = -1e8f; UModel* M = P->XLevel->Model;
	if( iNode<0 || iNode>=M->Nodes.Num() ) return Hi;
	FBspNode& N = M->Nodes( iNode );
	for( INT v=0; v<N.NumVertices; v++ ) { const FLOAT Z = M->Points( M->Verts( N.iVertPool + v ).pVertex ).Z; if( Z>Hi ) Hi = Z; }
	return Hi;
}

// GetSurfaceInfo (0x10369280): the level's node and surface of a hit; Type 0 nothing, 1 an actor, 2 a mover, 3 the
// level, 4 a ladder (a surface whose texture has TexTag 1)
static void DS9SurfaceInfo( APawn* P, const FCheckResult& Hit, INT& Node, INT& Surf, INT& Type )
{
	Node = Surf = INDEX_NONE; Type = 0;
	if( !Hit.Actor || Hit.Item<0 ) return;
	if( Hit.Actor->IsA( ALevelInfo::StaticClass() ) )
	{
		Type = 3; Node = Hit.Item; UModel* M = P->XLevel->Model;
		if( Node>=M->Nodes.Num() ) return;
		Surf = M->Nodes( Node ).iSurf;
		if( Surf>=0 && Surf<M->Surfs.Num() && M->Surfs( Surf ).Texture && DS9TexTag( M->Surfs( Surf ).Texture )==1 ) Type = 4;
		return;
	}
	Type = Hit.Actor->IsA( AMover::StaticClass() ) ? 2 : 1;
}

// ClipNodeToBox (0x103693c0): the node's vertices (relative to Loc, along C's axes) are not all outside one face of the
// box: Y within +-AY, Z within +-AZ, X above -AX (no face ahead)
static UBOOL DS9ClipNodeToBox( APawn* P, INT iNode, const FCoords& C, const FVector& Loc, FLOAT AY, FLOAT AZ, FLOAT AX )
{
	UModel* M = P->XLevel->Model; FBspNode& N = M->Nodes( iNode );
	INT Out[5] = { 0, 0, 0, 0, 0 };
	for( INT k=1; k<=N.NumVertices; k++ )
	{
		const FVector D = M->Points( M->Verts( N.iVertPool + k - 1 ).pVertex ) - Loc;
		const FLOAT TX = D | C.XAxis, TY = D | C.YAxis, TZ = D | C.ZAxis;
		if( TY<-AY ) Out[0]++; else if( TY>AY ) Out[1]++;
		if( TZ<-AZ ) Out[2]++; else if( TZ>AZ ) Out[3]++;
		if( TX<-AX ) Out[4]++;
		if( Out[0]!=k && Out[1]!=k && Out[2]!=k && Out[3]!=k && Out[4]!=k ) return 1;
	}
	return 0;
}

// TestHitIntegrity (0x10369610)
static void DS9TestHitIntegrity( APawn* P, FCheckResult& Hit, const FVector& Loc, FLOAT R, FLOAT H )
{
	if( Hit.Item<0 ) return;
	if( Hit.Actor && Hit.Actor->IsA( AMover::StaticClass() ) ) return;
	UModel* M = P->XLevel->Model; if( Hit.Item>=M->Nodes.Num() ) return;
	const FPlane& Pl = M->Nodes( Hit.Item ).Plane;
	const FVector D( Hit.Normal.X - Pl.X, Hit.Normal.Y - Pl.Y, Hit.Normal.Z - Pl.Z );
	if( !(Abs( D.X )<0.0001f && Abs( D.Y )<0.0001f && Abs( D.Z )<0.0001f) )
	{
		if( Abs( D.X )<=0.1f && Abs( D.Y )<=0.1f && Abs( D.Z )<=0.1f ) Hit.Normal = FVector( Pl.X, Pl.Y, Pl.Z );
		else { Hit.Item = INDEX_NONE; return; }
	}
	const FVector Away = -Hit.Normal;
	if( Abs( Away.Z )>0.99f ) return;
	FVector Flat = FVector( Away.X, Away.Y, 0.f ).SafeNormal();
	const FCoords C = GMath.UnitCoords / Flat.Rotation();
	const FLOAT Lo = Min( Abs( Flat.X ), Abs( Flat.Y ) ), Hi = Max( Abs( Flat.X ), Abs( Flat.Y ) );
	if( Lo>0.f ) R = (appSqrt( P->CollisionRadius * P->CollisionRadius * 2.f ) - R) * (Lo / Hi) + R;    // the box turned with the wall
	R += 0.1f; H += 0.1f;
	for( INT i=Hit.Item; i!=INDEX_NONE && i<M->Nodes.Num(); i = M->Nodes( i ).iPlane )
		if( DS9ClipNodeToBox( P, i, C, Loc, R, H, R ) ) { Hit.Item = i; return; }
}

// TestStepUp (0x10369b50): the box E from S up (at most MaxUp) and ahead (Dir) along the hit wall, then down onto what is
// there. Returns the share of Dir it got (0: no top); LedgeHeight (the top, else the feet), LedgeNormal, LedgeItem, and
// HeadRoom (the box's half height free there, up to Height; Height 0: not measured).
static FLOAT DS9TestStepUp( APawn* P, FCheckResult& Hit, FLOAT MaxUp, FLOAT Height, FVector S, FVector Dir, FVector E )
{
	const FClimbVars* V = ClimbVars(); const FLedgeVars* LV = LedgeVars(); if( !V || !LV ) return 0.f;
	FCheckResult H2( 1.f ); FVector Cur = S, Up( 0, 0, 0 );
	FLOAT T = 0.f; UBOOL bNodeTop = 0, bMover = 0;
	const FLOAT Len = appSqrt( Dir.X * Dir.X + Dir.Y * Dir.Y );
	CV<FLOAT>( P, V->LedgeHeight ) = P->Location.Z - P->CollisionHeight;
	INT Node, Surf, Type; DS9SurfaceInfo( P, Hit, Node, Surf, Type );
	CV<BYTE>( P, LV->SurfaceHitType ) = (BYTE)Type;
	FLOAT Rise = Cur.Z - S.Z;
	if( Rise<MaxUp )
		for( ;; )
		{
			if( bMover ) break;
			const INT PrevSurf = Surf, PrevNode = Node; FLOAT Step;
			if( Node>=0 )
			{
				const FLOAT D = DS9NodeHighPoint( P, Node ) - (Cur.Z - E.Z);
				Step = MaxUp - (Cur.Z - S.Z);
				if( D<=Step && D>=0.f && Hit.Normal.Z<=0.65f ) { Step = D; bNodeTop = 1; }
			}
			else Step = MaxUp - Rise;
			Up.Z = Step + 1.f;
			DS9LineCheckExtent( P->XLevel, H2, P, Cur + Up, Cur, TRACE_ProjTargets, E );
			if( H2.Time<1.f ) { if( Type!=2 ) goto Done; bMover = 1; }
			Cur += Up * H2.Time;
			DS9LineCheckExtent( P->XLevel, H2, P, Cur + Dir, Cur, TRACE_ProjTargets, E );
			Cur += Dir * H2.Time;
			T += (1.f - T) * H2.Time;
			if( H2.Time>=1.f || H2.Item<0 ) goto Done;
			DS9TestHitIntegrity( P, H2, Cur, E.X, E.Z );
			DS9SurfaceInfo( P, H2, Node, Surf, Type );
			if( Surf==PrevSurf )
			{
				if( Node==PrevNode ) { T = 0.f; goto Done; }
			}
			else
			{
				if( T>=0.1f || Cur.Z - S.Z!=Up.Z ) goto Done;
				if( Abs( Hit.Normal.X - H2.Normal.X )<0.0001f && Abs( Hit.Normal.Y - H2.Normal.Y )<0.0001f && Abs( Hit.Normal.Z - H2.Normal.Z )<0.0001f )
					DS9TestHitIntegrity( P, H2, Cur, E.X, E.Z );
				else
				{
					if( T<0.01f ) { Hit = H2; T = 0.f; }
					goto Done;
				}
			}
			Dir *= 1.f - H2.Time;
			Node = H2.Item;
			Rise = Cur.Z - S.Z;
			if( Rise>=MaxUp ) break;
		}
Done:
	if( Len * T<3.f && T<0.99f ) return 0.f;
	Up = FVector( 0, 0, -((Cur.Z - S.Z) + 1.f) );
	DS9LineCheckExtent( P->XLevel, H2, P, Cur + Up, Cur, TRACE_Movers | TRACE_Level, E );
	if( H2.Time>=1.f ) return 0.f;
	if( H2.Normal.Z<=0.65f )
	{
		if( !bNodeTop ) return 0.f;
		if( !(T>0.1f && H2.Time<0.1f) && Hit.Normal!=H2.Normal ) return 0.f;
	}
	CV<INT>( P, V->LedgeItem ) = H2.Item; CV<FLOAT>( P, V->LedgeHeight ) = H2.Location.Z - E.Z; CV<FVector>( P, V->LedgeNormal ) = H2.Normal;
	if( Height==0.f ) return T;
	Cur += Up * H2.Time;
	const FLOAT D = Height - E.Z;
	if( D + D==0.f ) { CV<FLOAT>( P, V->HeadRoom ) = Height; return T; }
	DS9LineCheckExtent( P->XLevel, H2, P, FVector( Cur.X + Up.X, Cur.Y + Up.Y, Cur.Z + (D + D) ), Cur, TRACE_Movers | TRACE_Level, E );
	CV<FLOAT>( P, V->HeadRoom ) = D * H2.Time + E.Z;
	return T;
}

// TestForStrongLedgeFooting (0x1036a750): floor (|normal Z| > 0.9) 2 units under the ledge's top, radius + 10, + 20 and
// + 24 into the wall (N: its normal) from L
static UBOOL DS9StrongLedgeFooting( APawn* P, FVector N, FVector L )
{
	const FClimbVars* V = ClimbVars(); FCheckResult H( 1.f );
	const FVector In = -N, Ext( 0, 0, 2.f ), Zero( 0, 0, 0 );
	const FVector D = In * (P->CollisionRadius + 10.f);
	L.X += D.X; L.Y += D.Y; L.Z = CV<FLOAT>( P, V->LedgeHeight ) + 1.f;
	DS9LineCheckExtent( P->XLevel, H, P, L - Ext, L, TRACE_Movers | TRACE_Level, Zero );
	if( H.Time<1.f && Abs( H.Normal.Z )>0.9f ) return 1;
	L += In * 10.f;
	DS9LineCheckExtent( P->XLevel, H, P, L - Ext, L, TRACE_Movers | TRACE_Level, Zero );
	if( H.Time<1.f && Abs( H.Normal.Z )>0.9f ) return 1;
	L += In * 4.f;
	DS9LineCheckExtent( P->XLevel, H, P, L - Ext, L, TRACE_Movers | TRACE_Level, Zero );
	return H.Time<1.f && Abs( H.Normal.Z )>0.9f;
}

// TestForHandHold (0x1036ac80): the wall (N) 2 units under the ledge's top within 1.6 radii, and floor under both hands
// (8 units to each side of where it was hit, 3 above it); the player's Base becomes what the second hand holds
static UBOOL DS9HandHold( APawn* P, FVector N, FVector L )
{
	const FClimbVars* V = ClimbVars(); FCheckResult H( 1.f );
	const FLOAT S = P->CollisionRadius * 1.6f; const FVector Ext( 0, 0, 2.f ), Zero( 0, 0, 0 );
	L.Z = CV<FLOAT>( P, V->LedgeHeight ) - 2.f;
	DS9LineCheckExtent( P->XLevel, H, P, FVector( L.X - N.X * S, L.Y - N.Y * S, L.Z ), L, TRACE_Movers | TRACE_Level, Zero );
	if( H.Time>=1.f ) return 0;
	if( N.Z * H.Normal.Z + N.Y * H.Normal.Y + N.X * H.Normal.X<=0.99f ) return 0;
	L = FVector( H.Location.X - N.X * 0.9f, H.Location.Y - N.Y * 0.9f, H.Location.Z );
	L.Z += 3.f;
	const FVector In( -N.X, -N.Y, 0.f ); FVector D = FVector( In.Y, -In.X, 0.f ) * 8.f;
	L += D;
	DS9LineCheckExtent( P->XLevel, H, P, L - Ext, L, TRACE_Movers | TRACE_Level, Zero );
	if( H.Time>=1.f || Abs( H.Normal.Z )<=0.9f ) return 0;
	D = D * 2.f; L -= D;
	DS9LineCheckExtent( P->XLevel, H, P, L - Ext, L, TRACE_Movers | TRACE_Level, Zero );
	if( H.Time>=1.f || Abs( H.Normal.Z )<=0.9f ) return 0;
	if( H.Actor!=P->Base ) P->SetBase( H.Actor, 1 );
	return 1;
}

// The ducked crawl TestForLedge sets up
static void DS9LedgeDuck( APawn* P, FLOAT Height )
{
	const FClimbVars* V = ClimbVars();
	if( CV<FLOAT>( P, V->CollisionHeightOverride )==0.f ) CV<FLOAT>( P, V->CollisionHeightOverride ) = Height;
	CV<FVector>( P, V->ForceDuckLocation ) = FVector( P->Location.X, P->Location.Y, P->Location.Z + (CV<FLOAT>( P, V->DuckCollisionHeight ) - P->CollisionHeight) );
	((APlayerPawn*)P)->bIsCrouching = 1;
	if( ClimbLog() ) fprintf( stderr, "DS9Climb: %.3f %ls ducks under a low ceiling at %.0f %.0f %.0f\n", P->Level->TimeSeconds, P->GetName(), P->Location.X, P->Location.Y, P->Location.Z );
}

// TestForLedge (0x1036b1c0)
static UBOOL DS9TestForLedgeOrig( APawn* P, FCheckResult& Hit, FVector Delta, FLOAT& Out )
{
	Out = 0.f;
	if( Abs( Delta.X )<0.0001f && Abs( Delta.Y )<0.0001f && Abs( Delta.Z )<0.0001f ) return 0;
	const FClimbVars* V = ClimbVars(); const FLedgeVars* LV = LedgeVars(); if( !V || !LV ) return 0;
	APlayerPawn* PP = (APlayerPawn*)P;
	const FVector N1 = Delta.SafeNormal(), D2( Delta.X, Delta.Y, 0.f );
	Delta.Z = 0.f; const FVector N2 = Delta.SafeNormal();
	UBOOL bForceDuck = 0;
	const FLOAT R = P->CollisionRadius, H = P->CollisionHeight, DuckH = CV<FLOAT>( P, V->DuckCollisionHeight ) + 1.f;
	FVector Ext( R, R, H ), S = P->Location;
	const FLOAT R0 = DS9LedgeRadius(), Scale = R0 + R0;
	const FVector Probe = N1 * Scale, Probe2 = N2 * Scale;
	FCheckResult H2( 1.f );
	DS9TestHitIntegrity( P, Hit, S, R, H );
	if( Hit.Item>=0 && H>DuckH && CV<BYTE>( P, LV->DuckStage )==0 && P->Physics==PHYS_Walking )
	{
		S.Z += DuckH - H; Ext.Z = DuckH;
		DS9LineCheckExtent( P->XLevel, H2, P, S + Probe, S, TRACE_ProjTargets, FVector( R, R, DuckH ) );
		if( H2.Time>=1.f ) { if( CV<FLOAT>( P, LV->PushToAutoDuckTimer )>0.3f ) bForceDuck = 1; }
		else if( H2.Time<0.1f && H2.Item!=Hit.Item && H2.Item>=0 && Hit.Normal==H2.Normal )
		{
			DS9TestHitIntegrity( P, H2, S, P->CollisionRadius, DuckH );
			Hit = H2;
		}
	}
	const FCoords C = GMath.UnitCoords / P->Rotation;
	FLOAT Height = P->CollisionHeight, MaxUp = P->MaxStepHeight;
	if( Hit.Item>=0 && Hit.Normal.Z>-0.1f && Hit.Normal.Z<0.1f && (N2 | Hit.Normal)<-0.85f && (C.XAxis | Hit.Normal)<-0.85f && !PP->bIsCrouching
		&& (!DS9NoActionLevel( P ) || P->Physics==14) )
	{
		Height = CV<FLOAT>( P, V->StandCollisionHeight );
		MaxUp = (CV<FLOAT>( P, V->ArmCollisionHeight ) + CV<FLOAT>( P, V->StandCollisionHeight )) * 2.f;
	}
	const FLOAT r = DS9TestStepUp( P, Hit, MaxUp, Height, S, Probe2, Ext );
	Out = r;
	const FLOAT Depth = r * Scale; CV<FLOAT>( P, V->LedgeDepth ) = Depth;
	const FLOAT Rise = CV<FLOAT>( P, V->LedgeHeight ) - (P->Location.Z - P->CollisionHeight);
	if( ClimbLog()>2 ) fprintf( stderr, "DS9Ledge: %.3f at %.1f %.1f %.1f delta %.1f %.1f hit %.2f %.2f %.2f item %d: share %.3f rise %.1f depth %.1f room %.1f item %d normal z %.2f\n", P->Level->TimeSeconds,
		P->Location.X, P->Location.Y, P->Location.Z, D2.X, D2.Y, Hit.Normal.X, Hit.Normal.Y, Hit.Normal.Z, Hit.Item, r, Rise, Depth, CV<FLOAT>( P, V->HeadRoom ), CV<INT>( P, V->LedgeItem ), CV<FVector>( P, V->LedgeNormal ).Z );
	if( Rise>P->MaxStepHeight + 1.f )
	{
		const FLOAT F = Rise<=45.f ? 0.5f : 1.6f;
		if( R0 * F<Depth && CV<FVector>( P, V->LedgeNormal ).Z>0.9f && CV<INT>( P, V->LedgeItem )>=0
			&& DS9StrongLedgeFooting( P, Hit.Normal, P->Location ) && DS9HandHold( P, Hit.Normal, P->Location ) )
		{
			if( ClimbLog() ) fprintf( stderr, "DS9Climb: ledge %.0f above the feet, depth %.1f, room %.1f\n", Rise, Depth, CV<FLOAT>( P, V->HeadRoom ) );
			return 1;
		}
		Out = 0.f; return 0;
	}
	if( Rise==0.f )
	{
		if( !bForceDuck ) { Out = 0.f; return 0; }
		DS9LedgeDuck( P, H ); Out = 1.f; return 0;
	}
	if( R0 * 0.4f>Depth ) { Out = 0.f; return 0; }
	const FLOAT t = Clamp( Depth * (1.f / 3.f), 0.f, 1.f );
	Out = t;
	if( t<=0.99f ) return 0;
	if( !PP->bIsCrouching && CV<FLOAT>( P, V->HeadRoom )<P->CollisionHeight ) { DS9LedgeDuck( P, H ); return 0; }
	// a step: up, ahead, again higher when blocked, back down when still blocked
	const FLOAT Up = Rise<1.f ? 1.f : Rise;
	FVector Lift( 0, 0, Up );
	DS9MoveActor( P, FVector( 0, 0, Up ), P->Rotation, H2 );
	FVector Fwd = D2;
	if( appSqrt( Fwd.X * Fwd.X + Fwd.Y * Fwd.Y )<3.f ) Fwd = N2 * 3.f;
	DS9MoveActor( P, Fwd, P->Rotation, H2 );
	const FLOAT M = P->MaxStepHeight + 1.f;
	if( H2.Time<0.01f && CV<FVector>( P, V->LedgeNormal ).Z<0.999f && Up<M )
	{
		Lift.Z += M - Up;                                   // (the original lifts by the whole of it once more)
		DS9MoveActor( P, Lift, P->Rotation, H2 );
		DS9MoveActor( P, Fwd, P->Rotation, H2 );
	}
	Out = H2.Time;
	if( H2.Time<0.01f ) { DS9MoveActor( P, -Lift, P->Rotation, H2 ); Out = 0.f; }
	else if( ClimbLog()>1 ) fprintf( stderr, "DS9Climb: %.3f stepped %.1f up at %.0f %.0f %.0f\n", P->Level->TimeSeconds, Up, P->Location.X, P->Location.Y, P->Location.Z );
	return 0;
}

// TestForHangLedge (0x1036eff0): from T (the hands' height below the top) up past the top, in 4 units over it, down onto
// it; T ends on the top
static UBOOL DS9TestForHangLedge( APawn* P, FVector N, FVector& T )
{
	const FClimbVars* V = ClimbVars(); FCheckResult H( 1.f );
	const FVector B = N * -4.f; const FLOAT Hand = CV<FLOAT>( P, V->HandCollisionHeight ), Hand2 = Hand + Hand;
	const FVector E( P->CollisionRadius, P->CollisionRadius, Hand );
	T.Z += CV<FLOAT>( P, V->StandCollisionHeight ) + CV<FLOAT>( P, V->ArmCollisionHeight );
	DS9LineCheckExtent( P->XLevel, H, P, FVector( T.X, T.Y, T.Z + Hand2 ), T, TRACE_Movers | TRACE_Level, E );
	if( H.Time<1.f ) return 0;
	T.Z += Hand2;
	DS9LineCheckExtent( P->XLevel, H, P, T + B, T, TRACE_Movers | TRACE_Level, E );
	if( H.Time<1.f ) return 0;
	T += B;
	DS9LineCheckExtent( P->XLevel, H, P, FVector( T.X, T.Y, T.Z - Hand2 ), T, TRACE_Movers | TRACE_Level, E );
	T -= FVector( 0, 0, Hand2 * H.Time );
	return H.Time<1.f;
}

// physFalling's hanging check (0x103700d8..0x10370970), with the arms up (CollisionHeight = Stand + Arm, the script's
// falling): a ladder ahead (climbing), else a ledge at the hands within reach: hang on it (15), the player brought there.
// Vel: Velocity + ZoneVelocity. 1: the physics changed.
static INT DS9FallHangTry( APawn* P, const FVector& Vel )   // 0: the physics changed, else why not
{
	const FClimbVars* V = ClimbVars(); if( !V ) return 10;
	const FLOAT Arm = CV<FLOAT>( P, V->ArmCollisionHeight ), Stand = CV<FLOAT>( P, V->StandCollisionHeight ), Hand = CV<FLOAT>( P, V->HandCollisionHeight );
	const FLOAT R = P->CollisionRadius;
	FCheckResult Hit( 1.f );
	if( Arm + Stand!=P->CollisionHeight ) return 1;
	const FCoords C = GMath.UnitCoords / P->Rotation;
	const FVector F = C.XAxis * 6.f;
	if( (F | Vel)<=-1.f ) return 2;
	FVector T = P->Location; T.Z += Stand;
	DS9LineCheckExtent( P->XLevel, Hit, P, T + F, T, TRACE_Movers | TRACE_Level, FVector( R, R, Arm + Hand ) );
	if( Hit.Time>=1.f || Hit.Item<0 || Hit.Normal.Z<=-0.1f || Hit.Normal.Z>=0.1f ) return 3;
	if( (C.XAxis | Hit.Normal)>=0.85f ) return 4;
	if( DS9CheckClimbing( P, Hit, F, 1, 0, 1, 1 ) )
	{
		P->Rotation = (-Hit.Normal).Rotation();
		if( DS9ChangePhysics( P, 14 ) ) return 0;
	}
	T += F * Hit.Time; T += Hit.Normal; T.Z -= Arm;
	const FLOAT r = DS9TestStepUp( P, Hit, (Arm + Hand) * 2.f, Stand, T, F * (R * (1.f / 6.f)), FVector( R, R, Hand ) );
	CV<FLOAT>( P, V->LedgeDepth ) = r * R;
	if( r * R<4.f || CV<FVector>( P, V->LedgeNormal ).Z<=0.9f || CV<INT>( P, V->LedgeItem )<0 ) return 5;
	const FVector N = Hit.Normal;
	T.Z = CV<FLOAT>( P, V->LedgeHeight ) - Stand - Arm;
	const FVector Box( R, R, P->CollisionHeight );
	DS9LineCheckExtent( P->XLevel, Hit, P, T, P->Location, TRACE_ProjTargets, Box );
	if( Hit.Time<1.f )
	{
		const FLOAT K = Hit.Time * 0.98f;
		const FLOAT X = (T.X - P->Location.X) * K + P->Location.X, Y = (T.Y - P->Location.Y) * K + P->Location.Y;
		if( (X - T.X) * (X - T.X) + (Y - T.Y) * (Y - T.Y)<16.f ) { T.X = X; T.Y = Y; DS9LineCheckExtent( P->XLevel, Hit, P, T, P->Location, TRACE_ProjTargets, Box ); }
	}
	if( Hit.Time<1.f ) return 6;
	{ FVector Top = T; if( !DS9TestForHangLedge( P, N, Top ) ) return 7; }
	if( !DS9HandHold( P, N, T ) ) return 8;
	const FRotator OldRot = P->Rotation;
	P->Rotation = (-N).Rotation();
	if( !DS9ChangePhysics( P, 15 ) ) { P->Rotation = OldRot; return 9; }
	const FVector Old = P->OldLocation;
	DS9FarMoveActor( P, T, 1, 1 );
	P->OldLocation = Old;
	if( Old!=P->Location ) CV<FVector>( P, V->LocationOffset ) += Old - P->Location;
	if( ClimbLog() ) fprintf( stderr, "DS9Climb: hang on a ledge at %.0f, depth %.1f\n", CV<FLOAT>( P, V->LedgeHeight ), r * R );
	return 0;
}
static UBOOL DS9FallHang( APawn* P, const FVector& Vel )
{
	const INT Why = DS9FallHangTry( P, Vel );
	// DS9_CLIMB_LOG=3: why not (1 arms not up, 2 moving away, 3 no wall ahead, 4 facing away, 5 no top in reach, 6 no room
	// there, 7 no ledge to hang on, 8 no hand holds, 9 refused)
	if( Why && ClimbLog()>2 ) fprintf( stderr, "DS9Hang: %.3f no (%d) at %.1f %.1f %.1f height %.1f\n", P->Level->TimeSeconds, Why, P->Location.X, P->Location.Y, P->Location.Z, P->CollisionHeight );
	return !Why;
}

// physHanging (0x1036f3f0): sideways (the script's PlayerHanging sets Acceleration) as far as the hands find a hold; the
// ledge gone: Falling
static void DS9PhysHangingOrig( APawn* P, FLOAT Dt )
{
	const FClimbVars* V = ClimbVars(); if( !V ) return;
	const FVector D = P->Acceleration * Dt;
	const FCoords C = GMath.UnitCoords / P->Rotation;
	const FVector W = FVector( -C.XAxis.X, -C.XAxis.Y, 0.f ).SafeNormal();
	FVector L = P->Location; FCheckResult Hit( 1.f );
	if( DS9TestForHangLedge( P, W, L ) )
	{
		DS9LineCheckExtent( P->XLevel, Hit, P, L + D, L, TRACE_Movers | TRACE_Level, FVector( P->CollisionRadius, P->CollisionRadius, CV<FLOAT>( P, V->HandCollisionHeight ) ) );
		const FVector Dm = D * Hit.Time;
		if( DS9HandHold( P, W, P->Location + Dm ) ) DS9MoveActor( P, Dm, P->Rotation, Hit );
	}
	else P->eventFalling();
	if( Dt>0.f ) P->Velocity = (P->Location - P->OldLocation) / Dt;
}

// physWalking's blocked move (0x1036c8b2..0x1036cabe): every move of its loop (three at most) that hits something asks
// TestForLedge with the rest of the move. A ledge: face it (the rotation stays when ChangePhysics refuses) and clamber; physWalking
// returns at once when ChangePhysics(13) or (14) is accepted. A step TestForLedge took (Out > 0; also after a refused clamber,
// whose Out it keeps): bStepped, the rest of the move shortened by Out, and on. Else a ladder: climb. Else (0) physWalking
// slides along the wall. Here 469e's walking calls this from the player's stepUp (DS9Walk.h), with the rest of the move and the
// hit; Delta and Hit become those of the move to slide (469e's stepUp without its step), when it returns 0.
static UBOOL DS9WalkBlocked( APawn* P, FVector& Delta, FCheckResult& Hit, INT Moves )
{
	for( ;; )
	{
		FLOAT Out;
		if( DS9TestForLedgeOrig( P, Hit, Delta, Out ) )
		{
			P->Rotation = (-Hit.Normal).Rotation();
			if( DS9ChangePhysics( P, 13 ) ) return 1;
		}
		if( P->bDeleteMe || P->Physics!=PHYS_Walking ) return 1;
		if( Out>0.f )
		{
			DS9SetStepped( P );
			Delta *= 1.f - Out;
			if( Abs( Delta.X )<0.0001f && Abs( Delta.Y )<0.0001f && Abs( Delta.Z )<0.0001f ) return 1;
			if( ++Moves>=3 ) return 1;
			DS9MoveActor( P, Delta, P->Rotation, Hit );
			if( P->bDeleteMe || P->Physics!=PHYS_Walking ) return 1;
			Delta *= 1.f - Hit.Time;
			if( Hit.Time>=1.f ) return 1;
			continue;
		}
		if( Hit.Item>=0 && DS9CheckClimbing( P, Hit, Delta, 1, 0, 1, 1 ) )
		{
			P->Rotation = (-Hit.Normal).Rotation();
			if( DS9ChangePhysics( P, 14 ) ) return 1;
		}
		return 0;
	}
}
