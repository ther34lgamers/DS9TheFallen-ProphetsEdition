/*=============================================================================
	DS9Platform.h: what differs between the Linux / Android build of the library (a shared object preloaded into
	469e's process, the Itanium C++ ABI) and the 32-bit Windows build (DS9Layout.dll, loaded into the game by
	DS9.exe before the game's main thread runs; the Microsoft C++ ABI, clang-cl). Included after Core.h / Engine.h.

	* Calling convention of functions that replace C++ member functions (vtable slots, hooks): on Windows a member
	  function is __thiscall (this in ECX, the arguments on the stack, the callee pops them); a __fastcall function
	  with an unused second register argument has the same contract. So such replacements are declared
	      ReturnType DS9_CC Name( Class* This DS9_EDXP, args... )      and called      Real( This DS9_EDXA, args... )
	  and pointers to them are   ReturnType (DS9_CC *)( Class* This DS9_EDX, args... ). On Linux these are empty.
	* VSLOT( pointer to member ): the vtable slot of a virtual member function. Itanium: the pointer holds 1 + the
	  byte offset (x86-64) or the offset (AArch64). Microsoft: the pointer is the address of a "vcall thunk"
	  (mov eax,[ecx]; jmp [eax+offset]), read here.
	* macOS (DS9_MAC) is the Linux build (Itanium ABI) in OldUnreal's statically linked app: DS9Next / DS9_MAC_REPLACE below.
	* DS9MakeWritable( address, bytes ): mprotect / VirtualProtect / vm_protect (data only on the Mac).
	* DS9ForEachModulePointer( value, callback ): every pointer-sized word in the writable or read-only data of the
	  engine modules (and this library) that holds value: the vtable slots of a function (dl_iterate_phdr / the PE
	  sections).
	* DS9Sym( linux symbol, windows module, windows decorated name ): an exported function or variable of the engine.
	* DS9InlineHook( target, replacement ): on Windows, for a non-virtual engine function that has to be replaced
	  everywhere (the Linux build interposes the symbol): the first instructions are moved to a trampoline (returned:
	  call it to run the original) and replaced by a jump.
	* stderr goes to System\DS9Native.log on Windows (a GUI process has no console).
=============================================================================*/
#ifndef DS9_PLATFORM_H
#define DS9_PLATFORM_H

// A map key for an object, hashed by its address. TMap<UObject*,...> hashes a key by reading the object (its index): an
// entry left for an object that is gone (an actor of the previous level) makes the next rehash read freed memory, which
// Windows faults on (M11_KiraL1, 2026-11-28).
template<class T> struct TDS9Key
{
	T* P;
	TDS9Key( T* InP=NULL ) : P( InP ) {}
	operator T*() const { return P; }
	bool operator==( const TDS9Key& O ) const { return P==O.P; }
};
template<class T> inline DWORD GetTypeHash( const TDS9Key<T>& K )
{
	const QWORD V = (QWORD)(PTRINT)K.P; return (DWORD)(V >> 4) ^ (DWORD)(V >> 32);
}

#if defined(_WIN32)
#define DS9_WIN 1
#define DS9_CC __fastcall
#define DS9_EDX , void*
#define DS9_EDXP , void* /*edx*/
#define DS9_EDXA , (void*)0
#else
#define DS9_WIN 0
#define DS9_CC
#define DS9_EDX
#define DS9_EDXP
#define DS9_EDXA
#endif

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

// A struct parameter the engine's C++ takes by value (FVector, FCoords, FURL): 469e's Linux / Android builds pass a pointer to
// a copy (their g++ saw a copy constructor), Windows the value on the stack (the callee owns it). A replacement declares it
// DS9_BYVAL(FVector) Name and reaches it with DS9_BV_PTR(Name); a call into the engine passes a local with DS9_BV_ARG(Local).
#if DS9_WIN
#define DS9_BYVAL(T) T
#define DS9_BV_PTR(x) (&(x))
#define DS9_BV_ARG(x) (x)
#else
#define DS9_BYVAL(T) T*
#define DS9_BV_PTR(x) (x)
#define DS9_BV_ARG(x) (&(x))
#endif

