/*=============================================================================
	DS9Weather.h: CTVE_Weather (rain, snow) from the original Engine.dll.

	  native(900) WeatherTick( float DeltaTime )   ACTVE_Weather::execWeatherTick 0x10349230
	  native(901) InitialSetUp()                    ACTVE_Weather::execInitialSetUp 0x103496e0
	  PHYS_Weather (18)                             AActor::physWeather 0x10360c10
	and the methods they call: Generate 0x10349910, CheckBlocks 0x10349e50, BlockSheltersPlayer
	0x1034a110, VerifyMMBlock 0x1034a360, VerifyMMRadius 0x1034aa70, InvertMMBlock 0x1034acf0,
	InvertMMRadius 0x1034ae30 (RandomWeatherZone 0x10349d70 is Generate's spawn point).

	The weather actor drops MultiMesh elements from above its SeedLocation (SpawnRange square,
	DropHeight + random DropHeightRange) with DropVelocity plus a random fall speed; an
	element lives until it reaches the actor's height. Weather blockers (Block[60], filled by
	the script from the map's blocker actors: Pos, Radius, Height, bCheck, bBox, X/Y/ZSize,
	SpawnRange) cut lifespans so drops end on roofs; CheckBlocks (every 0.4 s) lists the
	blockers near the seed (CheckBlock[], bCheckBlocks) and sets bPlayerSheltered.
	bInvertWeatherBlockers makes the blockers the only places it rains (an element is put
	inside a random listed blocker). The wind (DropVelocity) moves toward DestWind, which
	changes with probability WindActivity per tick.
	Unclear in the decompile, chosen here: in VerifyMMBlock the horizontal entry test after
	the "inside" case uses the element's offsets (the original's registers may hold the time
	there); the original divides by NumCheckBlocks without a zero check (guarded here).
=============================================================================*/

