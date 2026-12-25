/*=============================================================================
	DS9Physics.h: the game's added physics modes (EPhysics 16 and up).

	The game moves its effects with physics modes of its own: AActor::performPhysics of the
	original (0x10358a90) switches on Physics through a table at 0x10358f90 and calls one
	exported function per mode (`AActor::physParticle` 0x1035d430, physSpark, physSteamJet,
	physEXP_*, ...). Most walk the actor's MultiMesh chain and move,
	fade, shrink and delete its elements. 469e knows none of these modes, so its
	performPhysics leaves such actors where they are.

	Here AActor::performPhysics is replaced in every vtable that holds it (Engine.so and this
	library; APawn has its own and is not touched): an actor in a mode implemented below runs
	that function and then 469e's performPhysics with Physics set to PHYS_None for the rest
	of the original's tail (pending touch; the original's rotation step only covers
	PHYS_Rotating, 23 and 24). Every other actor goes to 469e's function unchanged. Mode
	numbers from 13 on are the game's own (merged EPhysics, DECISIONS.md "Enums").
	Native 835 PerformPhysics (Actor.uc) is the original's execPerformPhysics (0x10441c80):
	performPhysics(DeltaTime) unless Physics is PHYS_None or Role is ROLE_AutonomousProxy.
=============================================================================*/

#if !defined(_WIN32)
#if !defined(__APPLE__)
#include <link.h>
#endif
#endif

enum { DS9PHYS_Particle = 16, DS9PHYS_Newtonian = 17, DS9PHYS_Weather = 18, DS9PHYS_Bubble = 19, DS9PHYS_PipePath = 20, DS9PHYS_Spark = 21, DS9PHYS_FanParticle = 22, DS9PHYS_RotatingYaw = 23, DS9PHYS_RotatingPitch = 24, DS9PHYS_SteamJet = 25, DS9PHYS_PlasmaThrower = 28, DS9PHYS_HotSpark = 26, DS9PHYS_EMPulseRifle = 29, DS9PHYS_EMPulseRifleQuad = 30, DS9PHYS_Disintigration = 31, DS9PHYS_SwarmObject = 33, DS9PHYS_WaterRing = 34, DS9PHYS_Smoke = 36, DS9PHYS_Lava = 37, DS9PHYS_GasCloudM4 = 38, DS9PHYS_BeamFadeTailCatchup = 40, DS9PHYS_BeamFadeTailStationary = 41, DS9PHYS_PlasmaJet = 42, DS9PHYS_EXP_Trail = 43, DS9PHYS_EXP_Core = 44, DS9PHYS_EXP_Ring = 45, DS9PHYS_EXP_Smoke = 46, DS9PHYS_EXP_Cinder = 47, DS9PHYS_EXP_Particle = 48, DS9PHYS_EXP_Column = 49, DS9PHYS_ExhaustJet = 27, DS9PHYS_Fire_Gas = 50, DS9PHYS_SpiralJet = 51, DS9PHYS_DisintigrationPhaser = 52, DS9PHYS_CTVE_Sparks = 53, DS9PHYS_FishInTank = 54 };

// UCTVE_DllObject::MarkDeleted (0x10303963): flag the element and move it to the end of its chain (the script's Delete).
static void MMMarkDeleted( const FMMVars* V, UObject* E )
{
	MMField<DWORD>( E, V->Deleted ) |= V->DeletedMask;
	UObject* Next = MMNext( V, E ); if( !Next ) return;
	UObject* Prev = MMField<UObject*>( E, V->Prev ); UObject* Head = MMField<UObject*>( E, V->Head );
	MMField<UObject*>( Prev, V->Next ) = Next; MMField<UObject*>( Next, V->Prev ) = Prev;
	UObject* Tail = MMField<UObject*>( Head, V->Tail );
	MMField<UObject*>( E, V->Next ) = NULL; MMField<UObject*>( E, V->Prev ) = Tail;
	MMField<UObject*>( Tail, V->Next ) = E; MMField<UObject*>( Head, V->Tail ) = E;
}

// The CTVE_Generator settings the particle modes read from the actor's Owner.
struct FGenVars { UClass* Class; INT SeedLocation, SpecialTexture, MMEvent; DWORD MMEventMask; INT NumAnimTextures, AnimTexture, MMEventLocation, Forces, WindForce, DeltaSize, DeltaSpeed, MaxScaleGlow, FadeSize, FadeGlow; DWORD FadeSizeMask, FadeGlowMask; UBOOL Ok; };
static const FGenVars* GenVars()
{
	static FGenVars G; static UBOOL Tried = 0;
	if( !Tried )
	{
		UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Generator") ); if( !C ) return NULL;
		Tried = 1; G.Class = C; G.Ok = 1;
		struct L { static INT Off( FGenVars& G, UClass* C, const TCHAR* N, DWORD* Mask=NULL ) {
			UProperty* P = FindField<UProperty>( C, N ); if( !P ) { G.Ok = 0; fprintf( stderr, "DS9Physics: no CTVE_Generator.%ls\n", N ); return 0; }
			if( Mask ) *Mask = ((UBoolProperty*)P)->BitMask; return P->Offset; } };
		G.MMEventLocation = L::Off( G, C, TEXT("MMEventLocation") );
		G.SeedLocation = L::Off( G, C, TEXT("SeedLocation") ); G.SpecialTexture = L::Off( G, C, TEXT("SpecialTexture") ); G.MMEvent = L::Off( G, C, TEXT("bMMEvent"), &G.MMEventMask );
		G.NumAnimTextures = L::Off( G, C, TEXT("NumAnimTextures") ); G.AnimTexture = L::Off( G, C, TEXT("AnimTexture") );
		G.Forces = L::Off( G, C, TEXT("Forces") ); G.WindForce = L::Off( G, C, TEXT("WindForce") ); G.DeltaSize = L::Off( G, C, TEXT("DeltaSize") );
		G.DeltaSpeed = L::Off( G, C, TEXT("DeltaSpeed") ); G.MaxScaleGlow = L::Off( G, C, TEXT("MaxScaleGlow") );
		G.FadeSize = L::Off( G, C, TEXT("bFadeSize"), &G.FadeSizeMask ); G.FadeGlow = L::Off( G, C, TEXT("bFadeGlow"), &G.FadeGlowMask );
	}
	return G.Ok ? &G : NULL;
}

// AActor::physParticle (0x1035d430). With a CTVE_Generator owner: force = Forces + WindForce, deceleration DeltaSpeed,
// growth DeltaSize per second, bFadeSize / bFadeGlow, MaxScaleGlow; without one: no force, no deceleration, no growth,
// both fades on, glow scale = the actor's ScaleGlow. Location is written directly, as the original does.
static void DS9PhysParticle( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); const FGenVars* G = GenVars();
	UBOOL FadeSize = 1, FadeGlow = 1; FVector Force( 0, 0, 0 ); FLOAT DeltaSize = 0.f, Decel = 0.f, GlowScale = A->ScaleGlow;
	if( G && A->Owner && A->Owner->IsA( G->Class ) )
	{
		AActor* O = A->Owner;
		FadeSize = MMBit( O, G->FadeSize, G->FadeSizeMask ); FadeGlow = MMBit( O, G->FadeGlow, G->FadeGlowMask );
		Force = MMField<FVector>( O, G->Forces ) + MMField<FVector>( O, G->WindForce );
		DeltaSize = MMField<FLOAT>( O, G->DeltaSize ); GlowScale = MMField<FLOAT>( O, G->MaxScaleGlow ); Decel = MMField<FLOAT>( O, G->DeltaSpeed );
	}
	UObject* Head = V ? MMHead( V, A ) : NULL;
	if( !Head )
	{
		FVector Accel = A->Acceleration; FLOAT Speed = A->Velocity.Size();
		if( Speed>0.f ) A->Velocity -= A->Velocity * (Decel / Speed * Dt);
		A->Velocity += (Accel + Force) * Dt;
		A->Location += A->Velocity * Dt;
		if( A->LifeSpan<1.f && A->LifeSpan>0.f )
		{
			FLOAT K = A->LifeSpan / (Dt + A->LifeSpan);
			if( FadeGlow ) A->ScaleGlow *= K;
			if( FadeSize ) A->DrawScale *= K;
		}
		return;
	}
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector Accel = MMField<FVector>( E, V->Acceleration );
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT& Scale = MMField<FLOAT>( E, V->DrawScale );
		FLOAT Speed = Vel.Size();
		if( Speed>0.f ) Vel -= Vel * (Decel / Speed * Dt);
		Vel += (Accel + Force) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		if( Life<1.f && Life>0.f )
		{
			if( FadeSize ) Scale *= Life / (Dt + Life);
			if( FadeGlow ) MMField<FLOAT>( E, V->ScaleGlow ) = GlowScale * Life;
		}
		Scale += DeltaSize * Dt; if( Scale<0.f ) Scale = 0.f;
		UObject* Next = MMNext( V, E );
		if( Life>0.f ) { Life -= Dt; if( Life<=0.f ) MMMarkDeleted( V, E ); }
		E = Next;
	}
}

// Engine calls with FVector/FRotator by value, in the engine's convention (pointers to copies).
static UBOOL DS9MoveActor( AActor* A, FVector Delta, FRotator Rot, FCheckResult& Hit )
{
	typedef UBOOL (ULevel::*FMember)( AActor*, FVector, FRotator, FCheckResult&, UBOOL, UBOOL, UBOOL, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, AActor*, FVector*, FRotator, FCheckResult*, UBOOL, UBOOL, UBOOL, UBOOL );   // FRotator by value (DS9Ghosts.h)
	FMember M = &ULevel::MoveActor;
#if DS9_WIN
	return (A->XLevel->*M)( A, Delta, Rot, Hit, 0, 0, 0, 0 );
#else
	return ((FReal)(*(void***)A->XLevel)[VSLOT(M)])( A->XLevel, A, &Delta, Rot, &Hit, 0, 0, 0, 0 );
#endif
}
static void DS9ProcessHitWall( AActor* A, FVector Normal, AActor* HitActor )
{
#if DS9_WIN
	A->processHitWall( Normal, HitActor );                // exported by Engine.dll, the same convention as the SDK's declaration
#else
	typedef void (*FReal)( AActor*, FVector*, AActor* );
	static FReal P = NULL; if( !P ) P = (FReal)dlsym( RTLD_DEFAULT, "_ZN6AActor14processHitWallE7FVectorPS_" );
	if( P ) P( A, &Normal, HitActor );
#endif
}
// AActor::TwoWallAdjust as in UT 432's public source (469e's inline copy adds a 0.002 push off the wall); the original's
// (0x10304e53) is assumed to be that one.
static void DS9TwoWallAdjust( const FVector& DesiredDir, FVector& Delta, const FVector& HitNormal, const FVector& OldHitNormal, FLOAT HitTime )
{
	if( (OldHitNormal | HitNormal) <= 0 )
	{
		FVector NewDir = (HitNormal ^ OldHitNormal).SafeNormal();
		Delta = (Delta | NewDir) * (1.f - HitTime) * NewDir;
		if( (DesiredDir | Delta) < 0 ) Delta = -1 * Delta;
	}
	else
	{
		Delta = (Delta - HitNormal * (Delta | HitNormal)) * (1.f - HitTime);
		if( (Delta | DesiredDir) <= 0 ) Delta = FVector( 0, 0, 0 );
	}
}

