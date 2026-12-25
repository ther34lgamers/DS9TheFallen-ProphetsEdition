/*=============================================================================
	DS9ActorDraw.h: the game's additions to drawing one actor, on 469e's renderer.
	Included by DS9MultiMesh.h, whose URender::DrawActorSprite wrapper calls DS9DrawActor
	for the actor and for each MultiMesh element.

	From the original's Render.dll:
	* ColorFilter (game-added actor vector, default 1,1,1):
	  - sprites (URender::DrawActorSprite 0x10b2f140): tile colour = ColorFilter (green 0.5,
	    0.9, 0.5 for a selected actor in the editor), times ScaleGlow if it is not 1, each
	    component clamped to 1;
	  - meshes (the LodMesh drawer 0x10b10910, line "fVar1 = ScaleGlow*0.5 + AmbientGlow/256"):
	    the UNLIT colour is clamp(ScaleGlow*0.5 + AmbientGlow/256) x ColorFilter; lit meshes
	    are not tinted. (The same code sits in the Mesh drawer, 0x10b0ee97.)
	* Multitexture (bMultiTextureOn; transporter beams, the armour belt, cloaks): the mesh is
	  drawn in two passes (the loop "for (param_4 = 0; param_4 < 2; ...)" in 0x10b10910):
	  pass 1 with the actor's skins in MultiTextureOneStyle; lit, the vertex light is scaled by
	  MultiTextureOneScaleGlow when below 1 (at least 0.01); with bMultiTextureOneUnlit the
	  unlit colour is clamp(MultiTextureOneScaleGlow) x ColorFilter. Pass 2 in
	  MultiTextureTwoStyle, every polygon with the texture MultiTextureTwo (if set),
	  environment-mapped with bMultiTextureEnvMap, pushed out to MultiTextureTwoFatness (128 =
	  no change), unlit only with bMultiTextureTwoUnlit (clamp(MultiTextureTwoScaleGlow) x
	  ColorFilter), else lit and scaled by MultiTextureTwoScaleGlow when below 1. The texture
	  the mesh uses for unskinned/environment polygons is MultiTextureTwo too.

	On 469e: the passes are 469e's DrawActorSprite called once per pass with the actor's
	fields set for it; colour factors are applied by wrapping the render device's
	DrawTile, DrawTileList, DrawGouraudPolygon and DrawGouraudTriangles (vtable slots of the
	device's class, patched on first use) while an actor of the game is drawn: they multiply
	the tile colour or the vertex light by the pass's tint (vertices are copied first, they
	are shared between triangles). The unlit colour is made by 469e itself (ScaleGlow and
	AmbientGlow set so FActorUnlitColor gives clamp(glow), for either OldUnlitColors mode).
	Styles: the game adds STY_Blended (5, PolyFlags 0x20000 = alpha blending, with a fallback to
	PF_Translucent on devices that cannot blend: for multitexture pass 1, PF_AlphaBlend with the pass's glow as vertex alpha
	on devices that blend meshes, see DeviceBlendsMeshes; otherwise translucent, solid at full glow), STY_Subtractive
	(6, 0x20000000) and STY_PartialMasked (7: the texture's own flags, triangles sorted); no map, class or script uses 6 and 7:
	drawn as normal. A plain STY_Blended mesh (the player near the camera, fading weapons and devices): depth first, then alpha.
	Not reproduced: the editor colour.
=============================================================================*/

