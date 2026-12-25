/*=============================================================================
	DS9MultiMesh.h: drawing an actor's MultiMesh list on 469e's renderer.

	A CTVE_MultiMesh element is a drawable copy of its actor (particles, beam sections,
	sparks, rain): the actor holds a head object (Actor.MultiMesh, `new(self)`) whose Next
	chain lists the elements; deleted elements are moved to the end of the chain, so the
	first one with bDeleted ends the live part. Each element has its own Lifespan, Location,
	Rotation, DrawScale, ScaleGlow, Texture, AxisScale, ColorFilter and Style, and is drawn
	as the actor with those fields put in.

	The original (Render.dll), as read in session 14-15:
	* SetupDynamics (code at 0x10b2c709): an actor that has a head object but no element in
	  its chain is not drawn at all unless bMultiMeshRenderInitial. With bMultiMeshSlowFilter
	  every element gets a sprite of its own (sprite +0xe4 = the element), otherwise the actor
	  gets one sprite.
	* The sprite's setup (code at 0x10b2ce07): for each live element, the actor's LifeSpan,
	  Location, AxisScale, Rotation and DrawScale are replaced by the element's and the stock
	  setup runs; for each element it accepts, the screen box grows to cover the element's
	  (X1, Y1, X2, Y2), and an entry {ScreenX, ScreenY, Z, Persp, element} is pushed on a list
	  (+0xe0) that the sprite keeps. The actor's fields are restored; with
	  bMultiMeshRenderInitial the actor's own setup counts too. The sprite has the union box,
	  and Z = 8 if the head's bAlwaysVisible, else the mean Z of what it accepted.
	* Drawing (code at 0x10b2387b): the actor's drawn fields are saved; with
	  bMultiMeshRenderInitial the actor is drawn first as itself, then each list entry (last
	  accepted first) copies its ScreenX, ScreenY, Persp and Z into the sprite and
	  `URender::DrawActorSpriteMM` (0x10b2f020) copies the element's LifeSpan, Location,
	  Rotation, DrawScale, ScaleGlow, Texture, AxisScale, Style (low byte) and ColorFilter into
	  the actor and calls the ordinary DrawActorSprite. Then the actor's fields are restored.

	Here: 469e's Render.so calls `FDynamicSprite::Setup` and `URender::DrawActorSprite`
	through its PLT, so this library (preloaded) defines both and reaches 469e's own with
	dlsym. The setup wrapper reproduces the union and the entry list (kept in a table keyed
	by the sprite, valid for the viewport frame it was made in), the drawing wrapper the
	field swapping. Not reproduced yet: bMultiMeshSlowFilter (no shipped map or class
	default sets it; it is drawn as one sprite here), ColorFilter (469e's mesh lighting has
	no tint; the original multiplies the unlit/translucent mesh colour by it), the empty-list
	rule for actors that 469e never gives a sprite.
	AxisScale and PreRotate of C3D meshes are applied in C3DGetFrame (DS9Native.cpp).
=============================================================================*/

#include "Render.h"        // FDynamicSprite (the SDK's 469e header; no symbol of Render.so is linked)
#if !DS9_WIN
#include <dlfcn.h>
#if !defined(__APPLE__)
#include <link.h>
#endif
#endif
#include "DS9FarClip.h"                                   // the far plane at the distance fog
#include "DS9ActorDraw.h"   // ColorFilter tint and multitexture passes for one actor
static void DS9MeshLightInstall();   // DS9MeshLight.h: the soft mesh lighting, installed before the first mesh is drawn

