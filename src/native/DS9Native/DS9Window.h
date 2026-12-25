/*=============================================================================
	DS9Window.h: the game's window title and icon on Linux (included by DS9Native.cpp).

	469e's SDLDrv names its window "<Product> - Version: 469e (Build date: ...)" with UT's Product text ("Unreal Tournament"),
	and gives it no icon. Preloaded, this library defines SDL_CreateWindow and SDL_SetWindowTitle, so SDLDrv's calls come here
	first: the title becomes the game's [General] Product of DS9.int ("DS9: The Fallen", set by scripts/install-localization.sh;
	the same text the Windows version's window shows, as WinDrv reads it for DS9.exe), and a new window gets the icon named by
	DS9_WINDOW_ICON (a BMP the Linux launcher makes from the player's DS9.exe: tools/game_icon.py). The real functions are found
	with dlsym(RTLD_NEXT). Windows does none of this (WinDrv takes title and icon from DS9.int and DS9.exe's resources).
=============================================================================*/
#if !DS9_WIN
#include <dlfcn.h>

// the game's window title: DS9.int [General] Product, in UTF-8 (SDL's encoding)
static const char* DS9WindowTitle()
{
	static char Title[256] = "";
	if( !Title[0] )
	{
		const TCHAR* P = Localize( TEXT("General"), TEXT("Product"), TEXT("DS9"), NULL, 1 );
		if( !P || !P[0] || P[0]=='<' ) P = TEXT("DS9: The Fallen");         // (no DS9.int: Localize's "<?int?...?>")
		INT N = 0;
		for( ; *P && N<(INT)sizeof(Title)-5; P++ )
		{
			DWORD C = (DWORD)*P;
			if( C<0x80 ) Title[N++] = (char)C;
			else if( C<0x800 ) { Title[N++] = (char)(0xC0 | (C>>6)); Title[N++] = (char)(0x80 | (C & 0x3F)); }
			else if( C<0x10000 ) { Title[N++] = (char)(0xE0 | (C>>12)); Title[N++] = (char)(0x80 | ((C>>6) & 0x3F)); Title[N++] = (char)(0x80 | (C & 0x3F)); }
			else { Title[N++] = (char)(0xF0 | (C>>18)); Title[N++] = (char)(0x80 | ((C>>12) & 0x3F)); Title[N++] = (char)(0x80 | ((C>>6) & 0x3F)); Title[N++] = (char)(0x80 | (C & 0x3F)); }
		}
		Title[N] = 0;
	}
	return Title;
}

extern "C" void* SDL_CreateWindow( const char* Title, int X, int Y, int W, int H, unsigned Flags );
DS9_MAC_REPLACE( "SDL_CreateWindow", SDL_CreateWindow )
extern "C" void* SDL_CreateWindow( const char* Title, int X, int Y, int W, int H, unsigned Flags )
{
	typedef void* (*FCreate)( const char*, int, int, int, int, unsigned );
	static FCreate Real = (FCreate)DS9Next( "SDL_CreateWindow" );
	if( !Real ) return NULL;
	void* Window = Real( DS9WindowTitle(), X, Y, W, H, Flags );
	const char* Icon = getenv( "DS9_WINDOW_ICON" );
	if( Window && Icon && Icon[0] )
	{	// SDL_LoadBMP is a macro: SDL_LoadBMP_RW( SDL_RWFromFile( file, "rb" ), 1 )
		typedef void* (*FFrom)( const char*, const char* ); typedef void* (*FLoad)( void*, int );
		typedef void (*FSet)( void*, void* ); typedef void (*FFree)( void* );
		FFrom From = (FFrom)dlsym( RTLD_DEFAULT, "SDL_RWFromFile" ); FLoad Load = (FLoad)dlsym( RTLD_DEFAULT, "SDL_LoadBMP_RW" );
		FSet Set = (FSet)dlsym( RTLD_DEFAULT, "SDL_SetWindowIcon" ); FFree Free = (FFree)dlsym( RTLD_DEFAULT, "SDL_FreeSurface" );
		void* RW = From ? From( Icon, "rb" ) : NULL;
		void* Surface = (RW && Load) ? Load( RW, 1 ) : NULL;
		if( Surface && Set ) Set( Window, Surface );
		if( Surface && Free ) Free( Surface );
	}
	return Window;
}

extern "C" void SDL_SetWindowTitle( void* Window, const char*  );
DS9_MAC_REPLACE( "SDL_SetWindowTitle", SDL_SetWindowTitle )
extern "C" void SDL_SetWindowTitle( void* Window, const char* /*Title*/ )
{
	typedef void (*FSet)( void*, const char* );
	static FSet Real = (FSet)DS9Next( "SDL_SetWindowTitle" );
	if( Real ) Real( Window, DS9WindowTitle() );
}
#endif