struct FDrawVars
{
	INT ColorFilter, MTOn; DWORD MTOnMask; INT MTEnvMap; DWORD MTEnvMapMask; INT MTTwo, MTOneStyle, MTTwoStyle, MTOneGlow, MTTwoGlow;
	INT MTOneUnlit; DWORD MTOneUnlitMask; INT MTTwoUnlit; DWORD MTTwoUnlitMask; INT MTTwoFatness; INT MMInitial; DWORD MMInitialMask; UBOOL Ok;
};
static const FDrawVars* DrawVars()
{
	static FDrawVars D; static UBOOL Tried = 0;
	if( !Tried )
	{
		Tried = 1; D.Ok = 1;
		struct L { static INT Off( FDrawVars& D, const TCHAR* N, DWORD* Mask=NULL ) {
			UProperty* P = FindField<UProperty>( AActor::StaticClass(), N ); if( !P ) { D.Ok = 0; fprintf( stderr, "DS9ActorDraw: no Actor.%ls\n", N ); return 0; }
			if( Mask ) *Mask = ((UBoolProperty*)P)->BitMask; return P->Offset; } };
		D.ColorFilter = L::Off( D, TEXT("ColorFilter") ); D.MTOn = L::Off( D, TEXT("bMultiTextureOn"), &D.MTOnMask );
		D.MTEnvMap = L::Off( D, TEXT("bMultiTextureEnvMap"), &D.MTEnvMapMask ); D.MTTwo = L::Off( D, TEXT("MultiTextureTwo") );
		D.MTOneStyle = L::Off( D, TEXT("MultiTextureOneStyle") ); D.MTTwoStyle = L::Off( D, TEXT("MultiTextureTwoStyle") );
		D.MTOneGlow = L::Off( D, TEXT("MultiTextureOneScaleGlow") ); D.MTTwoGlow = L::Off( D, TEXT("MultiTextureTwoScaleGlow") );
		D.MTOneUnlit = L::Off( D, TEXT("bMultiTextureOneUnlit"), &D.MTOneUnlitMask ); D.MTTwoUnlit = L::Off( D, TEXT("bMultiTextureTwoUnlit"), &D.MTTwoUnlitMask );
		D.MTTwoFatness = L::Off( D, TEXT("MultiTextureTwoFatness") ); D.MMInitial = L::Off( D, TEXT("bMultiMeshRenderInitial"), &D.MMInitialMask );
	}
	return D.Ok ? &D : NULL;
}
template<class T> static T& DrawField( void* Base, INT Offset ) { return *(T*)((BYTE*)Base + Offset); }
static UBOOL DrawBit( void* Base, INT Offset, DWORD Mask ) { return (DrawField<DWORD>( Base, Offset ) & Mask)!=0; }

static UBOOL DS9MeshHasBone( UObject* Mesh, const char* Bone );      // DS9Native.cpp
#include "DS9SmoothMesh.h"                                    // full model detail, rounder characters

/*-----------------------------------------------------------------------------
	Tint: the render device's colour calls, wrapped while a pass with a tint draws.
-----------------------------------------------------------------------------*/

static UBOOL GTintOn = 0; static FLOAT GTint[3] = { 1, 1, 1 }; static UBOOL GTintClampTile = 0;
static FLOAT GTintAlpha = -1.f;        // >= 0: the pass is alpha-blended (STY_Blended): PF_AlphaBlend and this vertex alpha
static UBOOL GTintDepth = 0;           // the pass goes into the depth buffer only (black, translucent, PF_Occlude)
static INT GTintStats[3];
// what a pass with GTintOn does to a mesh's vertex and flags
static inline void TintVertex( FTransTexture& V )
{
	if( GTintDepth ) { V.Light = FPlane( 0, 0, 0, 0 ); V.Fog = FPlane( 0, 0, 0, 0 ); return; }
	V.Light.X *= GTint[0]; V.Light.Y *= GTint[1]; V.Light.Z *= GTint[2]; if( GTintAlpha>=0.f ) V.Light.W = GTintAlpha;
}
static inline DWORD TintFlags( DWORD F )
{
	if( GTintDepth ) return (F & ~(PF_Modulated | PF_AlphaBlend | PF_RenderFog | PF_Environment)) | PF_Translucent | PF_Occlude;
	return GTintAlpha>=0.f ? (F & ~(PF_Translucent | PF_Modulated)) | PF_AlphaBlend : F;
}

typedef void (DS9_CC *FDrawTileABI)( URenderDevice* DS9_EDX, FSceneNode*, FTextureInfo&, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FSpanBuffer*, FLOAT, FPlane, FPlane, DWORD );
typedef void (DS9_CC *FDrawTileListABI)( URenderDevice* DS9_EDX, const FSceneNode*, const FTextureInfo&, const FTileRect*, INT, FSpanBuffer*, FLOAT, FPlane, FPlane, DWORD );
typedef void (DS9_CC *FGouraudPolygonABI)( URenderDevice* DS9_EDX, FSceneNode*, FTextureInfo&, FTransTexture**, int, DWORD, FSpanBuffer* );
typedef void (DS9_CC *FGouraudTrianglesABI)( URenderDevice* DS9_EDX, const FSceneNode*, const FTextureInfo&, FTransTexture* const, INT, DWORD, DWORD, FSpanBuffer* );