struct FWeatherVars
{
	UClass* Class; UBOOL Ok;
	INT Intensity, WindActivity, Chaos, Active, Size, SizeVariance, MaxScaleGlow, Invert, CheckBlock, NumCheckBlocks, NumBlocks, Block,
	    DestWind, SeedLocation, CheckBlocks, WaitCheckBlocks, MaxLateralMove, SpawnRange, DropHeight, CheckBlockRange, DropVelocity,
	    ShutDown, FallRate, FallRateVariance, CurrentRotation, MaxIntensity, DeltaIntensityRate, DropHeightRange, StartScaleGlow,
	    PlayerSheltered, DebugMode;
	DWORD ActiveMask, InvertMask, CheckBlocksMask, ShutDownMask, PlayerShelteredMask, DebugModeMask;
};
static const FWeatherVars* WeatherVars()
{
	static FWeatherVars W; static UBOOL Tried = 0;
	if( !Tried )
	{
		UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Weather") ); if( !C ) return NULL;
		Tried = 1; W.Class = C; W.Ok = 1;
		struct L { static INT Off( FWeatherVars& W, UClass* C, const TCHAR* N, DWORD* Mask=NULL ) {
			UProperty* P = FindField<UProperty>( C, N ); if( !P ) { W.Ok = 0; fprintf( stderr, "DS9Weather: no CTVE_Weather.%ls\n", N ); return 0; }
			if( Mask ) *Mask = ((UBoolProperty*)P)->BitMask; return P->Offset; } };
		W.Intensity = L::Off( W, C, TEXT("Intensity") ); W.WindActivity = L::Off( W, C, TEXT("WindActivity") ); W.Chaos = L::Off( W, C, TEXT("Chaos") );
		W.Active = L::Off( W, C, TEXT("bActive"), &W.ActiveMask ); W.Size = L::Off( W, C, TEXT("Size") ); W.SizeVariance = L::Off( W, C, TEXT("SizeVariance") );
		W.MaxScaleGlow = L::Off( W, C, TEXT("MaxScaleGlow") ); W.Invert = L::Off( W, C, TEXT("bInvertWeatherBlockers"), &W.InvertMask );
		W.CheckBlock = L::Off( W, C, TEXT("CheckBlock") ); W.NumCheckBlocks = L::Off( W, C, TEXT("NumCheckBlocks") ); W.NumBlocks = L::Off( W, C, TEXT("NumBlocks") );
		W.Block = L::Off( W, C, TEXT("Block") ); W.DestWind = L::Off( W, C, TEXT("DestWind") ); W.SeedLocation = L::Off( W, C, TEXT("SeedLocation") );
		W.CheckBlocks = L::Off( W, C, TEXT("bCheckBlocks"), &W.CheckBlocksMask ); W.WaitCheckBlocks = L::Off( W, C, TEXT("WaitCheckBlocks") );
		W.MaxLateralMove = L::Off( W, C, TEXT("MaxLateralMove") ); W.SpawnRange = L::Off( W, C, TEXT("SpawnRange") ); W.DropHeight = L::Off( W, C, TEXT("DropHeight") );
		W.CheckBlockRange = L::Off( W, C, TEXT("CheckBlockRange") ); W.DropVelocity = L::Off( W, C, TEXT("DropVelocity") );
		W.ShutDown = L::Off( W, C, TEXT("bShutDown"), &W.ShutDownMask ); W.FallRate = L::Off( W, C, TEXT("FallRate") ); W.FallRateVariance = L::Off( W, C, TEXT("FallRateVariance") );
		W.CurrentRotation = L::Off( W, C, TEXT("CurrentRotation") ); W.MaxIntensity = L::Off( W, C, TEXT("MaxIntensity") );
		W.DeltaIntensityRate = L::Off( W, C, TEXT("DeltaIntensityRate") ); W.DropHeightRange = L::Off( W, C, TEXT("DropHeightRange") );
		W.StartScaleGlow = L::Off( W, C, TEXT("StartScaleGlow") ); W.PlayerSheltered = L::Off( W, C, TEXT("bPlayerSheltered"), &W.PlayerShelteredMask );
		W.DebugMode = L::Off( W, C, TEXT("bDebugMode"), &W.DebugModeMask );
	}
	return W.Ok ? &W : NULL;
}
// WeatherBlockStruct (all 4-byte members, the same layout in both engines)
struct FWeatherBlock { FVector Pos; FLOAT Radius, Height; INT bCheck, bBox; FLOAT XSize, YSize, ZSize, SpawnRange; };
template<class T> static T& WField( void* Base, INT Offset ) { return *(T*)((BYTE*)Base + Offset); }
static UBOOL WBit( void* Base, INT Offset, DWORD Mask ) { return (WField<DWORD>( Base, Offset ) & Mask)!=0; }
static void WSetBit( void* Base, INT Offset, DWORD Mask, UBOOL On ) { DWORD& D = WField<DWORD>( Base, Offset ); D = On ? (D | Mask) : (D & ~Mask); }
static FWeatherBlock& WBlock( const FWeatherVars* W, AActor* A, INT i ) { return ((FWeatherBlock*)((BYTE*)A + W->Block))[i]; }
static INT& WCheckBlock( const FWeatherVars* W, AActor* A, INT i ) { return ((INT*)((BYTE*)A + W->CheckBlock))[i]; }