// The vtable (slot 0) of an engine class: DS9_VTABLE( ULevel, _ZTV6ULevel ); the Itanium symbol is declared at file scope
// with DS9_DECLARE_VTABLE( _ZTV6ULevel ) (nothing on Windows, where the table is found by its exported name).
#if DS9_WIN
#define DS9_DECLARE_VTABLE(Itanium)
#define DS9_VTABLE(Class, Itanium) DS9WinVTable( "??_7" #Class "@@6B@" )
#else
#define DS9_DECLARE_VTABLE(Itanium) extern void* Itanium[];
#define DS9_VTABLE(Class, Itanium) (Itanium + 2)
#endif

#if DS9_WIN
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
// the wall clock in seconds (log lines that are matched against screenshots taken by it)
static double DS9WallSeconds() { struct timespec T; return timespec_get( &T, TIME_UTC ) ? T.tv_sec + T.tv_nsec*1e-9 : 0.0; }
#ifndef strcasecmp
#define strcasecmp _stricmp
#define strncasecmp _strnicmp
#define strtok_r strtok_s
#endif

// The vtable slot read from a Microsoft vcall thunk (after any incremental-link jump)
static size_t DS9VSlotFromThunk( const unsigned char* C )
{
	for( int i=0; i<4 && C[0]==0xE9; i++ ) C = C + 5 + *(const int*)(C+1);
	if( C[0]==0x8B && C[1]==0x01 && C[2]==0xFF )                   // mov eax,[ecx]; jmp [eax+...]
	{
		if( C[3]==0x20 ) return 0;
		if( C[3]==0x60 ) return (size_t)(C[4] / 4);
		if( C[3]==0xA0 ) return (size_t)(*(const int*)(C+4) / 4);
	}
	if( C[0]==0x8B && C[1]==0x01 && C[2]==0x8B )                   // mov eax,[ecx]; mov eax,[eax+N]; jmp eax
	{
		if( C[3]==0x00 && C[4]==0xFF && C[5]==0xE0 ) return 0;
		if( C[3]==0x40 && C[5]==0xFF && C[6]==0xE0 ) return (size_t)(C[4] / 4);
		if( C[3]==0x80 && C[8]==0xFF && C[9]==0xE0 ) return (size_t)(*(const int*)(C+4) / 4);
	}
	fprintf( stderr, "DS9Platform: unknown vcall thunk %02x %02x %02x %02x %02x %02x\n", C[0], C[1], C[2], C[3], C[4], C[5] ); fflush( stderr );
	abort(); return 0;
}
#undef VSLOT
#define VSLOT(Ptr) DS9VSlotFromThunk( *(const unsigned char**)&(Ptr) )

static void DS9MakeWritable( void* At, size_t Bytes )
{
	DWORD Old; VirtualProtect( At, Bytes, PAGE_EXECUTE_READWRITE, &Old );
}

// This library's own module (for scans that include it)
static HMODULE DS9ThisModule()
{
	static HMODULE M = NULL;
	if( !M ) GetModuleHandleExA( GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)&DS9ThisModule, &M );
	return M;
}

