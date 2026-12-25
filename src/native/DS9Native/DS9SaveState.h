/*=============================================================================
	DS9SaveState.h: the rest of what a saved game holds (after the ghosts, DS9Ghosts.h DS9LevelState, version 2).

	The original saves with every actor its C3DMESHSTATE (UC3DMESHSTATE::Serialize, Engine.dll 0x10327230: groups, facial
	channels and their tags, IK targets, attachments) and with the level its dialogue engine (ULevel::Serialize 0x10405640,
	+0x10c). Here both are this library's own data: written after the ghosts, and when loading kept aside and put in place at
	the level's first tick, when the actors' meshes and the dialogue tables are there. Without it a loaded game had no weapon
	in the hand, no blinking and no lip sync (the scripts' channel tags named nothing) and its running conversation was gone.
	A tween under way ends at once (the pose it came from is not kept). MultiMesh elements (sparks, particles)
	are ordinary objects of their actor and 469e saves them (counted 2026-12-01: DS9_NATIVE_LOG, "MultiMesh at a save"). Not kept: bone overrides (set
	by the scripts each tick).
=============================================================================*/

struct FDS9SavedGroup { INT Index, Kind; FName Anim; FLOAT Clock, Rate, TweenTime, InheritWeight; INT InheritBone, Clear; };
struct FDS9SavedSkin { FName Tag, Anim; FLOAT Time, Weight; };
struct FDS9SavedAttach { AActor* Obj; INT ObjPt, ThisPt; };
struct FDS9SavedIk { INT Index, Flags; AActor* Target; FVector Pos; FRotator Rot; FLOAT Blend; };
struct FDS9SavedActor { AActor* Actor; TArray<FDS9SavedGroup> Groups; TArray<FDS9SavedSkin> Skin; TArray<FDS9SavedAttach> Attached; TArray<FDS9SavedIk> Ik; };
struct FDS9SavedThread { INT Id; FString Key, ReturnKey; AActor *Caller, *Speaker, *Listener; FLOAT Left, Since; BYTE RealTime; };
struct FDS9SavedUse { FString Key; INT Uses; };
struct FDS9SavedState { ULevel* Level; TArray<FDS9SavedActor*> Actors; TArray<FDS9SavedThread> Threads; TArray<FDS9SavedUse> Uses; INT NextId; };
static FDS9SavedState* GDS9Pending = NULL;                // loaded, not yet in place

