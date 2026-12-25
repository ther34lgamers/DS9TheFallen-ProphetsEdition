/*=============================================================================
	C3DRuntime.h: the per-actor animation state of the game's C3D meshes and the natives that
	drive it. Included by DS9Native.cpp after C3DEval.h, C3DDataOf and C3DDataByPath.

	Where each rule comes from (Engine.dll of the game; the state record layouts are in
	docs/FORMAT.md):
	  * animation groups: one record per C3DANIMGROUP of the mesh. C3DPlayAnim (0x104424bc)
	    stores animation, rate (default 1), tween time (default 0.2), InheritBone and its three
	    flags, sets the clock to 0 and the kind to 2 (tween, then play once); C3DTweenOutAnim
	    sets kind 6. The group tick (FUN_10495b70, from AActor::Tick, groups 1 and up):
	      kind 1 play once: clock += dt * rate; at the duration it stays there, the kind becomes
	             0 and the end callback raises the script event C3DAnimEnd(group name);
	      kind 3 loop: the clock wraps (fmod);
	      kinds 2, 4, 5, 6 tween: elapsed += dt; when it reaches the tween time 2 -> 1, 4 -> 3,
	             5 -> 0, and 6 resets the group (no animation: its bones follow group 0);
	    a group in kind 0 keeps its animation and clock (it holds the last pose).
	  * group 0 of a player pawn and the only animation of every other actor come from the
	    actor's AnimSequence / AnimFrame (C3DGetAnimState, 0x10301b27): time = AnimFrame x the
	    animation's length; while AnimFrame < 0 (the engine's TweenAnim) the pose tweens towards
	    TweenAnimFrame over 1 / (frames x TweenRate), frames = (int)(length x 30 + 0.5), once the
	    actor has been drawn (GetFrame sets that flag, 0x1032c532); before that it shows
	    TweenAnimFrame directly. Only ACTVE_PlayerPawn is animated by groups 1 and up.
	  * C3DIsAnimating: kind != 0. C3DFinishAnim: a loop becomes play-once (3 -> 1, 4 -> 2);
	    if the kind is not 0 the script waits (latent action 400, polled each tick) until it is.
	  * C3DUpdateAnimationState(A): rebuilds A's pose once per level time (0x10302a68).
	  * the update order (C3DGetActorAnimState): pose from the groups, the script event
	    UpdateHeadAnimation for pawns that are not players, IK, attached actors.
	The pose arithmetic is C3DEval.h, exact against the original in the emulator.

	The engine has no hook here for AActor::Tick, so group clocks advance by the level time
	that passed since the actor's last update, when something needs the pose (a native, or
	the renderer's GetFrame). C3DAnimEnd is raised from there.
=============================================================================*/

enum { C3DK_Idle = 0, C3DK_Play = 1, C3DK_TweenPlay = 2, C3DK_Loop = 3, C3DK_TweenLoop = 4, C3DK_Tween = 5, C3DK_TweenOut = 6 };

struct FC3DGroupState
{
	INT Kind; UC3DData* Source; INT Anim; FLOAT Clock, Rate, TweenTime, Elapsed;
	TArray<DOUBLE> FromQ, FromP;                 // per bone: the keys the tween starts from
	INT InheritBone; UBOOL ClearYaw, ClearPitch, ClearRoll; FLOAT InheritWeight;
	FC3DGroupState() : Kind(0), Source(NULL), Anim(-1), Clock(0), Rate(1), TweenTime(1), Elapsed(0), InheritBone(-1), ClearYaw(0), ClearPitch(0), ClearRoll(0), InheritWeight(0) {}
};
struct FC3DIkTarget { UBOOL Set, Orientation, FromBase, Relative; AActor* Target; FVector Pos; FRotator Rot; FLOAT Blend; };
struct FC3DAttached { AActor* Obj; INT ObjPt, ThisPt; };
// A facial channel: its target (Anim, Time, Weight), the pose it tweens from (From*, over TweenTime from TweenStart, level
// time) and a tween waiting for the next tick (Next*, native 449).
struct FC3DSkinChannel
{
	FName Tag; INT Anim; FLOAT Time, Weight;
	INT FromAnim; FLOAT FromTime, FromWeight; DOUBLE TweenStart; FLOAT TweenTime;
	UBOOL HasNext; INT NextAnim; FLOAT NextTime, NextWeight, NextTween; DOUBLE QueuedAt;
};
// Starts a tween to (Anim, Time, Weight) at Now from the channel's current target.
static void C3DSkinTween( FC3DSkinChannel& C, INT Anim, FLOAT Time, FLOAT Weight, FLOAT Tween, DOUBLE Now )
{
	C.FromAnim = C.Anim; C.FromTime = C.Time; C.FromWeight = C.Weight;
	C.Anim = Anim; C.Time = Time; C.Weight = Weight; C.TweenStart = Now; C.TweenTime = Max( Tween, 0.f );
}
static UBOOL C3DSkinTweening( const FC3DSkinChannel& C, DOUBLE Now ) { return C.TweenTime>0.f && Now<C.TweenStart + C.TweenTime; }
// The queued tween takes over at the next tick, whatever is running: it starts from the running tween's target (0x10495b70).
static void C3DSkinStep( FC3DSkinChannel& C, DOUBLE Now )
{
	if( !C.HasNext || Now<=C.QueuedAt ) return;
	C.HasNext = 0;
	C3DSkinTween( C, C.NextAnim, C.NextTime, C.NextWeight, C.NextTween, C.QueuedAt );
}

struct FC3DActorState
{
	AActor* Actor; FName ActorName; UObject* MeshObj; UC3DData* Mesh;
	FC3DPoseState Pose; TArray<DOUBLE> Verts; UBOOL MeshMode;          // MeshMode: Verts hold a vertex animation, Pose is not used
	DOUBLE PoseTime, LastTick; UBOOL Drawn, Skinned, IkPending;                // IkPending: a player's IK waits for the drawing (C3DFinish)
	DOUBLE BoxTime, BoxLo[3], BoxHi[3], BoxWas[6];                                // the posed vertices' bounds (C3D axes) at BoxTime (C3DRenderBox)
	TArray<FC3DGroupState> Groups;
	FName Seq0; FLOAT Elapsed0, TweenTime0; TArray<DOUBLE> FromQ0, FromP0, FromV; UBOOL Tween0, FromMesh, TweenVerts;      // FromV: the vertices a tween starts from when a vertex animation is on one of its ends
	FC3DIkTarget Ik[16]; TArray<FC3DAttached> Attached; TArray<FC3DSkinChannel> Skin;
	FC3DActorState() : Actor(NULL), MeshObj(NULL), Mesh(NULL), MeshMode(0), PoseTime(-1), LastTick(-1), Drawn(0), Skinned(0), IkPending(0), BoxTime(-1), Seq0(NAME_None), Elapsed0(0), TweenTime0(0), FromMesh(0), TweenVerts(0), Tween0(0) { appMemzero( Ik, sizeof Ik ); }
};

static TMap<TDS9Key<AActor>,FC3DActorState*> GC3DStates;
static UClass* GPlayerPawnClass = NULL;
static UBOOL C3DIsPlayerPawn( AActor* A )
{
	if( !GPlayerPawnClass ) GPlayerPawnClass = FindObject<UClass>( ANY_PACKAGE, TEXT("CTVE_PlayerPawn") );
	return GPlayerPawnClass && A->IsA( GPlayerPawnClass );
}
static DOUBLE C3DNow( AActor* A ) { return A->Level ? (DOUBLE)A->Level->TimeSeconds : 0.0; }

// The state of an actor with a C3D mesh (created on first use; recreated when the actor or its mesh changed). NULL otherwise.
static FC3DActorState* C3DStateOf( AActor* A )
{
	if( !A || !A->Mesh ) return NULL;
	UC3DData* D = C3DDataOf( A->Mesh );
	FC3DActorState** Have = GC3DStates.Find( A ); FC3DActorState* S = Have ? *Have : NULL;
	if( S && S->ActorName==A->GetFName() && S->MeshObj==A->Mesh && S->Mesh==D )
	{
		if( S->LastTick>C3DNow( A ) + 1.0 && NativeLog() ) fprintf( stderr, "C3D: %s has a state ticked at %.2f, later than now (%.2f): an older level's?\n", TCHAR_TO_ANSI(A->GetName()), S->LastTick, C3DNow( A ) );
		return S;
	}
	if( !D || !D->Parse() || D->NumVerts<=0 ) { if( S ) { delete S; GC3DStates.Remove( A ); } return NULL; }
	if( !S ) { S = new FC3DActorState; GC3DStates.Set( A, S ); }
	else { FC3DActorState* Fresh = new FC3DActorState; delete S; S = Fresh; GC3DStates.Set( A, S ); }
	S->Actor = A; S->ActorName = A->GetFName(); S->MeshObj = A->Mesh; S->Mesh = D;
	S->Pose.Init( D ); S->Verts.Add( 3*D->NumVerts );
	S->Groups.AddZeroed( Max( D->Root.F[C3DM_AnimGroups].N, 1 ) );
	for( INT g=0; g<S->Groups.Num(); g++ ) { FC3DGroupState Fresh; S->Groups(g) = Fresh; }
	return S;
}

