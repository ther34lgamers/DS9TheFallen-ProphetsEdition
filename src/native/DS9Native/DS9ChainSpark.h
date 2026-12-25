/*=============================================================================
	DS9ChainSpark.h: CTVE_ChainSpark (electric arcs) from the original Engine.dll.

	  native(911) ChainSparkTick( float DeltaTime )   ACTVE_ChainSpark::execChainSparkTick 0x1032f2c0
	  native(912) SpawnChain()                         ACTVE_ChainSpark::execSpawnChain 0x1032fba0
	  native(913) ForceUpdate()                        ACTVE_ChainSpark::execForceUpdate 0x1032f1f0
	  PHYS_Spark (21)                                  AActor::physSpark 0x1035f9b0
	with ACTVE_ChainSpark::Update 0x1032f910 and DetermineAlter 0x1032f700 (Generate 0x1032fd00 is
	SpawnChain's body for one segment; BezierPos 0x1032f5d0 is the curve physSpark inlines).

	An arc is NumSegments MultiMesh elements laid on a cubic Bezier from StartLoc: Update
	writes the curve into the head element (Location = StartPath, Velocity = FinishPath +
	FinishLoc - StartLoc, Acceleration = FinishLoc - StartLoc as the three control points
	relative to StartLoc in Vect2; Phase = Growth / (segments - 1) as the parameter step;
	bUse = bSinVariation with AxisScale = Alter and Angle = SinScale) and moves the actor to the
	middle of the arc. physSpark then places segment i at t = i x Phase (plus Alter x
	sin(SinScale t)), keeps that base point in Vect1, jitters it each tick by a random vector
	(SpikeMag, EndSpikeMag for the two end segments), turns it to face the previous segment and
	stretches it to reach it (AxisScale.X = the distance). Without a pending update only the
	jitter runs.
=============================================================================*/

struct FChainVars
{
	UClass* Class; UBOOL Ok;
	INT StartLoc, FinishLoc, StartPath, FinishPath, SpikeMag, EndSpikeMag, Update, Grows, GrowthRate, SinVariation, WaveLengths,
	    Amplitude, Fade, FadeSpeed, CycleFade, MinGlow, MaxGlow, SparkColor, NumSegments, P1, P3, Growth, Alter, SinScale, FadePlus,
	    TipLocation, Travels, StartVelocity, FinishVelocity;
	DWORD UpdateMask, GrowsMask, SinVariationMask, FadeMask, CycleFadeMask, FadePlusMask, TravelsMask;
};
static const FChainVars* ChainVars()
{
	static FChainVars C; static UBOOL Tried = 0;
	if( !Tried )
	{
		UClass* K = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_ChainSpark") ); if( !K ) return NULL;
		Tried = 1; C.Class = K; C.Ok = 1;
		struct L { static INT Off( FChainVars& C, UClass* K, const TCHAR* N, DWORD* Mask=NULL ) {
			UProperty* P = FindField<UProperty>( K, N ); if( !P ) { C.Ok = 0; fprintf( stderr, "DS9ChainSpark: no CTVE_ChainSpark.%ls\n", N ); return 0; }
			if( Mask ) *Mask = ((UBoolProperty*)P)->BitMask; return P->Offset; } };
		C.StartLoc = L::Off( C, K, TEXT("StartLoc") ); C.FinishLoc = L::Off( C, K, TEXT("FinishLoc") ); C.StartPath = L::Off( C, K, TEXT("StartPath") );
		C.FinishPath = L::Off( C, K, TEXT("FinishPath") ); C.SpikeMag = L::Off( C, K, TEXT("SpikeMag") ); C.EndSpikeMag = L::Off( C, K, TEXT("EndSpikeMag") );
		C.Update = L::Off( C, K, TEXT("bUpdate"), &C.UpdateMask ); C.Grows = L::Off( C, K, TEXT("bGrows"), &C.GrowsMask ); C.GrowthRate = L::Off( C, K, TEXT("GrowthRate") );
		C.SinVariation = L::Off( C, K, TEXT("bSinVariation"), &C.SinVariationMask ); C.WaveLengths = L::Off( C, K, TEXT("WaveLengths") );
		C.Amplitude = L::Off( C, K, TEXT("Amplitude") ); C.Fade = L::Off( C, K, TEXT("bFade"), &C.FadeMask ); C.FadeSpeed = L::Off( C, K, TEXT("FadeSpeed") );
		C.CycleFade = L::Off( C, K, TEXT("bCycleFade"), &C.CycleFadeMask ); C.MinGlow = L::Off( C, K, TEXT("MinGlow") ); C.MaxGlow = L::Off( C, K, TEXT("MaxGlow") );
		C.SparkColor = L::Off( C, K, TEXT("SparkColor") ); C.NumSegments = L::Off( C, K, TEXT("NumSegments") ); C.P1 = L::Off( C, K, TEXT("P1") ); C.P3 = L::Off( C, K, TEXT("P3") );
		C.Growth = L::Off( C, K, TEXT("Growth") ); C.Alter = L::Off( C, K, TEXT("Alter") ); C.SinScale = L::Off( C, K, TEXT("SinScale") );
		C.FadePlus = L::Off( C, K, TEXT("bFadePlus"), &C.FadePlusMask ); C.TipLocation = L::Off( C, K, TEXT("TipLocation") );
		C.Travels = L::Off( C, K, TEXT("bTravels"), &C.TravelsMask ); C.StartVelocity = L::Off( C, K, TEXT("StartVelocity") ); C.FinishVelocity = L::Off( C, K, TEXT("FinishVelocity") );
	}
	return C.Ok ? &C : NULL;
}
template<class T> static T& CField( void* Base, INT Offset ) { return *(T*)((BYTE*)Base + Offset); }
static UBOOL CBit( void* Base, INT Offset, DWORD Mask ) { return (CField<DWORD>( Base, Offset ) & Mask)!=0; }
static void CSetBit( void* Base, INT Offset, DWORD Mask, UBOOL On ) { DWORD& D = CField<DWORD>( Base, Offset ); D = On ? (D | Mask) : (D & ~Mask); }