struct FMMVars
{
	INT MultiMesh, AxisScale, ColorFilter;                 // Actor (game-only fields: relocated by DS9Layout)
	INT SlowFilter; DWORD SlowFilterMask; INT RenderInitial; DWORD RenderInitialMask;
	INT Prev, Next, Head, Tail, Deleted; DWORD DeletedMask;  // CTVE_DllObject
	INT Velocity, Acceleration, Use; DWORD UseMask;       // CTVE_MultiMesh (physics, DS9Physics.h)
	INT Phase, Angle, Use1, Use2, Use3, Vect1, Vect2;
	INT Lifespan, Location, Rotation, DrawScale, ScaleGlow, Texture, ElAxisScale, ElColorFilter, Style;   // CTVE_MultiMesh
	INT AlwaysVisible; DWORD AlwaysVisibleMask;
	UBOOL Ok;
};
static FMMVars GMM;
static INT MMOffset( UClass* C, const TCHAR* Name, DWORD* Mask=NULL )
{
	UProperty* P = C ? FindField<UProperty>( C, Name ) : NULL;
	if( !P ) { GMM.Ok = 0; fprintf( stderr, "DS9Native: MultiMesh: no field %ls\n", Name ); return 0; }
	if( Mask ) *Mask = P->IsA( UBoolProperty::StaticClass() ) ? ((UBoolProperty*)P)->BitMask : 1;
	return P->Offset;
}
static const FMMVars* MMVars()
{
	static UBOOL Tried = 0;
	if( !Tried )
	{
		UClass* MM = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_MultiMesh") );
		if( !MM ) return NULL;                      // Engine.u not loaded yet: ask again later
		Tried = 1; GMM.Ok = 1;
		UClass* A = AActor::StaticClass();
		GMM.MultiMesh = MMOffset( A, TEXT("MultiMesh") ); GMM.AxisScale = MMOffset( A, TEXT("AxisScale") ); GMM.ColorFilter = MMOffset( A, TEXT("ColorFilter") );
		GMM.SlowFilter = MMOffset( A, TEXT("bMultiMeshSlowFilter"), &GMM.SlowFilterMask ); GMM.RenderInitial = MMOffset( A, TEXT("bMultiMeshRenderInitial"), &GMM.RenderInitialMask );
		GMM.Prev = MMOffset( MM, TEXT("Prev") ); GMM.Head = MMOffset( MM, TEXT("Head") ); GMM.Tail = MMOffset( MM, TEXT("Tail") );
		GMM.Velocity = MMOffset( MM, TEXT("Velocity") ); GMM.Acceleration = MMOffset( MM, TEXT("Acceleration") );
		GMM.Use = MMOffset( MM, TEXT("bUse"), &GMM.UseMask );
		GMM.Phase = MMOffset( MM, TEXT("Phase") ); GMM.Angle = MMOffset( MM, TEXT("Angle") ); GMM.Use1 = MMOffset( MM, TEXT("Use1") );
		GMM.Use2 = MMOffset( MM, TEXT("Use2") ); GMM.Use3 = MMOffset( MM, TEXT("Use3") ); GMM.Vect1 = MMOffset( MM, TEXT("Vect1") ); GMM.Vect2 = MMOffset( MM, TEXT("Vect2") );
		GMM.Next = MMOffset( MM, TEXT("Next") ); GMM.Deleted = MMOffset( MM, TEXT("bDeleted"), &GMM.DeletedMask );
		GMM.Lifespan = MMOffset( MM, TEXT("Lifespan") ); GMM.Location = MMOffset( MM, TEXT("Location") ); GMM.Rotation = MMOffset( MM, TEXT("Rotation") );
		GMM.DrawScale = MMOffset( MM, TEXT("DrawScale") ); GMM.ScaleGlow = MMOffset( MM, TEXT("ScaleGlow") ); GMM.Texture = MMOffset( MM, TEXT("Texture") );
		GMM.ElAxisScale = MMOffset( MM, TEXT("AxisScale") ); GMM.ElColorFilter = MMOffset( MM, TEXT("ColorFilter") ); GMM.Style = MMOffset( MM, TEXT("Style") );
		GMM.AlwaysVisible = MMOffset( MM, TEXT("bAlwaysVisible"), &GMM.AlwaysVisibleMask );
	}
	return GMM.Ok ? &GMM : NULL;
}
template<class T> static T& MMField( void* Base, INT Offset ) { return *(T*)((BYTE*)Base + Offset); }
static UBOOL MMBit( void* Base, INT Offset, DWORD Mask ) { return (MMField<DWORD>( Base, Offset ) & Mask)!=0; }
static UObject* MMHead( const FMMVars* V, AActor* A ) { return MMField<UObject*>( A, V->MultiMesh ); }
static UObject* MMNext( const FMMVars* V, UObject* E ) { return MMField<UObject*>( E, V->Next ); }
static UBOOL MMLive( const FMMVars* V, UObject* E ) { return E && !MMBit( E, V->Deleted, V->DeletedMask ); }