// Animation states are keyed by the actor's address and kept while its name and mesh stay; an older actor's state must go before
// a newer one can take that address with the same name and mesh. Opening the map that is loaded (a new game from the menu, a
// restart) rebuilds its objects in place: every actor keeps its address and name, and without this the reloaded M01_KiraL1A
// began with 7 actors (fanatics, a monk, a nun) in the old level's pose, clocks and attached weapons (2026-12-07).
static INT C3DForget( AActor* A )
{
	FC3DActorState** H = GC3DStates.Find( A ); if( !H ) return 0;
	delete *H; GC3DStates.Remove( A ); return 1;
}
// A level goes (ULevel::Destroy: unloaded, or rebuilt in place): the states of its actors and ghosts (DS9Ghosts.h).
static void C3DForgetLevel( ULevel* L, const TArray<AActor*>* Ghosts )
{
	INT n = 0;
	for( INT i=0; i<L->Actors.Num(); i++ ) if( L->Actors(i) ) n += C3DForget( L->Actors(i) );
	for( INT i=0; Ghosts && i<Ghosts->Num(); i++ ) if( (*Ghosts)(i) ) n += C3DForget( (*Ghosts)(i) );
	if( NativeLog() ) debugf( TEXT("C3D: %s goes: %d animation states dropped, %d kept"), L->GetPathName(), n, GC3DStates.Num() );
}
// After each garbage collection, before a new actor can take a freed address: the states of the actors it freed (destroyed in play).
static void C3DForgetFreed()
{
	TMap<TDS9Key<AActor>,INT> Live; for( TObjectIterator<AActor> It; It; ++It ) Live.Set( *It, 1 );
	TArray<AActor*> Gone; for( TMap<TDS9Key<AActor>,FC3DActorState*>::TIterator It(GC3DStates); It; ++It ) if( !Live.Find( It.Key() ) ) Gone.AddItem( It.Key() );
	for( INT i=0; i<Gone.Num(); i++ ) C3DForget( Gone(i) );
	if( Gone.Num() && NativeLog() ) debugf( TEXT("C3D: %d animation states of freed actors dropped, %d kept"), Gone.Num(), GC3DStates.Num() );
}

static FLOAT C3DTweenAnimFrame( AActor* A )          // the game's Actor.TweenAnimFrame (a variable 469e does not have)
{
	static UFloatProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) P = FindField<UFloatProperty>( AActor::StaticClass(), TEXT("TweenAnimFrame") );
	return P ? *(FLOAT*)((BYTE*)A + P->Offset) : 0.f;
}
static void C3DClearTweenFrame( AActor* A )
{
	static UFloatProperty* P = NULL; static UBOOL Tried = 0;
	if( !Tried++ ) P = FindField<UFloatProperty>( AActor::StaticClass(), TEXT("TweenAnimFrame") );
	if( P ) *(FLOAT*)((BYTE*)A + P->Offset) = 0.f;
}
static void C3DEvent( AActor* A, const TCHAR* Event, FName Arg, UBOOL HasArg )
{
	UFunction* F = A->FindFunction( FName( Event ) ); if( !F ) return;
	struct { FName N; BYTE Pad[16]; } Parms; appMemzero( &Parms, sizeof Parms ); Parms.N = Arg;
	A->ProcessEvent( F, HasArg ? (void*)&Parms : NULL );
}
static FName C3DGroupName( FC3DActorState* S, INT g )
{
	const FC3DVal& N = S->Mesh->Root.F[C3DM_AnimGroups].Recs[g].F[0]; ANSICHAR Buf[64]; INT n = Min( N.N, 63 ); appMemcpy( Buf, N.P, n ); Buf[n] = 0;
	return FName( ANSI_TO_TCHAR(Buf) );
}
static INT C3DFindGroup( FC3DActorState* S, FName Name )
{
	const FC3DVal& L = S->Mesh->Root.F[C3DM_AnimGroups]; ANSICHAR Buf[64]; INT n = 0;
	for( const TCHAR* C=*Name; *C && n<63; C++ ) Buf[n++] = (ANSICHAR)*C; Buf[n] = 0;
	for( INT i=0; i<L.N; i++ ) if( C3DNameIs( L.Recs[i].F[0], Buf ) ) return i;
	return -1;
}
static void C3DAnsi( FName N, ANSICHAR* Out, INT Size ) { INT n = 0; for( const TCHAR* C=*N; *C && n<Size-1; C++ ) Out[n++] = (ANSICHAR)*C; Out[n] = 0; }

// Advance groups 1 and up by Dt seconds (FUN_10495b70); returns the groups whose play-once animation ended.
static void C3DTickGroups( FC3DActorState* S, FLOAT Dt, TArray<INT>& Ended )
{
	for( INT g=1; g<S->Groups.Num(); g++ )
	{
		FC3DGroupState& G = S->Groups(g);
		if( G.Kind==C3DK_Play || G.Kind==C3DK_Loop )
		{
			FLOAT Len = G.Source ? G.Source->Duration( G.Anim ) : 0.f; G.Clock += Dt * G.Rate;
			if( G.Clock>=Len )
			{
				if( G.Kind==C3DK_Play ) { G.Clock = Len; G.Kind = C3DK_Idle; Ended.AddItem( g ); }
				else G.Clock = Len>0.f ? appFmod( G.Clock, Len ) : 0.f;
			}
		}
		else if( G.Kind>=C3DK_TweenPlay && G.Kind!=C3DK_Loop )
		{
			G.Elapsed += Dt;
			if( G.Elapsed>=G.TweenTime )
			{
				G.Elapsed = 0;
				if( G.Kind==C3DK_TweenPlay ) G.Kind = C3DK_Play;
				else if( G.Kind==C3DK_TweenLoop ) G.Kind = C3DK_Loop;
				else if( G.Kind==C3DK_Tween ) G.Kind = C3DK_Idle;
				else { FC3DGroupState Reset; G = Reset; }                 // tween out finished: the group is free again
			}
		}
	}
}