// AActor::physNewtonian (0x103591f0): a projectile move without acceleration, gravity or bounce: move by Velocity x dt,
// on a hit call HitWall (processHitWall) and slide along the wall, a second hit adjusts between the two walls. Velocity
// is never changed here. An actor that collides with the world and is outside it (zone 0) is destroyed, with the log
// line "%s flew out of the world!". The bDeleteMe checks between the steps are additions (HitWall may destroy the actor).
static void DS9PhysNewtonian( AActor* A, FLOAT Dt )
{
	if( A->bCollideWorld && A->Region.ZoneNumber==0 )
	{
		debugf( TEXT("%s flew out of the world!"), A->GetName() );
		A->XLevel->DestroyActor( A );
		return;
	}
	A->OldLocation = A->Location;
	FVector Delta = A->Velocity * Dt;
	FCheckResult Hit( 1.f );
	DS9MoveActor( A, Delta, A->Rotation, Hit );
	if( Hit.Time>=1.f || A->bDeleteMe ) return;
	FVector DesiredDir = Delta.SafeNormal();
	DS9ProcessHitWall( A, Hit.Normal, Hit.Actor );
	if( A->bDeleteMe ) return;
	FVector OldHitNormal = Hit.Normal;
	FVector Slide = (Delta - Hit.Normal * (Delta | Hit.Normal)) * (1.f - Hit.Time);
	if( (Slide | Delta) < 0.f ) return;
	DS9MoveActor( A, Slide, A->Rotation, Hit );
	if( Hit.Time>=1.f || A->bDeleteMe ) return;
	DS9ProcessHitWall( A, Hit.Normal, Hit.Actor );
	if( A->bDeleteMe ) return;
	DS9TwoWallAdjust( DesiredDir, Slide, Hit.Normal, OldHitNormal, Hit.Time );
	DS9MoveActor( A, Slide, A->Rotation, Hit );
}

// The CTVE_Generator owner of an actor, or NULL.
static AActor* DS9Generator( AActor* A, const FGenVars*& G )
{
	G = GenVars();
	return G && A->Owner && A->Owner->IsA( G->Class ) ? A->Owner : NULL;
}

// AActor::physSteamJet (0x1035e980), DS9_SteamJet's puffs; needs a CTVE_Generator owner and a MultiMesh list. Each element
// moves (Location += Velocity dt, then Velocity += Acceleration dt) and grows by DeltaSize dt. Jet phase (bUse off): the
// lifespan runs down; when it reaches 1 the element turns into a puff: lifespan 0.5, Acceleration = 30 x (MMEventLocation
// + a random unit vector), bUse on, and the element is processed again in the same tick (the original jumps back to the
// top of the loop with the same element). Puff phase: ScaleGlow = 2 x MaxScaleGlow x lifespan, deleted when it runs out.
static void DS9PhysSteamJet( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FLOAT MaxGlow = MMField<FLOAT>( O, G->MaxScaleGlow ), DeltaSize = MMField<FLOAT>( O, G->DeltaSize ); FVector Event = MMField<FVector>( O, G->MMEventLocation );
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		Vel += MMField<FVector>( E, V->Acceleration ) * Dt;
		MMField<FLOAT>( E, V->DrawScale ) += DeltaSize * Dt;
		if( !MMBit( E, V->Use, V->UseMask ) )
		{
			if( Life<=0.f ) { E = MMNext( V, E ); continue; }
			Life -= Dt;
			if( Life>1.f ) { E = MMNext( V, E ); continue; }
			FVector R;
			do { R.X = 2.f*appFrand() - 1.f; R.Y = 2.f*appFrand() - 1.f; R.Z = 2.f*appFrand() - 1.f; } while( R.SizeSquared()>1.f );
			R = R.UnsafeNormal();
			Life = 0.5f; MMField<FVector>( E, V->Acceleration ) = Event * 30.f + R * 30.f;
			MMField<DWORD>( E, V->Use ) |= V->UseMask;
			continue;                                     // the same element again
		}
		MMField<FLOAT>( E, V->ScaleGlow ) = MaxGlow * Life + MaxGlow * Life;
		UObject* Next = MMNext( V, E );
		if( Life>0.f ) { Life -= Dt; if( Life<=0.f ) MMMarkDeleted( V, E ); }
		E = Next;
	}
}

// The common end of an element's tick in these modes: count the lifespan down (if it runs) and delete at zero. Returns the
// element to continue with.
static UObject* MMLifeTick( const FMMVars* V, UObject* E, FLOAT Dt )
{
	FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); UObject* Next = MMNext( V, E );
	if( Life>0.f ) { Life -= Dt; if( Life<=0.f ) MMMarkDeleted( V, E ); }
	return Next;
}

// AActor::physExhaustJet (0x10359680). Per element: ColorFilter.Y follows ColorFilter.Z (Z grows by dt while Y <= Z, else
// Y drops by 8 dt), Location += Velocity dt, Velocity.Z -= dt x the ACTOR's Velocity.Z, Velocity += Acceleration dt,
// DrawScale += dt, ScaleGlow -= dt, lifespan.
static void DS9PhysExhaustJet( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& CF = MMField<FVector>( E, V->ElColorFilter ); FVector& Vel = MMField<FVector>( E, V->Velocity );
		if( CF.Y<=CF.Z ) { CF.Z += Dt; CF.Y = CF.Z; } else CF.Y -= Dt * 8.f;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		Vel.Z -= Dt * A->Velocity.Z;
		Vel += MMField<FVector>( E, V->Acceleration ) * Dt;
		MMField<FLOAT>( E, V->DrawScale ) += Dt; MMField<FLOAT>( E, V->ScaleGlow ) -= Dt;
		E = MMLifeTick( V, E, Dt );
	}
}

// AActor::physSpiralJet (0x1035ed10). The head element carries the jet: Velocity = axis, Phase = radius per unit of
// travel, Vect1/Vect2 = the two circle axes, Use1 = growth, Use2 = glow scale, Use3 = travel speed. Per element: Phase
// (distance travelled) += Use3 dt; Location = actor Location + axis x Phase + (Vect1 sin Angle + Vect2 cos Angle) x
// head Phase x Phase; Angle += 6.28 dt (wrapped once by 6.28); DrawScale += Use1 dt; ScaleGlow = Use2 x lifespan below 1.
static void DS9PhysSpiralJet( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FLOAT Grow = MMField<FLOAT>( Head, V->Use1 ), Glow = MMField<FLOAT>( Head, V->Use2 ), Speed = MMField<FLOAT>( Head, V->Use3 ), Radius = MMField<FLOAT>( Head, V->Phase );
	FVector Axis = MMField<FVector>( Head, V->Velocity ), V1 = MMField<FVector>( Head, V->Vect1 ), V2 = MMField<FVector>( Head, V->Vect2 );
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FLOAT& Dist = MMField<FLOAT>( E, V->Phase ); FLOAT& Angle = MMField<FLOAT>( E, V->Angle ); FVector& L = MMField<FVector>( E, V->Location );
		Dist += Speed * Dt;
		DOUBLE R = (DOUBLE)Dist * Radius, S = sin( (DOUBLE)Angle ), C = cos( (DOUBLE)Angle );
		L = A->Location + Axis * Dist;
		L.X += (FLOAT)(R * V1.X * S); L.Y += (FLOAT)(R * V1.Y * S); L.Z += (FLOAT)(R * V1.Z * S);
		L.X += (FLOAT)(R * V2.X * C); L.Y += (FLOAT)(R * V2.Y * C); L.Z += (FLOAT)(R * V2.Z * C);
		Angle += Dt * 6.28f; if( Angle>6.28f ) Angle -= 6.28f;
		MMField<FLOAT>( E, V->DrawScale ) += Grow * Dt;
		FLOAT Life = MMField<FLOAT>( E, V->Lifespan ); if( Life<1.f ) MMField<FLOAT>( E, V->ScaleGlow ) = Glow * Life;
		E = MMLifeTick( V, E, Dt );
	}
}

// UCTVE_DllObject::NativeCreate (0x10373bb0), called on the head: the script's Create for class CTVE_MultiMesh: reuse the
// last element if it is deleted (unlinked, fields kept), else a new CTVE_MultiMesh inside Outer (class defaults); then
// put it first in the chain. Fields are not initialised from the actor (unlike CTVE_MultiMesh.New).
static UObject* MMNativeCreate( const FMMVars* V, UObject* Head, UObject* Outer )
{
	UObject*& Tail = MMField<UObject*>( Head, V->Tail ); if( !Tail ) Tail = Head;
	UObject* N;
	if( MMBit( Tail, V->Deleted, V->DeletedMask ) )
	{
		N = Tail; UObject* P = MMField<UObject*>( N, V->Prev ); UObject* X = MMNext( V, N );
		MMField<UObject*>( P, V->Next ) = X;
		if( X ) MMField<UObject*>( X, V->Prev ) = P; else MMField<UObject*>( MMField<UObject*>( N, V->Head ), V->Tail ) = P;
	}
	else
	{
		static UClass* C = NULL; if( !C ) C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_MultiMesh") );
		N = UObject::StaticConstructObject( C, Outer );
	}
	MMField<UObject*>( N, V->Head ) = Head; MMField<UObject*>( N, V->Prev ) = Head;
	MMField<DWORD>( N, V->Deleted ) &= ~V->DeletedMask;
	UObject* First = MMNext( V, Head ); MMField<UObject*>( N, V->Next ) = First;
	if( First ) MMField<UObject*>( First, V->Prev ) = N; else Tail = N;
	MMField<UObject*>( Head, V->Next ) = N;
	return N;
}

// AActor::physCTVE_Sparks (0x1035f050), for CTVE_Sparks actors. Per element: move, accelerate; DrawScale = random x Phase
// (its size); jitter of up to 0.1 per axis; horizontal speed above 100 drops by 500 per second; ScaleGlow random while
// the lifespan is at least 0.5, then 2 x MaxScaleGlow x lifespan; lifespan runs down (deleted at zero). Elements without
// bUse leave a trail: when their Angle timer runs out a new element (NativeCreate) takes their place with a quarter of
// the size, 0.8 of their motion, MaxScaleGlow, style translucent, a random life up to 0.6 s and bUse; the spark's
// velocity is jittered by up to 15 per axis and the timer restarts at 0.01-0.03 s.
static void DS9PhysCTVESparks( AActor* A, FLOAT Dt )
{
	static UClass* SparksClass = NULL; static INT MaxGlowOff = -1;
	if( !SparksClass ) { SparksClass = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Sparks") ); UProperty* P = SparksClass ? FindField<UProperty>( SparksClass, TEXT("MaxScaleGlow") ) : NULL; MaxGlowOff = P ? P->Offset : -1; }
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL;
	if( !Head || !SparksClass || MaxGlowOff<0 || !A->IsA( SparksClass ) ) return;
	FLOAT MaxGlow = MMField<FLOAT>( A, MaxGlowOff );
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& L = MMField<FVector>( E, V->Location ); FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration );
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT Size = MMField<FLOAT>( E, V->Phase );
		L += Vel * Dt; Vel += Acc * Dt;
		MMField<FLOAT>( E, V->DrawScale ) = appFrand() * Size;
		L.X += (appFrand() - 0.5f) * 0.2f; L.Y += (appFrand() - 0.5f) * 0.2f; L.Z += (appFrand() - 0.5f) * 0.2f;
		FLOAT H = appSqrt( Vel.X*Vel.X + Vel.Y*Vel.Y );
		if( H>100.f ) { FLOAT N = Max( H - Dt * 500.f, 0.f ); Vel.X = (1.f / H) * Vel.X * N; Vel.Y = (1.f / H) * Vel.Y * N; }
		MMField<FLOAT>( E, V->ScaleGlow ) = Life>=0.5f ? appFrand() : 2.f * (MaxGlow * Life);
		Life -= Dt;
		UObject* Next = MMNext( V, E );
		if( Life<=0.f ) { MMMarkDeleted( V, E ); E = Next; continue; }
		FLOAT& Timer = MMField<FLOAT>( E, V->Angle ); Timer -= Dt;
		if( !MMBit( E, V->Use, V->UseMask ) && Timer<0.f )
		{
			UObject* N = MMNativeCreate( V, Head, A );
			MMField<FVector>( N, V->Location ) = L;
			MMField<FLOAT>( N, V->DrawScale ) = appFrand() * Size * 0.25f;
			MMField<FVector>( N, V->Velocity ) = Vel * 0.8f; MMField<FVector>( N, V->Acceleration ) = Acc * 0.8f;
			Vel.X += (appFrand() - 0.5f) * 30.f; Vel.Y += (appFrand() - 0.5f) * 30.f; Vel.Z += (appFrand() - 0.5f) * 30.f;
			MMField<FLOAT>( N, V->ScaleGlow ) = MaxGlow; MMField<INT>( N, V->Style ) = 3;
			MMField<FLOAT>( N, V->Lifespan ) = appFrand() * 0.6f;
			MMField<FVector>( N, V->ElColorFilter ) = MMField<FVector>( E, V->ElColorFilter ); MMField<UTexture*>( N, V->Texture ) = MMField<UTexture*>( E, V->Texture );
			MMField<DWORD>( N, V->Use ) |= V->UseMask;
			Timer = appFrand() * 0.02f + 0.01f;
		}
		E = Next;
	}
}