// The originals of one device class (several renderers can be loaded in one run, e.g. a switch in the options).
struct FTintTable { void** VTable; FDrawTileABI Tile; FDrawTileListABI TileList; FGouraudPolygonABI Poly; FGouraudTrianglesABI Tris; };
static FTintTable GTintTables[8]; static INT GTintNum = 0;
// a software renderer: its polygons need screen places, it has no depth buffer (by its name as well: SoftDrv's flag is set on its defaults)
static UBOOL DS9SoftwareDevice( URenderDevice* D )
{
	static void* Last = NULL; static UBOOL Soft = 0; if( !D ) return 0;
	if( *(void**)D!=Last ) { Last = *(void**)D; Soft = !appStricmp( D->GetClass()->GetName(), TEXT("SoftwareRenderDevice") ) || D->SpanBased; }
	return Soft;
}
static FTintTable* TintTableOf( URenderDevice* D )
{
	void** V = *(void***)D;
	for( INT i=0; i<GTintNum; i++ ) if( GTintTables[i].VTable==V ) return &GTintTables[i];
	return NULL;
}
static void TintColor( FPlane& C )
{
	C.X *= GTint[0]; C.Y *= GTint[1]; C.Z *= GTint[2];
	if( GTintClampTile ) { C.X = Min( C.X, 1.f ); C.Y = Min( C.Y, 1.f ); C.Z = Min( C.Z, 1.f ); }
}
static void DS9_CC TintDrawTile( URenderDevice* This DS9_EDXP, FSceneNode* Frame, FTextureInfo& Info, FLOAT X, FLOAT Y, FLOAT XL, FLOAT YL, FLOAT U, FLOAT V, FLOAT UL, FLOAT VL, FSpanBuffer* Span, FLOAT Z, FPlane Color, FPlane Fog, DWORD PolyFlags )
{
	FTintTable* T = TintTableOf( This ); if( !T ) return;
	if( GTintOn ) { TintColor( Color ); GTintStats[0]++; }
	T->Tile( This DS9_EDXA, Frame, Info, X, Y, XL, YL, U, V, UL, VL, Span, Z, Color, Fog, PolyFlags );
}
static void DS9_CC TintDrawTileList( URenderDevice* This DS9_EDXP, const FSceneNode* Frame, const FTextureInfo& Info, const FTileRect* Tiles, INT NumTiles, FSpanBuffer* Span, FLOAT Z, FPlane Color, FPlane Fog, DWORD PolyFlags )
{
	FTintTable* T = TintTableOf( This ); if( !T ) return;
	if( GTintOn ) { TintColor( Color ); GTintStats[0]++; }
	T->TileList( This DS9_EDXA, Frame, Info, Tiles, NumTiles, Span, Z, Color, Fog, PolyFlags );
}
static INT GCanvasTris = 0, GCanvasSprites = 0; static AActor* GCanvasActor = NULL;     // DS9_PORTRAIT_LOG (DS9Stasis.h)
static INT GCanvasSetup = -1, GCanvasBox[4]; static FVector GCanvasCam, GCanvasEye;
static void DS9_CC TintDrawGouraudPolygon( URenderDevice* This DS9_EDXP, FSceneNode* Frame, FTextureInfo& Info, FTransTexture** Pts, int NumPts, DWORD PolyFlags, FSpanBuffer* Span )
{
	FTintTable* T = TintTableOf( This ); if( !T ) return;
	GCanvasTris++;
	if( !GTintOn || NumPts>64 ) { T->Poly( This DS9_EDXA, Frame, Info, Pts, NumPts, PolyFlags, Span ); return; }
	FTransTexture Copy[64]; FTransTexture* Ptr[64];
	for( INT i=0; i<NumPts; i++ ) { Copy[i] = *Pts[i]; TintVertex( Copy[i] ); Ptr[i] = &Copy[i]; }
	GTintStats[1]++;
	PolyFlags = TintFlags( PolyFlags );
	T->Poly( This DS9_EDXA, Frame, Info, Ptr, NumPts, PolyFlags, Span );
}
static void DS9_CC TintDrawGouraudTriangles( URenderDevice* This DS9_EDXP, const FSceneNode* Frame, const FTextureInfo& Info, FTransTexture* const Pts, INT NumPts, DWORD PolyFlags, DWORD DataFlags, FSpanBuffer* Span )
{
	FTintTable* T = TintTableOf( This ); if( !T ) return;
	GCanvasTris += NumPts / 3;
	static TArray<FTransTexture> Fine; FTransTexture* P = Pts;
	if( GSmoothLevel>1 && NumPts>=3 )
	{
		GSmoothProject = 0; NumPts = SmoothRefine( Frame, Pts, NumPts, GSmoothLevel, Fine );
		P = &Fine(0); if( GSmoothBoth && !GSmoothKeepBack ) PolyFlags &= ~PF_TwoSided;
		if( NumPts<=0 ) return;
	}
	if( !GTintOn || NumPts<=0 ) { T->Tris( This DS9_EDXA, Frame, Info, P, NumPts, PolyFlags, DataFlags, Span ); return; }
	static TArray<FTransTexture> Copy;
	if( Copy.Num()<NumPts ) Copy.Add( NumPts - Copy.Num() );
	for( INT i=0; i<NumPts; i++ ) { Copy(i) = P[i]; TintVertex( Copy(i) ); }
	GTintStats[2]++;
	PolyFlags = TintFlags( PolyFlags );
	T->Tris( This DS9_EDXA, Frame, Info, &Copy(0), NumPts, PolyFlags, DataFlags, Span );
}
static void TintPatchDevice( URenderDevice* D )
{
	if( !D || TintTableOf( D ) || GTintNum>=8 ) return;
	void** V = *(void***)D; FTintTable& T = GTintTables[GTintNum];
	typedef void (URenderDevice::*FTileM)( FSceneNode*, FTextureInfo&, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FLOAT, FSpanBuffer*, FLOAT, FPlane, FPlane, DWORD );
	typedef void (URenderDevice::*FPolyM)( FSceneNode*, FTextureInfo&, FTransTexture**, int, DWORD, FSpanBuffer* );
	typedef void (URenderDeviceOldUnreal469::*FTileListM)( const FSceneNode*, const FTextureInfo&, const FTileRect*, INT, FSpanBuffer*, FLOAT, FPlane, FPlane, DWORD );
	typedef void (URenderDeviceOldUnreal469::*FTrisM)( const FSceneNode*, const FTextureInfo&, FTransTexture* const, INT, DWORD, DWORD, FSpanBuffer* );
	FTileM A = &URenderDevice::DrawTile; FPolyM C = &URenderDevice::DrawGouraudPolygon;
	FTileListM B = &URenderDeviceOldUnreal469::DrawTileList; FTrisM E = &URenderDeviceOldUnreal469::DrawGouraudTriangles;
	UBOOL New = D->IsA( URenderDeviceOldUnreal469::StaticClass() );     // DrawTileList and DrawGouraudTriangles exist on 469 devices only
	INT Num = New ? 4 : 2;
	size_t Slots[4] = { VSLOT(A), VSLOT(C), VSLOT(B), VSLOT(E) };
	void* Mine[4] = { (void*)TintDrawTile, (void*)TintDrawGouraudPolygon, (void*)TintDrawTileList, (void*)TintDrawGouraudTriangles };
	T.VTable = V; T.Tile = (FDrawTileABI)V[Slots[0]]; T.Poly = (FGouraudPolygonABI)V[Slots[1]];
	T.TileList = New ? (FDrawTileListABI)V[Slots[2]] : NULL; T.Tris = New ? (FGouraudTrianglesABI)V[Slots[3]] : NULL;
	for( INT i=0; i<Num; i++ ) DS9SwapSlot( V, Slots[i], Mine[i] );
	GTintNum++;
	if( NativeLog() ) fprintf( stderr, "DS9ActorDraw: tint wrappers on render device %ls\n", D->GetClass()->GetName() );
}