// IK, in the order of the chain list (C3DApplyIK, 0x1030253b), on the pose as it stands.
static void C3DApplyIk( FC3DActorState* S )
{
	AActor* A = S->Actor; if( S->MeshMode ) return;
	{
		UC3DData* Owner = C3DChainOwner( S->Mesh );
		if( Owner )
		{
			FC3DActor Ac; for( INT i=0; i<3; i++ ) { Ac.Location[i] = (&A->Location.X)[i]; Ac.PrePivot[i] = (&A->PrePivot.X)[i]; } Ac.DrawScale = A->DrawScale;
			Ac.Rotation[0] = A->Rotation.Pitch; Ac.Rotation[1] = A->Rotation.Yaw; Ac.Rotation[2] = A->Rotation.Roll;
			const FC3DVal& Chains = Owner->Root.F[C3DM_IkChains];
			for( INT c=0; c<Chains.N && c<16; c++ )
			{
				FC3DIkTarget& T = S->Ik[c]; if( !T.Set ) continue;
				if( T.Orientation )
				{
					INT R[3] = { T.Rot.Pitch, T.Rot.Yaw, T.Rot.Roll }, TR[3] = { 0, 0, 0 };
					static INT IkLog = -1; if( IkLog<0 ) IkLog = getenv( "DS9_IK_LOG" ) ? 1 : 0;     // DS9_IK_LOG=1: the orientation targets, twice a second
					if( IkLog ) { static DOUBLE Last[16]; DOUBLE Now = C3DNow( A ); if( Now<Last[c] || Now>=Last[c]+0.5 ) { Last[c] = Now;
						fprintf( stderr, "DS9Ik: %.2f %s chain %d target %d %d %d (yaw - actor's %d) blend %.2f relative %d\n", (FLOAT)Now, TCHAR_TO_ANSI(A->GetName()), c, R[0], R[1], R[2], (INT)(SWORD)(R[1] - A->Rotation.Yaw), T.Blend, T.Relative ); } }
					if( T.Relative && T.Target ) { TR[0] = T.Target->Rotation.Pitch; TR[1] = T.Target->Rotation.Yaw; TR[2] = T.Target->Rotation.Roll; }
					S->Pose.IkOrientation( Chains.Recs[c], R, T.Blend, Ac.Rotation, T.Relative ? TR : NULL );
				}
				else
				{
					DOUBLE W[3] = { T.Pos.X, T.Pos.Y, T.Pos.Z }, C[3];
					if( T.Relative && T.Target )
					{
						DOUBLE R[9], O[3] = { T.Pos.X, T.Pos.Y, T.Pos.Z }, V[3];
						C3DRotatorMatrix( T.Target->Rotation.Pitch, T.Target->Rotation.Yaw, T.Target->Rotation.Roll, 1, R ); C3DVec3( R, O, V );
						W[0] = T.Target->Location.X + V[0]; W[1] = T.Target->Location.Y + V[1]; W[2] = T.Target->Location.Z + V[2];
					}
					C3DWorldToC3D( W, Ac, C ); S->Pose.IkPosition( Owner, Chains.Recs[c], C, T.Blend, T.FromBase );
				}
			}
		}
	}
}
// The original applies IK in C3DGetActorAnimState (0x10326b70), which the renderer calls. A player pawn's script update
// (execC3DUpdateAnimationState 0x10302a68 -> C3DGetAnimState) only rebuilds the pose from the groups: the bone overrides and
// the joint queries of UpdatePlayerIK see the animation, never the IK of the frame before, and the targets set there are
// applied when the pawn is drawn. Applying IK in the script's update fed the feet's orientation IK back into
// CTV_Player.CalcFootZ (FootRot = the joint's rotation + a correction, component-wise): the feet turned a little more every
// frame. DS9_IK_EARLY=1: the former order.
static UBOOL C3DIkEarly() { static INT V = -1; if( V<0 ) V = getenv( "DS9_IK_EARLY" ) ? 1 : 0; return V; }
static UBOOL C3DFinish( FC3DActorState* S )
{
	if( !S->IkPending ) return 0;
	S->IkPending = 0; C3DApplyIk( S ); S->Skinned = 0; return 1;
}
static void C3DBlendVerts( FC3DActorState* S )
{
	if( !S->TweenVerts ) return;
	const DOUBLE W = Clamp( S->Elapsed0 / S->TweenTime0, 0.f, 1.f ); if( W>=1.0 ) return;
	DOUBLE* V = &S->Verts(0); const DOUBLE* F = &S->FromV(0); for( INT i=0, n=S->Verts.Num(); i<n; i++ ) V[i] = F[i] + (V[i] - F[i]) * W;
}
// Rebuild the actor's pose for the current level time (C3DGetActorAnimState / C3DGetAnimState). Events (C3DAnimEnd,
// UpdateHeadAnimation) are raised at the end.
static void C3DUpdate( FC3DActorState* S, UBOOL RaiseEvents=1 )
{
	AActor* A = S->Actor; DOUBLE Now = C3DNow( A ); UBOOL Player = C3DIsPlayerPawn( A );
	TArray<INT> Ended; S->IkPending = 0;
	if( S->LastTick>=0 && Now>S->LastTick && Player ) C3DTickGroups( S, (FLOAT)(Now - S->LastTick), Ended );
	FLOAT Dt0 = S->LastTick>=0 && Now>S->LastTick ? (FLOAT)(Now - S->LastTick) : 0.f; S->LastTick = Now;

	// group 0 from AnimSequence / AnimFrame
	ANSICHAR Seq[64]; C3DAnsi( A->AnimSequence, Seq, sizeof Seq ); UC3DData* Src0 = NULL; FLOAT Len0 = 0;
	INT Anim0 = A->AnimSequence!=NAME_None ? C3DFindAnim( S->Mesh, Seq, Src0, &Len0 ) : -1;
	if( Anim0<0 ) { Src0 = S->Mesh; Anim0 = (S->Mesh->VertexKeys( 0 ) || S->Mesh->Bones(0).Rec->F[C3DB_Anims].N) ? 0 : -1; Len0 = 0; }
	DOUBLE Time0 = (DOUBLE)Max( A->AnimFrame, 0.f ) * Len0;
	if( NativeLog()>2 && A->AnimSequence!=S->Seq0 )
		fprintf( stderr, "DS9Anim: %s plays %s: AnimRate %.3f, C3D length %.3f s (rate x length %.3f), AnimLast %.3f\n", TCHAR_TO_ANSI(A->GetName()), Seq, A->AnimRate, Len0, A->AnimRate * Len0, A->AnimLast );
	UBOOL SeqChanged = A->AnimSequence!=S->Seq0; S->Seq0 = A->AnimSequence;
	static INT NoTween = -1; if( NoTween<0 ) NoTween = getenv( "DS9_NO_TWEEN" ) ? 1 : 0;      // experiment
	if( A->AnimFrame<0.f && !NoTween )
	{
		Time0 = (DOUBLE)C3DTweenAnimFrame( A ) * Len0;
		if( S->Drawn )
		{
			INT Frames = Max( (INT)(Len0*30.f + 0.5f), 1 ); FLOAT Rate = Max( A->TweenRate, 0.0001f );
			if( SeqChanged || !S->Tween0 )
			{
				S->FromMesh = S->MeshMode; S->FromV.Empty(); if( S->MeshMode || S->Skinned ) S->FromV = S->Verts;
				S->FromQ0 = S->Pose.Q; S->FromP0 = S->Pose.P; S->Tween0 = 1;
				static const char* W = getenv( "DS9_ANIM_WATCH" );
				if( W && strstr( TCHAR_TO_ANSI(A->GetName()), W ) )
				{
					INT Ident = 0, NB = S->FromQ0.Num()/4; for( INT b=0; b<NB; b++ ) if( Abs( S->FromQ0(4*b+3) )>0.9999 ) Ident++;
					fprintf( stderr, "DS9AnimWatch-tween: %s from %d bones (%d identity), pose time %.3f, now %.3f, to %s\n", TCHAR_TO_ANSI(A->GetName()), NB, Ident, S->PoseTime, (FLOAT)Now, Seq );
				}
			}
			S->TweenTime0 = 1.f / (Frames * Rate); S->Elapsed0 = (Frames * A->AnimFrame + 1.f) / (Frames * Rate);
		}
	}
	else S->Tween0 = 0;
	static const char* Watch = getenv( "DS9_ANIM_WATCH" );       // DS9_ANIM_WATCH=<part of an actor name>: its group-0 state at every update
	if( Watch && strstr( TCHAR_TO_ANSI(A->GetName()), Watch ) )
	{	// (one block: from session 20 until 2026-11-28 only the wall clock line was conditional, so every animated actor was
		// logged at every update on every platform, a few hundred formatted lines a second)
		fprintf( stderr, "DS9AnimWall: %.3f\n", DS9WallSeconds() );
		fprintf( stderr, "DS9AnimWatch: %.3f %s %s frame %.4f rate %.4f tweenrate %.4f tween %d weight %.3f drawn %d len %.3f at %.0f %.0f %.0f speed %.0f physics %d state %s\n", (FLOAT)Now, TCHAR_TO_ANSI(A->GetName()), Seq, A->AnimFrame, A->AnimRate, A->TweenRate,
			S->Tween0, S->Tween0 && S->TweenTime0>0 ? S->Elapsed0 / S->TweenTime0 : -1.f, S->Drawn, Len0, A->Location.X, A->Location.Y, A->Location.Z, A->Velocity.Size(), A->Physics,
			A->GetStateFrame() && A->GetStateFrame()->StateNode ? TCHAR_TO_ANSI(A->GetStateFrame()->StateNode->GetName()) : "-" );
	}

	// mesh (vertex) animation: the animation's own vertex keys
	S->MeshMode = Src0==S->Mesh && S->Mesh->VertexKeys( Anim0 );
	// a tween from or to a vertex animation blends the vertices (C3DGetFrame 0x1032b5a0)
	S->TweenVerts = S->Tween0 && S->TweenTime0>0.f && (S->FromMesh || S->MeshMode) && S->FromV.Num()==S->Verts.Num();
	if( S->MeshMode ) { C3DVertexAnim( S->Mesh, Anim0, Time0, &S->Verts(0) ); C3DBlendVerts( S ); }
	else
	{
		FC3DGroupPose GP[8]; appMemzero( GP, sizeof GP ); INT NG = Min( S->Groups.Num(), 8 );
		GP[0].Set = 1; GP[0].Source = Src0; GP[0].Anim = Anim0; GP[0].Time = Time0;
		if( S->Tween0 && !S->TweenVerts && S->FromQ0.Num()==4*S->Pose.NB ) { GP[0].Tween = 1; GP[0].Weight = Clamp( S->Elapsed0 / S->TweenTime0, 0.f, 1.f ); GP[0].FromQ = &S->FromQ0(0); GP[0].FromP = &S->FromP0(0); }
		for( INT g=1; g<NG && Player; g++ )
		{
			FC3DGroupState& G = S->Groups(g); if( G.Anim<0 || !G.Source ) continue;
			FC3DGroupPose& P = GP[g]; P.Set = 1; P.Source = G.Source; P.Anim = G.Anim; P.Time = G.Clock;
			UBOOL Tw = G.Kind==C3DK_TweenPlay || G.Kind==C3DK_TweenLoop || G.Kind==C3DK_Tween || G.Kind==C3DK_TweenOut;
			if( Tw && G.FromQ.Num()==4*S->Pose.NB )
			{
				P.Tween = 1; P.Weight = Clamp( G.Elapsed / Max( G.TweenTime, 0.0001f ), 0.f, 1.f ); P.FromQ = &G.FromQ(0); P.FromP = &G.FromP(0);
				if( G.Kind==C3DK_TweenOut ) { P.Source = GP[0].Source; P.Anim = GP[0].Anim; P.Time = GP[0].Time; }     // towards group 0's pose
			}
		}
		S->Pose.BuildGroups( GP, NG );
		// InheritBone: blended in by a weight that follows the tween as updates see it (FUN_104974b0)
		for( INT g=1; g<NG && Player; g++ )
		{
			FC3DGroupState& G = S->Groups(g); if( G.InheritBone<0 || G.Anim<0 ) continue;
			FLOAT Prog = Clamp( G.Elapsed / Max( G.TweenTime, 0.0001f ), 0.f, 1.f );
			if( G.Kind==C3DK_TweenPlay || G.Kind==C3DK_TweenLoop || G.Kind==C3DK_Tween ) G.InheritWeight = Prog;
			else if( G.Kind==C3DK_TweenOut ) G.InheritWeight = 1.f - Prog;
			if( G.InheritWeight!=0.f ) S->Pose.InheritBone( G.InheritBone, G.ClearYaw, G.ClearPitch, G.ClearRoll, G.InheritWeight );
		}
		if( Player && !C3DIkEarly() ) S->IkPending = 1; else C3DApplyIk( S );
	}
	S->PoseTime = Now; S->Skinned = 0;
	if( RaiseEvents )
	{
		for( INT i=0; i<Ended.Num(); i++ ) C3DEvent( A, TEXT("C3DAnimEnd"), C3DGroupName( S, Ended(i) ), 1 );
		if( !Player && A->IsA( APawn::StaticClass() ) && !S->MeshMode && !(A->Level && A->Level->Pauser.Len()) ) C3DEvent( A, TEXT("UpdateHeadAnimation"), NAME_None, 0 );
	}
}

