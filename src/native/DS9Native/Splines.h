/*=============================================================================
	Splines.h: CTVE_Spline.GetSplineData (native 833), the evaluation behind the game's
	cinematics (CTVE_Director cameras, CTVE_Spline movers). Included by DS9Native.cpp after the
	FDS9Coords helpers and C3DEval.h.

	A port of ACTVE_Spline::GetData (Engine.dll 0x103021f3) and the functions it calls:
	HermiteInterpolation (0x10304c41), ComputeRotation (0x103040de), C3DInterpolateRotationX
	(0x10304994). The chain (Next), tangents, lengths, durations and average speeds are stored
	in the maps (the editor computes them), so evaluating at a time needs nothing else.
	The spline's variables are game variables (relocated by DS9Layout): reached by name.
=============================================================================*/

struct FDS9SplineVars
{
	INT Pause, Speed, ExtraDuration, Flags, SmoothRotateMask, RollDegrees, LocalRotation, Interpolation, Focus, FocusOffset,
	    FocusActorTag, FocusFollowOffset, FollowLocal, FollowLocalMask, Next, Tangent, Length, Duration, AveSpeed, FocalActor;
	UBOOL Ok;
};
static FDS9SplineVars GSplineVars;
static INT DS9FieldOffset( UClass* C, const TCHAR* Name, DWORD* Mask=NULL )
{
	UProperty* P = FindField<UProperty>( C, Name );
	if( !P ) { GSplineVars.Ok = 0; return 0; }
	if( Mask ) *Mask = P->IsA( UBoolProperty::StaticClass() ) ? ((UBoolProperty*)P)->BitMask : 1;
	return P->Offset;
}
static const FDS9SplineVars& DS9Spline( UObject* S )
{
	static UClass* Done = NULL;
	if( Done && S && S->IsA( Done ) ) return GSplineVars;      // a live spline of that class: the class is alive and unchanged (no FindObject per call)
	UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Spline") );
	if( C && Done!=C )
	{
		FDS9SplineVars& V = GSplineVars; V.Ok = 1; DWORD M;
		V.Pause = DS9FieldOffset( C, TEXT("Pause") ); V.Speed = DS9FieldOffset( C, TEXT("Speed") ); V.ExtraDuration = DS9FieldOffset( C, TEXT("ExtraDuration") );
		V.Flags = DS9FieldOffset( C, TEXT("bSmoothRotate"), &M ); V.SmoothRotateMask = M;
		V.RollDegrees = DS9FieldOffset( C, TEXT("RollDegrees") ); V.LocalRotation = DS9FieldOffset( C, TEXT("LocalRotation") );
		V.Interpolation = DS9FieldOffset( C, TEXT("Interpolation") ); V.Focus = DS9FieldOffset( C, TEXT("Focus") );
		V.FocusOffset = DS9FieldOffset( C, TEXT("FocusOffset") ); V.FocusActorTag = DS9FieldOffset( C, TEXT("FocusActorTag") );
		V.FocusFollowOffset = DS9FieldOffset( C, TEXT("FocusFollowOffset") ); V.FollowLocal = DS9FieldOffset( C, TEXT("bFocusFollowLocal"), &M ); V.FollowLocalMask = M;
		V.Next = DS9FieldOffset( C, TEXT("Next") ); V.Tangent = DS9FieldOffset( C, TEXT("Tangent") ); V.Length = DS9FieldOffset( C, TEXT("Length") );
		V.Duration = DS9FieldOffset( C, TEXT("Duration") ); V.AveSpeed = DS9FieldOffset( C, TEXT("AveSpeed") ); V.FocalActor = DS9FieldOffset( C, TEXT("FocalActor") );
		Done = C;
		if( !V.Ok ) fprintf( stderr, "DS9Native: CTVE_Spline lacks a variable GetSplineData needs\n" );
	}
	return GSplineVars;
}
#define SPL_F(A,Field)   (*(FLOAT*)((BYTE*)(A) + GSplineVars.Field))
#define SPL_B(A,Field)   (*(BYTE*)((BYTE*)(A) + GSplineVars.Field))
#define SPL_V(A,Field)   (*(FVector*)((BYTE*)(A) + GSplineVars.Field))
#define SPL_R(A,Field)   (*(FRotator*)((BYTE*)(A) + GSplineVars.Field))
#define SPL_A(A,Field)   (*(AActor**)((BYTE*)(A) + GSplineVars.Field))
#define SPL_N(A,Field)   (*(FName*)((BYTE*)(A) + GSplineVars.Field))
enum { FOC_Spline, FOC_Direction, FOC_Actor, FOC_World, FOC_Orient, FOC_ActorFollow };

