/*=============================================================================
	DS9Dialog.h: the game's dialogue engine (FDialogEngine in the game's Engine.dll) and the
	natives that drive it: StartDialog (851), FindBestDialogLine (853), IsDialogThreadPlaying
	(854), FastForward (855), IsDialogLineSpecial (856), GetDialogueCameraData (852),
	TestCondition (950), CTVE_DialogInput.DialogTick (903).

	Rules taken from the original (addresses of the game's Engine.dll; the methods are named by
	their guard strings):
	  * Data: tab-separated tables `..\int\GEN_Dialogue.txt` (lines flagged "general") and
	    `..\int\<mission>_Dialogue.txt`, mission = LevelInfo.DialogFile or the first three
	    letters of the map, upper case (InitDialog 0x103384c4, ParseDialogFile 0x10338d00).
	    Header rows `Missions`, `Types` (<number> <TYPE>: the priority, lower plays over higher),
	    `Speakers`, `Faces`; then one row per line: speaker, record number, MISSION, TYPE,
	    SPEAKER, LISTENER, LINE ID, LINE, DIRECTION, PAUSE, NEXTLINE, RETURNLINE, TAG, EVENT,
	    CONDITION, CAMERA, SPEAKER ANIMATION, LISTENER ANIMATION, SPEAKER FACE, LISTENER FACE.
	  * Key of a line: TYPE SPEAKER LISTENER LINEID MISSION, upper case, an empty listener as
	    `___`; lines are kept sorted by key. A query matches where its character is `?` or the
	    line's is `_` or they are equal (FindMatchingLines 0x10337020).
	  * Following lines (InitDialog 0x10337890): a row followed in the file by a row of the same TYPE with the next LINE ID
	    is followed by it, whatever the speaker; that row is marked a follower and never starts a conversation (the starts
	    pass mask 1 to FindMatchingLines). Otherwise NEXTLINE, a key written MISSION TYPE SPEAKER LINEID; without one, a
	    HOP line (SPK hails LIS) is followed by HBO LIS SPK and returns to HCL SPK LIS, an HBO line is followed by HCL LIS
	    SPK. RETURNLINE likewise. A key matching one line is fixed at load (PreDetermineFollowingLine 0x10337730); one
	    matching more is chosen when the line is due, as a start (FindBestDialogLine).
	  * StartDialog( Type, FilterTag, ListenerTag, SpeakerTag, LineID ) (PlayDialog 0x10331e90,
	    the key from 0x10333140): type HAL without a filter tag needs a 3-letter listener and
	    becomes HOP spoken by Level.Player; key = TYPE + (SpeakerTag, or the actor's
	    Speaker_Tag) + listener + LineID, with `???` / `??????` filling skipped parts; played
	    when the key is longer than the type or a filter tag is given (PlayDialogLine
	    0x10333b80: a HAL key that finds nothing is tried again as HOP).
	  * Choosing among matches (FindBestDialogLine 0x10333520): a single match is taken untested; with a filter tag only
	    lines with that TAG; without, a line with a TAG needs the actor's Dialogue_Tag to equal it (+100000); the line must
	    be for the player's character (CheckMission); a CONDITION must hold (+1000000); then -10000 x the LINE ID's
	    hundreds; then minus the times the line was played (PAN lines: minus a random 0..14). Highest wins; on equal
	    scores the last.
	  * Starting a line (StartLine 0x10333f40): speaker = the calling actor if its Speaker_Tag
	    is the line's speaker, else Level.Player.GetSpeakerActor(speaker); a speaker already on
	    a thread of a more important type keeps it. Sound `<mission>_Dialogue.<record>` (or
	    GEN_Dialogue); the line lasts sound length + PAUSE + 0.25 s; event PlaySpeech(sound,
	    volume, type HUD, 0) with volume 1.4 for DIE PAN FSE BAT, 0.3 for EXG, 0.65 otherwise;
	    the listener is the nearest pawn whose Speaker_Tag is the line's listener; LevelInfo
	    Talker, Listener, CurrentLineType are set; text not starting with `[` goes to the
	    player's HUD (HudText(text, duration, speaker, speaker actor)); speaker and listener
	    animations through event PlayDialogAnim(seq, 1, 0.3), only for a pawn in state Frozen.
	  * Tick (TickDialog 0x10332ad0): a line whose time is up raises its EVENT (`-Name`:
	    DialogInput.DoSpecialEvent, otherwise DialogInput.DoEvent), then the thread continues
	    with the following line (fixed, or chosen now by its key); with none, the return line of
	    the first line on the thread that had one, unless that is a sign-off (HCL) and the line
	    that ended was one.
	  * Conditions: terms `[!] Name[( args )]` joined by and / or, left to right; each term is
	    the bool event Name of Level.DialogInput. A term that names no event (DS9Phase,
	    PlayerIs: the game defines neither) or a text in parentheses makes the condition an
	    error, which rules the line out, as in the original's Conditional (0x1033b9c0).
	Dialogue cameras: DlgParseCam and CameraData below (GetCameraData 0x10336710). Not reproduced yet: face expressions, the queue for a speaker that is busy at
	the same priority, IsDialogLineSpecial's exact test (here: the line has a TAG).
=============================================================================*/

#include <new>                                             // placement new for script string parameters

// A line's camera (the CAMERA column `CAM(...)`, parsed as the original's 0x1033acd0 does): letters followed by integers
// separated by single characters. A:x,y,z,p,y,r absolute (flag 1); R:x,y,z,p,y,r relative to the speaker (flag 2);
// C:n a numbered camera (flag 4: the number comes back in Dist); D:n dolly speed (flag 8); T:p,y,r orbit rates (flag 8);
// F:n field of view (default 90); Z:n zoom rate; V:1 (flag 0x10) and H:1 (flag 0x20) mark a line spoken over the
// communicator (the speaker is then Level.Player.GetSpeakerActor's, never the caller). Angles and rates in degrees.
enum { CAM_Absolute = 1, CAM_Relative = 2, CAM_Numbered = 4, CAM_Moving = 8, CAM_Video = 0x10, CAM_Hail = 0x20 };
struct FDlgCam { DWORD Flags; FLOAT V[13]; };
static UBOOL DlgParseCam( const FString& Spec, FDlgCam& C )
{
	appMemzero( &C, sizeof C ); C.V[7] = 90.f;
	if( Spec.Left( 4 ).Caps()!=TEXT("CAM(") ) return 0;
	const TCHAR* P = *Spec + 4;
	auto Int = [&]() -> FLOAT { FString N; while( *P=='-' || appIsDigit( *P ) ) N += FString::Printf( TEXT("%c"), *P++ ); if( *P ) P++; return (FLOAT)appAtoi( *N ); };
	for( const TCHAR* Colon; (Colon = appStrchr( P, ':' ))!=NULL; )
	{
		TCHAR Letter = Colon[-1]; P = Colon + 1;
		switch( Letter )
		{
			case 'A': C.Flags |= CAM_Absolute; for( INT i=1; i<=6; i++ ) C.V[i] = Int(); break;
			case 'R': C.Flags |= CAM_Relative; for( INT i=1; i<=6; i++ ) C.V[i] = Int(); break;
			case 'C': C.Flags |= CAM_Numbered; C.V[1] = Int(); break;
			case 'D': C.Flags |= CAM_Moving; C.V[9] = Int(); break;
			case 'T': C.Flags |= CAM_Moving; C.V[10] = Int(); C.V[11] = Int(); C.V[12] = Int(); break;
			case 'F': C.V[7] = Int(); break;
			case 'Z': C.V[8] = Int(); break;
			case 'V': if( Int()!=0.f ) C.Flags |= CAM_Video; break;
			case 'H': if( Int()!=0.f ) C.Flags |= CAM_Hail; break;
		}
	}
	return 1;
}

static FLOAT DS9ZoneRenderTime( AActor* A );             // DS9Stasis.h
static UBOOL DS9PlayerSees( AActor* A, APlayerPawn* P );  // DS9Sight.h: AActor::TestCanSeeMe
static UBOOL DS9CameraPos( ULevel* Level, FVector& Out );
struct FDlgLine
{
	FString Key, Rec, Text, Pause, NextKey, ReturnKey, Event, Condition, Camera, Type, Speaker, Listener, Mission;
	FName Tag, SpeakerAnim, ListenerAnim; INT SpeakerFace, ListenerFace;      // faces: EFEX_Type, -1 none
	INT LineId, Priority, Uses, RecNum, Next, Return; UBOOL General, HasCam, Follower; FDlgCam Cam;
	FString NextQuery, ReturnQuery;      // a following / return line chosen when it is due: the key matched more than one line
	INT Row, NextRow;                    // the row read (the file's order), the row that follows it (-1 none): sorting moves the lines
};
// FindField by class and name, remembered (the names are literals; a search walks the whole class chain).
template<class T> static T* DS9CachedField( UClass* C, const TCHAR* Name )
{
	struct FEntry { UClass* Class; const TCHAR* Name; UProperty* P; }; static FEntry E[256];
	FEntry& H = E[(((PTRINT)C >> 5) ^ ((PTRINT)Name >> 2)) & 255];
	if( H.Class==C && H.Name==Name && H.P && !appStricmp( H.P->GetName(), Name ) ) return Cast<T>( H.P );
	T* P = FindField<T>( C, Name ); if( P ) { H.Class = C; H.Name = Name; H.P = P; }
	return P;
}
struct FDlgThread { INT Id, Line, Return; AActor* Caller; AActor* Speaker; AActor* Listener; DOUBLE End, Start; UBOOL RealTime; };      // RealTime: End in NoPauseTimeSeconds
struct FDlgQueued { INT Id, Line; AActor* Caller; AActor* Speaker; };
// The cutscene fast forward (native 855, FastForward): set by CTVE_PlayerPawn.ShowMenu (Escape, the pad's Start, the touch MENU
// button) while the letterbox is on, cleared by PlayerTick when the letterbox goes off. While it is on, the level ticks several
// times per frame (DS9LevelTick) and lines start without their speech.
static UBOOL GDS9FastForward = 0;
// A line's speech stopped: its talk slot and the mouth (DS9LipSync.h).
static void DS9StopSpeech( AActor* A )
{
	if( !A ) return;
	DS9LipSyncStop( A );
	UAudioSubsystem* Audio = A->XLevel && A->XLevel->Engine ? A->XLevel->Engine->Audio : NULL;
	if( Audio && Audio->IsA( UAudioSubsystemOldUnreal469::StaticClass() ) ) ((UAudioSubsystemOldUnreal469*)Audio)->NoteDestroy( A, SLOTMASK_Talk );
}

static FString DlgUpper( const FString& S ) { return S.Caps(); }
static UBOOL DlgMatch( const TCHAR* Query, const TCHAR* Key )
{
	for( INT i=0; Query[i]; i++ ) { if( !Key[i] ) return 0; if( Query[i]!='?' && Key[i]!='_' && appToUpper( Query[i] )!=appToUpper( Key[i] ) ) return 0; }
	return 1;
}

// The speaker whose speech the PlaySound wrapper plays as if at the view (execPlaySound below): a voice KeepVoice kept for a
// character away from the camera, which the HUD's head would have voiced there (heard at any distance).
static AActor* GDS9SpeechAtView = NULL;

class FDialogEngine
{
public:
	ULevel* Level; TArray<FDlgLine> Lines; TArray<FDlgThread> Threads; INT NextId; FString MissionFile; UBOOL FastForwarding;
	TMap<FString,INT> TypePriority; TArray<FDlgQueued> Queue;
	TMap<FString,INT> CinVoice; TMap<FString,DOUBLE> CinVoiceAt;      // per conversation and speaker ("K05:DAX"): the actor (its index in Level->Actors) last voicing a CIN line, when
	AActor* KeptActor = NULL; const FDlgLine* KeptFor = NULL;          // the last voice KeepVoice kept, for which line

	FDialogEngine( ULevel* InLevel ) : Level(InLevel), NextId(1), FastForwarding(0) {}

