/*=============================================================================
	DS9Layout: experiment E1 of docs/GATE3_DESIGN.md.

	The Fallen adds variables to engine classes that have native subclasses in OldUnreal 469e
	(Actor, Pawn, Inventory, Texture, ...). Appended in the usual way they shift every native
	subclass away from the offsets the engine's C++ uses. Property offsets are computed when a
	class is linked (UClass::Link), so this library, loaded before any package (LD_PRELOAD),
	wraps that virtual function and

	  1. lets a class that has a C++ implementation link against its superclass's C++ size, so
	     native members keep their offsets;
	  2. moves the game-only variables of the classes named in a table to a block far beyond the
	     largest native class (one block per extended class, stacked along the class tree);
	  3. makes every class at least as large as the blocks it inherits, so script-only
	     subclasses and object allocation follow.

	Table: text file named by DS9_LAYOUT_TABLE, one line per class: "Class Var Var ...", or
	"+Class" for a script class the game inserted above a class that is native in the engine
	(all of its variables are relocated).
	DS9_LAYOUT_LOG=1 prints what was done to stderr.

	Prototype. Needs only Core.h. Not handled: the engine's class size check (patch_engine.py).
=============================================================================*/
#define private public      /* prototype: the pending name of an unregistered object is in UObject::Name */
#define protected public
#include "Core.h"
#undef private
#undef protected
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// The vtable slot of a virtual member function, from a pointer to member (Itanium C++ ABI). x86-64 stores 1 + the vtable
// offset in the pointer; AArch64 stores the plain offset (its "is virtual" bit lives in the adjustment word). Windows: DS9Platform.h.
#if defined(__aarch64__)
#define VSLOT(Ptr) ((*(size_t*)&(Ptr)) / sizeof(void*))
#else
#define VSLOT(Ptr) ((*(size_t*)&(Ptr) - 1) / sizeof(void*))
#endif
#include "../DS9Native/DS9Platform.h"

#define FAR_BASE_ACTOR   6144   /* beyond any native Actor subclass (GameInfo is 5584 bytes; checked at link time) */
#define FAR_BASE_OTHER   6144   /* Texture and other Object subclasses (WaterTexture is 4976 bytes) */
#define FAR_ROOM_ACTOR   2560   /* room for the blocks along one path of the class tree (Actor + Pawn + PlayerPawn ...) */
#define FAR_ROOM_OTHER    512
#define MAX_CLASSES 4096
#define MAX_EXT 64
#define MAX_VARS 96

struct FExt { char Name[64]; char Vars[MAX_VARS][48]; int NumVars; int All; };
struct FInfo { UStruct* S; INT CppSize; INT FarEnd; UBOOL Seen; };

static FExt  GExt[MAX_EXT]; static int GNumExt = 0;
static FInfo GInfo[MAX_CLASSES]; static int GNumInfo = 0;
static void (DS9_CC *GOrigLink)( UClass* DS9_EDX, FArchive&, UBOOL ) = NULL;
static void (DS9_CC *GOrigRegister)( UClass* DS9_EDX ) = NULL;
static void (DS9_CC *GOrigBind)( UClass* DS9_EDX ) = NULL;
static int GUnbound = 0;
static int GTrace = 0;

static bool SameName( const TCHAR* W, const char* A )
{
	for( ; *W && *A; W++, A++ )
	{
		TCHAR a = *W; char b = *A;
		if( a>='A' && a<='Z' ) a += 32;
		if( b>='A' && b<='Z' ) b += 32;
		if( a != (TCHAR)(unsigned char)b ) return false;
	}
	return !*W && !*A;
}
static FInfo& Info( UStruct* S )
{
	for( int i=0; i<GNumInfo; i++ ) if( GInfo[i].S==S ) return GInfo[i];
	if( GNumInfo>=MAX_CLASSES ) { fprintf(stderr,"DS9Layout: class table full\n"); abort(); }
	FInfo& I = GInfo[GNumInfo++]; I.S = S; I.CppSize = 0; I.FarEnd = 0; I.Seen = 0; return I;
}
static FExt* FindExt( UStruct* S )
{
	for( int i=0; i<GNumExt; i++ ) if( SameName( S->GetName(), GExt[i].Name ) ) return &GExt[i];
	return NULL;
}
// The C++ size of the nearest class at or above S that has a C++ implementation.
static INT NativeSizeOf( UStruct* S )
{
	for( ; S; S=S->GetSuperStruct() ) if( Info(S).CppSize ) return Info(S).CppSize;
	return 0;
}
static bool IsActor( UStruct* S )
{
	for( ; S; S=S->GetSuperStruct() ) if( SameName( S->GetName(), "Actor" ) ) return true;
	return false;
}
// Is S a class whose instances carry far blocks: an Actor, a Texture, or a class named in the table?
static bool Extended( UStruct* S )
{
	for( UStruct* A=S; A; A=A->GetSuperStruct() )
		if( SameName( A->GetName(), "Actor" ) || SameName( A->GetName(), "Texture" ) || FindExt( A ) ) return true;
	return false;
}
// The size every instance of such a class has, from the moment the class exists: objects are created before their class is
// (re)linked from a package (the editor's level actors, for one), and an object smaller than its class is destroyed wrongly.
static INT Reserve( UStruct* S ) { return IsActor(S) ? FAR_BASE_ACTOR+FAR_ROOM_ACTOR : FAR_BASE_OTHER+FAR_ROOM_OTHER; }