// ACTVE_Weather::BlockSheltersPlayer: is the weather actor (70 units above its location) under blocker i.
static UBOOL DS9WeatherShelters( const FWeatherVars* W, AActor* A, INT i )
{
	FWeatherBlock& B = WBlock( W, A, i );
	FLOAT Dx = A->Location.X - B.Pos.X, Dy = A->Location.Y - B.Pos.Y, Dz = A->Location.Z + 70.f - B.Pos.Z;
	if( !B.bBox ) return Dz<B.Height && appSqrt( Dx*Dx + Dy*Dy )<B.Radius;
	if( B.XSize==0.f ) return Dx<B.Radius && Dx>-B.Radius && Dy<B.Radius && Dy>-B.Radius && Dz<B.Height;
	return Dx<B.XSize*0.5f && Dx>B.XSize*-0.5f && Dy<B.YSize*0.5f && Dy>B.YSize*-0.5f && Dz<B.ZSize*0.5f;
}
// ACTVE_Weather::CheckBlocks: the blockers near the seed point, every 0.4 s.
static void DS9WeatherCheckBlocks( const FWeatherVars* W, AActor* A )
{
	WField<FLOAT>( A, W->SpawnRange ) = 1300.f; WField<FLOAT>( A, W->WaitCheckBlocks ) = 0.4f;
	WSetBit( A, W->CheckBlocks, W->CheckBlocksMask, 0 ); WSetBit( A, W->ShutDown, W->ShutDownMask, 0 );
	INT& NumCheck = WField<INT>( A, W->NumCheckBlocks ); NumCheck = 0;
	WSetBit( A, W->PlayerSheltered, W->PlayerShelteredMask, 0 );
	FVector Seed = WField<FVector>( A, W->SeedLocation ); FLOAT SR = WField<FLOAT>( A, W->SpawnRange ), Range = WField<FLOAT>( A, W->CheckBlockRange );
	INT Num = Min( WField<INT>( A, W->NumBlocks ), 60 );
	for( INT i=0; i<Num; i++ )
	{
		FWeatherBlock& B = WBlock( W, A, i );
		FLOAT Dx = Seed.X - B.Pos.X, Dy = Seed.Y - B.Pos.Y; DOUBLE D = appSqrt( Dx*Dx + Dy*Dy );
		B.bCheck = 0;
		UBOOL Near;
		if( B.bBox==0 || B.XSize==0.f )
			Near = D < (DOUBLE)Max( SR, B.SpawnRange ) * 0.5 + Range + B.Radius;
		else
		{
			FLOAT R = Max( SR, B.SpawnRange ) * 0.5f + Range;
			Near = Dx<B.XSize*0.5f + R && B.XSize*-0.5f - R<Dx && Dy<B.YSize*0.5f + R && B.YSize*-0.5f - R<Dy;
		}
		if( !Near || NumCheck>=60 ) continue;
		if( DS9WeatherShelters( W, A, i ) ) WSetBit( A, W->PlayerSheltered, W->PlayerShelteredMask, 1 );
		WCheckBlock( W, A, NumCheck ) = i; NumCheck++;
		WSetBit( A, W->CheckBlocks, W->CheckBlocksMask, 1 ); B.bCheck = 1;
	}
}
// VerifyMMRadius: a drop that would fall into round blocker i ends on top of it.
static void DS9WeatherVerifyRadius( const FWeatherVars* W, AActor* A, const FMMVars* V, UObject* E, INT i )
{
	FWeatherBlock& B = WBlock( W, A, i );
	FVector& L = MMField<FVector>( E, V->Location ); FVector Vel = MMField<FVector>( E, V->Velocity ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
	FLOAT Dx = L.X - B.Pos.X, Dy = L.Y - B.Pos.Y, Reach = WField<FLOAT>( A, W->MaxLateralMove ) * Life + B.Radius;
	FLOAT D = (FLOAT)appSqrt( Dx*Dx + Dy*Dy ), Top = B.Height + B.Pos.Z;
	if( D>=Reach ) return;
	if( B.Radius<=D )
	{
		FLOAT T = (D - B.Radius) / (FLOAT)appSqrt( Vel.X*Vel.X + Vel.Y*Vel.Y );
		if( !(T<Life) ) return;
		if( T * Vel.Z + L.Z<=Top ) { Life = T; return; }
		FLOAT T2 = -(L.Z - Top) / Vel.Z;
		if( T2<Life ) Life = T2;
		return;
	}
	if( L.Z<Top ) { Life = 0.0001f; return; }
	FLOAT T2 = -(L.Z - Top) / Vel.Z;
	FLOAT Px = T2 * Vel.X + L.X - B.Pos.X, Py = T2 * Vel.Y + L.Y - B.Pos.Y;
	if( appSqrt( Px*Px + Py*Py )<B.Radius && Life>T2 ) Life = T2;
}
// VerifyMMBlock: the same for a square (XSize 0: half size = Radius, top = Pos.Z + Height) or box blocker.
static void DS9WeatherVerifyBlock( const FWeatherVars* W, AActor* A, const FMMVars* V, UObject* E, INT i )
{
	FWeatherBlock& B = WBlock( W, A, i );
	FVector& L = MMField<FVector>( E, V->Location ); FVector Vel = MMField<FVector>( E, V->Velocity ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
	FLOAT Dx = L.X - B.Pos.X, Dy = L.Y - B.Pos.Y, M = WField<FLOAT>( A, W->MaxLateralMove ) * Life;
	UBOOL Square = B.XSize==0.f;
	FLOAT Hx = Square ? B.Radius : B.XSize * 0.5f, Hy = Square ? B.Radius : B.YSize * 0.5f;
	FLOAT Top = Square ? B.Height + B.Pos.Z : B.ZSize * 0.5f + B.Pos.Z;
	if( Dx>=Hx + M || Dx<=-(Hx + M) || Dy>=Hy + M || Dy<=-(Hy + M) ) return;
	if( Dx<Hx && -Hx<=Dx && Dy<Hy && -Hy<=Dy )
	{
		if( L.Z<Top ) { Life = 0.0001f; return; }
		FLOAT T = -(L.Z - Top) / Vel.Z;
		if( Square )
		{
			FLOAT Px = T * Vel.X + L.X - B.Pos.X, Py = T * Vel.Y + L.Y - B.Pos.Y;
			if( Px<Hx && Py<Hy && Px>-Hx && Py>-Hy && Life>T ) { Life = T; return; }
		}
		else if( T<Life ) { Life = T; return; }
	}
	FLOAT Tx = Dx>Hx ? -(Dx - Hx) / Vel.X : (Dx<-Hx ? (-Dx - Hx) / Vel.X : Life);
	FLOAT Ty = Dy>Hy ? -(Dy - Hy) / Vel.Y : (Dy<-Hy ? (-Dy - Hy) / Vel.Y : Life);
	FLOAT T;
	if( Tx<=0.f ) T = Ty>0.f ? Ty : Life;
	else T = (Ty>0.f && Ty<Tx) ? Ty : Tx;
	if( !(T<Life) ) return;
	if( T * Vel.Z + L.Z<=Top ) { Life = T; return; }
	FLOAT T2 = -(L.Z - Top) / Vel.Z;
	if( T2<Life ) Life = T2;
	if( Life<0.f ) Life = 1e-5f;
}
// InvertMMRadius / InvertMMBlock: with bInvertWeatherBlockers the drop starts inside blocker i and falls through it.
static void DS9WeatherInvert( const FWeatherVars* W, AActor* A, const FMMVars* V, UObject* E, INT i )
{
	FWeatherBlock& B = WBlock( W, A, i );
	FVector& L = MMField<FVector>( E, V->Location ); FVector& Vel = MMField<FVector>( E, V->Velocity ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
	if( !B.bBox )
	{
		FLOAT R = appFrand() * B.Radius;
		L = FVector( (2.f*appFrand() - 1.f) * B.Radius, 0.f, 0.f ); L.Y = (2.f*appFrand() - 1.f) * B.Radius;
		FLOAT S = L.Size(); if( S>0.f ) L *= R / S;
		L += B.Pos; Vel.X = 0.f; Vel.Y = 0.f; L.Z += B.Height;
		Life = ((B.Height + B.Height) * -1.f) / Vel.Z;
		return;
	}
	Vel.X = 0.f; Vel.Y = 0.f;
	FLOAT Fall;
	if( B.XSize==0.f ) { L.X = (2.f*appFrand() - 1.f) * B.Radius; L.Y = (2.f*appFrand() - 1.f) * B.Radius; L.Z = B.Height; Fall = B.Height * -2.f; }
	else { L.X = (2.f*appFrand() - 1.f) * B.XSize; L.Y = (2.f*appFrand() - 1.f) * B.YSize; L.Z = B.ZSize * 0.5f; Fall = -B.ZSize; }
	Life = Fall / Vel.Z;
	L += B.Pos;
}
// ACTVE_Weather::Generate: one drop.
static UObject* DS9WeatherGenerate( const FWeatherVars* W, AActor* A )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return NULL;
	UObject* N = MMNativeCreate( V, Head, A );
	MMField<FVector>( N, V->Acceleration ) = FVector( 0, 0, 0 );
	FVector Seed = WField<FVector>( A, W->SeedLocation ); FLOAT SR = WField<FLOAT>( A, W->SpawnRange );
	FVector& L = MMField<FVector>( N, V->Location );
	L.X = (appFrand() * SR - SR * 0.5f) + Seed.X; L.Y = (appFrand() * SR - SR * 0.5f) + Seed.Y;
	L.Z = appFrand() * WField<FLOAT>( A, W->DropHeightRange ) + WField<FLOAT>( A, W->DropHeight ) + Seed.Z;
	MMField<FLOAT>( N, V->DrawScale ) = appFrand() * WField<FLOAT>( A, W->SizeVariance ) + WField<FLOAT>( A, W->Size );
	FVector& Vel = MMField<FVector>( N, V->Velocity ); Vel = WField<FVector>( A, W->DropVelocity );
	MMField<FLOAT>( N, V->ScaleGlow ) = WField<FLOAT>( A, W->StartScaleGlow ); MMField<UTexture*>( N, V->Texture ) = A->Texture;
	Vel.Z += appFrand() * WField<FLOAT>( A, W->FallRateVariance );
	MMField<INT>( N, V->Style ) = A->Style;
	FLOAT& Life = MMField<FLOAT>( N, V->Lifespan ); Life = ((L.Z - A->Location.Z) * -1.f) / Vel.Z; if( Life<0.f ) Life = 0.0001f;
	INT NumCheck = WField<INT>( A, W->NumCheckBlocks );
	if( !WBit( A, W->Invert, W->InvertMask ) )
	{
		if( !WBit( A, W->CheckBlocks, W->CheckBlocksMask ) )
		{
			FLOAT X, Y, Z;
			do { X = 2.f*appFrand() - 1.f; Y = 2.f*appFrand() - 1.f; Z = 2.f*appFrand() - 1.f; } while( X*X + Y*Y + Z*Z>1.f );
			DOUBLE Inv = 1.0 / appSqrt( (DOUBLE)X*X + (DOUBLE)Y*Y + (DOUBLE)Z*Z );
			FLOAT F = WField<FLOAT>( A, W->FallRate ), C = WField<FLOAT>( A, W->Chaos );
			MMField<FVector>( N, V->Acceleration ) = FVector( (FLOAT)(Inv*X) * F * C, (FLOAT)(Inv*Y) * F * C, 0.f );
		}
		else for( INT k=0; k<NumCheck && k<60; k++ )
		{
			INT i = WCheckBlock( W, A, k ); if( i<0 || i>=60 || !WBlock( W, A, i ).bCheck ) continue;
			if( WBlock( W, A, i ).bBox ) DS9WeatherVerifyBlock( W, A, V, N, i ); else DS9WeatherVerifyRadius( W, A, V, N, i );
		}
	}
	else if( NumCheck>0 )
	{
		INT k = appRand() % NumCheck, i = WCheckBlock( W, A, k );
		if( i>=0 && i<60 && WBlock( W, A, i ).bCheck ) DS9WeatherInvert( W, A, V, N, i );
	}
	FRotator R = WField<FRotator>( A, W->CurrentRotation ); R.Roll = appRand() & 0xffff;
	MMField<FRotator>( N, V->Rotation ) = R;
	return N;
}

// AActor::physWeather: drops drift with a third of the wind (unless blockers are being checked), accelerate, move; the glow
// rises by dt up to MaxScaleGlow, below 0.5 s of life it is 2 x MaxScaleGlow x lifespan; lifespan.
static void DS9PhysWeather( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); const FWeatherVars* W = WeatherVars();
	FLOAT Max = 1.f, Wx = 0.f, Wy = 0.f;
	if( W && A->IsA( W->Class ) )
	{
		Max = WField<FLOAT>( A, W->MaxScaleGlow );
		if( !WBit( A, W->CheckBlocks, W->CheckBlocksMask ) ) { FVector D = WField<FVector>( A, W->DropVelocity ); Wy = D.Y * 0.33f; Wx = D.X * 0.33f; }
	}
	UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector Acc = MMField<FVector>( E, V->Acceleration );
		Vel.X += (Wx + Acc.X) * Dt; Vel.Y += (Wy + Acc.Y) * Dt; Vel.Z += (Acc.Z + 0.f) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		FLOAT Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT& G = MMField<FLOAT>( E, V->ScaleGlow );
		if( Life>=0.5f || Life<=0.f ) { if( G<Max ) G += Dt; }
		else G = Max * Life + Max * Life;
		E = MMLifeTick( V, E, Dt );
	}
}

