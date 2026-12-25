/*=============================================================================
	DS9Stasis.h: the original's actor shut-down ("stasis"): an actor that has not been seen for 5 seconds stops ticking
	(no animation, physics, timers, script Tick or state code) until it is seen again. From the top of AActor::Tick in the
	original Engine.dll (0x10303c1f, code at 0x1040b7xx-0x1040bb4x) and AActor::ShutDown (0x10302e87).

	The original, for an actor that is not static, outside the editor, with bMustNotShutDown off, in a zone (Region's
	ZoneNumber != 0), with no LifeSpan, while the cutscene fast forward is off (the engine flag +0x6c):
	  * the time it was last seen: its own LastRenderTime (the renderer sets it when it draws the actor); for an actor that
	    is hidden, has bWakeWhenSeeZone, draws nothing (DT_None other than a decal, a mesh actor without a mesh, a sprite
	    without a texture) or has a MultiMesh head with no elements: its zone's last render time when the player's camera is
	    in a zone (CTVE_PlayerPawn.CameraRegion), else "now" (never shut down);
	  * awake and unseen for 5 s: ShutDown() decides; yes -> bForceStasis (the "shut down" flag the scripts read: Pawn.uc,
	    CTV_Player.uc) and the tick is skipped, or with bDestroyOnShutDown the actor is destroyed; no -> asked again in 2 s;
	  * shut down: still unseen for more than 5 s -> skipped (after a random 5-6 s ShutDown() is asked again and keeps it
	    down, or it wakes); seen within 5 s -> bForceStasis cleared and the tick runs.
	ShutDown(): bAskMeBeforeShuttingDown -> the script's CanIShutYouDown() may refuse (CTVE_Pawn's AI does); bWakeWhenSeePlayer
	(not bWakeWhenSeeZone) and its zone rendered within 5 s -> refused while a level/mover trace from it to the player is
	clear. Scripts keep actors awake by setting LastRenderTime (Actor.PreBeginPlay: awake for a second at least;
	DisableShutdownForSomeTime).
	Here: AActor::Tick is replaced in the vtables (as performPhysics, DS9Physics.h) and the block runs before 469e's Tick.
	LastRenderTime is a game variable here (469e's C++ actor has none): DS9MarkRendered sets it in the DrawActorSprite
	wrapper (DS9MultiMesh.h), as the original's renderer does; zones' LastRenderTime is 469e's (UModel::Zones). This also stops the M11_SiskoL1a
	runaway loop the original never shows (an unseen Grigari asleep before it reaches a patrol point whose animation its
	mesh lacks). DS9_469E_STASIS=1 turns it off (469e's ticking); DS9_STASIS_LOG=1 logs shut-downs and wake-ups.
=============================================================================*/

