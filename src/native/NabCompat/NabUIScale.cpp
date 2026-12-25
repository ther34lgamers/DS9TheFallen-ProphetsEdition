/*=============================================================================
	NabUIScale.cpp: UI scaling for NAB's PDA menu and HUD (natives 745, 746).

	NAB draws its menu and HUD at fixed pixel sizes (a 512x384 PDA, HUD icons and
	bitmap fonts at 1:1), so they shrink as the resolution grows. These natives
	make a block of Canvas drawing work on a smaller *virtual* canvas:

	  E = Canvas.NabScaleBegin(Scale, MinWidth, MinHeight)
	      ... unchanged drawing code (it sees ClipX/ClipY = real size / E) ...
	  Canvas.NabScaleEnd()

	While a block is active every 2D tile the render device receives (DrawTile and
	DrawTileList, which is also where 469's text batching ends up) is scaled by E
	about the screen origin, so textures, text and positions all grow together and
	NAB's unmodified HUD bytecode lays itself out for the virtual size. E is the
	requested scale reduced so that the virtual canvas keeps at least MinWidth x
	MinHeight (the PDA needs 512x384, NAB's HUD switches to its half-size art below
	640 wide); E <= 1 means "off".

	Hooks: the render device's vtable slots for DrawTile/DrawTileList are redirected
	the first time a block starts on a device (they pass straight through when no
	block is active), and Canvas natives that render 3D (DrawActor 467,
	DrawClippedActor 471, DrawPortal 480) are wrapped so that they run on the real
	canvas, unscaled.
=============================================================================*/

#include <stddef.h>   // offsetof, used by Engine headers (not pulled in by Core.h on every toolchain)
#include "Core.h"
#include "Engine.h"
#include "UnRender.h"

#if _WIN32
	#include <windows.h>
#else
	#include <sys/mman.h>
	#include <unistd.h>
	#include <stdio.h>
	#include <stdint.h>
	#if __APPLE__
		#include <mach/mach.h>
		#include <mach/mach_vm.h>
	#endif
#endif

// Vtable slots of URenderDevice::DrawTile and URenderDeviceOldUnreal469::DrawTileList, read off the shipped 469e
// Engine binaries (Linux: Itanium ABI, two destructor slots and USubsystem::Tick; Windows: MSVC, one destructor slot).
#if _WIN32
	enum { SLOT_DRAWTILE = 31, SLOT_DRAWTILELIST = 59 };
#else
	enum { SLOT_DRAWTILE = 33, SLOT_DRAWTILELIST = 61 };
#endif

// The replacement entries are member functions of this (never instantiated) class, so they get exactly the device's calling
// convention ('this' = the render device): __thiscall on 32-bit Windows.
// FPlane arguments: FPlane has a user copy constructor. MSVC (the engine) passes it by value, 16 bytes on the stack; clang-cl
// passed it to our functions by pointer (crash in the copy constructor, reading 1.0f as an address). So on Windows the hooks
// take a trivially copyable 16-byte struct, which every compiler passes by value. Elsewhere (Itanium ABI) a non-trivially
// copyable class goes by invisible reference on both sides, so FPlane itself is right there.
#if _WIN32
	struct FNabPlaneArg { FLOAT X, Y, Z, W; };
#else
	typedef FPlane FNabPlaneArg;
#endif
class FNabRenDevHook
{
public:
	void DrawTile( FSceneNode* Frame, FTextureInfo& Info, FLOAT X, FLOAT Y, FLOAT XL, FLOAT YL,
		FLOAT U, FLOAT V, FLOAT UL, FLOAT VL, FSpanBuffer* Span, FLOAT Z, FNabPlaneArg Color, FNabPlaneArg Fog, DWORD PolyFlags );
	void DrawTileList( const FSceneNode* Frame, const FTextureInfo& Info, const FTileRect* Tiles,
		INT NumTiles, FSpanBuffer* Span, FLOAT Z, FNabPlaneArg Color, FNabPlaneArg Fog, DWORD PolyFlags );
};
typedef void (FNabRenDevHook::*TDrawTile)( FSceneNode* Frame, FTextureInfo& Info, FLOAT X, FLOAT Y, FLOAT XL, FLOAT YL,
	FLOAT U, FLOAT V, FLOAT UL, FLOAT VL, FSpanBuffer* Span, FLOAT Z, FNabPlaneArg Color, FNabPlaneArg Fog, DWORD PolyFlags );