// The actor fields an element replaces: those the setup swaps (Setup) and those the drawing swaps (Draw).
struct FMMActorFields
{
	FLOAT LifeSpan, DrawScale, ScaleGlow; FVector Location, AxisScale, ColorFilter; FRotator Rotation; UTexture* Texture; BYTE Style;
	void Save( const FMMVars* V, AActor* A )
	{
		LifeSpan = A->LifeSpan; DrawScale = A->DrawScale; ScaleGlow = A->ScaleGlow; Location = A->Location; Rotation = A->Rotation;
		Texture = A->Texture; Style = A->Style; AxisScale = MMField<FVector>( A, V->AxisScale ); ColorFilter = MMField<FVector>( A, V->ColorFilter );
	}
	void Restore( const FMMVars* V, AActor* A ) const
	{
		A->LifeSpan = LifeSpan; A->DrawScale = DrawScale; A->ScaleGlow = ScaleGlow; A->Location = Location; A->Rotation = Rotation;
		A->Texture = Texture; A->Style = Style; MMField<FVector>( A, V->AxisScale ) = AxisScale; MMField<FVector>( A, V->ColorFilter ) = ColorFilter;
	}
};
// what the original's setup copies from the element (0x10b2cefa)
static void MMPutSetupFields( const FMMVars* V, AActor* A, UObject* E )
{
	A->LifeSpan = MMField<FLOAT>( E, V->Lifespan ); A->Location = MMField<FVector>( E, V->Location ); A->Rotation = MMField<FRotator>( E, V->Rotation );
	A->DrawScale = MMField<FLOAT>( E, V->DrawScale ); MMField<FVector>( A, V->AxisScale ) = MMField<FVector>( E, V->ElAxisScale );
}
// what URender::DrawActorSpriteMM copies (0x10b2f020)
static void MMPutDrawFields( const FMMVars* V, AActor* A, UObject* E )
{
	MMPutSetupFields( V, A, E );
	A->ScaleGlow = MMField<FLOAT>( E, V->ScaleGlow ); A->Texture = MMField<UTexture*>( E, V->Texture );
	A->Style = (BYTE)MMField<INT>( E, V->Style ); MMField<FVector>( A, V->ColorFilter ) = MMField<FVector>( E, V->ElColorFilter );
}

// One accepted element (or the actor itself, Element NULL): what its setup left in the sprite.
struct FMMEntry { UObject* Element; FLOAT ScreenX, ScreenY, Persp, Z; };
// One multimesh sprite of the current viewport frame: entries [First, First+Num) of GMMEntries.
struct FMMSprite { FDynamicSprite* Sprite; AActor* Actor; INT First, Num; UBOOL Initial; FMMEntry Self; };
static TArray<FMMSprite> GMMSprites;
static TArray<FMMEntry> GMMEntries;
static UViewport* GMMViewport = NULL; static INT GMMFrame = -1;
static INT GMMStats[4];                    // sprites, elements drawn, frames, actors with a head (log)

