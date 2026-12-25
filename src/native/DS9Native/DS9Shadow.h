/*=============================================================================
	DS9Shadow.h: projected character shadows (Actor.bProjectsShadows) on 469e's renderer.
	DS9ActorDraw.h's DS9DrawActor calls DS9DrawShadow after an actor's mesh is drawn.

	The original (Render.dll; decompiles in build/ds9/decomp):
	* URender::PrepareProjectedShadow 0x10b14fe0, from the LodMesh drawer (0x10b10910) once per
	  drawn mesh (not for the multitexture overlay pass, nor for an actor with a MultiMesh but no
	  Texture). A held item (one class, a flag at +0x4b0) uses its Owner for all of it:
	  - the floor: a line check from Location down 4 x CollisionHeight (level and movers); none,
	    or Hit.Normal.Z < 0.7: no shadow. In camera space: a floor facing away from the eye: none.
	  - strength = min( 3.5, 900 / depth of the floor point ); below 0.05: none.
	  - the light: the light manager's slot 6 (0x10b033e0) over the lights of the actor's light
	    list with bActorShadows (not LightEffect 15, the light info's type 3): (1 - distance x
	    1/WorldLightRadius) x brightness (LightBrightness/255, 0 for a ghost: 0x10b07482) / (1 +
	    Zone.AmbientBrightness/255), measured 0.25..2.5 units above the floor point; the brightest
	    wins, unless the current ShadowLightActor is within 0.02 of it (hysteresis).
	    target = min( 1, light x strength ).
	  - ShadowBrightness follows the target: set at once (first draw, more than 3 seconds since
	    the last draw, or either light not bStatic); with the same light it rises by 1.3 per
	    second up to the target and drops to it at once; with another light it fades out by 1.3
	    per second and the new light takes over below 0.05. A Pawn standing still (not in state
	    Frozen) does not fade. Drawn when a light is set and ShadowBrightness >= 0.05.
	* URender::DrawProjectedShadow 0x10b158c0 and the triangle pass 0x10b14100:
	  - the plane: the floor point lifted along the normal by 0.005 x depth + 0.1 x (shadows
	    already drawn this frame), against depth fighting;
	  - the light is moved up along the normal until it is at least max( 2 x max( CollisionRadius,
	    CollisionHeight ), half its distance along the floor ) above the actor;
	  - intensity I = min( 35, glow x ShadowBrightness x 50 ), glow = 1 (a held item: its own
	    ScaleGlow), or MultiTextureOneScaleGlow with bMultiTextureOn and MultiTextureOneStyle 5
	    (the disintegration and transporter effects fade the shadow with it);
	  - the mesh's faces of the current LOD (collapsed wedges followed) that face the light are
	    projected from the light onto the plane; each vertex gets 1 - min( 0.8, I / | its distance
	    to the light - the actor's distance to the light | ) (darkest right under the actor,
	    fading along the shadow's length);
	  - drawn with PolyFlags 0xa0004000 between calls to the original's own render device
	    (vtable +0xc8 with 1, +0xc4 per triangle, +0xc8 with 2): a darkening (multiplying) mode.
	On 469e: the same decisions and geometry; the mesh is posed again with GetFrame (world space,
	full LOD: its vtable slot is C3DGetFrame for the game's meshes); the darkening is PF_Modulated
	(destination x 2 x texel) with a 64x4 ramp texture made here whose texel i is grey i/63 x 0.5,
	the vertex factor carried in U (469e's modulation ignores vertex colours); drawn through
	DrawGouraudTriangles on 469 devices (it clips), else DrawGouraudPolygon for triangles wholly
	on screen. Overlapping light-facing faces darken twice (the original's device mode avoided
	that). Off with DS9_NO_SHADOWS=1.
	The port's own soft shadows are the other choice (bSoftShadows, the default): DS9SoftShadow.h.
	Settings (Engine.DS9Settings, the game's ini; the Video tab of the options): bProjectedShadows (the
	original's check box, ViewportManager.ProjectedShadows there) and ShadowIntensity (new: scales I
	and its cap; 1 = the original's, 0..3).
=============================================================================*/