typedef void (FNabRenDevHook::*TDrawTileList)( const FSceneNode* Frame, const FTextureInfo& Info, const FTileRect* Tiles,
	INT NumTiles, FSpanBuffer* Span, FLOAT Z, FNabPlaneArg Color, FNabPlaneArg Fog, DWORD PolyFlags );

// Code address <-> pointer to a non-virtual member function of a class without bases: on MSVC that is the plain address, in the
// Itanium/ARM C++ ABI the first word is the address and the second (this-adjustment, virtual flag) is 0.
template<class T> static void* NabMfpToPtr( T M )
{
	union { T Mfp; void* Words[4]; } U;
	U.Words[0] = U.Words[1] = U.Words[2] = U.Words[3] = NULL;
	U.Mfp = M;
	return U.Words[0];
}
template<class T> static T NabPtrToMfp( void* P )
{
	union { T Mfp; void* Words[4]; } U;
	U.Words[0] = U.Words[1] = U.Words[2] = U.Words[3] = NULL;
	U.Words[0] = P;
	return U.Mfp;
}

struct FNabHookedVT
{
	void**        VT;
	TDrawTile     Tile;
	TDrawTileList List;
};

static FNabHookedVT GNabVT[8];
static INT   GNabNumVT    = 0;
static FLOAT GNabScale    = 1.f;   // scale of the active block (1 = none)
static UBOOL GNabSmooth   = 0;     // fractional scale: drop PF_NoSmooth for text (DrawTileList) so scaled pixel fonts are filtered evenly
static INT   GNabSuspend  = 0;     // >0 while a wrapped 3D native runs
static INT   GNabInDevice = 0;     // >0 inside a hooked device call (a device may implement one entry with the other)
static FLOAT GNabStack[8];
static INT   GNabDepth    = 0;

static Native GNabOrigDrawActor        = NULL;
static Native GNabOrigDrawClippedActor = NULL;
static Native GNabOrigDrawPortal       = NULL;

static FNabHookedVT* NabFindVT( void* This )
{
	void** VT = *(void***)This;
	for( INT i=0; i<GNabNumVT; i++ )
		if( GNabVT[i].VT==VT )
			return &GNabVT[i];
	return NULL;
}

// Clips a scaled tile to the frame, moving its texture coordinates along. The engine clips tiles in the canvas's (virtual)
// coordinates before handing them to the device, and software devices (SoftDrv) rely on that and write straight into their
// frame buffer: a tile scaled up after that clip must be clipped again. Returns false when nothing is left.
static UBOOL NabClipTile( FLOAT& X, FLOAT& Y, FLOAT& XL, FLOAT& YL, FLOAT& U, FLOAT& V, FLOAT& UL, FLOAT& VL, FLOAT MaxX, FLOAT MaxY )
{
	if( XL<=0.f || YL<=0.f )
		return 0;
	if( X<0.f )      { const FLOAT C = -X;          U += UL*C/XL; UL -= UL*C/XL; XL -= C; X = 0.f; }
	if( Y<0.f )      { const FLOAT C = -Y;          V += VL*C/YL; VL -= VL*C/YL; YL -= C; Y = 0.f; }
	if( X+XL>MaxX )  { const FLOAT C = X+XL-MaxX;   UL -= UL*C/XL; XL -= C; }
	if( Y+YL>MaxY )  { const FLOAT C = Y+YL-MaxY;   VL -= VL*C/YL; YL -= C; }
	return XL>0.f && YL>0.f;
}

void FNabRenDevHook::DrawTile( FSceneNode* Frame, FTextureInfo& Info, FLOAT X, FLOAT Y, FLOAT XL, FLOAT YL,
	FLOAT U, FLOAT V, FLOAT UL, FLOAT VL, FSpanBuffer* Span, FLOAT Z, FNabPlaneArg Color, FNabPlaneArg Fog, DWORD PolyFlags )
{
	FNabHookedVT* H = NabFindVT( this );
	if( !H )
		return;
	if( GNabScale!=1.f && !GNabSuspend && !GNabInDevice )
	{
		const FLOAT S = GNabScale;
		X *= S; Y *= S; XL *= S; YL *= S;   // PolyFlags untouched: filtering images bleeds across the edges of tiled art (seams in the PDA)
		if( Frame && !NabClipTile( X, Y, XL, YL, U, V, UL, VL, (FLOAT)Frame->X, (FLOAT)Frame->Y ) )
			return;
	}
	GNabInDevice++;
	(this->*H->Tile)( Frame, Info, X, Y, XL, YL, U, V, UL, VL, Span, Z, Color, Fog, PolyFlags );
	GNabInDevice--;
}