// A C++ class implemented in this library (DS9Native.cpp). Such classes declare no C++ members, so they have no native
// layout of their own to protect: they link like script classes, after everything they inherit.
static bool Ours( UClass* C )
{
#if DS9_WIN
	HMODULE M = NULL;
	return C->ClassConstructor && GetModuleHandleExA( GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)C->ClassConstructor, &M ) && M==DS9ThisModule();
#else
	Dl_info A, B;
	return C->ClassConstructor && dladdr( (void*)C->ClassConstructor, &A ) && dladdr( (void*)&Ours, &B ) && A.dli_fbase==B.dli_fbase;
#endif
}

static void Narrow( const TCHAR* W, char* Out, int N )
{
	int i=0; for( ; W[i] && i<N-1; i++ ) Out[i] = (char)W[i]; Out[i] = 0;
}

// Cuts in force further up the call stack (a class being linked can make the loader link other classes first).
// A cut is the list slot that was cleared (a field's Next, or a class's Children when its first field goes) and its value.
static UField** GCutAt[256]; static UField* GCutTail[256]; static int GNumCuts = 0;

// "+Inserted Child ..." in the table: the engine's native class Child sits under the script class Inserted in the game.
// The script compiler walks the class tree by superclass, so the tree has to be the game's before it gets there: as
// soon as both class objects exist, Child's superclass is set (when a package is loaded it comes from the package anyway).
static int GReparentsLeft = -1;
static void Reparent()
{
	if( GReparentsLeft<0 ) { GReparentsLeft = 0; for( int e=0; e<GNumExt; e++ ) if( GExt[e].All ) GReparentsLeft += GExt[e].NumVars; }
	if( !GReparentsLeft ) return;
	for( int e=0; e<GNumExt; e++ )
	{
		if( !GExt[e].All ) continue;
		UClass* Inserted = NULL;
		for( TObjectIterator<UClass> It; It; ++It ) if( SameName( It->GetName(), GExt[e].Name ) ) { Inserted = *It; break; }
		if( !Inserted ) continue;
		for( int v=0; v<GExt[e].NumVars; v++ )
		{
			if( !GExt[e].Vars[v][0] ) continue;
			for( TObjectIterator<UClass> It; It; ++It )
				if( SameName( It->GetName(), GExt[e].Vars[v] ) )
				{
					if( It->SuperField!=Inserted && Inserted->SuperField==It->SuperField )
					{
						It->SuperField = Inserted;
						if( GTrace ) fprintf( stderr, "DS9Layout: %s now sits under %s, as in the game\n", GExt[e].Vars[v], GExt[e].Name );
					}
					GExt[e].Vars[v][0] = 0; GReparentsLeft--; break;
				}
		}
	}
}