// AActor::physSwarmObject (0x1035cad0), needs a CTVE_Generator owner. Elements accelerate and move. With the owner's
// NumAnimTextures 0 they face their velocity; with N > 0 their Phase counts frames (+1 per tick) and picks
// AnimTexture[Phase] (wrapping at N; N = 8 is two loops of four: frames 0-3, or 4-7 for elements with bUse).
static void DS9PhysSwarmObject( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	INT N = MMField<INT>( O, G->NumAnimTextures );
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); E = MMNext( V, E ) )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity );
		Vel += MMField<FVector>( E, V->Acceleration ) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		if( N==0 ) { MMField<FRotator>( E, V->Rotation ) = DS9VectorRotation( Vel ); continue; }
		if( N<0 ) continue;
		FLOAT& Ph = MMField<FLOAT>( E, V->Phase ); Ph += 1.f;
		if( N==8 )
		{
			UBOOL Use = MMBit( E, V->Use, V->UseMask );
			if( Use ) { if( Ph>=8.f ) Ph = 4.f; }
			else if( Ph>=4.f ) Ph = 0.f;
		}
		else if( Ph>=(FLOAT)N ) Ph = 0.f;
		INT F = (INT)Ph; if( F<0 || F>7 ) continue;          // AnimTexture[8]
		MMField<UTexture*>( E, V->Texture ) = ((UTexture**)((BYTE*)O + G->AnimTexture))[F];
	}
}

// AActor::physFire_Gas (0x10359fa0): DS9_Fire's puffs (a DS9_FireParticle1 owned by the fire). The fire passes its settings
// in its own fields: DrawScale = FireParticleSize (S), ScaleGlow = FireFlyOutSpeed (F), ColorFilter = (smoke chance, log
// the count, 1 = normal / 0 = plasma colours); TweenRate, if not 0, caps the glow. Each element runs through stages
// (Angle = stage, Phase = time left in it, Use1 = growth, Use2 = glow rate, Vect1 = extra acceleration, Vect2 = colour
// rate): 0 ignition (0.2 s) -> 1 flame (0.3 s) -> 2 smoke (0.5 s, texture Tex[0]) or 5 shrinking flame -> 3 fade (0.5 s)
// -> 4 removal; a stage overrun by more than 0.15 s jumps to 4. Every tick: Velocity += (Acceleration x Use1 + Vect1) dt,
// Location += Velocity dt, DrawScale += Use1 dt, ColorFilter += Vect2 dt, ScaleGlow += Use2 dt (capped), lifespan.
static void DS9PhysFireGas( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; AActor* O = A->Owner; if( !Head || !O ) return;
	static INT TexOff = -2; if( TexOff==-2 ) { UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_EXP_Smoke") ); UProperty* P = C ? FindField<UProperty>( C, TEXT("Tex") ) : NULL; TexOff = P ? P->Offset : -1; }
	static UClass* Smoke = NULL; static ULevel* SmokeLevel = NULL;           // looked up once per level (it was once per actor and tick)
	if( SmokeLevel!=A->XLevel ) { SmokeLevel = A->XLevel; Smoke = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_EXP_Smoke") ); }
	UTexture* Tex = TexOff>=0 && Smoke && A->IsA( Smoke ) ? MMField<UTexture*>( A, TexOff ) : NULL;
	FLOAT S = O->DrawScale, F = O->ScaleGlow; FVector OCF = MMField<FVector>( O, V->ColorFilter ); UBOOL Normal = OCF.Z==1.f;
	INT Count = 0;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FLOAT& Ph = MMField<FLOAT>( E, V->Phase ); FLOAT& Stage = MMField<FLOAT>( E, V->Angle ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
		FLOAT& Grow = MMField<FLOAT>( E, V->Use1 ); FLOAT& GlowRate = MMField<FLOAT>( E, V->Use2 ); FLOAT& U3 = MMField<FLOAT>( E, V->Use3 );
		FVector& Acc2 = MMField<FVector>( E, V->Vect1 ); FVector& ColRate = MMField<FVector>( E, V->Vect2 ); FVector& CF = MMField<FVector>( E, V->ElColorFilter );
		Ph -= Dt; Life -= Dt;
		if( Ph<0.f )
		{
			if( Ph<-0.15f ) Stage = 4.f;
			switch( (INT)Stage )
			{
			case 0:
				CF = FVector( 1, 1, 1 ); MMField<FLOAT>( E, V->DrawScale ) = 0.f; Grow = S * 1.5f; MMField<FLOAT>( E, V->ScaleGlow ) = 0.f;
				MMField<DWORD>( E, V->Use ) |= V->UseMask; Ph = 0.2f; GlowRate = 4.f; U3 = 0.f; Acc2 = FVector( 0, 0, 300.f ) * F;
				ColRate = FVector( 0.f / Ph, 0.f / Ph, -1.f / Ph ); Stage = 1.f; break;
			case 1:
				Ph = 0.3f; GlowRate = 0.6666666f; Grow = S * 0.99999994f; U3 = F * 12.f; Acc2 = FVector( 0, 0, 0 ) * F; CF = FVector( 1, 1, 0 );
				ColRate = Normal ? FVector( 0.f / Ph, -0.6f / Ph, 0.f / Ph ) : FVector( -1.f / Ph, 0.f / Ph, 0.f / Ph );
				Stage = appFrand()<=OCF.X ? 2.f : 5.f; break;
			case 2:
				if( Tex ) MMField<UTexture*>( E, V->Texture ) = Tex;
				Ph = 0.5f; Grow = S * 0.8f; GlowRate = 0.f; Acc2 = FVector( 0, 0, 1.f ) * F; U3 = F * 9.f;
				if( Normal ) { CF = FVector( 1.f, 0.4f, 0.f ); ColRate = FVector( -0.7f / Ph, -0.1f / Ph, 0.3f / Ph ); }
				else { CF = FVector( 0.f, 1.f, 0.f ); ColRate = FVector( 0.5f / Ph, -0.5f / Ph, 0.5f / Ph ); }
				Stage = 3.f; break;
			case 3:
				GlowRate = -2.f; Ph = 0.5f; Acc2 = FVector( 0, 0, -100.f ) * F; Grow = S * 0.2f; U3 = F * -9.f;
				if( Normal ) { CF = FVector( 0.3f, 0.3f, 0.3f ); FLOAT R = 0.2f / Ph; ColRate = FVector( R, R, R ); }
				else { CF = FVector( 0.5f, 0.5f, 0.5f ); ColRate = FVector( 0, 0, 0 ); }
				Stage = 4.f; break;
			case 4:
				Ph = 10000.f; Life = 0.001f; Stage = 3.f; GlowRate = 0.f; MMField<FLOAT>( E, V->ScaleGlow ) = 0.f; MMField<FLOAT>( E, V->DrawScale ) = 0.0001f;
				MMField<DWORD>( E, V->Use ) &= ~V->UseMask; break;
			case 5:
				if( Tex ) MMField<UTexture*>( E, V->Texture ) = Tex;
				Ph = 0.5f; Grow = S * -2.96f; GlowRate = -2.f; U3 = F; Acc2 = FVector( 0, 0, 0 ) * F;
				CF = Normal ? FVector( 1.f, 0.4f, 0.f ) : FVector( 0.f, 1.f, 0.f ); ColRate = FVector( 0, 0, 0 );
				Stage = 4.f; break;
			}
		}
		FVector& Vel = MMField<FVector>( E, V->Velocity );
		Vel += (MMField<FVector>( E, V->Acceleration ) * Grow + Acc2) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		MMField<FLOAT>( E, V->DrawScale ) += Grow * Dt;
		CF += ColRate * Dt;
		FLOAT G = GlowRate * Dt + MMField<FLOAT>( E, V->ScaleGlow );
		MMField<FLOAT>( E, V->ScaleGlow ) = (O->TweenRate!=0.f && O->TweenRate<G) ? O->TweenRate : G;
		Count++;
		UObject* Next = MMNext( V, E );
		if( Life<=0.f ) MMMarkDeleted( V, E );
		E = Next;
	}
	if( OCF.Y==1.f ) debugf( TEXT("Number of Fire Particle in a Fire :%d"), Count );
}

// AActor::physSmoke (0x1035cf30): elements accelerate by Acceleration + the generator's Forces + WindForce (if the owner
// is a CTVE_Generator), move, and with bFadeGlow (on without a generator) take ScaleGlow = lifespan below 1; lifespan.
static void DS9PhysSmoke( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	UBOOL Fade = 1; FVector Force( 0, 0, 0 );
	if( O ) { Fade = MMBit( O, G->FadeGlow, G->FadeGlowMask ); Force = MMField<FVector>( O, G->Forces ) + MMField<FVector>( O, G->WindForce ); }
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FLOAT Life = MMField<FLOAT>( E, V->Lifespan );
		Vel += (MMField<FVector>( E, V->Acceleration ) + Force) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		if( Life<1.f && Life>0.f && Fade ) MMField<FLOAT>( E, V->ScaleGlow ) = Life;
		E = MMLifeTick( V, E, Dt );
	}
}
// AActor::physDisintigrationPhaser (0x10359e70): elements sink 30 units and lose 0.5 glow per second; lifespan.
static void DS9PhysDisintigrationPhaser( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		MMField<FVector>( E, V->Location ).Z -= Dt * 30.f; MMField<FLOAT>( E, V->ScaleGlow ) -= Dt * 0.5f;
		E = MMLifeTick( V, E, Dt );
	}
}