void FNabRenDevHook::DrawTileList( const FSceneNode* Frame, const FTextureInfo& Info, const FTileRect* Tiles,
	INT NumTiles, FSpanBuffer* Span, FLOAT Z, FNabPlaneArg Color, FNabPlaneArg Fog, DWORD PolyFlags )
{
	FNabHookedVT* H = NabFindVT( this );
	if( !H || !H->List )
		return;
	GNabInDevice++;
	if( GNabScale!=1.f && !GNabSuspend && GNabInDevice==1 )
	{
		const FLOAT S = GNabScale;
		if( GNabSmooth )
			PolyFlags &= ~PF_NoSmooth;
		FTileRect Buf[128];
		for( INT Done=0; Done<NumTiles; )
		{
			const INT N = Min( NumTiles-Done, 128 );
			INT Out = 0;
			for( INT i=0; i<N; i++ )
			{
				FTileRect T = Tiles[Done+i];
				T.X *= S; T.Y *= S; T.XL *= S; T.YL *= S;
				if( Frame && !NabClipTile( T.X, T.Y, T.XL, T.YL, T.U, T.V, T.UL, T.VL, (FLOAT)Frame->X, (FLOAT)Frame->Y ) )
					continue;
				Buf[Out++] = T;
			}
			if( Out )
				(this->*H->List)( Frame, Info, Buf, Out, Span, Z, Color, Fog, PolyFlags );
			Done += N;
		}
	}
	else
		(this->*H->List)( Frame, Info, Tiles, NumTiles, Span, Z, Color, Fog, PolyFlags );
	GNabInDevice--;
}

// Makes the slot range writable, patches DrawTile (and DrawTileList when the device has it), restores the previous protection.
static UBOOL NabPatchSlots( void** VT, UBOOL bList )
{
	BYTE* Lo = (BYTE*)&VT[SLOT_DRAWTILE];
	BYTE* Hi = (BYTE*)&VT[ ( bList ? SLOT_DRAWTILELIST : SLOT_DRAWTILE ) + 1 ];
#if _WIN32
	DWORD Old = 0;
	if( !VirtualProtect( Lo, Hi-Lo, PAGE_READWRITE, &Old ) )
		return 0;
	VT[SLOT_DRAWTILE] = NabMfpToPtr( &FNabRenDevHook::DrawTile );
	if( bList )
		VT[SLOT_DRAWTILELIST] = NabMfpToPtr( &FNabRenDevHook::DrawTileList );
	DWORD Dummy = 0;
	VirtualProtect( Lo, Hi-Lo, Old, &Dummy );
	return 1;
#else
	const uintptr_t Page = (uintptr_t)sysconf( _SC_PAGESIZE );
	const uintptr_t A = (uintptr_t)Lo & ~(Page-1);
	const uintptr_t B = ( (uintptr_t)Hi + Page-1 ) & ~(Page-1);
	// the previous protection of the range, from /proc/self/maps on Linux (a vtable may share a page with writable data when a module
	// was linked without RELRO, so blindly restoring read-only could break that data)
	int Prot = PROT_READ;
#if __APPLE__
	// (macOS: from the VM region; vtables are in __DATA_CONST, read-only with read-write as their maximum protection)
	mach_vm_address_t RA = A; mach_vm_size_t RS = 0; vm_region_basic_info_data_64_t RI; mach_msg_type_number_t RN = VM_REGION_BASIC_INFO_COUNT_64;
	mach_port_t RO = MACH_PORT_NULL;
	if( mach_vm_region( mach_task_self(), &RA, &RS, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&RI, &RN, &RO )==KERN_SUCCESS && RA<=A )
		Prot = ( RI.protection & VM_PROT_READ ? PROT_READ : 0 ) | ( RI.protection & VM_PROT_WRITE ? PROT_WRITE : 0 ) | ( RI.protection & VM_PROT_EXECUTE ? PROT_EXEC : 0 );
#else
	if( FILE* F = fopen( "/proc/self/maps", "r" ) )
	{
		char Line[512];
		while( fgets( Line, sizeof(Line), F ) )
		{
			unsigned long long S0, S1; char P[8];
			if( sscanf( Line, "%llx-%llx %7s", &S0, &S1, P )==3 && S0<=A && A<S1 )
			{
				Prot = ( P[0]=='r' ? PROT_READ : 0 ) | ( P[1]=='w' ? PROT_WRITE : 0 ) | ( P[2]=='x' ? PROT_EXEC : 0 );
				break;
			}
		}
		fclose( F );
	}
#endif
	if( mprotect( (void*)A, B-A, Prot|PROT_READ|PROT_WRITE )!=0 )
		return 0;
	VT[SLOT_DRAWTILE] = NabMfpToPtr( &FNabRenDevHook::DrawTile );
	if( bList )
		VT[SLOT_DRAWTILELIST] = NabMfpToPtr( &FNabRenDevHook::DrawTileList );
	if( !(Prot & PROT_WRITE) )
		mprotect( (void*)A, B-A, Prot );
	return 1;
#endif
}