static void DS9Rotate( FDS9Coords& C, INT Pitch, INT Yaw, INT Roll )       // FCoords::operator*=( FRotator ): yaw, pitch, roll
{
	FLOAT S, Co;
	S = GMath.SinTab( Yaw ); Co = GMath.CosTab( Yaw );
	{ FDS9Coords T = { { 0, 0, 0 }, { Co, S, 0 }, { -S, Co, 0 }, { 0, 0, 1 } }; DS9Transform( C, T ); }
	S = GMath.SinTab( Pitch ); Co = GMath.CosTab( Pitch );
	{ FDS9Coords T = { { 0, 0, 0 }, { Co, 0, S }, { 0, 1, 0 }, { -S, 0, Co } }; DS9Transform( C, T ); }
	S = GMath.SinTab( Roll ); Co = GMath.CosTab( Roll );
	{ FDS9Coords T = { { 0, 0, 0 }, { 1, 0, 0 }, { 0, Co, -S }, { 0, S, Co } }; DS9Transform( C, T ); }
}
static FVector DS9AlongAxes( const FVector& V, const FDS9Coords& C )      // V.TransformVectorBy( C )
{
	return FVector( V.X*C.X[0] + V.Y*C.X[1] + V.Z*C.X[2], V.X*C.Y[0] + V.Y*C.Y[1] + V.Z*C.Y[2], V.X*C.Z[0] + V.Y*C.Z[1] + V.Z*C.Z[2] );
}
static FRotator DS9VectorRotation( const FVector& V )                     // FVector::Rotation
{
	return FRotator( (INT)(appAtan2( V.Z, appSqrt( V.X*V.X + V.Y*V.Y ) ) * 32768.f / PI), (INT)(appAtan2( V.Y, V.X ) * 32768.f / PI), 0 );
}
// HermiteInterpolation: cubic Hermite between P0 and P1 with tangents T0, T1; straight for Interpolation = INT_Linear.
static FVector DS9Hermite( AActor* S, FLOAT t, const FVector& P0, const FVector& P1, const FVector& T0, const FVector& T1 )
{
	if( SPL_B(S,Interpolation)==1 ) return P0 + (P1 - P0) * t;
	FLOAT t2 = t*t, t3 = t2*t;
	return P0 * ((t3 + t3) - t2*3.f + 1.f) + T0 * ((t3 - (t2 + t2)) + t) + T1 * (t3 - t2) + P1 * (t2*3.f - (t3 + t3));
}
static AActor* DS9FocalActor( AActor* S )        // the actor whose Tag is FocusActorTag (cached in FocalActor)
{
	AActor*& F = SPL_A(S,FocalActor); FName Tag = SPL_N(S,FocusActorTag);
	if( F && F->Tag==Tag && !F->bDeleteMe ) return F;
	F = NULL;
	if( S->XLevel ) for( INT i=0; i<S->XLevel->Actors.Num(); i++ ) { AActor* A = S->XLevel->Actors(i); if( A && A->Tag==Tag ) { F = A; break; } }
	return F;
}
static void DS9SplineEnds( AActor* S, FVector& P0, FVector& P1, FVector& T0, FVector& T1 )
{
	AActor* N = SPL_A(S,Next); P0 = S->Location; T0 = SPL_V(S,Tangent);
	P1 = N ? N->Location : P0; T1 = N ? SPL_V(N,Tangent) : T0;
}
// ComputeRotation( Alpha, Pos ): where a segment looks.
static FRotator DS9ComputeRotation( AActor* S, FLOAT Alpha, const FVector& Pos )
{
	FRotator R( 0, 0, 0 ); BYTE Focus = SPL_B(S,Focus); UBOOL Done = 0;
	if( Focus==FOC_Direction ) { R = S->Rotation; Done = 1; }
	else if( Focus==FOC_Actor || Focus==FOC_ActorFollow )
	{
		AActor* F = DS9FocalActor( S );
		if( F )
		{
			FDS9Coords C = DS9UnitCoords(); DS9Rotate( C, F->Rotation.Pitch, F->Rotation.Yaw, F->Rotation.Roll );
			R = DS9VectorRotation( DS9AlongAxes( SPL_V(S,FocusOffset), C ) + F->Location + F->PrePivot - Pos ); Done = 1;
		}
	}
	else if( Focus==FOC_World ) { R = DS9VectorRotation( SPL_V(S,FocusOffset) - Pos ); Done = 1; }
	else if( Focus==FOC_Orient ) { R = DS9VectorRotation( SPL_V(S,FocusOffset) ); Done = 1; }
	if( !Done )                                  // FOC_Spline (and a focal actor that is missing): along the curve
	{
		FVector P0, P1, T0, T1; DS9SplineEnds( S, P0, P1, T0, T1 );
		if( Alpha<0.5f ) R = DS9VectorRotation( DS9Hermite( S, Alpha + 0.01f, P0, P1, T0, T1 ) - Pos );
		else R = DS9VectorRotation( Pos - DS9Hermite( S, Alpha - 0.01f, P0, P1, T0, T1 ) );
	}
	AActor* N = SPL_A(S,Next); FLOAT Roll0 = SPL_F(S,RollDegrees);
	R.Roll = (INT)(((N ? SPL_F(N,RollDegrees) - Roll0 : 0.f) * Alpha + Roll0) * 182.04444885253906f + (FLOAT)R.Roll);
	return R;
}
// C3DInterpolateRotationX( Alpha, A, B ): the two rotations as quaternions, the game's slerp, back to a rotator.
static FRotator DS9InterpolateRotation( FLOAT Alpha, const FRotator& A, const FRotator& B )
{
	FDS9Coords Ca = DS9UnitCoords(), Cb = DS9UnitCoords(); DS9Unrotate( Ca, A.Pitch, A.Yaw, A.Roll ); DS9Unrotate( Cb, B.Pitch, B.Yaw, B.Roll );
	DOUBLE Ma[9], Mb[9], Qa[4], Qb[4], Q[4], M[9];
	for( INT i=0; i<3; i++ ) { Ma[0+i] = Ca.X[i]; Ma[3+i] = Ca.Y[i]; Ma[6+i] = Ca.Z[i]; Mb[0+i] = Cb.X[i]; Mb[3+i] = Cb.Y[i]; Mb[6+i] = Cb.Z[i]; }
	C3DMatrixQuat( Ma, Qa ); C3DMatrixQuat( Mb, Qb ); C3DSlerp( Qa, Qb, Alpha, Q ); C3DQuatMatrix( Q, M );
	FDS9Coords C = DS9UnitCoords(); for( INT i=0; i<3; i++ ) { C.X[i] = M[0+i]; C.Y[i] = M[3+i]; C.Z[i] = M[6+i]; }
	INT R[3]; DS9OrthoRotation( C, R ); return FRotator( R[0], R[1], R[2] );
}
// GetData( Time, out Spline, out Alpha, out Pos, out Rot ): returns whether the time is past the end of the chain.
static UBOOL DS9GetSplineData( AActor* Head, FLOAT Time, AActor*& Seg, FLOAT& Alpha, FVector& Pos, FRotator& Rot )
{
	const FDS9SplineVars& V = DS9Spline( Head ); if( !V.Ok ) return 1;
	AActor* S = Head; UBOOL Done = 1;
	if( SPL_A(S,Next) )
	{
		Done = 0;
		while( (Time -= SPL_F(S,Duration))>0.f && SPL_A(S,Next) ) { S = SPL_A(S,Next); if( S==Head ) Done = 1; }
		FLOAT Seg0 = SPL_F(S,Duration) - SPL_F(S,Pause), T = Seg0 + Time;
		if( T<=0.f ) Alpha = 0.f;
		else if( !SPL_A(S,Next) ) { Done = 1; Alpha = 0.f; }
		else if( SPL_F(S,AveSpeed)==0.f || SPL_F(S,AveSpeed)==SPL_F(S,Speed) ) Alpha = Clamp( T / Seg0, 0.f, 1.f );
		else
		{
			FLOAT Len = SPL_F(S,Length), Sp = SPL_F(S,Speed);
			FLOAT Dist = T*Sp + ((SPL_F(SPL_A(S,Next),Speed) - Sp) * SPL_F(S,AveSpeed) * T*T*0.5f) / Len;
			Alpha = Clamp( ((T / ((Dist/Len) * SPL_F(S,ExtraDuration) + T)) * Dist) / Len, 0.f, 1.f );
		}
	}
	if( SPL_B(S,Focus)==FOC_ActorFollow )
	{
		AActor* F = DS9FocalActor( S );
		if( !F ) Pos = S->Location;
		else
		{
			FDS9Coords C = DS9UnitCoords(); DS9Rotate( C, F->Rotation.Pitch, F->Rotation.Yaw, F->Rotation.Roll );
			FVector Follow = SPL_V(S,FocusFollowOffset);
			if( *(DWORD*)((BYTE*)S + V.FollowLocal) & V.FollowLocalMask ) Follow = DS9AlongAxes( Follow, C );
			Pos = DS9AlongAxes( SPL_V(S,FocusOffset), C ) + F->Location + Follow;
		}
	}
	else { FVector P0, P1, T0, T1; DS9SplineEnds( S, P0, P1, T0, T1 ); Pos = DS9Hermite( S, Alpha, P0, P1, T0, T1 ); }
	Rot = DS9ComputeRotation( S, Alpha, Pos );
	AActor* N = SPL_A(S,Next);
	if( N && (*(DWORD*)((BYTE*)N + V.Flags) & V.SmoothRotateMask)
	    && (SPL_B(S,Focus)!=FOC_Actor || SPL_B(N,Focus)!=FOC_Actor || SPL_A(S,FocalActor)!=SPL_A(N,FocalActor))
	    && (SPL_B(S,Focus)!=FOC_Spline || SPL_B(N,Focus)!=FOC_Spline) )
		Rot = DS9InterpolateRotation( Alpha, Rot, DS9ComputeRotation( N, 0.f, N->Location ) );
	Rot += SPL_R(Head,LocalRotation);
	Seg = S;
	return Done;
}