static void MMNewFrame( FSceneNode* Frame )
{
	UViewport* Vp = Frame ? Frame->Viewport : NULL; INT Count = Vp ? Vp->FrameCount : -1;
	if( Vp==GMMViewport && Count==GMMFrame ) return;
	GMMViewport = Vp; GMMFrame = Count; GMMSprites.Empty( GMMSprites.Num() ); GMMEntries.Empty( GMMEntries.Num() ); GMMStats[2]++;
	if( NativeLog()>=2 && GMMStats[2]%300==0 )
		fprintf( stderr, "DS9Native: MultiMesh: %d frames, %d sprites, %d elements drawn; tinted tiles %d, polygons %d, triangle lists %d\n", GMMStats[2], GMMStats[0], GMMStats[1], GTintStats[0], GTintStats[1], GTintStats[2] );
}
static FMMSprite* MMFind( FDynamicSprite* S )
{
	for( INT i=GMMSprites.Num()-1; i>=0; i-- ) if( GMMSprites(i).Sprite==S ) return &GMMSprites(i);
	return NULL;
}
static void MMForget( FDynamicSprite* S )
{
	for( INT i=GMMSprites.Num()-1; i>=0; i-- ) if( GMMSprites(i).Sprite==S ) GMMSprites.Remove( i );
}