static void DS9_CC HookLink( UClass* This DS9_EDXP, FArchive& Ar, UBOOL Props )
{
	if( GTrace>2 ) { char N[64]; Narrow( This->GetName(), N, 64 ); fprintf( stderr, "DS9Layout: >link %s props %d size %d defaults %d\n", N, Props, This->PropertiesSize, This->Defaults.Num() ); }
	Reparent();
	// A nested link must see every class whole: undo the cuts of the links in progress, and redo them on the way out.
	int Outer = GNumCuts;
	for( int c=0; c<Outer; c++ ) *GCutAt[c] = GCutTail[c];
	struct FRecut { int N; ~FRecut() { for( int c=0; c<N; c++ ) *GCutAt[c] = NULL; } } Recut = { Outer };
	UStruct* Super = This->GetSuperStruct();
	FInfo&   I     = Info( This );
	// The C++ size of a native class is what its class object holds before a package links it.
	I.Seen = 1;                                              // C++ classes were seen, and sized, by HookRegister
	INT SavedSuper = Super ? Super->PropertiesSize : 0;
	INT Before = This->PropertiesSize;
	// 1. A class with a C++ implementation links against its superclass as the engine's C++ knows it. 469e's Link continues
	//    from the last property the superclass declares (not from its size field), so the superclass's relocated variables,
	//    and everything declared after them, are taken out of its field list for the duration, and the reference lists are
	//    rebuilt afterwards with the full list (a second call without property layout).
	int NumCut = 0;
	if( Props && I.CppSize && Super && NativeSizeOf(Super) )
	{
		Super->PropertiesSize = NativeSizeOf(Super);         // the superclass may be a script class the game put in between
		for( UStruct* A=Super; A && GNumCuts<256; A=A->GetSuperStruct() )     // every ancestor that has relocated variables
		{
			INT Far = IsActor(A) ? FAR_BASE_ACTOR : FAR_BASE_OTHER;
			UField* Prev = NULL;
			for( UField* F=A->Children; F && F->GetOuter()==A; Prev=F, F=F->Next )
			{
				UProperty* P = Cast<UProperty>( F );
				if( P && P->Offset>=Far ) { UField** Slot = Prev ? &Prev->Next : &A->Children; GCutAt[GNumCuts] = Slot; GCutTail[GNumCuts++] = F; *Slot = NULL; NumCut++; break; }
			}
		}
	}
	GOrigLink( This DS9_EDXA, Ar, Props );
	if( NumCut )
	{
		for( int c=Outer; c<GNumCuts; c++ ) *GCutAt[c] = GCutTail[c];
		GNumCuts = Outer;
		GOrigLink( This DS9_EDXA, Ar, 0 );
	}
	if( NumCut && GTrace )
	{
		// does the second call put the inherited relocated variables back into the constructor list (strings, arrays)?
		int Far = 0, All = 0; INT FarAt = IsActor(This) ? FAR_BASE_ACTOR : FAR_BASE_OTHER;
		for( UProperty* P=This->ConstructorLink; P && All<100000; P=P->ConstructorLinkNext ) { All++; if( P->Offset>=FarAt ) Far++; }
		static int Shown = 0;
		if( Shown++<6 ) { char N[64]; Narrow( This->GetName(), N, 64 ); fprintf( stderr, "DS9Layout: %s after relink: %d properties need construction, %d of them relocated\n", N, All, Far ); }
	}
	if( GTrace>1 )
	{
		char N[64], SN[64] = ""; Narrow( This->GetName(), N, 64 ); if( Super ) Narrow( Super->GetName(), SN, 64 );
		INT FirstOwn = -1; for( UField* F=This->Children; F && F->GetOuter()==This; F=F->Next ) { UProperty* P = Cast<UProperty>( F ); if( P ) { FirstOwn = P->Offset; break; } }
		fprintf( stderr, "DS9Layout: link %s (props %d, flags %x, C++ %d) super %s (size given %d, saved %d): size %d -> %d, first own property at %d\n",
			N, Props, (unsigned)This->GetFlags(), I.CppSize, SN, Super ? Super->PropertiesSize : 0, SavedSuper, Before, This->PropertiesSize, FirstOwn );
	}
	if( Super ) Super->PropertiesSize = SavedSuper;
	if( !Props ) return;                                     // registration, or the reference lists being rebuilt

	INT   Inherited = Super ? Info(Super).FarEnd : 0;
	FExt* Ext       = FindExt( This );
	I.FarEnd = Inherited;
	// Only a class with a C++ implementation has a layout to protect; script-only classes link as they are. The exception
	// is a script class the game inserted above a class that is native in the engine ("+Class" in the table): all of its
	// variables are relocated, so that the native class below it still starts where its C++ superclass ends.
	INT Nat = I.CppSize ? I.CppSize : NativeSizeOf( Super );
	if( Ext && (I.CppSize || (Ext->All && Nat)) )
	{
		// 2. The game-only variables. Those the linker appended after the engine's own layout move to the far block, keeping
		//    their layout relative to each other. A game-only bool that the linker packed into spare bits of the engine's last
		//    bit field stays there: it costs nothing and moves nothing.
		#define IS_EXTRA(P) ({ bool X = Ext->All!=0; for( int v=0; v<Ext->NumVars && !X; v++ ) if( SameName( (P)->GetName(), Ext->Vars[v] ) ) { X = true; break; } X; })
		INT NatEnd = NativeSizeOf( Super );
		for( UField* F=This->Children; F && F->GetOuter()==This; F=F->Next )
		{ UProperty* P = Cast<UProperty>( F ); if( P && !IS_EXTRA(P) && P->Offset+P->GetSize()>NatEnd ) NatEnd = P->Offset+P->GetSize(); }
		INT First = 0x7fffffff, Last = 0, Num = 0, Kept = 0;
		for( UField* F=This->Children; F && F->GetOuter()==This; F=F->Next )
		{
			UProperty* P = Cast<UProperty>( F ); if( !P || !IS_EXTRA(P) ) continue;
			if( P->Offset<NatEnd ) { Kept++; continue; }
			if( P->Offset<First ) First = P->Offset; if( P->Offset+P->GetSize()>Last ) Last = P->Offset+P->GetSize(); Num++;
		}
		char N[64]; Narrow( This->GetName(), N, 64 );
		if( NatEnd>Nat ) fprintf( stderr, "DS9Layout: %s: the engine's own layout ends at %d but the C++ class is %d bytes (a game-only variable missing from the table?)\n", N, NatEnd, Nat );
		if( Num )
		{
			INT From  = First & ~15;
			INT Base  = Align( Max<INT>( IsActor(This) ? FAR_BASE_ACTOR : FAR_BASE_OTHER, Inherited ), 16 );
			INT Delta = Base - From;
			for( UField* F=This->Children; F && F->GetOuter()==This; F=F->Next )
			{ UProperty* P = Cast<UProperty>( F ); if( P && IS_EXTRA(P) && P->Offset>=NatEnd ) P->Offset += Delta; }
			I.FarEnd = Align( Base + (Last - From), 16 );
			if( GTrace ) fprintf( stderr, "DS9Layout: %s: %d variables moved to %d..%d, %d kept in spare bits (C++ size %d%s)\n", N, Num, Base, I.FarEnd, Kept, Nat, I.CppSize ? "" : ", inserted script class" );
		}
		This->PropertiesSize = Nat;                            // what remains is the engine's own layout
	}
	if( I.CppSize && I.FarEnd && I.CppSize > (IsActor(This) ? FAR_BASE_ACTOR : FAR_BASE_OTHER) )
		{ char N[64]; Narrow( This->GetName(), N, 64 ); fprintf( stderr, "DS9Layout: %s is %d bytes: the far base is too small\n", N, I.CppSize ); }
	// 3. room for the inherited blocks in every instance (and script subclasses link after them)
	if( This->PropertiesSize < I.FarEnd ) This->PropertiesSize = I.FarEnd;
	if( Extended( This ) )
	{
		if( I.FarEnd > Reserve( This ) ) { char N[64]; Narrow( This->GetName(), N, 64 ); fprintf( stderr, "DS9Layout: %s: blocks end at %d, beyond the reserved %d\n", N, I.FarEnd, Reserve( This ) ); }
		if( This->PropertiesSize < Reserve( This ) ) This->PropertiesSize = Reserve( This );
	}
	// The compiler and the loader keep the class defaults as large as the class.
	INT Have = This->Defaults.Num();
	if( Have && Have<This->PropertiesSize ) This->Defaults.AddZeroed( This->PropertiesSize - Have );
	else if( Have>This->PropertiesSize ) This->Defaults.Remove( This->PropertiesSize, Have - This->PropertiesSize );
	if( GTrace )
	{
		// invariant: nothing a class declares or inherits may end beyond the class
		INT MaxEnd = 0; UProperty* Worst = NULL;
		for( UStruct* A=This; A; A=A->GetSuperStruct() )
			for( UField* F=A->Children; F && F->GetOuter()==A; F=F->Next )
			{ UProperty* P = Cast<UProperty>( F ); if( P && P->Offset+P->GetSize()>MaxEnd ) { MaxEnd = P->Offset+P->GetSize(); Worst = P; } }
		INT D = This->Defaults.Num();
		if( MaxEnd>This->PropertiesSize || (D && D!=This->PropertiesSize) )
		{
			char N[64], W[64] = "", O[64] = ""; Narrow( This->GetName(), N, 64 ); if( Worst ) { Narrow( Worst->GetName(), W, 64 ); Narrow( Worst->GetOuter()->GetName(), O, 64 ); }
			fprintf( stderr, "DS9Layout: INVARIANT %s: size %d, defaults %d, last property ends at %d (%s.%s), inherited block end %d, C++ %d\n", N, This->PropertiesSize, D, MaxEnd, O, W, I.FarEnd, I.CppSize );
		}
	}
	// The engine assumes a subclass is never smaller than its superclass (it copies superclass defaults into subclass
	// defaults). Subclasses that exist already and have not linked since this class grew are brought up to its size now.
	if( I.FarEnd )
		for( TObjectIterator<UClass> It; It; ++It )
			if( *It!=This && It->IsChildOf( This ) && It->PropertiesSize<I.FarEnd )
			{
				It->PropertiesSize = I.FarEnd;
				INT H = It->Defaults.Num(); if( H && H<I.FarEnd ) It->Defaults.AddZeroed( I.FarEnd - H );
				FInfo& C = Info( *It ); if( C.FarEnd<I.FarEnd ) C.FarEnd = I.FarEnd;
			}
}