static FC3DActorState* C3DCurrent( AActor* A )          // the actor's state, its pose rebuilt if the level time moved on
{
	FC3DActorState* S = C3DStateOf( A ); if( !S ) return NULL;
	if( S->PoseTime!=C3DNow( A ) ) C3DUpdate( S );
	return S;
}
static const DOUBLE* C3DSkinned( FC3DActorState* S )   // the posed vertices (C3D axes), facial animation on top
{
	if( !S->Skinned )
	{
		if( !S->MeshMode ) { S->Pose.Skin( &S->Verts(0) ); C3DBlendVerts( S ); }
		for( INT i=0; i<S->Skin.Num(); i++ )
		{
			FC3DSkinChannel& C = S->Skin(i); C3DSkinStep( C, S->PoseTime );
			FLOAT A = C3DSkinTweening( C, S->PoseTime ) ? (FLOAT)Clamp( (S->PoseTime - C.TweenStart) / C.TweenTime, 0.0, 1.0 ) : 1.f;
			if( A<1.f && C.FromAnim>=0 ) S->Pose.SkinAnim( &S->Verts(0), C.FromAnim, C.FromTime, C.FromWeight );
			if( C.Anim>=0 ) S->Pose.SkinAnim( &S->Verts(0), C.Anim, C.Time, C.Weight * A );
		}
		S->Skinned = 1;
	}
	return &S->Verts(0);
}
static void C3DActorOf( AActor* A, FC3DActor& Ac )
{
	for( INT i=0; i<3; i++ ) { Ac.Location[i] = (&A->Location.X)[i]; Ac.PrePivot[i] = (&A->PrePivot.X)[i]; }
	Ac.DrawScale = A->DrawScale; Ac.Rotation[0] = A->Rotation.Pitch; Ac.Rotation[1] = A->Rotation.Yaw; Ac.Rotation[2] = A->Rotation.Roll;
}
static UBOOL C3DFarMove( AActor* A, const FVector& Dest )    // XLevel->FarMoveActor( A, Dest ), with the engine's FVector convention
{
	if( !A->XLevel ) return 0;
	typedef UBOOL (ULevel::*FMember)( AActor*, FVector, UBOOL, UBOOL );
	typedef UBOOL (*FReal)( ULevel*, AActor*, FVector*, UBOOL, UBOOL );
	FMember M = &ULevel::FarMoveActor; FVector Copy = Dest;
#if DS9_WIN
	return (A->XLevel->*M)( A, Copy, 0, 1 );
#else
	return ((FReal)(*(void***)A->XLevel)[VSLOT(M)])( A->XLevel, A, &Copy, 0, 1 );
#endif
}
// Where the game put a player's held weapon during the player's tick (the weapon IK's SetLocation, a C3D attachment such as
// the batleth's). 469e's AActor::Tick then moves a player's Weapon to the pawn's Location after UpdateEyeHeight (the
// original's does not); DS9ActorTick (DS9Stasis.h) puts it back here.
struct FDS9HeldPlace { AActor* Weapon; FVector Location; UBOOL Valid; };
static FDS9HeldPlace GDS9Held;
static void DS9NoteHeldPlacement( AActor* A )
{
	AActor* O = A ? A->Owner : NULL;
	if( O && O->IsA( APlayerPawn::StaticClass() ) && ((APawn*)O)->Weapon==A ) { GDS9Held.Weapon = A; GDS9Held.Location = A->Location; GDS9Held.Valid = 1; }
}

// Attached actors follow the holder (C3DGetAttachmentsState): Rotation written, the actor moved with FarMoveActor.
static void C3DPlaceAttached( FC3DActorState* S )
{
	for( INT i=S->Attached.Num()-1; i>=0; i-- )
	{
		FC3DAttached& At = S->Attached(i); AActor* O = At.Obj;
		if( !O || O->bDeleteMe ) { S->Attached.Remove( i ); continue; }
		FC3DActorState* T = C3DStateOf( O ); if( !T ) continue;
		if( T->PoseTime<0 ) C3DUpdate( T, 0 );
		FC3DActor Holder; C3DActorOf( S->Actor, Holder ); DOUBLE L[3]; INT R[3];
		C3DAttachPlacement( S->Pose.AttachFrame( C3DSkinned( S ), At.ObjPt ), Holder, T->Pose.AttachFrame( C3DSkinned( T ), At.ThisPt ), L, R );
		O->Rotation = FRotator( R[0], R[1], R[2] ); C3DFarMove( O, FVector( L[0], L[1], L[2] ) );
		DS9NoteHeldPlacement( O );
	}
}

/*-----------------------------------------------------------------------------
	The natives.
-----------------------------------------------------------------------------*/

static FC3DActorState* C3DGroupCall( AActor* A, FName Group, INT& g )
{
	FC3DActorState* S = C3DStateOf( A ); g = S ? C3DFindGroup( S, Group ) : -1;
	if( S && S->PoseTime<0 ) C3DUpdate( S, 0 );
	if( S && g<0 && NativeLog() ) fprintf( stderr, "DS9Native: %s has no animation group %s\n", TCHAR_TO_ANSI(A->GetName()), TCHAR_TO_ANSI(*Group) );
	return g>=0 ? S : NULL;
}
// A group starts (C3DPlayAnim, C3DLoopAnim, C3DTweenAnim): it tweens from the bones' current keys.
static void C3DStartGroup( FC3DActorState* S, INT g, FName Sequence, INT Kind, FLOAT Rate, FLOAT TweenTime, FName Inherit, UBOOL Cy, UBOOL Cp, UBOOL Cr )
{
	ANSICHAR Seq[64]; C3DAnsi( Sequence, Seq, sizeof Seq ); UC3DData* Src = NULL; INT Anim = C3DFindAnim( S->Mesh, Seq, Src, NULL );
	if( Anim<0 ) { if( NativeLog() ) fprintf( stderr, "DS9Native: %s: no animation %s\n", TCHAR_TO_ANSI(S->Actor->GetName()), Seq ); return; }
	FC3DGroupState& G = S->Groups(g); G.Source = Src; G.Anim = Anim; G.Clock = 0; G.Elapsed = 0; G.Kind = Kind; G.Rate = Rate; G.TweenTime = TweenTime;
	G.FromQ = S->Pose.Q; G.FromP = S->Pose.P;
	if( Inherit!=NAME_None )
	{
		ANSICHAR B[64]; C3DAnsi( Inherit, B, sizeof B ); G.InheritBone = S->Mesh->BoneIndex( B );
		G.ClearYaw = Cy; G.ClearPitch = Cp; G.ClearRoll = Cr;
	}
}