class FDS9WeatherNatives : public AActor
{
public:
	// native(900) final function WeatherTick( float deltaTime );
	void execWeatherTick( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(Dt); P_FINISH;
		const FWeatherVars* W = WeatherVars(); if( !W || !IsA( W->Class ) ) return;
		FLOAT& I = WField<FLOAT>( this, W->Intensity ); FLOAT Max = WField<FLOAT>( this, W->MaxIntensity ), Rate = WField<FLOAT>( this, W->DeltaIntensityRate );
		if( !WBit( this, W->Active, W->ActiveMask ) ) { if( I>0.f ) I -= Dt * Rate; }
		else if( I!=Max ) I += Dt * Rate;                 // the original also raises it when it is above MaxIntensity
		if( I>1.f ) I = 1.f;
		if( !(I>0.f) ) { I = 0.f; WSetBit( this, W->ShutDown, W->ShutDownMask, 1 ); return; }
		FVector& Dest = WField<FVector>( this, W->DestWind ); FVector& Drop = WField<FVector>( this, W->DropVelocity );
		FLOAT Activity = WField<FLOAT>( this, W->WindActivity );
		if( appFrand()<Activity ) { Dest = DS9RandUnit() * WField<FLOAT>( this, W->MaxLateralMove ); Dest.Z = WField<FLOAT>( this, W->FallRate ); }
		FVector D = Dest - Drop; DOUBLE Dist = appSqrt( (DOUBLE)D.X*D.X + (DOUBLE)D.Y*D.Y + (DOUBLE)D.Z*D.Z );
		if( Dist>0.0 )
		{
			FLOAT Step = Activity * Dt * 2500.f; if( (FLOAT)Dist<Step ) Step = (FLOAT)Dist;
			Drop += D * (Step * (1.f / (FLOAT)Dist));
		}
		FLOAT& Wait = WField<FLOAT>( this, W->WaitCheckBlocks ); Wait -= Dt;
		if( Wait<=0.f ) DS9WeatherCheckBlocks( W, this );
		if( WBit( this, W->CheckBlocks, W->CheckBlocksMask ) || !WBit( this, W->Invert, W->InvertMask ) )
		{
			if( I>0.01f ) { INT N = (INT)(Dt / (1.f / (I * 2000.f))); for( INT k=0; k<N; k++ ) DS9WeatherGenerate( W, this ); }
		}
	}
	// native(901) final function InitialSetUp();
	void execInitialSetUp( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		const FWeatherVars* W = WeatherVars(); if( !W || !IsA( W->Class ) ) return;
		WField<FVector>( this, W->SeedLocation ) = Location;
		FLOAT I = WField<FLOAT>( this, W->Intensity ); INT N = (INT)(1.0 / (1.f / (I * 2000.f)));
		UBOOL Debug = WBit( this, W->DebugMode, W->DebugModeMask );
		if( Debug ) { WField<FLOAT>( this, W->MaxIntensity ) = 0.f; N = 4000; }
		FVector& Drop = WField<FVector>( this, W->DropVelocity ); Drop.X = 0.f; Drop.Y = 0.f;
		if( !WBit( this, W->CheckBlocks, W->CheckBlocksMask ) && WBit( this, W->Invert, W->InvertMask ) ) return;
		const FMMVars* V = MMVars(); if( !V ) return;
		for( ; N>0; N-- )                                   // a second of drops, spread over their fall
		{
			UObject* E = DS9WeatherGenerate( W, this ); if( !E ) return;
			FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT F = appFrand() * Life - 0.001f;
			if( !(F>0.f) ) continue;
			Life -= F; MMField<FVector>( E, V->Location ) += MMField<FVector>( E, V->Velocity ) * F;
			if( Debug ) { MMField<FVector>( E, V->Velocity ) = FVector( 0, 0, 0 ); MMField<FVector>( E, V->Acceleration ) = FVector( 0, 0, 0 ); Life = 500.f; }
		}
	}
};
#define DS9_WEATHER_IMPLEMENTED(n,func) static BYTE GDS9Weather##n = GRegisterNative( n, (Native)&FDS9WeatherNatives::func );
DS9_WEATHER_IMPLEMENTED(900,execWeatherTick)
DS9_WEATHER_IMPLEMENTED(901,execInitialSetUp)