#if DS9_WIN
// Windows: Render.dll is hooked once it is loaded (DS9WinRenderHooks, from the level tick): URender::DrawActorSprite by its
// exported name, FDynamicSprite::Setup (not exported) as the call in the exported URender::DrawActor that follows the
// sprite's construction and is tested (`call Setup; test eax,eax`: 469e's DrawActor builds a sprite, sets it up and draws it).
typedef UBOOL (DS9_CC *FSetupABI)( FDynamicSprite* This DS9_EDX, FSceneNode* Frame );
typedef void (DS9_CC *FDrawActorSpriteABI)( URender* This DS9_EDX, FSceneNode* Frame, FDynamicSprite* Sprite );
static FSetupABI GMMRealSetup = NULL; static FDrawActorSpriteABI GMMRealDraw = NULL; static FDrawWorldABI GMMRealWorld = NULL;
static void DS9_CC DS9DrawWorldHook( URender* This DS9_EDXP, FSceneNode* Frame ) { DS9DrawWorldClipped( GMMRealWorld, This, Frame ); }
static FSetupABI RealSetup() { return GMMRealSetup; }
static FDrawActorSpriteABI RealDrawActorSprite() { return GMMRealDraw; }
struct FDS9SpriteHook : public FDynamicSprite { UBOOL Setup( FSceneNode* Frame ); };
struct FDS9RenderHook : public URender { void DrawActorSprite( FSceneNode* Frame, FDynamicSprite* Sprite ); };
template<class P> static void* MMCode( P Ptr ) { void* V; memcpy( &V, &Ptr, sizeof V ); return V; }   // a non-virtual member's code address
static void DS9WinRenderHooks()
{
	static UBOOL Done = 0; if( Done ) return;
	HMODULE R = GetModuleHandleA( "Render.dll" ); if( !R ) return;
	Done = 1;
	unsigned char* Draw = (unsigned char*)GetProcAddress( R, "?DrawActor@URender@@UAEXPAUFSceneNode@@PAVAActor@@@Z" );
	void* Sprite = (void*)GetProcAddress( R, "?DrawActorSprite@URender@@QAEXPAUFSceneNode@@PAUFDynamicSprite@@@Z" );
	void* Setup = NULL;
	for( INT i=0; Draw && i<0x80 && !Setup; i++ )
		if( Draw[i]==0xE8 && Draw[i+5]==0x85 && Draw[i+6]==0xC0 ) Setup = Draw + i + 5 + *(INT*)(Draw + i + 1);
	if( Setup ) GMMRealSetup = (FSetupABI)DS9InlineHook( Setup, MMCode( &FDS9SpriteHook::Setup ) );
	if( Sprite ) GMMRealDraw = (FDrawActorSpriteABI)DS9InlineHook( Sprite, MMCode( &FDS9RenderHook::DrawActorSprite ) );
	void* World = (void*)GetProcAddress( R, "?DrawWorld@URender@@UAEXPAUFSceneNode@@@Z" );
	if( World ) GMMRealWorld = (FDrawWorldABI)DS9InlineHook( World, (void*)DS9DrawWorldHook );
	if( !GMMRealWorld ) fprintf( stderr, "DS9FarClip: URender::DrawWorld not hooked\n" );
	if( !GMMRealSetup || !GMMRealDraw ) fprintf( stderr, "DS9Native: MultiMesh: Render.dll not hooked (Setup %p, DrawActorSprite %p)\n", Setup, Sprite );
	else if( NativeLog() ) fprintf( stderr, "DS9Native: MultiMesh: Render.dll hooked (Setup %p, DrawActorSprite %p)\n", Setup, Sprite );
}
#define DS9_MM_SETUP UBOOL FDS9SpriteHook::Setup( FSceneNode* Frame )
#define DS9_MM_DRAW void FDS9RenderHook::DrawActorSprite( FSceneNode* Frame, FDynamicSprite* Sprite )
#else
template<class P> static void* MMCode( P Ptr ) { void* V; memcpy( &V, &Ptr, sizeof V ); return V; }   // a non-virtual member's code address
#define DS9_MM_SETUP UBOOL FDynamicSprite::Setup( FSceneNode* Frame )
#define DS9_MM_DRAW void URender::DrawActorSprite( FSceneNode* Frame, FDynamicSprite* Sprite )
// 469e's own functions in Render.so (found once Render.so is loaded: it is when they are first called).
static void* MMRenderSymbol( const char* Name )
{
	void* P = DS9Next( Name );
	if( P || DS9_MAC ) return P;     // (macOS: in the executable)
#if !DS9_MAC
	struct Find { static int Each( struct dl_phdr_info* Info, size_t, void* Data ) {
		const char* N = Info->dlpi_name; size_t L = N ? strlen( N ) : 0;
		if( L>=9 && !strcmp( N + L - 9, "Render.so" ) ) { *(const char**)Data = N; return 1; }
		return 0; } };
	const char* Path = NULL; dl_iterate_phdr( Find::Each, &Path );
	void* H = Path ? dlopen( Path, RTLD_LAZY | RTLD_NOLOAD ) : NULL;
	P = H ? dlsym( H, Name ) : NULL;
#endif
	if( !P ) fprintf( stderr, "DS9Native: MultiMesh: 469e's %s not found\n", Name );
	return P;
}
// (Until 2026-12-02 the name read _ZN6URender..., which is nobody's: the hook never ran on Linux or Android, so neither the far
// clip nor anything else of DS9DrawWorldClipped did there.)
extern "C" void DS9DrawWorldHook( URender* This, FSceneNode* Frame ) __asm__( "_ZN7URender9DrawWorldEP10FSceneNode" );      // (URender's vtable resolves to this one)
DS9_MAC_REPLACE( "_ZN7URender9DrawWorldEP10FSceneNode", DS9DrawWorldHook )
extern "C" void DS9DrawWorldHook( URender* This, FSceneNode* Frame )
{
	static FDrawWorldABI Real = NULL; if( !Real ) Real = (FDrawWorldABI)MMRenderSymbol( "_ZN7URender9DrawWorldEP10FSceneNode" );
	if( Real ) DS9DrawWorldClipped( Real, This, Frame );
}
typedef UBOOL (*FSetupABI)( FDynamicSprite* This, FSceneNode* Frame );
typedef void (*FDrawActorSpriteABI)( URender* This, FSceneNode* Frame, FDynamicSprite* Sprite );
DS9_MAC_REPLACE( "_ZN14FDynamicSprite5SetupEP10FSceneNode", MMCode( &FDynamicSprite::Setup ) )
DS9_MAC_REPLACE( "_ZN7URender15DrawActorSpriteEP10FSceneNodeP14FDynamicSprite", MMCode( &URender::DrawActorSprite ) )
static FSetupABI RealSetup()
{
	static FSetupABI P = NULL; if( !P ) P = (FSetupABI)MMRenderSymbol( "_ZN14FDynamicSprite5SetupEP10FSceneNode" );
	return P;
}
static FDrawActorSpriteABI RealDrawActorSprite()
{
	static FDrawActorSpriteABI P = NULL; if( !P ) P = (FDrawActorSpriteABI)MMRenderSymbol( "_ZN7URender15DrawActorSpriteEP10FSceneNodeP14FDynamicSprite" );
	return P;
}
#endif