// A C++ class registers (once, at start-up or when its library is loaded). Its C++ size is what the class object holds now.
// Classes whose instances carry far blocks get their final size here, before the engine builds their default object and
// before any instance exists; the superclass is registered first so that it already has its own.
static void DS9_CC HookRegister( UClass* This DS9_EDXP )
{
	UClass* Sup = (UClass*)This->SuperField;
	if( Sup ) Sup->ConditionalRegister();
	FInfo& I = Info( This ); I.Seen = 1; I.CppSize = Ours( This ) ? 0 : This->PropertiesSize;
	// Under an extended class: sized before the engine builds the default object (it copies the superclass's, which is large).
	bool Pre = Sup && Extended( Sup );
	if( Pre && This->PropertiesSize < Reserve( Sup ) ) This->PropertiesSize = Reserve( Sup );
	GOrigRegister( This DS9_EDXA );
	// An extended root itself (Actor, Texture, a class in the table): it has a name only now.
	if( !Pre && Extended( This ) && This->PropertiesSize < Reserve( This ) )
	{
		INT H = This->Defaults.Num(); This->PropertiesSize = Reserve( This );
		if( H && H<This->PropertiesSize ) This->Defaults.AddZeroed( This->PropertiesSize - H );
	}
}

// The game declares classes `native` that 469e has no C++ class for (CTVE_*, FliTexture, TimeDemo, ...). The engine
// refuses to bind such a class. Their natives are all registered by index, so nothing needs a C++ class object: the
// native flag is dropped while the class binds, and it then inherits its superclass's constructor like any script class.
static void DS9_CC HookBind( UClass* This DS9_EDXP )
{
	if( (This->GetFlags() & RF_Native) && !This->ClassConstructor && !Info(This).CppSize )
	{
		// the flag comes back afterwards: the compiler checks it ("native classes cannot expand non-native classes") and it is saved with the package
		This->ClearFlags( RF_Native ); GUnbound++;
		if( GTrace ) { char N[64]; Narrow( This->GetName(), N, 64 ); fprintf( stderr, "DS9Layout: %s: declared native, no C++ class: bound as a script class\n", N ); }
		GOrigBind( This DS9_EDXA ); This->SetFlags( RF_Native ); return;
	}
	GOrigBind( This DS9_EDXA );
}

