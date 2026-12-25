/*=============================================================================
	DS9Natives.h: the last of the engine's natives that the original has otherwise than 469e. All 108 natives of Engine.dll that
	differ from UT 436's and that 469e runs were compared, 2026-12-01 (docs/audit/A7-natives.md); these are the ones whose logic
	differs, the rest are the parameter macros, the timing log and ANSI strings:
	* Actor.MakeNoise (512, 0x10420460) does nothing: AActor::CheckNoiseHearing (0x10423280) is an empty function in this game.
	  Pawns hear through PlaySound and PlayDummySound alone (DS9Dialog.h). 469e alerts them: at each landing, jump, shot, and
	  while the flashlight's beam is on.
	* Actor.VisibleActors (311, 0x104518d0) and VisibleCollidingActors (312, 0x10451d50; HurtRadius) ask for movers as well as the
	  level: a closed door shields from an explosion. 469e asks the BSP only.
	* Pawn.actorReachable (520, 0x10353090): the path network's answer (a pawn at one path node asks the reach specs about another)
	  for pawns up to the level's LargestRadius and LargestHeight (40 and 80 unless the map says otherwise), at a node if within
	  50 units of its height at least; 469e: for radii up to 70, at a node if within the pawn's own height.
	* Actor.Trace (277, 0x1044e1f0) leaves what it hit in HitSurface and HitTexture.
	DS9_469E_NATIVES=1: 469e's own.
=============================================================================*/

struct FDS9EngineNatives : public UObject
{
	void execMakeNoise( FFrame& Stack, RESULT_DECL ) { P_GET_FLOAT(Loudness); P_FINISH; (void)Loudness; }