static INT GC3DFinishGroup = -1;
static void C3DActorInit( AActor* A )
{
	if( !C3DStateOf( A ) || A->MultiSkins[0] ) return;
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_SKINS" ) ? 1 : 0; if( Off ) return;
	for( INT i=0; i<A->Mesh->Textures.Num() && i<8; i++ ) A->MultiSkins[i] = A->Mesh->Textures(i);
}
struct FDS9C3DNatives : public UObject
{
	AActor* Me() { return (AActor*)this; }
	// native(426) C3DPlayAnim( name AnimGroup, name Sequence, bool Boned, optional float Rate, optional float TweenTime,
	//                          optional name InheritBone, optional bool ClearYaw, ClearPitch, ClearRoll )
	void execC3DPlayAnim( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Group); P_GET_NAME(Sequence); P_GET_UBOOL(Boned); P_GET_FLOAT_OPTX(Rate,1.f); P_GET_FLOAT_OPTX(TweenTime,0.2f);
		P_GET_NAME_OPTX(Inherit,NAME_None); P_GET_UBOOL_OPTX(Cy,0); P_GET_UBOOL_OPTX(Cp,0); P_GET_UBOOL_OPTX(Cr,0); P_FINISH;
		INT g; FC3DActorState* S = C3DGroupCall( Me(), Group, g ); if( S ) C3DStartGroup( S, g, Sequence, C3DK_TweenPlay, Rate, TweenTime, Inherit, Cy, Cp, Cr );
	}
	// native(427) C3DLoopAnim( name AnimGroup, name Sequence, bool Boned, optional float Rate, optional float TweenTime,
	//                          optional float MinRate, optional name InheritBone, optional bool ClearYaw, ClearPitch, ClearRoll )
	void execC3DLoopAnim( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Group); P_GET_NAME(Sequence); P_GET_UBOOL(Boned); P_GET_FLOAT_OPTX(Rate,1.f); P_GET_FLOAT_OPTX(TweenTime,0.2f); P_GET_FLOAT_OPTX(MinRate,0.f);
		P_GET_NAME_OPTX(Inherit,NAME_None); P_GET_UBOOL_OPTX(Cy,0); P_GET_UBOOL_OPTX(Cp,0); P_GET_UBOOL_OPTX(Cr,0); P_FINISH;
		INT g; FC3DActorState* S = C3DGroupCall( Me(), Group, g ); if( S ) C3DStartGroup( S, g, Sequence, C3DK_TweenLoop, Rate, TweenTime, Inherit, Cy, Cp, Cr );
	}
	// native(428) C3DTweenAnim( name AnimGroup, name Sequence, bool Boned, float Time, optional name InheritBone, ... )
	void execC3DTweenAnim( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Group); P_GET_NAME(Sequence); P_GET_UBOOL(Boned); P_GET_FLOAT(Time);
		P_GET_NAME_OPTX(Inherit,NAME_None); P_GET_UBOOL_OPTX(Cy,0); P_GET_UBOOL_OPTX(Cp,0); P_GET_UBOOL_OPTX(Cr,0); P_FINISH;
		INT g; FC3DActorState* S = C3DGroupCall( Me(), Group, g ); if( S ) C3DStartGroup( S, g, Sequence, C3DK_Tween, 1.f, Time, Inherit, Cy, Cp, Cr );
	}
	// native(461) C3DTweenOutAnim( name AnimGroup, float Time ): kind 6, from the group's current pose back to group 0
	void execC3DTweenOutAnim( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Group); P_GET_FLOAT(Time); P_FINISH;
		INT g; FC3DActorState* S = C3DGroupCall( Me(), Group, g );
		if( S && g>0 ) { FC3DGroupState& G = S->Groups(g); G.Kind = C3DK_TweenOut; G.Elapsed = 0; G.TweenTime = Time; G.FromQ = S->Pose.Q; G.FromP = S->Pose.P; }
	}
	// native(429) bool C3DIsAnimating( name AnimGroup )
	void execC3DIsAnimating( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Group); P_FINISH;
		INT g; FC3DActorState* S = C3DGroupCall( Me(), Group, g ); *(DWORD*)Result = S && S->Groups(g).Kind!=C3DK_Idle;
	}
	// native(430) latent C3DFinishAnim( name AnimGroup )
	void execC3DFinishAnim( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Group); P_FINISH;
		INT g; FC3DActorState* S = C3DGroupCall( Me(), Group, g ); if( !S ) return;
		FC3DGroupState& G = S->Groups(g);
		if( G.Kind==C3DK_Loop ) G.Kind = C3DK_Play; else if( G.Kind==C3DK_TweenLoop ) G.Kind = C3DK_TweenPlay;
		if( G.Kind!=C3DK_Idle && GetStateFrame() ) { GetStateFrame()->LatentAction = 400; SetLatentGroup( g ); }
	}
	void SetLatentGroup( INT g ) { LatentGroups.Set( this, g ); }
	static TMap<TDS9Key<UObject>,INT> LatentGroups;
	// latent action 400: wait until the group is idle
	void execPollC3DFinishAnim( FFrame& Stack, RESULT_DECL )
	{
		INT* g = LatentGroups.Find( this ); FC3DActorState* S = C3DStateOf( Me() );
		if( S && S->PoseTime!=C3DNow( Me() ) ) C3DUpdate( S );       // the group clock moves with the level time
		if( !g || !S || *g>=S->Groups.Num() || S->Groups(*g).Kind==C3DK_Idle ) { GetStateFrame()->LatentAction = 0; LatentGroups.Remove( this ); }
	}
	// native(490) C3DUpdateAnimationState( actor TheActor ): once per level time
	void execC3DUpdateAnimationState( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR(A); P_FINISH;
		FC3DActorState* S = C3DStateOf( A ); if( S && S->PoseTime<C3DNow( A ) )
		{
			C3DUpdate( S ); C3DPlaceAttached( S );
			// the original's C3DUpdateAnimationState (0x10326b70) also sends UpdateHeadAnimation to every pawn, the player
			// included, unless the game is paused (LevelInfo.Pauser set); C3DUpdate sends it to the others already
			if( C3DIsPlayerPawn( A ) && A->Level && !A->Level->Pauser.Len() ) C3DEvent( A, TEXT("UpdateHeadAnimation"), NAME_None, 0 );
		}
	}
	// native(495) bool C3DIsBoned(): the mesh is skeletal (its runtime mesh has bones with animation)
	void execC3DIsBoned( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		UC3DData* D = Me()->Mesh ? C3DDataOf( Me()->Mesh ) : NULL;
		*(DWORD*)Result = D && D->Parse() && D->Bones.Num()>1;
	}
	// native(496) bool C3DDoesBoneExist( name BoneName )
	void execC3DDoesBoneExist( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Bone); P_FINISH;
		UC3DData* D = Me()->Mesh ? C3DDataOf( Me()->Mesh ) : NULL; ANSICHAR B[64]; C3DAnsi( Bone, B, sizeof B );
		*(DWORD*)Result = D && D->Parse() && D->BoneIndex( B )>=0;
	}
	// native(408) C3DActorInit(): the state is made on first use
	// Original (C3DActorInit 0x1032a7e0): the state, and empty MultiSkins (the first is None) filled from the mesh's textures, 8 at most.
	void execC3DActorInit( FFrame& Stack, RESULT_DECL ) { P_FINISH; C3DActorInit( Me() ); }

	/*--- queries ---*/
	void Query( FFrame& Stack, RESULT_DECL, INT Kind )      // 0 joint world, 1 joint local, 2 joint local rel, 3 joint world rel, 4 attach coords, 5 attach offset
	{
		P_GET_NAME(Name); P_GET_VECTOR_REF(OutPos); P_GET_ROTATOR_REF(OutRot); P_FINISH;
		FC3DActorState* S = C3DCurrent( Me() ); if( !S || S->MeshMode && Kind<4 ) return;
		ANSICHAR N[64]; C3DAnsi( Name, N, sizeof N ); FC3DM Frame; const DOUBLE* Rel = NULL;
		if( Kind<4 ) { INT b = S->Mesh->BoneIndex( N ); if( b<0 ) return; Frame = S->Pose.W(b); if( Kind==2 || Kind==3 ) Rel = S->Mesh->Bones(b).Bind.R; }
		else { INT k = S->Mesh->FindIn( C3DM_AttachPts, N ); if( k<0 ) return; Frame = S->Pose.AttachFrame( C3DSkinned( S ), k ); }
		FC3DActor Ac; C3DActorOf( Me(), Ac ); DOUBLE P[3]; INT R[3];
		C3DQuery( Frame, Ac, Kind==0 || Kind==3 || Kind==4, Rel, Kind==5, P, R );
		*OutPos = FVector( P[0], P[1], P[2] ); *OutRot = FRotator( R[0], R[1], R[2] );
	}
	void execC3DGetJointWorldPos( FFrame& Stack, RESULT_DECL )    { Query( Stack, Result, 0 ); }    // 422
	void execC3DGetJointLocalPos( FFrame& Stack, RESULT_DECL )    { Query( Stack, Result, 1 ); }    // 450
	void execC3DGetJointLocalPosRel( FFrame& Stack, RESULT_DECL ) { Query( Stack, Result, 2 ); }    // 457
	void execC3DGetJointWorldPosRel( FFrame& Stack, RESULT_DECL ) { Query( Stack, Result, 3 ); }    // 458
	void execC3DGetAttachPtCoords( FFrame& Stack, RESULT_DECL )   { Query( Stack, Result, 4 ); }    // 442
	void execC3DGetAttachPtOffset( FFrame& Stack, RESULT_DECL )   { Query( Stack, Result, 5 ); }    // 455

	// native(478) C3DGetAttachPtCoordsPrecomputed( name EntryName, out vector Pos, out rotator Orientation )
	// Original (0x10301d61): the entry of that name in the mesh's pre-attachment list (#exec MESH PREATTACH: a name and a
	// fixed matrix in mesh space, no pose involved), converted to the world as C3DGetAttachPtCoords does (FUN_1032d3d0).
	// The scripts take NPC gun tips from it (CTVE_Pawn.GetGunTipLocation).
	void execC3DGetAttachPtCoordsPrecomputed( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Name); P_GET_VECTOR_REF(OutPos); P_GET_ROTATOR_REF(OutRot); P_FINISH;
		UC3DData* D = Me()->Mesh ? C3DDataOf( Me()->Mesh ) : NULL; if( !D || !D->Parse() ) return;
		ANSICHAR N[64]; C3DAnsi( Name, N, sizeof N ); INT k = D->FindIn( C3DM_PreAttach, N );
		if( k<0 ) { if( NativeLog() ) fprintf( stderr, "DS9Native: %s: no pre-attachment %s\n", TCHAR_TO_ANSI(Me()->GetName()), N ); return; }
		FC3DActor Ac; C3DActorOf( Me(), Ac ); DOUBLE P[3]; INT R[3];
		C3DQuery( C3DFileMatrix( D->Root.F[C3DM_PreAttach].Recs[k].F[1].P ), Ac, 1, NULL, 0, P, R );
		*OutPos = FVector( P[0], P[1], P[2] ); *OutRot = FRotator( R[0], R[1], R[2] );
	}
	// native(477) C3DInitAltMeshes( Mesh Ptr ): the original links the mesh's alternate meshes (C3DSetupAltMeshPointers);
	// here they are found on demand (C3DFindAnim), so there is nothing to do.
	void execC3DInitAltMeshes( FFrame& Stack, RESULT_DECL ) { P_GET_OBJECT(UObject,Ptr); P_FINISH; }

	// native(491) C3DCopySkinAnimState( actor OtherActor ): the facial channels of OtherActor become this actor's (the HUD's
	// portrait copies the speaker's lip sync this way). Original 0x10449c20 copies the skin entries of the state.
	void execC3DCopySkinAnimState( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR(Other); P_FINISH;
		FC3DActorState* S = C3DStateOf( Me() ); FC3DActorState* O = Other ? C3DStateOf( Other ) : NULL; if( !S || !O ) return;
		S->Skin = O->Skin; S->Skinned = 0;
	}
	// native(462) name C3DGetAnimName( int AnimIndex ): the mesh's animation sequence of that index (original 0x10444d00 reads
	// the mesh's sequence list). native(463) name C3DGetAnimSource( int AnimIndex ) and native(479) C3DGetAnimSourceFromName
	// ( name Sequence ): the mesh that holds the animation (C3DFindAnimation), by name. native(493)/(494): counts.
	FName SeqName( INT i ) { UMesh* M = Cast<UMesh>( Me()->Mesh ); return M && i>=0 && i<M->AnimSeqs.Num() ? M->AnimSeqs(i).Name : NAME_None; }
	FName SourceOf( FName Seq )
	{
		UC3DData* D = Me()->Mesh ? C3DDataOf( Me()->Mesh ) : NULL; if( !D || !D->Parse() || Seq==NAME_None ) return NAME_None;
		ANSICHAR N[64]; C3DAnsi( Seq, N, sizeof N ); UC3DData* Src = NULL; return C3DFindAnim( D, N, Src, NULL )>=0 && Src ? Src->GetFName() : NAME_None;
	}
	void execC3DGetAnimName( FFrame& Stack, RESULT_DECL ) { P_GET_INT(i); P_FINISH; *(FName*)Result = SeqName( i ); }
	void execC3DGetAnimSource( FFrame& Stack, RESULT_DECL ) { P_GET_INT(i); P_FINISH; *(FName*)Result = SourceOf( SeqName( i ) ); }
	void execC3DGetAnimSourceFromName( FFrame& Stack, RESULT_DECL ) { P_GET_NAME(Seq); P_FINISH; *(FName*)Result = SourceOf( Seq ); }
	void execC3DGetNumAnims( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT_REF(Res); P_FINISH; UMesh* M = Cast<UMesh>( Me()->Mesh ); *Res = M ? M->AnimSeqs.Num() : 0;
	}
	void execC3DGetNumAttachPts( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT_REF(Res); P_FINISH; UC3DData* D = Me()->Mesh ? C3DDataOf( Me()->Mesh ) : NULL; *Res = D && D->Parse() ? D->Root.F[C3DM_AttachPts].N : 0;
	}

	/*--- bone overrides: they change the current pose (lost at the next rebuild, as in the original) ---*/
	INT Bone( FC3DActorState* S, FName Name ) { ANSICHAR N[64]; C3DAnsi( Name, N, sizeof N ); return S->MeshMode ? -1 : S->Mesh->BoneIndex( N ); }
	void execC3DApplyRotation( FFrame& Stack, RESULT_DECL )       // 443 ( name Bone, name Axis, float Angle )
	{
		P_GET_NAME(B); P_GET_NAME(Axis); P_GET_FLOAT(Angle); P_FINISH;
		FC3DActorState* S = C3DCurrent( Me() ); INT b = S ? Bone( S, B ) : -1; if( b<0 ) return;
		INT Ax = !appStricmp( *Axis, TEXT("Pitch") ) ? 0 : (!appStricmp( *Axis, TEXT("Yaw") ) ? 1 : 2);
		S->Pose.ApplyRotation( b, Ax, Angle ); S->Skinned = 0;
	}
	void execC3DApplyWorldRotation( FFrame& Stack, RESULT_DECL )  // 456 ( name Bone, rotator Rotation )
	{
		P_GET_NAME(B); P_GET_ROTATOR(R); P_FINISH;
		FC3DActorState* S = C3DCurrent( Me() ); INT b = S ? Bone( S, B ) : -1; if( b<0 ) return;
		S->Pose.ApplyWorldRotation( b, R.Pitch, R.Yaw, R.Roll ); S->Skinned = 0;
	}
	void execC3DRemoveRotation( FFrame& Stack, RESULT_DECL )      // 459 ( name Bone, bool bYawAxis, bool bPitchAxis, bool bRollAxis )
	{
		P_GET_NAME(B); P_GET_UBOOL(Y); P_GET_UBOOL(P); P_GET_UBOOL(R); P_FINISH;
		FC3DActorState* S = C3DCurrent( Me() ); INT b = S ? Bone( S, B ) : -1; if( b<0 ) return;
		S->Pose.RemoveRotation( b, Y, P, R ); S->Skinned = 0;
	}

	/*--- IK targets (used at the next rebuild) ---*/
	FC3DIkTarget* IkSlot( FName Chain )
	{
		FC3DActorState* S = C3DStateOf( Me() ); UC3DData* O = S ? C3DChainOwner( S->Mesh ) : NULL; if( !O ) return NULL;
		ANSICHAR N[64]; C3DAnsi( Chain, N, sizeof N ); INT c = O->FindIn( C3DM_IkChains, N );
		return c>=0 && c<16 ? &S->Ik[c] : NULL;
	}
	void execC3DSetIkTargetPosition( FFrame& Stack, RESULT_DECL )     // 409 ( name IkChain, actor Target, vector Offset, float BlendFactor )
	{
		P_GET_NAME(C); P_GET_ACTOR(T); P_GET_VECTOR(Off); P_GET_FLOAT(Blend); P_FINISH;
		FC3DIkTarget* K = IkSlot( C ); if( K ) { UBOOL FB = K->Set ? K->FromBase : 1; appMemzero( K, sizeof *K ); K->Set = 1; K->Relative = 1; K->Target = T; K->Pos = Off; K->Blend = Blend; K->FromBase = FB; }
	}
	void execC3DSetIkTargetOrientation( FFrame& Stack, RESULT_DECL )  // 421 ( name IkChain, actor Target, rotator RelRotation, float BlendFactor )
	{
		P_GET_NAME(C); P_GET_ACTOR(T); P_GET_ROTATOR(R); P_GET_FLOAT(Blend); P_FINISH;
		FC3DIkTarget* K = IkSlot( C ); if( K ) { appMemzero( K, sizeof *K ); K->Set = 1; K->Orientation = 1; K->Relative = 1; K->Target = T; K->Rot = R; K->Blend = Blend; }
	}
	void execC3DSetIkTargetPositionAbs( FFrame& Stack, RESULT_DECL )  // 440 ( name IkChain, vector Location, float BlendFactor )
	{
		P_GET_NAME(C); P_GET_VECTOR(L); P_GET_FLOAT(Blend); P_FINISH;
		FC3DIkTarget* K = IkSlot( C ); if( K ) { UBOOL FB = K->Set ? K->FromBase : 1; appMemzero( K, sizeof *K ); K->Set = 1; K->Pos = L; K->Blend = Blend; K->FromBase = FB; }
	}
	void execC3DSetIkTargetOrientationAbs( FFrame& Stack, RESULT_DECL )   // 441 ( name IkChain, rotator Rotation, float BlendFactor )
	{
		P_GET_NAME(C); P_GET_ROTATOR(R); P_GET_FLOAT(Blend); P_FINISH;
		FC3DIkTarget* K = IkSlot( C ); if( K ) { appMemzero( K, sizeof *K ); K->Set = 1; K->Orientation = 1; K->Rot = R; K->Blend = Blend; }
	}
	void execC3DClearIkTarget( FFrame& Stack, RESULT_DECL )           // 411 ( name IkChain )
	{
		P_GET_NAME(C); P_FINISH; FC3DIkTarget* K = IkSlot( C ); if( K ) K->Set = 0;
	}
	void execC3DApplyIKOnBasePose( FFrame& Stack, RESULT_DECL )       // 452 ( name IkChain, int Val )
	{
		P_GET_NAME(C); P_GET_INT(V); P_FINISH; FC3DIkTarget* K = IkSlot( C ); if( K ) K->FromBase = V!=0;
	}

	/*--- attachment ---*/
	// native(432) C3DAttach( actor Obj, optional name ObjPt, optional name ThisPt ): this actor follows Obj, its ThisPt on Obj's ObjPt
	void execC3DAttach( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR(Obj); P_GET_NAME_OPTX(ObjPt,NAME_None); P_GET_NAME_OPTX(ThisPt,NAME_None); P_FINISH;
		FC3DActorState* H = Obj ? C3DStateOf( Obj ) : NULL; FC3DActorState* T = C3DStateOf( Me() ); if( !H || !T ) return;
		ANSICHAR A[64], B[64]; C3DAnsi( ObjPt, A, sizeof A ); C3DAnsi( ThisPt, B, sizeof B );
		INT Ka = H->Mesh->FindIn( C3DM_AttachPts, A ), Kb = T->Mesh->FindIn( C3DM_AttachPts, B );
		if( Ka<0 || Kb<0 ) { if( NativeLog() ) fprintf( stderr, "DS9Native: C3DAttach: no attachment point %s / %s\n", A, B ); return; }
		for( INT i=0; i<H->Attached.Num(); i++ ) if( H->Attached(i).Obj==Me() ) { H->Attached(i).ObjPt = Ka; H->Attached(i).ThisPt = Kb; return; }
		FC3DAttached N = { Me(), Ka, Kb }; H->Attached.AddItem( N );
	}
	// native(433) C3DDetach( actor Obj )
	void execC3DDetach( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR(Obj); P_FINISH;
		FC3DActorState* H = Obj ? C3DStateOf( Obj ) : NULL; if( !H ) return;
		for( INT i=H->Attached.Num()-1; i>=0; i-- ) if( H->Attached(i).Obj==Me() ) H->Attached.Remove( i );
	}

	/*--- facial (skin) animation channels ---*/
	void execC3DPlaySkinAnim( FFrame& Stack, RESULT_DECL )       // 444 name C3DPlaySkinAnim(): a new channel, its tag
	{
		P_FINISH; FC3DActorState* S = C3DStateOf( Me() ); if( !S ) { *(FName*)Result = NAME_None; return; }
		FC3DSkinChannel C; appMemzero( &C, sizeof C );
		for( INT n=0; ; n++ )                           // sk<n>, the first not used on this actor (0x10443950): stable over a saved game
		{
			C.Tag = FName( *FString::Printf( TEXT("sk%i"), n ) ); UBOOL Used = 0;
			for( INT i=0; i<S->Skin.Num(); i++ ) if( S->Skin(i).Tag==C.Tag ) Used = 1;
			if( !Used ) break;
		}
		 C.Anim = C.FromAnim = C.NextAnim = -1;
		S->Skin.AddItem( C ); *(FName*)Result = C.Tag;
	}
	void SetSkin( FName Tag, FName Seq, FLOAT Time, FLOAT Weight )
	{
		FC3DActorState* S = C3DStateOf( Me() ); if( !S ) return; ANSICHAR N[64]; C3DAnsi( Seq, N, sizeof N );
		for( INT i=0; i<S->Skin.Num(); i++ ) if( S->Skin(i).Tag==Tag )
			{ FC3DSkinChannel& C = S->Skin(i); C.Anim = S->Mesh->FindAnim( N, NULL ); C.Time = Time; C.Weight = Weight; C.TweenTime = 0.f; C.HasNext = 0; S->Skinned = 0; }
	}
	// Mode 0: at once (445); 1: tween now from the current target (448); 2: tween when the running tween has ended (449).
	void TweenSkin( FName Tag, FName Seq, FLOAT Time, FLOAT Weight, FLOAT Tween, INT Mode )
	{
		FC3DActorState* S = C3DStateOf( Me() ); if( !S ) return; ANSICHAR N[64]; C3DAnsi( Seq, N, sizeof N );
		DOUBLE Now = C3DNow( Me() );
		for( INT i=0; i<S->Skin.Num(); i++ ) if( S->Skin(i).Tag==Tag )
		{
			FC3DSkinChannel& C = S->Skin(i); INT Anim = S->Mesh->FindAnim( N, NULL );
			C3DSkinStep( C, Now );
			if( Mode==2 && C3DSkinTweening( C, Now ) ) { C.HasNext = 1; C.NextAnim = Anim; C.NextTime = Time; C.NextWeight = Weight; C.NextTween = Tween; C.QueuedAt = Now; }
			else { C.HasNext = 0; C3DSkinTween( C, Anim, Time, Weight, Tween, Now ); }
			S->Skinned = 0;
		}
	}
	void execC3DSetSkinAnim( FFrame& Stack, RESULT_DECL )        // 445 ( name Tag, name Sequence, float FrameTime, float Weight )
	{
		P_GET_NAME(Tag); P_GET_NAME(Seq); P_GET_FLOAT(T); P_GET_FLOAT(W); P_FINISH; SetSkin( Tag, Seq, T, W );
	}
	// 448 C3DTweenSkinAnim: the original (0x10444100) puts the animation in the channel and starts a tween from the channel's
	// pose (mode fields 4 -> 5, the old time and weight kept). Here: a linear blend from the previous target over TweenTime.
	void execC3DTweenSkinAnim( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Tag); P_GET_NAME(Seq); P_GET_FLOAT(T); P_GET_FLOAT(W); P_GET_FLOAT(TT); P_FINISH; TweenSkin( Tag, Seq, T, W, TT, 1 );
	}
	// 449 C3DTweenSkinAnimDelay( name Tag, name Sequence, float FrameTime, float Weight, float TweenTime ): the lip sync and the
	// blinking. The original (AActor::execC3DTweenSkinAnimDelay 0x10444500) finds the channel with Tag and puts the
	// animation into the channel's next-animation slot (+0x4c, with three zeroed fields after it; the same 0x78-byte channel
	// layout as the body channels, which C3DGetAnimState 0x10329d50 saves and restores). The code that takes the slot over
	// was not found in the evaluation path (0x1048d750, 0x1048e220); read as its name says: the tween waits for the running
	// one to end, then starts from the target just reached (so the blend is exact); with no tween running it starts at once.
	// The scripts use it for all facial animation: lip sync (0.1 s), blinks (0.02 / 0.2 s), eyebrows (0.2 s).
	void execC3DTweenSkinAnimDelay( FFrame& Stack, RESULT_DECL )
	{
		P_GET_NAME(Tag); P_GET_NAME(Seq); P_GET_FLOAT(T); P_GET_FLOAT(W); P_GET_FLOAT(TT); P_FINISH; TweenSkin( Tag, Seq, T, W, TT, 2 );
	}
	// 451 C3DSetFullBodyAnimType( int AnimType ): the original (0x10444bf0) stores it in Actor.AnimType (+0x268).
	void execC3DSetFullBodyAnimType( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Type); P_FINISH;
		static UIntProperty* P = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) P = FindField<UIntProperty>( AActor::StaticClass(), TEXT("AnimType") );
		if( P ) *(INT*)((BYTE*)Me() + P->Offset) = Type;
	}
	// 606 C3DGetBoundingBox( out vector Min, vector Max ): the original (AActor::execC3DGetBoundingBox 0x103761f0) reads the
	// box of the actor's posed vertices from its mesh state (+0x10c: min, max in C3D axes) and returns it in the actor's
	// axes, (x, y, z) -> (-z, -x, y): Min = (-max.z, -max.x, min.y), Max = (-min.z, -min.x, max.y). Max is written too
	// (the original writes through GPropAddr). Here the box is taken over the posed vertices of the C3D runtime.
	void execC3DGetBoundingBox( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR_REF(OutMin); P_GET_VECTOR_REF(OutMax); P_FINISH;
		FC3DActorState* S = C3DStateOf( Me() ); if( !S ) return;
		if( S->PoseTime!=C3DNow( Me() ) ) C3DUpdate( S );
		const DOUBLE* V = C3DSkinned( S ); INT N = S->Mesh->NumVerts; if( N<=0 ) return;
		DOUBLE Lo[3] = { V[0], V[1], V[2] }, Hi[3] = { V[0], V[1], V[2] };
		for( INT i=1; i<N; i++ ) for( INT k=0; k<3; k++ ) { Lo[k] = Min( Lo[k], V[3*i+k] ); Hi[k] = Max( Hi[k], V[3*i+k] ); }
		*OutMin = FVector( (FLOAT)-Hi[2], (FLOAT)-Hi[0], (FLOAT)Lo[1] );
		*OutMax = FVector( (FLOAT)-Lo[2], (FLOAT)-Lo[0], (FLOAT)Hi[1] );
	}
	void execC3DClearSkinAnim( FFrame& Stack, RESULT_DECL )      // 447 ( name Tag )
	{
		P_GET_NAME(Tag); P_FINISH; FC3DActorState* S = C3DStateOf( Me() ); if( !S ) return;
		for( INT i=S->Skin.Num()-1; i>=0; i-- ) if( S->Skin(i).Tag==Tag ) { S->Skin.Remove( i ); S->Skinned = 0; }
	}
};
TMap<TDS9Key<UObject>,INT> FDS9C3DNatives::LatentGroups;
#define DS9_C3D_IMPLEMENTED(n,func) static BYTE GDS9C3D##n = GRegisterNative( n, (Native)&FDS9C3DNatives::func );
DS9_C3D_IMPLEMENTED(426,execC3DPlayAnim)
DS9_C3D_IMPLEMENTED(427,execC3DLoopAnim)
DS9_C3D_IMPLEMENTED(428,execC3DTweenAnim)
DS9_C3D_IMPLEMENTED(429,execC3DIsAnimating)
DS9_C3D_IMPLEMENTED(430,execC3DFinishAnim)
DS9_C3D_IMPLEMENTED(400,execPollC3DFinishAnim)
DS9_C3D_IMPLEMENTED(461,execC3DTweenOutAnim)
DS9_C3D_IMPLEMENTED(490,execC3DUpdateAnimationState)
DS9_C3D_IMPLEMENTED(495,execC3DIsBoned)
DS9_C3D_IMPLEMENTED(496,execC3DDoesBoneExist)
DS9_C3D_IMPLEMENTED(408,execC3DActorInit)
DS9_C3D_IMPLEMENTED(422,execC3DGetJointWorldPos)
DS9_C3D_IMPLEMENTED(450,execC3DGetJointLocalPos)
DS9_C3D_IMPLEMENTED(457,execC3DGetJointLocalPosRel)
DS9_C3D_IMPLEMENTED(458,execC3DGetJointWorldPosRel)
DS9_C3D_IMPLEMENTED(442,execC3DGetAttachPtCoords)
DS9_C3D_IMPLEMENTED(478,execC3DGetAttachPtCoordsPrecomputed)
DS9_C3D_IMPLEMENTED(477,execC3DInitAltMeshes)
DS9_C3D_IMPLEMENTED(491,execC3DCopySkinAnimState)
DS9_C3D_IMPLEMENTED(462,execC3DGetAnimName)
DS9_C3D_IMPLEMENTED(463,execC3DGetAnimSource)
DS9_C3D_IMPLEMENTED(479,execC3DGetAnimSourceFromName)
DS9_C3D_IMPLEMENTED(493,execC3DGetNumAnims)
DS9_C3D_IMPLEMENTED(494,execC3DGetNumAttachPts)
DS9_C3D_IMPLEMENTED(455,execC3DGetAttachPtOffset)
DS9_C3D_IMPLEMENTED(443,execC3DApplyRotation)
DS9_C3D_IMPLEMENTED(456,execC3DApplyWorldRotation)
DS9_C3D_IMPLEMENTED(459,execC3DRemoveRotation)
DS9_C3D_IMPLEMENTED(409,execC3DSetIkTargetPosition)
DS9_C3D_IMPLEMENTED(421,execC3DSetIkTargetOrientation)
DS9_C3D_IMPLEMENTED(440,execC3DSetIkTargetPositionAbs)
DS9_C3D_IMPLEMENTED(441,execC3DSetIkTargetOrientationAbs)
DS9_C3D_IMPLEMENTED(411,execC3DClearIkTarget)
DS9_C3D_IMPLEMENTED(452,execC3DApplyIKOnBasePose)
DS9_C3D_IMPLEMENTED(432,execC3DAttach)
DS9_C3D_IMPLEMENTED(433,execC3DDetach)
DS9_C3D_IMPLEMENTED(444,execC3DPlaySkinAnim)
DS9_C3D_IMPLEMENTED(445,execC3DSetSkinAnim)
DS9_C3D_IMPLEMENTED(448,execC3DTweenSkinAnim)
DS9_C3D_IMPLEMENTED(447,execC3DClearSkinAnim)
DS9_C3D_IMPLEMENTED(449,execC3DTweenSkinAnimDelay)
DS9_C3D_IMPLEMENTED(451,execC3DSetFullBodyAnimType)
DS9_C3D_IMPLEMENTED(606,execC3DGetBoundingBox)