// The other end-of-tick lifespan rule: the lifespan always runs down and the element is deleted when it is not above 0
// (also elements that started at 0).
static UObject* MMLifeTickAlways( const FMMVars* V, UObject* E, FLOAT Dt )
{
	FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); UObject* Next = MMNext( V, E );
	Life -= Dt; if( !(Life>0.f) ) MMMarkDeleted( V, E );
	return Next;
}
// AActor::physWaterRing (0x1035e440): move; ScaleGlow drops by Phase, DrawScale grows by Angle per second; deleted when the
// glow goes below 0 (the lifespan is not used).
static void DS9PhysWaterRing( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		MMField<FVector>( E, V->Location ) += MMField<FVector>( E, V->Velocity ) * Dt;
		FLOAT& G = MMField<FLOAT>( E, V->ScaleGlow ); G -= Dt * MMField<FLOAT>( E, V->Phase );
		MMField<FLOAT>( E, V->DrawScale ) += Dt * MMField<FLOAT>( E, V->Angle );
		UObject* Next = MMNext( V, E ); if( G<0.f ) MMMarkDeleted( V, E ); E = Next;
	}
}
// AActor::physPipePath (0x103603d0): only with a CTVE_Generator Owner. Each element is pulled towards the point in its
// Acceleration (D = Acceleration - Location, Velocity += D x dt) or pushed from it (Velocity -= D x dt) by its remaining
// lifespan after this tick's countdown: pulled below 1.5 s, pushed 1.5..2, pulled 2..3.5, pushed 3.5..4, pulled from 4
// on. Then Velocity -= Velocity x dt (damping) and Location += Velocity x dt. ScaleGlow = lifespan, fading in over the
// first second when the lifespan is above 4 (1 - (lifespan - 4)). At 0 the element starts again (never deleted):
// Location = Vect1, Velocity = Vect2, lifespan = Use1. The walk stops at the first deleted element.
static void DS9PhysPipePath( AActor* A, FLOAT Dt )
{
	const FGenVars* G = GenVars(); if( !G || !A->Owner || !A->Owner->IsA( G->Class ) ) return;
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); E = MMNext( V, E ) )
	{
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); Life -= Dt;
		FVector& Loc = MMField<FVector>( E, V->Location ); FVector& Vel = MMField<FVector>( E, V->Velocity );
		FVector D = MMField<FVector>( E, V->Acceleration ) - Loc;
		UBOOL Push = (Life>=1.5f && Life<2.f) || (Life>=3.5f && Life<4.f);
		if( Push ) Vel -= D * Dt; else Vel += D * Dt;
		Vel -= Vel * Dt;
		Loc += Vel * Dt;
		FLOAT& Glow = MMField<FLOAT>( E, V->ScaleGlow ); Glow = Life;
		if( Life>4.f ) Glow = 1.f - (Life - 4.f);
		if( Life<=0.f )
		{
			Loc = MMField<FVector>( E, V->Vect1 ); Vel = MMField<FVector>( E, V->Vect2 ); Life = MMField<FLOAT>( E, V->Use1 );
		}
	}
}
// AActor::physGasCloudM4 (0x1035dff0), physBeamFadeTailCatchup (0x1035e160), physBeamFadeTailStationary (0x1035e2d0): the
// same code. No movement. A running lifespan counts down; the element goes when the lifespan, its ScaleGlow or its
// DrawScale is not above 0; below 1 s of life both fade by 0.2 per second. While the lifespan is still 1 or more the
// original jumps back to the top of the loop with the same element, so a long lifespan is cut to just under 1 in the
// first tick (kept: it is what the game shows).
static void DS9PhysFadeOut( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT& G = MMField<FLOAT>( E, V->ScaleGlow ); FLOAT& S = MMField<FLOAT>( E, V->DrawScale );
		UObject* Next = MMNext( V, E );
		if( Life<=0.f ) { E = Next; continue; }
		UBOOL Gone = 0;
		do { Life -= Dt; if( Life<=0.f || G<=0.f || S<=0.f ) { Gone = 1; break; } } while( Life>=1.f && Dt>0.f );
		if( Gone ) { MMMarkDeleted( V, E ); E = Next; continue; }
		if( Life<1.f ) { G -= Dt * 0.2f; S -= Dt * 0.2f; }
		E = Next;
	}
}
// AActor::physPlasmaJet (0x1035a9c0): accelerate, move, ScaleGlow = lifespan, ColorFilter X and Z random each tick (Y
// kept), lifespan always runs down.
static void DS9PhysPlasmaJet( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); Vel += MMField<FVector>( E, V->Acceleration ) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		MMField<FLOAT>( E, V->ScaleGlow ) = MMField<FLOAT>( E, V->Lifespan );
		FVector& CF = MMField<FVector>( E, V->ElColorFilter ); CF.X = appFrand(); CF.Z = appFrand();
		E = MMLifeTickAlways( V, E, Dt );
	}
}
// AActor::physEXP_Core (0x1035bde0) and physEXP_Ring (0x1035ab40): accelerate, move, lifespan always runs down.
static void DS9PhysMoveAndExpire( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); Vel += MMField<FVector>( E, V->Acceleration ) * Dt;
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		E = MMLifeTickAlways( V, E, Dt );
	}
}

// AActor::physLava (0x1035d1d0), needs a CTVE_Generator owner: elements accelerate and move; one that sinks below the
// owner's height stops there (motion cleared, bUse set) and then shrinks by 0.2 per second until it is gone.
static void DS9PhysLava( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FLOAT Floor = O->Location.Z;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration ); FVector& L = MMField<FVector>( E, V->Location );
		Vel += Acc * Dt; L += Vel * Dt;
		if( L.Z<Floor ) { Vel = FVector( 0, 0, 0 ); Acc = FVector( 0, 0, 0 ); L.Z = Floor; MMField<DWORD>( E, V->Use ) |= V->UseMask; }
		UObject* Next = MMNext( V, E );
		if( MMBit( E, V->Use, V->UseMask ) ) { FLOAT& S = MMField<FLOAT>( E, V->DrawScale ); S -= Dt * 0.2f; if( !(S>0.f) ) MMMarkDeleted( V, E ); }
		E = Next;
	}
}
// AActor::physEMPulseRifle (0x1035c900) / physEMPulseRifleQuad (0x1035c770), need an owner: elements with a running
// lifespan glow up by 8 per second (to 1) while it is at least 0.5, then fade by 2 per second (to 0); the plain one also
// grows by (min(actor's Acceleration.Z, 1) + 0.5) per second (the field the original reads). Deleted when the lifespan
// runs out.
static void DS9PhysEMPulse( AActor* A, FLOAT Dt, UBOOL Grow )
{
	const FMMVars* V = MMVars(); UObject* Head = V && A->Owner ? MMHead( V, A ) : NULL; if( !Head ) return;
	FLOAT K = Min( A->Acceleration.Z, 1.f );
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT& G = MMField<FLOAT>( E, V->ScaleGlow ); UObject* Next = MMNext( V, E );
		if( !(Life>0.f) ) { E = Next; continue; }
		if( Life>=0.5f ) { G += Dt * 8.f; if( G>1.f ) G = 1.f; } else { G -= Dt + Dt; if( G<0.f ) G = 0.f; }
		if( Grow ) MMField<FLOAT>( E, V->DrawScale ) += (K + 0.5f) * Dt;
		Life -= Dt; if( !(Life>0.f) ) MMMarkDeleted( V, E );
		E = Next;
	}
}
static void DS9PhysEMPulseRifle( AActor* A, FLOAT Dt ) { DS9PhysEMPulse( A, Dt, 1 ); }
static void DS9PhysEMPulseRifleQuad( AActor* A, FLOAT Dt ) { DS9PhysEMPulse( A, Dt, 0 ); }
// The CTVE_EXP_Smoke texture choice shared by EXP_Smoke, EXP_Column and EXP_Trail: translucent actor -> a random
// TranslucentTex[0..3]; lifespan 2 or more -> a random Tex[0..3]; else FadeTex[14 - 7 x lifespan] (clamped to 0..13).
static void DS9EXPTexture( const FMMVars* V, AActor* A, UObject* E )
{
	static UClass* C = NULL; static INT Tex = -1, Fade = -1, Trans = -1;
	if( !C ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_EXP_Smoke") ); UProperty* P;
		if( C && (P = FindField<UProperty>( C, TEXT("Tex") ))!=NULL ) Tex = P->Offset;
		if( C && (P = FindField<UProperty>( C, TEXT("FadeTex") ))!=NULL ) Fade = P->Offset;
		if( C && (P = FindField<UProperty>( C, TEXT("TranslucentTex") ))!=NULL ) Trans = P->Offset; }
	if( !C || !A->IsA( C ) || Tex<0 || Fade<0 || Trans<0 ) return;
	FLOAT Life = MMField<FLOAT>( E, V->Lifespan ); UTexture** Pick;
	if( A->Style==STY_Translucent ) Pick = (UTexture**)((BYTE*)A + Trans) + (INT)(appFrand() * 3.9);
	else if( Life>=2.f ) Pick = (UTexture**)((BYTE*)A + Tex) + (INT)(appFrand() * 3.9);
	else { INT i = (INT)(14.0 - Life * 7.0); i = Clamp( i, 0, 13 ); Pick = (UTexture**)((BYTE*)A + Fade) + i; }
	MMField<UTexture*>( E, V->Texture ) = *Pick;
}
// AActor::physEXP_Smoke (0x1035aca0) and physEXP_Column (0x1035af50), for CTVE_EXP_Smoke actors: elements accelerate,
// move and grow by Phase per second (Column: never below 0.3; Smoke: an element falling faster than 40 is pulled back
// toward the actor, Acceleration = actor - element with Z = 50); texture by DS9EXPTexture; lifespan always runs down.
static void DS9PhysEXP( AActor* A, FLOAT Dt, UBOOL Column )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration ); FVector& L = MMField<FVector>( E, V->Location );
		Vel += Acc * Dt; L += Vel * Dt;
		FLOAT& S = MMField<FLOAT>( E, V->DrawScale ); S += Dt * MMField<FLOAT>( E, V->Phase );
		if( Column ) { if( S<0.3f ) S = 0.3f; }
		else if( Vel.Z<-40.f ) { Acc = A->Location - L; Acc.Z = 50.f; }
		DS9EXPTexture( V, A, E );
		E = MMLifeTickAlways( V, E, Dt );
	}
}
// AActor::physEXP_Trail (0x1035bf40): the trail of a flying explosion piece. Head element: Vect1 = colour at birth,
// Vect2 = colour at the end, Phase = the lifespan the colour runs over, Angle = curl, Acceleration = curl axis. Elements:
// accelerate, move, colour = Vect2 + (Vect1 - Vect2) x lifespan / Phase, lifespan down, texture by DS9EXPTexture (from
// the new lifespan), deleted at 0. Then the ACTOR moves (Velocity += Acceleration dt, Location += Velocity dt, written
// directly) and with curl its velocity turns by dt x curl x 2500 x (axis x direction), keeping its speed.
static void DS9PhysEXPTrail( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL;
	if( Head )
	{
		FVector C1 = MMField<FVector>( Head, V->Vect1 ), C2 = MMField<FVector>( Head, V->Vect2 ); FLOAT Span = MMField<FLOAT>( Head, V->Phase );
		for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
		{
			FVector& Vel = MMField<FVector>( E, V->Velocity ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
			Vel += MMField<FVector>( E, V->Acceleration ) * Dt; MMField<FVector>( E, V->Location ) += Vel * Dt;
			FLOAT F = Life / Span;
			MMField<FVector>( E, V->ElColorFilter ) = C2 + (C1 - C2) * F;
			Life -= Dt;
			DS9EXPTexture( V, A, E );
			UObject* Next = MMNext( V, E ); if( !(Life>0.f) ) MMMarkDeleted( V, E ); E = Next;
		}
	}
	A->Velocity += A->Acceleration * Dt; A->Location += A->Velocity * Dt;
	if( Head && MMField<FLOAT>( Head, V->Angle )>0.f )
	{
		FVector& Vel = A->Velocity; FVector W = MMField<FVector>( Head, V->Acceleration );
		DOUBLE Speed = appSqrt( (DOUBLE)Vel.X*Vel.X + (DOUBLE)Vel.Y*Vel.Y + (DOUBLE)Vel.Z*Vel.Z ), Inv = 1.0 / Speed, K = (DOUBLE)Dt * MMField<FLOAT>( Head, V->Angle ) * 2500.0;
		FVector N( (FLOAT)(Inv*Vel.X), (FLOAT)(Inv*Vel.Y), (FLOAT)(Inv*Vel.Z) );
		Vel.X += (FLOAT)(K * (N.Z*W.Y - N.Y*W.Z)); Vel.Y += (FLOAT)(K * (N.X*W.Z - N.Z*W.X)); Vel.Z += (FLOAT)(K * (N.Y*W.X - N.X*W.Y));
		Vel *= (FLOAT)Speed / Vel.Size();
	}
}
static void DS9PhysEXPSmoke( AActor* A, FLOAT Dt ) { DS9PhysEXP( A, Dt, 0 ); }
static void DS9PhysEXPColumn( AActor* A, FLOAT Dt ) { DS9PhysEXP( A, Dt, 1 ); }

static FVector DS9RandUnit()          // the original's VRand: rejection sampling in the unit ball, then UnsafeNormal
{
	FVector R;
	do { R.X = 2.f*appFrand() - 1.f; R.Y = 2.f*appFrand() - 1.f; R.Z = 2.f*appFrand() - 1.f; } while( R.SizeSquared()>1.f );
	return R.UnsafeNormal();
}
// AActor::physHotSpark (0x1035e580), needs a CTVE_Generator owner: move, accelerate, face the velocity; in 30% of the ticks
// a new random Acceleration (500 in a random direction, then Z = -500 x random) and Velocity (200 in a random
// direction); ScaleGlow random while the lifespan is at least 0.5, then 2 x lifespan; lifespan.
static void DS9PhysHotSpark( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration );
		MMField<FVector>( E, V->Location ) += Vel * Dt; Vel += Acc * Dt;
		MMField<FRotator>( E, V->Rotation ) = DS9VectorRotation( Vel );
		if( appFrand()<0.3f )
		{
			Acc = DS9RandUnit() * 500.f; Acc.Z = appFrand() * -500.f;
			Vel = DS9RandUnit() * 200.f;
		}
		FLOAT Life = MMField<FLOAT>( E, V->Lifespan );
		MMField<FLOAT>( E, V->ScaleGlow ) = Life>=0.5f ? appFrand() : Life + Life;
		E = MMLifeTick( V, E, Dt );
	}
}
// AActor::physBubble (0x103608c0), needs a CTVE_Generator owner; the surface is the owner's SeedLocation.Z. A rising bubble
// moves, keeps glow 0.5 (below 1 s of life it shrinks and its glow is half its lifespan), loses its horizontal speed
// (Velocity.XY -= Velocity.XY dt), accelerates, then gets Acceleration = -Velocity with Z = 0. Above the surface it ends
// (lifespan 0.001) or, with the owner's SpecialTexture, becomes the splash: placed on the surface, stopped, that
// texture, lifespan 0.08, and the owner gets MMEventLocation = there and bMMEvent. A splash grows 0.3 and rises 10 per
// second. Lifespan.
static void DS9PhysBubble( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FLOAT Surface = MMField<FVector>( O, G->SeedLocation ).Z; UTexture* Special = MMField<UTexture*>( O, G->SpecialTexture );
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration ); FVector& L = MMField<FVector>( E, V->Location );
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT& S = MMField<FLOAT>( E, V->DrawScale ); FLOAT& Gl = MMField<FLOAT>( E, V->ScaleGlow );
		if( MMField<UTexture*>( E, V->Texture )==Special )
		{
			S += Dt * 0.3f; L.Z += Dt * 10.f;
		}
		else
		{
			L += Vel * Dt;
			if( Life>=1.f || Life<=0.f ) Gl = 0.5f;
			else { S *= Life / (Dt + Life); Gl = Life * 0.5f; }
			Vel.X -= Dt * Vel.X; Vel.Y -= Dt * Vel.Y;
			Vel += Acc * Dt;
			Acc = Vel * -1.f; Acc.Z = 0.f;
			if( L.Z>Surface )
			{
				if( !Special ) Life = 0.001f;
				else
				{
					L.Z = Surface; Vel = FVector( 0, 0, 0 ); MMField<UTexture*>( E, V->Texture ) = Special; Life = 0.08f;
					MMField<FVector>( O, G->MMEventLocation ) = L; MMField<DWORD>( O, G->MMEvent ) |= G->MMEventMask;
				}
			}
		}
		E = MMLifeTick( V, E, Dt );
	}
}