static FName DS9AnimName( UC3DData* D, INT Anim )
{
	if( !D || Anim<0 ) return NAME_None;
	const FC3DVal& A = D->Root.F[C3DM_AnimInfo]; if( Anim>=A.N ) return NAME_None;
	const FC3DVal& N = A.Recs[Anim].F[C3DA_Name]; ANSICHAR Buf[64]; const INT n = Min( N.N, 63 ); appMemcpy( Buf, N.P, n ); Buf[n] = 0;
	return FName( ANSI_TO_TCHAR(Buf) );
}
static UBOOL DS9CollectActor( AActor* A, FDS9SavedActor& Out )
{
	FC3DActorState** H = A ? GC3DStates.Find( A ) : NULL; FC3DActorState* S = H ? *H : NULL;
	if( !S || A->bDeleteMe || S->ActorName!=A->GetFName() || S->MeshObj!=A->Mesh ) return 0;
	Out.Actor = A;
	for( INT g=1; g<S->Groups.Num(); g++ )
	{
		const FC3DGroupState& G = S->Groups(g); if( G.Anim<0 || !G.Source ) continue;
		FDS9SavedGroup& N = Out.Groups( Out.Groups.AddZeroed() );
		N.Index = g; N.Kind = G.Kind; N.Anim = DS9AnimName( G.Source, G.Anim ); N.Clock = G.Clock; N.Rate = G.Rate; N.TweenTime = G.TweenTime; N.InheritBone = G.InheritBone; N.InheritWeight = G.InheritWeight;
		N.Clear = (G.ClearYaw ? 1 : 0) | (G.ClearPitch ? 2 : 0) | (G.ClearRoll ? 4 : 0);
	}
	for( INT i=0; i<S->Skin.Num(); i++ ) { const FC3DSkinChannel& C = S->Skin(i); FDS9SavedSkin& N = Out.Skin( Out.Skin.AddZeroed() ); N.Tag = C.Tag; N.Anim = DS9AnimName( S->Mesh, C.Anim ); N.Time = C.Time; N.Weight = C.Weight; }
	for( INT i=0; i<S->Attached.Num(); i++ ) { const FC3DAttached& T = S->Attached(i); if( !T.Obj || T.Obj->bDeleteMe ) continue; FDS9SavedAttach& N = Out.Attached( Out.Attached.AddZeroed() ); N.Obj = T.Obj; N.ObjPt = T.ObjPt; N.ThisPt = T.ThisPt; }
	for( INT i=0; i<16; i++ )
	{
		const FC3DIkTarget& K = S->Ik[i]; if( !K.Set && !K.FromBase ) continue; FDS9SavedIk& N = Out.Ik( Out.Ik.AddZeroed() );
		N.Index = i; N.Flags = (K.Set ? 1 : 0) | (K.Orientation ? 2 : 0) | (K.FromBase ? 4 : 0) | (K.Relative ? 8 : 0); N.Target = K.Target && !K.Target->bDeleteMe ? K.Target : NULL; N.Pos = K.Pos; N.Rot = K.Rot; N.Blend = K.Blend;
	}
	return Out.Groups.Num() || Out.Skin.Num() || Out.Attached.Num() || Out.Ik.Num();
}
static INT DS9Count( FArchive& Ar, INT N ) { Ar << N; return N<0 || N>100000 ? 0 : N; }
static void DS9StreamVector( FArchive& Ar, FVector& V ) { Ar << V.X << V.Y << V.Z; }
static void DS9StreamActor( FArchive& Ar, FDS9SavedActor& S )
{
	Ar << *(UObject**)&S.Actor;
	INT n = DS9Count( Ar, S.Groups.Num() ); if( Ar.IsLoading() ) S.Groups.AddZeroed( n );
	for( INT i=0; i<n; i++ ) { FDS9SavedGroup& G = S.Groups(i); Ar << G.Index << G.Kind << G.Anim << G.Clock << G.Rate << G.TweenTime << G.InheritWeight << G.InheritBone << G.Clear; }
	n = DS9Count( Ar, S.Skin.Num() ); if( Ar.IsLoading() ) S.Skin.AddZeroed( n );
	for( INT i=0; i<n; i++ ) { FDS9SavedSkin& K = S.Skin(i); Ar << K.Tag << K.Anim << K.Time << K.Weight; }
	n = DS9Count( Ar, S.Attached.Num() ); if( Ar.IsLoading() ) S.Attached.AddZeroed( n );
	for( INT i=0; i<n; i++ ) { FDS9SavedAttach& T = S.Attached(i); Ar << *(UObject**)&T.Obj << T.ObjPt << T.ThisPt; }
	n = DS9Count( Ar, S.Ik.Num() ); if( Ar.IsLoading() ) S.Ik.AddZeroed( n );
	for( INT i=0; i<n; i++ ) { FDS9SavedIk& K = S.Ik(i); Ar << K.Index << K.Flags << *(UObject**)&K.Target; DS9StreamVector( Ar, K.Pos ); Ar << K.Rot.Pitch << K.Rot.Yaw << K.Rot.Roll << K.Blend; }
}
static void DS9FreePending() { if( GDS9Pending ) { for( INT i=0; i<GDS9Pending->Actors.Num(); i++ ) delete GDS9Pending->Actors(i); delete GDS9Pending; GDS9Pending = NULL; } }
// Called from DS9LevelState, saving or loading. The tag passes of SavePackage come through here too.
static void DS9LogMultiMeshes( ULevel* Level, const TCHAR* When );      // DS9Extras.h
static void DS9SaveExtra( ULevel* Level, FArchive& Ar )
{
	if( NativeLog() && !Ar.IsLoading() ) DS9LogMultiMeshes( Level, TEXT("at a save") );
	if( Ar.IsLoading() ) { DS9FreePending(); GDS9Pending = new FDS9SavedState; GDS9Pending->Level = Level; GDS9Pending->NextId = 1; }
	FDS9SavedState Now; FDS9SavedState& S = Ar.IsLoading() ? *GDS9Pending : Now;
	if( !Ar.IsLoading() )
	{
		S.Level = Level; S.NextId = 1; FDS9SavedActor* N = new FDS9SavedActor;
		FDS9GhostList* G = DS9GhostList( Level, 0 );
		for( INT i=0; i<Level->Actors.Num() + (G ? G->Ghosts.Num() : 0); i++ )
			if( DS9CollectActor( i<Level->Actors.Num() ? Level->Actors(i) : G->Ghosts( i - Level->Actors.Num() ), *N ) ) { S.Actors.AddItem( N ); N = new FDS9SavedActor; }
		delete N;
		if( GDialog && GDialog->Level==Level )
		{
			S.NextId = GDialog->NextId;
			for( INT i=0; i<GDialog->Threads.Num(); i++ )
			{
				const FDlgThread& T = GDialog->Threads(i); FDS9SavedThread& K = S.Threads( S.Threads.AddZeroed() );
				K.Id = T.Id; K.Key = GDialog->Lines(T.Line).Key; K.ReturnKey = T.Return>=0 ? GDialog->Lines(T.Return).Key : FString();
				K.Caller = FDialogEngine::Alive( T.Caller ) ? T.Caller : NULL; K.Speaker = FDialogEngine::Alive( T.Speaker ) ? T.Speaker : NULL; K.Listener = FDialogEngine::Alive( T.Listener ) ? T.Listener : NULL;
				K.Left = (FLOAT)(T.End - GDialog->NowOf( T )); K.Since = (FLOAT)(Level->GetLevelInfo()->TimeSeconds - T.Start); K.RealTime = T.RealTime!=0;
			}
			for( INT i=0; i<GDialog->Lines.Num(); i++ ) if( GDialog->Lines(i).Uses ) { FDS9SavedUse& U = S.Uses( S.Uses.AddZeroed() ); U.Key = GDialog->Lines(i).Key; U.Uses = GDialog->Lines(i).Uses; }
		}
	}
	INT n = DS9Count( Ar, S.Actors.Num() );
	for( INT i=0; i<n; i++ ) { if( Ar.IsLoading() ) S.Actors.AddItem( new FDS9SavedActor ); DS9StreamActor( Ar, *S.Actors(i) ); }
	Ar << S.NextId;
	n = DS9Count( Ar, S.Threads.Num() ); if( Ar.IsLoading() ) S.Threads.AddZeroed( n );
	for( INT i=0; i<n; i++ ) { FDS9SavedThread& T = S.Threads(i); Ar << T.Id << T.Key << T.ReturnKey << *(UObject**)&T.Caller << *(UObject**)&T.Speaker << *(UObject**)&T.Listener << T.Left << T.Since << T.RealTime; }
	n = DS9Count( Ar, S.Uses.Num() ); if( Ar.IsLoading() ) S.Uses.AddZeroed( n );
	for( INT i=0; i<n; i++ ) Ar << S.Uses(i).Key << S.Uses(i).Uses;
	if( !Ar.IsLoading() ) for( INT i=0; i<S.Actors.Num(); i++ ) delete S.Actors(i);
}
// From the level tick: what was loaded goes into place.
static void DS9ApplyPending( ULevel* Level )
{
	if( !GDS9Pending || GDS9Pending->Level!=Level ) return;
	if( NativeLog() ) DS9LogMultiMeshes( Level, TEXT("after a load") );
	FDS9SavedState& P = *GDS9Pending; INT Chans = 0, Att = 0, Grp = 0, Lost = 0;
	for( INT i=0; i<P.Actors.Num(); i++ )
	{
		FDS9SavedActor& A = *P.Actors(i); FC3DActorState* S = A.Actor && !A.Actor->bDeleteMe ? C3DStateOf( A.Actor ) : NULL; if( !S ) { Lost++; continue; }
		for( INT g=0; g<A.Groups.Num(); g++ )
		{
			const FDS9SavedGroup& N = A.Groups(g); if( N.Index<1 || N.Index>=S->Groups.Num() || N.Anim==NAME_None ) continue;
			ANSICHAR Buf[64]; C3DAnsi( N.Anim, Buf, sizeof Buf ); UC3DData* Src = NULL; FLOAT Len = 0.f; const INT Anim = C3DFindAnim( S->Mesh, Buf, Src, &Len ); if( Anim<0 ) continue;
			FC3DGroupState& G = S->Groups(N.Index); G.Source = Src; G.Anim = Anim; G.Kind = N.Kind; G.Clock = N.Clock; G.Rate = N.Rate; G.TweenTime = N.TweenTime; G.Elapsed = N.TweenTime; G.InheritBone = N.InheritBone;
			G.InheritWeight = N.InheritWeight; G.ClearYaw = N.Clear & 1; G.ClearPitch = (N.Clear & 2)!=0; G.ClearRoll = (N.Clear & 4)!=0; Grp++;
		}
		S->Skin.Empty();
		for( INT k=0; k<A.Skin.Num(); k++ )
		{
			FC3DSkinChannel C; appMemzero( &C, sizeof C ); ANSICHAR Buf[64]; C3DAnsi( A.Skin(k).Anim, Buf, sizeof Buf );
			C.Tag = A.Skin(k).Tag; C.Anim = A.Skin(k).Anim!=NAME_None ? S->Mesh->FindAnim( Buf, NULL ) : -1; C.FromAnim = C.NextAnim = -1; C.Time = A.Skin(k).Time; C.Weight = A.Skin(k).Weight; S->Skin.AddItem( C ); Chans++;
		}
		S->Attached.Empty();
		for( INT k=0; k<A.Attached.Num(); k++ ) if( A.Attached(k).Obj && !A.Attached(k).Obj->bDeleteMe ) { FC3DAttached N = { A.Attached(k).Obj, A.Attached(k).ObjPt, A.Attached(k).ThisPt }; S->Attached.AddItem( N ); Att++; }
		for( INT k=0; k<A.Ik.Num(); k++ )
		{
			const FDS9SavedIk& N = A.Ik(k); if( N.Index<0 || N.Index>15 ) continue; FC3DIkTarget& K = S->Ik[N.Index];
			appMemzero( &K, sizeof K ); K.Set = N.Flags & 1; K.Orientation = (N.Flags & 2)!=0; K.FromBase = (N.Flags & 4)!=0; K.Relative = (N.Flags & 8)!=0; K.Target = N.Target; K.Pos = N.Pos; K.Rot = N.Rot; K.Blend = N.Blend;
		}
		S->PoseTime = -1; S->Skinned = 0;
	}
	INT Conv = 0; FDialogEngine* D = P.Threads.Num() || P.Uses.Num() ? DialogFor( Level->GetLevelInfo() ) : NULL;
	if( D )
	{
		TMap<FString,INT> By; for( INT i=0; i<D->Lines.Num(); i++ ) By.Set( *D->Lines(i).Key, i );
		for( INT i=0; i<P.Uses.Num(); i++ ) if( INT* L = By.Find( P.Uses(i).Key ) ) D->Lines(*L).Uses = P.Uses(i).Uses;
		D->NextId = Max( D->NextId, P.NextId );
		for( INT i=0; i<P.Threads.Num(); i++ )
		{
			const FDS9SavedThread& K = P.Threads(i); INT* L = By.Find( K.Key ); if( !L || !K.Speaker ) continue;
			FDlgThread& T = D->Threads( D->Threads.AddZeroed() ); T.Id = K.Id; T.Line = *L; INT* R = K.ReturnKey.Len() ? By.Find( K.ReturnKey ) : NULL; T.Return = R ? *R : -1;
			T.Caller = K.Caller; T.Speaker = K.Speaker; T.Listener = K.Listener; T.RealTime = K.RealTime; T.Start = Level->GetLevelInfo()->TimeSeconds - K.Since; T.End = D->NowOf( T ) + Max( K.Left, 0.f ); Conv++;
		}
	}
	if( NativeLog() ) debugf( TEXT("DS9SaveState: %i actors: %i groups, %i facial channels, %i attachments; %i without a state; %i conversations, %i lines already used"), P.Actors.Num(), Grp, Chans, Att, Lost, Conv, P.Uses.Num() );
	DS9FreePending();
}