static void LoadTable( const char* Path )
{
	FILE* f = fopen( Path, "r" ); if( !f ) { fprintf( stderr, "DS9Layout: cannot read %s\n", Path ); return; }
	static char Line[16384];
	while( fgets( Line, sizeof Line, f ) && GNumExt<MAX_EXT )
	{
		char* Tok = strtok( Line, " \t\r\n" ); if( !Tok || *Tok=='#' ) continue;
		FExt& E = GExt[GNumExt++]; E.All = (*Tok=='+'); strncpy( E.Name, Tok + E.All, 63 ); E.NumVars = 0;
		while( (Tok = strtok( NULL, " \t\r\n" )) && E.NumVars<MAX_VARS ) strncpy( E.Vars[E.NumVars++], Tok, 47 );
	}
	fclose( f );
}

#if DS9_WIN
// The folders made by windows-package.sh up to v0.1.6 have the user settings as DS9User.ini and no DefUser.ini; without
// USERINI= 469e's appInit reads User.ini and stops when there is neither. The library is loaded before appInit runs: give
// such a folder its User.ini (a copy; never over an existing file).
static void DS9UserIni()
{
	wchar_t Dir[MAX_PATH], From[MAX_PATH + 16], To[MAX_PATH + 16];
	DWORD N = GetModuleFileNameW( DS9ThisModule(), Dir, MAX_PATH );
	if( !N || N>=MAX_PATH ) return;
	while( N && Dir[N-1]!=L'\\' && Dir[N-1]!=L'/' ) N--;
	Dir[N] = 0;
	swprintf( From, MAX_PATH + 16, L"%lsDS9User.ini", Dir ); swprintf( To, MAX_PATH + 16, L"%lsUser.ini", Dir );
	if( GetFileAttributesW( From )!=INVALID_FILE_ATTRIBUTES && CopyFileW( From, To, TRUE ) && DS9OpenLog() )   // (constructors may run before GDS9LogOpen)
		fprintf( stderr, "DS9Layout: User.ini made from DS9User.ini\n" );
}
#endif