struct FDS9SplineNatives : public UObject
{
	// native(833) final function GetSplineData( float NewTime, out float TimeAlpha, out CTVE_Spline TimeSpline, out vector TimePos, out rotator TimeRot );
	void execGetSplineData( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(NewTime); P_GET_FLOAT_REF(Alpha); P_GET_OBJECT_REF(AActor,Seg); P_GET_VECTOR_REF(Pos); P_GET_ROTATOR_REF(Rot); P_FINISH;
		AActor* S = NULL; DS9GetSplineData( (AActor*)this, NewTime, S, *Alpha, *Pos, *Rot ); *Seg = S;
		// DS9_SPLINE_TRACE=<name>[,<name>...]: every evaluation of those splines (time, segment, alpha, position, rotation)
		static const char* Trace = getenv( "DS9_SPLINE_TRACE" );
		char Me[128]; snprintf( Me, sizeof Me, ",%s,", TCHAR_TO_ANSI( GetName() ) );
		char List[1024]; if( Trace ) snprintf( List, sizeof List, ",%s,", Trace );
		if( Trace && strstr( List, Me ) )
			fprintf( stderr, "DS9SplineTrace: %.3f %ls t %.3f seg %ls alpha %.3f pos %.1f %.1f %.1f rot %d %d %d\n", ((AActor*)this)->Level ? ((AActor*)this)->Level->TimeSeconds : -1.f,
				GetName(), NewTime, S ? S->GetName() : TEXT("none"), *Alpha, Pos->X, Pos->Y, Pos->Z, Rot->Pitch, Rot->Yaw, Rot->Roll );
	}
};
#define DS9_SPLINE_IMPLEMENTED(n,func) static BYTE GDS9Spline##n = GRegisterNative( n, (Native)&FDS9SplineNatives::func );
DS9_SPLINE_IMPLEMENTED(833,execGetSplineData)