// DetermineAlter: a random sideways direction of length Amplitude (in the plane across the P1->P3 chord) and SinScale.
static void DS9ChainDetermineAlter( const FChainVars* C, AActor* A )
{
	if( !CBit( A, C->SinVariation, C->SinVariationMask ) ) return;
	FVector D = CField<FVector>( A, C->P3 ) - CField<FVector>( A, C->P1 );
	FCoords K = GMath.UnitCoords; K /= DS9VectorRotation( D );
	FVector& Alter = CField<FVector>( A, C->Alter );
	FLOAT a = 2.f*appFrand() - 1.f; Alter = K.YAxis * a;
	FLOAT b = 2.f*appFrand() - 1.f; Alter += K.ZAxis * b;
	FLOAT S = (FLOAT)appSqrt( Alter.X*Alter.X + Alter.Y*Alter.Y + Alter.Z*Alter.Z );
	if( S>0.f ) Alter *= CField<FLOAT>( A, C->Amplitude ) / S;
	CField<FLOAT>( A, C->SinScale ) = (FLOAT)CField<INT>( A, C->WaveLengths ) * 6.28f;
}
// Update: the curve into the head element, then the actor to the middle of the arc.
static void DS9ChainUpdate( const FChainVars* C, AActor* A )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FVector S = CField<FVector>( A, C->StartLoc ), F = CField<FVector>( A, C->FinishLoc );
	MMField<FVector>( Head, V->Location ) = CField<FVector>( A, C->StartPath );
	MMField<FVector>( Head, V->Velocity ) = (CField<FVector>( A, C->FinishPath ) + F) - S;
	MMField<FVector>( Head, V->Acceleration ) = F - S;
	MMField<FLOAT>( Head, V->Phase ) = CField<FLOAT>( A, C->Growth ) / (FLOAT)(CField<INT>( A, C->NumSegments ) - 1);
	MMField<FVector>( Head, V->Vect2 ) = S;
	UBOOL Sin = CBit( A, C->SinVariation, C->SinVariationMask );
	MMField<DWORD>( Head, V->Use ) = (MMField<DWORD>( Head, V->Use ) & ~V->UseMask) | (Sin ? V->UseMask : 0);
	if( Sin )
	{
		DS9ChainDetermineAlter( C, A );
		MMField<FVector>( Head, V->ElAxisScale ) = CField<FVector>( A, C->Alter ); MMField<FLOAT>( Head, V->Angle ) = CField<FLOAT>( A, C->SinScale );
	}
	DS9FarMoveActor( A, (S + F) * 0.5f, 0, 0 );
}