struct FShadowVars { INT LightActor, Brightness, Projects, MultiMesh; DWORD ProjectsMask; UBOOL Ok; };
static const FShadowVars* ShadowVars()
{
	static FShadowVars V; static UBOOL Tried = 0;
	if( !Tried )
	{
		Tried = 1; V.Ok = 1;
		UProperty* P;
		P = FindField<UProperty>( AActor::StaticClass(), TEXT("ShadowLightActor") ); if( P ) V.LightActor = P->Offset; else V.Ok = 0;
		P = FindField<UProperty>( AActor::StaticClass(), TEXT("ShadowBrightness") ); if( P ) V.Brightness = P->Offset; else V.Ok = 0;
		P = FindField<UProperty>( AActor::StaticClass(), TEXT("bProjectsShadows") ); if( P ) { V.Projects = P->Offset; V.ProjectsMask = ((UBoolProperty*)P)->BitMask; } else V.Ok = 0;
		P = FindField<UProperty>( AActor::StaticClass(), TEXT("MultiMesh") ); V.MultiMesh = P ? P->Offset : -1;
		if( !V.Ok ) fprintf( stderr, "DS9Shadow: the Actor shadow fields are missing; no shadows\n" );
	}
	return V.Ok ? &V : NULL;
}

// The lights that cast actor shadows (bActorShadows), listed again each second of level time.
static ULevel* GShadowLevel = NULL; static FLOAT GShadowListTime = -1.f;
static TArray<AActor*> GShadowLights; static TMap<TDS9Key<AActor>,FLOAT> GShadowDrawn;
static INT GShadowFrame = -1, GShadowCount = 0;
static void ShadowListLights( ULevel* L, FLOAT Now )
{
	if( L!=GShadowLevel ) { GShadowLevel = L; GShadowListTime = -1.f; GShadowDrawn.Empty(); }
	if( GShadowListTime>=0.f && Now>=GShadowListTime && Now<GShadowListTime + 1.f ) return;
	GShadowListTime = Now; GShadowLights.Empty();
	for( INT i=0; i<L->Actors.Num(); i++ )
	{
		AActor* A = L->Actors(i);
		if( A && !A->bDeleteMe && A->bActorShadows && A->LightType!=LT_None && A->LightBrightness && A->LightEffect!=15 ) GShadowLights.AddItem( A );
	}
}
// Render.dll 0x10b033e0 (the light manager's slot 6) over the listed lights.
static FLOAT ShadowBestLight( AActor* A, const FVector& At, AActor*& Light )
{
	static UBoolProperty* Ghost = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) Ghost = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bIsGhost") );
	FLOAT Best = 0.01f, Current = 0.01f; AActor* Found = NULL;
	FLOAT Ambient = A->Region.Zone ? A->Region.Zone->AmbientBrightness / 255.f : 0.f;
	for( INT i=0; i<GShadowLights.Num(); i++ )
	{
		AActor* L = GShadowLights(i); if( !L || L->bDeleteMe || L->LightType==LT_None ) continue;
		if( Ghost && (*(DWORD*)((BYTE*)L + Ghost->Offset) & Ghost->BitMask) ) continue;   // a ghost's light has brightness 0 (0x10b07482)
		FLOAT Radius = 25.f * ((INT)L->LightRadius + 1);
		FLOAT V = ((1.f - (L->Location - At).Size() / Radius) * (L->LightBrightness / 255.f)) / (Ambient + 1.f);
		if( V>Best ) { Best = V; Found = L; }
		if( L==Light ) Current = V;
	}
	if( Light && Found!=Light && Best - Current<0.02f ) return Current;
	Light = Found;
	return Best;
}