// Calls Fn( slot address ) for every pointer-sized word of the data sections of Engine.dll, Core.dll, Render.dll and this
// library that holds Value. Returns the count.
template<class F> static int DS9ForEachModulePointer( void* Value, F Fn )
{
	const char* Names[] = { "Engine.dll", "Core.dll", "Render.dll", NULL };
	HMODULE Mods[8]; int N = 0;
	for( int i=0; i<3; i++ ) { HMODULE H = GetModuleHandleA( Names[i] ); if( H ) Mods[N++] = H; }
	Mods[N++] = DS9ThisModule();
	int Count = 0;
	for( int m=0; m<N; m++ )
	{
		BYTE* Base = (BYTE*)Mods[m];
		IMAGE_NT_HEADERS* Nt = (IMAGE_NT_HEADERS*)(Base + ((IMAGE_DOS_HEADER*)Base)->e_lfanew);
		IMAGE_SECTION_HEADER* S = IMAGE_FIRST_SECTION( Nt );
		for( int s=0; s<Nt->FileHeader.NumberOfSections; s++, S++ )
		{
			if( S->Characteristics & IMAGE_SCN_MEM_EXECUTE ) continue;
			void** From = (void**)(Base + S->VirtualAddress); void** To = (void**)(Base + S->VirtualAddress + (S->Misc.VirtualSize & ~3u));
			for( void** At = From; At<To; At++ ) if( *At==Value ) { Fn( At ); Count++; }
		}
	}
	return Count;
}

// Puts Fn into every vtable slot (data word) of Engine.dll, Core.dll, Render.dll and this library that holds Real.
static int DS9ReplaceInVTables( void* Real, void* Fn )
{
	return DS9ForEachModulePointer( Real, [Fn]( void** At ) { DS9MakeWritable( At, sizeof(void*) ); *(void* volatile*)At = Fn; } );
}

static void* DS9Sym( const char* /*Linux*/, const char* Module, const char* Decorated )
{
	HMODULE H = GetModuleHandleA( Module ); return H ? (void*)GetProcAddress( H, Decorated ) : NULL;
}
// (a class with a second base, ULevel or UGameEngine, has one table per base: the UObject one is the class's own)
static void** DS9WinVTable( const char* Decorated )
{
	void** T = (void**)DS9Sym( NULL, "Engine.dll", Decorated ); if( !T ) T = (void**)DS9Sym( NULL, "Core.dll", Decorated );
	char Primary[256]; size_t L = strlen( Decorated );
	if( !T && L>2 && L<200 && !strcmp( Decorated + L - 2, "B@" ) )
	{
		snprintf( Primary, sizeof Primary, "%.*sBUObject@@@", (int)(L - 2), Decorated );
		T = (void**)DS9Sym( NULL, "Engine.dll", Primary ); if( !T ) T = (void**)DS9Sym( NULL, "Core.dll", Primary );
	}
	if( !T ) { fprintf( stderr, "DS9Platform: vtable %s not found\n", Decorated ); fflush( stderr ); abort(); }
	return T;
}

// The length of one x86 instruction, for the instructions function prologues of this engine start with (enough to move 5
// bytes to a trampoline); 0 for one it does not know (no hook then).
static int DS9InsnLength( const unsigned char* C )
{
	int P = 0; while( C[P]==0x66 || C[P]==0x64 ) P++;                     // operand size, FS
	unsigned char Op = C[P];
	auto ModRM = []( const unsigned char* M ) -> int                        // bytes of ModRM + SIB + displacement
	{
		int Mod = M[0] >> 6, Rm = M[0] & 7, L = 1;
		if( Mod!=3 && Rm==4 ) { L++; if( Mod==0 && (M[1] & 7)==5 ) L += 4; }
		if( Mod==0 && Rm==5 ) L += 4; else if( Mod==1 ) L += 1; else if( Mod==2 ) L += 4;
		return L;
	};
	if( Op>=0x50 && Op<=0x5F ) return P + 1;                                // push / pop reg
	if( Op==0x6A ) return P + 2;                                            // push imm8
	if( Op==0x68 ) return P + 5;                                            // push imm32
	if( Op>=0xB8 && Op<=0xBF ) return P + 5;                                // mov reg, imm32
	if( Op==0xA1 || Op==0xA3 ) return P + 5;                                // mov eax, [moffs]
	if( Op==0x8B || Op==0x89 || Op==0x33 || Op==0x31 || Op==0x2B || Op==0x29 || Op==0x03 || Op==0x01 || Op==0x85 || Op==0x3B || Op==0x39 || Op==0x8D || Op==0x0B || Op==0x09 || Op==0x23 || Op==0x21 )
		return P + 1 + ModRM( C + P + 1 );
	if( Op==0x83 ) return P + 1 + ModRM( C + P + 1 ) + 1;                   // op r/m32, imm8
	if( Op==0x81 ) return P + 1 + ModRM( C + P + 1 ) + 4;                   // op r/m32, imm32
	if( Op==0xC7 ) return P + 1 + ModRM( C + P + 1 ) + 4;                   // mov r/m32, imm32
	if( Op==0xD9 || Op==0xDD || Op==0xFF ) return P + 1 + ModRM( C + P + 1 ); // fld/fst, inc/push r/m
	if( Op==0x90 || Op==0xCC ) return P + 1;
	return 0;
}