// AActor::physFanParticle (0x1035f570), needs a CTVE_Generator owner, whose Acceleration carries the fan: Z = speed, X
// (truncated) = direction (1 or -1: particles on the wrong side end). Phase p runs from -1 to 1 along a parabola:
// p += max(0.2, 1-|p|) x speed x dt; Location = owner + p x Vect2 + (4p^2 + 1) x Vect1; ScaleGlow 1 in the middle
// (|p| <= 0.5), 2(1-|p|) towards the ends, scaled by |speed| when |speed| < 1; beyond |p| = 1 the lifespan is set to
// 0.001. Lifespan.
static void DS9PhysFanParticle( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FVector OL = O->Location; FLOAT Speed = O->Acceleration.Z; INT Dir = (INT)O->Acceleration.X;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FLOAT& P = MMField<FLOAT>( E, V->Phase ); FLOAT& Gl = MMField<FLOAT>( E, V->ScaleGlow ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
		FLOAT K = P<=0.f ? P + 1.f : 1.f - P; if( K<0.2f ) K = 0.2f;
		P += K * Speed * Dt;
		if( P<=0.5f ) Gl = P>=-0.5f ? 1.f : (P + 1.f) + (P + 1.f);
		else Gl = (1.f - P) + (1.f - P);
		if( P>1.f || P<-1.f ) Life = 0.001f;
		if( (Dir==1 && P<0.f) || (Dir==-1 && P>0.f) ) Life = 0.001f;
		if( Speed<1.f && Speed>-1.f ) { FLOAT g = Speed * Gl; Gl = Speed<=0.f ? -g : g; }
		FVector V1 = MMField<FVector>( E, V->Vect1 ), V2 = MMField<FVector>( E, V->Vect2 );
		MMField<FVector>( E, V->Location ) = OL + V2 * P + V1 * (P * P * 4.f) + V1;
		E = MMLifeTick( V, E, Dt );
	}
}
// AActor::physDisintigration (0x1035c4c0), needs a CTVE_Generator owner: elements spin (Rotation += Vect1 x dt per axis:
// X -> Yaw, Y -> Pitch, Z -> Roll, truncated to integers each tick); without bUse they are pulled to the owner
// (Acceleration = 50 x (owner - element), Z = 500); accelerate, move, ScaleGlow -= dt; lifespan.
static void DS9PhysDisintigration( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FVector OL = O->Location;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FRotator& R = MMField<FRotator>( E, V->Rotation ); FVector Spin = MMField<FVector>( E, V->Vect1 );
		R.Yaw = (INT)(Dt * Spin.X + (FLOAT)R.Yaw); R.Pitch = (INT)(Dt * Spin.Y + (FLOAT)R.Pitch); R.Roll = (INT)(Dt * Spin.Z + (FLOAT)R.Roll);
		FVector& Acc = MMField<FVector>( E, V->Acceleration ); FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& L = MMField<FVector>( E, V->Location );
		if( !MMBit( E, V->Use, V->UseMask ) ) { Acc = (OL - L) * 50.f; Acc.Z = 500.f; }
		Vel += Acc * Dt; L += Vel * Dt;
		MMField<FLOAT>( E, V->ScaleGlow ) -= Dt;
		E = MMLifeTick( V, E, Dt );
	}
}

// AActor::physPlasmaThrower (0x10359850), needs a CTVE_Generator owner: the stream runs from the owner along its facing
// (XAxis of GMath.UnitCoords / owner Rotation) to the hit point MMEventLocation with the hit normal WindDir. Each
// element: grows by 10 per second up to 2, ScaleGlow = min(lifespan, 0.25), accelerates and moves, ColorFilter = (0..0.6,
// 1, 0..0.6) random. Before the hit distance (minus 50) it is steered to the line (Acceleration = 100 x (owner + axis x
// distance - element)); past it, the first time its velocity is reflected on the hit normal (Use1 = 1 marks that), later
// it grows 10 more per second and is pulled to the hit point + 100 x normal. Lifespan.
static void DS9PhysPlasmaThrower( AActor* A, FLOAT Dt )
{
	const FGenVars* G; AActor* O = DS9Generator( A, G ); const FMMVars* V = MMVars();
	UObject* Head = O && V ? MMHead( V, A ) : NULL; if( !Head ) return;
	static INT WindDir = -2; if( WindDir==-2 ) { UProperty* P = FindField<UProperty>( G->Class, TEXT("WindDir") ); WindDir = P ? P->Offset : -1; }
	if( WindDir<0 ) return;
	FCoords C = GMath.UnitCoords; C /= O->Rotation; FVector Axis = C.XAxis;
	FVector OL = O->Location, Hit = MMField<FVector>( O, G->MMEventLocation ), N = MMField<FVector>( O, WindDir );
	FLOAT Reach = (Hit - OL).Size();
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FLOAT& S = MMField<FLOAT>( E, V->DrawScale ); FLOAT Life = MMField<FLOAT>( E, V->Lifespan );
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration ); FVector& L = MMField<FVector>( E, V->Location );
		if( S<2.f ) S += Dt * 10.f;
		MMField<FLOAT>( E, V->ScaleGlow ) = Life>0.25f ? 0.25f : Life;
		Vel += Acc * Dt; L += Vel * Dt;
		FVector& CF = MMField<FVector>( E, V->ElColorFilter ); CF.Y = 1.f; CF.X = appFrand() * 0.6f; CF.Z = appFrand() * 0.6f;
		FLOAT D = (L - OL).Size();
		if( Reach - 50.f<=D )
		{
			FLOAT& Bounced = MMField<FLOAT>( E, V->Use1 );
			if( Bounced==0.f ) { Vel += N * ((N | Vel) * -2.f); Bounced = 1.f; }
			else { S += Dt * 10.f; Acc = Hit + N * 100.f - L; }
		}
		else Acc = (OL + Axis * D - L) * 100.f;
		E = MMLifeTick( V, E, Dt );
	}
}

