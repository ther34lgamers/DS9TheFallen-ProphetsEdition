/*
 * "DS9 The Fallen.exe": the launcher of the Windows release zip (scripts/windows-release.sh). The zip holds our files only
 * (payload\, Kit\), none of OldUnreal's and none of the game's.
 *
 * The first start (packaging/setup/ousetup.c, OuEnsure) downloads OldUnreal's 469e patch from github.com/OldUnreal, checks its SHA-256,
 * unpacks the engine (System\*.dll, UCC.exe, UnrealTournament.exe, Editor.u and the script packages the game's part is built against, SystemLocalized) beside this program, lays payload\ over it
 * (DS9Layout.dll, XOpenGLDrv(EX), ...), runs Kit\tools\ou_patch.py (the deltas of the changes made to Engine.dll, Fire.dll and Core.dll,
 * and DS9.exe made from UnrealTournament.exe) and deletes the download, in a window that shows each step.
 * Then the game's part is made from the player's own DS9 The Fallen (the folder is asked for once and remembered): Kit\tools\ds9_windows_data.py,
 * run with the Kit's Python, rebuilds the game's script packages with 469e's UCC.exe, converts maps, textures and sounds (ffmpeg),
 * makes the normal maps and merges the text, in a window that shows each step (about 5 to 10 minutes, once; later starts skip it).
 * Then it starts System\DS9.exe with the arguments given.
 */
#define WIN32_LEAN_AND_MEAN
#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif
#include <windows.h>
#include <stdio.h>
#include <string.h>
#include "ousetup.h"
#include "ou-manifest.h"
#ifndef PORT_ID
#define PORT_ID L"dev"
#endif
#define TITLE L"DS9 The Fallen"

static int Fail(const WCHAR* Text) { MessageBoxW(NULL, Text, TITLE, MB_OK | MB_ICONEXCLAMATION); return 1; }
/* the player's DS9 The Fallen: system\Default.ini, maps, textures, sounds (not this package's own folder) */
static BOOL IsGameFolder(const WCHAR* Dir)
{
	WCHAR S[MAX_PATH];
	OuJoin(S, Dir, L"System");
	return S[0] && OuExists(S, L"Default.ini") && OuExists(S, L"DS9.exe") && OuExists(Dir, L"Maps") && OuExists(Dir, L"Textures") && OuExists(Dir, L"Sounds")
	       && !OuExists(S, L"DS9Layout.dll");
}
static BOOL StartsWithI(const WCHAR* S, const WCHAR* P) { return !_wcsnicmp(S, P, lstrlenW(P)); }
static BOOL EndsWithI(const WCHAR* S, const WCHAR* P) { int a = lstrlenW(S), b = lstrlenW(P); return a >= b && !_wcsicmp(S + a - b, P); }

/* What of the patch is unpacked: the engine's libraries and programs, the editor's package, 469e's text; not UT's own packages, settings
 * templates, Help, Textures or Web. */
static const WCHAR* MapEntry(const WCHAR* Name, void* User, WCHAR* Buf)
{
	(void)User; (void)Buf;
	if (StartsWithI(Name, L"System/"))
	{
		const WCHAR* B = Name + 7;
		if (wcschr(B, L'/')) return NULL;
		if (EndsWithI(B, L".dll") || !_wcsicmp(B, L"UCC.exe") || !_wcsicmp(B, L"UnrealTournament.exe") || !_wcsicmp(B, L"Editor.u") || !_wcsicmp(B, L"Default.ini") || !_wcsicmp(B, L"DefUser.ini")
		    || !_wcsicmp(B, L"Core.u") || !_wcsicmp(B, L"Engine.u") || !_wcsicmp(B, L"Fire.u") || !_wcsicmp(B, L"IpDrv.u")      /* 469e's own script packages: the game's part is built */
		    || !_wcsicmp(B, L"UWindow.u") || !_wcsicmp(B, L"UBrowser.u") || !_wcsicmp(B, L"UMenu.u")) return Name;                /* against them (ou_patch.py keeps them in Kit\469e) */
		return NULL;
	}
	if (StartsWithI(Name, L"SystemLocalized/")) return Name;
	return NULL;
}