	static FString Field( TArray<FString>& T, INT i )
	{
		if( i>=T.Num() ) return TEXT("");
		FString S = T(i);
		if( S.Len()>=2 && S[0]=='"' && S[S.Len()-1]=='"' ) S = S.Mid( 1, S.Len()-2 );      // a cell the spreadsheet quoted
		FString Out; for( INT k=0; k<S.Len(); k++ ) { if( S[k]=='"' && k+1<S.Len() && S[k+1]=='"' ) k++; Out += S.Mid( k, 1 ); }
		while( Out.Len() && (Out[0]==' ') ) Out = Out.Mid( 1 );
		while( Out.Len() && (Out[Out.Len()-1]==' ') ) Out = Out.Left( Out.Len()-1 );
		return Out;
	}
	static INT Face( const FString& S )                   // the Faces row of the tables, EFEX_Type's order
	{
		static const TCHAR* N[12] = { TEXT("FEX_NORMAL"), TEXT("FEX_ANGRY"), TEXT("FEX_HAPPY"), TEXT("FEX_SURPRISE"), TEXT("FEX_WINCE"), TEXT("FEX_LAUGHING"), TEXT("FEX_DETERMINED"),
			TEXT("FEX_OUCH"), TEXT("FEX_DEAD"), TEXT("FEX_FEARSCREAM"), TEXT("FEX_HATESCREAM"), TEXT("FEX_YAWN") };
		for( INT i=0; i<12; i++ ) if( !appStricmp( *S, N[i] ) ) return i;
		return -1;
	}
	// The line for the player's character (CheckMissionType 0x10336130): the mission's letter is K, S or W for one of them, M for Sisko
	// and Worf, G for all; CIN lines are exempt. Swap: the same line of the player's letter is looked for (StartLine). -1: not this one.
	INT CheckMission( INT Index, UBOOL Swap )
	{
		const FDlgLine& L = Lines(Index); AActor* P = LevelVar( Level->GetLevelInfo(), TEXT("Player") ); if( !P || L.Type==TEXT("CIN") ) return Index;
		const TCHAR M = L.Mission.Len() ? appToUpper( L.Mission[0] ) : 'G'; const FString Tag = SpeakerTagOf( P ); const TCHAR C = Tag.Len() ? Tag[0] : 0;
		if( M=='G' || M==C || (C!='K' && C!='S' && C!='W') ) return Index;
		if( C!='K' && M=='M' ) return Index;
		if( !Swap ) return -1;
		FString Key = L.Key; if( Key.Len()<=12 ) return -1;
		for( INT i=0; i<(C=='K' ? 1 : 2); i++ )
		{
			const FString K = Key.Left( 12 ) + FString::Printf( TEXT("%c"), i ? 'M' : C ) + Key.Mid( 13 );
			for( INT j=0; j<Lines.Num(); j++ ) if( Lines(j).Key==K ) return j;
		}
		return -1;
	}
	void Parse( const TCHAR* Name, UBOOL General )
	{
		FString Text, Path = FString::Printf( TEXT("../int/%s.txt"), Name );
		if( !appLoadFileToString( Text, *Path ) ) { debugf( TEXT("DS9Dialog: cannot read %s"), *Path ); return; }
		INT Added = 0; const TCHAR* P = *Text;
		while( *P )
		{
			const TCHAR* E = P; while( *E && *E!='\n' && *E!='\r' ) E++;
			FString Row = Text.Mid( P - *Text, E - P ); P = E; while( *P=='\n' || *P=='\r' ) P++;
			TArray<FString> T; INT s = 0;
			for( INT k=0; k<=Row.Len(); k++ ) if( k==Row.Len() || Row[k]=='\t' ) { T.AddItem( Row.Mid( s, k-s ) ); s = k+1; }
			FString First = Field( T, 0 );
			if( First==TEXT("Types") ) { if( T.Num()>2 ) TypePriority.Set( *DlgUpper( Field( T, 2 ) ), appAtoi( *Field( T, 1 ) ) ); continue; }
			if( First.Len()!=3 || T.Num()<8 || !appIsDigit( Field( T, 1 ).Len() ? Field( T, 1 )[0] : 'x' ) ) continue;
			FDlgLine L;
			L.Rec = DlgUpper( First ) + Field( T, 1 ); L.Mission = DlgUpper( Field( T, 2 ) ); L.Type = DlgUpper( Field( T, 3 ) );
			L.Speaker = DlgUpper( Field( T, 4 ) ); L.Listener = DlgUpper( Field( T, 5 ) ); FString Id = Field( T, 6 );
			if( L.Type.Len()!=3 || L.Speaker.Len()!=3 || Id.Len()==0 ) continue;
			while( Id.Len()<3 ) Id = FString(TEXT("0")) + Id;
			L.LineId = appAtoi( *Id ); L.Text = Field( T, 7 ); L.Pause = Field( T, 9 );
			L.NextKey = DlgUpper( Field( T, 10 ) ); L.ReturnKey = DlgUpper( Field( T, 11 ) );
			FString Tag = Field( T, 12 ); L.Tag = Tag.Len() && Tag[0]!='(' ? FName( *Tag ) : NAME_None;
			L.Event = Field( T, 13 ); L.Condition = Field( T, 14 ); L.Camera = Field( T, 15 ); L.HasCam = DlgParseCam( L.Camera, L.Cam );
			FString Sa = Field( T, 16 ), La = Field( T, 17 );
			L.SpeakerAnim = Sa.Len() && Sa[0]!='(' ? FName( *Sa ) : NAME_None; L.ListenerAnim = La.Len() && La[0]!='(' ? FName( *La ) : NAME_None;
			L.SpeakerFace = Face( Field( T, 18 ) ); L.ListenerFace = Face( Field( T, 19 ) );
			L.Key = L.Type + L.Speaker + (L.Listener.Len()==3 ? L.Listener : FString(TEXT("___"))) + Id + L.Mission;
			L.Uses = 0; L.RecNum = appAtoi( *Field( T, 1 ) ); L.Next = L.Return = -1; L.General = General; L.Priority = 0;
			L.Follower = 0; L.Row = Lines.Num(); L.NextRow = -1;
			Lines.AddItem( L ); Added++;
		}
		debugf( TEXT("DS9Dialog: %s: %i lines"), Name, Added );
	}
	static INT Compare( const FDlgLine& A, const FDlgLine& B ) { return appStrcmp( *A.Key, *B.Key ); }
	void Init()
	{
		ALevelInfo* Info = Level->GetLevelInfo();
		static UStrProperty* DialogFile = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) DialogFile = FindField<UStrProperty>( ALevelInfo::StaticClass(), TEXT("DialogFile") );
		FString Mission = DialogFile && Info ? *(FString*)((BYTE*)Info + DialogFile->Offset) : FString();
		if( !Mission.Len() ) Mission = FString( Level->GetOuter()->GetName() ).Left( 3 ).Caps() + TEXT("_Dialogue");
		MissionFile = Mission;
		Parse( *Mission, 0 );
		if( Mission.Caps()!=TEXT("GEN_DIALOGUE") ) Parse( TEXT("GEN_Dialogue"), 1 );
		// InitDialog (0x10337890): a row followed in the file by a row of the same type with the next LINE ID is followed by it
		// (any speaker, any mission), and that row is marked as a follower: it never starts a conversation (FindMatchingLines'
		// mask 1, given by StartDialog, FindBestDialogLine and the barks)
		for( INT i=0; i+1<Lines.Num(); i++ )
			if( Lines(i).Type==Lines(i+1).Type && Lines(i).LineId + 1==Lines(i+1).LineId ) { Lines(i).NextRow = i+1; Lines(i+1).Follower = 1; }
		// sort by key (insertion sort: a few hundred lines; stable, as the original's bubble sort)
		for( INT i=1; i<Lines.Num(); i++ ) { FDlgLine L = Lines(i); INT j = i-1; while( j>=0 && Compare( Lines(j), L )>0 ) { Lines(j+1) = Lines(j); j--; } Lines(j+1) = L; }
		TArray<INT> At; At.Add( Lines.Num() ); for( INT i=0; i<Lines.Num(); i++ ) At(Lines(i).Row) = i;
		for( INT i=0; i<Lines.Num(); i++ )
		{
			FDlgLine& L = Lines(i); INT* Pr = TypePriority.Find( *L.Type ); L.Priority = Pr ? *Pr : 99;
			// RETURNLINE, then the following line: the next row; else NEXTLINE; else built for the hails: HOP (SPK hails LIS) ->
			// HBO LIS SPK (the one hailed answers), returning to HCL SPK LIS (the hailer signs off); HBO -> HCL LIS SPK. A key
			// matching one line is fixed now (PreDetermineFollowingLine 0x10337730); matching more, the line is chosen when due
			if( L.ReturnKey.Len() ) Resolve( KeyFromRef( L.ReturnKey ), L.Return, L.ReturnQuery );
			if( L.NextRow>=0 ) { L.Next = At(L.NextRow); continue; }
			if( L.NextKey.Len() ) { Resolve( KeyFromRef( L.NextKey ), L.Next, L.NextQuery ); continue; }
			if( L.Listener.Len()!=3 ) continue;
			if( L.Type==TEXT("HOP") )
			{
				Resolve( FString(TEXT("HBO")) + L.Listener + L.Speaker, L.Next, L.NextQuery );
				if( !L.ReturnKey.Len() ) Resolve( FString(TEXT("HCL")) + L.Speaker + L.Listener, L.Return, L.ReturnQuery );
			}
			else if( L.Type==TEXT("HBO") ) Resolve( FString(TEXT("HCL")) + L.Listener + L.Speaker, L.Next, L.NextQuery );
		}
		debugf( TEXT("DS9Dialog: %i lines for %s"), Lines.Num(), *MissionFile );
	}
	// NEXTLINE / RETURNLINE (MISSION TYPE SPEAKER LINEID) -> a query key (TYPE SPEAKER ??? LINEID MISSION).
	static FString KeyFromRef( const FString& R )
	{
		if( R.Len()<12 ) return FString(TEXT("~"));
		return R.Mid( 3, 3 ) + R.Mid( 6, 3 ) + TEXT("???") + R.Mid( 9, 3 ) + R.Left( 3 );
	}
	void Matching( const FString& Query, TArray<INT>& Out ) { Matching( Query, Out, 0 ); }
	void Matching( const FString& Query, TArray<INT>& Out, UBOOL SkipFollowers ) { for( INT i=0; i<Lines.Num(); i++ ) if( !(SkipFollowers && Lines(i).Follower) && DlgMatch( *Query, *Lines(i).Key ) ) Out.AddItem( i ); }
	void Resolve( const FString& Query, INT& Index, FString& Later ) { TArray<INT> M; Matching( Query, M ); if( M.Num()==1 ) Index = M(0); else if( M.Num() ) Later = Query; }

	/*--- conditions ---*/
	static AActor* LevelVar( ALevelInfo* Info, const TCHAR* Name )
	{
		UObjectProperty* P = Info ? DS9CachedField<UObjectProperty>( Info->GetClass(), Name ) : NULL;
		return P ? *(AActor**)((BYTE*)Info + P->Offset) : NULL;
	}
	// Call a script function of Obj by name with text arguments; the bool/int result in *Ret. 0 if Obj has no such function.
	// ObjArg: object parameters take that object and no text argument (EventConditional's speaker).
	static UBOOL CallScript( UObject* Obj, const TCHAR* Func, TArray<FString>& Args, INT* Ret, UObject** RetObj=NULL, UObject** ObjArg=NULL )
	{
		UFunction* F = Obj ? Obj->FindFunction( FName( Func, FNAME_Find ) ) : NULL;
		if( !F ) return 0;
		BYTE* Parms = (BYTE*)appAlloca( F->ParmsSize + 16 ); appMemzero( Parms, F->ParmsSize + 16 ); INT a = 0;
		for( TFieldIterator<UProperty> It(F); It && (It->PropertyFlags & CPF_Parm); ++It )
		{
			if( It->PropertyFlags & CPF_ReturnParm ) continue;
			if( ObjArg && It->IsA( UObjectProperty::StaticClass() ) ) { *(UObject**)(Parms + It->Offset) = *ObjArg; continue; }
			FString V = a<Args.Num() ? Args(a) : FString(); a++;
			BYTE* D = Parms + It->Offset;
			if( It->IsA( UIntProperty::StaticClass() ) ) *(INT*)D = appAtoi( *V );
			else if( It->IsA( UFloatProperty::StaticClass() ) ) *(FLOAT*)D = appAtof( *V );
			else if( It->IsA( UBoolProperty::StaticClass() ) ) *(DWORD*)D = (V==TEXT("1") || V.Caps()==TEXT("TRUE")) ? ((UBoolProperty*)*It)->BitMask : 0;
			else if( It->IsA( UNameProperty::StaticClass() ) ) *(FName*)D = FName( *V );
			else if( It->IsA( UStrProperty::StaticClass() ) ) new(D) FString( V );
			else if( It->IsA( UByteProperty::StaticClass() ) ) *D = (BYTE)appAtoi( *V );
		}
		Obj->ProcessEvent( F, Parms );
		INT R = 0; UObject* RO = NULL;
		for( TFieldIterator<UProperty> It(F); It && (It->PropertyFlags & CPF_Parm); ++It )
		{
			BYTE* D = Parms + It->Offset;
			if( It->PropertyFlags & CPF_ReturnParm )
			{
				if( It->IsA( UBoolProperty::StaticClass() ) ) R = (*(DWORD*)D & ((UBoolProperty*)*It)->BitMask) ? 1 : 0;
				else if( It->IsA( UIntProperty::StaticClass() ) ) R = *(INT*)D;
				else if( It->IsA( UObjectProperty::StaticClass() ) ) RO = *(UObject**)D;
			}
			if( It->IsA( UStrProperty::StaticClass() ) ) ((FString*)D)->~FString();
		}
		if( Ret ) *Ret = R; if( RetObj ) *RetObj = RO;
		return 1;
	}
	// Call a script event with values given in parameter order (Vals[i] points at a value of the parameter's own C type;
	// FString for strings, DWORD for bools). Fills the parameters by their offsets, so no layout is assumed.
	static UBOOL CallRaw( UObject* Obj, const TCHAR* Func, void** Vals, INT NVals )
	{
		UFunction* F = Obj ? Obj->FindFunction( FName( Func, FNAME_Find ) ) : NULL;
		if( !F ) return 0;
		BYTE* Parms = (BYTE*)appAlloca( F->ParmsSize + 16 ); appMemzero( Parms, F->ParmsSize + 16 ); INT a = 0;
		for( TFieldIterator<UProperty> It(F); It && (It->PropertyFlags & CPF_Parm); ++It )
		{
			if( It->PropertyFlags & CPF_ReturnParm ) continue;
			if( a>=NVals ) break;
			BYTE* D = Parms + It->Offset; void* V = Vals[a++];
			if( It->IsA( UStrProperty::StaticClass() ) ) new(D) FString( *(FString*)V );
			else if( It->IsA( UBoolProperty::StaticClass() ) ) *(DWORD*)D = *(DWORD*)V ? ((UBoolProperty*)*It)->BitMask : 0;
			else appMemcpy( D, V, It->GetSize() );
		}
		Obj->ProcessEvent( F, Parms );
		for( TFieldIterator<UProperty> It(F); It && (It->PropertyFlags & CPF_Parm); ++It ) if( It->IsA( UStrProperty::StaticClass() ) ) ((FString*)(Parms + It->Offset))->~FString();
		return 1;
	}
	// 1 true, 0 false, -1 not understood (the line is then never chosen)
	// FDialogEngine::VariableConditional (0x1033bc60): "Class Property op value" for a term with a '.': the actor must be of the class;
	// text compared as text with = == !=, else as numbers. No shipped line has one.
	INT VariableConditional( UObject* Actor, const FString& Term )
	{
		if( !Actor ) return 0;
		TArray<FString> W; FString Cur; for( INT i=0; i<=Term.Len(); i++ ) { const TCHAR c = i<Term.Len() ? Term[i] : ' '; if( c==' ' ) { if( Cur.Len() ) W.AddItem( Cur ); Cur = TEXT(""); } else Cur += FString::Printf( TEXT("%c"), c ); }
		if( W.Num()<4 ) return -1;
		UClass* C = FindObject<UClass>( ANY_PACKAGE, *W(0) ); UProperty* P = C ? FindField<UProperty>( C, *W(1) ) : NULL;
		if( !P || !Actor->IsA( C ) ) return -1;
		FString Value; P->ExportText( 0, Value, (BYTE*)Actor, (BYTE*)Actor, PPF_Localized );
		const FString& Op = W(2); const FString& To = W(3); const UBOOL Eq = Op==TEXT("=") || Op==TEXT("==");
		if( P->IsA( UStrProperty::StaticClass() ) && Eq ) return !appStricmp( *To, *Value );
		if( Op==TEXT("!=") ) return appStricmp( *To, *Value )!=0;
		const FLOAT a = appAtof( *Value ), b = appAtof( *To );
		if( Op==TEXT("<") ) return a<b; if( Op==TEXT("<=") ) return a<=b; if( Op==TEXT(">") ) return a>b; if( Op==TEXT(">=") ) return a>=b;
		return Eq ? a==b : -1;
	}
	// FDialogEngine::Conditional (0x1033b9c0): terms from the left, each judged with the word after it: false before AND ends it
	// with 0, true before OR with 1 (the last term keeps the word before it).
	INT Conditional( const FString& Cond, UObject* Actor=NULL )
	{
		if( Cond.InStr( TEXT(".") )>=0 )                        // terms with a comparison among them: one by one
		{
			TArray<FString> W; FString Cur; for( INT i=0; i<=Cond.Len(); i++ ) { const TCHAR c = i<Cond.Len() ? Cond[i] : ' '; if( c==' ' ) { if( Cur.Len() ) W.AddItem( Cur ); Cur = TEXT(""); } else Cur += FString::Printf( TEXT("%c"), c ); }
			INT Result = -1, Join = 0; FString Term;
			for( INT i=0; i<=W.Num(); i++ )
			{
				const INT J = i==W.Num() ? Join : W(i).Caps()==TEXT("AND") ? 1 : W(i).Caps()==TEXT("OR") ? 2 : 0;
				if( i<W.Num() && !J ) { Term += (Term.Len() ? TEXT(" ") : TEXT("")); Term += W(i); continue; }
				Join = J;
				if( Term.InStr( TEXT(".") )>=0 ) { FString Flat; for( INT k=0; k<Term.Len(); k++ ) Flat += FString::Printf( TEXT("%c"), Term[k]=='(' || Term[k]==')' || Term[k]==',' ? ' ' : Term[k] ); Result = VariableConditional( Actor, Flat ); }
				else Result = Conditional( Term, Actor );
				if( Result==-1 || (Join==1 && !Result) || (Join==2 && Result==1) ) return Result;
				Term = TEXT("");
			}
			return Result;
		}
		ALevelInfo* Info = Level->GetLevelInfo(); UObject* Input = LevelVar( Info, TEXT("DialogInput") );
		const TCHAR* P = *Cond; INT Result = -1, Join = 0;          // Join: 0 first, 1 and, 2 or
		while( 1 )
		{
			while( *P==' ' ) P++;
			if( !*P ) break;
			UBOOL Not = 0; while( *P=='!' || *P==' ' ) { if( *P=='!' ) Not = 1; P++; }      // any '!' in the term: negated once
			if( *P=='(' || !appIsAlpha( *P ) ) return -1;
			FString Name; while( appIsAlnum( *P ) || *P=='_' ) Name += FString::Printf( TEXT("%c"), *P++ );
			while( *P==' ' ) P++;
			TArray<FString> Args;
			if( *P=='(' )
			{
				P++; FString Cur;
				while( *P && *P!=')' ) { if( *P==',' ) { Args.AddItem( Cur ); Cur = TEXT(""); } else if( *P!=' ' ) Cur += FString::Printf( TEXT("%c"), *P ); P++; }
				if( *P!=')' ) return -1; P++;
				if( Cur.Len() || Args.Num() ) Args.AddItem( Cur );
			}
			// EventConditional (0x1033c1f0) knows 26 names (others: -1), three of them standing for other events (DS9Phase:
			// OpsLevel, the character first, none: any; PlayerIs: IsPlayer; InPlace: PlayerInPlace). Its rules per name: the
			// arguments it reads (missing: -1); the speaker given to the conditions about him (none: false); ObjectiveCompleted
			// 1..9; LowAmmo( amount ) for any weapon, LowAmmo( weapon, whole amount ); PlayerFaceEnemy false unless the speaker is
			// a pawn with an enemy that is no player. A false found before the call is negated by '!' as the script's would be.
			static const TCHAR* Known[][2] = { {TEXT("OBJECTIVECOMPLETED"),TEXT("1")}, {TEXT("PLAYERFACEENEMY"),TEXT("0")}, {TEXT("ENEMYISA"),TEXT("1")},
				{TEXT("ENEMYISINTELLIGENT"),TEXT("0")}, {TEXT("FRIENDCLOSE"),TEXT("1")}, {TEXT("ALARMTRIGGERED"),TEXT("0")}, {TEXT("TURRETTRIGGERED"),TEXT("0")},
				{TEXT("TAGEXISTS"),TEXT("1")}, {TEXT("PLAYERIS"),TEXT("1")}, {TEXT("LOWAMMO"),TEXT("1")}, {TEXT("DS9PHASE"),TEXT("1")}, {TEXT("LOWSHIELD"),TEXT("1")},
				{TEXT("POISONED"),TEXT("0")}, {TEXT("LOWHEALTH"),TEXT("1")}, {TEXT("RESCUEDMORETHAN"),TEXT("1")}, {TEXT("SPECIALCONDITION"),TEXT("1")},
				{TEXT("INPLACE"),TEXT("1")}, {TEXT("COMMUNICATIONBLOCKED"),TEXT("0")}, {TEXT("CLOSETOBAJORANSURVIVOR"),TEXT("0")}, {TEXT("HASITEM"),TEXT("1")},
				{TEXT("ITEMREADY"),TEXT("1")}, {TEXT("USINGITEM"),TEXT("1")}, {TEXT("INBEAMDOWNZONE"),TEXT("0")}, {TEXT("TIMEPASSED"),TEXT("2")},
				{TEXT("CANBEAMDOWNITEMS"),TEXT("0")}, {TEXT("PLAYERHOLDINGWEAPON"),TEXT("0")} };
			const FString U = Name.Caps(); INT Need = -1;
			for( INT k=0; k<ARRAY_COUNT(Known); k++ ) if( U==Known[k][0] ) Need = appAtoi( Known[k][1] );
			if( Need<0 ) return -1;
			INT Given = 0; while( Given<Args.Num() && Args(Given).Len() ) Given++;
			if( Given<Need ) return -1;
			if( U==TEXT("DS9PHASE") ) { Name = TEXT("OpsLevel"); if( Args.Num()==1 ) { Args.Insert( 0 ); new(&Args(0)) FString; } }
			else if( U==TEXT("PLAYERIS") ) Name = TEXT("IsPlayer");
			else if( U==TEXT("INPLACE") ) Name = TEXT("PlayerInPlace");
			INT V = 0, Pre = -2; UObject* Speaker = Actor; UObject** ObjArg = NULL;
			if( U==TEXT("OBJECTIVECOMPLETED") ) { const INT Id = appAtoi( *Args(0) ); if( Id<1 || Id>9 ) return -1; }
			if( U==TEXT("LOWAMMO") )
			{
				const FLOAT Amount = appAtof( *Args(0) );
				if( Amount!=0.f ) { Args.Empty(); new(Args) FString(); new(Args) FString( FString::Printf( TEXT("%f"), Amount ) ); }
				else { if( Given<2 ) return -1; Args(1) = FString::Printf( TEXT("%i"), appAtoi( *Args(1) ) ); }
			}
			if( U==TEXT("PLAYERFACEENEMY") || U==TEXT("ENEMYISINTELLIGENT") || U==TEXT("ENEMYISA") || U==TEXT("FRIENDCLOSE") )
			{
				ObjArg = &Speaker;
				APawn* SP = Actor && Actor->IsA( APawn::StaticClass() ) ? (APawn*)Actor : NULL;
				if( !Actor || (U==TEXT("PLAYERFACEENEMY") && (!SP || !SP->Enemy || SP->Enemy->bIsPlayer)) ) Pre = 0;
			}
			if( Pre!=-2 ) V = Pre;
			else if( !CallScript( Input, *Name, Args, &V, NULL, ObjArg ) ) return -1;
			// The words up to AND or OR belong to the term; the condition reads only its own arguments (a note after it, as
			// "SpecialCondition( DoorLocked ) - Use CTVE_Communication to set area", is passed over), a '!' among them counts.
			INT NextJoin = 0;
			while( *P )
			{
				while( *P==' ' ) P++;
				if( !*P ) break;
				FString Word; while( *P && *P!=' ' ) { if( *P=='!' ) Not = 1; Word += FString::Printf( TEXT("%c"), *P++ ); }
				if( Word.Caps()==TEXT("AND") ) { NextJoin = 1; break; } if( Word.Caps()==TEXT("OR") ) { NextJoin = 2; break; }
			}
			V = Not ? !V : (V!=0);
			Result = V;
			if( !NextJoin ) break;
			Join = NextJoin;
			if( Join==1 && !V ) return 0;
			if( Join==2 && V ) return 1;
		}
		return Result;
	}

	/*--- choosing and starting lines ---*/
	static FString SpeakerTagOf( AActor* A ) { FName N = ActorName( A, TEXT("Speaker_Tag") ); return N==NAME_None ? FString() : FString( *N ).Caps(); }
	static FName ActorName( AActor* A, const TCHAR* Var )
	{
		UNameProperty* P = A ? DS9CachedField<UNameProperty>( A->GetClass(), Var ) : NULL;
		return P ? *(FName*)((BYTE*)A + P->Offset) : NAME_None;
	}
	// FindBestDialogLine (0x10333520). Followers (see Init) are left out for a conversation's start (StartDialog, the script's
	// FindBestDialogLine, the barks, a following or return line chosen when due: FindMatchingLines 0x10337020 with mask 1).
	INT FindBest( AActor* Actor, const FString& Key, FName Filter, INT* Count=NULL, UBOOL SkipFollowers=1 )
	{
		TArray<INT> M; Matching( Key, M, SkipFollowers ); if( Count ) *Count = M.Num();
		if( M.Num()==1 ) return M(0);                        // a single match is not tested
		INT Best = -1, BestScore = -9999999; FName DTag = ActorName( Actor, TEXT("Dialogue_Tag") );
		for( INT i=0; i<M.Num(); i++ )
		{
			FDlgLine& L = Lines(M(i)); INT Score = 0;
			if( Filter==NAME_None ) { if( L.Tag!=NAME_None ) { if( !Actor || DTag!=L.Tag ) continue; Score += 100000; } }
			else if( L.Tag!=Filter ) continue;
			if( CheckMission( M(i), 0 )<0 ) continue;
			if( L.Condition.Len() ) { if( Conditional( L.Condition, Actor )<1 ) continue; Score += 1000000; }
			Score -= (L.LineId / 100) * 10000;
			// minus the times the line was played (a short of the line that StartLine 0x10333f40 counts up; PAN lines: a random
			// 0..14); on equal scores the last line. (Read once as the record number: the follower rule above is what starts
			// M07_WorfL1's Jem'Hadar conversation at its first line.)
			Score -= L.Type==TEXT("PAN") ? appRand() % 15 : L.Uses;
			if( Score>=BestScore ) { Best = M(i); BestScore = Score; }
		}
		return Best;
	}
	FDlgThread* Thread( INT Id ) { for( INT i=0; i<Threads.Num(); i++ ) if( Threads(i).Id==Id ) return &Threads(i); return NULL; }
	static UBOOL Alive( AActor* A ) { return A && !A->bDeleteMe; }
	AActor* SpeakerFor( AActor* Caller, const FDlgLine& L )
	{
		const UBOOL Remote = L.HasCam && (L.Cam.Flags & (CAM_Video|CAM_Hail));      // over the communicator: never the caller
		return KeepVoice( L, Remote, !Remote && Caller && SpeakerTagOf( Caller )==L.Speaker ? Caller : ScriptSpeaker( Caller, L, Remote ) );
	}
	AActor* ScriptSpeaker( AActor* Caller, const FDlgLine& L, UBOOL Remote )
	{
		APlayerPawn* P = (APlayerPawn*)LevelVar( Level->GetLevelInfo(), TEXT("Player") ); if( !P ) return Caller;
		// as the original (0x1033406e): GetSpeakerActor( speaker, the line's TAG, bForceUseHudMeshActor = over the communicator ); without
		// the flag the script picks any actor with the speaker's tag within 1000 units of the camera, the player herself included
		TArray<FString> Args; Args.AddItem( L.Speaker ); Args.AddItem( *L.Tag ); Args.AddItem( Remote ? TEXT("1") : TEXT("0") ); UObject* R = NULL; INT Dummy;
		CallScript( P, TEXT("GetSpeakerActor"), Args, &Dummy, &R );
		AActor* A = R && R->IsA( AActor::StaticClass() ) ? (AActor*)R : NULL;
		// DS9-on-469e: several actors share a speaker tag (the intro's two researchers are both OOF) and the line's TAG names none
		// of them (the scream ZTO005 carries START_G00A4, its CTVE_PlaySpeech's line tag): the script takes the one nearest the
		// camera, there the researcher Ronell at her spline's pause, who then took Zoto's scream, its ElecIdle and the close-up
		// (and ran in place in it when the animation ended). The record's first three letters name the character whose voice
		// it is; the actor with that Dialogue_Tag, near enough for the script to find it, is taken instead.
		FName Who( *L.Rec.Left( 3 ), FNAME_Find );
		if( !Remote && A && Who!=NAME_None && SpeakerTagOf( A )==L.Speaker && ActorName( A, TEXT("Dialogue_Tag") )!=Who && ActorName( A, TEXT("Dialogue_Tag") )!=L.Tag )
		{
			Args(1) = L.Rec.Left( 3 ); UObject* R2 = NULL;
			CallScript( P, TEXT("GetSpeakerActor"), Args, &Dummy, &R2 );
			if( R2 && R2->IsA( AActor::StaticClass() ) && ActorName( (AActor*)R2, TEXT("Dialogue_Tag") )==Who && SpeakerTagOf( (AActor*)R2 )==L.Speaker )
				A = (AActor*)R2;
		}
		return A ? A : Caller;
	}
	AActor* KeepVoice( const FDlgLine& L, UBOOL Remote, AActor* Out )
	{
		// DS9-on-469e: a CIN line spoken in the room, not over the communicator, keeps the actor who voiced that character's
		// last such line in the same conversation (the line's mission column: K05, W07, ...) in the last minute, when the
		// script finds nobody near the camera and falls back to the HUD's head
		// (CM05_Kira: KRA175 and DAX156 have no camera of their own and start on the planet shot, 2500 units from the bridge;
		// Dax then spoke on the bridge with no mouth moving). A character first heard over the HUD stays there.
		// (the key by Printf: 469e's FString::operator+ is not const, so 'L.Mission + ...' on this const line made garbage)
		static FName Hud( TEXT("DS9_Hud_Mesh_Actor") );
		const DOUBLE Now = Level->GetLevelInfo() ? Level->GetLevelInfo()->TimeSeconds : 0.0;
		if( !Remote && L.Type==TEXT("CIN") && Out && Out->GetClass()->GetFName()==Hud )
		{
			const FString Key = FString::Printf( TEXT("%s:%s"), *L.Mission, *L.Speaker ); INT* I = CinVoice.Find( Key ); DOUBLE* T = CinVoiceAt.Find( Key );
			if( NativeLog()>1 ) fprintf( stderr, "DS9Dialog: %ls: key [%ls] mission [%ls] speaker [%ls] found %d\n", *L.Rec, *Key, *L.Mission, *L.Speaker, I ? *I : -1 );
			if( I && T && *I>=0 && *I<Level->Actors.Num() && Alive( Level->Actors(*I) ) && SpeakerTagOf( Level->Actors(*I) )==L.Speaker && Now - *T < 60.0 )
			{
				if( NativeLog() ) fprintf( stderr, "DS9Dialog: %s keeps %s's voice (the HUD's head was found)\n", TCHAR_TO_ANSI(*L.Rec), TCHAR_TO_ANSI(Level->Actors(*I)->GetName()) );
				Out = Level->Actors(*I); KeptActor = Out; KeptFor = &L;
			}
		}
		if( NativeLog()>1 && Out ) fprintf( stderr, "DS9Dialog: %s: voice %s, tag %s, type %s, remote %d\n", TCHAR_TO_ANSI(*L.Rec), TCHAR_TO_ANSI(Out->GetName()), TCHAR_TO_ANSI(*SpeakerTagOf( Out )), TCHAR_TO_ANSI(*L.Type), Remote );
		if( !Remote && L.Type==TEXT("CIN") && Out && Out->GetClass()->GetFName()!=Hud && SpeakerTagOf( Out )==L.Speaker )
			for( INT i=0; i<Level->Actors.Num(); i++ ) if( Level->Actors(i)==Out ) { const FString Key = FString::Printf( TEXT("%s:%s"), *L.Mission, *L.Speaker ); CinVoice.Set( *Key, i ); CinVoiceAt.Set( *Key, Now ); break; }
		return Out;
	}
	AActor* ListenerFor( AActor* Speaker, const FDlgLine& L )
	{
		if( !Speaker ) return NULL;
		const UBOOL Tagged = L.Listener.Len()==3; APawn* Best = NULL; FLOAT BestD = Tagged ? 1e30f : 800.f * 800.f; APlayerPawn* Pl = (APlayerPawn*)LevelVar( Level->GetLevelInfo(), TEXT("Player") );
		if( !Tagged && LetterBox() ) return NULL;        // without a tag: the nearest pawn within 800, the player counting as five times nearer (0x10333f40)
		for( APawn* P = Level->GetLevelInfo()->PawnList; P; P = P->nextPawn )
		{
			if( P==Speaker || P->bDeleteMe || (Tagged && SpeakerTagOf( P )!=L.Listener) ) continue;
			FLOAT D = (P->Location - Speaker->Location).SizeSquared();
			if( !Tagged ) { if( D>800.f * 800.f ) continue; if( P==Pl ) D /= 25.f; }
			if( D<BestD ) { BestD = D; Best = P; }
		}
		return Best;
	}
	static void SetLevelVar( ALevelInfo* Info, const TCHAR* Name, void* Value, INT Size )
	{
		UProperty* P = Info ? DS9CachedField<UProperty>( Info->GetClass(), Name ) : NULL; if( P ) appMemcpy( (BYTE*)Info + P->Offset, Value, Size );
	}
	UBOOL LetterBox()
	{
		APlayerPawn* P = (APlayerPawn*)LevelVar( Level->GetLevelInfo(), TEXT("Player") ); if( !P || !P->myHUD ) return 0;
		TArray<FString> A; INT R = 0; return CallScript( P->myHUD, TEXT("IsLetterBoxOn"), A, &R ) && R;
	}
	DOUBLE RealNow()                                     // LevelInfo.NoPauseTimeSeconds
	{
		static UFloatProperty* P = NULL; static UBOOL Tried = 0; if( !Tried++ ) P = FindField<UFloatProperty>( ALevelInfo::StaticClass(), TEXT("NoPauseTimeSeconds") );
		ALevelInfo* I = Level->GetLevelInfo(); return P ? (DOUBLE)*(FLOAT*)((BYTE*)I + P->Offset) : (DOUBLE)I->TimeSeconds;
	}
	DOUBLE NowOf( const FDlgThread& T ) { return T.RealTime ? RealNow() : (DOUBLE)Level->GetLevelInfo()->TimeSeconds; }
	UBOOL IsTypePlaying( const TCHAR* Type ) { for( INT i=0; i<Threads.Num(); i++ ) if( Lines(Threads(i).Line).Type==Type ) return 1; return 0; }
	UBOOL IsSpecial( INT Index )                         // 0x10333a10
	{
		if( Index<0 || Index>=Lines.Num() ) return 0;
		const FDlgLine& L = Lines(Index); if( L.Uses || L.LineId>799 ) return 0;
		return (L.Tag!=NAME_None && appStrlen( *L.Tag )!=3) || L.Event.Len()>0;
	}
	UBOOL TakesOver( AActor* Speaker, const FDlgLine& L, INT Id )
	{
		AActor* Talker = LevelVar( Level->GetLevelInfo(), TEXT("Talker") ); if( !Talker || Talker==Speaker ) return 1;
		const FDlgThread* T = NULL; for( INT i=0; i<Threads.Num(); i++ ) if( Threads(i).Speaker==Talker && Threads(i).Id!=Id ) T = &Threads(i);
		if( !T ) return 1;
		const INT Had = Lines(T->Line).Priority; if( L.Priority!=Had ) return L.Priority<Had;
		FVector Cam; if( !Speaker || !DS9CameraPos( Level, Cam ) ) return 1;
		return (Speaker->Location - Cam).SizeSquared()<(Talker->Location - Cam).SizeSquared();
	}
	// StartLine: play line Index on thread Id (0: a new thread). Returns the thread id, 0 if it did not start.
	INT StartLine( AActor* Caller, INT Index, INT Id )
	{
		Index = CheckMission( Index, 1 ); if( Index<0 ) return 0;
		FDlgLine& L = Lines(Index); AActor* Speaker = SpeakerFor( Caller, L ); ALevelInfo* Info = Level->GetLevelInfo();
		for( INT i=0; i<Threads.Num(); i++ )          // a speaker already talking keeps a more important line
		{
			FDlgThread& T = Threads(i); if( T.Id==Id || T.Speaker!=Speaker || !Speaker ) continue;
			const FDlgLine& Had = Lines(T.Line);
			if( Had.Priority < L.Priority ) return 0;
			if( Had.Priority==L.Priority && Had.Type!=L.Type )     // as important, of another type: it waits until the speaker is free
			{
				FDlgQueued Q; Q.Id = Id ? Id : NextId++; Q.Line = Index; Q.Caller = Caller; Q.Speaker = Speaker;
				for( INT q=Queue.Num()-1; q>=0; q-- ) if( Queue(q).Speaker==Speaker && Lines(Queue(q).Line).Priority>=L.Priority ) Queue.Remove( q );
				if( FDlgThread* Own = Id ? Thread( Id ) : NULL ) Threads.Remove( Own - &Threads(0) );
				Queue.AddItem( Q ); if( NativeLog() ) fprintf( stderr, "DS9Dialog: line %s waits\n", TCHAR_TO_ANSI(*L.Rec) );
				return Q.Id;
			}
			Threads.Remove( i-- );
		}
		for( INT q=Queue.Num()-1; q>=0; q-- ) if( Queue(q).Speaker==Speaker && Queue(q).Id!=Id && Lines(Queue(q).Line).Priority>L.Priority ) Queue.Remove( q );
		if( !Id && L.Type.Len() && L.Type[0]=='H' )       // a new hail ends the others (HAL HOP HBO HCL HUD)
			for( INT i=Threads.Num()-1; i>=0; i-- ) if( Lines(Threads(i).Line).Type[0]=='H' ) { DS9StopSpeech( Threads(i).Speaker ); Threads.Remove( i ); }
		FString Pkg = L.General ? FString(TEXT("GEN_Dialogue")) : MissionFile;
		USound* Sound = (USound*)UObject::StaticLoadObject( USound::StaticClass(), NULL, *(Pkg + TEXT(".") + L.Rec), NULL, LOAD_NoWarn | LOAD_Quiet, NULL );
		FLOAT Length = Sound ? Sound->GetDuration() : 3.5f;
		if( !Sound ) debugf( TEXT("DS9Dialog: no sound %s.%s"), *Pkg, *L.Rec );
		Length += appAtof( *L.Pause );
		FDlgThread* T = Id ? Thread( Id ) : NULL;
		const UBOOL NewThread = !T;
		if( !T ) { INT n = Threads.AddZeroed(); T = &Threads(n); T->Id = Id ? Id : NextId++; T->Return = -1; }
		T->Line = Index; T->Caller = Caller; T->Speaker = Speaker; T->Start = Info->TimeSeconds;
		T->RealTime = L.Type==TEXT("HUD"); T->End = (T->RealTime ? RealNow() : (DOUBLE)Info->TimeSeconds) + Length + 0.25;
		// the thread remembers the line whose return it will play: a new thread this line's (or none), a thread that remembers
		// none this line's (0x10334a2e); the first one stays
		if( NewThread || T->Return<0 ) T->Return = (L.Return>=0 || L.ReturnQuery.Len()) ? Index : -1;
		L.Uses++;
		FName SpeakerName( *L.Speaker );
		if( NativeLog() )
		{
			APlayerPawn* P = (APlayerPawn*)LevelVar( Info, TEXT("Player") ); AActor* View = P ? (P->ViewTarget ? P->ViewTarget : P) : NULL;
			fprintf( stderr, "DS9Dialog: speech %s by %s, %.0f units from the view (%s)%s\n", TCHAR_TO_ANSI(*L.Rec), Speaker ? TCHAR_TO_ANSI(Speaker->GetName()) : "nobody",
				Speaker && View ? (Speaker->Location - View->Location).Size() : -1.f, View ? TCHAR_TO_ANSI(View->GetName()) : "none", Sound ? "" : " (no sound)" );
		}
		if( Sound && Speaker && !GDS9FastForward )
		{
			FLOAT Volume = (L.Type==TEXT("DIE") || L.Type==TEXT("PAN") || L.Type==TEXT("FSE") || L.Type==TEXT("BAT")) ? 1.4f : (L.Type==TEXT("EXG") ? 0.3f : 0.65f);
			DWORD NoReverb = L.Type==TEXT("HUD"), NoHighPass = L.HasCam && (L.Cam.Flags & CAM_Video) && !(L.Cam.Flags & CAM_Hail); void* V[4] = { &Sound, &Volume, &NoReverb, &NoHighPass };
			// a kept voice is heard as the HUD's head was, wherever its character stands (CM05_Kira: KRA175 and DAX156 begin on
			// the planet shot, 2980 units from the bridge; the speech's radius is 1100)
			GDS9SpeechAtView = KeptActor==Speaker && KeptFor==&L ? Speaker : NULL; KeptActor = NULL; KeptFor = NULL;
			CallRaw( Speaker, TEXT("PlaySpeech"), V, 4 );
			GDS9SpeechAtView = NULL;
		}
		AActor* Listener = ListenerFor( Speaker, L ); T->Listener = Listener;
		APawn* SpeakerPawn = Speaker && Speaker->IsA( APawn::StaticClass() ) ? (APawn*)Speaker : NULL;
		const UBOOL Takes = TakesOver( Speaker, L, T->Id );
		if( SpeakerPawn && Takes )
		{
			SetLevelVar( Info, TEXT("Talker"), &SpeakerPawn, sizeof(APawn*) ); SetLevelVar( Info, TEXT("Listener"), &Listener, sizeof(AActor*) );
			FName Type( *L.Type ); SetLevelVar( Info, TEXT("CurrentLineType"), &Type, sizeof(FName) );
		}
		APlayerPawn* Player = (APlayerPawn*)LevelVar( Info, TEXT("Player") );
		for( INT f=0; f<2; f++ )                         // SPEAKER FACE, LISTENER FACE
		{
			AActor* A = f ? Listener : Speaker; const INT Fx = f ? L.ListenerFace : L.SpeakerFace; if( Fx<0 || !A || !A->IsA( APawn::StaticClass() ) ) continue;
			static UByteProperty* FaceP = NULL; static UFloatProperty* TimerP = NULL; static UBOOL Tried = 0;
			if( !Tried++ ) { FaceP = FindField<UByteProperty>( APawn::StaticClass(), TEXT("FacialExpression") ); TimerP = FindField<UFloatProperty>( APawn::StaticClass(), TEXT("FacialTimer") ); }
			if( FaceP && TimerP ) { *((BYTE*)A + FaceP->Offset) = (BYTE)Fx; *(FLOAT*)((BYTE*)A + TimerP->Offset) = Info->TimeSeconds + Length + 0.75f; }
		}
		if( Player && Player->myHUD && L.Text.Len() && L.Text[0]!='[' && Takes )
		{
			void* V[4] = { &L.Text, &Length, &SpeakerName, &Speaker }; CallRaw( Player->myHUD, TEXT("HudText"), V, 4 );
		}
		AnimateImpl( Speaker, L.SpeakerAnim ); AnimateImpl( Listener, L.ListenerAnim );
		double Wall = DS9WallSeconds();       // the wall clock too: screenshots are taken by it
		if( NativeLog() ) fprintf( stderr, "DS9Dialog: %.3f (wall %.3f) thread %d line %s %s (%.1f s, type %s, speaker %s): %s\n", Info->TimeSeconds, Wall, T->Id, TCHAR_TO_ANSI(*L.Rec), TCHAR_TO_ANSI(*L.Key), Length, TCHAR_TO_ANSI(*L.Type), Speaker ? TCHAR_TO_ANSI(Speaker->GetName()) : "none", TCHAR_TO_ANSI(*L.Text.Left( 60 )) );
		return T->Id;
	}
	static void AnimateImpl( AActor* A, FName Seq )
	{
		// only a pawn in state Frozen (held by a cinematic) plays the line's animation: the original compares the state's name
		// with 'Frozen' and skips the call when they differ (0x103356c0 cmp / jne)
		UBOOL Frozen = A && A->GetStateFrame() && A->GetStateFrame()->StateNode && A->GetStateFrame()->StateNode->GetFName()==FName( TEXT("Frozen"), FNAME_Find );
		if( NativeLog() && A && Seq!=NAME_None ) fprintf( stderr, "DS9Dialog: animation %s for %s in state %s: %s\n", TCHAR_TO_ANSI(*Seq), TCHAR_TO_ANSI(A->GetName()),
			A->GetStateFrame() && A->GetStateFrame()->StateNode ? TCHAR_TO_ANSI(A->GetStateFrame()->StateNode->GetName()) : "-", Frozen ? "played" : "not played (not Frozen)" );
		if( !A || Seq==NAME_None || !Frozen ) return;
		FLOAT Rate = 1.f, Tween = 0.3f; void* V[3] = { &Seq, &Rate, &Tween }; CallRaw( A, TEXT("PlayDialogAnim"), V, 3 );
	}
	INT PlayKey( AActor* Actor, const FString& Key, FName Filter, INT Id=0 )
	{
		INT Best = FindBest( Actor, Key, Filter );
		if( Best<0 && Key.Left( 3 )==TEXT("HAL") && Key.Len()>6 && Key.Mid( 6, 3 )!=TEXT("___") ) Best = FindBest( Actor, FString(TEXT("HOP")) + Key.Mid( 3 ), NAME_None );
		if( Best<0 ) { if( NativeLog() ) fprintf( stderr, "DS9Dialog: no line for %s\n", TCHAR_TO_ANSI(*Key) ); return 0; }
		return StartLine( Actor, Best, Id );
	}
	FString BuildKey( AActor*& Actor, FString Type, FName Filter, FName Listener, FName Speaker, const FString& LineId, UBOOL& Ok )
	{
		Ok = 1; Type = Type.Caps();
		if( Type==TEXT("HAL") && Filter==NAME_None )
		{
			if( appStrlen( *Listener )!=3 ) { Ok = 0; return FString(); }
			Type = TEXT("HOP"); AActor* P = LevelVar( Level->GetLevelInfo(), TEXT("Player") ); if( P ) Actor = P;
		}
		FString Spk = Speaker!=NAME_None ? FString( *Speaker ) : (Actor ? FString( *ActorName( Actor, TEXT("Speaker_Tag") ) ) : FString());
		if( Spk==TEXT("None") ) Spk = TEXT("");
		FString Key = Type + Spk.Caps();
		if( Listener!=NAME_None ) { if( Key.Len()==3 ) Key += TEXT("???"); Key += FString( *Listener ).Caps(); }
		if( LineId.Len()==3 ) { if( Key.Len()==3 ) Key += TEXT("??????"); else if( Key.Len()==6 ) Key += TEXT("???"); Key += LineId; }
		return Key;
	}

	/*--- cameras (GetCameraData 0x10336710) ---*/
	// Pos comes in as the point the camera looks at (the script passes the talker's head) and goes out as the camera.
	// Returns the camera flags (1 absolute, 2 relative, 8 moving); 0 when no playing line has a camera.
	DWORD CameraData( FVector& Pos, FRotator& Rot, FLOAT& Fov, FLOAT& Dist )
	{
		FDlgThread* T = NULL;
		for( INT i=0; i<Threads.Num() && !T; i++ ) if( Lines(Threads(i).Line).HasCam && Threads(i).Speaker ) T = &Threads(i);
		if( !T ) return 0;
		const FDlgCam& C = Lines(T->Line).Cam; FVector Focus = Pos;
		Fov = C.V[7];
		if( C.Flags & CAM_Numbered ) { Dist = C.V[1]; return 0; }
		const FLOAT Deg = 182.04444885253906f;
		if( C.Flags & (CAM_Absolute|CAM_Relative) )
		{
			Pos = FVector( C.V[1], C.V[2], C.V[3] ); Rot = FRotator( (INT)(C.V[4]*Deg), (INT)(C.V[5]*Deg), (INT)(C.V[6]*Deg) );
			if( (C.Flags & CAM_Relative) && Alive( T->Speaker ) )
			{
				AActor* S = T->Speaker; FDS9Coords K = DS9UnitCoords(); DS9Rotate( K, S->Rotation.Pitch, S->Rotation.Yaw, S->Rotation.Roll );
				Pos = DS9AlongAxes( Pos, K ) + S->Location; Rot += S->Rotation;
			}
		}
		if( C.Flags & CAM_Moving )
		{
			FLOAT Time = (FLOAT)(Level->GetLevelInfo()->TimeSeconds - T->Start);
			FVector D = Pos - Focus;
			if( Abs( D.X )<0.0001f && Abs( D.Y )<0.0001f && Abs( D.Z )<0.0001f )
				{ FDS9Coords K = DS9UnitCoords(); DS9Unrotate( K, Rot.Pitch, Rot.Yaw, Rot.Roll ); D = FVector( -K.X[0], -K.X[1], -K.X[2] ); }
			if( C.V[9]!=0.f )
			{
				FLOAT Len = D.Size(), New = Max( Len - Time*C.V[9], 0.f );
				if( Len>0.f ) D = D * (New / Len);
			}
			if( Abs( C.V[10] )>=0.0001f || Abs( C.V[11] )>=0.0001f || Abs( C.V[12] )>=0.0001f )
			{
				Rot.Roll += (INT)(Time*C.V[12]*Deg);
				FDS9Coords K = DS9UnitCoords(); DS9Rotate( K, (INT)(Time*C.V[10]*Deg), (INT)(Time*C.V[11]*Deg), 0 ); D = DS9AlongAxes( D, K );
			}
			if( C.V[8]!=0.f ) Fov = Clamp( Time*C.V[8] + Fov, 0.f, 180.f );
			Pos = Focus + D; FRotator Look = DS9VectorRotation( -D ); Rot.Pitch = Look.Pitch; Rot.Yaw = Look.Yaw;
		}
		return C.Flags & 0xb;
	}

	/*--- the pad's A in a scene (console command DS9SkipLine): the lines being spoken end now, the next ones start ---*/
	UBOOL SkipLine()
	{
		UBOOL Any = 0;
		for( INT i=0; i<Threads.Num(); i++ )
			if( NowOf( Threads(i) )<Threads(i).End ) { Threads(i).End = NowOf( Threads(i) ); DS9StopSpeech( Threads(i).Speaker ); Any = 1; }
		if( Any ) Tick();
		if( NativeLog() ) fprintf( stderr, "DS9Dialog: skip line: %s\n", Any ? "ended" : "nothing playing" );
		return Any;
	}

	/*--- what pawns say by themselves (execDialogTick 0x1033efb0, PawnTalkToPlayer 0x10340c30; DS9_NO_BARKS=1: nothing) ---*/
	struct FBarkVars
	{
		UClass* Pawn; UIntProperty *OldHealth, *Flags, *LastTTP, *LastLine; UObjectProperty* OldEnemy; UFloatProperty *LastTry, *LastSpeak, *Obstruction; UStrProperty *Command, *OldCommand;
		UBoolProperty *Friend, *Leading, *Attacking, *NoAction, *NoAuto; UObjectProperty* Start; UBOOL Ok;
	};
	static const FBarkVars& Bark()
	{
		static FBarkVars V; static UBOOL Tried = 0;
		if( Tried++ ) return V;
		appMemzero( &V, sizeof V ); UClass* C = V.Pawn = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_Pawn") ); if( !C ) return V;
		V.OldHealth = FindField<UIntProperty>( C, TEXT("DLG_OldHealth") ); V.Flags = FindField<UIntProperty>( C, TEXT("DLG_Flags") ); V.LastTTP = FindField<UIntProperty>( C, TEXT("DLG_LastSpokenTTP") );
		V.LastLine = FindField<UIntProperty>( C, TEXT("DLG_LastSpokenLine") ); V.OldEnemy = FindField<UObjectProperty>( C, TEXT("DLG_OldEnemy") );
		V.LastTry = FindField<UFloatProperty>( C, TEXT("DLG_LastAttemptedSpeakTime") ); V.LastSpeak = FindField<UFloatProperty>( C, TEXT("DLG_LastSpeakTime") );
		V.Command = FindField<UStrProperty>( C, TEXT("DLG_Command") ); V.OldCommand = FindField<UStrProperty>( C, TEXT("DLG_OldCommand") );
		V.Friend = FindField<UBoolProperty>( C, TEXT("bFriend") ); V.Leading = FindField<UBoolProperty>( C, TEXT("bIsLeading") ); V.Attacking = FindField<UBoolProperty>( C, TEXT("bIsAttacking") );
		V.Obstruction = FindField<UFloatProperty>( AActor::StaticClass(), TEXT("ObstructionFactor") ); V.NoAction = FindField<UBoolProperty>( ALevelInfo::StaticClass(), TEXT("bNoActionLevel") );
		UClass* PC = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") ); UClass* SC = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerStart") );
		V.Start = PC ? FindField<UObjectProperty>( PC, TEXT("PlayerStart") ) : NULL; V.NoAuto = SC ? FindField<UBoolProperty>( SC, TEXT("bNoAutoTriggerDialog") ) : NULL;
		V.Ok = V.OldHealth && V.Flags && V.LastTTP && V.LastLine && V.OldEnemy && V.LastTry && V.LastSpeak && V.Command && V.OldCommand && V.Friend && V.Leading && V.Attacking && V.NoAction;
		if( !V.Ok ) debugf( TEXT("DS9Dialog: CTVE_Pawn lacks the DLG_ variables: no barks") );
		return V;
	}
	static UBOOL Bit( UObject* O, UBoolProperty* P ) { return P && (*(DWORD*)((BYTE*)O + P->Offset) & P->BitMask)!=0; }
	template<class T> static T& At( UObject* O, UProperty* P ) { return *(T*)((BYTE*)O + P->Offset); }
	static FVector Facing( const FRotator& R ) { FDS9Coords K = DS9UnitCoords(); DS9Unrotate( K, R.Pitch, R.Yaw, R.Roll ); return FVector( K.X[0], K.X[1], K.X[2] ); }
	UBOOL TalksToPlayer( APawn* P, APlayerPawn* Pl, UBOOL NoAction )
	{
		if( P->Enemy || !Pl || Pl->Health<=0 ) return 0;
		const FVector D = P->Location - Pl->Location; const FLOAT Dist = D.Size(); if( Dist>200.f || Pl->Velocity.Size()>200.f || Dist<0.001f ) return 0;
		const FLOAT Face = (Facing( P->Rotation ) | D) / Dist;
		if( !NoAction ) return Face<-0.7f || (Dist<75.f && Face<-0.3f);
		return ((Facing( Pl->Rotation ) | D) / Dist)>=0.7f && (Face<-0.7f || (Dist<75.f && Face<0.7f));
	}
	static UBOOL AskPawn( UObject* O, const TCHAR* Event, AActor* Arg )      // a bool event with one actor
	{
		UFunction* F = O ? O->FindFunction( FName( Event ) ) : NULL; if( !F || F->ParmsSize>64 ) return 0;
		BYTE Parms[64]; appMemzero( Parms, sizeof Parms ); for( TFieldIterator<UProperty> It(F); It && (It->PropertyFlags & CPF_Parm); ++It ) if( !(It->PropertyFlags & CPF_ReturnParm) ) { *(AActor**)(Parms + It->Offset) = Arg; break; }
		O->ProcessEvent( F, Parms ); UProperty* R = F->GetReturnProperty(); return R && *(DWORD*)(Parms + R->Offset)!=0;
	}
	void Barks( FLOAT Dt )
	{
		static UBOOL Off = getenv( "DS9_NO_BARKS" ) && atoi( getenv( "DS9_NO_BARKS" ) )==1;
		const FBarkVars& V = Bark(); ALevelInfo* Info = Level->GetLevelInfo(); APlayerPawn* Pl = (APlayerPawn*)LevelVar( Info, TEXT("Player") );
		if( Off || !V.Ok || !Pl ) return;
		AActor* Start = V.Start && Pl->IsA( V.Start->GetOwnerClass() ) ? At<AActor*>( Pl, V.Start ) : NULL;
		if( Start && V.NoAuto && Start->IsA( V.NoAuto->GetOwnerClass() ) && Bit( Start, V.NoAuto ) ) return;
		const FLOAT Now = Info->TimeSeconds; const UBOOL NoAction = Bit( Info, V.NoAction ); UObject* Input = LevelVar( Info, TEXT("DialogInput") );
		if( NativeLog()>1 )                              // once in 10 s: who could say something
		{
			static FLOAT Last = -100.f; if( Now<Last || Now>Last + 10.f )
			{
				Last = Now; INT n = 0, Tagged = 0, Near = 0, Seen = 0;
				for( APawn* P = Info->PawnList; P; P = P->nextPawn ) { if( !P->IsA( V.Pawn ) || P->bIsPlayer ) continue; n++; if( ActorName( P, TEXT("Speaker_Tag") )!=NAME_None ) { Tagged++; if( (Pl->Location - P->Location).Size()<800.f ) { Near++; if( Now - DS9ZoneRenderTime( P )<5.f ) Seen++; } } }
				fprintf( stderr, "DS9Dialog: barks: %d pawns, %d with a speaker tag, %d within 800, %d of them in a zone seen\n", n, Tagged, Near, Seen );
			}
		}
		APawn* NextP = NULL;
		for( APawn* P = Info->PawnList; P; P = NextP )
		{
			NextP = P->nextPawn;
			if( !P->IsA( V.Pawn ) || P->bIsPlayer || P->bDeleteMe || ActorName( P, TEXT("Speaker_Tag") )==NAME_None ) continue;
			FLOAT& LastSpeak = At<FLOAT>( P, V.LastSpeak ); FLOAT& LastTry = At<FLOAT>( P, V.LastTry ); const FLOAT Dist = (Pl->Location - P->Location).Size();
			if( Now - LastSpeak>0.5f && !P->bForceStasis && Now - DS9ZoneRenderTime( P )<5.f && Dist<800.f ) BarkOf( P, Pl, Dt, Now, Dist, NoAction, Input, V, LastSpeak, LastTry );
			if( P->bDeleteMe ) continue;
			At<INT>( P, V.OldHealth ) = P->Health; At<APawn*>( P, V.OldEnemy ) = P->Enemy; At<FString>( P, V.OldCommand ) = At<FString>( P, V.Command );
		}
	}
	void BarkOf( APawn* P, APlayerPawn* Pl, FLOAT Dt, FLOAT Now, FLOAT Dist, UBOOL NoAction, UObject* Input, const FBarkVars& V, FLOAT& LastSpeak, FLOAT& LastTry )
	{
		INT& Flags = At<INT>( P, V.Flags ); if( NoAction ) Flags |= 0xfffffffb;
		const TCHAR* Type = NULL; INT Flag = 0; APawn* E = P->Enemy; APawn* Old = At<APawn*>( P, V.OldEnemy ); const UBOOL Friend = Bit( P, V.Friend );
		FString& Command = At<FString>( P, V.Command ); const FString& OldCommand = At<FString>( P, V.OldCommand ); const INT OldHealth = At<INT>( P, V.OldHealth );
		const UBOOL Never = LastSpeak==0.f; const FLOAT Quiet = Now - LastSpeak;
		const UBOOL NoFight = !E || E->Health<1 || (Friend && E->Enemy!=P);
		if( P->Health<1 ) { if( !(Flags & 0x100) && OldHealth>0 ) { Type = TEXT("DIE"); Flag = 0x100; } }
		else if( !(Flags & 0x80) && P->Health<OldHealth )
		{
			if( appFrand()<=0.3f )                       // FS_MaleBreath (0xf), as the original passes
			{
				BYTE Fs = 15; FLOAT Z = 0.f; void* A[4] = { &Fs, &Z, &Z, &Z }; CallRaw( P, TEXT("PlayFoleySound"), A, 4 ); if( P->bDeleteMe ) return;
			}
			else { Type = TEXT("PAN"); Flag = 0x80; }
		}
		else if( !(Flags & 0x200) && E && Old!=E && E->Health>0 && AskPawn( P, TEXT("IsActorAnEnemy"), E ) && (!E->bIsPlayer || !Friend) ) { Type = TEXT("FSE"); Flag = 0x200; }
		else if( !(Flags & 0x400) && !E && Old && !Old->bDeleteMe && Old->Health>0 && (!Old->bIsPlayer || !Friend) ) { Type = TEXT("LSE"); Flag = 0x400; }
		else if( !(Flags & 0x800) && OldCommand!=TEXT("KIL") && Pl->Health<1 && P==Pl->Enemy && !Friend ) { Command = TEXT("KIL"); Type = TEXT("KIL"); Flag = 0x800; }
		else if( !(Flags & 0x1000) && Command==TEXT("FHE") && OldCommand!=TEXT("FHE") ) { Type = TEXT("FHE"); Flag = 0x1000; }
		else if( !(Flags & 0x2000) && Command==TEXT("GPI") && OldCommand!=TEXT("GPI") ) { Type = TEXT("GPI"); Flag = 0x2000; }
		else if( LastTry==0.f || LastTry + 4.f<Now )
		{
			if( Bit( P, V.Leading ) && Pl->Health>0 )
			{
				if( !(Flags & 1) && Dist<300.f && (Never || (Quiet>4.f && appFrand() * 4.f<Dt)) ) { Type = TEXT("LED"); Flag = 1; }
			}
			else if( AskPawn( Input, TEXT("PawnSurrenderOrPray"), P ) )
			{
				if( !(Flags & 2) && Dist<300.f && (Never || (Quiet>4.f && appFrand() * 4.f<Dt)) ) { Type = TEXT("SUR"); Flag = 2; }
			}
			else if( !(Flags & 4) && TalksToPlayer( P, Pl, NoAction ) ) { Type = TEXT("TTP"); Flag = 4; }
			else if( !NoAction )
			{
				if( (Never || Quiet>15.f) && appFrand() * (ActorName( P, TEXT("Dialogue_Tag") )!=NAME_None ? 5.f : 15.f)<Dt && !(Flags & 8) && NoFight ) { Type = TEXT("AMB"); Flag = 8; }
				if( !Type && (Never || Quiet>4.f) && appFrand() * 4.f<Dt )
				{
					if( !(Flags & 0x10) && Bit( P, V.Attacking ) && E && E->Health>0 && !Friend ) { Type = TEXT("BAT"); Flag = 0x10; }
					else if( !(Flags & 0x20) && P->AnimSequence==FName( TEXT("InterrogateBajoran") ) ) { Type = TEXT("INT"); Flag = 0x20; }
				}
				if( !Type && (Never || Quiet>5.f) && appFrand() * 5.f<Dt && !(Flags & 0x40) && NoFight ) { Type = TEXT("REP"); Flag = 0x40; }
			}
		}
		if( !Type || P->bDeleteMe ) return;
		UBOOL Done = 0, Sees = 1; const FLOAT Ob = V.Obstruction ? At<FLOAT>( P, V.Obstruction ) : 0.f;
		if( Dist>=(1.2f - Ob) * 800.f ) Sees = DS9PlayerSees( P, Pl );
		if( Sees )
		{
			AActor* A = P; UBOOL Ok = 0; const FString Key = BuildKey( A, Type, NAME_None, NAME_None, NAME_None, FString(), Ok ); INT Count = 0;
			if( Ok && Key.Len()>3 )
			{
				INT Best = FindBest( P, Key, NAME_None, &Count );
				if( Best<0 ) { if( !Count ) Flags |= Flag; }
				else
				{
					if( Flag==4 )
					{
						static const TCHAR* Hails[4] = { TEXT("HAL"), TEXT("HOP"), TEXT("HBO"), TEXT("HCL") }; FName Cur = ActorName( Info(), TEXT("CurrentLineType") ); UBOOL Hail = 0;
						for( INT i=0; i<4; i++ ) if( Cur!=NAME_None && !appStricmp( *Cur, Hails[i] ) ) Hail = 1;
						const INT Last = At<INT>( P, V.LastTTP );
						if( IsTypePlaying( TEXT("TTP") ) || Hail || (Last!=-1 && (Last==Best || !IsSpecial( Best ))) ) { Best = -1; Done = 1; LastTry = Now - 3.f; }
					}
					if( Best>=0 )
					{
						StartLine( P, Best, 0 ); Done = 1; if( P->bDeleteMe ) return;
						LastSpeak = Now; At<INT>( P, V.LastLine ) = Best; if( Flag==4 ) At<INT>( P, V.LastTTP ) = Best;
						if( NativeLog() ) fprintf( stderr, "DS9Dialog: %s says by itself: %s %s\n", TCHAR_TO_ANSI(P->GetName()), TCHAR_TO_ANSI(Type), TCHAR_TO_ANSI(*Lines(Best).Rec) );
					}
				}
			}
		}
		if( !Done && !(Flag & Flags) ) LastTry = Now;
	}
	ALevelInfo* Info() { return Level->GetLevelInfo(); }
	static void Heard( APawn* P, AActor* Maker, AActor* Owner )
	{
		const FBarkVars& V = Bark(); if( V.Ok && P->IsA( V.Pawn ) && P->Enemy!=Maker && P->Enemy!=Owner ) At<FString>( P, V.Command ) = TEXT("FHE");
	}

	/*--- tick ---*/
	void Tick()
	{
		ALevelInfo* Info = Level->GetLevelInfo(); UObject* Input = LevelVar( Info, TEXT("DialogInput") );
		for( INT i=0; i<Threads.Num(); i++ )
		{
			FDlgThread T = Threads(i);
			if( !FastForwarding && NowOf( T )<T.End ) continue;
			FDlgLine& L = Lines(T.Line);
			if( L.Event.Len() && Input )
			{
				TArray<FString> A; A.AddItem( L.Event[0]=='-' ? L.Event.Mid( 1 ) : L.Event ); INT R;
				CallScript( Input, L.Event[0]=='-' ? TEXT("DoSpecialEvent") : TEXT("DoEvent"), A, &R );
			}
			ALevelInfo* LI = Info; AActor* Talker = LevelVar( LI, TEXT("Talker") );
			if( Talker==T.Speaker ) { AActor* Null = NULL; FName None = NAME_None; SetLevelVar( LI, TEXT("Talker"), &Null, sizeof Null ); SetLevelVar( LI, TEXT("Listener"), &Null, sizeof Null ); SetLevelVar( LI, TEXT("CurrentLineType"), &None, sizeof None ); }
			// TickDialog (0x10332ad0): the following line, or one chosen now by its key; with neither, the return line remembered
			// on the thread, unless it is a sign-off (HCL) and this line was one
			INT Next = -1; FString Query;
			if( L.Next>=0 ) Next = L.Next;
			else if( L.NextQuery.Len() ) Query = L.NextQuery;
			else if( T.Return>=0 )
			{
				const FDlgLine& R = Lines(T.Return); Threads(i).Return = -1;
				const FString To = R.Return>=0 ? Lines(R.Return).Key : R.ReturnQuery;
				if( !(To.Len()==0 || To.Left( 3 )==TEXT("HCL")) || L.Type!=TEXT("HCL") ) { if( R.Return>=0 ) Next = R.Return; else Query = R.ReturnQuery; }
			}
			if( Alive( T.Caller ) && (Next>=0 ? StartLine( T.Caller, Next, T.Id ) : Query.Len() ? PlayKey( T.Caller, Query, NAME_None, T.Id ) : 0) ) continue;
			if( NativeLog() ) fprintf( stderr, "DS9Dialog: thread %d ends after %s\n", T.Id, TCHAR_TO_ANSI(*L.Rec) );
			if( FDlgThread* Still = Thread( T.Id ) ) Threads.Remove( Still - &Threads(0) );
			i = -1;                                                      // the array changed: start over (ended threads are gone)
		}
		for( INT q=0; q<Queue.Num(); q++ )               // waiting lines whose speaker is free again
		{
			const FDlgQueued Q = Queue(q); UBOOL Busy = 0;
			for( INT i=0; i<Threads.Num(); i++ ) if( Threads(i).Speaker==Q.Speaker ) Busy = 1;
			if( Busy ) continue;
			Queue.Remove( q ); if( Alive( Q.Caller ) && Alive( Q.Speaker ) ) StartLine( Q.Caller, Q.Line, Q.Id );
			q = -1;
		}
		if( !Threads.Num() ) FastForwarding = 0;
	}
};