DS9_MM_SETUP
{
	FSetupABI Real = RealSetup(); if( !Real ) return 0;
	const FMMVars* V = Actor ? MMVars() : NULL;
	UObject* Head = V ? MMHead( V, Actor ) : NULL;
	MMNewFrame( Frame );
	if( !Head )
	{
		if( GMMSprites.Num() ) MMForget( this );
		const UBOOL Ok = Real( this DS9_EDXA, Frame );
		if( Actor ) { GCanvasSetup = Ok; GCanvasBox[0] = X1; GCanvasBox[1] = Y1; GCanvasBox[2] = X2; GCanvasBox[3] = Y2;
			GCanvasCam = Actor->Location.TransformPointBy( Frame->Coords ); GCanvasEye = Frame->Coords.Origin; }
		return Ok;
	}
	MMForget( this );
	UBOOL Initial = MMBit( Actor, V->RenderInitial, V->RenderInitialMask );
	UObject* First = MMNext( V, Head );
	if( !First && !Initial ) return 0;           // the original does not draw an actor whose list is empty
	GMMStats[3]++;
	FMMSprite R; R.Sprite = this; R.Actor = Actor; R.First = GMMEntries.Num(); R.Num = 0; R.Initial = 0; R.Self.Element = NULL;
	INT MinX = Frame->X, MinY = Frame->Y, MaxX = 0, MaxY = 0; FLOAT SumZ = 0.f; INT Accepted = 0;
	FMMActorFields Saved; Saved.Save( V, Actor );
	for( UObject* E = First; MMLive( V, E ); E = MMNext( V, E ) )
	{
		MMPutSetupFields( V, Actor, E );
		if( !Real( this DS9_EDXA, Frame ) ) continue;
		MinX = Min( MinX, X1 ); MaxX = Max( MaxX, X2 ); MinY = Min( MinY, Y1 ); MaxY = Max( MaxY, Y2 );
		FMMEntry& En = GMMEntries( GMMEntries.Add() ); En.Element = E; En.ScreenX = ScreenX; En.ScreenY = ScreenY; En.Persp = Persp; En.Z = Z;
		SumZ += Z; Accepted++; R.Num++;
	}
	Saved.Restore( V, Actor );
	if( Initial && Real( this DS9_EDXA, Frame ) )
	{
		MinX = Min( MinX, X1 ); MaxX = Max( MaxX, X2 ); MinY = Min( MinY, Y1 ); MaxY = Max( MaxY, Y2 );
		R.Initial = 1; R.Self.ScreenX = ScreenX; R.Self.ScreenY = ScreenY; R.Self.Persp = Persp; R.Self.Z = Z;
		SumZ += Z; Accepted++;
	}
	if( NativeLog()>=2 )
	{
		static TArray<UClass*> Seen;
		if( Seen.FindItemIndex( Actor->GetClass() )==INDEX_NONE )
		{
			Seen.AddItem( Actor->GetClass() );
			INT Live = 0; for( UObject* E = First; MMLive( V, E ); E = MMNext( V, E ) ) Live++;
			UObject* E = MMLive( V, First ) ? First : NULL;
			fprintf( stderr, "DS9Native: MultiMesh: first %ls (owner %ls): DrawType %d Style %d Texture %ls Mesh %ls; %d live, %d accepted%ls; element 1: Style %d Texture %ls DrawScale %.2f AxisScale %.2f %.2f %.2f\n",
				Actor->GetClass()->GetName(), Actor->Owner ? Actor->Owner->GetClass()->GetName() : TEXT("none"), Actor->DrawType, Actor->Style,
				Actor->Texture ? Actor->Texture->GetPathName() : TEXT("none"), Actor->Mesh ? Actor->Mesh->GetPathName() : TEXT("none"), Live, Accepted,
				Initial ? TEXT(", actor drawn too") : TEXT(""), E ? MMField<INT>( E, V->Style ) : -1,
				E && MMField<UTexture*>( E, V->Texture ) ? MMField<UTexture*>( E, V->Texture )->GetPathName() : TEXT("none"),
				E ? MMField<FLOAT>( E, V->DrawScale ) : 0.f, E ? MMField<FVector>( E, V->ElAxisScale ).X : 0.f, E ? MMField<FVector>( E, V->ElAxisScale ).Y : 0.f, E ? MMField<FVector>( E, V->ElAxisScale ).Z : 0.f );
		}
	}
	if( !Accepted ) return 0;
	X1 = MinX; Y1 = MinY; X2 = MaxX; Y2 = MaxY;
	Z = MMBit( Head, V->AlwaysVisible, V->AlwaysVisibleMask ) ? 8.f : SumZ / Accepted;
	GMMSprites.AddItem( R );
	return 1;
}