/*-----------------------------------------------------------------------------
	One actor (or one MultiMesh element already put into the actor).
-----------------------------------------------------------------------------*/

typedef void (DS9_CC *FRealDrawABI)( URender* This DS9_EDX, FSceneNode* Frame, FDynamicSprite* Sprite );

static void DrawTinted( FRealDrawABI Real, URender* R, FSceneNode* Frame, FDynamicSprite* S, UBOOL On, FLOAT X, FLOAT Y, FLOAT Z, UBOOL ClampTile )
{
	if( On && Frame && Frame->Viewport ) TintPatchDevice( Frame->Viewport->RenDev );
	GTintOn = On; GTint[0] = X; GTint[1] = Y; GTint[2] = Z; GTintClampTile = ClampTile;
	Real( R DS9_EDXA, Frame, S );
	GTintOn = 0;
}
// STY_Blended as the original draws it (PolyFlags 0x20000, alpha blending) on devices that blend meshes by the vertex alpha
// (PF_AlphaBlend: 469e's XOpenGLDrv and OpenGLDrv, NabGpuDrv since 2026-11-27); elsewhere the original's own fallback, translucent, except that a pass at full
// glow is drawn solid (where alpha blending ends up). NabGpuDrv's 469 build does not blend PF_AlphaBlend (its 227 build does).
static UBOOL DeviceBlendsMeshes( FSceneNode* Frame )
{
	URenderDevice* D = Frame && Frame->Viewport ? Frame->Viewport->RenDev : NULL; if( !D ) return 0;
	const TCHAR* N = D->GetClass()->GetName();
	return !appStricmp( N, TEXT("XOpenGLRenderDevice") ) || !appStricmp( N, TEXT("OpenGLRenderDevice") ) || !appStricmp( N, TEXT("NabGpuRenderDevice") );
}
// 469e's unlit colour (FActorUnlitColor) from ScaleGlow, with AmbientGlow 0: old formula ScaleGlow/2, new ScaleGlow.
static FLOAT UnlitScaleGlowFor( URender* R, FLOAT Wanted ) { return R->OldUnlitColors ? 2.f * Wanted : Wanted; }