// AActor::physEXP_Particle (0x1035b820): explosion particles. The head element holds the shared settings: ColorFilter and
// Vect1 = the two ends of the colour range, Angle = curl strength. Each element: accelerates and moves; ScaleGlow random
// (times the lifespan below 1 s, and never above the lifespan then); ColorFilter random between the head's two colours;
// with curl and without bUse the velocity turns by dt x curl x 300 x (Vect2 x direction) and keeps its speed. Lifespan
// always runs down (deleted at 0). Elements without bUse leave a trail like physCTVE_Sparks: when the Angle timer runs
// out a new element (NativeCreate) gets 0.7 x random x Phase size, 0.8 of the motion, glow 1, translucent, 0.5-1.3 s,
// bUse; the timer restarts at 0.005-0.015 s.
// AActor::physEXP_Cinder (0x1035b1b0) is the same with three differences (Cinder = 1): in 10% of the ticks Acceleration gets
// +-Phase per axis and Vect2 a new random axis; ScaleGlow is plainly random (then capped by the lifespan below 1 s); the
// trail element's size uses Use1 instead of Phase.
static void DS9PhysEXP2( AActor* A, FLOAT Dt, UBOOL Cinder )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		FVector& Vel = MMField<FVector>( E, V->Velocity ); FVector& Acc = MMField<FVector>( E, V->Acceleration ); FVector& L = MMField<FVector>( E, V->Location );
		FLOAT& Life = MMField<FLOAT>( E, V->Lifespan ); FLOAT& Gl = MMField<FLOAT>( E, V->ScaleGlow );
		Vel += Acc * Dt; L += Vel * Dt;
		if( Cinder )
		{
			if( appFrand()<0.1f )
			{
				FLOAT Ph = MMField<FLOAT>( E, V->Phase ); FVector& W = MMField<FVector>( E, V->Vect2 );
				Acc.X += (2.f*appFrand() - 1.f) * Ph; Acc.Y += (2.f*appFrand() - 1.f) * Ph; Acc.Z += (2.f*appFrand() - 1.f) * Ph;
				W.X = 2.f*appFrand() - 1.f; W.Y = 2.f*appFrand() - 1.f; W.Z = 2.f*appFrand() - 1.f;
			}
		}
		else Gl = Life>=1.f ? appFrand() : appFrand() * Life;
		FVector C1 = MMField<FVector>( Head, V->ElColorFilter ), C0 = MMField<FVector>( Head, V->Vect1 );
		MMField<FVector>( E, V->ElColorFilter ) = C0 + (C1 - C0) * appFrand();
		if( Cinder ) Gl = appFrand();
		if( Life<1.f && Life<Gl ) Gl = Life;
		FLOAT Curl = MMField<FLOAT>( Head, V->Angle );
		if( Curl>0.f && !MMBit( E, V->Use, V->UseMask ) )
		{
			DOUBLE Speed = appSqrt( (DOUBLE)Vel.X*Vel.X + (DOUBLE)Vel.Y*Vel.Y + (DOUBLE)Vel.Z*Vel.Z ), Inv = 1.0 / Speed, K = (DOUBLE)Dt * Curl * 300.0;
			FVector N( (FLOAT)(Inv*Vel.X), (FLOAT)(Inv*Vel.Y), (FLOAT)(Inv*Vel.Z) ), W = MMField<FVector>( E, V->Vect2 );
			Vel.X += (FLOAT)(K * (N.Z*W.Y - N.Y*W.Z)); Vel.Y += (FLOAT)(K * (N.X*W.Z - N.Z*W.X)); Vel.Z += (FLOAT)(K * (N.Y*W.X - N.X*W.Y));
			FLOAT R = (FLOAT)Speed / Vel.Size(); Vel *= R;
		}
		Life -= Dt;
		UObject* Next = MMNext( V, E );
		if( !(Life>0.f) ) { MMMarkDeleted( V, E ); E = Next; continue; }
		FLOAT& Timer = MMField<FLOAT>( E, V->Angle ); Timer -= Dt;
		if( !MMBit( E, V->Use, V->UseMask ) && Timer<0.f )
		{
			UObject* N = MMNativeCreate( V, Head, A );
			MMField<FVector>( N, V->Location ) = L;
			MMField<FLOAT>( N, V->DrawScale ) = appFrand() * MMField<FLOAT>( E, Cinder ? V->Use1 : V->Phase ) * 0.7f;
			MMField<FVector>( N, V->Velocity ) = Vel * 0.8f; MMField<FVector>( N, V->Acceleration ) = Acc * 0.8f;
			MMField<FLOAT>( N, V->ScaleGlow ) = 1.f; MMField<INT>( N, V->Style ) = 3;
			MMField<FLOAT>( N, V->Lifespan ) = appFrand() * 0.8f + 0.5f;
			MMField<FVector>( N, V->ElColorFilter ) = MMField<FVector>( E, V->ElColorFilter ); MMField<UTexture*>( N, V->Texture ) = MMField<UTexture*>( E, V->Texture );
			MMField<DWORD>( N, V->Use ) |= V->UseMask;
			Timer = appFrand() * 0.01f + 0.005f;
		}
		E = Next;
	}
}

static void DS9PhysEXPParticle( AActor* A, FLOAT Dt ) { DS9PhysEXP2( A, Dt, 0 ); }
static void DS9PhysEXPCinder( AActor* A, FLOAT Dt ) { DS9PhysEXP2( A, Dt, 1 ); }

// AActor::physRotatingYaw (0x10361810) / physRotatingPitch (0x103615a0), run from the tail of performPhysics in modes 23/24
// when RotationRate is not zero: with bRotateToDesired or bFixedRotationDir (and not yet at DesiredRotation for the first)
// yaw (pitch) turns toward DesiredRotation by trunc(RotationRate x dt) with fixedTurn, the actor moves by zero with the new
// rotation, and reaching the desired rotation sends EndedRotation.
static void DS9PhysRotatingAxis( AActor* A, FLOAT Dt, UBOOL Yaw )
{
	if( (A->RotationRate.Pitch & 0xffff)==0 && (A->RotationRate.Yaw & 0xffff)==0 && (A->RotationRate.Roll & 0xffff)==0 ) return;
	INT& Cur = Yaw ? A->Rotation.Yaw : A->Rotation.Pitch; INT Want = Yaw ? A->DesiredRotation.Yaw : A->DesiredRotation.Pitch;
	if( !(A->bRotateToDesired || A->bFixedRotationDir) || (A->bRotateToDesired && Cur==Want) ) return;
	FRotator Old = A->Rotation; INT NewValue = Cur;
	INT Delta = (INT)((FLOAT)(Yaw ? A->RotationRate.Yaw : A->RotationRate.Pitch) * Dt);
	if( Delta!=0 && (!A->bRotateToDesired || Want!=Cur) ) NewValue = A->fixedTurn( Cur, Want, Delta );
	FRotator R = Old; if( Yaw ) R.Yaw = NewValue; else R.Pitch = NewValue;
	if( R!=Old ) { FCheckResult Hit( 1.f ); DS9MoveActor( A, FVector( 0, 0, 0 ), R, Hit ); }
	if( A->bRotateToDesired && (Yaw ? A->Rotation.Yaw : A->Rotation.Pitch)==Want && A->IsProbing( ENGINE_EndedRotation ) ) A->eventEndedRotation();
}
static void DS9PhysRotatingYaw( AActor* A, FLOAT Dt ) { DS9PhysRotatingAxis( A, Dt, 1 ); }
static void DS9PhysRotatingPitch( AActor* A, FLOAT Dt ) { DS9PhysRotatingAxis( A, Dt, 0 ); }

// AActor::physFishInTank (0x1035da10): fish in a box (head Vect1 = minimum corner, Vect2 = maximum). Each fish swims to a
// target point (Vect1): when its timer (Phase) runs out it waits 0.3-1.3 s for the next decision: the first fish, and
// half of the others, pick a random point in the box (bUse off), the rest follow the fish before them (bUse on: the target
// is that fish's position +-2 per axis, every tick, unless the head's bUse is set); with the head's bUse a fish below the
// top (max Z - 5) heads for the surface near the middle. Acceleration toward the target is 5-30 (random each tick), the
// speed is capped at 10, the fish faces its velocity and is kept inside the box.
static void DS9PhysFishInTank( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	FVector Mn = MMField<FVector>( Head, V->Vect1 ), Mx = MMField<FVector>( Head, V->Vect2 ), Prev = Mn;
	UBOOL HeadUse = MMBit( Head, V->Use, V->UseMask ); INT Count = 0;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); E = MMNext( V, E ) )
	{
		FLOAT R = appFrand();
		FLOAT& Timer = MMField<FLOAT>( E, V->Phase ); FVector& T = MMField<FVector>( E, V->Vect1 ); FVector& L = MMField<FVector>( E, V->Location );
		Timer -= Dt;
		if( Timer<0.f )
		{
			Timer = appFrand() + 0.3f;
			if( Count<1 || appFrand()>=0.5f )
			{
				MMField<DWORD>( E, V->Use ) &= ~V->UseMask;
				T.X = (Mx.X - Mn.X) * appFrand() + Mn.X; T.Y = (Mx.Y - Mn.Y) * appFrand() + Mn.Y; T.Z = (Mx.Z - Mn.Z) * appFrand() + Mn.Z;
			}
			else MMField<DWORD>( E, V->Use ) |= V->UseMask;
			if( HeadUse && L.Z<Mx.Z - 5.f )
			{
				T.Z = Mx.Z;
				T.X = (Mx.X - Mn.X) * ((2.f*appFrand() - 1.f) * 0.3f + 0.5f) + Mn.X;
				T.Y = (Mx.Y - Mn.Y) * ((2.f*appFrand() - 1.f) * 0.3f + 0.5f) + Mn.Y;
			}
		}
		if( !HeadUse && MMBit( E, V->Use, V->UseMask ) )
		{
			T = Prev; T.X += appFrand() * 4.f - 2.f; T.Y += appFrand() * 4.f - 2.f; T.Z += appFrand() * 4.f - 2.f;
		}
		FVector& Acc = MMField<FVector>( E, V->Acceleration ); Acc = T - L;
		DOUBLE D = appSqrt( (DOUBLE)Acc.X*Acc.X + (DOUBLE)Acc.Y*Acc.Y + (DOUBLE)Acc.Z*Acc.Z );
		if( D>=1.0 ) Acc *= (FLOAT)((R * 25.0 + 5.0) / D); else Timer = 0.f;
		FVector& Vel = MMField<FVector>( E, V->Velocity ); Vel += Acc * Dt;
		FLOAT S = Vel.Size(); if( S>10.f ) Vel *= 10.f / S;
		L += Vel * Dt;
		MMField<FRotator>( E, V->Rotation ) = DS9VectorRotation( Vel );
		L.X = Clamp( L.X, Mn.X, Mx.X ); L.Y = Clamp( L.Y, Mn.Y, Mx.Y ); L.Z = Clamp( L.Z, Mn.Z, Mx.Z );
		Prev = L; Count++;
	}
}

static void DS9PhysWeather( AActor* A, FLOAT Dt );           // DS9Weather.h
static void DS9PhysSpark( AActor* A, FLOAT Dt );             // DS9ChainSpark.h
typedef void (*FDS9PhysFunc)( AActor* A, FLOAT Dt );
static FDS9PhysFunc DS9PhysFor( BYTE Mode )
{
	switch( Mode )
	{
		case DS9PHYS_Particle: return DS9PhysParticle;
		case DS9PHYS_Newtonian: return DS9PhysNewtonian;
		case DS9PHYS_SteamJet: return DS9PhysSteamJet;
		case DS9PHYS_SwarmObject: return DS9PhysSwarmObject;
		case DS9PHYS_ExhaustJet: return DS9PhysExhaustJet;
		case DS9PHYS_SpiralJet: return DS9PhysSpiralJet;
		case DS9PHYS_Fire_Gas: return DS9PhysFireGas;
		case DS9PHYS_Smoke: return DS9PhysSmoke;
		case DS9PHYS_WaterRing: return DS9PhysWaterRing;
		case DS9PHYS_GasCloudM4: case DS9PHYS_BeamFadeTailCatchup: case DS9PHYS_BeamFadeTailStationary: return DS9PhysFadeOut;
		case DS9PHYS_PlasmaJet: return DS9PhysPlasmaJet;
		case DS9PHYS_Lava: return DS9PhysLava;
		case DS9PHYS_HotSpark: return DS9PhysHotSpark;
		case DS9PHYS_Bubble: return DS9PhysBubble;
		case DS9PHYS_PipePath: return DS9PhysPipePath;
		case DS9PHYS_Weather: return DS9PhysWeather;
		case DS9PHYS_Spark: return DS9PhysSpark;
		case DS9PHYS_FishInTank: return DS9PhysFishInTank;
		case DS9PHYS_RotatingYaw: return DS9PhysRotatingYaw;
		case DS9PHYS_RotatingPitch: return DS9PhysRotatingPitch;
		case DS9PHYS_PlasmaThrower: return DS9PhysPlasmaThrower;
		case DS9PHYS_FanParticle: return DS9PhysFanParticle;
		case DS9PHYS_Disintigration: return DS9PhysDisintigration;
		case DS9PHYS_EMPulseRifle: return DS9PhysEMPulseRifle;
		case DS9PHYS_EMPulseRifleQuad: return DS9PhysEMPulseRifleQuad;
		case DS9PHYS_EXP_Smoke: return DS9PhysEXPSmoke;
		case DS9PHYS_EXP_Trail: return DS9PhysEXPTrail;
		case DS9PHYS_EXP_Particle: return DS9PhysEXPParticle;
		case DS9PHYS_EXP_Cinder: return DS9PhysEXPCinder;
		case DS9PHYS_EXP_Column: return DS9PhysEXPColumn;
		case DS9PHYS_EXP_Core: case DS9PHYS_EXP_Ring: return DS9PhysMoveAndExpire;
		case DS9PHYS_DisintigrationPhaser: return DS9PhysDisintigrationPhaser;
		case DS9PHYS_CTVE_Sparks: return DS9PhysCTVESparks;
		default: return NULL;
	}
}