// AActor::physSpark: lays out and jitters the segments (see the header).
static void DS9PhysSpark( AActor* A, FLOAT Dt )
{
	const FChainVars* C = ChainVars(); const FMMVars* V = MMVars();
	if( !C || !V || !A->IsA( C->Class ) ) return;
	UObject* Head = MMHead( V, A ); if( !Head ) return;
	INT Segments = (SWORD)CField<INT>( A, C->NumSegments ), Index = 0;
	UObject* Prev = NULL;
	UBOOL Update = CBit( A, C->Update, C->UpdateMask );
	FLOAT Step = 0.f, SinK = 0.f, t = 0.f; FVector P1, P2, P3, Base, Alter; UBOOL Sin = 0;
	if( Update )
	{
		CSetBit( A, C->Update, C->UpdateMask, 0 );
		Step = MMField<FLOAT>( Head, V->Phase ); SinK = MMField<FLOAT>( Head, V->Angle );
		P1 = MMField<FVector>( Head, V->Location ); P2 = MMField<FVector>( Head, V->Velocity ); P3 = MMField<FVector>( Head, V->Acceleration );
		Base = MMField<FVector>( Head, V->Vect2 ); Alter = MMField<FVector>( Head, V->ElAxisScale ); Sin = MMBit( Head, V->Use, V->UseMask );
	}
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); E = MMNext( V, E ) )
	{
		FVector& Pt = MMField<FVector>( E, V->Vect1 );
		if( Update )
		{
			FLOAT t2 = t * t, t3 = t2 * t, B1 = (t * 3.f - t2 * 6.f) + t3 * 3.f, B2 = t2 * 3.f - t3 * 3.f;
			Pt = P1 * B1 + P3 * t3 + P2 * B2 + Base;
			if( Sin ) { DOUBLE s = sin( (DOUBLE)SinK * t ); Pt.X += (FLOAT)(s * Alter.X); Pt.Y += (FLOAT)(s * Alter.Y); Pt.Z += (FLOAT)(s * Alter.Z); }
			t += Step;
		}
		MMField<FLOAT>( E, V->ScaleGlow ) = A->ScaleGlow;
		FLOAT Mag = (Index==0 || Index==Segments - 1) ? MMField<FLOAT>( E, V->Use2 ) : MMField<FLOAT>( E, V->Use1 );
		FVector& L = MMField<FVector>( E, V->Location ); L = Pt + DS9RandUnit() * Mag;
		if( Prev )
		{
			FVector D = MMField<FVector>( Prev, V->Location ) - L;
			MMField<FRotator>( E, V->Rotation ) = DS9VectorRotation( D );
			MMField<FVector>( E, V->ElAxisScale ).X = (FLOAT)appSqrt( (DOUBLE)D.X*D.X + (DOUBLE)D.Y*D.Y + (DOUBLE)D.Z*D.Z );
		}
		Index++; Prev = E;
	}
	if( Prev ) CField<FVector>( A, C->TipLocation ) = MMField<FVector>( Prev, V->Location );
}