// The ramp: texel i of each row is grey (i/63) / 2, so PF_Modulated (x 2) multiplies by i/63.
static UTexture* ShadowRamp()
{
	static UTexture* T = NULL; static UBOOL Tried = 0;
	if( Tried ) return T;
	Tried = 1;
	UPalette* P = new( UObject::GetTransientPackage(), TEXT("DS9ShadowRampPalette"), RF_Transient ) UPalette;
	for( INT i=0; i<256; i++ ) { BYTE G = (BYTE)Clamp( appRound( Min( i, 63 ) / 63.f * 127.5f ), 0, 255 ); P->Colors.AddItem( FColor( G, G, G, 255 ) ); }
	T = new( UObject::GetTransientPackage(), TEXT("DS9ShadowRamp"), RF_Transient ) UTexture;
	T->Format = TEXF_P8; T->Palette = P; T->Init( 64, 4 );
	if( !T->Mips.Num() ) { T = NULL; return NULL; }
	FMipmap& M = T->Mips(0); M.DataArray.Load();
	if( M.DataArray.Num()<64 * 4 ) { T = NULL; return NULL; }
	for( INT y=0; y<4; y++ ) for( INT x=0; x<64; x++ ) M.DataArray( y * 64 + x ) = (BYTE)x;
	T->AddToRoot();
	return T;
}

// Engine.DS9Settings' defaults: whether shadows are on, and how dark (a factor on I).
static UBOOL ShadowSettings( FLOAT& Intensity, UBOOL& Soft )
{
	static UClass* C = NULL; static UBoolProperty *On = NULL, *SoftOn = NULL; static UFloatProperty* Int = NULL; static INT Tries = 0;
	Intensity = 1.f; Soft = 1;
	if( !C && Tries<8 )                // Engine is loaded before anything draws; a few tries cover an early call
	{
		Tries++; C = FindObject<UClass>( ANY_PACKAGE, TEXT("DS9Settings") );
		if( C ) { On = FindField<UBoolProperty>( C, TEXT("bProjectedShadows") ); Int = FindField<UFloatProperty>( C, TEXT("ShadowIntensity") ); SoftOn = FindField<UBoolProperty>( C, TEXT("bSoftShadows") ); }
	}
	UObject* D = C ? C->GetDefaultObject() : NULL; if( !D ) return 1;
	if( On && !(*(DWORD*)((BYTE*)D + On->Offset) & On->BitMask) ) return 0;
	if( SoftOn ) Soft = (*(DWORD*)((BYTE*)D + SoftOn->Offset) & SoftOn->BitMask)!=0;
	if( GDS9TourSoft>=0 ) Soft = GDS9TourSoft;
	if( Int ) Intensity = Clamp( *(FLOAT*)((BYTE*)D + Int->Offset), 0.f, 3.f );
	return Intensity>0.f;
}

typedef void (DS9_CC *FShadowGetFrameABI)( ULodMesh* This DS9_EDX, FVector* Verts, INT Size, DS9_BYVAL(FCoords) Coords, AActor* Owner, INT* LODRequest );

#include "DS9SoftShadow.h"