// Modes the original's performPhysics switch does not move (they jump straight to its tail): Clambering, Climbing, Hanging,
// SimpleWalking, Fish, BeamSustain (13-15, 32, 35, 39; pawns have their own performPhysics), and 23/24 whose turning is
// in the tail (not ported: RotationRate on PHYS_RotatingYaw/Pitch).
static UBOOL DS9PhysNoMove( BYTE Mode ) { return Mode==13 || Mode==14 || Mode==15 || Mode==32 || Mode==35 || Mode==39; }
typedef void (DS9_CC *FPerformPhysicsABI)( AActor* This DS9_EDX, FLOAT Dt );
static FPerformPhysicsABI GActorPerformPhysics = NULL;
static INT GDS9PhysCalls[256];

// AActor::physProjectile's first part (0x10360ee0): the MultiMesh elements of a projectile move by their own velocity and
// acceleration; in the last second of their life they shrink (without bUse) and run out (an element with more than a second
// left does not age here, as there).
static void DS9ProjectileElements( AActor* A, FLOAT Dt )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	for( UObject* E = MMNext( V, Head ); MMLive( V, E ); )
	{
		UObject* Next = MMNext( V, E ); FVector& Vel = MMField<FVector>( E, V->Velocity ); FLOAT& Life = MMField<FLOAT>( E, V->Lifespan );
		MMField<FVector>( E, V->Location ) += Vel * Dt;
		Vel += MMField<FVector>( E, V->Acceleration ) * Dt;
		if( Life<=0.f ) MMMarkDeleted( V, E );
		else if( Life<=1.f )
		{
			if( !MMBit( E, V->Use, V->UseMask ) ) MMField<FLOAT>( E, V->DrawScale ) *= Life / (Dt + Life);
			Life -= Dt;
		}
		E = Next;
	}
}
static void DS9_CC DS9PerformPhysics( AActor* This DS9_EDXP, FLOAT Dt )
{
	if( This->Physics==PHYS_Projectile && !This->bDeleteMe ) DS9ProjectileElements( This, Dt );
	BYTE Mode = This->Physics; FDS9PhysFunc F = DS9PhysFor( Mode );
	if( Mode>=13 && !GDS9PhysCalls[Mode]++ && NativeLog() )
		fprintf( stderr, "DS9Physics: first actor in mode %d%ls: %ls\n", Mode, F ? TEXT("") : DS9PhysNoMove( Mode ) ? TEXT(" (no movement in the original either)") : TEXT(" (not implemented)"), This->GetFullName() );
	if( !F ) { GActorPerformPhysics( This DS9_EDXA, Dt ); return; }
	if( Mode==DS9PHYS_RotatingYaw || Mode==DS9PHYS_RotatingPitch ) { F( This, Dt ); return; }   // no movement, only the tail's turn
	F( This, Dt );
	if( This->Physics!=Mode || This->bDeleteMe ) return;
	This->Physics = PHYS_None; GActorPerformPhysics( This DS9_EDXA, Dt );
	if( This->Physics==PHYS_None ) This->Physics = Mode;
}

// Replace AActor::performPhysics in every vtable of Engine.so and of this library that holds it.
__attribute__((constructor)) static void DS9PhysicsInit()
{
	void* Real = DS9Sym( "_ZN6AActor14performPhysicsEf", "Engine.dll", "?performPhysics@AActor@@UAEXM@Z" );
	if( !Real ) { fprintf( stderr, "DS9Physics: AActor::performPhysics not found\n" ); return; }
	INT Patched = DS9ReplaceInVTables( Real, (void*)DS9PerformPhysics );
	GActorPerformPhysics = (FPerformPhysicsABI)Real;      // only now: the scan covers this library's own data, this variable included
	if( getenv( "DS9_NATIVE_LOG" ) ) fprintf( stderr, "DS9Physics: AActor::performPhysics replaced in %d vtable slots\n", Patched );
}

// CTVE_Sparks script variables, by name.
struct FSparksVars { UClass* Class; INT RangeWidth, RangeHeight, Speed, Size, Color, MaxSparksPerBurst, MaxWaitTime, SizeVariance, SparkLife,
	SparkLifeVariance, LightFX, MaxScaleGlow, BurstDelay, XAxis, YAxis, ZAxis, SeedLocation, SaveLightType; DWORD LightFXMask; UBOOL Ok; };
static const FSparksVars* SparksVars()
{
	static FSparksVars S; static UBOOL Tried = 0;
	if( !Tried )
	{
		UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Sparks") ); if( !C ) return NULL;
		Tried = 1; S.Class = C; S.Ok = 1;
		struct L { static INT Off( FSparksVars& S, UClass* C, const TCHAR* N, DWORD* Mask=NULL ) {
			UProperty* P = FindField<UProperty>( C, N ); if( !P ) { S.Ok = 0; fprintf( stderr, "DS9Physics: no CTVE_Sparks.%ls\n", N ); return 0; }
			if( Mask ) *Mask = ((UBoolProperty*)P)->BitMask; return P->Offset; } };
		S.RangeWidth = L::Off( S, C, TEXT("RangeWidth") ); S.RangeHeight = L::Off( S, C, TEXT("RangeHeight") ); S.Speed = L::Off( S, C, TEXT("Speed") );
		S.Size = L::Off( S, C, TEXT("Size") ); S.Color = L::Off( S, C, TEXT("Color") ); S.MaxSparksPerBurst = L::Off( S, C, TEXT("MaxSparksPerBurst") );
		S.MaxWaitTime = L::Off( S, C, TEXT("MaxWaitTime") ); S.SizeVariance = L::Off( S, C, TEXT("SizeVariance") ); S.SparkLife = L::Off( S, C, TEXT("SparkLife") );
		S.SparkLifeVariance = L::Off( S, C, TEXT("SparkLifeVariance") ); S.LightFX = L::Off( S, C, TEXT("bLightFX"), &S.LightFXMask );
		S.MaxScaleGlow = L::Off( S, C, TEXT("MaxScaleGlow") ); S.BurstDelay = L::Off( S, C, TEXT("BurstDelay") ); S.XAxis = L::Off( S, C, TEXT("XAxis") );
		S.YAxis = L::Off( S, C, TEXT("YAxis") ); S.ZAxis = L::Off( S, C, TEXT("ZAxis") ); S.SeedLocation = L::Off( S, C, TEXT("SeedLocation") );
		S.SaveLightType = L::Off( S, C, TEXT("saveLightType") );
	}
	return S.Ok ? &S : NULL;
}
static UBOOL DS9FarMoveActor( AActor* A, FVector Dest, UBOOL Test, UBOOL NoCheck )
{
	typedef UBOOL (ULevel::*FMember)( AActor*, FVector, UBOOL, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, AActor*, FVector*, UBOOL, UBOOL );
	FMember M = &ULevel::FarMoveActor;
#if DS9_WIN
	return (A->XLevel->*M)( A, Dest, Test, NoCheck );
#else
	return ((FReal)(*(void***)A->XLevel)[VSLOT(M)])( A->XLevel, A, &Dest, Test, NoCheck );
#endif
}
// ACTVE_Sparks::Generate (0x10344730): one spark (NativeCreate) at the actor: falls with -300, size and Phase = Size +
// random x SizeVariance (two draws), velocity Speed x (XAxis (0.5..1.5) + YAxis (-0.5..0.5) + ZAxis (-0.5..0.5)), glow
// MaxScaleGlow, style translucent, life SparkLife + random x SparkLifeVariance, the actor's Rotation and Texture, Color
// as ColorFilter, bUse off (it leaves a trail, see physCTVE_Sparks), trail timer 0.
static void DS9SparksGenerate( const FSparksVars* S, AActor* A )
{
	const FMMVars* V = MMVars(); UObject* Head = V ? MMHead( V, A ) : NULL; if( !Head ) return;
	UObject* N = MMNativeCreate( V, Head, A );
	MMField<FVector>( N, V->Acceleration ) = FVector( 0, 0, -300.f );
	MMField<FVector>( N, V->Location ) = A->Location;
	FLOAT Size = MMField<FLOAT>( A, S->Size ), SizeVar = MMField<FLOAT>( A, S->SizeVariance ), Speed = MMField<FLOAT>( A, S->Speed );
	MMField<FLOAT>( N, V->DrawScale ) = appFrand() * SizeVar + Size;
	FLOAT Cz = appFrand() - 0.5f, Cy = appFrand() - 0.5f, Cx = appFrand() + 0.5f;
	MMField<FVector>( N, V->Velocity ) = MMField<FVector>( A, S->XAxis ) * (Speed * Cx) + MMField<FVector>( A, S->YAxis ) * (Speed * Cy) + MMField<FVector>( A, S->ZAxis ) * (Speed * Cz);
	MMField<FLOAT>( N, V->ScaleGlow ) = MMField<FLOAT>( A, S->MaxScaleGlow ); MMField<INT>( N, V->Style ) = 3;
	MMField<FLOAT>( N, V->Lifespan ) = appFrand() * MMField<FLOAT>( A, S->SparkLifeVariance ) + MMField<FLOAT>( A, S->SparkLife );
	MMField<FRotator>( N, V->Rotation ) = A->Rotation; MMField<FVector>( N, V->ElColorFilter ) = MMField<FVector>( A, S->Color );
	MMField<UTexture*>( N, V->Texture ) = A->Texture; MMField<DWORD>( N, V->Use ) &= ~V->UseMask;
	MMField<FLOAT>( N, V->Angle ) = 0.f; MMField<FLOAT>( N, V->Phase ) = appFrand() * SizeVar + Size;
}
// ACTVE_Sparks::Burst (0x103444e0): the actor jumps to a random point of its range (SeedLocation + YAxis x RangeWidth x
// (-1..1) + ZAxis x RangeHeight x (-1..1); FarMoveActor), emits appRand() % MaxSparksPerBurst sparks there, then moves 20
// units along XAxis (where its light shines from).
static void DS9SparksBurst( const FSparksVars* S, AActor* A )
{
	FVector P = MMField<FVector>( A, S->SeedLocation );
	P += MMField<FVector>( A, S->YAxis ) * MMField<FLOAT>( A, S->RangeWidth ) * (2.f * appFrand() - 1.f);
	P += MMField<FVector>( A, S->ZAxis ) * MMField<FLOAT>( A, S->RangeHeight ) * (2.f * appFrand() - 1.f);
	DS9FarMoveActor( A, P, 0, 0 );
	INT Max = MMField<INT>( A, S->MaxSparksPerBurst ), N = Max ? appRand() % Max : 0;
	for( INT i=0; i<N; i++ ) DS9SparksGenerate( S, A );
	DS9FarMoveActor( A, P + MMField<FVector>( A, S->XAxis ) * 20.f, 0, 0 );
}