static void* DS9InlineHook( void* Target, void* Replacement )
{
	unsigned char* T = (unsigned char*)Target; if( !T ) return NULL;
	for( int i=0; i<4 && T[0]==0xE9; i++ ) T = T + 5 + *(int*)(T+1);    // an import / incremental-link jump: hook its destination
	int Len = 0;
	while( Len<5 ) { int L = DS9InsnLength( T + Len ); if( !L ) { fprintf( stderr, "DS9Platform: cannot hook %p (instruction %02x at +%d)\n", T, T[Len], Len ); return NULL; } Len += L; }
	unsigned char* Tramp = (unsigned char*)VirtualAlloc( NULL, 64, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE );
	memcpy( Tramp, T, Len ); Tramp[Len] = 0xE9; *(int*)(Tramp + Len + 1) = (int)((T + Len) - (Tramp + Len + 5));
	DS9MakeWritable( T, Len );
	T[0] = 0xE9; *(int*)(T+1) = (int)((unsigned char*)Replacement - (T + 5)); for( int i=5; i<Len; i++ ) T[i] = 0x90;
	FlushInstructionCache( GetCurrentProcess(), T, Len );
	return Tramp;
}

// Replaces Module's import of Function (from the DLL named Dll) with Fn and returns the old address (NULL: not imported).
static void* DS9PatchImport( HMODULE Module, const char* Dll, const char* Function, void* Fn )
{
	BYTE* Base = (BYTE*)Module; if( !Base ) return NULL;
	IMAGE_NT_HEADERS* Nt = (IMAGE_NT_HEADERS*)(Base + ((IMAGE_DOS_HEADER*)Base)->e_lfanew);
	IMAGE_DATA_DIRECTORY& Dir = Nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT];
	if( !Dir.VirtualAddress ) return NULL;
	for( IMAGE_IMPORT_DESCRIPTOR* D = (IMAGE_IMPORT_DESCRIPTOR*)(Base + Dir.VirtualAddress); D->Name; D++ )
	{
		if( _stricmp( (const char*)(Base + D->Name), Dll ) ) continue;
		IMAGE_THUNK_DATA* Names = (IMAGE_THUNK_DATA*)(Base + (D->OriginalFirstThunk ? D->OriginalFirstThunk : D->FirstThunk));
		IMAGE_THUNK_DATA* Addrs = (IMAGE_THUNK_DATA*)(Base + D->FirstThunk);
		for( ; Names->u1.AddressOfData; Names++, Addrs++ )
		{
			if( IMAGE_SNAP_BY_ORDINAL( Names->u1.Ordinal ) ) continue;
			IMAGE_IMPORT_BY_NAME* N = (IMAGE_IMPORT_BY_NAME*)(Base + Names->u1.AddressOfData);
			if( strcmp( (const char*)N->Name, Function ) ) continue;
			void* Old = (void*)Addrs->u1.Function;
			DS9MakeWritable( &Addrs->u1.Function, sizeof(void*) ); *(void* volatile*)&Addrs->u1.Function = Fn;
			return Old;
		}
	}
	return NULL;
}