// Animation rates of C3D meshes. The game's meshes keep their animation sequences, but 469e clamps every sequence to the
// stock frames a converted C3D mesh has (tools/convert_pkg.py gives it a handful: the C3D block is the real animation), so
// "Idle1" (100 frames at 30 a second in the game's package, 3.33 s) became an 11-frame sequence and PlayAnim/LoopAnim
// played everything 4 to 13 times too fast, looping. The original computed the rates from the full sequences, which are
// the C3D animations' lengths at the sequence rate (checked on the game's packages). So after 469e's own PlayAnim (259),
// LoopAnim (260) and TweenAnim (294), for a mesh with C3D data: AnimRate, AnimMinRate, TweenRate and a starting tween's
// negative AnimFrame are scaled by (frames 469e sees) / (length x rate), and AnimLast is 1 - 1 / that frame count.
static Native GOrigAnimNative[3] = { NULL, NULL, NULL };
static void C3DFixAnimRates( AActor* A )
{
	if( !A || !A->Mesh || A->AnimSequence==NAME_None ) return;
	UC3DData* D = C3DDataOf( A->Mesh ); if( !D ) return;
	const FMeshAnimSeq* Seq = A->Mesh->GetAnimSeq( A->AnimSequence ); if( !Seq || Seq->NumFrames<=0 || Seq->Rate<=0.f ) return;
	ANSICHAR N[64]; C3DAnsi( A->AnimSequence, N, sizeof N ); UC3DData* Src = NULL; FLOAT Len = 0.f;
	if( C3DFindAnim( D, N, Src, &Len )<0 || Len<=0.f ) return;
	INT Frames = Max( appRound( Len * Seq->Rate ), 1 ); FLOAT F = (FLOAT)Seq->NumFrames / Frames;
	if( F==1.f ) return;
	A->AnimRate *= F; A->AnimMinRate *= F; A->TweenRate *= F;
	if( A->AnimFrame<0.f ) A->AnimFrame *= F;
	A->AnimLast = 1.f - 1.f / Frames;
	if( NativeLog()>2 ) fprintf( stderr, "DS9Anim: %s %s: %d frames for 469e, %d in the game (%.3f s): rate x %.3f\n", TCHAR_TO_ANSI(A->GetName()), N, Seq->NumFrames, Frames, Len, F );
}
struct FC3DAnimNatives : public UObject
{
	// FinishAnim (261) as the original's (Engine.dll 0x1030349f): a loop becomes play-once; it waits while a sequence is set,
	// the rate that drives it (TweenRate during the starting tween, AnimRate after) is not zero and AnimFrame is below 1.
	// UT's and 469e's wait only while AnimFrame < AnimLast, so after a play-once animation has ended (AnimFrame = AnimLast,
	// below 1) the original still waits for the poll (bAnimFinished, 0x103020db: the next tick) and 469e returns at once.
	// The game's AI loops rely on that tick: M11_SiskoL1a's Grigari patrol point names an animation its mesh lacks
	// (IdleLookAroundR), and PatrolRoute's Pausing/CheckPauseTime loop then ran away on 469e (fatal) within one tick.
	// DS9_469E_FINISHANIM=1 keeps 469e's; DS9_FINISHANIM_LOG=<part of an actor name> logs each call.
	void execFinishAnim( FFrame& Stack, RESULT_DECL )
	{
		P_FINISH;
		AActor* A = (AActor*)this;
		if( A->bAnimLoop ) { A->bAnimLoop = 0; A->bAnimFinished = 0; }
		const FLOAT R = A->AnimFrame<0.f ? A->TweenRate : A->AnimRate;
		const UBOOL Wait = A->AnimSequence!=NAME_None && R!=0.f && A->AnimFrame<1.f;
		if( Wait ) GetStateFrame()->LatentAction = EPOLL_FinishAnim;
		else
		{	// A loop that returns here at once again and again within one tick (the Grigari above: PlayAnim of the missing
			// sequence leaves the finished tween, which neither rule waits for; the original did not run away there, how it
			// avoided it is not known yet) waits a tick after 100 calls instead of reaching the engine's fatal runaway guard
			// (10 million instructions, about 740000 such calls). Ordinary script never calls FinishAnim that often in a tick.
			static AActor* LastA = NULL; static FLOAT LastT = -1.f; static INT Calls = 0; static INT Told = 0;
			const FLOAT T = A->Level ? A->Level->TimeSeconds : 0.f;
			if( A!=LastA || T!=LastT ) { LastA = A; LastT = T; Calls = 0; }
			if( ++Calls>=100 )
			{
				GetStateFrame()->LatentAction = EPOLL_Sleep; A->LatentFloat = 0.f; Calls = 0;
				if( Told++<20 ) fprintf( stderr, "DS9FinishAnim: %s: 100 FinishAnim calls without a wait in one tick (sequence %s): waiting a tick\n", TCHAR_TO_ANSI(GetName()), TCHAR_TO_ANSI(*A->AnimSequence) );
			}
		}
		static const char* Log = getenv( "DS9_FINISHANIM_LOG" );
		if( Log && strstr( TCHAR_TO_ANSI(GetName()), Log ) )
			fprintf( stderr, "DS9FinishAnim: %s %s frame %.4f last %.4f rate %.4f tweenrate %.4f finished %d -> %s\n", TCHAR_TO_ANSI(GetName()),
				TCHAR_TO_ANSI(*A->AnimSequence), A->AnimFrame, A->AnimLast, A->AnimRate, A->TweenRate, (INT)A->bAnimFinished, Wait ? "wait" : "on" );
	}
	// PlayAnim and TweenAnim begin with TweenAnimFrame = 0; scripts set it after them.
	void execPlayAnim( FFrame& Stack, RESULT_DECL ) { C3DClearTweenFrame( (AActor*)this ); (this->*GOrigAnimNative[0])( Stack, Result ); C3DFixAnimRates( (AActor*)this ); }
	void execLoopAnim( FFrame& Stack, RESULT_DECL ) { (this->*GOrigAnimNative[1])( Stack, Result ); C3DFixAnimRates( (AActor*)this ); }
	void execTweenAnim( FFrame& Stack, RESULT_DECL ) { C3DClearTweenFrame( (AActor*)this ); (this->*GOrigAnimNative[2])( Stack, Result ); C3DFixAnimRates( (AActor*)this ); }
};
static void C3DAnimNativesInit()      // at the first level tick (after 469e registered its natives)
{
	if( GOrigAnimNative[0] ) return;
	GOrigAnimNative[0] = GNatives[259]; GNatives[259] = (Native)&FC3DAnimNatives::execPlayAnim;
	GOrigAnimNative[1] = GNatives[260]; GNatives[260] = (Native)&FC3DAnimNatives::execLoopAnim;
	GOrigAnimNative[2] = GNatives[294]; GNatives[294] = (Native)&FC3DAnimNatives::execTweenAnim;
	if( !getenv( "DS9_469E_FINISHANIM" ) || atoi( getenv( "DS9_469E_FINISHANIM" ) )!=1 ) GNatives[261] = (Native)&FC3DAnimNatives::execFinishAnim;
}