struct FDS9StasisVars
{
	INT Flags; DWORD MustNot, WakePlayer, WakeZone, Destroy, AskMe;      // the shut-down bools share one word (Actor.uc)
	INT CameraRegion;                                                    // CTVE_PlayerPawn.CameraRegion (an FPointRegion)
	INT LevelPlayer;                                                     // LevelInfo.Player
	INT LastRenderTime;                                                  // Actor.LastRenderTime (a game variable)
	UClass* PlayerClass; UBOOL Ok;
};
static FDS9StasisVars GStasis;
static const FDS9StasisVars* StasisVars()
{
	static INT Tried = 0;
	if( GStasis.Ok || Tried ) return GStasis.Ok ? &GStasis : NULL;
	if( !FName::GetInitialized() ) return NULL;
	Tried = 1;
	FDS9StasisVars& V = GStasis;
	struct L { static UBoolProperty* B( const TCHAR* N ) { return FindField<UBoolProperty>( AActor::StaticClass(), N ); } };
	UBoolProperty* M = L::B( TEXT("bMustNotShutDown") ), *P = L::B( TEXT("bWakeWhenSeePlayer") ), *Z = L::B( TEXT("bWakeWhenSeeZone") );
	UBoolProperty* D = L::B( TEXT("bDestroyOnShutDown") ), *A = L::B( TEXT("bAskMeBeforeShuttingDown") );
	V.PlayerClass = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") );
	UStructProperty* C = V.PlayerClass ? FindField<UStructProperty>( V.PlayerClass, TEXT("CameraRegion") ) : NULL;
	UObjectProperty* LP = FindField<UObjectProperty>( ALevelInfo::StaticClass(), TEXT("Player") );
	UFloatProperty* LR = FindField<UFloatProperty>( AActor::StaticClass(), TEXT("LastRenderTime") );
	if( !LR ||!M || !P || !Z || !D || !A || !C || !LP || M->Offset!=P->Offset || M->Offset!=Z->Offset || M->Offset!=D->Offset || M->Offset!=A->Offset )
	{
		fprintf( stderr, "DS9Stasis: the shut-down variables are not as expected: off\n" ); return NULL;
	}
	V.Flags = M->Offset; V.MustNot = M->BitMask; V.WakePlayer = P->BitMask; V.WakeZone = Z->BitMask; V.Destroy = D->BitMask; V.AskMe = A->BitMask;
	V.CameraRegion = C->Offset; V.LevelPlayer = LP->Offset; V.LastRenderTime = LR->Offset;
	V.Ok = 1;
	return &V;
}
#define DS9_LRT(A) (*(FLOAT*)((BYTE*)(A) + V->LastRenderTime))
// The renderer's part (called from the DrawActorSprite wrapper), as the original's URender::DrawWorld does for each actor it
// draws (Render.dll 0x10b25934-0x10b25968): LastRenderTime = now, then with bC3DCallPreRender the event C3DPreRender. The weapons
// use that event for their tip and the projected crosshair (CTV_Weapon.C3DPreRender -> TraceCrosshair: without it the crosshair
// stayed where it was spawned, at the weapon); the HUD's mesh actor and the Jem'Hadar lance's effects have it too. Once per actor
// and level time, and only in the world's drawing: an actor drawn by Canvas.DrawActor/DrawClippedActor gets no event (the
// comms portrait, DS9_Hud_Mesh_Actor, would move itself away from the view its Draw had just set up, and flickered).
// 469e draws a pawn's weapon with the pawn, so a drawn pawn passes it on to its visible weapon.
static INT GDS9CanvasActorDraw = 0;
static Native GOrigCanvasDrawActor = NULL, GOrigCanvasDrawClippedActor = NULL;
struct FDS9CanvasDraw : public UObject
{
	void execDrawActor( FFrame& Stack, RESULT_DECL )
	{
		// DS9_PORTRAIT_LOG=1 (test aid): one line per Canvas.DrawActor: whether the renderer reached the actor's sprite, the
		// triangles the device got, the actor, its place and pose, and the canvas's render frame
		static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_PORTRAIT_LOG" ) ? 1 : 0;
		UCanvas* C = (UCanvas*)this;
		if( Log && C->Viewport ) TintPatchDevice( C->Viewport->RenDev );
		GCanvasTris = GCanvasSprites = 0; GCanvasActor = NULL; GCanvasSetup = -1;
		AActor* Asked = NULL; if( Log ) { FFrame Peek = Stack; Peek.Step( Peek.Object, &Asked ); }     // the actor parameter, read on a copy
		GDS9CanvasActorDraw++; (this->*GOrigCanvasDrawActor)( Stack, Result ); GDS9CanvasActorDraw--;
		if( Log )
		{
			AActor* A = GCanvasActor ? GCanvasActor : Asked; FC3DActorState* S = A ? C3DStateOf( A ) : NULL;
			fprintf( stderr, "DS9Portrait: setup %d box %d %d %d %d actor in view %.1f %.1f %.1f eye %.1f %.1f %.1f deleted %d\n", GCanvasSetup,
				GCanvasBox[0], GCanvasBox[1], GCanvasBox[2], GCanvasBox[3], GCanvasCam.X, GCanvasCam.Y, GCanvasCam.Z, GCanvasEye.X, GCanvasEye.Y, GCanvasEye.Z, A ? (INT)A->bDeleteMe : -1 );
			if( A && A->Mesh )
			{
				FBox B = A->Mesh->GetRenderBoundingBox( A, 0 );
				fprintf( stderr, "DS9Portrait: anim %s frame %.3f rate %.3f last %.3f tween %.3f scale %.3f box %.1f %.1f %.1f .. %.1f %.1f %.1f valid %d\n",
					TCHAR_TO_ANSI( *A->AnimSequence ), A->AnimFrame, A->AnimRate, A->AnimLast, A->TweenRate,
					A->DrawScale, B.Min.X, B.Min.Y, B.Min.Z, B.Max.X, B.Max.Y, B.Max.Z, (INT)B.IsValid );
			}
			fprintf( stderr, "DS9Portrait: frame %d t %.3f sprites %d tris %d actor %s loc %.1f %.1f %.1f hidden %d drawtype %d glow %.2f style %d pose %s posetime %.3f\n",
				C->Viewport ? C->Viewport->FrameCount : -1, A && A->Level ? A->Level->TimeSeconds : -1.f, GCanvasSprites, GCanvasTris,
				A ? TCHAR_TO_ANSI( A->GetName() ) : "-", A ? A->Location.X : 0.f, A ? A->Location.Y : 0.f, A ? A->Location.Z : 0.f,
				A ? (INT)A->bHidden : -1, A ? (INT)A->DrawType : -1, A ? A->ScaleGlow : 0.f, A ? (INT)A->Style : -1,
				S ? (S->MeshMode ? "mesh" : "c3d") : "none", S ? (DOUBLE)S->PoseTime : -1.0 );
		}
	}
	void execDrawClippedActor( FFrame& Stack, RESULT_DECL ) { GDS9CanvasActorDraw++; (this->*GOrigCanvasDrawClippedActor)( Stack, Result ); GDS9CanvasActorDraw--; }
};
__attribute__((constructor)) static void DS9CanvasDrawInit()
{
	GOrigCanvasDrawActor = GNatives[467]; GNatives[467] = (Native)&FDS9CanvasDraw::execDrawActor;
	GOrigCanvasDrawClippedActor = GNatives[471]; GNatives[471] = (Native)&FDS9CanvasDraw::execDrawClippedActor;
}
static TArray<AActor*> GDS9PreRendered;                  // had the event since the last tick (compared only, never read through)
static void DS9MarkRenderedOne( AActor* A, const FDS9StasisVars* V )
{
	static UBoolProperty* Call = NULL; static FName Event; static INT T = 0;
	if( !T++ ) { Call = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bC3DCallPreRender") ); Event = FName( TEXT("C3DPreRender") ); }
	const FLOAT Now = A->Level->TimeSeconds; const UBOOL Again = DS9_LRT(A)==Now;
	DS9_LRT(A) = Now;
	static INT CanvasToo = -1; if( CanvasToo<0 ) CanvasToo = getenv( "DS9_PRERENDER_CANVAS" ) ? 1 : 0;      // (comparisons: the event in canvas draws too)
	if( Again || (GDS9CanvasActorDraw && !CanvasToo) || !Call || !(*(DWORD*)((BYTE*)A + Call->Offset) & Call->BitMask) || A->bDeleteMe ) return;
	GDS9PreRendered.AddItem( A );
	if( UFunction* F = A->FindFunction( Event ) ) A->ProcessEvent( F, NULL );
}
// The others: the original's DrawWorld (0x10b255f0, after OccludeFrame) sends C3DPreRender to every dynamic actor of the level with
// bC3DCallPreRender each frame, drawn or not. Here those the last frame did not draw get it at the start of the level's tick
// (the crosshair and the lance's sparks of a weapon out of view). Their LastRenderTime stays. DS9_469E_PRERENDER=1: drawn ones only.
static void DS9PreRenderUnseen( ULevel* Level )
{
	static UBoolProperty* Call = NULL; static FName Event; static INT T = 0, Off = -1;
	if( !T++ ) { Call = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bC3DCallPreRender") ); Event = FName( TEXT("C3DPreRender") ); }
	if( Off<0 ) Off = getenv( "DS9_469E_PRERENDER" ) ? 1 : 0;
	static FLOAT Last = -1.f; const FLOAT Now = Level->GetLevelInfo()->TimeSeconds;
	if( !Off && Call && Now!=Last )                       // (a paused level, or the skip's steps within a frame: once per level time)
		for( INT i=Level->iFirstDynamicActor; i<Level->Actors.Num(); i++ )
		{
			AActor* A = Level->Actors(i);
			if( !A || A->bDeleteMe || !(*(DWORD*)((BYTE*)A + Call->Offset) & Call->BitMask) || GDS9PreRendered.FindItemIndex( A )!=INDEX_NONE ) continue;
			if( UFunction* F = A->FindFunction( Event ) ) A->ProcessEvent( F, NULL );
		}
	Last = Now; GDS9PreRendered.Empty();
}
static void DS9MarkRendered( AActor* A )
{
	const FDS9StasisVars* V = A && A->Level ? StasisVars() : NULL; if( !V ) return;
	DS9MarkRenderedOne( A, V );
	if( A->IsA( APawn::StaticClass() ) )
	{
		AActor* W = ((APawn*)A)->Weapon;
		if( W && W->Owner==A && !W->bHidden && !W->bDeleteMe && W->Level ) DS9MarkRenderedOne( W, V );
	}
}
static UBOOL StasisLog() { static INT L = -1; if( L<0 ) L = getenv( "DS9_STASIS_LOG" ) ? atoi( getenv( "DS9_STASIS_LOG" ) ) : 0; return L; }
static INT GStasisStats[3];        // shut down, woken, destroyed

static FLOAT DS9ZoneRenderTime( AActor* A )
{
	UModel* M = A->XLevel ? A->XLevel->Model : NULL;
	return M && A->Region.ZoneNumber<FBspNode::MAX_ZONES ? M->Zones[A->Region.ZoneNumber].LastRenderTime : 0.f;
}

// AActor::ShutDown (0x10302e87): whether the actor may be shut down now.
static UBOOL DS9ShutDown( AActor* A, const FDS9StasisVars& V, ALevelInfo* Info )
{
	const DWORD F = *(DWORD*)((BYTE*)A + V.Flags);
	if( F & V.AskMe )
	{
		UFunction* Fn = A->FindFunction( FName( TEXT("CanIShutYouDown"), FNAME_Find ) );
		if( Fn )
		{
			struct { UBOOL ReturnValue; } Parms = { 0 };
			A->ProcessEvent( Fn, &Parms );
			if( !Parms.ReturnValue ) return 0;
		}
	}
	if( (F & V.WakePlayer) && !(F & V.WakeZone)
	 && (A->Region.ZoneNumber==0 || Info->TimeSeconds - DS9ZoneRenderTime( A ) < 5.f) )
	{
		AActor* Player = *(AActor**)((BYTE*)Info + V.LevelPlayer);
		if( Player && A->XLevel )
		{
			FCheckResult Hit( 1.f );
			DS9LineCheck( A->XLevel, Hit, A, Player->Location, A->Location, TRACE_Level | TRACE_Movers );
			if( Hit.Time>=1.f ) return 0;                      // the player can see it
		}
	}
	return 1;
}

// The block at the top of the original's AActor::Tick. Returns 1 when the tick is to be skipped.
static UBOOL DS9StasisSkip( AActor* A )
{
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_STASIS" ) && atoi( getenv( "DS9_469E_STASIS" ) )==1;
	if( Off || GIsEditor || A->bStatic || A->bDeleteMe || A->Region.ZoneNumber==0 || A->LifeSpan!=0.f || GDS9FastForward || !A->XLevel ) return 0;
	const FDS9StasisVars* V = StasisVars(); if( !V ) return 0;
	DWORD& F = *(DWORD*)((BYTE*)A + V->Flags);
	if( F & V->MustNot ) return 0;
	ALevelInfo* Info = A->Level; if( !Info ) return 0;
	const FLOAT Now = Info->TimeSeconds;
	// actors that are not drawn themselves go by their zone (while the player's camera is in a zone), or count as seen now
	UBOOL ByZone = A->bHidden || (F & V->WakeZone);
	if( !ByZone )
	{
		if( A->DrawType==DT_None ) ByZone = !A->IsA( ADecal::StaticClass() );
		else if( (A->DrawType==DT_Mesh && !A->Mesh) || ((A->DrawType==DT_Sprite || A->DrawType==DT_SpriteAnimOnce) && !A->Texture) ) ByZone = 1;
		else if( const FMMVars* MV = MMVars() ) { UObject* Head = MMHead( MV, A ); if( Head && !MMNext( MV, Head ) ) ByZone = 1; }
	}
	if( ByZone )
	{
		AActor* Player = *(AActor**)((BYTE*)Info + V->LevelPlayer);
		UBOOL CameraInZone = Player && Player->IsA( V->PlayerClass ) && ((FPointRegion*)((BYTE*)Player + V->CameraRegion))->ZoneNumber!=0;
		DS9_LRT(A) = CameraInZone ? DS9ZoneRenderTime( A ) : Now;
	}
	// What a pawn holds: the original's renderer draws the player's weapon as an actor of its own and sets its LastRenderTime;
	// 469e's draws a pawn's weapon with the pawn (no DrawActorSprite for it), so a held weapon looked unseen and was shut down
	// 5 s after it was picked up: stuck raising (WeaponUp never reaching Idle: no firing) or in NormalFire (a beam that never
	// ended). The player's own actors stay awake; anything else a pawn owns is seen when its owner is.
	if( AActor* O = A->Owner )
	{
		if( O==*(AActor**)((BYTE*)Info + V->LevelPlayer) ) { if( A->bForceStasis ) A->bForceStasis = 0; return 0; }
		if( O->IsA( APawn::StaticClass() ) && DS9_LRT(O)>DS9_LRT(A) ) DS9_LRT(A) = DS9_LRT(O);
	}
	const FLOAT Unseen = Now - DS9_LRT(A);
	if( !A->bForceStasis )
	{
		if( Unseen<5.f ) return 0;
		if( !DS9ShutDown( A, *V, Info ) ) { DS9_LRT(A) = Now - 3.f; return 0; }     // asked again in 2 s
		A->bForceStasis = 1; GStasisStats[0]++;
		if( StasisLog() )
		{
			AActor* Pl = *(AActor**)((BYTE*)Info + V->LevelPlayer);
			fprintf( stderr, "DS9Stasis: %.2f %ls shut down%s (zone %d seen %.2f ago%ls; player zone %d, %.0f away)\n", Now, A->GetName(),
				(F & V->Destroy) ? TEXT(" (destroyed)") : TEXT(""), A->Region.ZoneNumber, Now - DS9ZoneRenderTime( A ), ByZone ? TEXT(", by zone") : TEXT(""),
				Pl ? Pl->Region.ZoneNumber : -1, Pl ? (Pl->Location - A->Location).Size() : -1.f );
		}
		if( F & V->Destroy ) { GStasisStats[2]++; A->XLevel->DestroyActor( A ); }
		return 1;
	}
	if( Unseen>5.f )
	{
		if( Unseen<=appFrand() + 6.f ) return 1;
		if( DS9ShutDown( A, *V, Info ) ) { DS9_LRT(A) = Now - 5.f; return 1; }
		DS9_LRT(A) = Now;
	}
	A->bForceStasis = 0; GStasisStats[1]++;
	if( StasisLog() ) fprintf( stderr, "DS9Stasis: %.2f %ls woken\n", Now, A->GetName() );
	return 0;
}

// The player's held weapon (see GDS9Held, C3DRuntime.h): native 267 SetLocation notes where the game's weapon IK
// (CTV_Player.ApplyWeaponIK) puts it, and after the player's tick a weapon that 469e moved onto the pawn goes back there. In the
// original the weapon stays at the hand between frames, so a shot spawned from PlayerInput (DS9_Phaser.ProjectileFire spawns the
// beam at the weapon) starts at the phaser and its FirePoint (UpdateWeaponTip) is the phaser's: with 469e's move the beam and
// its muzzle flash started at the pawn's middle. DS9_469E_WEAPON=1 keeps 469e's behaviour.
static Native GOrigSetLocation = NULL;
struct FDS9SetLocation : public UObject
{
	void execSetLocation( FFrame& Stack, RESULT_DECL ) { (this->*GOrigSetLocation)( Stack, Result ); DS9NoteHeldPlacement( (AActor*)this ); }
};
static INT DS9HeldOff() { static INT O = -1; if( O<0 ) O = getenv( "DS9_469E_WEAPON" ) && atoi( getenv( "DS9_469E_WEAPON" ) )==1; return O; }
__attribute__((constructor)) static void DS9SetLocationInit() { if( !DS9HeldOff() ) { GOrigSetLocation = GNatives[267]; GNatives[267] = (Native)&FDS9SetLocation::execSetLocation; } }

/*-----------------------------------------------------------------------------
	The animation of actors with C3D meshes, as AActor::Tick does it (Engine.dll 0x1040bb9a-0x1040c104), in place of 469e's:
	* Actor.bAnimReversed: AnimFrame runs down, a play-once animation ends at 0, a loop goes on at 1, notifies come on the way
	  down (ladders and clambering backwards, CTV_Human);
	* at the end of a starting tween AnimFrame becomes TweenAnimFrame (animations that begin in their middle);
	* a play-once animation ends at 1 (469e: at AnimLast, one frame earlier) and stays there; a loop wraps at 1;
	* then groups 1 and up advance (0x10495b70), with C3DAnimEnd, and the notifies of their animations that were passed
	  (the stock sequence of that name) are called: punches and swings on the upper body, the stealth chop, activating.
	469e's own animation code, the first thing in its AActor::Tick, sees rates of 0 and does nothing; they are put back at the
	first event, state code or physics of the tick. Stock vertex meshes keep 469e's code. DS9_469E_ANIM=1: 469e's for all.
-----------------------------------------------------------------------------*/
struct FDS9AnimStash { AActor* A; FLOAT AnimRate, TweenRate; };
static FDS9AnimStash GDS9AnimStash = { NULL, 0.f, 0.f };
static inline void DS9AnimRestore()
{
	if( AActor* A = GDS9AnimStash.A ) { GDS9AnimStash.A = NULL; A->AnimRate = GDS9AnimStash.AnimRate; A->TweenRate = GDS9AnimStash.TweenRate; }
}
typedef void (DS9_CC *FActorEventABI)( AActor* This DS9_EDX, UFunction* F, void* Parms, void* Result );
typedef void (DS9_CC *FActorStateABI)( AActor* This DS9_EDX, FLOAT DeltaSeconds );
static FActorEventABI GActorEvent = NULL; static FActorStateABI GActorState = NULL;
static void DS9_CC DS9ActorEvent( AActor* This DS9_EDXP, UFunction* F, void* Parms, void* Result ) { DS9AnimRestore(); if( GDS9Move && F ) DS9BeforeEvent( This, F ); GActorEvent( This DS9_EDXA, F, Parms, Result ); }
static void DS9_CC DS9ActorState( AActor* This DS9_EDXP, FLOAT DeltaSeconds ) { DS9AnimRestore(); GActorState( This DS9_EDXA, DeltaSeconds ); }
static void DS9CallNotify( AActor* A, FName Function ) { if( UFunction* F = A->FindFunction( Function ) ) A->ProcessEvent( F, NULL ); }
static UBOOL DS9AnimOff() { static INT V = -1; if( V<0 ) V = getenv( "DS9_469E_ANIM" ) && atoi( getenv( "DS9_469E_ANIM" ) )==1; return V; }
// Advances A's animation by Dt; 0: not a C3D mesh's (469e does it).
static UBOOL DS9AnimTick( AActor* A, FLOAT Dt )
{
	static UBoolProperty* RevP = NULL; static UBOOL Tried = 0;
	if( DS9AnimOff() || !A->Mesh || !C3DDataOf( A->Mesh ) ) return 0;
	if( !Tried++ ) RevP = FindField<UBoolProperty>( AActor::StaticClass(), TEXT("bAnimReversed") );
	FLOAT Left = Dt;
	for( INT Pass=0; A->AnimSequence!=NAME_None; )
	{
		const FLOAT R = A->AnimFrame<0.f ? A->TweenRate : A->AnimRate;
		if( R==0.f || Left<=0.f || ++Pass>4 ) break;
		const FLOAT Old = A->AnimFrame;
		if( Old<0.f )                                    // a starting tween
		{
			const FLOAT F = Left * A->TweenRate + Old; A->AnimFrame = F;
			if( F<0.f ) break;
			A->AnimFrame = C3DTweenAnimFrame( A ); Left = F * Left / (F - Old);
			if( A->AnimRate==0.f ) { A->bAnimFinished = 1; A->eventAnimEnd(); if( A->bDeleteMe ) return 1; }
			continue;
		}
		const UBOOL Rev = RevP && (*(DWORD*)((BYTE*)A + RevP->Offset) & RevP->BitMask);
		const FLOAT Rate = A->AnimRate<0.f ? Max( -A->Velocity.Size() * A->AnimRate, A->AnimMinRate ) : Rev ? -A->AnimRate : A->AnimRate;
		A->AnimFrame = Rate * Left + Old;
		if( A->bAnimNotify && A->Mesh )
		{
			const FMeshAnimSeq* Seq = A->Mesh->GetAnimSeq( A->AnimSequence ); const FMeshAnimNotify* Best = NULL; FLOAT BestD = 100000.f;
			for( INT i=0; Seq && i<Seq->Notifys.Num(); i++ )
			{
				const FMeshAnimNotify& N = Seq->Notifys(i);
				if( Rev ? !(Old>N.Time && A->AnimFrame<=N.Time) : !(Old<N.Time && A->AnimFrame>=N.Time) ) continue;
				if( !Best || Abs( N.Time - Old )<BestD ) { Best = &N; BestD = Abs( N.Time - Old ); }
			}
			if( Best )
			{
				const FLOAT F = A->AnimFrame; const FName Function = Best->Function;
				Left = Abs( (F - Best->Time) * Left / (F - Old) ); A->AnimFrame = Best->Time;
				DS9CallNotify( A, Function ); if( A->bDeleteMe ) return 1;
				continue;
			}
		}
		if( Rev ? A->AnimFrame>0.f : A->AnimFrame<1.f ) break;
		const FLOAT End = Rev ? 0.f : 1.f;
		if( !A->bAnimLoop )
		{
			Left = Abs( (A->AnimFrame - End) * Left / (A->AnimFrame - Old) );
			A->AnimFrame = End; A->AnimRate = 0.f; A->bAnimFinished = 1;
			A->eventAnimEnd(); if( A->bDeleteMe ) return 1;
		}
		else
		{
			if( A->AnimFrame>=1.f || A->AnimFrame<0.f ) { Left = Abs( (A->AnimFrame - End) * Left / (A->AnimFrame - Old) ); A->AnimFrame = Rev ? 1.f : 0.f; }
			else Left = 0.f;
			if( Rev || Old<1.f )
			{
				if( A->GetStateFrame() && A->GetStateFrame()->LatentAction==EPOLL_FinishAnim ) A->bAnimFinished = 1;
				A->eventAnimEnd(); if( A->bDeleteMe ) return 1;
			}
		}
	}
	// groups 1 and up
	if( !C3DIsPlayerPawn( A ) ) return 1;
	FC3DActorState* S = C3DStateOf( A ); if( !S || S->Groups.Num()<2 ) return 1;
	const DOUBLE Now = C3DNow( A );
	if( S->LastTick<0 || Now<=S->LastTick ) { S->LastTick = Now; return 1; }
	struct FWas { UBOOL Plays; UC3DData* Source; INT Anim; FLOAT Clock; } Was[8]; const INT NG = Min( S->Groups.Num(), 8 );
	for( INT g=1; g<NG; g++ ) { const FC3DGroupState& Gr = S->Groups(g); Was[g].Plays = Gr.Kind==C3DK_Play || Gr.Kind==C3DK_Loop; Was[g].Source = Gr.Source; Was[g].Anim = Gr.Anim; Was[g].Clock = Gr.Clock; }
	TArray<INT> Ended; C3DTickGroups( S, (FLOAT)(Now - S->LastTick), Ended ); S->LastTick = Now; S->Skinned = 0; S->PoseTime = -1;
	FLOAT After[8]; for( INT g=1; g<NG; g++ ) After[g] = S->Groups(g).Clock;
	for( INT g=1; g<NG; g++ )
	{
		for( INT e=0; e<Ended.Num(); e++ ) if( Ended(e)==g ) { C3DEvent( A, TEXT("C3DAnimEnd"), C3DGroupName( S, g ), 1 ); if( A->bDeleteMe || C3DStateOf( A )!=S ) return 1; }
		if( !Was[g].Plays || !Was[g].Source || !A->Mesh ) continue;
		const FC3DVal& Infos = Was[g].Source->Root.F[C3DM_AnimInfo]; const FLOAT Len = Was[g].Source->Duration( Was[g].Anim );
		if( Was[g].Anim<0 || Was[g].Anim>=Infos.N || Len<=0.f ) continue;
		const FC3DVal& N = Infos.Recs[Was[g].Anim].F[C3DA_Name]; ANSICHAR Buf[64]; const INT n = Min( N.N, 63 ); appMemcpy( Buf, N.P, n ); Buf[n] = 0;
		const FMeshAnimSeq* Seq = A->Mesh->GetAnimSeq( FName( ANSI_TO_TCHAR(Buf), FNAME_Find ) ); if( !Seq ) continue;
		const FLOAT From = Was[g].Clock / Len, To = After[g] / Len;
		TArray<FName> Call;                              // the sequence's list can go with the mesh while the notifies run
		for( INT i=0; i<Seq->Notifys.Num(); i++ )
		{
			const FLOAT T = Seq->Notifys(i).Time;
			if( (From<T && T<=To) || (To<From && (T<=To || From<T)) ) Call.AddItem( Seq->Notifys(i).Function );
		}
		for( INT i=0; i<Call.Num(); i++ )
		{
			if( NativeLog()>1 ) fprintf( stderr, "DS9Anim: %s group %d %s notify %s\n", TCHAR_TO_ANSI(A->GetName()), g, Buf, TCHAR_TO_ANSI(*Call(i)) );
			DS9CallNotify( A, Call(i) ); if( A->bDeleteMe || C3DStateOf( A )!=S ) return 1;
		}
	}
	return 1;
}

// Attached things (weapons, belts, ...) whose holder is not drawn while they are: the original's renderer (DrawWorld 0x10b255f0)
// brings both up to date; here, from the level tick, the holder's pose is rebuilt and they are put in place.
static void DS9PlaceUnseenHolders( ULevel* Level )
{
	const FDS9StasisVars* V = StasisVars(); if( !V ) return;
	const FLOAT Now = Level->GetLevelInfo()->TimeSeconds;
	for( APawn* P = Level->GetLevelInfo()->PawnList; P; P = P->nextPawn )
	{
		if( P->bDeleteMe || !P->Mesh || Now - DS9_LRT(P)<0.2f ) continue;
		FC3DActorState** H = GC3DStates.Find( P ); FC3DActorState* S = H ? *H : NULL;
		if( !S || S->ActorName!=P->GetFName() || S->MeshObj!=P->Mesh || !S->Attached.Num() ) continue;
		UBOOL Seen = 0; for( INT i=0; i<S->Attached.Num(); i++ ) { AActor* O = S->Attached(i).Obj; if( O && !O->bDeleteMe && Now - DS9_LRT(O)<0.2f ) Seen = 1; }
		if( Seen && C3DCurrent( P ) ) { C3DFinish( S ); C3DPlaceAttached( S ); }
	}
}
typedef UBOOL (DS9_CC *FActorTickABI)( AActor* This DS9_EDX, FLOAT DeltaSeconds, ELevelTick TickType );
static FActorTickABI GActorTick = NULL;
static UBOOL DS9_CC DS9ActorTick( AActor* This DS9_EDXP, FLOAT DeltaSeconds, ELevelTick TickType )
{
	if( DS9StasisSkip( This ) ) return 1;
	const UBOOL Player = !DS9HeldOff() && This->IsA( APlayerPawn::StaticClass() );
	if( Player ) GDS9Held.Valid = 0;
	// (469e returns at once while an owner has yet to be ticked, and is called again: the animation waits too)
	const UBOOL Waits = This->Owner && This->XLevel && (INT)This->Owner->bTicked!=This->XLevel->Ticked && !This->Owner->bStatic;
	if( TickType==LEVELTICK_All && !Waits && DS9AnimTick( This, DeltaSeconds ) )
	{
		if( This->bDeleteMe ) return 1;
		GDS9AnimStash.A = This; GDS9AnimStash.AnimRate = This->AnimRate; GDS9AnimStash.TweenRate = This->TweenRate;
		This->AnimRate = This->TweenRate = 0.f;
	}
	UBOOL R = GActorTick( This DS9_EDXA, DeltaSeconds, TickType );
	DS9AnimRestore();
	const UBOOL HeldWas = Player && GDS9Held.Valid;
	if( Player && GDS9Held.Valid && !This->bDeleteMe )
	{
		AActor* W = ((APawn*)This)->Weapon;
		if( W && W==GDS9Held.Weapon && !W->bDeleteMe && W->Location==This->Location && GDS9Held.Location!=W->Location ) C3DFarMove( W, GDS9Held.Location );
		GDS9Held.Valid = 0;
	}
	static const char* WLog = getenv( "DS9_WEAPON_LOG" ); static FLOAT WNext = 0.f;      // DS9_WEAPON_LOG=1: the player's weapon twice a second
	const FDS9StasisVars* V = WLog ? StasisVars() : NULL;
	if( WLog && V && This->IsA( APlayerPawn::StaticClass() ) && This->Level && This->Level->TimeSeconds>=WNext && !This->bDeleteMe )
	{
		WNext = This->Level->TimeSeconds + 0.5f; AActor* W = ((APawn*)This)->Weapon;
		FC3DActorState** H = GC3DStates.Find( This ); FC3DActorState* S = H ? *H : NULL;
		fprintf( stderr, "DS9Weapon: %.2f held %d player %ls at %.0f %.0f %.0f attached %d", This->Level->TimeSeconds, HeldWas, This->GetName(), This->Location.X, This->Location.Y, This->Location.Z, S ? S->Attached.Num() : -1 );
		for( INT i=0; S && i<S->Attached.Num(); i++ ) fprintf( stderr, " [%ls]", S->Attached(i).Obj ? S->Attached(i).Obj->GetName() : TEXT("-") );
		if( W ) fprintf( stderr, " weapon %ls at %.1f %.1f %.1f hidden %d drawtype %d mesh %ls style %d owner %ls lrt %.2f scale %.2f c3d %d onlyowner %d ownernosee %d", W->GetName(), W->Location.X, W->Location.Y, W->Location.Z, W->bHidden, W->DrawType,
			W->Mesh ? W->Mesh->GetName() : TEXT("-"), W->Style, W->Owner ? W->Owner->GetName() : TEXT("-"), DS9_LRT(W), W->DrawScale, C3DStateOf( W )!=NULL, W->bOnlyOwnerSee, W->bOwnerNoSee );
		fprintf( stderr, " behindview %d viewtarget %ls\n", ((APlayerPawn*)This)->bBehindView, ((APlayerPawn*)This)->ViewTarget ? ((APlayerPawn*)This)->ViewTarget->GetName() : TEXT("-") );
	}
	return R;
}
__attribute__((constructor)) static void DS9StasisInit()
{
	void* Real = DS9Sym( "_ZN6AActor4TickEf10ELevelTick", "Engine.dll", "?Tick@AActor@@UAEHMW4ELevelTick@@@Z" );
	if( !Real ) { fprintf( stderr, "DS9Stasis: AActor::Tick not found\n" ); return; }
	INT Patched = DS9ReplaceInVTables( Real, (void*)DS9ActorTick );
	GActorTick = (FActorTickABI)Real;                    // only now: the scan covers this library's own data
	{
		void* Ev = DS9Sym( "_ZN6AActor12ProcessEventEP9UFunctionPvS2_", "Engine.dll", "?ProcessEvent@AActor@@UAEXPAVUFunction@@PAX1@Z" );
		void* St = DS9Sym( "_ZN6AActor12ProcessStateEf", "Engine.dll", "?ProcessState@AActor@@UAEXM@Z" );
		INT a = Ev ? DS9ReplaceInVTables( Ev, (void*)DS9ActorEvent ) : 0, b = St ? DS9ReplaceInVTables( St, (void*)DS9ActorState ) : 0;
		GActorEvent = (FActorEventABI)Ev; GActorState = (FActorStateABI)St;
		if( !a || !b || getenv( "DS9_NATIVE_LOG" ) ) fprintf( stderr, "DS9Stasis: AActor::ProcessEvent replaced in %d vtable slots, ProcessState in %d\n", a, b );
	}
	if( getenv( "DS9_NATIVE_LOG" ) ) fprintf( stderr, "DS9Stasis: AActor::Tick replaced in %d vtable slots\n", Patched );
}