// The folder of this library (System\, with a trailing backslash): its log and the layout table are found there whatever
// the current folder is when the game starts.
inline const char* DS9ModuleDir()
{
	static char Dir[MAX_PATH] = "";
	if( !Dir[0] )
	{
		DWORD N = GetModuleFileNameA( DS9ThisModule(), Dir, MAX_PATH );
		while( N && Dir[N-1]!='\\' && Dir[N-1]!='/' ) N--;
		Dir[N] = 0;
	}
	return Dir;
}
// stderr into System\DS9Native.log, once (the first of this library's files to initialize opens it). DS9_NO_LOGFILE=1: no log.
inline bool DS9OpenLog()
{
	static bool Open = false;
	if( !Open && !getenv( "DS9_NO_LOGFILE" ) )
	{
		char Path[MAX_PATH + 32]; snprintf( Path, sizeof Path, "%sDS9Native.log", DS9ModuleDir() );
		freopen( Path, "w", stderr ); setvbuf( stderr, NULL, _IONBF, 0 );
	}
	Open = true; return Open;
}
static bool GDS9LogOpen = DS9OpenLog();

// What the executable imports (DS9.exe is 469e's UnrealTournament.exe with this import added: tools/pe_add_import.py)
extern "C" __declspec(dllexport) inline void DS9LayoutAnchor() {}

#else  // Linux, Android, macOS

#include <sys/mman.h>
#include <sys/time.h>
#include <dlfcn.h>
#include <unistd.h>
#if !defined(__APPLE__)
#include <link.h>
#endif
// the wall clock in seconds (log lines that are matched against screenshots taken by it). gettimeofday, not clock_gettime:
// that one is GLIBC_2.17 on x86-64, and 469e's Linux engine (so the release build of this library) needs no more than 2.14
static double DS9WallSeconds() { struct timeval T; gettimeofday( &T, NULL ); return T.tv_sec + T.tv_usec * 1e-6; }
#if defined(__APPLE__)
#define DS9_MAC 1
#include <mach/mach.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <mach-o/nlist.h>
// (data only: __DATA_CONST's vtables and import pointers; code pages are never written on the Mac, see DS9MacReplace)
static void DS9MakeWritable( void* At, size_t Bytes )
{
	vm_address_t A = (vm_address_t)At & ~(vm_address_t)(vm_page_size-1);
	vm_protect( mach_task_self(), A, (vm_address_t)At + Bytes - A, 0, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY );
}
#else
#define DS9_MAC 0
static void DS9MakeWritable( void* At, size_t Bytes )
{
	long Page = sysconf( _SC_PAGESIZE ); size_t A = (size_t)At & ~(size_t)(Page-1);
	mprotect( (void*)A, (size_t)At + Bytes - A, PROT_READ|PROT_WRITE );
}
#endif
static void* DS9Sym( const char* Linux, const char* /*Module*/, const char* /*Decorated*/ ) { return dlsym( RTLD_DEFAULT, Linux ); }