__attribute__((constructor)) static void DS9LayoutInit()
{
#if DS9_WIN
	DS9UserIni();
#endif
	const char* Table = getenv( "DS9_LAYOUT_TABLE" );
#if DS9_WIN
	static char Default[MAX_PATH + 32];                    // DS9.exe: System\DS9Layout.txt next to the library
	if( !Table ) { snprintf( Default, sizeof Default, "%sDS9Layout.txt", DS9ModuleDir() ); Table = Default; }
#endif
	if( !Table ) return;
	GTrace = getenv( "DS9_LAYOUT_LOG" ) ? atoi( getenv( "DS9_LAYOUT_LOG" ) ) : 0;
	LoadTable( Table );
	// The vtable slot of the virtual Link, from the pointer to member (Itanium ABI: 1 + offset for virtual functions).
	typedef void (UStruct::*FLinkPtr)( FArchive&, UBOOL );
	FLinkPtr Ptr = &UStruct::Link; size_t Slot = VSLOT(Ptr);
	void** VTable = *(void***)UClass::StaticClass();            // the class object of "Class" is itself a UClass
#if DS9_WIN
	// Windows: the script compiler (Editor.dll) calls UClass::Link directly, past the vtable: the function itself is hooked.
	GOrigLink = (void(DS9_CC *)(UClass* DS9_EDX,FArchive&,UBOOL))DS9InlineHook( DS9Sym( NULL, "Core.dll", "?Link@UClass@@UAEXAAVFArchive@@H@Z" ), (void*)HookLink );
	if( !GOrigLink ) { fprintf( stderr, "DS9Layout: UClass::Link cannot be hooked\n" ); abort(); }
#else
	DS9MakeWritable( &VTable[Slot], sizeof(void*) );
	GOrigLink = (void(DS9_CC *)(UClass* DS9_EDX,FArchive&,UBOOL))VTable[Slot];
	((void* volatile*)VTable)[Slot] = (void*)HookLink;     // volatile: see DS9SwapSlot in DS9Native.cpp
#endif
	typedef void (UObject::*FRegPtr)(); FRegPtr RPtr = &UObject::Register; size_t RSlot = VSLOT(RPtr);
	DS9MakeWritable( &VTable[RSlot], sizeof(void*) );
	GOrigRegister = (void(DS9_CC *)(UClass* DS9_EDX))VTable[RSlot];
	((void* volatile*)VTable)[RSlot] = (void*)HookRegister;
	typedef void (UField::*FBindPtr)(); FBindPtr BPtr = &UField::Bind; size_t BSlot = VSLOT(BPtr);
	DS9MakeWritable( &VTable[BSlot], sizeof(void*) );
	GOrigBind = (void(DS9_CC *)(UClass* DS9_EDX))VTable[BSlot]; ((void* volatile*)VTable)[BSlot] = (void*)HookBind;
	if( GTrace ) fprintf( stderr, "DS9Layout: %d classes in the table; UClass::Link (vtable slot %d) and UClass::Register (slot %d) wrapped\n", GNumExt, (int)Slot, (int)RSlot );
}