static void PatchLine(const char* L, void* U)
{
	char* Last = (char*)U;
	if (!strncmp(L, "== ", 3)) return;
	lstrcpynA(Last, L, 400);
}
/* after the engine and our files: Kit\tools\ou_patch.py with the Kit's own Python */
static BOOL Patch(const WCHAR* Target, WCHAR* Err)
{
	static WCHAR Cmd[3000]; char Last[400]; int Code;
	Last[0] = 0;
	_snwprintf(Cmd, 3000, L"\"%s\\Kit\\python\\python.exe\" -I \"%s\\Kit\\tools\\ou_patch.py\" windows \"%s\\System\" -", Target, Target, Target);
	OuUiProgress(-1, NULL);
	Code = OuRun(Cmd, Target, PatchLine, Last);
	if (Code != 0)
	{
		WCHAR W[400]; MultiByteToWideChar(CP_UTF8, 0, Last, -1, W, 400);
		_snwprintf(Err, 500, L"Changing the engine's files failed (code %d): %s", Code, W);
		return FALSE;
	}
	return TRUE;
}

static const WCHAR* ExtraArgs(void)
{
	const WCHAR* C = GetCommandLineW();
	if (*C == L'"') { C++; while (*C && *C != L'"') C++; if (*C) C++; }
	else while (*C && *C != L' ' && *C != L'\t') C++;
	while (*C == L' ' || *C == L'\t') C++;
	return C;
}

int WINAPI wWinMain(HINSTANCE Inst, HINSTANCE Prev, LPWSTR CmdLine, int Show)
{
	static WCHAR Cmd[32768]; WCHAR Root[MAX_PATH], Sys[MAX_PATH], Exe[MAX_PATH], Game[MAX_PATH]; char Last[600]; OuGame G; STARTUPINFOW Si; PROCESS_INFORMATION Pi; int Code;
	(void)Inst; (void)Prev; (void)CmdLine; (void)Show;
	ZeroMemory(&G, sizeof(G));
	G.AppName = TITLE; G.AppId = L"DS9TheFallen-469e"; G.Engine = OuFind(L"469e-windows-x86"); G.EngineWhat = L"OldUnreal's Unreal Tournament patch 469e";
	G.Map = MapEntry; G.OwnFolder = TRUE; G.IsGameFolder = IsGameFolder; G.GameHint = L"the one with System, Maps, Textures and Sounds";
	G.PayloadDir = L"payload"; G.PayloadId = PORT_ID; G.Patch = Patch; G.StampFile = L"OldUnreal-port-setup.txt";
	if (!G.Engine) return Fail(L"This program has no download for 469e.");
	if (!OuEnsure(&G, Root)) return 1;
	if (!OuExists(Root, L"Kit")) return Fail(L"The Kit folder next to this program was not found: extract the whole zip and start again.");
	OuJoin(Sys, Root, L"System"); OuJoin(Exe, Sys, L"DS9.exe");
	if (!OuExists(Sys, L"DS9.exe")) return Fail(L"System\\DS9.exe is missing. Delete OldUnreal-port-setup.txt next to this program and start again to set it up again.");
	if (!OuChooseGame(TITLE, G.AppId, IsGameFolder, G.GameHint, Game)) return 1;
	wsprintfW(Cmd, L"\"%s\\Kit\\python\\python.exe\" -I \"%s\\Kit\\tools\\ds9_windows_data.py\" \"--game=%s\" \"--root=%s\" \"--kit=%s\\Kit\"", Root, Root, Game, Root, Root);
	Last[0] = 0;
	Code = OuRunSteps(Cmd, Root, L"DS9 The Fallen: making the game's part from your install", Last, sizeof(Last));
	if (Code == -1) return Fail(L"Could not start Kit\\python\\python.exe (the game's part needs 64-bit Windows).");
	if (Code != 0)
	{
		static WCHAR Msg[1200], W[700];
		MultiByteToWideChar(CP_UTF8, 0, Last, -1, W, 700);
		_snwprintf(Msg, 1200, L"Making the game's part failed: %s\n\nThe details are in System\\DS9Data.log.", W[0] ? W : L"(no message)");
		return Fail(Msg);
	}
	wsprintfW(Cmd, L"\"%s\" %s", Exe, ExtraArgs());
	ZeroMemory(&Si, sizeof(Si)); Si.cb = sizeof(Si);
	if (!CreateProcessW(NULL, Cmd, NULL, NULL, FALSE, 0, NULL, Sys, &Si, &Pi)) return Fail(L"Could not start System\\DS9.exe.");
	CloseHandle(Pi.hThread); CloseHandle(Pi.hProcess);
	return 0;
}