#if DS9_MAC
// macOS: the address of a symbol of the executable it does not export (FFrameTracker::GFrameTracker): its symbol table, which
// __LINKEDIT maps. Name without the leading underscore, as on Linux. NULL when it has no such symbol. Undefined: whether the
// executable imports Name (non-NULL if so).
static void* DS9MacSymbol( const char* Name, bool Undefined = false )
{
	for( uint32_t i = 0; i < _dyld_image_count(); i++ )
	{
		const mach_header_64* M = (const mach_header_64*)_dyld_get_image_header( i );
		if( !M || M->filetype!=MH_EXECUTE ) continue;
		intptr_t Slide = _dyld_get_image_vmaddr_slide( i );
		const segment_command_64* Link = NULL; const symtab_command* Tab = NULL;
		const load_command* C = (const load_command*)(M + 1);
		for( uint32_t c = 0; c < M->ncmds; c++, C = (const load_command*)((const char*)C + C->cmdsize) )
			if( C->cmd==LC_SEGMENT_64 && !strcmp( ((const segment_command_64*)C)->segname, "__LINKEDIT" ) ) Link = (const segment_command_64*)C;
			else if( C->cmd==LC_SYMTAB ) Tab = (const symtab_command*)C;
		if( !Link || !Tab ) return NULL;
		const char* Base = (const char*)(Link->vmaddr + Slide - Link->fileoff);
		const nlist_64* Syms = (const nlist_64*)(Base + Tab->symoff); const char* Strs = Base + Tab->stroff;
		for( uint32_t k = 0; k < Tab->nsyms; k++ )
			if( (Syms[k].n_type & N_TYPE)==(Undefined ? N_UNDF : N_SECT) && Syms[k].n_un.n_strx && Strs[Syms[k].n_un.n_strx]=='_'
			&&  !strcmp( Strs + Syms[k].n_un.n_strx + 1, Name ) )
				return Undefined ? (void*)M : (void*)(Syms[k].n_value + Slide);
		return NULL;
	}
	return NULL;
}
#define DS9_MAC_SYMBOL(Type, Name) (*(Type*)DS9MacSymbol( Name ))

// macOS: the engine is OldUnreal's statically linked executable. Fn( slot ) for every pointer-sized word of the data segments
// (__DATA, __DATA_CONST) of the executable and of this library that holds Value. Returns the count.
template<class F> static int DS9ForEachModulePointer( void* Value, F Fn )
{
	Dl_info Me; static char Anchor; dladdr( (void*)&Anchor, &Me );
	int Count = 0;
	for( uint32_t i = 0; i < _dyld_image_count(); i++ )
	{
		const mach_header_64* M = (const mach_header_64*)_dyld_get_image_header( i );
		if( !M || (M->filetype!=MH_EXECUTE && (const void*)M!=Me.dli_fbase) ) continue;
		intptr_t Slide = _dyld_get_image_vmaddr_slide( i );
		const load_command* C = (const load_command*)(M + 1);
		for( uint32_t c = 0; c < M->ncmds; c++, C = (const load_command*)((const char*)C + C->cmdsize) )
		{
			if( C->cmd!=LC_SEGMENT_64 ) continue;
			const segment_command_64* S = (const segment_command_64*)C;
			if( strncmp( S->segname, "__DATA", 6 ) ) continue;
			void** From = (void**)(S->vmaddr + Slide); void** To = (void**)(S->vmaddr + Slide + S->vmsize);
			for( void** At = From; At<To; At++ ) if( *At==Value ) { Fn( At ); Count++; }
		}
	}
	return Count;
}
static int DS9ReplaceInVTables( void* Real, void* Fn )
{
	return DS9ForEachModulePointer( Real, [Fn]( void** At ) { DS9MakeWritable( At, sizeof(void*) ); *(void* volatile*)At = Fn; } );
}