static UBOOL NabHookDevice( void* RenDev )
{
	if( !RenDev )
		return 0;
	if( NabFindVT( RenDev ) )
		return 1;
	if( GNabNumVT>=ARRAY_COUNT(GNabVT) )
		return 0;
	// DrawTileList exists only from URenderDeviceOldUnreal469 on. Devices built against the older interface (e.g. the Windows 469e
	// SoftDrv.dll) have a shorter vtable: slot DrawTileList is past its end, so it must not be read or written; the engine draws
	// their text with DrawTile.
	UBOOL bList = 0;
	for( UClass* C = ((UObject*)RenDev)->GetClass(); C; C = C->GetSuperClass() )
		if( appStricmp( C->GetName(), TEXT("RenderDeviceOldUnreal469") )==0 )
		{
			bList = 1;
			break;
		}
	void** VT = *(void***)RenDev;
	if( !VT || !VT[SLOT_DRAWTILE] || ( bList && !VT[SLOT_DRAWTILELIST] ) )
		return 0;
	FNabHookedVT& H = GNabVT[GNabNumVT];
	H.VT   = VT;
	H.Tile = NabPtrToMfp<TDrawTile>( VT[SLOT_DRAWTILE] );
	H.List = bList ? NabPtrToMfp<TDrawTileList>( VT[SLOT_DRAWTILELIST] ) : NULL;
	if( VT[SLOT_DRAWTILE]==NabMfpToPtr( &FNabRenDevHook::DrawTile ) || !NabPatchSlots( VT, bList ) )
		return 0;
	GNabNumVT++;
	debugf( TEXT("NabCompat: UI scaling hooked into render device %s%s"), ((UObject*)RenDev)->GetClass()->GetName(),
		bList ? TEXT("") : TEXT(" (pre-469 interface: DrawTile only)") );
	return 1;
}

// Host for the natives' member-function pointers (never instantiated; 'this' is the Canvas the script called them on).
class FNabUIHost : public UObject
{
public:
	void execNabScaleBegin( FFrame& Stack, RESULT_DECL );
	void execNabScaleEnd( FFrame& Stack, RESULT_DECL );
	void execWrapDrawActor( FFrame& Stack, RESULT_DECL );
	void execWrapDrawClippedActor( FFrame& Stack, RESULT_DECL );
	void execWrapDrawPortal( FFrame& Stack, RESULT_DECL );
	void RunUnscaled( Native Orig, FFrame& Stack, RESULT_DECL );
};