static FDialogEngine* GDialog = NULL;
// The level tick. The original's ULevel::Tick (Engine.dll, call at 0x1040f0ac) clamps the frame time to 0.005..0.4 s and
// ticks the level's dialogue engine before any actor ticks, so lines also end in cinematics, where the script's
// DialogTick does not run (CTVE_DialogInput.Tick skips it while the letterbox is on). Here 469e's ULevel::Tick is
// hooked in the engine's ULevel vtable (the GetFrame hook's method; ULevel::Tick takes no struct by value, so the mod
// build's calling convention is the engine's) and does the same before calling the engine's own.
// DS9_WATCHDOG=1 (a debugging aid): when the level has not ticked for 5 seconds, the main thread prints its native stack
// (signal handler + backtrace; no debugger needed, the system may forbid attaching one).
static volatile INT GLevelTicks = 0;
#if !DS9_WIN
#include <pthread.h>
#include <signal.h>
#include <execinfo.h>
static pthread_t GMainThread;
struct FDS9FrameTracker { FFrame* Stack; FFrame* PrevStack; FDS9FrameTracker* Next; };     // FFrameTracker (UnStack.h)
#if DS9_MAC
#define GDS9FrameTracker DS9_MAC_SYMBOL( FDS9FrameTracker*, "_ZN13FFrameTracker13GFrameTrackerE" )   // (not exported)
#else
extern FDS9FrameTracker* GDS9FrameTracker asm("_ZN13FFrameTracker13GFrameTrackerE");
#endif
static void DS9WatchdogDump( int )
{
	void* B[64]; int n = backtrace( B, 64 ); fprintf( stderr, "DS9Watchdog: main thread stack:\n" ); backtrace_symbols_fd( B, n, 2 );
	fprintf( stderr, "DS9Watchdog: script frames, innermost first:\n" );
	for( FDS9FrameTracker* T = GDS9FrameTracker; T; T = T->Next )
	{
		FFrame* F = T->Stack; if( !F ) continue;
		INT Off = F->Node && F->Code ? (INT)(F->Code - &F->Node->Script(0)) : -1;
		fprintf( stderr, "  %s  in %s  at code offset %d\n", F->Object ? TCHAR_TO_ANSI(F->Object->GetFullName()) : "?", F->Node ? TCHAR_TO_ANSI(F->Node->GetFullName()) : "?", Off );
	}
}
static void* DS9Watchdog( void* )
{
	INT Seen = -1, Same = 0;
	while( 1 ) { sleep( 1 ); if( GLevelTicks==Seen && Seen>0 ) { if( ++Same==5 ) pthread_kill( GMainThread, SIGUSR2 ); } else { Same = 0; Seen = GLevelTicks; } }
	return NULL;
}
#endif
// PlaySound (native 264). The game declares a seventh parameter, bNoHearNoise; 469e's native reads six. A call that passes
// the seventh leaves 469e's native with its code pointer on that argument, and the end-of-parameters opcode then holds
// the script there for ever (seen as a hang in DS9_BeamWeaponFX.PlayFireSound). This wrapper reads all seven, then
// calls 469e's own native on a copy of the first six written as constants (omitted ones stay omitted, so 469e's
// defaults apply). Then the original's AI hearing, which bNoHearNoise turns off (HearNoise below).
// Distance: the original's audio driver (Miles.dll, UMilesAudioSubsystem::Update FUN_106088c0) sets every playing
// sound's volume to volume x (1 - distance / radius), at least 0.0001, each update, the distance from the listener (the
// camera); its 3D samples get min = max distance = radius x 0.0381 (0x10605b45), which adds no fade of their own.
// 469e's ALAudio fades by its own model from a listener that is not the game's script-computed camera in cinematics,
// which left the speech (radius 1100) and most effects silent. So the wrapper computes the original's factor from the
// game's camera, CTVE_PlayerPawn.OldCameraLocation (set at the end of every PlayerCalcView), scales the volume by it, and
// gives ALAudio the radius DS9_AUDIO_RADIUS (almost no fade of its own); a sound at the floor (beyond its radius) is not
// started. The AI hearing keeps the game's radius. Not reproduced: the factor is fixed when the sound starts (the original
// recomputes it each update as the camera or the source moves), occlusion (a line check that dampens), panning (ALAudio's).
// DS9_SOUND_FALLOFF=1 passes the game's radius to ALAudio instead (469e's behaviour, for comparison).
static const FLOAT DS9_AUDIO_RADIUS = 100000.f;
static UBOOL DS9CameraPos( ULevel* Level, FVector& Out )        // 0: no camera known
{
	static UStructProperty* CamP = NULL; static UBOOL T = 0;
	if( !T++ ) { UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") ); CamP = C ? FindField<UStructProperty>( C, TEXT("OldCameraLocation") ) : NULL; }
	static APlayerPawn* PP = NULL; static ULevel* PL = NULL;
	if( !CamP || !Level ) return 0;
	if( PL!=Level || !PP || PP->bDeleteMe || !PP->Player )
	{
		PL = Level; PP = NULL;
		for( INT i=0; i<PL->Actors.Num(); i++ ) { AActor* X = PL->Actors(i); if( X && X->IsA( APlayerPawn::StaticClass() ) && ((APlayerPawn*)X)->Player ) { PP = (APlayerPawn*)X; break; } }
	}
	if( !PP || !PP->IsA( CamP->GetOwnerClass() ) ) return 0;
	FVector Cam = *(FVector*)((BYTE*)PP + CamP->Offset);
	if( Cam.IsZero() ) return 0;                     // before the first view
	Out = Cam; return 1;
}
static FLOAT DS9CameraDistance( AActor* A )        // -1: no camera known
{
	FVector Cam; return DS9CameraPos( A->XLevel, Cam ) ? (A->Location - Cam).Size() : -1.f;
}
static FLOAT DS9TransientPitch( AActor* A )
{
	static UFloatProperty* P = NULL; static UBOOL T = 0; if( !T++ ) P = FindField<UFloatProperty>( AActor::StaticClass(), TEXT("TransientSoundPitch") );
	const FLOAT V = P ? *(FLOAT*)((BYTE*)A + P->Offset) : 1.f; return V>0.f ? V : 1.f;
}
static UBOOL DS9SoundBlocked( AActor* A )
{
	static UClass* Special = NULL; static UBOOL T = 0; if( !T++ ) Special = FindObject<UClass>( ANY_PACKAGE, TEXT("SpecialEvent") );
	if( !(Special && A->IsA( Special )) && !A->IsA( AKeypoint::StaticClass() ) ) return 0;
	FVector Cam; return A->XLevel && A->XLevel->Model && DS9CameraPos( A->XLevel, Cam ) && !ModelFastLineCheck( A->XLevel->Model, Cam, A->Location );
}
static FLOAT GDS9TrueRadius = 0.f;                       // the radius of the PlaySound being run (DS9Mixer.h)
static UBOOL DS9MixerOn();
static Native GOrigPlaySound = NULL;
struct FDS9PlaySound : public UObject
{
	void execPlaySound( FFrame& Stack, RESULT_DECL )
	{
		BYTE Code[64]; INT n = 0; FLOAT Radius = ((AActor*)this)->TransientSoundRadius; DWORD NoHearNoise = 0;
		UObject* Sound = NULL; Stack.Step( Stack.Object, &Sound );
		if( Sound )                                        // the operand: an object index in 64-bit builds, the pointer in 32-bit ones (FFrame::ReadObject)
		{
			Code[n++] = EX_ObjectConst;
			if( sizeof(void*)==8 ) *(INT*)(Code+n) = Sound->GetIndex(); else appMemcpy( Code+n, &Sound, 4 );
			n += 4;
		}
		else Code[n++] = EX_NoObject;
		// Slot (byte), Volume (float), bNoOverride (bool), Radius (float), Pitch (float)
		static const BYTE Kind[5] = { 'b', 'f', 'z', 'f', 'f' };
		BYTE Val[5][16]; UBOOL Given[5] = { 0, 0, 0, 0, 0 };
		for( INT i=0; i<5; i++ )
		{
			if( *Stack.Code==EX_EndFunctionParms ) break;
			if( *Stack.Code==EX_Nothing ) { Stack.Code++; continue; }
			appMemzero( Val[i], sizeof Val[i] ); Stack.Step( Stack.Object, Val[i] ); Given[i] = 1;
		}
		if( *Stack.Code!=EX_EndFunctionParms ) Stack.Step( Stack.Object, &NoHearNoise );
		P_FINISH;
		if( Given[3] && *(FLOAT*)Val[3]>0.f ) Radius = *(FLOAT*)Val[3];
		static INT SndLog = -1; if( SndLog<0 ) SndLog = getenv( "DS9_PLAYSOUND_LOG" ) ? 1 : 0;          // DS9_PLAYSOUND_LOG=1: each PlaySound
		if( SndLog ) fprintf( stderr, "DS9PlaySound: %.3f %ls plays %ls\n", ((AActor*)this)->Level ? ((AActor*)this)->Level->TimeSeconds : 0.f, GetName(), Sound ? Sound->GetPathName() : TEXT("None") );
		static INT Falloff = -1; if( Falloff<0 ) Falloff = getenv( "DS9_SOUND_FALLOFF" ) && atoi( getenv( "DS9_SOUND_FALLOFF" ) );
		// the original's rule (Miles.dll's update, FUN_106088c0): volume x (1 - distance / radius), at least 0.0001, from the
		// listener (here the game's camera, see above); a sound that would start at the floor is not started at all
		const UBOOL AtView = GDS9SpeechAtView && GDS9SpeechAtView==(AActor*)this && Sound;      // FDialogEngine::KeepVoice
		FLOAT Dist = AtView ? 0.f : DS9CameraDistance( (AActor*)this ), Atten = 1.f;
		if( !Falloff && Radius>0.f && Dist>=0.f ) Atten = 1.f - Dist / Radius;
		UBOOL Cull = !Falloff && Sound && Atten<=0.0001f;
		if( !Falloff )
		{
			// The mixer (DS9Mixer.h) fades every playing sound by this rule; the volume goes on as it is. CheckHearSound
			// (Engine.dll 0x1044c2a0): not started beyond 0.877 of the radius; a SpecialEvent's or Keypoint's behind the BSP only
			// within sqrt(0.6) of that, and at 0.35 of its volume.
			FLOAT Volume = Given[1] ? *(FLOAT*)Val[1] : ((AActor*)this)->TransientSoundVolume, Area = 0.769f;
			if( Sound && Dist>=0.f && DS9SoundBlocked( (AActor*)this ) ) { Area *= 0.6f; Volume *= 0.35f; }
			if( Radius>0.f && Dist>=0.f && Dist*Dist>=Area*Radius*Radius ) Cull = 1;
			// 469e itself drops a sound whose radius does not reach the player's PAWN (in a scene with a camera elsewhere that is most of
			// the speech: the Promenade's opening log lost five of its seven lines when it was given the game's radius), so it gets
			// DS9_AUDIO_RADIUS; the mixer is told the game's.
			if( !DS9MixerOn() ) Volume *= Clamp( Atten, 0.0001f, 1.f );
			*(FLOAT*)Val[3] = DS9_AUDIO_RADIUS; Given[3] = 1; *(FLOAT*)Val[1] = Volume; Given[1] = 1;
			if( !Given[4] ) { *(FLOAT*)Val[4] = DS9TransientPitch( (AActor*)this ); Given[4] = 1; }     // Actor.TransientSoundPitch (0x1044c810)
		}
		// Values OpenAL refuses (a pitch of 0 or below, a negative volume, NaN) make ALAudio's PlaySound log the AL error, and
		// that log line crashed (its second %ls is OpenAL's narrow error text: SIGSEGV in wcsnlen under FOutputDevice::Logf,
		// seen on the tablet in M01_SiskoL1A). A pitch that is not a positive number plays at the default 1, such a volume at 0.
		if( Given[4] ) { FLOAT& P = *(FLOAT*)Val[4]; if( !(P>0.f) || P>1e6f ) P = 1.f; }
		if( Given[1] ) { FLOAT& V = *(FLOAT*)Val[1]; if( !(V>=0.f) || V>1e6f ) V = 0.f; }
		INT Last = -1; for( INT i=0; i<5; i++ ) if( Given[i] ) Last = i;
		for( INT i=0; i<=Last; i++ )
		{
			if( !Given[i] ) { Code[n++] = EX_Nothing; continue; }
			if( Kind[i]=='b' ) { Code[n++] = EX_ByteConst; Code[n++] = Val[i][0]; }
			else if( Kind[i]=='f' ) { Code[n++] = EX_FloatConst; appMemcpy( Code+n, Val[i], 4 ); n += 4; }
			else Code[n++] = *(DWORD*)Val[i] ? EX_True : EX_False;
		}
		if( NativeLog()>1 && Sound ) fprintf( stderr, "DS9Sound: %.3f %ls plays %ls (radius %.0f, %.0f from the camera, volume %.3f)%s\n", ((AActor*)this)->Level ? ((AActor*)this)->Level->TimeSeconds : -1.f, GetName(), Sound->GetPathName(), Radius, Dist, *(FLOAT*)Val[1], Cull ? ": beyond the radius, not played" : "" );
		if( Cull ) { if( !NoHearNoise ) HearNoise( (AActor*)this, Radius ); return; }
		Code[n++] = EX_EndFunctionParms;
		FFrame Copy( Stack.Object ); Copy.Node = Stack.Node; Copy.Code = Code; Copy.Locals = Stack.Locals;
		const FLOAT WasRadius = GDS9TrueRadius; GDS9TrueRadius = Falloff || AtView ? 0.f : Radius;
		(this->*GOrigPlaySound)( Copy, Result );
		GDS9TrueRadius = WasRadius;
		if( Sound && Sound->IsA( USound::StaticClass() ) ) DS9LipSyncPlay( (AActor*)this, (USound*)Sound );     // DS9LipSync.h
		if( Sound && !NoHearNoise ) HearNoise( (AActor*)this, Radius );
	}
	// The original's AI hearing (rest of execPlaySound): a sound whose maker or the maker's owner is a player pawn, a weapon
	// or a projectile (and that has an owner) reaches every other pawn that probes HearNoise within the radius:
	// loudness = distance^2 / radius^2, taken only below the pawn's HearingThreshold, +0.65 when the BSP blocks the line;
	// HearNoise( 1 - loudness, maker ) if that is still below 1. A CTVE_Pawn that hears something that is not its enemy gets the
	// command FHE (it says so at the next DialogTick).
	// Also the whole of PlayDummySound (native 265, execPlayDummySound): there any maker qualifies and players are not skipped.
	static void HearNoise( AActor* A, FLOAT Radius, UBOOL Dummy=0 )
	{
		AActor* O = A->Owner; if( !O || !A->Level || !A->XLevel || !A->XLevel->Model ) return;
		UBOOL Kind = Dummy || A->IsA( APlayerPawn::StaticClass() ) || O->IsA( APlayerPawn::StaticClass() ) || A->IsA( AWeapon::StaticClass() ) || O->IsA( AWeapon::StaticClass() )
		          || A->IsA( AProjectile::StaticClass() ) || O->IsA( AProjectile::StaticClass() );
		if( !Kind || Radius<=0.f ) return;
		FLOAT R2 = Radius*Radius;
		for( APawn* P = A->Level->PawnList; P; P = P->nextPawn )
		{
			if( (P->bIsPlayer && !Dummy) || P==A || P==O || !P->IsProbing( NAME_HearNoise ) ) continue;
			FLOAT D2 = (A->Location - P->Location).SizeSquared(); if( D2>=R2 ) continue;
			FLOAT Loud = D2 / R2; if( Loud>=P->HearingThreshold ) continue;
			typedef BYTE (UModel::*FMember)( FVector, FVector ); typedef BYTE (*FReal)( UModel*, FVector*, FVector* );
			FMember M = &UModel::FastLineCheck; FVector End = P->Location, Start = A->Location;
#if DS9_WIN
			if( !(A->XLevel->Model->*M)( End, Start ) ) Loud += 0.65f;
#else
			if( !((FReal)(*(void**)&M))( A->XLevel->Model, &End, &Start ) ) Loud += 0.65f;
#endif
			if( Loud<1.f )
			{
				P->eventHearNoise( 1.f - Loud, A );
				if( !P->bDeleteMe ) FDialogEngine::Heard( P, A, O );
			}
		}
	}
};
struct FDS9DummySound : public UObject
{
	// native(265) final event PlayDummySound( float Volume, float Radius ): no sound, only the hearing (radius 1600 if 0).
	void execPlayDummySound( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(Volume); P_GET_FLOAT(Radius); P_FINISH;
		FDS9PlaySound::HearNoise( (AActor*)this, Radius!=0.f ? Radius : 1600.f, 1 );
	}
};
#define DS9_SOUND_IMPLEMENTED(n,func) static BYTE GDS9Sound##n = GRegisterNative( n, (Native)&FDS9DummySound::func );
DS9_SOUND_IMPLEMENTED(265,execPlayDummySound)
static Native GOrigSetPhysics = NULL;
struct FDS9PhysLog : public UObject
{
	void execSetPhysics( FFrame& Stack, RESULT_DECL )
	{
		BYTE* Code = Stack.Code; FFrame* Caller = &Stack;
		(this->*GOrigSetPhysics)( Stack, Result );
		AActor* A = (AActor*)this;
		static const char* W = getenv( "DS9_PHYS_WATCH" );   // DS9_PHYS_WATCH=<part of a name>: those actors instead of the players
		if( W ? strstr( TCHAR_TO_ANSI(A->GetName()), W )!=NULL : A->IsA( APlayerPawn::StaticClass() ) ) fprintf( stderr, "DS9Phys: %ls -> %d in %ls (vz %.1f)\n", A->GetName(), A->Physics, Caller->Node ? Caller->Node->GetFullName() : TEXT("?"), A->Velocity.Z );
		(void)Code;
	}
};
static Native GOrigDestroy = NULL;
struct FDS9DestroyLog : public UObject       // DS9_DESTROY_LOG=<part of a class name>: who destroys those actors, from which script function
{
	void execDestroy( FFrame& Stack, RESULT_DECL )
	{
		AActor* A = (AActor*)this; FFrame* Caller = &Stack;
		static const char* W = getenv( "DS9_DESTROY_LOG" );
		if( W && strstr( TCHAR_TO_ANSI(A->GetClass()->GetName()), W ) )
			fprintf( stderr, "DS9Destroy: %ls (tag %ls) in %ls, time %.2f\n", A->GetName(), *A->Tag, Caller->Node ? Caller->Node->GetFullName() : TEXT("?"), A->Level ? A->Level->TimeSeconds : -1.f );
		(this->*GOrigDestroy)( Stack, Result );
	}
};
__attribute__((constructor)) static void DS9DestroyLogInit() { if( getenv( "DS9_DESTROY_LOG" ) ) { GOrigDestroy = GNatives[279]; GNatives[279] = (Native)&FDS9DestroyLog::execDestroy; } }
typedef void (DS9_CC *FLevelTickABI)( ULevel* This DS9_EDX, ELevelTick TickType, FLOAT DeltaSeconds );
static FLevelTickABI GLevelTick = NULL;
static void DS9LevelTickOnce( ULevel* This, ELevelTick TickType, FLOAT DeltaSeconds );
// Fast forward (GDS9FastForward): the original draws nothing while the flag is set (UGameEngine::Tick, 0x103f864b) and ticks the
// level as fast as the machine runs, so the player sees the scene's end at once: a jump, not a sped-up film. Here the level
// ticks DS9_FF_DT at a time inside one frame until the flag goes (the letterbox going off) or a level change is asked for;
// DS9_FF_FRAME seconds of wall clock at most per frame, so a long scene on a slow device still draws now and then.
// DS9_FF_VISIBLE=1: the former way (up to 40 ticks of the frame's own length per frame: the scene is seen running fast).
static const FLOAT DS9_FF_DT = 1.f / 30.f; static const DOUBLE DS9_FF_FRAME = 2.5;
static UBOOL DS9IsPlayersLevel( ULevel* Level )          // the level the local player is in (the entry level ticks too)
{
	UClient* C = Level->Engine ? Level->Engine->Client : NULL;
	for( INT i=0; C && i<C->Viewports.Num(); i++ ) if( C->Viewports(i) && C->Viewports(i)->Actor && C->Viewports(i)->Actor->XLevel==Level ) return 1;
	return 0;
}
static UBOOL DS9TravelAsked( ULevel* Level )
{
	if( Level->GetLevelInfo()->NextURL.Len() ) return 1;
	UClient* C = Level->Engine ? Level->Engine->Client : NULL;
	for( INT i=0; C && i<C->Viewports.Num(); i++ ) if( C->Viewports(i) && C->Viewports(i)->TravelURL.Len() ) return 1;
	return 0;
}
#if DS9_WIN
static void DS9WinRenderHooks();                         // DS9MultiMesh.h
#endif
static void DS9AudioRegisterHook();                      // DS9Music.h
static void DS9ApplyPending( ULevel* Level );             // DS9SaveState.h
static void DS9PlaceUnseenHolders( ULevel* Level );       // DS9Stasis.h
static void DS9PreRenderUnseen( ULevel* Level );          // DS9Stasis.h
static void DS9MixerTick( ULevel* Level, FLOAT DeltaSeconds );      // DS9Mixer.h
static void DS9_CC DS9LevelTick( ULevel* This DS9_EDXP, ELevelTick TickType, FLOAT DeltaSeconds )
{
	DS9AudioRegisterHook();                              // once the audio subsystem exists (cheap once done)
#if DS9_WIN
	DS9WinAudioHooks(); DS9WinRenderHooks();              // the modules the engine loads after this library (cheap once done)
#endif
	static UBOOL Inside = 0;
	if( GDS9FastForward && !Inside && This->GetLevelInfo() && This->Engine && This->Engine->Client && TickType==LEVELTICK_All && DS9IsPlayersLevel( This ) )
	{
		Inside = 1; DOUBLE T0 = appSeconds().GetDouble(); INT Steps = 0; const FLOAT From = This->GetLevelInfo()->TimeSeconds;
		static INT Visible = -1; if( Visible<0 ) Visible = getenv( "DS9_FF_VISIBLE" ) ? 1 : 0;
		if( Visible ) for( INT i=1; i<40 && GDS9FastForward && appSeconds().GetDouble()-T0<0.06; i++ ) DS9LevelTickOnce( This, TickType, DeltaSeconds );
		else while( GDS9FastForward && !This->GetLevelInfo()->Pauser.Len() && !DS9TravelAsked( This ) && appSeconds().GetDouble()-T0<DS9_FF_FRAME ) { DS9LevelTickOnce( This, TickType, DS9_FF_DT ); Steps++; }
		if( NativeLog() && Steps ) fprintf( stderr, "DS9Dialog: fast forward: %d ticks, level time %.2f -> %.2f in %.2f s%s\n", Steps, From, This->GetLevelInfo()->TimeSeconds, appSeconds().GetDouble()-T0, GDS9FastForward ? " (goes on)" : "" );
		Inside = 0;
	}
	DS9LevelTickOnce( This, TickType, DeltaSeconds );
}
// Testing aid: DS9_DEBUG_START="X Y Z Yaw [At]" puts the local player there (and that way) once, At (2) s into each level;
// more stops separated by ';' ("X Y Z Yaw At;X Y Z Yaw At"), each once per level (again when the map is loaded again).
static void DS9ListLadders( ULevel* Level );   // DS9Climb.h
static void DS9ForceAiState( ULevel* Level );  // DS9Extras.h
static void DS9DebugStart( ULevel* Level )
{
	static const char* Spec = getenv( "DS9_DEBUG_START" ); if( !Spec ) return;
	static ULevel* Levels[8] = { NULL }; static INT Stops[8] = { 0 }, Next = 0; INT Slot = -1;        // per level (Entry ticks beside the map)
	for( INT k=0; k<8; k++ ) if( Levels[k]==Level ) Slot = k;
	if( Slot<0 ) { Slot = Next; Next = (Next+1) % 8; Levels[Slot] = Level; Stops[Slot] = 0; }
	static FLOAT Seen[8] = { 0 }; const FLOAT Now = Level->GetLevelInfo() ? Level->GetLevelInfo()->TimeSeconds : 0.f;
	if( Now<Seen[Slot] - 1.f ) Stops[Slot] = 0;                     // the map loaded again (a level may reuse the old one's address)
	Seen[Slot] = Now; INT& DoneStops = Stops[Slot];
	if( !Level->GetLevelInfo() ) return;
	const char* S = Spec; for( INT k=0; k<DoneStops && S; k++ ) { S = strchr( S, ';' ); if( S ) S++; }
	if( !S || !*S ) return;
	FLOAT X, Y, Z, Yaw = 0.f, At = 2.f; if( sscanf( S, "%f %f %f %f %f", &X, &Y, &Z, &Yaw, &At )<3 ) return;     // optional fifth: when (s)
	if( Level->GetLevelInfo()->TimeSeconds<At ) return;
	for( INT i=0; i<Level->Actors.Num(); i++ )
	{
		APlayerPawn* P = Level->Actors(i) ? Cast<APlayerPawn>( Level->Actors(i) ) : NULL; if( !P || !P->Player ) continue;
		DoneStops++;
		// (not FarMoveActor: called from here it crashed in 469e's on ARM64) out of the collision hash, moved, back in
		UBOOL C = P->bCollideActors, B = P->bBlockActors, BP = P->bBlockPlayers; P->SetCollision( 0, 0, 0 );
		P->Location = FVector( X, Y, Z ); P->OldLocation = P->Location; P->SetCollision( C, B, BP ); UBOOL Ok = 1;
		Level->SetActorZone( P, 0, 1 );                                // (else its stale zone reads as outside the world)
		P->ViewRotation = P->Rotation = FRotator( 0, (INT)Yaw, 0 ); P->Velocity = FVector( 0, 0, 0 );
		fprintf( stderr, "DS9_DEBUG_START: %ls to %.0f %.0f %.0f yaw %.0f: %s\n", P->GetName(), X, Y, Z, Yaw, Ok ? "moved" : "blocked" );
		return;
	}
}

// DS9_TOUR="<stops>:<seconds per stop>[:<start s>[:<pitch>]]": a tour for pictures. The player is put at that many places of the
// level (navigation points spread over it, then looking where the most room is), for that long each, unhurt; a line per stop gives
// the wall clock. DS9_TOUR_AB=1: materials are on in the first half of each stop, off in the second; 2: soft shadows, then the original's; 3: smooth models, then the original's detail;
// 4: the render device's DetailTextures on, then off; 5: the larger textures (DS9HD.h) on, then off. DS9_TOUR_NEAR=<units>: each stop that close to its nearest wall, facing it.
extern INT GDS9TourHD;                                                             // DS9HD.h
static void DS9SaveTick( ULevel* Level );                                          // DS9Save.h (included later)
INT GDS9TourMaterials = -1, GDS9TourSoft = -1, GDS9TourModel = -1;                              // -1 = the setting (DS9Materials.h)
static void DS9Tour( ULevel* Level )
{
	static const char* Spec = getenv( "DS9_TOUR" ); if( !Spec ) return;
	static INT AB = getenv( "DS9_TOUR_AB" ) ? atoi( getenv( "DS9_TOUR_AB" ) ) : 0;
	INT Stops = 8, Pitch = -2500; FLOAT Each = 4.f, At = 6.f; sscanf( Spec, "%i:%f:%f:%i", &Stops, &Each, &At, &Pitch );
	ALevelInfo* Info = Level->GetLevelInfo(); if( !Info || Info->TimeSeconds<At ) return;
	APlayerPawn* P = NULL; for( INT i=0; i<Level->Actors.Num() && !P; i++ ) { APlayerPawn* Q = Cast<APlayerPawn>( Level->Actors(i) ); if( Q && Q->Player ) P = Q; }
	if( !P ) return;
	static FLOAT Near = getenv( "DS9_TOUR_NEAR" ) ? atof( getenv( "DS9_TOUR_NEAR" ) ) : 0.f;       // DS9_TOUR_NEAR=<units>: that close to the nearest wall
	static ULevel* Of = NULL; static TArray<FVector> Where; static TArray<INT> Yaws; static INT Cur = -1;
	if( Of!=Level )
	{
		Of = Level; Where.Empty(); Yaws.Empty(); Cur = -1;
		TArray<AActor*> N; for( INT i=0; i<Level->Actors.Num(); i++ ) { AActor* A = Level->Actors(i); if( A && !A->bDeleteMe && A->IsA( ANavigationPoint::StaticClass() ) ) N.AddItem( A ); }
		for( INT k=0; k<Stops && N.Num(); k++ )
		{
			FVector V = N( (INT)((QWORD)k * N.Num() / Stops) )->Location + FVector( 0, 0, 10 ); FLOAT Far = -1.f; INT Yaw = 0;
			for( INT y=0; y<16; y++ )
			{
				FVector D = FRotator( 0, y * 4096, 0 ).Vector(); FCheckResult Hit( 1.f ); FVector To = V + D * 1500.f, From = V; DS9LineCheck( Level, Hit, P, To, From, TRACE_Level );
				FLOAT L = Hit.Actor ? (Hit.Location - V).Size() : 1500.f; if( L>Far ) { Far = L; Yaw = y * 4096; }
			}
			if( Near>0.f )                                                         // DS9_TOUR_NEAR: up to the nearest wall instead, facing it
			{
				FLOAT Best = 1e9f;
				for( INT y=0; y<16; y++ )
				{
					FVector D = FRotator( 0, y * 4096, 0 ).Vector(); FCheckResult Hit( 1.f ); FVector To = V + D * 1500.f, From = V; DS9LineCheck( Level, Hit, P, To, From, TRACE_Level );
					FLOAT L = Hit.Actor ? (Hit.Location - V).Size() : 1e9f; if( L<Best ) { Best = L; Yaw = y * 4096; }
				}
				if( Best<1e8f && Best>Near ) V += FRotator( 0, Yaw, 0 ).Vector() * (Best - Near);
			}
			Where.AddItem( V ); Yaws.AddItem( Yaw );
		}
	}
	P->Health = 100;
	INT Stop = (INT)((Info->TimeSeconds - At) / Each); FLOAT In = (Info->TimeSeconds - At) - Stop * Each;
	if( AB==5 ) GDS9TourHD = In<Each * 0.5f ? 1 : 0;                              // the larger textures (DS9HD.h)
	else if( AB==4 )                                                                // the render device's own DetailTextures
	{
		UObject* Dev = Level->Engine->Client && Level->Engine->Client->Viewports.Num() ? Level->Engine->Client->Viewports(0)->RenDev : NULL;
		UBoolProperty* B = Dev ? FindField<UBoolProperty>( Dev->GetClass(), TEXT("DetailTextures") ) : NULL;
		if( B ) { DWORD& W = *(DWORD*)((BYTE*)Dev + B->Offset); if( In<Each * 0.5f ) W |= B->BitMask; else W &= ~B->BitMask; }
	}
	else if( AB==3 ) GDS9TourModel =In<Each * 0.5f ? 2 : 0; else if( AB ) (AB==2 ? GDS9TourSoft : GDS9TourMaterials) = In<Each * 0.5f ? 1 : 0;
	if( Stop>=Where.Num() ) return;
	if( Stop!=Cur )
	{
		Cur = Stop;
		UBOOL C = P->bCollideActors, B = P->bBlockActors, BP = P->bBlockPlayers; P->SetCollision( 0, 0, 0 );
		P->Location = Where(Stop); P->OldLocation = P->Location; P->SetCollision( C, B, BP ); Level->SetActorZone( P, 0, 1 );
		P->Velocity = FVector( 0, 0, 0 );
		fprintf( stderr, "DS9_TOUR: stop %i at %.0f %.0f %.0f yaw %i\n", Stop, P->Location.X, P->Location.Y, P->Location.Z, Yaws(Stop) );
	}
	static INT Shot = -1; INT Want = Stop * 2 + (In>=Each * 0.9f ? 1 : 0);                                // pictures: Shot<nnnn>.bmp, two per stop
	if( (In>=Each * 0.9f || (In>=Each * 0.4f && In<Each * 0.5f)) && Shot!=Want && Level->Engine->Client && Level->Engine->Client->Viewports.Num() )
	{
		Shot = Want; Level->Engine->Client->Viewports(0)->Exec( TEXT("SHOT"), *GLog );
	}
	P->ViewRotation = FRotator( Pitch, Yaws(Stop), 0 ); P->Rotation = FRotator( 0, Yaws(Stop), 0 );
}

// DS9_BENCH="<stops>:<seconds per setting>[:<start s>[:<rounds>]]": what each enhancement costs. At the places of the level with the
// most characters in sight the settings are gone through (off, materials, soft shadows, full models, smooth models, all on), each
// measured after half a second's settling, forwards and backwards by turns; one line per place and setting at the end
// ("DS9_BENCH stop <n> <setting> frames <n> mean <ms> p99 <ms>"), then the engine leaves. No frame cap: the ini's VSync off.
// DS9_BENCH_WATCH=1: nothing is moved (for cutscenes): the stops are consecutive spans of time.
// DS9_BENCH_SETS="5,6": only these settings, by number (0 off, 1 materials, 2 soft shadows, 3 full models, 4 smooth models, 5 all,
// 6 all but materials), in this order and back.
// On a GL device each frame is finished first (glFinish: CPU and GPU time together; else frames queue up and the times mean nothing).
static void DS9BenchFinish()
{
#if !defined(_WIN32)
	typedef void* (*FGetCtx)(); typedef void* (*FGetProc)( const char* ); typedef void (*FFinish)(); typedef const unsigned char* (*FGetString)( unsigned );
	static FGetCtx Ctx = (FGetCtx)dlsym( RTLD_DEFAULT, "SDL_GL_GetCurrentContext" ); static FGetProc Proc = (FGetProc)dlsym( RTLD_DEFAULT, "SDL_GL_GetProcAddress" );
	if( !Ctx || !Proc || !Ctx() ) return;
	static FFinish Finish = NULL;
	if( !Finish )
	{
		Finish = (FFinish)Proc( "glFinish" ); FGetString Str = (FGetString)Proc( "glGetString" );
		if( Str ) fprintf( stderr, "DS9_BENCH GL: %s\n", (const char*)Str( 0x1F01 ) );
	}
	if( Finish ) Finish();
#endif
}
struct FDS9BenchSample { INT Stop, Config; FLOAT Ms; };
static void DS9Bench( ULevel* Level )
{
	static const char* Spec = getenv( "DS9_BENCH" ); if( !Spec ) return;
	static const char* Names[7] = { "off", "materials", "softshadows", "fullmodels", "smoothmodels", "all", "allbutmaterials" };
	static const INT Set[7][3] = { {0,0,0}, {1,0,0}, {0,1,0}, {0,0,1}, {0,0,2}, {1,1,2}, {0,1,2} };
	static INT Stops = 4, Rounds = 2; static FLOAT Each = 3.f, At = 8.f; static UBOOL Read = 0;
	static INT Use[7] = { 0, 1, 2, 3, 4, 5, 6 }, NUse = 6;
	if( !Read )
	{
		Read = 1; sscanf( Spec, "%i:%f:%f:%i", &Stops, &Each, &At, &Rounds );
		if( const char* L = getenv( "DS9_BENCH_SETS" ) )
		{
			NUse = 0;
			for( const char* c = L; *c && NUse<7; ) { INT v = atoi( c ); if( v>=0 && v<7 ) Use[NUse++] = v; while( *c && *c!=',' ) c++; if( *c ) c++; }
			if( !NUse ) { NUse = 6; for( INT i=0; i<6; i++ ) Use[i] = i; }
		}
	}
	ALevelInfo* Info = Level->GetLevelInfo(); if( !Info || Info->TimeSeconds<At || !Level->Engine->Client || !Level->Engine->Client->Viewports.Num() ) return;
	APlayerPawn* P = Level->Engine->Client->Viewports(0)->Actor; if( !P || P->XLevel!=Level ) return;
	static UBOOL Uncapped = 0;
	if( !Uncapped )
	{	// the frame cap (the client's FrameRateLimit, 90 by DS9Settings.SetFrameRateDefaults) off in memory only: the bench ends with
		// _Exit, nothing is saved. DS9_BENCH_CAP=1 keeps it.
		Uncapped = 1; UClient* Cl = Level->Engine->Client;
		UProperty* Pr = getenv( "DS9_BENCH_CAP" ) ? NULL : FindField<UProperty>( Cl->GetClass(), TEXT("FrameRateLimit") );
		if( Pr && Pr->IsA( UFloatProperty::StaticClass() ) ) { fprintf( stderr, "DS9_BENCH frame cap %.0f -> none\n", *(FLOAT*)((BYTE*)Cl + Pr->Offset) ); *(FLOAT*)((BYTE*)Cl + Pr->Offset) = 0.f; }
		else if( Pr && Pr->IsA( UIntProperty::StaticClass() ) ) { fprintf( stderr, "DS9_BENCH frame cap %d -> none\n", *(INT*)((BYTE*)Cl + Pr->Offset) ); *(INT*)((BYTE*)Cl + Pr->Offset) = 0; }
		else fprintf( stderr, "DS9_BENCH frame cap kept\n" );
	}
	static ULevel* Of = NULL; static TArray<FVector> Where; static TArray<INT> Yaws; static TArray<FDS9BenchSample> Samples;
	static INT Step = -1; static DOUBLE StepStart = 0, Last = 0;
	// DS9_BENCH_WATCH=1: the player is left alone (cutscenes: moving the player ends them); the "stops" are then just consecutive
	// spans of time from the start second on, whatever the game shows, across level changes.
	static const UBOOL Watch = getenv( "DS9_BENCH_WATCH" )!=NULL;
	if( Watch )
	{
		if( !Where.Num() ) { for( INT k=0; k<Stops; k++ ) { Where.AddItem( FVector( 0, 0, 0 ) ); Yaws.AddItem( 0 ); } fprintf( stderr, "DS9_BENCH watching: %i spans of %.1f s\n", Stops * Rounds * NUse, Each ); }
		Of = Level;
	}
	if( Of!=Level )
	{
		Of = Level; TArray<AActor*> Nav, Pawns;
		for( INT i=0; i<Level->Actors.Num(); i++ )
		{
			AActor* A = Level->Actors(i); if( !A || A->bDeleteMe ) continue;
			if( A->IsA( ANavigationPoint::StaticClass() ) ) Nav.AddItem( A );
			else if( A!=P && A->IsA( APawn::StaticClass() ) && A->DrawType==DT_Mesh && !A->bHidden ) Pawns.AddItem( A );
		}
		for( INT k=0; k<Stops && Nav.Num(); k++ )
		{
			INT Best = -1, BestN = -1, BestYaw = 0;
			for( INT i=0; i<Nav.Num(); i++ )
			{
				FVector V = Nav(i)->Location; UBOOL Near = 0; for( INT w=0; w<Where.Num(); w++ ) if( (Where(w) - V).SizeSquared()<500.f * 500.f ) Near = 1;
				if( Near ) continue;
				INT N = 0; FVector Dir( 0, 0, 0 );
				for( INT j=0; j<Pawns.Num(); j++ )
				{
					FVector D = Pawns(j)->Location - V; FLOAT L = D.Size(); if( L>1200.f || L<60.f ) continue;
					FCheckResult Hit( 1.f ); FVector To = Pawns(j)->Location, From = V; DS9LineCheck( Level, Hit, P, To, From, TRACE_Level ); if( Hit.Actor ) continue;
					N++; Dir += D * (1.f / L);
				}
				if( N>BestN ) { BestN = N; Best = i; BestYaw = Dir.SizeSquared()>0.01f ? Dir.Rotation().Yaw : 0; }
			}
			if( Best<0 ) break;
			Where.AddItem( Nav(Best)->Location + FVector( 0, 0, 10 ) ); Yaws.AddItem( BestYaw );
			fprintf( stderr, "DS9_BENCH place %i: %.0f %.0f %.0f, %i characters in sight\n", k, Where(k).X, Where(k).Y, Where(k).Z, BestN );
		}
	}
	P->Health = 100;
	DS9BenchFinish();
	DOUBLE Now = appSeconds().GetDouble(); INT Total = Where.Num() * Rounds * NUse; if( !Total ) return;
	if( Step<0 || Now - StepStart>=Each ) { Step++; StepStart = Now; Last = 0; }
	if( Step>=Total )
	{
		for( INT s=0; s<Where.Num(); s++ ) for( INT u=0; u<NUse; u++ )
		{
			const INT c = Use[u]; TArray<FLOAT> Ms; FLOAT Sum = 0.f; for( INT i=0; i<Samples.Num(); i++ ) if( Samples(i).Stop==s && Samples(i).Config==c ) { INT k = Ms.Add(); Ms(k) = Samples(i).Ms; Sum += Samples(i).Ms; }
			if( !Ms.Num() ) continue;
			INT Want = (INT)(Ms.Num() * 0.99f); for( INT i=0; i<Ms.Num(); i++ ) for( INT j=i+1; j<Ms.Num() && i>=0; j++ ) if( Ms(j)<Ms(i) ) { FLOAT T = Ms(i); Ms(i) = Ms(j); Ms(j) = T; }
			fprintf( stderr, "DS9_BENCH stop %i %s frames %i mean %.3f p50 %.3f p99 %.3f\n", s, Names[c], Ms.Num(), Sum / Ms.Num(), Ms(Ms.Num() / 2), Ms(Want) );
		}
		fflush( stderr ); fflush( stdout ); _Exit( 0 );
	}
	INT Stop = Step / (Rounds * NUse), In = Step % (Rounds * NUse), Round = In / NUse, U = In % NUse; if( Round & 1 ) U = NUse - 1 - U;
	const INT C = Use[U];
	GDS9TourMaterials = Set[C][0]; GDS9TourSoft = Set[C][1]; GDS9TourModel = Set[C][2];
	if( !Watch && (P->Location - Where(Stop)).SizeSquared()>64.f * 64.f )
	{
		UBOOL Co = P->bCollideActors, B = P->bBlockActors, BP = P->bBlockPlayers; P->SetCollision( 0, 0, 0 );
		P->Location = Where(Stop); P->OldLocation = P->Location; P->SetCollision( Co, B, BP ); Level->SetActorZone( P, 0, 1 );
	}
	if( !Watch ) { P->Velocity = FVector( 0, 0, 0 ); P->ViewRotation = FRotator( -2000, Yaws(Stop), 0 ); P->Rotation = FRotator( 0, Yaws(Stop), 0 ); }
	if( Last>0 && Now - StepStart>0.5 ) { FDS9BenchSample S; S.Stop = Stop; S.Config = C; S.Ms = (FLOAT)((Now - Last) * 1000.0); Samples.AddItem( S ); }
	Last = Now;
	static INT Shot = -1; static INT Shots = getenv( "DS9_BENCH_SHOTS" ) ? 1 : 0;       // DS9_BENCH_SHOTS=1: a picture of each setting at the end of its first turn
	if( Shots && Round==0 && Now - StepStart>Each - 0.15 && Shot!=Step ) { Shot = Step; Level->Engine->Client->Viewports(0)->Exec( TEXT("SHOT"), *GLog ); Last = 0; }
}

// Movers start a level with the OldLocation the map saved, often far from where they are (M01_SiskoL1A's Mover13: 1,570
// units away), and 469e sets it only when a mover moves. CTVE_Camera.CameraLatency adds the step of the mover the player
// stands on (Base.Location - Base.OldLocation) to the camera's latency: on a lift that had not moved yet the camera flew
// off across the room, turned over and stayed there (the player: "an awkward angle" at the first Sisko mission's lifts).
// Once per level: every mover's OldLocation is its Location. DS9_469E_MOVER_OLD=1: left as loaded.
static void DS9MoverOldLocations( ULevel* Level )
{
	static ULevel* Done = NULL; static FLOAT DoneTime = 0.f; ALevelInfo* LI = Level->GetLevelInfo(); if( !LI || !DS9IsPlayersLevel( Level ) ) return;
	const UBOOL Again = Done!=Level || LI->TimeSeconds<DoneTime; Done = Level; DoneTime = LI->TimeSeconds; if( !Again ) return;
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_MOVER_OLD" ) ? 1 : 0; if( Off ) return;
	INT N = 0;
	for( INT i=0; i<Level->Actors.Num(); i++ ) { AMover* M = Cast<AMover>( Level->Actors(i) ); if( M && M->OldLocation!=M->Location ) { M->OldLocation = M->Location; N++; } }
	if( NativeLog() ) fprintf( stderr, "DS9Movers: %d movers' OldLocation set to their Location\n", N );
}
// Testing aid: DS9_KILL="<level time>:<part of a class name>[:<damage type>[:<momentum>[:<more hits>[:<side>]]]]" deals 1000 damage
// (from the player; momentum 500 by default, pushing away from the player; side 1: the hit from the pawn's right) to every pawn
// of such a class within 2000 units of the player once the level time passes, then 30 more every 0.3 s that many times, to
// watch deaths. Damage type "burn": 20 at a time through PhaserBurn, as the continuous phaser beam does.
static void DS9KillAid( ULevel* Level )
{
	static const char* Spec = getenv( "DS9_KILL" ); static INT Hits = -1; static FLOAT Next = 0.f; static TArray<APawn*> Victims;
	if( !Spec ) return;
	ALevelInfo* LI = Level->GetLevelInfo(); if( !LI || !DS9IsPlayersLevel( Level ) ) return;
	char Buf[128]; strncpy( Buf, Spec, 127 ); Buf[127] = 0; char* F[6] = { Buf, NULL, NULL, NULL, NULL, NULL };
	for( INT i=1; i<6; i++ ) { F[i] = F[i-1] ? strchr( F[i-1], ':' ) : NULL; if( F[i] ) *F[i]++ = 0; }
	if( !F[1] || LI->TimeSeconds<atof( F[0] ) ) return;
	const FLOAT Mom = F[3] ? atof( F[3] ) : 500.f; const INT More = F[4] ? atoi( F[4] ) : 0; const INT Side = F[5] ? atoi( F[5] ) : 0;
	APawn* Pl = NULL; for( APawn* P=LI->PawnList; P; P=P->nextPawn ) if( P->IsA( APlayerPawn::StaticClass() ) && !P->bDeleteMe ) { Pl = P; break; }
	if( !Pl ) return;
	if( Hits<0 )
	{
		Hits = 0;
		for( APawn* P=LI->PawnList; P; P=P->nextPawn )
			if( P!=Pl && !P->bDeleteMe && strstr( TCHAR_TO_ANSI(P->GetClass()->GetName()), F[1] ) && (P->Location - Pl->Location).Size()<=2000.f ) Victims.AddItem( P );
	}
	else if( Hits>=More || LI->TimeSeconds<Next ) return;
	else Hits++;
	Next = LI->TimeSeconds + 0.333f;
	for( INT i=0; i<Victims.Num(); i++ )
	{
		APawn* P = Victims(i); if( P->bDeleteMe ) continue;
		FCoords C = GMath.UnitCoords / P->Rotation;
		const FVector From = Side ? C.YAxis : (Pl->Location - P->Location).SafeNormal();
		INT Dmg = Hits ? 30 : 1000; AActor* By = Pl; FVector Hit = P->Location + From * P->CollisionRadius; FVector M = -From * Mom;
		FName T( F[2] ? ANSI_TO_TCHAR(F[2]) : TEXT("shot") ); void* V[] = { &Dmg, &By, &Hit, &M, &T };
		fprintf( stderr, "DS9Kill: %.2f %ls hit %d at %.0f %.0f %.0f physics %d state %ls anim %ls\n", LI->TimeSeconds, P->GetName(), Hits, P->Location.X, P->Location.Y, P->Location.Z, P->Physics, P->GetStateFrame() && P->GetStateFrame()->StateNode ? P->GetStateFrame()->StateNode->GetName() : TEXT("-"), *P->AnimSequence );
		if( F[2] && !strcmp( F[2], "burn" ) )      // the continuous phaser beam's way (DS9_BeamWeaponFX: PhaserBurn every 0.333 s, the push only at first)
		{
			FVector Force = Hits ? FVector( 0, 0, 0 ) : M; INT D = getenv( "DS9_KILL_BURN" ) ? atoi( getenv( "DS9_KILL_BURN" ) ) : 20; APawn* By2 = Pl; void* V2[] = { &Force, &D, &By2 };
			FDialogEngine::CallRaw( P, TEXT("PhaserBurn"), V2, 3 );
		}
		else FDialogEngine::CallRaw( P, TEXT("TakeDamage"), V, 5 );
	}
}
/*-----------------------------------------------------------------------------
	Forced surfaces. The original's ULevel::PostLoad calls UModel::BuildForceRenderSurfaces (Engine.dll 0x10417830): the BSP
	nodes whose surface has poly flag 0x1000 (PF_BigWavy in the scripts' list, which nothing else in the game reads) are kept in
	a list of the model ("MODEL: Number of 'Forced Surface Nodes' = %d"), and Render.dll's occlusion pass (0x10b1ff3c), after
	its walk of the BSP, takes each of them as visible without the zone test (the node's ZoneMask against the zones seen
	through portals) and without the bounding box test. 1005 nodes in 20 of the 74 maps (M01_SiskoL1B 187, ship walls
	marked semi-solid between two of its zones; M05_WorfL1 163, sky backdrop). 469e's Render has no such list: here those
	nodes get a ZoneMask of every zone, once per loaded model (a map or a saved game), so its zone test passes them as the
	original's list does (the bounding box test only drops what is hidden whole, so what shows is the same).
	DS9_469E_FORCED=1: 469e's masks.
-----------------------------------------------------------------------------*/
static void DS9ForceRenderSurfaces( ULevel* L )
{
	static UModel* Done[8] = { NULL }; static INT DoneNodes[8] = { 0 }, Next = 0;        // the models done (a level and Entry tick in turn)
	UModel* M = L ? L->Model : NULL;
	if( !M ) return;
	for( INT k=0; k<8; k++ ) if( Done[k]==M && DoneNodes[k]==M->Nodes.Num() ) return;
	Done[Next] = M; DoneNodes[Next] = M->Nodes.Num(); Next = (Next + 1) % 8;
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_FORCED" ) && atoi( getenv( "DS9_469E_FORCED" ) )==1;
	if( Off ) return;
	INT N = 0;
	for( INT i=0; i<M->Nodes.Num(); i++ )
	{
		const INT S = M->Nodes(i).iSurf;
		if( S>=0 && S<M->Surfs.Num() && (M->Surfs(S).PolyFlags & 0x1000) ) { M->Nodes(i).ZoneMask = ~(QWORD)0; N++; }
	}
	if( NativeLog() ) debugf( TEXT("DS9: MODEL: Number of 'Forced Surface Nodes' = %d"), N );
}

static void DS9LevelTickOnce( ULevel* This, ELevelTick TickType, FLOAT DeltaSeconds )
{
	DS9ForceRenderSurfaces( This ); DS9SurfFit( This ); DS9ActorLift( This );
	DS9MoverOldLocations( This ); DS9KillAid( This );
	DS9Tour( This ); DS9Bench( This );
	static INT Calls = 0; Calls++; GLevelTicks = Calls;
	DS9DebugStart( This ); DS9ListLadders( This ); DS9ForceAiState( This );
	if( Calls==1 ) C3DAnimNativesInit();                      // C3DRuntime.h: animation rates of C3D meshes
	if( Calls==1 && !GOrigPlaySound )
	{
		GOrigPlaySound = GNatives[264]; GNatives[264] = (Native)&FDS9PlaySound::execPlaySound;
		// Pawn.MoveTo2 (the game's `intrinsic(583)`): the original (execMoveTo2 0x103558b0) is MoveTo (0x104206f0) without
		// one call after it sets Destination and Focus, polled by its own latent action (582):
		// rotateToward is the call left out (DS9Extras.h). DS9_469E_MOVETO2=1: 469e's MoveTo, as until 2026-12-01.
		{ static INT Old = -1; if( Old<0 ) Old = getenv( "DS9_469E_MOVETO2" ) != NULL; if( Old ) GNatives[583] = GNatives[500]; }
	}
	DS9ApplyPending( This );                             // DS9SaveState.h: a loaded game's state
	if( DS9IsPlayersLevel( This ) ) { DS9PlaceUnseenHolders( This ); DS9PreRenderUnseen( This ); }
	DS9MaterialsTick( This );                            // DS9Materials.h
	DS9HDTick( This );                                   // DS9HD.h
	DS9SaveTick( This );                                 // DS9Save.h: a save asked for while a frame was drawn
	DS9FullscreenTick( This );                           // DS9Fullscreen.h (Windows)
	if( DS9IsPlayersLevel( This ) ) DS9MixerTick( This, DeltaSeconds );      // DS9Mixer.h
	DS9AudioLevelTick( This );                           // the saved mix; a new level ends a fade's passing master
	static const UBOOL SplineLog = getenv( "DS9_SPLINE_LOG" )!=NULL;
	if( SplineLog && This->GetLevelInfo() )    // the game's own trace: CTVE_Spline logs each commander it triggers (LevelInfo.UnHideFlag & 256)
	{
		if( UIntProperty* U = FindField<UIntProperty>( ALevelInfo::StaticClass(), TEXT("UnHideFlag") ) ) *(INT*)((BYTE*)This->GetLevelInfo() + U->Offset) |= 256;
		static ULevel* Dumped = NULL;                         // and once a second in: every spline's move actor
		if( Dumped!=This && This->GetLevelInfo()->TimeSeconds>1.f && FDialogEngine::LevelVar( This->GetLevelInfo(), TEXT("Player") ) )
		{
			Dumped = This;
			if( AActor* P = FDialogEngine::LevelVar( This->GetLevelInfo(), TEXT("Player") ) ) fprintf( stderr, "DS9Spline: the player %s has Tag %s\n", TCHAR_TO_ANSI(P->GetName()), TCHAR_TO_ANSI(*P->Tag) );
			for( INT i=0; i<This->Actors.Num(); i++ )
			{
				AActor* A = This->Actors(i); if( !A ) continue;
				UNameProperty* T = FindField<UNameProperty>( A->GetClass(), TEXT("MoveActorTag") ); UObjectProperty* M = FindField<UObjectProperty>( A->GetClass(), TEXT("MoveActor") );
				if( !T || !M || *(FName*)((BYTE*)A + T->Offset)==NAME_None ) continue;
				AActor* MA = *(AActor**)((BYTE*)A + M->Offset); FName Tag = *(FName*)((BYTE*)A + T->Offset); INT With = 0;
				for( INT j=0; j<This->Actors.Num(); j++ ) if( This->Actors(j) && This->Actors(j)->Tag==Tag ) With++;
				fprintf( stderr, "DS9Spline: %s MoveActorTag %s MoveActor %s (%d actors with the tag)\n", TCHAR_TO_ANSI(A->GetName()), TCHAR_TO_ANSI(*Tag), MA ? TCHAR_TO_ANSI(MA->GetName()) : "none", With );
				// the floor CTVE_Spline.Tick finds for bLockToFloor: Trace( HitLocation, HitNormal, Pos + (0,0,-200), Pos, false, (5,5,1) )
				// ULevel::SingleLineCheck through its vtable slot with the signature of 469e's binary (_ZN6ULevel15SingleLineCheckER12FCheckResultP6AActorRK7FVectorS6_jS4_h:
				// the extent by const reference; the SDK header declares it by value, which passes it in registers)
				typedef UBOOL (ULevel::*FSlcMember)( FCheckResult&, AActor*, const FVector&, const FVector&, DWORD, FVector, BYTE );
				typedef UBOOL (*FSlc)( ULevel*, FCheckResult&, AActor*, const FVector&, const FVector&, DWORD, const FVector&, BYTE );
				FSlcMember SM = &ULevel::SingleLineCheck; FSlc Slc = (FSlc)(*(void***)This)[VSLOT(SM)];
				static const FVector Exts[] = { FVector( 5, 5, 1 ), FVector( 0, 0, 0 ), FVector( 5, 5, 10 ), FVector( 5, 5, 30 ), FVector( 20, 20, 49.44f ), FVector( 1, 1, 1 ), FVector( 20, 20, 1 ) };
				for( INT e=0; e<(getenv( "DS9_SPLINE_LOG" )[0]=='2' ? 7 : 2); e++ )
				{
					FMemMark Mark( GMem ); FCheckResult Hit( 1.f ); FVector Pos = A->Location, End = Pos + FVector( 0, 0, -200 ), Ext = Exts[e];
#if DS9_WIN
					(void)Slc; (This->*SM)( Hit, A, End, Pos, TRACE_VisBlocking, Ext, 0 );
#else
					Slc( This, Hit, A, End, Pos, TRACE_VisBlocking, Ext, 0 );
#endif
					if( Hit.Time<1.f && Hit.Item>=0 && This->Model && Hit.Item<This->Model->Nodes.Num() )
					{
						UModel* Mo = This->Model; FBspNode& N = Mo->Nodes(Hit.Item); FString S;
						if( N.iCollisionBound!=INDEX_NONE ) { INT k=N.iCollisionBound; for( ; k<Mo->LeafHulls.Num() && Mo->LeafHulls(k)!=INDEX_NONE; k++ ) { INT h=Mo->LeafHulls(k); FPlane P=Mo->Nodes(h&~0x40000000).Plane; S += FString::Printf( TEXT(" [%s%d (%.2f %.2f %.2f %.1f)]"), (h&0x40000000)?TEXT("-"):TEXT(""), h&~0x40000000, P.X,P.Y,P.Z,P.W ); }
							FLOAT* F=(FLOAT*)&Mo->LeafHulls(k+1); S += FString::Printf( TEXT(" box %.0f %.0f %.0f | %.0f %.0f %.0f"), F[0],F[1],F[2],F[3],F[4],F[5] ); }
						fprintf( stderr, "DS9Spline:     node %d plane (%.2f %.2f %.2f %.1f) flags %02x iFront %d iBack %d iCollisionBound %d normal (%.2f %.2f %.2f):%s\n", Hit.Item, N.Plane.X, N.Plane.Y, N.Plane.Z, N.Plane.W, N.NodeFlags, N.iFront, N.iBack, N.iCollisionBound, Hit.Normal.X, Hit.Normal.Y, Hit.Normal.Z, TCHAR_TO_ANSI(*S) );
					}
					fprintf( stderr, "DS9Spline:   from %.1f %.1f %.1f, extent (%g,%g,%g): %s at z %.2f (time %.3f)\n", Pos.X, Pos.Y, Pos.Z, Ext.X, Ext.Y, Ext.Z,
						Hit.Time<1.f ? (Hit.Actor ? TCHAR_TO_ANSI(Hit.Actor->GetName()) : "hit") : "nothing", Hit.Location.Z, Hit.Time );
					Mark.Pop();
				}
				if( getenv( "DS9_SPLINE_LOG" )[0]=='2' && This->Model )  // a pawn's box (20,20,49.44) at heights above the floor: UModel::PointCheck (0 = blocked)
				{
					typedef UBOOL (UModel::*FPcMember)( FCheckResult&, AActor*, FVector, FVector, DWORD );
					typedef UBOOL (*FPc)( UModel*, FCheckResult&, AActor*, const FVector*, const FVector*, DWORD );
					FPcMember PM = &UModel::PointCheck; FPc Pc = (FPc)(*(void***)This->Model)[VSLOT(PM)];
					FString S;
					for( FLOAT z=78.f; z<=90.f; z+=2.f ) { FCheckResult H( 1.f ); FVector L( A->Location.X, A->Location.Y, z ), E( 20, 20, 49.44f ); UBOOL Free =
#if DS9_WIN
						((void)Pc, (This->Model->*PM)( H, NULL, L, E, 0 ));
#else
						Pc( This->Model, H, NULL, &L, &E, 0 );
#endif
					 S += FString::Printf( TEXT(" z%.0f:%s"), z, Free ? TEXT("free") : TEXT("BLOCKED") ); }
					fprintf( stderr, "DS9Spline:   point checks%s\n", TCHAR_TO_ANSI(*S) );
				}
				if( getenv( "DS9_SPLINE_LOG" )[0]=='2' )                // sideways: how far a box and a line get towards the walls
					for( INT d=0; d<4; d++ )
					{
						static const FVector Dirs[] = { FVector( 2000, 0, 0 ), FVector( -2000, 0, 0 ), FVector( 0, 2000, 0 ), FVector( 0, -2000, 0 ) };
						FVector Pos = A->Location + FVector( 0, 0, 30 ), End = Pos + Dirs[d]; FCheckResult HL( 1.f ), HB( 1.f );
						{ FMemMark Mark( GMem ); Slc( This, HL, A, End, Pos, TRACE_VisBlocking, FVector( 0, 0, 0 ), 0 ); Mark.Pop(); }
						{ FMemMark Mark( GMem ); Slc( This, HB, A, End, Pos, TRACE_VisBlocking, FVector( 1, 1, 1 ), 0 ); Mark.Pop(); }
						fprintf( stderr, "DS9Spline:   sideways %d: line %.1f units (node %d normal %.2f %.2f %.2f), box(1,1,1) %.1f units (node %d normal %.2f %.2f %.2f at %.1f %.1f %.1f)\n", d,
							HL.Time*2000.f, HL.Item, HL.Normal.X, HL.Normal.Y, HL.Normal.Z, HB.Time*2000.f, HB.Item, HB.Normal.X, HB.Normal.Y, HB.Normal.Z, HB.Location.X, HB.Location.Y, HB.Location.Z );
					}
			}
		}
	}
	if( Calls==1 && (NativeLog()>3 || getenv( "DS9_PHYS_WATCH" )) ) { GOrigSetPhysics = GNatives[3970]; GNatives[3970] = (Native)&FDS9PhysLog::execSetPhysics; }
#if !DS9_WIN
	if( Calls==1 && getenv( "DS9_WATCHDOG" ) ) { GMainThread = pthread_self(); signal( SIGUSR2, DS9WatchdogDump ); pthread_t T; pthread_create( &T, NULL, DS9Watchdog, NULL ); }
#endif
	if( NativeLog()>1 && (Calls % 300)==1 && GC3DHookCheck ) GC3DHookCheck();
	static const char* Who = getenv( "DS9_WHO_IS_SEEN" );          // DS9_WHO_IS_SEEN=1: twice a second, the camera and the C3D actors near it
	static DOUBLE NextWho = 0;
	if( Who && This->GetLevelInfo() && This->GetLevelInfo()->TimeSeconds>=NextWho )
	{
		NextWho = This->GetLevelInfo()->TimeSeconds + 0.5;
		AActor* Any = NULL; for( INT i=0; i<This->Actors.Num() && !Any; i++ ) if( This->Actors(i) ) Any = This->Actors(i);
		for( INT i=0; i<This->Actors.Num(); i++ ) { APlayerPawn* P = Cast<APlayerPawn>( This->Actors(i) ); if( P && P->Player )
			fprintf( stderr, "DS9SeenView: %.2f FOVAngle %.1f DesiredFOV %.1f DefaultFOV %.1f\n", This->GetLevelInfo()->TimeSeconds, P->FovAngle, P->DesiredFOV, P->DefaultFOV ); }
		FLOAT D = Any ? DS9CameraDistance( Any ) : -1.f;
		for( TMap<TDS9Key<AActor>,FC3DActorState*>::TIterator It(GC3DStates); It; ++It )
		{
			AActor* A = It.Key(); if( !A || A->bDeleteMe || !A->IsA( APawn::StaticClass() ) ) continue;
			fprintf( stderr, "DS9Seen: %.2f %ls %ls cam %.0f posetime %.2f hidden %d at %.0f %.0f %.0f\n", This->GetLevelInfo()->TimeSeconds, A->GetName(), *A->AnimSequence,
				DS9CameraDistance( A ), It.Value()->PoseTime, A->bHidden, A->Location.X, A->Location.Y, A->Location.Z );
		}
	}
	static const char* PawnWatch = getenv( "DS9_PAWN_WATCH" );     // DS9_PAWN_WATCH=<part of a class name>: twice a second, those pawns' state, animation, physics (DS9_ACTOR_WATCH="<names>": other actors too)
	static DOUBLE NextPawn = 0;
	if( PawnWatch && *PawnWatch && DS9IsPlayersLevel( This ) && This->GetLevelInfo()->TimeSeconds<NextPawn - 1.0 ) NextPawn = 0;     // the map started over
	if( PawnWatch && *PawnWatch && DS9IsPlayersLevel( This ) && This->GetLevelInfo()->TimeSeconds>=NextPawn )
	{
		NextPawn = This->GetLevelInfo()->TimeSeconds + 0.5;
		for( INT i=0; i<This->Actors.Num(); i++ )
		{
			AActor* W = This->Actors(i);                                // other actors named by DS9_ACTOR_WATCH (Trigger18,...): state, collision, touching
			static const char* ActorWatch = getenv( "DS9_ACTOR_WATCH" );
			if( ActorWatch && W && !W->bDeleteMe && strstr( ActorWatch, TCHAR_TO_ANSI(W->GetName()) ) )
			{
				FStateFrame* S = W->GetStateFrame(); FString Touch; for( INT k=0; k<W->Touching.Num(); k++ ) if( W->Touching(k) ) Touch += FString(W->Touching(k)->GetName()) + TEXT(" ");
				fprintf( stderr, "DS9Watch: %.2f %ls state %ls collide %d radius %.0f height %.0f initially %d at %.0f %.0f %.0f touching %ls\n", This->GetLevelInfo()->TimeSeconds, W->GetName(), S && S->StateNode ? S->StateNode->GetName() : TEXT("-"),
					W->bCollideActors, W->CollisionRadius, W->CollisionHeight, W->IsA(ATrigger::StaticClass()) ? ((ATrigger*)W)->bInitiallyActive : -1, W->Location.X, W->Location.Y, W->Location.Z, *Touch );
			}
			APawn* P = Cast<APawn>( This->Actors(i) ); if( !P || P->bDeleteMe || !strstr( TCHAR_TO_ANSI(P->GetClass()->GetName()), PawnWatch ) ) continue;
			FStateFrame* S = P->GetStateFrame();
			fprintf( stderr, "DS9Pawn: %.2f %ls tag %ls state %ls anim %ls %.2f rate %.2f tween %.2f mesh %ls phys %d health %d hidden %d coll %d at %.0f %.0f %.0f vel %.0f enemy %ls\n", This->GetLevelInfo()->TimeSeconds,
				P->GetName(), *P->Tag, S && S->StateNode ? S->StateNode->GetName() : TEXT("-"), *P->AnimSequence, P->AnimFrame, P->AnimRate, P->TweenRate, P->Mesh ? P->Mesh->GetName() : TEXT("-"), P->Physics, P->Health, P->bHidden, P->bCollideActors,
				P->Location.X, P->Location.Y, P->Location.Z, P->Velocity.Size(), P->Enemy ? P->Enemy->GetName() : TEXT("-") );
		}
	}
	if( NativeLog()>1 && (Calls % 300)==1 ) fprintf( stderr, "DS9Dialog: level tick %d, dt %.3f, level time %.2f, dialogue %p for this level %d, threads %d\n", Calls, DeltaSeconds,
		This->GetLevelInfo() ? This->GetLevelInfo()->TimeSeconds : -1.f, GDialog, GDialog && GDialog->Level==This, GDialog ? GDialog->Threads.Num() : -1 );
	if( NativeLog()>3 && This->GetLevelInfo() )
	{
		static UObjectProperty* PP = NULL; static UBOOL T = 0; if( !T++ ) PP = FindField<UObjectProperty>( ALevelInfo::StaticClass(), TEXT("Player") );
		APawn* P = PP ? *(APawn**)((BYTE*)This->GetLevelInfo() + PP->Offset) : NULL;
		if( P ) fprintf( stderr, "DS9Tick: %.3f player physics %d Z %.2f base %ls vz %.1f\n", This->GetLevelInfo()->TimeSeconds, P->Physics, P->Location.Z, P->Base ? P->Base->GetName() : TEXT("-"), P->Velocity.Z );
	}
	if( NativeLog() && This->GetLevelInfo() )                // which director the camera follows, and who talks: each change, with the level time
	{
		ALevelInfo* LI = This->GetLevelInfo(); static AActor* LastTarget = (AActor*)-1; static AActor* LastTalker = (AActor*)-1;
		AActor* P = FDialogEngine::LevelVar( LI, TEXT("Player") );
		UObjectProperty* CamP = P ? FindField<UObjectProperty>( P->GetClass(), TEXT("Camera") ) : NULL;
		AActor* Cam = CamP ? *(AActor**)((BYTE*)P + CamP->Offset) : NULL;
		UObjectProperty* TgtP = Cam ? FindField<UObjectProperty>( Cam->GetClass(), TEXT("Target") ) : NULL;
		AActor* Target = TgtP ? *(AActor**)((BYTE*)Cam + TgtP->Offset) : NULL;
		AActor* Talker = FDialogEngine::LevelVar( LI, TEXT("Talker") ); if( !P ) Target = LastTarget, Talker = LastTalker;     // the Entry level ticks too
		if( Target!=LastTarget ) fprintf( stderr, "DS9Camera: %.2f target %s (tag %s)\n", LI->TimeSeconds, Target ? TCHAR_TO_ANSI(Target->GetName()) : "none", Target ? TCHAR_TO_ANSI(*Target->Tag) : "-" );
		static FName LastTag = NAME_None; if( P && P->Tag!=LastTag ) { fprintf( stderr, "DS9Camera: %.2f the player's Tag is %s\n", LI->TimeSeconds, TCHAR_TO_ANSI(*P->Tag) ); LastTag = P->Tag; }
		if( Talker!=LastTalker ) fprintf( stderr, "DS9Camera: %.2f talker %s\n", LI->TimeSeconds, Talker ? TCHAR_TO_ANSI(Talker->GetName()) : "none" );
		LastTarget = Target; LastTalker = Talker;
	}
	static const char* CamLog = getenv( "DS9_CAM_LOG" );     // DS9_CAM_LOG=1: once a second (2: ten times), the player's camera actor and view
	static DOUBLE NextCam = 0;
	if( CamLog && This->GetLevelInfo() && This->GetLevelInfo()->TimeSeconds>=NextCam )
	{
		ALevelInfo* LI = This->GetLevelInfo(); NextCam = LI->TimeSeconds + (CamLog[0]=='2' ? 0.1 : 1.0);
		AActor* P = FDialogEngine::LevelVar( LI, TEXT("Player") );
		UObjectProperty* CamP = P ? FindField<UObjectProperty>( P->GetClass(), TEXT("Camera") ) : NULL;
		AActor* Cam = CamP ? *(AActor**)((BYTE*)P + CamP->Offset) : NULL;
		auto Show = [&]( AActor* A, const TCHAR* const* Names )
		{
			FString S;
			for( INT i=0; Names[i]; i++ )
			{
				UProperty* F = FindField<UProperty>( A->GetClass(), Names[i] ); if( !F ) continue;
				FString V; UProperty::ExportTextItem( F, V, (BYTE*)A + F->Offset, NULL, PPF_Delimited );
				S += FString::Printf( TEXT(" %ls=%ls"), Names[i], *V );
			}
			return S;
		};
		static const TCHAR* const PN[] = { TEXT("Location"), TEXT("Rotation"), TEXT("ViewRotation"), TEXT("LocalViewRotation"), TEXT("EyeHeight"),
			TEXT("BaseEyeHeight"), TEXT("LocationOffset"), TEXT("PivotOffset"), TEXT("OldCameraLocation"), TEXT("OldCameraRotation"), TEXT("CameraFlag"),
			TEXT("bLockCamera"), TEXT("bLookAround"), TEXT("bForceFirstPerson"), TEXT("bSpecialCameraControl"), TEXT("aLookUp"), TEXT("aTurn"),
			TEXT("bHidden"), TEXT("Style"), TEXT("DrawType"), TEXT("ScaleGlow"), TEXT("bBehindView"), TEXT("Mesh"), TEXT("bMultiTextureOn"), TEXT("MultiTextureOneScaleGlow"),
			TEXT("MultiTextureTwoScaleGlow"), TEXT("bIsCloaked"), TEXT("Skin"), TEXT("Texture"), TEXT("MultiSkins"), TEXT("AmbientGlow"), TEXT("Fatness"), TEXT("bUnlit"), TEXT("DrawScale"), TEXT("MultiTextureOneStyle"), TEXT("bMeshEnviroMap"), NULL };
		static const TCHAR* const CN[] = { TEXT("CameraType"), TEXT("RailType"), TEXT("FocusOffset"), TEXT("FocusRotation"), TEXT("FocusPitch"),
			TEXT("bPitchEffectsDistance"), TEXT("FocusDistance"), TEXT("LatencyRotation"), TEXT("bSmoothRotate"), TEXT("bNoMouseLook"), TEXT("bFreeRot"),
			TEXT("Target"), TEXT("Focus"), TEXT("Location"), TEXT("Rotation"), NULL };
		if( P )
		{
			FCheckResult Hit( 1.f ); FLOAT Gap = -1.f; FVector Down = P->Location - FVector( 0, 0, P->CollisionHeight + 100.f );   // floor under the player
			{ FMemMark Mark( GMem ); if( !DS9LineCheck( This, Hit, P, Down, P->Location, TRACE_Level | TRACE_Movers ) ) Gap = P->Location.Z - P->CollisionHeight - Hit.Location.Z; Mark.Pop(); }
			fprintf( stderr, "DS9Cam: %.2f pauser '%ls' player %ls state %ls physics %d floor gap %.2f (collision height %.1f)%ls\n", LI->TimeSeconds, *LI->Pauser, P->GetName(),
				P->GetStateFrame() && P->GetStateFrame()->StateNode ? P->GetStateFrame()->StateNode->GetName() : TEXT("-"), P->Physics, Gap, P->CollisionHeight, *Show( P, PN ) );
		}
		if( P && P->Base && P->Base->IsA( AMover::StaticClass() ) )     // what CTVE_Camera.CameraLatency takes out of its latency: the mover's step
			fprintf( stderr, "DS9Cam: %.2f base %ls at %.1f %.1f %.1f OldLocation %.1f %.1f %.1f\n", LI->TimeSeconds, P->Base->GetName(), P->Base->Location.X, P->Base->Location.Y, P->Base->Location.Z, P->Base->OldLocation.X, P->Base->OldLocation.Y, P->Base->OldLocation.Z );
		if( Cam ) fprintf( stderr, "DS9Cam: %.2f camera %ls%ls\n", LI->TimeSeconds, Cam->GetName(), *Show( Cam, CN ) );
	}
	static const char* OuterCheck = getenv( "DS9_OUTER_CHECK" );   // DS9_OUTER_CHECK=1 (debugging): objects inside actors that are gone
	static DOUBLE NextOuterCheck = 0;
	if( OuterCheck && This->GetLevelInfo() && This->GetLevelInfo()->TimeSeconds>=NextOuterCheck )
	{
		NextOuterCheck = This->GetLevelInfo()->TimeSeconds + 0.5;
		static TMap<TDS9Key<UObject>,INT> Told;
		for( FObjectIterator It; It; ++It )
		{
			UObject* O = *It; AActor* A = Cast<AActor>( O->GetOuter() ); if( !A ) continue;
			UBOOL InLevel = 0; if( A->XLevel ) for( INT i=0; i<A->XLevel->Actors.Num() && !InLevel; i++ ) InLevel = A->XLevel->Actors(i)==A;
			if( !A->bDeleteMe && InLevel ) continue;
			if( Told.Find( O ) ) continue; Told.Set( O, 1 );
			fprintf( stderr, "DS9Outer: %.2f %ls inside %ls (%ls, state %ls)%s%s\n", This->GetLevelInfo()->TimeSeconds, O->GetFullName(), A->GetName(), A->GetClass()->GetName(),
				A->GetStateFrame() && A->GetStateFrame()->StateNode ? A->GetStateFrame()->StateNode->GetName() : TEXT("-"), A->bDeleteMe ? " bDeleteMe" : "", InLevel ? "" : " not in the level's actors" );
		}
	}
	if( GDialog && GDialog->Level==This && GDialog->Threads.Num() ) GDialog->Tick();
	// The pause. The original's ULevel::Tick (0x1040ed10) adds the frame to TimeSeconds only while LevelInfo.Pauser is empty
	// (0x1040f0a3..) and to NoPauseTimeSeconds (LevelInfo +0x844) always; 469e's level time runs on through a pause. With the
	// in-game menu up (CTVE_PlayerPawn.ShowMenu: SetPause) the actors stood still but everything timed by the level clock went
	// on: dialogue lines and their cameras, the animation groups, script timers that compare Level.TimeSeconds, the 5 s to an
	// unseen actor's shut-down. Here a tick that starts paused leaves both clocks where they were. The main menu's scene keeps
	// running by the game's own rule: DS9_Hud.TickMenu clears Pauser in a level with bIntroLevel. DS9_469E_PAUSE=1: 469e's.
	ALevelInfo* LvI = This->GetLevelInfo(); static INT PauseOff = -1; if( PauseOff<0 ) PauseOff = getenv( "DS9_469E_PAUSE" ) ? 1 : 0;
	const UBOOL Paused = LvI && LvI->Pauser.Len()>0 && !PauseOff; const FTime LevelClock = This->TimeSeconds; const FLOAT InfoClock = LvI ? LvI->TimeSeconds : 0.f;
	// LevelInfo.DeltaTime ("handy record of the delta time for this frame"): the original's ULevel::Tick writes it before the
	// actors tick (LevelInfo +0x840, 0x1040f09f: the frame's time, which its clock took as at least 5 ms and at most 0.4 s);
	// 469e knows nothing of it, so it stayed 0. Read by CTV_Player.WeaponObstructed (how far ahead of the weapon it looks) and,
	// in the port, by Pawn's head turn and facial dice (FrameOdds). Here: the step the level's clock takes this tick.
	if( LvI )
	{
		static UFloatProperty* Dt = NULL; static UBOOL TriedDt = 0; if( !TriedDt++ ) Dt = FindField<UFloatProperty>( ALevelInfo::StaticClass(), TEXT("DeltaTime") );
		if( Dt ) *(FLOAT*)((BYTE*)LvI + Dt->Offset) = Paused ? 0.f : Min( DeltaSeconds * LvI->TimeDilation, 0.4f );
	}
	GLevelTick( This DS9_EDXA, TickType, DeltaSeconds );
	if( Paused && This->GetLevelInfo()==LvI ) { This->TimeSeconds = LevelClock; LvI->TimeSeconds = InfoClock; }
	if( LvI && This->GetLevelInfo()==LvI )
	{
		static UFloatProperty* NoPause = NULL; static UBOOL Tried = 0; if( !Tried++ ) NoPause = FindField<UFloatProperty>( ALevelInfo::StaticClass(), TEXT("NoPauseTimeSeconds") );
		if( NoPause ) *(FLOAT*)((BYTE*)LvI + NoPause->Offset) += DeltaSeconds * LvI->TimeDilation;
	}
	DS9LipSyncTick( This );                                   // DS9LipSync.h
}
DS9_DECLARE_VTABLE( _ZTV6ULevel )
__attribute__((constructor)) static void DS9LevelTickInit()
{
	typedef void (ULevel::*FPtr)( ELevelTick, FLOAT );
	FPtr Ptr = &ULevel::Tick; size_t Slot = VSLOT(Ptr);
	GLevelTick = (FLevelTickABI)DS9SwapSlot( DS9_VTABLE( ULevel, _ZTV6ULevel ), Slot, (void*)DS9LevelTick );
}
static FDialogEngine* DialogFor( AActor* A )
{
	if( !A || !A->XLevel ) return NULL;
	if( !GDialog || GDialog->Level!=A->XLevel ) { delete GDialog; GDialog = new FDialogEngine( A->XLevel ); GDialog->Init(); }
	return GDialog;
}

struct FDS9DialogNatives : public UObject
{
	AActor* Me() { return (AActor*)this; }
	// native(851) final function int StartDialog( String Type, optional name FilterTag, optional name ListenerTag, optional name SpeakerTag, optional string LineID );
	void execStartDialog( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Type); P_GET_NAME_OPTX(Filter,NAME_None); P_GET_NAME_OPTX(Listener,NAME_None); P_GET_NAME_OPTX(Speaker,NAME_None); P_GET_STR_OPTX(LineId,TEXT("")); P_FINISH;
		*(INT*)Result = 0; FDialogEngine* D = DialogFor( Me() ); if( !D ) return;
		D->Tick();
		if( Type.Len()!=3 ) return;
		AActor* Actor = Me(); UBOOL Ok; FString Key = D->BuildKey( Actor, Type, Filter, Listener, Speaker, LineId, Ok );
		if( Ok && (Key.Len()>3 || Filter!=NAME_None) ) *(INT*)Result = D->PlayKey( Actor, Key, Filter );
		if( NativeLog()>2 ) fprintf( stderr, "DS9Dialog: %.3f StartDialog by %ls: type %ls filter %ls listener %ls speaker %ls line '%ls' -> key %ls%s, thread %d\n", Me()->Level ? Me()->Level->TimeSeconds : -1.f,
			Me()->GetName(), *Type, *Filter, *Listener, *Speaker, *LineId, *Key, Ok ? "" : " (not ok)", *(INT*)Result );
	}
	// native(853) final function int FindBestDialogLine( out int Index, String Type, optional name FilterTag, optional name ListenerTag, optional name SpeakerTag, optional string LineID );
	void execFindBestDialogLine( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT_REF(Index); P_GET_STR(Type); P_GET_NAME_OPTX(Filter,NAME_None); P_GET_NAME_OPTX(Listener,NAME_None); P_GET_NAME_OPTX(Speaker,NAME_None); P_GET_STR_OPTX(LineId,TEXT("")); P_FINISH;
		*Index = -1; *(INT*)Result = 0; FDialogEngine* D = DialogFor( Me() ); if( !D ) return;
		AActor* Actor = Me(); UBOOL Ok; FString Key = D->BuildKey( Actor, Type, Filter, Listener, Speaker, LineId, Ok ); if( !Ok ) return;
		INT Count = 0; *Index = D->FindBest( Actor, Key, Filter, &Count ); *(INT*)Result = Count;
	}
	// native(854) final function bool IsDialogThreadPlaying( int Thread );
	void execIsDialogThreadPlaying( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Id); P_FINISH; FDialogEngine* D = DialogFor( Me() ); if( D ) D->Tick();
		*(DWORD*)Result = D && D->Thread( Id )!=NULL;
	}
	// native(855) final function bool FastForward( bool TurnOn );   returns the earlier state
	// Original (Engine.dll 0x1037a8d0): stores TurnOn in an engine flag (UGameEngine +0x6c) and returns the old one; while it is
	// set UGameEngine::Tick draws nothing (0x103f864b) and ULevel::Tick counts each frame as at least 5 ms, so the scene runs as
	// fast as the machine ticks. Here: the level ticks several times per frame (DS9LevelTick), the lines being spoken end and
	// new lines start without speech.
	void execFastForward( FFrame& Stack, RESULT_DECL )
	{
		P_GET_UBOOL(On); P_FINISH;
		const UBOOL Was = GDS9FastForward;
		*(DWORD*)Result = GDS9FastForward; GDS9FastForward = On;
		FDialogEngine* D = DialogFor( Me() ); if( !D ) return;
		if( On ) for( INT i=0; i<D->Threads.Num(); i++ ) DS9StopSpeech( D->Threads(i).Speaker );
		D->FastForwarding = On && D->Threads.Num()>0; if( On ) D->Tick();
		if( NativeLog() && (On!=0)!=(Was!=0) ) fprintf( stderr, "DS9Dialog: fast forward %s\n", On ? "on" : "off" );   // the script turns it off every tick
	}
	// native(856) final function bool IsDialogLineSpecial( int Index );
	void execIsDialogLineSpecial( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Index); P_FINISH; FDialogEngine* D = DialogFor( Me() ); *(DWORD*)Result = D ? D->IsSpecial( Index ) : 0;
	}
	// native(852) final function bool GetDialogueCameraData( out vector Pos, out rotator Rot, out float FOV, out float Dist );
	void execGetDialogueCameraData( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR_REF(Pos); P_GET_ROTATOR_REF(Rot); P_GET_FLOAT_REF(Fov); P_GET_FLOAT_REF(Dist); P_FINISH;
		FDialogEngine* D = DialogFor( Me() ); *(DWORD*)Result = D ? D->CameraData( *Pos, *Rot, *Fov, *Dist ) : 0;
	}
	// native(950) final function bool TestCondition( String Condition );
	void execTestCondition( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Cond); P_FINISH; FDialogEngine* D = DialogFor( Me() ); *(DWORD*)Result = D && D->Conditional( Cond )>0;
	}
	// native(903) final function DialogTick( float deltaTime );   (CTVE_DialogInput)
	void execDialogTick( FFrame& Stack, RESULT_DECL )
	{
		P_GET_FLOAT(Dt); P_FINISH; FDialogEngine* D = DialogFor( Me() ); if( D ) { D->Tick(); D->Barks( Dt ); }
	}
};
#define DS9_DIALOG_IMPLEMENTED(n,func) static BYTE GDS9Dialog##n = GRegisterNative( n, (Native)&FDS9DialogNatives::func );
DS9_DIALOG_IMPLEMENTED(851,execStartDialog)
DS9_DIALOG_IMPLEMENTED(852,execGetDialogueCameraData)
DS9_DIALOG_IMPLEMENTED(853,execFindBestDialogLine)
DS9_DIALOG_IMPLEMENTED(854,execIsDialogThreadPlaying)
DS9_DIALOG_IMPLEMENTED(855,execFastForward)
// console command DS9SkipLine (the pad's A in a scene, DS9Gamepad/DS9_Console): prints 1 when a line was ended
static UBOOL DS9DialogExec( const TCHAR* Cmd, FOutputDevice& Ar )
{
	if( !ParseCommand( &Cmd, TEXT("DS9SkipLine") ) ) return 0;
	Ar.Log( GDialog && GDialog->Threads.Num() && GDialog->SkipLine() ? TEXT("1") : TEXT("0") );
	return 1;
}
__attribute__((constructor)) static void DS9DialogExecInit() { GDS9DialogExec = DS9DialogExec; }
DS9_DIALOG_IMPLEMENTED(856,execIsDialogLineSpecial)
DS9_DIALOG_IMPLEMENTED(903,execDialogTick)
DS9_DIALOG_IMPLEMENTED(950,execTestCondition)