// The Linux build replaces engine and library functions by defining their symbols (interposition) and reaches the originals
// with dlsym( RTLD_NEXT ). On the Mac neither works: the engine is one executable whose calls are direct, and a process may not
// write to its code. So:
// * an engine function DS9 replaces has a jump patched into the executable on disk (tools/macos/mac_hook_patch.py,
//   mac-hooks.txt) through a slot that DS9Boot.dylib (src/native/common/MacBoot.cpp) makes live: MacHookInstall puts the
//   replacement there and returns a trampoline (the original);
// * a function of another library the executable imports (OpenAL, SDL2: the al* and SDL_* replacements) is replaced in the
//   executable's import pointers (data), as DS9PatchImport does on Windows.
// DS9_MAC_REPLACE( name, replacement ) beside the replacement installs it as the library loads (DS9Boot loads it at appInit,
// before any package); DS9Next( name ) is the original. On Linux DS9_MAC_REPLACE is nothing and DS9Next is dlsym( RTLD_NEXT ).
struct FDS9MacReplaced { const char* Name; void* Original; };
inline FDS9MacReplaced GDS9MacReplaced[64]; inline int GDS9MacReplacedNum = 0;     // (one table for the library)
static int DS9MacReplace( const char* Name, void* Fn )
{
	typedef void* (*FInstall)( const char*, void* );
	static FInstall Install = (FInstall)dlsym( RTLD_DEFAULT, "MacHookInstall" );
	void* Original = NULL; int Where = 0;
	if( Install && dlsym( RTLD_DEFAULT, Name ) && strncmp( Name, "al", 2 ) && strncmp( Name, "SDL_", 4 ) )
		{ Original = Install( Name, Fn ); Where = 1; }
	else if( void* Real = dlsym( RTLD_DEFAULT, Name ) )
		{ if( DS9ReplaceInVTables( Real, Fn ) ) Original = Real; Where = 2; }
	if( Original && GDS9MacReplacedNum < 64 ) GDS9MacReplaced[GDS9MacReplacedNum++] = { Name, Original };
	// (OpenAL's and SDL's functions in a program that does not use them, as UCC: nothing to replace)
	bool Unused = Where!=1 && (!strncmp( Name, "al", 2 ) || !strncmp( Name, "SDL_", 4 )) && !DS9MacSymbol( Name, true );
	if( !Original && !Unused ) fprintf( stderr, "DS9Platform: %s not replaced (%s)\n", Name, !Install ? "no DS9Boot" : Where==1 ? "no hook" : Where==2 ? "not imported" : "no symbol" );
	return Original!=NULL;
}
static void* DS9Next( const char* Name )
{
	for( int i = 0; i < GDS9MacReplacedNum; i++ ) if( !strcmp( GDS9MacReplaced[i].Name, Name ) ) return GDS9MacReplaced[i].Original;
	return dlsym( RTLD_DEFAULT, Name );
}
#define DS9_MAC_CAT2(A, B) A##B
#define DS9_MAC_CAT(A, B) DS9_MAC_CAT2(A, B)
#define DS9_MAC_REPLACE(Name, Fn) static const int DS9_MAC_CAT(GDS9MacReplace_, __COUNTER__) = DS9MacReplace( Name, (void*)(Fn) );
#else
static void* DS9Next( const char* Name ) { return dlsym( RTLD_NEXT, Name ); }
#define DS9_MAC_REPLACE(Name, Fn)
// Puts Fn into every pointer-sized word of the writable segments of Engine.so and of this library that holds Real (the
// vtable slots of a virtual function). Returns the count.
static int DS9ReplaceInVTables( void* Real, void* Fn )
{
	Dl_info Me; static char Anchor; dladdr( (void*)&Anchor, &Me );
	struct Scan { void* Real; void* Fn; const char* Mine; int Patched; } S = { Real, Fn, Me.dli_fname, 0 };
	struct L { static int Each( struct dl_phdr_info* Info, size_t, void* Data ) {
		Scan& S = *(Scan*)Data; const char* N = Info->dlpi_name; size_t Len = N ? strlen( N ) : 0;
		if( !(Len>=9 && !strcmp( N + Len - 9, "Engine.so" )) && !(S.Mine && !strcmp( N, S.Mine )) ) return 0;
		for( int h=0; h<Info->dlpi_phnum; h++ )
		{
			const ElfW(Phdr)& P = Info->dlpi_phdr[h];
			if( P.p_type!=PT_LOAD || !(P.p_flags & PF_W) ) continue;
			void** From = (void**)(Info->dlpi_addr + P.p_vaddr); void** To = (void**)(Info->dlpi_addr + P.p_vaddr + P.p_memsz);
			for( void** At = From; At<To; At++ )
				if( *At==S.Real ) { DS9MakeWritable( At, sizeof(void*) ); *(void* volatile*)At = S.Fn; S.Patched++; }
		}
		return 0; } };
	dl_iterate_phdr( L::Each, &S );
	return S.Patched;
}
#endif

#endif
#endif