// CTVE_BeamFX script variables used by UpdateBeamSections.
struct FBeamVars { UClass* Class; INT List, First, Last, Origin, Rotation, SectionAxesX, ColorFilter, AxisScale, YZRandom, WaveLength, WaveAmplitude, WaveStart, WaveVelocity; UBOOL Ok; };
static const FBeamVars* BeamVars()
{
	static FBeamVars B; static UBOOL Tried = 0;
	if( !Tried )
	{
		UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_BeamFX") ); if( !C ) return NULL;
		Tried = 1; B.Class = C; B.Ok = 1;
		struct L { static INT Off( FBeamVars& B, UClass* C, const TCHAR* N ) {
			UProperty* P = FindField<UProperty>( C, N ); if( !P ) { B.Ok = 0; fprintf( stderr, "DS9Physics: no CTVE_BeamFX.%ls\n", N ); return 0; } return P->Offset; } };
		B.List = L::Off( B, C, TEXT("BeamSectionList") ); B.First = L::Off( B, C, TEXT("BeamSectionIndexFirst") ); B.Last = L::Off( B, C, TEXT("BeamSectionIndexLast") );
		B.Origin = L::Off( B, C, TEXT("BeamOrigin") ); B.Rotation = L::Off( B, C, TEXT("BeamRotation") ); B.SectionAxesX = L::Off( B, C, TEXT("BeamSectionAxesX") );
		B.ColorFilter = L::Off( B, C, TEXT("BeamSectionColorFilter") ); B.AxisScale = L::Off( B, C, TEXT("SectionAxisScale") );
		B.YZRandom = L::Off( B, C, TEXT("SectionAxisYZRandomFactor") ); B.WaveLength = L::Off( B, C, TEXT("WaveLength") );
		B.WaveAmplitude = L::Off( B, C, TEXT("WaveAmplitude") ); B.WaveStart = L::Off( B, C, TEXT("WaveStartOffset") ); B.WaveVelocity = L::Off( B, C, TEXT("WaveTravelVelocity") );
	}
	return B.Ok ? &B : NULL;
}

class FDS9PhysicsNatives : public AActor
{
public:
	// native(850) final function UpdateBeamSections( float DeltaTime );   original AActor::execUpdateBeamSections 0x103790f0.
	// For a CTVE_BeamFX in PHYS_BeamSustain with a MultiMesh: the wave moves (WaveStartOffset -= dt x WaveTravelVelocity);
	// the roll of the first section advances by 25600 per second (truncated) and every section from First to Last-1 is
	// placed end to end: Location = BeamOrigin + i x BeamSectionAxesX, Rotation = BeamRotation with that roll, ColorFilter
	// = BeamSectionColorFilter, AxisScale = SectionAxisScale with Y and Z (+ random x YZRandomFactor) times the wave
	// 1 + A/2 + A/2 x sin(i x WaveLength x 803.84 + WaveStartOffset).
	void execUpdateBeamSections( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(Dt); P_FINISH;
		const FBeamVars* B = BeamVars(); const FMMVars* V = MMVars();
		if( !B || !V || !IsA( B->Class ) || Physics!=39 || !MMHead( V, this ) ) return;
		UObject** List = (UObject**)((BYTE*)this + B->List);
		INT First = MMField<INT>( this, B->First ), Last = MMField<INT>( this, B->Last );
		if( First<0 || First>=128 ) return;
		FLOAT& WaveStart = MMField<FLOAT>( this, B->WaveStart ); WaveStart -= Dt * MMField<FLOAT>( this, B->WaveVelocity );
		INT Roll = List[First] ? (INT)((DOUBLE)MMField<FRotator>( List[First], V->Rotation ).Roll + (DOUBLE)Dt * 25600.0) : 0;
		FVector Origin = MMField<FVector>( this, B->Origin ), Axes = MMField<FVector>( this, B->SectionAxesX ), CF = MMField<FVector>( this, B->ColorFilter );
		FVector Scale = MMField<FVector>( this, B->AxisScale ); FRotator Rot = MMField<FRotator>( this, B->Rotation );
		FLOAT YZ = MMField<FLOAT>( this, B->YZRandom ), WL = MMField<FLOAT>( this, B->WaveLength ), Amp = MMField<FLOAT>( this, B->WaveAmplitude );
		for( INT i=First; i<Last && i<128; i++ )
		{
			UObject* E = List[i]; if( !E ) continue;
			MMField<FVector>( E, V->Location ) = Origin + Axes * (FLOAT)i;
			FRotator& R = MMField<FRotator>( E, V->Rotation ); R = Rot; R.Roll = Roll;
			MMField<FVector>( E, V->ElColorFilter ) = CF;
			FLOAT Rnd = appFrand();
			DOUBLE W = sin( (DOUBLE)i * WL * 803.84 + WaveStart ), K = Amp * 0.5 + W * Amp * 0.5 + 1.0;
			FVector& AS = MMField<FVector>( E, V->ElAxisScale );
			AS.X = Scale.X; AS.Y = (FLOAT)((Rnd * YZ + Scale.Y) * K); AS.Z = (FLOAT)((Rnd * YZ + Scale.Z) * K);
		}
	}
	// native(910) final function SparkTick( float deltaTime );   CTVE_Sparks, original ACTVE_Sparks::execSparkTick 0x103443a0.
	// The script counts BurstDelay down; when it has run out: Burst, a new delay of random x MaxWaitTime, and the light is
	// switched on (LightType = saveLightType) if bLightFX; between bursts the light is off. deltaTime is not used.
	void execSparkTick( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(DeltaTime); P_FINISH;
		const FSparksVars* S = SparksVars(); if( !S || !IsA( S->Class ) ) return;
		FLOAT& Delay = MMField<FLOAT>( this, S->BurstDelay );
		if( Delay>0.f ) { LightType = LT_None; return; }
		DS9SparksBurst( S, this );
		Delay = appFrand() * MMField<FLOAT>( this, S->MaxWaitTime );
		if( MMBit( this, S->LightFX, S->LightFXMask ) ) LightType = MMField<BYTE>( this, S->SaveLightType );
	}
	// native(835) final function PerformPhysics( float DeltaTime );   original execPerformPhysics 0x10441c80
	void execPerformPhysics( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(DeltaTime); P_FINISH;
		if( Physics!=PHYS_None && Role!=ROLE_AutonomousProxy ) performPhysics( DeltaTime );
	}
};
#define DS9_PHYSICS_IMPLEMENTED(n,func) static BYTE GDS9Phys##n = GRegisterNative( n, (Native)&FDS9PhysicsNatives::func );
DS9_PHYSICS_IMPLEMENTED(835,execPerformPhysics)
DS9_PHYSICS_IMPLEMENTED(910,execSparkTick)
DS9_PHYSICS_IMPLEMENTED(850,execUpdateBeamSections)

// The player's walking step (DS9PawnPerformPhysics, DS9Climb.h) and the moves it makes (DS9HookMoveActor, DS9Sight.h): a fall a
// script asks for from inside one of those moves (a force field's bump: TakeDamage, AddVelocity) waits until the step is done.
// ACTVE_PlayerPawn::physWalking (0x1036c0e0) does not look at Physics again after its moves: it slides on, drops to the floor
// and, with a floor there, sets Velocity to the move it made (Location - OldLocation) / dt (from 0x1036cb9a), which replaces
// the push. So the player falls where he stands: a force field knocks him down in place, never back (the original, counted:
// health 100 -> 91 -> 81 -> 73 in M01_WorfL1, the place unchanged, down again every 2.6 s while running into the field).
// 469e's walking turns to falling at once and flies the push. DS9_469E_KNOCK=1: 469e's.
static AActor* GDS9PlayerStep = NULL; static INT GDS9PlayerStepMoves = 0; static UBOOL GDS9PlayerFallDeferred = 0;
static UBOOL DS9KnockOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_KNOCK" ) && atoi( getenv( "DS9_469E_KNOCK" ) )==1; return O; }

// AActor::setPhysics as the original's (Engine.dll 0x104285d0): nothing when the mode does not change; a CTVE_PlayerPawn that
// starts to fall keeps its height in FallHeight (TakeFallingDamage's HeightFell = FallHeight - Location.Z; the script only
// updates it while rising). 469e's setPhysics leaves FallHeight at 0, so a player's first landing below Z = -800 counted
// as a deadly fall: the title and credits maps (CM_SpaceStation, CM_Endcredits) start the player in the air at Z -12340
// and killed it 0.8 s in ("PLAYER DIED: None - Fell", then ChestZoneChange warnings every tick). Interposed by symbol
// (Engine.so calls it through its PLT).
#if DS9_WIN
// Windows: an inline hook on Engine.dll's AActor::setPhysics (installed below).
typedef void (DS9_CC *FSetPhysicsABI)( AActor* DS9_EDX, BYTE, AActor* );
static FSetPhysicsABI GRealSetPhysics = NULL;
static void DS9_CC DS9SetPhysics( AActor* This DS9_EDXP, BYTE NewPhysics, AActor* NewFloor )
{
	FSetPhysicsABI Real = GRealSetPhysics;
#else
extern "C" void DS9SetPhysics( AActor* This, BYTE NewPhysics, AActor* NewFloor ) __asm__( "_ZN6AActor10setPhysicsEhPS_" );
DS9_MAC_REPLACE( "_ZN6AActor10setPhysicsEhPS_", DS9SetPhysics )
extern "C" void DS9SetPhysics( AActor* This, BYTE NewPhysics, AActor* NewFloor )
{
	typedef void (*FSetPhysicsABI)( AActor*, BYTE, AActor* );
	static FSetPhysicsABI Real = (FSetPhysicsABI)DS9Next( "_ZN6AActor10setPhysicsEhPS_" );
#endif
	if( This && This==GDS9PlayerStep && GDS9PlayerStepMoves>0 && NewPhysics==PHYS_Falling && This->Physics==PHYS_Walking ) { GDS9PlayerFallDeferred = 1; return; }
	static UClass* Player = NULL; static UFloatProperty* FallHeight = NULL; static UBOOL Looked = 0;
	if( This && NewPhysics==PHYS_Falling && This->Physics!=PHYS_Falling )
	{
		if( !Looked && FName::GetInitialized() )
		{
			Player = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") );
			if( Player ) { FallHeight = FindField<UFloatProperty>( Player, TEXT("FallHeight") ); Looked = 1; }
		}
		if( FallHeight && This->IsA( Player ) ) *(FLOAT*)((BYTE*)This + FallHeight->Offset) = This->Location.Z;
	}
	Real( This DS9_EDXA, NewPhysics, NewFloor );
}
#if DS9_WIN
__attribute__((constructor)) static void DS9SetPhysicsInit()
{
	GRealSetPhysics = (FSetPhysicsABI)DS9InlineHook( DS9Sym( NULL, "Engine.dll", "?setPhysics@AActor@@QAEXEPAV1@@Z" ), (void*)DS9SetPhysics );
	if( !GRealSetPhysics ) fprintf( stderr, "DS9Physics: AActor::setPhysics not hooked\n" );
}
#endif
