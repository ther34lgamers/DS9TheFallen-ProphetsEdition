/*=============================================================================
	DS9Gamepad.h: gamepad natives for The Fallen on 469e (not from the original game, which
	read pads only through the engine's raw joystick axes).

	The backend is NAB RePumped's (src/native/NabCompat/GamepadBackend.h: SDL2
	GameController on Linux, XInput/DirectInput on Windows; the build compiles those files
	from their place in .). Same natives and indices as NAB, declared in the merged
	Core.Object, so the script side (Engine.DS9Gamepad, ported from NAB's NabGamepad) reads:
	  741 NabGamepadPoll( out LX, LY, RX, RY, LT, RT, out Buttons ) -> bool connected
	  742 NabGamepadRumble( Low, High, Seconds )
	  743 NabGamepadName() -> string
	  744 WarpMouse( X, Y ) -> bool   (new for DS9: the options window's pad cursor moves the system mouse, which
	                                  WindowConsole reads every frame; SDL_WarpMouseInWindow of the engine's own SDL2)
	Indices 741-744 are free in the game and in 469e. Test hook: NAB_GAMEPAD_TEST_FILE (a file
	"lx ly rx ry lt rt buttons" read instead of hardware), NAB_GAMEPAD_RUMBLE_LOG.
=============================================================================*/

#include "GamepadBackend.h"
#if !DS9_WIN
#include <dlfcn.h>
#endif

class FDS9GamepadNatives : public UObject
{
public:
	void execNabGamepadPoll( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT_REF(LX); P_GET_FLOAT_REF(LY); P_GET_FLOAT_REF(RX); P_GET_FLOAT_REF(RY);
		P_GET_FLOAT_REF(LT); P_GET_FLOAT_REF(RT); P_GET_INT_REF(Buttons); P_FINISH;
		NabPadState S; NabPadPoll( &S );
		*LX = S.Axis[0]; *LY = S.Axis[1]; *RX = S.Axis[2]; *RY = S.Axis[3]; *LT = S.Axis[4]; *RT = S.Axis[5];
		*Buttons = S.Buttons;
		*(DWORD*)Result = S.Connected ? 1 : 0;
	}
	void execNabGamepadRumble( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(Low); P_GET_FLOAT(High); P_GET_FLOAT(Seconds); P_FINISH;
		NabPadRumble( Low, High, Seconds );
	}
	// SDLDrv links the shared libSDL2 (as this library does): its window is found and the mouse warped through dlsym, so
	// no SDL header is needed here
	void execWarpMouse( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(X); P_GET_FLOAT(Y); P_FINISH;
#if DS9_WIN
		// WinDrv: the game's window is the active window of this thread (the viewport's client area is the canvas)
		HWND W = GetActiveWindow(); if( !W ) W = GetForegroundWindow();
		DWORD Pid = 0; if( W ) GetWindowThreadProcessId( W, &Pid );
		POINT P = { (LONG)X, (LONG)Y };
		UBOOL Ok = W && Pid==GetCurrentProcessId() && ClientToScreen( W, &P ) && SetCursorPos( P.x, P.y );
		*(DWORD*)Result = Ok ? 1 : 0;
#else
		typedef void* (*FWin)(); typedef void* (*FWinId)( unsigned int ); typedef void (*FWarp)( void*, int, int );
		static FWin MouseFocus = (FWin)dlsym( RTLD_DEFAULT, "SDL_GetMouseFocus" ), KeyFocus = (FWin)dlsym( RTLD_DEFAULT, "SDL_GetKeyboardFocus" );
		static FWinId ById = (FWinId)dlsym( RTLD_DEFAULT, "SDL_GetWindowFromID" );
		static FWarp Warp = (FWarp)dlsym( RTLD_DEFAULT, "SDL_WarpMouseInWindow" );
		void* W = MouseFocus ? MouseFocus() : NULL;
		if( !W && KeyFocus ) W = KeyFocus();
		if( !W && ById ) W = ById( 1 );
		if( W && Warp ) Warp( W, (int)X, (int)Y );
		*(DWORD*)Result = W && Warp ? 1 : 0;
#endif
	}
	void execNabGamepadName( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		*(FString*)Result = FString( appFromAnsi( NabPadName() ) );
	}
};
#define DS9_PAD_IMPLEMENTED(n,func) static BYTE GDS9Pad##n = GRegisterNative( n, (Native)&FDS9GamepadNatives::func );
DS9_PAD_IMPLEMENTED(741,execNabGamepadPoll)
DS9_PAD_IMPLEMENTED(742,execNabGamepadRumble)
DS9_PAD_IMPLEMENTED(743,execNabGamepadName)
DS9_PAD_IMPLEMENTED(744,execWarpMouse)