// XLevel->SingleLineCheck( Hit, Source, End, Start, Flags ) with the engine's convention for the FVector Extent it takes by
// value (a pointer to a copy; see ModelPointRegion).
static UBOOL DS9LineCheck( ULevel* Level, FCheckResult& Hit, AActor* Source, const FVector& End, const FVector& Start, DWORD Flags )
{
	typedef UBOOL (ULevel::*FMember)( FCheckResult&, AActor*, const FVector&, const FVector&, DWORD, FVector, BYTE );
	typedef UBOOL (*FReal)( ULevel*, FCheckResult*, AActor*, const FVector*, const FVector*, DWORD, FVector*, BYTE );
	FMember M = &ULevel::SingleLineCheck; FVector Extent( 0, 0, 0 );
#if DS9_WIN
	return (Level->*M)( Hit, Source, End, Start, Flags, Extent, 0 );
#else
	return ((FReal)(*(void***)Level)[VSLOT(M)])( Level, &Hit, Source, &End, &Start, Flags, &Extent, 0 );
#endif
}

// Canvas.DrawScaledText (native 481). Original (UCanvas::execDrawScaledText 0x1030448f): DrawText with a scale, through the
// game's UCanvas::WrappedScaledPrint( Style, XL, YL, Font, Scale, Center, Text ); then CurX += XL, CurYL = max(CurYL, YL).
// 469e has no scaled print: words are wrapped at the clip width and each glyph is drawn from the font's pages with DrawTile,
// scaled (at scale 1 too: 469e's WrappedPrintf, used there before, put the LCARS menu labels at the left edge, not at CurX). The wrapping rule of the original's scaled print is not read yet.
struct FDS9Canvas : public UObject
{
	static UBOOL Glyph( UFont* F, TCHAR Ch, UTexture*& Tex, FFontCharacter*& C )
	{
		INT Code = (_WORD)Ch;
		if( F->IsRemapped ) { _WORD* R = F->CharRemap.Find( (_WORD)Ch ); Code = R ? *R : 0; }
		INT Page = F->CharactersPerPage>0 ? Code / F->CharactersPerPage : 0, Index = F->CharactersPerPage>0 ? Code % F->CharactersPerPage : Code;
		if( Page>=F->Pages.Num() || Index>=F->Pages(Page).Characters.Num() || !F->Pages(Page).Texture ) return 0;
		Tex = F->Pages(Page).Texture; C = &F->Pages(Page).Characters(Index); return 1;
	}
	static FLOAT Width( UFont* F, const TCHAR* S, INT N, FLOAT Scale )
	{
		FLOAT W = 0; UTexture* T; FFontCharacter* C;
		for( INT i=0; i<N; i++ ) if( Glyph( F, S[i], T, C ) ) W += C->USize * Scale;
		return W;
	}
	static void ScaledPrint( UCanvas* Cv, UFont* F, FLOAT Scale, UBOOL Center, const TCHAR* Text, INT& XL, INT& YL, UBOOL Draw )
	{
		UTexture* T; FFontCharacter* C; FLOAT LineH = 0;
		if( Glyph( F, 'A', T, C ) ) LineH = C->VSize * Scale;
		FLOAT Avail = Max( 1.f, Cv->ClipX - (Center ? 0.f : Cv->CurX) ), Y = 0, MaxW = 0;
		DWORD Flags = PF_NoSmooth | (Cv->Style==STY_Translucent ? PF_Translucent : (Cv->Style==STY_Modulated ? PF_Modulated : PF_Masked));
		const TCHAR* P = Text;
		while( *P )
		{
			// take words while they fit (a single word longer than the line is taken whole)
			const TCHAR* Start = P; const TCHAR* End = P; FLOAT W = 0;
			while( *End && *End!='\n' )
			{
				const TCHAR* WEnd = End; while( *WEnd==' ' ) WEnd++; while( *WEnd && *WEnd!=' ' && *WEnd!='\n' ) WEnd++;
				FLOAT NW = Width( F, Start, WEnd - Start, Scale );
				if( NW>Avail && End!=Start ) break;
				End = WEnd; W = NW;
			}
			if( Draw )
			{
				FLOAT X = Cv->OrgX + (Center ? (Cv->ClipX - W) * 0.5f : Cv->CurX), DY = Cv->OrgY + Cv->CurY + Y;
				for( const TCHAR* Q = Start; Q<End; Q++ )
					if( Glyph( F, *Q, T, C ) )
					{
						Cv->DrawTile( T, X, DY, C->USize*Scale, C->VSize*Scale, C->StartU, C->StartV, C->USize, C->VSize, NULL, Cv->Z, Cv->Color.Plane(), FPlane(0,0,0,0), Flags );
						X += C->USize * Scale;
					}
			}
			MaxW = Max( MaxW, W ); Y += LineH;
			P = End; if( *P=='\n' ) P++; while( *P==' ' ) P++;
		}
		XL = appRound( MaxW ); YL = appRound( Y );
	}
	// native(481) final function DrawScaledText( coerce string Text, float Scale );
	void execDrawScaledText( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Text); P_GET_FLOAT(Scale); P_FINISH;
		UCanvas* Cv = (UCanvas*)this; if( !Cv->Font ) return;
		INT XL = 0, YL = 0;
		if( Cv->Style!=STY_None )
		{
			ScaledPrint( Cv, Cv->Font, Scale, Cv->bCenter, *Text, XL, YL, 1 );     // also at scale 1: 469e's WrappedPrintf starts at the left edge
		}
		Cv->CurX += XL; Cv->CurYL = Max( Cv->CurYL, (FLOAT)YL );
	}
	// native(482) final function SetRenderFrame( int X, int Y, int Width, int Height, vector CamLocation, rotator CamRotation,
	//     optional int FOV, optional bool ClearZ );
	// Original (0x10302e3c thunk): the viewport actor's FovAngle = FOV (default 90; not restored: the HUD sets it back), the
	// scene frame's X,Y = Width,Height and XB,YB = X,Y, then FSceneNode::ComputeRenderCoords( CamLocation, CamRotation ), and
	// the render device's ClearZ( Frame ) unless ClearZ is false (default true). The HUD, the tricorder and the mug shots
	// then draw actors into that frame with Canvas.DrawActor.
	void execSetRenderFrame( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(X); P_GET_INT(Y); P_GET_INT(W); P_GET_INT(H); P_GET_VECTOR(Loc); P_GET_ROTATOR(Rot); P_GET_INT_OPTX(FOV,90); P_GET_UBOOL_OPTX(bClearZ,1); P_FINISH;
		UCanvas* Cv = (UCanvas*)this; FSceneNode* F = Cv->Frame; if( !F || !Cv->Viewport ) return;
		if( Cv->Viewport->Actor ) Cv->Viewport->Actor->FovAngle = (FLOAT)FOV;
		{ static INT L = -1; if( L<0 ) L = getenv( "DS9_PORTRAIT_LOG" ) ? 1 : 0; static INT n = 0; if( L && n++%200==0 ) fprintf( stderr, "DS9RenderFrame: %d %d %d x %d fov %d in %d x %d, at %.0f %.0f %.0f\n", X, Y, W, H, FOV, Cv->Viewport->SizeX, Cv->Viewport->SizeY, Loc.X, Loc.Y, Loc.Z ); }
		F->X = W; F->Y = H; F->XB = X; F->YB = Y;
		F->ComputeRenderCoords( Loc, Rot );
		if( bClearZ && Cv->Viewport->RenDev ) Cv->Viewport->RenDev->ClearZ( F );
	}
	// native(484) final function bool GetScreenCoords( vector Location, out int X, out int Y, out float Scale );
	// Original (0x10301479 thunk): Render->Project( Frame, Location, X, Y, &Scale ), X and Y truncated to int.
	void execGetScreenCoords( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Loc); P_GET_INT_REF(OutX); P_GET_INT_REF(OutY); P_GET_FLOAT_REF(OutScale); P_FINISH;
		UCanvas* Cv = (UCanvas*)this; FLOAT SX = 0.f, SY = 0.f; *(DWORD*)Result = 0;
		if( !Cv->Render || !Cv->Frame ) return;
		*(DWORD*)Result = Cv->Render->Project( Cv->Frame, Loc, SX, SY, OutScale ) ? 1 : 0;
		*OutX = (INT)SX; *OutY = (INT)SY;                                                      // ftol: truncation
	}
};
#define DS9_CANVAS_IMPLEMENTED(n,func) static BYTE GDS9Canvas##n = GRegisterNative( n, (Native)&FDS9Canvas::func );
DS9_CANVAS_IMPLEMENTED(481,execDrawScaledText)
DS9_CANVAS_IMPLEMENTED(482,execSetRenderFrame)
DS9_CANVAS_IMPLEMENTED(484,execGetScreenCoords)