	// native(311) final iterator function VisibleActors( class<actor> BaseClass, out actor Actor, optional float Radius, optional vector Loc );
	void execVisibleActors( FFrame& Stack, RESULT_DECL )
	{
		AActor* This = (AActor*)this;
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_FLOAT_OPTX(Radius,0.f); P_GET_VECTOR_OPTX(Loc,This->Location); P_FINISH;
		const FLOAT R2 = Radius * Radius; INT i = 0;
		PRE_ITERATOR;
			*OutActor = NULL;
			while( This->XLevel && i<This->XLevel->Actors.Num() && *OutActor==NULL )
			{
				AActor* A = This->XLevel->Actors(i++);
				if( !A || A->bHidden || (BaseClass && !A->IsA( BaseClass )) || (Radius!=0.f && (A->Location - Loc).SizeSquared()>=R2) ) continue;
				FCheckResult Hit( 1.f );
				if( DS9LineCheck( This->XLevel, Hit, This, A->Location, Loc, TRACE_Movers | TRACE_Level ) ) *OutActor = A;
			}
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
	}
	// native(312) final iterator function VisibleCollidingActors( class<actor> BaseClass, out actor Actor, optional float Radius, optional vector Loc, optional bool bIgnoreHidden, [469e] optional bool bAddOtherRadius );
	void execVisibleCollidingActors( FFrame& Stack, RESULT_DECL )
	{
		AActor* This = (AActor*)this;
		P_GET_OBJECT(UClass,BaseClass); P_GET_ACTOR_REF(OutActor); P_GET_FLOAT_OPTX(Radius,0.f); P_GET_VECTOR_OPTX(Loc,This->Location); P_GET_UBOOL_OPTX(bNoHidden,0); P_GET_UBOOL_OPTX(bOther,0); P_FINISH;
		if( Radius==0.f ) Radius = 1000.f;
		FMemMark Mark( GMem ); FCheckResult* Link = NULL;
		if( This->XLevel && This->XLevel->Hash )
		{
			typedef FCheckResult* (FCollisionHashBase::*FMember)( FMemStack&, FVector, FLOAT, DWORD, UBOOL );
			typedef FCheckResult* (*FReal)( FCollisionHashBase*, FMemStack*, FVector*, FLOAT, DWORD, UBOOL );
			FMember M = &FCollisionHashBase::ActorRadiusCheck; FVector L = Loc; FCollisionHashBase* H = This->XLevel->Hash; const DWORD Query = TRACE_HashQuery;
#if DS9_WIN
			Link = (H->*M)( GMem, L, Radius, Query, bOther );
#else
			Link = ((FReal)(*(void***)H)[VSLOT(M)])( H, &GMem, &L, Radius, Query, bOther );
#endif
		}
		PRE_ITERATOR;
			*OutActor = NULL;
			for( ; Link && *OutActor==NULL; Link = Link->GetNext() )
			{
				AActor* A = Link->Actor;
				if( !A || (bNoHidden && A->bHidden) || (BaseClass && !A->IsA( BaseClass )) ) continue;
				FCheckResult Hit( 1.f );
				if( DS9LineCheck( This->XLevel, Hit, This, A->Location, Loc, TRACE_Movers | TRACE_Level ) ) *OutActor = A;
			}
			if( *OutActor==NULL ) { Stack.Code = &Stack.Node->Script( wEndOffset + 1 ); break; }
		POST_ITERATOR;
		Mark.Pop();
	}
	// native(277) final function Actor Trace( out vector HitLocation, out vector HitNormal, vector TraceEnd, optional vector TraceStart, optional bool bTraceActors, optional vector Extent );
	void execTrace( FFrame& Stack, RESULT_DECL )
	{
		AActor* This = (AActor*)this;
		P_GET_VECTOR_REF(HitLocation); P_GET_VECTOR_REF(HitNormal); P_GET_VECTOR(End); P_GET_VECTOR_OPTX(Start,This->Location); P_GET_UBOOL_OPTX(bActors,This->bCollideActors); P_GET_VECTOR_OPTX(Extent,FVector(0,0,0)); P_FINISH;
		static UIntProperty* SurfP = NULL; static UObjectProperty* TexP = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) { SurfP = FindField<UIntProperty>( AActor::StaticClass(), TEXT("HitSurface") ); TexP = FindField<UObjectProperty>( AActor::StaticClass(), TEXT("HitTexture") ); }
		FCheckResult Hit( 1.f );
		DS9LineCheckExtent( This->XLevel, Hit, This, End, Start, bActors ? TRACE_ProjTargets : TRACE_VisBlocking, Extent );
		*(AActor**)Result = Hit.Actor; *HitLocation = Hit.Location; *HitNormal = Hit.Normal;
		INT Surf = INDEX_NONE; UTexture* Tex = NULL;
		if( Hit.Actor && Hit.Actor->IsA( ALevelInfo::StaticClass() ) )
		{
			UModel* M = This->XLevel->Model;
			if( Hit.Item>0 && M && Hit.Item<M->Nodes.Num() ) { Surf = Hit.Item; const INT s = M->Nodes( Surf ).iSurf; if( s>=0 && s<M->Surfs.Num() ) Tex = M->Surfs( s ).Texture; }
		}
		else if( Hit.Actor ) Tex = Hit.Actor->Skin ? Hit.Actor->Skin : Hit.Actor->Texture;
		if( SurfP && TexP ) { *(INT*)((BYTE*)This + SurfP->Offset) = Surf; *(UTexture**)((BYTE*)This + TexP->Offset) = Tex; }
	}
	// native(520) final function bool actorReachable( actor anActor );
	void execactorReachable( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR(Other); P_FINISH;
		APawn* P = (APawn*)this; *(DWORD*)Result = 0; if( !Other || !P->XLevel || !P->Level ) return;
		static UFloatProperty* RadP = NULL; static UFloatProperty* HgtP = NULL; static UBOOL Tried = 0;
		if( !Tried++ ) { RadP = FindField<UFloatProperty>( ALevelInfo::StaticClass(), TEXT("LargestRadius") ); HgtP = FindField<UFloatProperty>( ALevelInfo::StaticClass(), TEXT("LargestHeight") ); }
		AActor* Item = NULL;
		if( Other->IsA( AInventory::StaticClass() ) && ((AInventory*)Other)->myMarker ) { Item = Other; Other = ((AInventory*)Other)->myMarker; }
		const FLOAT MaxR = RadP ? *(FLOAT*)((BYTE*)P->Level + RadP->Offset) : 70.f, MaxH = HgtP ? *(FLOAT*)((BYTE*)P->Level + HgtP->Offset) : 1e6f;
		if( Other->IsA( ANavigationPoint::StaticClass() ) && P->XLevel->ReachSpecs.Num() && P->CollisionRadius<=MaxR && P->CollisionHeight<=MaxH )
		{
			const FLOAT R = Max( P->CollisionRadius, 48.f ), R2 = R * R, H = Max( P->CollisionHeight, 50.f ); UBOOL bOnPath = 0;
			for( INT Pass=0; Pass<2; Pass++ )
			{
				// the node it heads for first, then all of them
				ANavigationPoint* N = Pass ? P->Level->NavigationPointList : P->MoveTarget && P->MoveTarget->IsA( ANavigationPoint::StaticClass() ) ? (ANavigationPoint*)P->MoveTarget : NULL;
				for( ; N; N = Pass ? N->nextNavigationPoint : NULL )
				{
					if( Abs( N->Location.Z - P->Location.Z )>=H || Square( N->Location.X - P->Location.X ) + Square( N->Location.Y - P->Location.Y )>=R2 ) continue;
					bOnPath = 1;
					if( N==Other || P->CanMoveTo( N, Other ) ) { *(DWORD*)Result = 1; return; }
				}
			}
			if( bOnPath && P->Physics!=PHYS_Flying ) return;
		}
		*(DWORD*)Result = P->actorReachable( Item ? Item : Other, 0 );
	}
};
__attribute__((constructor)) static void DS9EngineNativesInit()
{
	if( getenv( "DS9_469E_NATIVES" ) ) return;
	GNatives[512] = (Native)&FDS9EngineNatives::execMakeNoise;
	GNatives[311] = (Native)&FDS9EngineNatives::execVisibleActors;
	GNatives[312] = (Native)&FDS9EngineNatives::execVisibleCollidingActors;
	GNatives[277] = (Native)&FDS9EngineNatives::execTrace;
	GNatives[520] = (Native)&FDS9EngineNatives::execactorReachable;
}