void FNabUIHost::RunUnscaled( Native Orig, FFrame& Stack, RESULT_DECL )
{
	if( GNabScale==1.f )
	{
		(this->*Orig)( Stack, Result );
		return;
	}
	UCanvas* C = (UCanvas*)this;
	const FLOAT S = GNabScale;
	const FLOAT OX = C->OrgX, OY = C->OrgY, CX = C->ClipX, CY = C->ClipY;
	C->OrgX = OX*S; C->OrgY = OY*S; C->ClipX = CX*S; C->ClipY = CY*S;
	GNabSuspend++;
	(this->*Orig)( Stack, Result );
	GNabSuspend--;
	C->OrgX = OX; C->OrgY = OY; C->ClipX = CX; C->ClipY = CY;
}
void FNabUIHost::execWrapDrawActor( FFrame& Stack, RESULT_DECL )        { RunUnscaled( GNabOrigDrawActor, Stack, Result ); }
void FNabUIHost::execWrapDrawClippedActor( FFrame& Stack, RESULT_DECL ) { RunUnscaled( GNabOrigDrawClippedActor, Stack, Result ); }
void FNabUIHost::execWrapDrawPortal( FFrame& Stack, RESULT_DECL )       { RunUnscaled( GNabOrigDrawPortal, Stack, Result ); }

static void NabWrapNatives()
{
	if( GNabOrigDrawActor )
		return;
	GNabOrigDrawActor        = GNatives[467];
	GNabOrigDrawClippedActor = GNatives[471];
	GNabOrigDrawPortal       = GNatives[480];
	GNatives[467] = (Native)&FNabUIHost::execWrapDrawActor;
	GNatives[471] = (Native)&FNabUIHost::execWrapDrawClippedActor;
	GNatives[480] = (Native)&FNabUIHost::execWrapDrawPortal;
}

// native(745) final function float NabScaleBegin(float Scale, optional float MinWidth, optional float MinHeight);
void FNabUIHost::execNabScaleBegin( FFrame& Stack, RESULT_DECL )
{
	P_GET_FLOAT( Scale );
	P_GET_FLOAT_OPTX( MinW, 0.f );
	P_GET_FLOAT_OPTX( MinH, 0.f );
	P_FINISH;
	UCanvas* C = (UCanvas*)this;
	FLOAT E = 1.f;
	if( GNabScale==1.f && Scale>1.001f && C->Viewport && C->Viewport->RenDev )
	{
		E = Scale;
		if( MinW>0.f ) E = Min( E, C->ClipX/MinW );
		if( MinH>0.f ) E = Min( E, C->ClipY/MinH );
		if( E>1.001f )
		{
			NabWrapNatives();
			if( !NabHookDevice( C->Viewport->RenDev ) )
				E = 1.f;
		}
		else
			E = 1.f;
	}
	if( E!=1.f )
	{
		GNabScale  = E;
		GNabSmooth = ( E!=appFloor(E) );
		C->OrgX /= E; C->OrgY /= E; C->ClipX /= E; C->ClipY /= E;
		C->CurX /= E; C->CurY /= E; C->CurYL /= E;
	}
	if( GNabDepth<ARRAY_COUNT(GNabStack) )
		GNabStack[GNabDepth] = E;
	GNabDepth++;
	*(FLOAT*)Result = E;
}

// native(746) final function NabScaleEnd();
void FNabUIHost::execNabScaleEnd( FFrame& Stack, RESULT_DECL )
{
	P_FINISH;
	if( GNabDepth<=0 )
		return;
	GNabDepth--;
	const FLOAT E = GNabDepth<ARRAY_COUNT(GNabStack) ? GNabStack[GNabDepth] : 1.f;
	if( E!=1.f )
	{
		UCanvas* C = (UCanvas*)this;
		C->OrgX *= E; C->OrgY *= E; C->ClipX *= E; C->ClipY *= E;
		C->CurX *= E; C->CurY *= E; C->CurYL *= E;
		GNabScale  = 1.f;
		GNabSmooth = 0;
	}
}

// The native indices (NAB: 745, 746). Another game that includes this file defines its own (DS9 The Fallen: 747, 748).
#ifndef NAB_UISCALE_NATIVE_BEGIN
#define NAB_UISCALE_NATIVE_BEGIN 745
#define NAB_UISCALE_NATIVE_END   746
#endif
static BYTE GNabRegScaleBegin = GRegisterNative( NAB_UISCALE_NATIVE_BEGIN, (Native)&FNabUIHost::execNabScaleBegin );
static BYTE GNabRegScaleEnd   = GRegisterNative( NAB_UISCALE_NATIVE_END, (Native)&FNabUIHost::execNabScaleEnd );