static INT GShadowStat[12];      // where DS9DrawShadow stopped, printed at exit with DS9_NATIVE_LOG
#define SHADOW_STOP(n) { GShadowStat[n]++; return; }
static void DS9DrawShadow( URender* R, FSceneNode* Frame, AActor* A )
{
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_NO_SHADOWS" ) ? 1 : 0;
	const FShadowVars* SV = ShadowVars();
	FLOAT Setting = 1.f; UBOOL Soft = 1;
	if( Off || !SV || !ShadowSettings( Setting, Soft ) || !Frame || !Frame->Viewport || !A || A->DrawType!=DT_Mesh || !A->Mesh || !A->XLevel || !A->Level ) return;
	if( !DrawBit( A, SV->Projects, SV->ProjectsMask ) || !A->Mesh->IsA( ULodMesh::StaticClass() ) ) SHADOW_STOP(0)
	if( SV->MultiMesh>=0 && DrawField<UObject*>( A, SV->MultiMesh ) && !A->Texture ) return;
	UViewport* Vp = Frame->Viewport; URenderDevice* Dev = Vp->RenDev; if( !Dev ) return;
	if( DS9SoftwareDevice( Dev ) ) return;                      // PrepareProjectedShadow 0x10b14fe0: none on span-based devices (no depth buffer: they showed through what is in front)
	APlayerPawn* Viewer = Vp->Actor;
	// a held item: its owner's floor and light (the original's class flag at +0x4b0 marks the items that do this)
	AActor* S = A; UBOOL Held = 0;
	if( A->IsA( AInventory::StaticClass() ) && A->Owner && A->Owner->IsA( APawn::StaticClass() ) ) { S = A->Owner; Held = 1; }
	if( Viewer && (S==Viewer || A==Viewer) && !Viewer->bBehindView ) SHADOW_STOP(1)        // the first-person view: no body drawn
	if( Soft ) { DS9DrawSoftShadow( Frame, A, S, SV, Setting ); return; }
	ULevel* Level = A->XLevel; FLOAT Now = A->Level->TimeSeconds;
	ShadowListLights( Level, Now );
	if( Vp->FrameCount!=GShadowFrame )
	{
		GShadowFrame = Vp->FrameCount; GShadowCount = 0;
		if( NativeLog() && GShadowFrame % 300==0 )
			fprintf( stderr, "DS9Shadow: not cast %d, first person %d, no floor %d, floor unseen %d, far %d, no light %d, no faces %d; drawn %d (%d triangles); lights listed %d\n",
				GShadowStat[0], GShadowStat[1], GShadowStat[2], GShadowStat[3], GShadowStat[4], GShadowStat[5], GShadowStat[6], GShadowStat[7], GShadowStat[8], GShadowLights.Num() );
	}

	// the floor
	FCheckResult Hit( 1.f );
	FVector Start = S->Location, End = Start - FVector( 0, 0, 4.f * S->CollisionHeight );
	DS9LineCheck( Level, Hit, S, End, Start, TRACE_Level | TRACE_Movers );
	if( !Hit.Actor || Hit.Normal.Z<0.7f ) SHADOW_STOP(2)
	FVector CamHit = Hit.Location.TransformPointBy( Frame->Coords ), CamN = Hit.Normal.TransformVectorBy( Frame->Coords );
	if( CamHit.Z<=1.f || (CamHit | CamN)>0.f ) SHADOW_STOP(3)
	AActor*& LightRef = DrawField<AActor*>( S, SV->LightActor ); FLOAT& Bright = DrawField<FLOAT>( S, SV->Brightness );
	if( !Held )
	{
		FLOAT Strength = 900.f / CamHit.Z; if( Strength>=3.5f ) Strength = 3.5f; if( Strength<0.05f ) SHADOW_STOP(4)
		FLOAT Lift = Clamp( 0.5f - CamN.Z, 0.1f, 1.f ) * 2.5f;
		AActor* Light = LightRef; if( Light && Light->bDeleteMe ) Light = LightRef = NULL;
		FLOAT Target = Min( 1.f, ShadowBestLight( S, Hit.Location + Hit.Normal * Lift, Light ) * Strength );
		FLOAT* Last = GShadowDrawn.Find( S ); FLOAT Dt = Last ? Now - *Last : 1000.f; GShadowDrawn.Set( S, Now );
		FLOAT Step = Clamp( Dt * 1.3f, 0.f, 1.f );
		if( S->IsA( APawn::StaticClass() ) && S->Velocity.SizeSquared()<=0.f && S->GetStateFrame() && S->GetStateFrame()->StateNode
		 && S->GetStateFrame()->StateNode->GetFName()!=FName( TEXT("Frozen"), FNAME_Find ) ) Step = 0.f;
		if( !Last || Dt>3.f || (LightRef && !LightRef->bStatic) || (Light && !Light->bStatic) ) { Bright = Target; LightRef = Light; }
		else if( Light==LightRef ) Bright = Min( Bright + Step, Target );
		else { Bright = Max( Bright - Step, 0.f ); if( Bright<0.05f ) LightRef = Light; }
	}
	AActor* Light = LightRef;
	if( !Light || Light->bDeleteMe || Bright<0.05f ) SHADOW_STOP(5)
	UTexture* Ramp = ShadowRamp(); if( !Ramp ) return;

	// the plane and the light
	FVector N = Hit.Normal, P0 = Hit.Location + N * (CamHit.Z * 0.005f + GShadowCount * 0.1f + 0.5f);
	GShadowCount++;
	FVector LP = Light->Location;
	FLOAT DL = (LP - P0) | N, DA = (S->Location - P0) | N, Above = DL - DA;
	FLOAT Along = appSqrt( Max( 0.f, (LP - S->Location).SizeSquared() - Above * Above ) );
	FLOAT Need = Max( 2.f * Max( S->CollisionHeight, S->CollisionRadius ), Along * 0.5f );
	if( Above<Need ) { LP += N * (Need - Above); DL += Need - Above; }
	const FDrawVars* D = DrawVars();
	FLOAT Glow = Held ? A->ScaleGlow : 1.f;                                         // 0x10b158c0: 1, a held item's own ScaleGlow
	if( D && DrawBit( A, D->MTOn, D->MTOnMask ) && DrawField<BYTE>( A, D->MTOneStyle )==5 ) Glow = DrawField<FLOAT>( A, D->MTOneGlow );
	FLOAT I = Min( 35.f, Glow * Bright * 50.f ) * Setting, DistA = (S->Location - LP).Size();
	if( I<=0.f ) return;

	// the pose, in the world, at full detail
	ULodMesh* Mesh = (ULodMesh*)A->Mesh;
	if( !Mesh->Faces.Num() || !Mesh->Wedges.Num() || Mesh->FrameVerts<=0 ) return;
	static TArray<FVector> Verts; if( Verts.Num()<Mesh->FrameVerts + 16 ) { Verts.Empty(); Verts.Add( Mesh->FrameVerts + 16 ); }
	typedef void (ULodMesh::*FPtr)( FVector*, INT, FCoords, AActor*, INT& );
	FPtr Ptr = &ULodMesh::GetFrame;
	FCoords World = GMath.UnitCoords; INT LOD = Mesh->ModelVerts;
	((FShadowGetFrameABI)(*(void***)Mesh)[VSLOT(Ptr)])( Mesh DS9_EDXA, &Verts(0), sizeof(FVector), DS9_BV_ARG(World), A, &LOD );
	if( LOD<=0 || LOD>Mesh->ModelVerts ) LOD = Mesh->ModelVerts;
	const FVector* Model = &Verts( Mesh->SpecialVerts );

	// the faces toward the light, flattened onto the plane
	static TArray<FTransTexture> Pts; Pts.Empty();
	INT Faces = Mesh->Faces.Num(), Wedges = Mesh->Wedges.Num();
	for( INT f=0; f<Faces; f++ )
	{
		if( f<Mesh->FaceLevel.Num() && Mesh->FaceLevel(f)>LOD ) continue;
		const FMeshFace& F = Mesh->Faces(f); INT Vi[3]; UBOOL Bad = 0;
		for( INT k=0; k<3 && !Bad; k++ )
		{
			INT W = F.iWedge[k];
			for( INT Guard=0; W<Wedges && Mesh->Wedges(W).iVertex>=LOD && Guard<64; Guard++ )
				W = W<Mesh->CollapseWedgeThus.Num() ? Mesh->CollapseWedgeThus(W) : Wedges;
			if( W>=Wedges || Mesh->Wedges(W).iVertex>=LOD ) Bad = 1; else Vi[k] = Mesh->Wedges(W).iVertex;
		}
		if( Bad ) continue;
		const FVector &V0 = Model[Vi[0]], &V1 = Model[Vi[1]], &V2 = Model[Vi[2]];
		if( ((V0 - LP) | ((V0 - V1) ^ (V2 - V0)))>=0.f ) continue;                  // the original's test (0x10b14100)
		FTransTexture T[3];
		for( INT k=0; k<3 && !Bad; k++ )
		{
			const FVector& V = Model[Vi[k]];
			FLOAT DV = (V - P0) | N;
			if( DV>=DL - 0.1f ) { Bad = 1; break; }                                  // above the light: no projection
			FVector W = LP + (V - LP) * (DL / (DL - DV));
			FLOAT Diff = Abs( (W - LP).Size() - DistA );
			FLOAT C = 1.f - Min( 0.8f, Diff>0.001f ? I / Diff : 0.8f );
			FTransTexture& O = T[k];
			appMemzero( &O, sizeof(O) );
			O.Point = W.TransformPointBy( Frame->Coords );
			if( O.Point.Z<1.f ) { Bad = 1; break; }
			O.Project( Frame ); O.ComputeOutcode( Frame );
			O.Light = FPlane( 1.f, 1.f, 1.f, 1.f ); O.Fog = FPlane( 0.f, 0.f, 0.f, 0.f );
			static INT Debug = -1; if( Debug<0 ) Debug = getenv( "DS9_SHADOW_DEBUG" ) ? atoi( getenv( "DS9_SHADOW_DEBUG" ) ) : 0;
			O.U = 0.5f + (Debug==3 ? 1.f : Debug ? 0.f : C) * 63.f; O.V = 2.f;
		}
		if( Bad || (T[0].Flags & T[1].Flags & T[2].Flags) ) continue;              // behind the eye or off one side of the screen
		Pts.AddItem( T[0] ); Pts.AddItem( T[1] ); Pts.AddItem( T[2] );
	}
	if( !Pts.Num() ) SHADOW_STOP(6)
	GShadowStat[7]++; GShadowStat[8] += Pts.Num() / 3;
	if( NativeLog()>1 && GShadowStat[7] % 500==1 )
		fprintf( stderr, "DS9Shadow: %ls at %.0f %.0f %.0f, floor %.0f %.0f %.0f, light %ls %.0f %.0f %.0f, brightness %.2f, I %.1f; first triangle screen (%.0f %.0f z %.0f) (%.0f %.0f) (%.0f %.0f) U %.1f\n",
			A->GetName(), S->Location.X, S->Location.Y, S->Location.Z, Hit.Location.X, Hit.Location.Y, Hit.Location.Z, Light->GetName(), LP.X, LP.Y, LP.Z, Bright, I,
			Pts(0).ScreenX, Pts(0).ScreenY, Pts(0).Point.Z, Pts(1).ScreenX, Pts(1).ScreenY, Pts(2).ScreenX, Pts(2).ScreenY, Pts(0).U );

	FTextureInfo Info; Ramp->Lock( Info, Vp->CurrentTime, 0, Dev );
	DWORD Flags = PF_Modulated | PF_TwoSided;
	static const INT ShadowDebug = getenv( "DS9_SHADOW_DEBUG" ) ? atoi( getenv( "DS9_SHADOW_DEBUG" ) ) : 0;
	if( ShadowDebug>=2 ) Flags = PF_TwoSided;
	if( Dev->IsA( URenderDeviceOldUnreal469::StaticClass() ) )
		((URenderDeviceOldUnreal469*)Dev)->DrawGouraudTriangles( Frame, Info, &Pts(0), Pts.Num(), Flags, 0, NULL );
	else
		for( INT t=0; t + 2<Pts.Num(); t += 3 )
		{
			if( Pts(t).Flags | Pts(t+1).Flags | Pts(t+2).Flags ) continue;
			FTransTexture* Tri[3] = { &Pts(t), &Pts(t+1), &Pts(t+2) };
			Dev->DrawGouraudPolygon( Frame, Info, Tri, 3, Flags, NULL );
		}
	Ramp->Unlock( Info );
}