static UBOOL DS9OldBlended() { static INT O = -1; if( O<0 ) O = getenv( "DS9_OLD_BLENDED" ) ? 1 : 0; return O; }      // STY_Blended drawn translucent, as until 2026-12-01
static void DS9DrawActorPasses( FRealDrawABI Real, URender* R, FSceneNode* Frame, FDynamicSprite* S )
{
	AActor* A = S ? S->Actor : NULL; const FDrawVars* D = A ? DrawVars() : NULL;
	if( !D ) { Real( R DS9_EDXA, Frame, S ); return; }
	FVector CF = DrawField<FVector>( A, D->ColorFilter );
	UBOOL White = CF.X==1.f && CF.Y==1.f && CF.Z==1.f;
	if( A->Style==5 && !DrawBit( A, D->MTOn, D->MTOnMask ) )
	{
		// STY_Blended (the game's style 5): the original sets PolyFlags 0x20000 (alpha blending) and, when the render device
		// cannot blend (a device query at vtable +0xc0), falls back to PF_Translucent. 469e's devices give no vertex alpha
		// here, so the fallback is taken: drawn as STY_Translucent (469e's ERenderStyle ends at 4).
		if( A->DrawType==DT_Mesh && A->Mesh && !A->bParticles && DeviceBlendsMeshes( Frame ) && !DS9OldBlended() )
		{
			// a device that blends (DrawLodMesh 0x10b12e92): the mesh into the depth buffer alone, so its own back does not show, then
			// with alpha ScaleGlow; bMultiMeshRenderInitial leaves the first out (the original asks that bit)
			const FLOAT Alpha = Clamp( A->ScaleGlow, 0.f, 1.f ); const UBOOL Tint = !White && A->bUnlit;
			if( Alpha<=0.f ) return;
			A->Style = STY_Normal;
			if( Alpha<0.999f )
			{
				if( !DrawBit( A, D->MMInitial, D->MMInitialMask ) ) { GTintDepth = 1; DrawTinted( Real, R, Frame, S, 1, 1, 1, 1, 0 ); GTintDepth = 0; }
				GTintAlpha = Alpha;
			}
			DrawTinted( Real, R, Frame, S, 1, Tint ? CF.X : 1.f, Tint ? CF.Y : 1.f, Tint ? CF.Z : 1.f, 0 );
			GTintAlpha = -1.f; A->Style = 5;
			return;
		}
		A->Style = STY_Translucent;
		UBOOL On = !White && (A->DrawType!=DT_Mesh || A->bUnlit || A->bParticles);
		DrawTinted( Real, R, Frame, S, On, CF.X, CF.Y, CF.Z, A->DrawType!=DT_Mesh );
		A->Style = 5;
		return;
	}
	if( A->DrawType!=DT_Mesh || !DrawBit( A, D->MTOn, D->MTOnMask ) )
	{
		// sprites and particle meshes always, meshes when unlit
		UBOOL On = !White && (A->DrawType!=DT_Mesh || A->bUnlit || A->bParticles);
		DrawTinted( Real, R, Frame, S, On, CF.X, CF.Y, CF.Z, A->DrawType!=DT_Mesh );
		return;
	}
	// multitexture: two passes
	BYTE Style = A->Style, Ambient = A->AmbientGlow, Fat = A->Fatness; FLOAT Glow = A->ScaleGlow; UBOOL Unlit = A->bUnlit, Env = A->bMeshEnviroMap;
	UTexture* Skin = A->Skin; UTexture* Tex = A->Texture; UTexture* Multi[8]; for( INT i=0; i<8; i++ ) Multi[i] = A->MultiSkins[i];
	FLOAT G1 = DrawField<FLOAT>( A, D->MTOneGlow ), G2 = DrawField<FLOAT>( A, D->MTTwoGlow );
	UTexture* Two = DrawField<UTexture*>( A, D->MTTwo );
	// pass 1: the actor's skins
	A->Style = DrawField<BYTE>( A, D->MTOneStyle );
	UBOOL Blend1 = A->Style==5 && DeviceBlendsMeshes( Frame );     // Blended: alpha blending by the pass's glow (the transporter's materializing)
	if( A->Style==5 ) A->Style = Blend1 || G1>=0.999f ? STY_Normal : STY_Translucent;      // else the original's fallback
	if( Two ) A->Texture = Two;                                    // unskinned / environment polygons use MultiTextureTwo
	FLOAT Lit1 = 1.f;                                              // pass 1's scale stays on the vertex light in pass 2 (the original scales in place)
	if( Blend1 ) GTintAlpha = Clamp( G1, 0.f, 1.f );
	if( DrawBit( A, D->MTOneUnlit, D->MTOneUnlitMask ) )
	{
		A->bUnlit = 1; A->AmbientGlow = 0; A->ScaleGlow = UnlitScaleGlowFor( R, Clamp( G1, 0.f, 1.f ) );
		DrawTinted( Real, R, Frame, S, !White || Blend1, Blend1 && White ? 1.f : CF.X, Blend1 && White ? 1.f : CF.Y, Blend1 && White ? 1.f : CF.Z, 0 );
	}
	else
	{
		FLOAT K = G1<1.f ? Max( G1, 0.01f ) : 1.f;
		if( Blend1 ) K = 1.f; else Lit1 = K;                       // (0x20000: no scaling, the alpha does it)
		DrawTinted( Real, R, Frame, S, K!=1.f || Blend1, K, K, K, 0 );
	}
	GTintAlpha = -1.f;
	A->Style = Style; A->ScaleGlow = Glow; A->AmbientGlow = Ambient; A->bUnlit = Unlit;
	// pass 2: MultiTextureTwo everywhere
	A->Style = DrawField<BYTE>( A, D->MTTwoStyle ); if( A->Style==5 ) A->Style = STY_Translucent;
	if( Two ) { A->Skin = Two; for( INT i=0; i<8; i++ ) A->MultiSkins[i] = Two; }
	if( DrawBit( A, D->MTEnvMap, D->MTEnvMapMask ) ) A->bMeshEnviroMap = 1;
	BYTE F2 = DrawField<BYTE>( A, D->MTTwoFatness ); if( F2!=128 ) A->Fatness = F2;
	if( DrawBit( A, D->MTTwoUnlit, D->MTTwoUnlitMask ) )
	{
		A->bUnlit = 1; A->AmbientGlow = 0; A->ScaleGlow = UnlitScaleGlowFor( R, Clamp( G2, 0.f, 1.f ) );
		DrawTinted( Real, R, Frame, S, !White, CF.X, CF.Y, CF.Z, 0 );
	}
	else
	{
		A->bUnlit = 0;
		const FLOAT K = Lit1 * (G2<1.f ? G2 : 1.f);
		DrawTinted( Real, R, Frame, S, K!=1.f, K, K, K, 0 );
	}
	A->Style = Style; A->ScaleGlow = Glow; A->AmbientGlow = Ambient; A->bUnlit = Unlit; A->bMeshEnviroMap = Env; A->Fatness = Fat;
	A->Skin = Skin; A->Texture = Tex; for( INT i=0; i<8; i++ ) A->MultiSkins[i] = Multi[i];
}

