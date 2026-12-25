/*=============================================================================
	DS9Fullscreen.h (Windows): the game starts the way it was last played, full screen or in a window. 469e's Windows driver
	switches with Alt+Enter and TOGGLEFULLSCREEN (Options > Video > Full Screen) but always starts as StartupFullscreen says.
	Also here: the menus' pointer in a window before the first click.
	Included by DS9Native.cpp before DS9Dialog.h, whose level tick calls DS9FullscreenTick.
=============================================================================*/

#if DS9_WIN
static void DS9FullscreenTick( ULevel* L )
{
	UClient* C = L->Engine ? L->Engine->Client : NULL; if( GIsEditor || !C || !C->Viewports.Num() || !C->Viewports(0) ) return;
	UViewport* V = C->Viewports(0);
	// The menus read the system's pointer while bWindowsMouseAvailable is set; WinDrv sets it only when it lets go of a captured mouse.
	// Before the first click in the window nothing was captured, and the menus' pointer stayed in the corner.
	if( V->bShowWindowsMouse && !V->bWindowsMouseAvailable && V->GetWindow() && GetForegroundWindow()==(HWND)V->GetWindow() && !GetCapture() && !V->IsFullscreen() ) V->bWindowsMouseAvailable = 1;
	static DWORD Next = 0; DWORD Now = GetTickCount(); if( (INT)(Now - Next)<0 ) return;
	Next = Now + 500;
	if( V->Actor==NULL || V->Actor->XLevel!=L || !V->GetWindow() || GetForegroundWindow()!=(HWND)V->GetWindow() ) return;      // (the engine leaves full screen by itself when another window takes over)
	UBoolProperty* P = FindField<UBoolProperty>( C->GetClass(), TEXT("StartupFullscreen") ); if( !P ) return;
	const UBOOL Full = V->IsFullscreen()!=0;
	BITFIELD& Flag = *(BITFIELD*)((BYTE*)C + P->Offset); BITFIELD& Default = *(BITFIELD*)((BYTE*)C->GetClass()->GetDefaultObject() + P->Offset);
	static INT Saved = -1; if( Saved<0 ) Saved = (Flag & P->BitMask)!=0;
	if( Full==Saved && Full==((Flag & P->BitMask)!=0) ) return;
	if( Full ) { Flag |= P->BitMask; Default |= P->BitMask; } else { Flag &= ~P->BitMask; Default &= ~P->BitMask; }
	C->SaveConfig(); Saved = Full;
	debugf( TEXT("DS9Fullscreen: the next start is %s"), Full ? TEXT("full screen") : TEXT("in a window") );
}
#else
static void DS9FullscreenTick( ULevel* ) {}
#endif
