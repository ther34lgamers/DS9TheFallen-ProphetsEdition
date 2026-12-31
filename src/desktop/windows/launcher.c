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
 *
 * Under RecompLauncher (recomplauncher.json, beside this program in the zip) all of that is made in RECOMPLAUNCHER_DATA\game instead of
 * beside this program, and "--prepare --game-dir=<folder> --fetch-oldunreal" is its setup step: the same work without a window or a
 * question (OuPrepareMode), then stop. A game made by this version starts without the player's install, and this program waits for the
 * game to end, so the launcher knows when to back its saves up.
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

static WCHAR gSelf[MAX_PATH];      /* this program's folder: Kit\python and Kit\ffmpeg are here */
static int Fail(const WCHAR* Text) { OuError(TITLE, Text); return 1; }
/* the value of a "<name> <value>" line of a small text file */
static BOOL LineValue(const WCHAR* Dir, const WCHAR* File, const char* Name, char* Out, int Max)
{
	WCHAR P[MAX_PATH]; char B[4096]; DWORD N = 0; char *S, *E; int L = lstrlenA(Name); HANDLE H;
	Out[0] = 0; OuJoin(P, Dir, File);
	H = CreateFileW(P, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING, 0, NULL);
	if (H == INVALID_HANDLE_VALUE) return FALSE;
	ReadFile(H, B, sizeof(B) - 1, &N, NULL); CloseHandle(H); B[N] = 0;
	for (S = B; *S; S = *E ? E + 1 : E)
	{
		for (E = S; *E && *E != '\n'; E++);
		if (strncmp(S, Name, L) || S[L] != ' ') continue;
		lstrcpynA(Out, S + L + 1, (int)(E - S - L) < Max ? (int)(E - S - L) : Max);
		L = lstrlenA(Out); if (L && Out[L - 1] == '\r') Out[L - 1] = 0;
		return Out[0] != 0;
	}
	return FALSE;
}
/* the game's part was made by this version (what tools/ds9_windows_data.py checks) and, when Game is given, from that install */
static BOOL Made(const WCHAR* Root, const WCHAR* Game)
{
	char Have[300], Want[300], From[MAX_PATH * 3]; WCHAR Sys[MAX_PATH], W[MAX_PATH], Full[MAX_PATH];
	OuJoin(Sys, Root, L"System");
	if (!LineValue(Root, L"DS9Windows.txt", "commit", Want, sizeof(Want)) || !LineValue(Sys, L"DS9Data.txt", "version", Have, sizeof(Have)) || lstrcmpA(Have, Want)
	    || !OuExists(Sys, L"DS9.u") || !OuExists(Root, L"Maps")) return FALSE;
	if (!Game[0]) return TRUE;
	if (!LineValue(Sys, L"DS9Data.txt", "install", From, sizeof(From)) || !MultiByteToWideChar(CP_UTF8, 0, From, -1, W, MAX_PATH)) return FALSE;
	return GetFullPathNameW(Game, MAX_PATH, Full, NULL) && !lstrcmpiW(Full, W);
}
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
	_snwprintf(Cmd, 3000, L"\"%s\\Kit\\python\\python.exe\" -I \"%s\\Kit\\tools\\ou_patch.py\" windows \"%s\\System\" -", gSelf, Target, Target);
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
	static WCHAR Cmd[32768]; WCHAR Root[MAX_PATH], Sys[MAX_PATH], Exe[MAX_PATH], Game[MAX_PATH]; char Last[600]; WCHAR Data[MAX_PATH]; BOOL Prepare, Launcher; OuGame G; STARTUPINFOW Si; PROCESS_INFORMATION Pi; int Code;
	(void)Inst; (void)Prev; (void)CmdLine; (void)Show;
	ZeroMemory(&G, sizeof(G));
	G.AppName = TITLE; G.AppId = L"DS9TheFallen-469e"; G.Engine = OuFind(L"469e-windows-x86"); G.EngineWhat = L"OldUnreal's Unreal Tournament patch 469e";
	G.Map = MapEntry; G.OwnFolder = TRUE; G.IsGameFolder = IsGameFolder; G.GameHint = L"the one with System, Maps, Textures and Sounds";
	G.PayloadDir = L"payload"; G.PayloadId = PORT_ID; G.Patch = Patch; G.StampFile = L"OldUnreal-port-setup.txt";
	if (!G.Engine) return Fail(L"This program has no download for 469e.");
	Launcher = OuLauncherData(Data); Prepare = OuHasArg(L"--prepare"); Game[0] = 0;
	if (!OuSelfDir(gSelf)) return Fail(L"Could not find the program's folder.");
	if (Prepare)
	{
		OuPrepareMode(OuHasArg(L"--fetch-oldunreal"));
		OuPrint(L"progress 0.01 Checking your copy");
		if (OuArgValue(L"--game-dir=", Game) && !OuChooseGame(TITLE, G.AppId, IsGameFolder, G.GameHint, Game)) return 1;      /* (before the download) */
		OuPrepareRange(2, 25, 1);
	}
	if (!OuEnsure(&G, Root)) return 1;
	if (!OuExists(Root, L"Kit") || !OuExists(gSelf, L"Kit")) return Fail(L"The Kit folder next to this program was not found: extract the whole zip and start again.");
	OuJoin(Sys, Root, L"System"); OuJoin(Exe, Sys, L"DS9.exe");
	if (!OuExists(Sys, L"DS9.exe")) return Fail(L"System\\DS9.exe is missing. Delete OldUnreal-port-setup.txt next to this program and start again to set it up again.");
	if ((Prepare || Launcher) && Made(Root, Game))      /* nothing to make, and the player's install is not needed */
	{
		if (Prepare) { OuPrint(OuPrepareWorked() ? L"progress 1 Ready to play" : L"progress 1 Already built"); return 0; }
		goto start;
	}
	if (!Game[0] && !OuChooseGame(TITLE, G.AppId, IsGameFolder, G.GameHint, Game)) return 1;
	if (Prepare)
	{	/* a run that is cut short must not look finished */
		WCHAR Stamp[MAX_PATH]; OuJoin(Stamp, Sys, L"DS9Data.txt"); DeleteFileW(Stamp);
		OuPrepareRange(25, 99, 8);      /* (the "== " steps of ds9_windows_data.py) */
	}
	_snwprintf(Cmd, 32768, L"\"%s\\Kit\\python\\python.exe\" -I \"%s\\Kit\\tools\\ds9_windows_data.py\" \"--game=%s\" \"--root=%s\" \"--kit=%s\\Kit\" \"--ffmpeg=%s\\Kit\\ffmpeg\"%s",
		gSelf, Root, Game, Root, Root, gSelf, Prepare ? L" --force" : L"");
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
	if (Prepare) { OuPrint(L"progress 1 Ready to play"); return 0; }
start:
	_snwprintf(Cmd, 32768, L"\"%s\" %s", Exe, ExtraArgs());
	ZeroMemory(&Si, sizeof(Si)); Si.cb = sizeof(Si);
	if (!CreateProcessW(NULL, Cmd, NULL, NULL, FALSE, 0, NULL, Sys, &Si, &Pi)) return Fail(L"Could not start System\\DS9.exe.");
	Code = 0;
	if (Launcher) { DWORD C = 0; WaitForSingleObject(Pi.hProcess, INFINITE); GetExitCodeProcess(Pi.hProcess, &C); Code = (int)C; }
	CloseHandle(Pi.hThread); CloseHandle(Pi.hProcess);
	return Code;
}