class FDS9ChainNatives : public AActor
{
public:
	// native(911) final function ChainSparkTick( float deltaTime );
	void execChainSparkTick( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(Dt); P_FINISH;
		const FChainVars* C = ChainVars(); if( !C || !IsA( C->Class ) ) return;
		FLOAT& Growth = CField<FLOAT>( this, C->Growth );
		if( !CBit( this, C->Grows, C->GrowsMask ) ) Growth = 1.f;
		else
		{
			Growth += Dt * CField<FLOAT>( this, C->GrowthRate );
			if( Growth>1.f ) { Growth = 1.f; CSetBit( this, C->Grows, C->GrowsMask, 0 ); }
			CSetBit( this, C->Update, C->UpdateMask, 1 );
		}
		if( CBit( this, C->Travels, C->TravelsMask ) )
		{
			CField<FVector>( this, C->StartLoc ) += CField<FVector>( this, C->StartVelocity ) * Dt;
			CField<FVector>( this, C->FinishLoc ) += CField<FVector>( this, C->FinishVelocity ) * Dt;
			CSetBit( this, C->Update, C->UpdateMask, 1 );
		}
		FLOAT Speed = CField<FLOAT>( this, C->FadeSpeed );
		if( CBit( this, C->Fade, C->FadeMask ) )
		{
			ScaleGlow -= Dt * Speed;
			LightBrightness = (BYTE)(INT)(ScaleGlow * 100.f);
			if( ScaleGlow<0.f ) { XLevel->DestroyActor( this ); return; }
		}
		else if( CBit( this, C->CycleFade, C->CycleFadeMask ) )
		{
			if( !CBit( this, C->FadePlus, C->FadePlusMask ) )
			{
				ScaleGlow -= Dt * Speed;
				if( ScaleGlow<CField<FLOAT>( this, C->MinGlow ) ) { CSetBit( this, C->FadePlus, C->FadePlusMask, 1 ); ScaleGlow = CField<FLOAT>( this, C->MinGlow ); }
			}
			else
			{
				ScaleGlow += Dt * Speed;
				if( CField<FLOAT>( this, C->MaxGlow )<ScaleGlow ) { CSetBit( this, C->FadePlus, C->FadePlusMask, 0 ); ScaleGlow = CField<FLOAT>( this, C->MaxGlow ); }
			}
		}
		if( CBit( this, C->Update, C->UpdateMask ) ) DS9ChainUpdate( C, this );
	}
	// native(912) final function SpawnChain();   one segment per NumSegments (ACTVE_ChainSpark::Generate)
	void execSpawnChain( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		const FChainVars* C = ChainVars(); const FMMVars* V = MMVars(); if( !C || !V || !IsA( C->Class ) ) return;
		UObject* Head = MMHead( V, this ); if( !Head ) return;
		FVector AS = MMField<FVector>( this, V->AxisScale );
		for( INT i=0; i<CField<INT>( this, C->NumSegments ); i++ )
		{
			UObject* N = MMNativeCreate( V, Head, this );
			MMField<FLOAT>( N, V->Use1 ) = CField<FLOAT>( this, C->SpikeMag ); MMField<FLOAT>( N, V->Use2 ) = CField<FLOAT>( this, C->EndSpikeMag );
			MMField<FVector>( N, V->Vect1 ).Z = -1000000.f; MMField<FVector>( N, V->Vect2 ).Z = -1000000.f;
			MMField<FVector>( N, V->ElColorFilter ) = CField<FVector>( this, C->SparkColor ); MMField<INT>( N, V->Style ) = 3;
			MMField<FLOAT>( N, V->DrawScale ) = 1.f; MMField<FLOAT>( N, V->ScaleGlow ) = 1.f;
			MMField<FVector>( N, V->ElAxisScale ) = AS;
		}
	}
	// native(913) final function ForceUpdate();
	void execForceUpdate( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		const FChainVars* C = ChainVars(); if( C && IsA( C->Class ) ) DS9ChainUpdate( C, this );
	}
};
#define DS9_CHAIN_IMPLEMENTED(n,func) static BYTE GDS9Chain##n = GRegisterNative( n, (Native)&FDS9ChainNatives::func );
DS9_CHAIN_IMPLEMENTED(911,execChainSparkTick)
DS9_CHAIN_IMPLEMENTED(912,execSpawnChain)
DS9_CHAIN_IMPLEMENTED(913,execForceUpdate)