// Small Actor natives that share these helpers.
struct FDS9SmallNatives : public UObject
{
	// native(460) final function float CheckFOV( vector Pos, rotator Rot, actor Target, float Radius, float CosFOV,
	//     out vector BestHitLocation, optional bool bCheckExtents, optional bool bCalcVisible, optional float LocationZAdjust,
	//     optional float HeightAdjust );
	// Original (0x103741b0): the target point (Location + LocationZAdjust up) must be nearer than Radius and inside the cone
	// (forward axis of Rot . direction > CosFOV); then line checks (TRACE_ProjTargets) from Pos: one at the point unless
	// bCalcVisible (or a target no taller than 10 without bCheckExtents), else a grid of 1 or 2 rows (taller than 10:
	// from +0.9 height down by 1.8 height) by 1 or 2 columns (bCheckExtents: +-0.9 CollisionRadius sideways); returns 1 on
	// the first hit, or with bCalcVisible the share of grid points that hit the target. BestHitLocation: the first point
	// that hit. The grid's second row starts where the original's does (it does not step back to the first column).
	void execCheckFOV( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Pos); P_GET_ROTATOR(Rot); P_GET_ACTOR(Target); P_GET_FLOAT(Radius); P_GET_FLOAT(CosFov); P_GET_VECTOR_REF(Best);
		P_GET_UBOOL_OPTX(Extents,0); P_GET_UBOOL_OPTX(CalcVisible,0); P_GET_FLOAT_OPTX(ZAdjust,0.f); P_GET_FLOAT_OPTX(HeightAdjust,0.f); P_FINISH;
		*(FLOAT*)Result = 0.f; AActor* This = (AActor*)this;
		if( !Target || !This->XLevel ) return;
		FVector P = Target->Location; P.Z += ZAdjust; FLOAT Height = HeightAdjust + Target->CollisionHeight;
		FVector D = P - Pos; FLOAT Dist = D.Size();
		if( Dist>=Radius || Dist<=0.f ) return;
		FDS9Coords C = DS9UnitCoords(); DS9Unrotate( C, Rot.Pitch, Rot.Yaw, Rot.Roll );
		if( (C.X[0]*D.X + C.X[1]*D.Y + C.X[2]*D.Z) / Dist <= CosFov ) return;
		if( !CalcVisible || (Height<=10.f && !Extents) )
		{
			FCheckResult Hit( 1.f ); DS9LineCheck( This->XLevel, Hit, This, P, Pos, 0x37 );
			if( Hit.Actor==Target ) { *Best = P; *(FLOAT*)Result = 1.f; return; }
			if( Height<=10.f && !Extents ) return;
		}
		INT Rows = 1, Cols = 1; FLOAT RowStep = 0.f; FVector Side( 0, 0, 0 );
		if( Height>10.f ) { Rows = 2; P.Z += 0.9f*Height; RowStep = 1.8f*Height; }
		if( Extents ) { Cols = 2; FLOAT R = Target->CollisionRadius; Side = FVector( C.X[1]*R, -C.X[0]*R, 0.f ) * 0.9f; P += Side; Side = Side * 2.f; }
		FLOAT Visible = 0.f; UBOOL Found = 0;
		for( INT r=0; r<Rows; r++ )
		{
			for( INT c=0; c<Cols; c++ )
			{
				FCheckResult Hit( 1.f ); DS9LineCheck( This->XLevel, Hit, This, P, Pos, 0x37 );
				if( Hit.Actor==Target )
				{
					if( !Found ) { Found = 1; *Best = P; }
					if( !CalcVisible ) { *(FLOAT*)Result = 1.f; return; }
					Visible += 1.f / (FLOAT)(Rows*Cols);
				}
				P -= Side;
			}
			P += Side; P.Z -= RowStep;
		}
		*(FLOAT*)Result = Visible;
	}
	// native(454) final function rotator InterpolateRotation( rotator A, rotator B, float Alpha );
	// Original (0x103765e0): the code of C3DInterpolateRotationX (both rotations as quaternions, the game's slerp).
	void execInterpolateRotation( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ROTATOR(A); P_GET_ROTATOR(B); P_GET_FLOAT(Alpha); P_FINISH;
		*(FRotator*)Result = DS9InterpolateRotation( Alpha, A, B );
	}
	// native(834) final function bool IsKeyDown( int Key );
	// Original (0x10377d20): Level.Player's viewport input, KeyDownTable[Key] (Key below 0 reads entry 0, above 254 entry 254).
	void execIsKeyDown( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Key); P_FINISH;
		static UObjectProperty* LevelPlayer = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) LevelPlayer = FindField<UObjectProperty>( ALevelInfo::StaticClass(), TEXT("Player") );
		AActor* This = (AActor*)this; APlayerPawn* P = This->Level && LevelPlayer ? *(APlayerPawn**)((BYTE*)This->Level + LevelPlayer->Offset) : NULL;
		UViewport* V = P && P->Player ? Cast<UViewport>( P->Player ) : NULL;
		*(DWORD*)Result = V && V->Input ? V->Input->KeyDown( Clamp( Key, 0, 254 ) ) : 0;
	}
	// native(858) final function int GetRendererFlags();   1 software renderer, 2 projected shadows, 4 decals
	// The original reads them from the render device. 469e's renderers draw neither of the game's projected shadows nor
	// its decals, so: none of the three.
	void execGetRendererFlags( FFrame& Stack, RESULT_DECL ) { P_FINISH; *(INT*)Result = 0; }
	// native(601) final function bool PointCheck( vector Pos, optional vector Extents );
	// Original (0x10301366): XLevel->Model->PointCheck( Hit, NULL, Pos, Extents, 0 ), its result returned as it is (1 = free).
	void execPointCheck( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Pos); P_GET_VECTOR_OPTX(Extents,FVector(0,0,0)); P_FINISH;
		AActor* This = (AActor*)this; *(DWORD*)Result = 1;
		if( !This->XLevel || !This->XLevel->Model ) return;
		typedef UBOOL (UPrimitive::*FMember)( FCheckResult&, AActor*, FVector, FVector, DWORD );
		typedef UBOOL (*FReal)( UPrimitive*, FCheckResult*, AActor*, FVector*, FVector*, DWORD );
		FMember M = &UPrimitive::PointCheck; FCheckResult Hit( 1.f ); FVector L = Pos, E = Extents;