static void DS9MarkRendered( AActor* A );                // DS9Stasis.h: LastRenderTime, as the original's renderer sets it
DS9_MM_DRAW
{
	DS9MeshLightInstall();
	if( Sprite ) DS9MarkRendered( Sprite->Actor );
	FDrawActorSpriteABI Real = RealDrawActorSprite(); if( !Real ) return;
	FMMSprite* R = GMMSprites.Num() && Sprite ? MMFind( Sprite ) : NULL;
	const FMMVars* V = R ? MMVars() : NULL;
	if( !R || !V || R->Actor!=Sprite->Actor || Frame->Viewport!=GMMViewport || Frame->Viewport->FrameCount!=GMMFrame ) { DS9DrawActor( Real, this, Frame, Sprite ); return; }
	AActor* A = Sprite->Actor;
	FMMSprite Copy = *R;                          // the real drawing may set up further sprites (the table can move)
	FMMActorFields Saved; Saved.Save( V, A );
	FLOAT SX = Sprite->ScreenX, SY = Sprite->ScreenY, SP = Sprite->Persp, SZ = Sprite->Z;
	GMMStats[0]++;
	if( Copy.Initial )
	{
		Sprite->ScreenX = Copy.Self.ScreenX; Sprite->ScreenY = Copy.Self.ScreenY; Sprite->Persp = Copy.Self.Persp; Sprite->Z = Copy.Self.Z;
		DS9DrawActor( Real, this, Frame, Sprite );
	}
	for( INT i=Copy.First+Copy.Num-1; i>=Copy.First; i-- )      // the original's list is built by pushing: last accepted first
	{
		if( i>=GMMEntries.Num() ) break;
		FMMEntry En = GMMEntries(i);
		Sprite->ScreenX = En.ScreenX; Sprite->ScreenY = En.ScreenY; Sprite->Persp = En.Persp; Sprite->Z = En.Z;
		MMPutDrawFields( V, A, En.Element );
		GMMElementDraw = 1; DS9DrawActor( Real, this, Frame, Sprite ); GMMElementDraw = 0; GMMStats[1]++;
	}
	Saved.Restore( V, A );
	Sprite->ScreenX = SX; Sprite->ScreenY = SY; Sprite->Persp = SP; Sprite->Z = SZ;
}