// The projected shadow (DS9Shadow.h, included at the end of DS9Native.cpp) follows the actor's own drawing; a MultiMesh element
// (GMMElementDraw, set by DS9MultiMesh.h) casts none, as in the original, where only the LodMesh drawer prepares shadows.
static void DS9DrawShadow( URender* R, FSceneNode* Frame, AActor* A );
static UBOOL GMMElementDraw = 0;
// AmbientGlow on lit actors: the original's light manager (Render.dll 0x10b0a231) takes 255 as the pulse (0.25 + 0.2 sin(8 t)),
// 254 as NO glow (0.0) and anything else as AmbientGlow/255, added to the zone's ambient light. 469e (as UT) reads 254 as
// 254/255, so actors the game marks 254 drew at full brightness: the Grigari (DS9_Grigari: AmbientGlow 254, ScaleGlow
// 0.25) were gold where the original shows them dark (CM10_SWK_L3). So a lit actor with 254 is drawn with 0. The unlit
// colour keeps the value (the original's formula there, 0x10b24a0f, uses the byte as it is: AmbientGlow/256 + ScaleGlow/2).
// URender::SetupDynamics (Render.dll 0x10b2c400): in a sky zone's frame actors are drawn only with SkyZoneInfo.bRenderActors; an actor
// with bHiddenInReflections (the projected crosshair) only in the main frame.
static UBOOL DS9HiddenHere( FSceneNode* Frame, AActor* A )
{
	if( GIsEditor || !Frame || !A || Frame->Recursion<=0 || !Frame->Level || !Frame->Level->Model ) return 0;
	static UBoolProperty *HidP = NULL, *SkyP = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) { HidP = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bHiddenInReflections") ); SkyP = FindField<UBoolProperty>( ASkyZoneInfo::StaticClass(), TEXT("bRenderActors") ); }
	if( HidP && (*(DWORD*)((BYTE*)A + HidP->Offset) & HidP->BitMask) ) return 1;
	if( !SkyP || Frame->ZoneNumber<0 || Frame->ZoneNumber>=Frame->Level->Model->NumZones ) return 0;
	AZoneInfo* Z = Frame->Level->Model->Zones[Frame->ZoneNumber].ZoneActor;
	return Z && Z->IsA( ASkyZoneInfo::StaticClass() ) && !(*(DWORD*)((BYTE*)Z + SkyP->Offset) & SkyP->BitMask);
}
static void DS9DrawActor( FRealDrawABI Real, URender* R, FSceneNode* Frame, FDynamicSprite* S )
{
	if( S && (DS9HiddenHere( Frame, S->Actor ) || DS9PastFog( Frame, S->Actor )) ) return;
	AActor* G = S && S->Actor && S->Actor->AmbientGlow==254 && !S->Actor->bUnlit ? S->Actor : NULL;
	if( G ) G->AmbientGlow = 0;
	GCanvasSprites++; GCanvasActor = S ? S->Actor : NULL;
	// the model at full detail, characters rounder (DS9SmoothMesh.h)
	AActor* M = S && S->Actor && S->Actor->DrawType==DT_Mesh && S->Actor->Mesh ? S->Actor : NULL; INT Detail = M ? SmoothSetting() : 0;
	FLOAT Bias = M ? M->LODBias : 1.f;
	if( Detail>=1 ) M->LODBias = 100.f;
	if( Detail>=2 && Frame->Viewport && DS9SoftwareDevice( Frame->Viewport->RenDev ) ) Detail = 1;      // (no depth buffer: the engine's order of a mesh's triangles is what it has)
	if( Detail>=2 && (GSmoothLevel = SmoothLevelFor( Frame, M ))>1 && Frame->Viewport ) TintPatchDevice( Frame->Viewport->RenDev );
	// (folds: DS9SmoothMesh.h; not on a device without a depth buffer, where the triangles facing away would cover the others)
	const UBOOL Fold = M && Frame->Viewport && !DS9SoftwareDevice( Frame->Viewport->RenDev ) && DS9FoldMesh( M->Mesh ), Both = GSmoothLevel>1 || Fold;
	GSmoothKeepBack = Fold;
	if( Both ) SmoothBothSides( M->Mesh, 1 );
	DS9DrawActorPasses( Real, R, Frame, S );
	if( Both ) SmoothBothSides( M->Mesh, 0 );
	GSmoothKeepBack = 0; GSmoothLevel = 1; if( M ) M->LODBias = Bias;
	if( G ) G->AmbientGlow = 254;
	if( !GMMElementDraw && S && S->Actor ) DS9DrawShadow( R, Frame, S->Actor );
}