#if DS9_WIN
		*(DWORD*)Result = (This->XLevel->Model->*M)( Hit, NULL, L, E, 0 );
#else
		*(DWORD*)Result = ((FReal)(*(void***)This->XLevel->Model)[VSLOT(M)])( This->XLevel->Model, &Hit, NULL, &L, &E, 0 );
#endif
	}
	// native(358) final iterator function TricorderActors( out actor Actor, float Radius, optional vector Loc );
	// Original (loop at 0x1037c0ec): every actor of the level that is a Decoration, CTVE_TricorderInfo, Pawn or Inventory and lies
	// within Radius + its CollisionRadius of Loc (default: this actor's Location), in actor-list order.
	void execTricorderActors( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR_REF(OutActor); P_GET_FLOAT(Radius); P_GET_VECTOR_OPTX(Loc,((AActor*)this)->Location); P_FINISH;
		AActor* This = (AActor*)this; INT i = 0;
		static UClass* Info = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) Info = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_TricorderInfo") );
		PRE_ITERATOR;
			*OutActor = NULL;
			while( This->XLevel && i<This->XLevel->Actors.Num() && *OutActor==NULL )
			{
				AActor* A = This->XLevel->Actors(i++);
				if( !A || !(A->IsA( ADecoration::StaticClass() ) || (Info && A->IsA( Info )) || A->IsA( APawn::StaticClass() ) || A->IsA( AInventory::StaticClass() )) ) continue;
				FLOAT R = Radius + A->CollisionRadius;
				if( (A->Location - Loc).SizeSquared() < R*R ) *OutActor = A;
			}
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
	// native(357) final iterator function RadiusVisiblePathNodes( class<actor> BaseClass, out actor Actor, float Radius, optional vector Loc );
	// Original (0x1037b3d0): of the first eight of GetClosestPathNodeList( Loc, Radius ) (DS9Native.cpp), those of BaseClass
	// whose listed distance is at most Radius and that a line from Loc to the node reaches (SingleLineCheck, TRACE_Movers|
	// TRACE_Level, no extent), in the list's order.
	void execRadiusVisiblePathNodes( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_FLOAT(Radius); P_GET_VECTOR_OPTX(Loc,((AActor*)this)->Location); P_FINISH;
		AActor* This = (AActor*)this; TArray<ANavigationPoint*> Near; TArray<FLOAT> Dist;
		if( DS9PathNodesOff() )
		{
			for( ANavigationPoint* N = This->Level ? This->Level->NavigationPointList : NULL; N; N = N->nextNavigationPoint )
			{
				FLOAT D = (N->Location - Loc).Size(); INT k = 0; while( k<Dist.Num() && Dist(k)<=D ) k++;
				if( k>=8 ) continue;
				Near.Insert( k ); Near(k) = N; Dist.Insert( k ); Dist(k) = D;
				if( Near.Num()>8 ) { Near.Remove( 8 ); Dist.Remove( 8 ); }
			}
		}
		TArray<FDS9PathNodeEntry>* L = !DS9PathNodesOff() && This->XLevel ? DS9ClosestPathNodeList( This->XLevel, Loc, Radius ) : NULL;
		INT i = 0;
		PRE_ITERATOR;
			*OutActor = NULL;
			const INT Count = L ? Min( L->Num(), 8 ) : Near.Num();
			while( i<Count && *OutActor==NULL )
			{
				ANavigationPoint* N = L ? (*L)(i).Node : Near(i); FLOAT D = L ? (*L)(i).Dist : Dist(i); i++;
				if( D>Radius || (BaseClass && !N->IsA( BaseClass )) || !This->XLevel ) continue;
				FCheckResult Hit( 1.f );
				if( DS9LineCheck( This->XLevel, Hit, This, N->Location, Loc, TRACE_Movers | TRACE_Level ) ) *OutActor = N;
			}
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
	// native(446) static final function float VSizeSquared( vector A );   native(453) final function float Power( float X, float Y );
	void execVSizeSquared( FFrame& Stack, RESULT_DECL ) { P_GET_VECTOR(A); P_FINISH; *(FLOAT*)Result = A.SizeSquared(); }
	void execPower( FFrame& Stack, RESULT_DECL ) { P_GET_FLOAT(X); P_GET_FLOAT(Y); P_FINISH; *(FLOAT*)Result = appPow( X, Y ); }
	// native(839) final function float GetAnimDuration( name SequenceName );   Original (AActor::execGetAnimDuration): the mesh's sequence
	// (UMesh::GetAnimSeq): frames / rate.
	void execGetAnimDuration( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Seq); P_FINISH; AActor* A = (AActor*)this; *(FLOAT*)Result = 0.f;
		UMesh* M = Cast<UMesh>( A->Mesh ); FMeshAnimSeq* S = M ? M->GetAnimSeq( Seq ) : NULL;
		if( S && S->Rate>0.f ) *(FLOAT*)Result = S->NumFrames / S->Rate;
	}
	// native(837) final function ClearLatentMovement();   (Pawn) Original (0x10356390): when the latent action is one of the
	// movement polls (501 to 582), it is cleared and Acceleration zeroed.
	void execClearLatentMovement( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH; AActor* A = (AActor*)this; FStateFrame* F = A->GetStateFrame();
		if( F && F->LatentAction>=501 && F->LatentAction<=582 ) { F->LatentAction = 0; A->Acceleration = FVector( 0, 0, 0 ); }
	}
	// native(857) final function actor SpawnUsingString( string ClassName, optional actor SpawnOwner, optional name SpawnTag,
	//     optional vector SpawnLocation, optional rotator SpawnRotation, optional actor SpawnTemplate );
	// Original (AActor::execSpawnUsingString): the class by name (StaticFindObject, else StaticLoadClass), then the level's SpawnActor with
	// the template; location and rotation default to the spawner's, as Spawn's do; the tag is set as Spawn sets it.
	void execSpawnUsingString( FFrame& Stack, RESULT_DECL )
	{
		AActor* This = (AActor*)this;
		P_GET_STR(ClassName); P_GET_ACTOR_OPTX(Owner,NULL); P_GET_NAME_OPTX(Tag,NAME_None); P_GET_VECTOR_OPTX(Loc,This->Location);
		P_GET_ROTATOR_OPTX(Rot,This->Rotation); P_GET_ACTOR_OPTX(Template,NULL); P_FINISH;
		*(AActor**)Result = NULL; if( !This->XLevel ) return;
		UClass* C = FindObject<UClass>( ANY_PACKAGE, *ClassName );
		if( !C ) C = UObject::StaticLoadClass( AActor::StaticClass(), NULL, *ClassName, NULL, LOAD_NoWarn | LOAD_Quiet, NULL );
		if( !C || !C->IsChildOf( AActor::StaticClass() ) ) return;
		typedef AActor* (ULevel::*FMember)( UClass*, FName, AActor*, APawn*, FVector, FRotator, AActor*, UBOOL, UBOOL );
		typedef AActor* (*FReal)( ULevel*, UClass*, FName, AActor*, APawn*, FVector*, FRotator, AActor*, UBOOL, UBOOL );   // FRotator by value (DS9Ghosts.h)
		FMember M = &ULevel::SpawnActor; FVector L = Loc; FRotator R = Rot;
#if DS9_WIN
		AActor* A = (This->XLevel->*M)( C, NAME_None, Owner, This->Instigator, L, R, Template, 0, 0 );
#else
		AActor* A = ((FReal)(*(void***)This->XLevel)[VSLOT(M)])( This->XLevel, C, NAME_None, Owner, This->Instigator, &L, R, Template, 0, 0 );
#endif
		if( A && Tag!=NAME_None ) A->Tag = Tag;
		*(AActor**)Result = A;
	}
	// native(836) final function UpdateMultiSkins();   Original (0x10377f50): MultiSkins[i] = Mesh.Textures[i] for the mesh's textures, at most 8.
	void execUpdateMultiSkins( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH; AActor* A = (AActor*)this; if( !A->Mesh ) return;
		for( INT i=0; i<A->Mesh->Textures.Num() && i<8; i++ ) A->MultiSkins[i] = A->Mesh->Textures(i);
	}
	// native(902) final function ScriptTick( float DeltaTime );   Original (0x103784c0): the actor's own Tick( DeltaTime, LEVELTICK_All )
	// (the HUD animates its mesh actors with it).
	void execScriptTick( FFrame& Stack, RESULT_DECL ) { P_GET_FLOAT(Dt); P_FINISH; ((AActor*)this)->Tick( Dt, LEVELTICK_All ); }
};
#define DS9_SMALL_IMPLEMENTED(n,func) static BYTE GDS9Small##n = GRegisterNative( n, (Native)&FDS9SmallNatives::func );
DS9_SMALL_IMPLEMENTED(454,execInterpolateRotation)
DS9_SMALL_IMPLEMENTED(834,execIsKeyDown)
DS9_SMALL_IMPLEMENTED(858,execGetRendererFlags)
DS9_SMALL_IMPLEMENTED(460,execCheckFOV)
DS9_SMALL_IMPLEMENTED(836,execUpdateMultiSkins)
DS9_SMALL_IMPLEMENTED(601,execPointCheck)
DS9_SMALL_IMPLEMENTED(357,execRadiusVisiblePathNodes)
DS9_SMALL_IMPLEMENTED(358,execTricorderActors)
DS9_SMALL_IMPLEMENTED(446,execVSizeSquared)
DS9_SMALL_IMPLEMENTED(453,execPower)
DS9_SMALL_IMPLEMENTED(839,execGetAnimDuration)
DS9_SMALL_IMPLEMENTED(837,execClearLatentMovement)
DS9_SMALL_IMPLEMENTED(857,execSpawnUsingString)
DS9_SMALL_IMPLEMENTED(902,execScriptTick)
