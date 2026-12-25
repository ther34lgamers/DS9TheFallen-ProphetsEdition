/*=============================================================================
	DS9Extras.h: the natives that were stand-ins until 2026-12-01.

	* MoveTo2 (583) and its poll (582): MoveTo without turning; the AI's dodges and some attacks (CTV_AiPawn) use it.
	  Original: execMoveTo2 0x103558b0 is execMoveTo (0x104206f0) without rotateToward, the latent action 582 (0x246);
	  execPollMoveTo2 0x10355b70 is execPollMoveTo without rotateToward.
	* PlayDialogLine (840): the older dialogue scripts of CTVE_Dialog. Original 0x1032ff20: the section of
	  "..\int\<FileName, or DS9_Conversations.int, without extension>.int", its line number Line (from 1) to DialogLine 0x10330330;
	  after the last line the event DialogCompleted; no such section: logged, the actor destroyed. The game ships
	  DS9_Conversations.int in system, not int: without a FileName the section is never found there.
	* C3DBonedTrace (412), C3DDrawHelpObjects (414): the original's bodies (0x10447560, 0x10447880) read their parameters and do
	  nothing else; the bool is left as it is, here 0.
=============================================================================*/

struct FDS9ExtraNatives : public UObject
{
	// intrinsic(583) final latent function MoveTo2( vector NewDestination, optional float Speed );
	void execMoveTo2( FFrame& Stack, RESULT_DECL )
	{
		P_GET_VECTOR(Dest); P_GET_FLOAT_OPTX(Speed,1.f); P_FINISH;
		APawn* P = (APawn*)this; if( !P->GetStateFrame() ) return;
		P->MoveTarget = NULL; P->bReducedSpeed = 0;
		P->DesiredSpeed = Max( 0.f, Min( P->MaxDesiredSpeed, Speed ) );
		P->setMoveTimer( (Dest - P->Location).Size() );
		P->GetStateFrame()->LatentAction = 582;
		P->Destination = Dest; P->Focus = Dest;
		P->moveToward( P->Destination );
		if( NativeLog()>1 ) fprintf( stderr, "DS9Extras: %.2f %s MoveTo2 %.0f away, yaw %d, state %s\n", P->Level->TimeSeconds, TCHAR_TO_ANSI(P->GetName()), (Dest - P->Location).Size(), P->Rotation.Yaw & 65535, P->GetStateFrame()->StateNode ? TCHAR_TO_ANSI(P->GetStateFrame()->StateNode->GetName()) : "-" );
	}
	void execPollMoveTo2( FFrame& Stack, RESULT_DECL )
	{
		APawn* P = Cast<APawn>( Stack.Object ); if( !P || !P->GetStateFrame() ) return;
		if( !P->moveToward( P->Destination ) ) return;
		P->GetStateFrame()->LatentAction = 0;
		if( NativeLog()>1 ) fprintf( stderr, "DS9Extras: %.2f %s MoveTo2 ends, %.0f left, yaw %d\n", P->Level->TimeSeconds, TCHAR_TO_ANSI(P->GetName()), (P->Destination - P->Location).Size(), P->Rotation.Yaw & 65535 );
	}

	// moveToward (0x10355be0) differs from UT's in one test: a pawn on its way to an item touches it within its radius and
	// max( 50, CollisionHeight ) up or down (UT: CollisionHeight). Added before 469e's poll of MoveToward (503).
	void execPollMoveToward( FFrame& Stack, RESULT_DECL )
	{
		APawn* P = Cast<APawn>( Stack.Object );
		if( P && P->Physics!=PHYS_Falling && P->MoveTarget && !P->MoveTarget->bDeleteMe && P->MoveTarget->IsA( AInventory::StaticClass() ) )
		{
			AActor* T = P->MoveTarget; const FVector D = P->Location - T->Location; const FLOAT Z = Abs( D.Z );
			if( Z>=P->CollisionHeight && Z<50.f && D.SizeSquared2D()<Square( P->CollisionRadius ) ) T->eventTouch( P );
		}
		(this->*GOrigPollMoveToward)( Stack, Result );
	}
	static Native GOrigPollMoveToward;

	// native(412) final function bool C3DBonedTrace( actor Target, out vector HitLocation, vector TraceStart, vector TraceEnd );
	void execC3DBonedTrace( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR(Target); P_GET_VECTOR_REF(Hit); P_GET_VECTOR(From); P_GET_VECTOR(To); P_FINISH;
		*(DWORD*)Result = 0;
	}
	// native(414) final function C3DDrawHelpObjects( canvas Canvas, texture Tex1 .. Tex7 );
	void execC3DDrawHelpObjects( FFrame& Stack, RESULT_DECL )
	{
		P_GET_OBJECT(UCanvas,Canvas);
		P_GET_OBJECT(UTexture,T1); P_GET_OBJECT(UTexture,T2); P_GET_OBJECT(UTexture,T3); P_GET_OBJECT(UTexture,T4);
		P_GET_OBJECT(UTexture,T5); P_GET_OBJECT(UTexture,T6); P_GET_OBJECT(UTexture,T7); P_FINISH;
	}

	// ---- PlayDialogLine
	void Event( const TCHAR* Name, void** Vals, INT N ) { FDialogEngine::CallRaw( this, Name, Vals, N ); }
	void EventName( const TCHAR* Name, const TCHAR* Value ) { FName N( Value ); void* V[] = { &N }; Event( Name, V, 1 ); }
	void EventStr( const TCHAR* Name, const FString& Value ) { FString S = Value; void* V[] = { &S }; Event( Name, V, 1 ); }
	UBOOL EventBool( const TCHAR* Name, FLOAT* F, FName* N )         // the parameters in order: a float, a name (NULL: none)
	{
		UFunction* Fn = FindFunction( FName( Name, FNAME_Find ) ); if( !Fn ) return 0;
		BYTE* Parms = (BYTE*)appAlloca( Fn->ParmsSize + 16 ); appMemzero( Parms, Fn->ParmsSize + 16 ); UBoolProperty* Ret = NULL;
		for( TFieldIterator<UProperty> It(Fn); It && (It->PropertyFlags & CPF_Parm); ++It )
		{
			if( It->PropertyFlags & CPF_ReturnParm ) Ret = Cast<UBoolProperty>( *It );
			else if( It->IsA( UFloatProperty::StaticClass() ) && F ) *(FLOAT*)(Parms + It->Offset) = *F;
			else if( It->IsA( UNameProperty::StaticClass() ) && N ) *(FName*)(Parms + It->Offset) = *N;
		}
		ProcessEvent( Fn, Parms );
		return Ret && (*(DWORD*)(Parms + Ret->Offset) & Ret->BitMask);
	}
	// "SPEAKER=text" commands: the speaker's name is the command, the text after '=' is shown
	UBOOL Says( const TCHAR** P, const TCHAR* Who )
	{
		if( !ParseCommand( P, Who ) ) return 0;
		EventName( TEXT("SetSpeaker"), Who ); EventStr( TEXT("DisplayText"), **P ? FString( *P+1 ) : FString() );
		return 1;
	}
	void DialogLine( const TCHAR* Line )
	{
		const TCHAR* P = Line; FString S; FLOAT F = 0.f;
		if( ParseCommand( &P, TEXT("CHECKIF") ) )
		{
			INT Was = -1; FString Class, Item; UBOOL Yes;                 // Was: -1 no TIMEPASSED or TOUCHINGCLASS
			if( Parse( P, TEXT("TIMEPASSED="), F ) ) Was = EventBool( TEXT("TimePassed"), &F, NULL );
			if( Parse( P, TEXT("TOUCHINGCLASS="), Class ) ) { FName N( *Class ); Was = EventBool( TEXT("TouchingClass"), NULL, &N ); }
			const UBOOL Ammo = Parse( P, TEXT("HASAMMO="), F ), HasItem = Parse( P, TEXT("ITEM="), Item );
			if( HasItem ) { FName N( *Item ); Yes = Ammo ? EventBool( TEXT("HasAmmo"), &F, &N ) : EventBool( TEXT("HasItem"), NULL, &N ); }
			else { if( Was<0 ) return; Yes = Was; }
			if( Parse( P, Yes ? TEXT("GOTO=") : TEXT("ELSE="), S ) ) EventStr( TEXT("SwitchSection"), S );
			return;
		}
		if( Parse( P, TEXT("GOTO="), S ) ) EventStr( TEXT("SwitchSection"), S );
		if( Parse( P, TEXT("BEAMIN="), S ) ) EventStr( TEXT("BeamDown"), S );
		if( Parse( P, TEXT("SPEAKER="), S ) ) EventName( TEXT("SetSpeaker"), *S );
		Says( &P, TEXT("PLAYER") ); Says( &P, TEXT("SISKO") ); Says( &P, TEXT("KIRA") ); Says( &P, TEXT("WORF") );
		Says( &P, TEXT("OBRIEN") ); Says( &P, TEXT("BASHIR") );
		if( Parse( P, TEXT("PAUSE="), F ) ) { void* V[] = { &F }; Event( TEXT("Pause"), V, 1 ); }
		if( Parse( P, TEXT("WAITAFTERSPEAKING="), F ) ) { void* V[] = { &F }; Event( TEXT("SetPauseDelay"), V, 1 ); }
		if( Parse( P, TEXT("EVENT="), S ) ) EventName( TEXT("SendEvent"), *S );
		if( ParseCommand( &P, TEXT("PRINT") ) ) EventStr( TEXT("DisplayText"), *P ? FString( P+1 ) : FString() );
		DWORD Delay = 0; UBOOL Plays = Parse( P, TEXT("PLAYNODELAY="), S );
		if( !Plays ) { Plays = Parse( P, TEXT("PLAY="), S ); Delay = 1; }
		if( Plays ) { void* V[] = { &S, &Delay }; Event( TEXT("TalkSound"), V, 2 ); }
	}
	// native(840) final function PlayDialogLine( String DialogName, Int Line );
	void execPlayDialogLine( FFrame& Stack, RESULT_DECL )
	{
		P_GET_STR(Section); P_GET_INT(Line); P_FINISH;
		AActor* A = (AActor*)this;
		UStrProperty* FP = FindField<UStrProperty>( GetClass(), TEXT("FileName") );
		FString File = FP ? *(FString*)((BYTE*)this + FP->Offset) : FString(); if( !File.Len() ) File = TEXT("DS9_Conversations.int");
		const INT Dot = File.InStr( TEXT(".") ); if( Dot>=0 ) File = File.Left( Dot );      // the original's StripExtension cuts at the first dot
		FDS9IntFile::FSection* Sec = DS9IntFile( File + TEXT(".int") )->Find( *Section );
		if( !Sec )
		{
			debugf( TEXT("DS9Extras: no dialogue [%s] in %s.int"), *Section, *File );
			if( A->XLevel ) A->XLevel->DestroyActor( A );
			return;
		}
		if( Line>=1 && Line<=Sec->Keys.Num() )
		{
			const FString L = Sec->Keys(Line-1) + TEXT("=") + Sec->Values(Line-1); DialogLine( *L );
		}
		else if( Line>Sec->Keys.Num() || !Sec->Keys.Num() ) Event( TEXT("DialogCompleted"), NULL, 0 );
	}

	// ---- CTVE_ModelTest
	// native(492) final function C3DGetNextClassProps( out Actor Act, out name ClassName, int Flags );
	// Original 0x10375350: at the first call every package of System is loaded and the actor classes of those packages whose default
	// mesh has C3D data are listed by name; then the next one (Flags: the next pawn). The original returns the class's defaults as the
	// actor; here a temporary object made from them (the collector must be able to mark what the script keeps).
	void execC3DGetNextClassProps( FFrame& Stack, RESULT_DECL )
	{
		P_GET_ACTOR_REF(Act); P_GET_NAME_REF(Name); P_GET_INT(Flags); P_FINISH;
		static TArray<FString> Names; static INT Cur = -1;
		if( Cur<0 )
		{
			TArray<FString> Pkgs; TArray<FString> Files = GFileManager->FindFiles( TEXT("../System/*.u"), 1, 0 );
			for( INT i=0; i<Files.Num(); i++ )
			{
				const FString Base = Files(i).Left( Files(i).Len()-2 );
				if( Base.Left(3)==TEXT("Nab") || !appStricmp( *Base, TEXT("Editor") ) ) continue;       // not the game's packages
				if( UObject::LoadPackage( NULL, *Files(i), LOAD_NoWarn ) ) Pkgs.AddItem( Base );
			}
			for( TObjectIterator<UClass> It; It; ++It )
			{
				if( !It->IsChildOf( AActor::StaticClass() ) || (It->ClassFlags & CLASS_Abstract) ) continue;
				AActor* D = (AActor*)It->GetDefaultActor(); if( !D || !D->Mesh || !C3DDataOf( D->Mesh ) ) continue;
				for( INT i=0; i<Pkgs.Num(); i++ ) if( !appStricmp( *Pkgs(i), It->GetOuter()->GetName() ) ) { Names.AddItem( It->GetPathName() ); break; }
			}
			for( INT i=1; i<Names.Num(); i++ ) for( INT j=i; j>0 && appStricmp( *Names(j), *Names(j-1) )<0; j-- ) Exchange( Names(j), Names(j-1) );
			Cur = 0;
			debugf( TEXT("DS9Extras: %i classes with C3D meshes"), Names.Num() );
		}
		else for( INT Tries=0; Tries<Names.Num(); Tries++ )
		{
			Cur = (Cur + 1) % Names.Num(); if( !Flags ) break;
			UClass* C = FindObject<UClass>( ANY_PACKAGE, *Names(Cur) ); if( C && C->IsChildOf( APawn::StaticClass() ) ) break;
		}
		UClass* C = Names.Num() ? FindObject<UClass>( NULL, *Names(Cur) ) : NULL; if( !C ) return;
		*Act = (AActor*)UObject::StaticConstructObject( C, UObject::GetTransientPackage() ); *Name = FName( *Names(Cur) );
	}
	// native(497) final function C3DThumbDebug( int Action );   Original 0x10374db0: a tool to adjust thumb bones in memory: 1 the next
	// bone, 2 and 3 its own axes turned by 5 degrees about Z (0x10483c90: matrix2 turned, and its vertices, keys and children turned back:
	// nothing moves, but 4 to 7 turn about the new axes: kept here as an angle), 4 to 7 its matrix2 turned by 5 degrees about Y or X, 8
	// logs the bones.
	void execC3DThumbDebug( FFrame& Stack, RESULT_DECL )
	{
		P_GET_INT(Action); P_FINISH;
		static const char* Bones[4] = { "Thumb1 L", "Thumb2 L", "Thumb1 R", "Thumb2 R" }; static INT Cur = 0;
		AActor* A = (AActor*)this; UC3DData* D = A->Mesh ? C3DDataOf( A->Mesh ) : NULL; if( !D || !D->Parse() ) return;
		if( Action==1 ) { Cur = (Cur + 1) & 3; return; }
		struct FTwist { UC3DData* Data; DOUBLE Angle[4]; static FC3DM Z( DOUBLE a ) { FC3DM M = C3DIdent(); M.R[0] = M.R[4] = appCos( a ); M.R[1] = -appSin( a ); M.R[3] = appSin( a ); return M; } };
		static TArray<FTwist> Twists; INT t = 0; while( t<Twists.Num() && Twists(t).Data!=D ) t++;
		if( t==Twists.Num() ) { Twists.AddZeroed(); Twists(t).Data = D; }
		if( Action==2 || Action==3 ) { Twists(t).Angle[Cur] += (Action==3 ? -1. : 1.) * 0.0872664600610733; return; }
		if( Action==8 )
		{
			for( INT i=0; i<4; i++ )
			{
				const INT k = D->BoneIndex( Bones[i] ); if( k<0 ) continue; const FC3DM M = D->Bones(k).M2 * FTwist::Z( Twists(t).Angle[i] );
				debugf( TEXT("%s: %f %f %f / %f %f %f / %f %f %f / %f %f %f"), ANSI_TO_TCHAR( Bones[i] ), M.R[0], M.R[1], M.R[2], M.R[3], M.R[4], M.R[5], M.R[6], M.R[7], M.R[8], M.T[0], M.T[1], M.T[2] );
			}
			return;
		}
		const INT k = D->BoneIndex( Bones[Cur] ); if( k<0 || Action<4 || Action>7 ) return;
		const DOUBLE a = (Action & 1 ? -1. : 1.) * 0.0872664600610733, c = appCos( a ), s = appSin( a );
		FC3DM R; appMemzero( &R, sizeof(R) ); R.R[0] = R.R[4] = R.R[8] = 1.;
		if( Action<6 ) { R.R[0] = c; R.R[2] = s; R.R[6] = -s; R.R[8] = c; }            // about Y
		else { R.R[4] = c; R.R[5] = -s; R.R[7] = s; R.R[8] = c; }                      // about X
		D->Bones(k).M2 = D->Bones(k).M2 * FTwist::Z( Twists(t).Angle[Cur] ) * R * FTwist::Z( -Twists(t).Angle[Cur] );
		for( INT i=0; i<D->Bones.Num(); i++ ) D->Bones(i).Bind = D->Bones(i).Parent<0 ? D->Bones(i).M2 : D->Bones(D->Bones(i).Parent).Bind * D->Bones(i).M2;
	}
};
// Live MultiMesh elements of a level's actors (saving and loading, DS9_NATIVE_LOG).
static void DS9LogMultiMeshes( ULevel* Level, const TCHAR* When )
{
	const FMMVars* V = MMVars(); if( !V ) return; INT Heads = 0, Live = 0; FLOAT Sum = 0.f;
	for( INT i=0; i<Level->Actors.Num(); i++ )
	{
		AActor* A = Level->Actors(i); if( !A || A->bDeleteMe ) continue;
		UObject* H = MMHead( V, A ); if( !H ) continue; Heads++;
		INT n = 0; for( UObject* E = MMNext( V, H ); MMLive( V, E ) && n<10000; E = MMNext( V, E ), n++ ) { const FVector& L = MMField<FVector>( E, V->Location ); Sum += L.X + L.Y + L.Z; }
		Live += n;
	}
	debugf( TEXT("DS9SaveState: MultiMesh %s: %i actors with a list, %i live elements, sum of places %.1f"), When, Heads, Live, Sum );
}
// Testing aid: DS9_AI_STATE="<State>:<Label>:<seconds>" puts every living AI pawn into that state once, that long into each level.
static void DS9ForceAiState( ULevel* Level )
{
	static const char* Spec = getenv( "DS9_AI_STATE" ); if( !Spec ) return;
	char State[64] = "", Label[64] = ""; FLOAT At = 30.f; if( sscanf( Spec, "%63[^:]:%63[^:]:%f", State, Label, &At )<2 ) return;
	static ULevel* Done = NULL; if( Done==Level || !Level->GetLevelInfo() || Level->GetLevelInfo()->TimeSeconds<At || !DS9IsPlayersLevel( Level ) ) return;
	Done = Level; UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("CTV_AiPawn") ); fprintf( stderr, "DS9_AI_STATE: level time %.1f, class %s\n", Level->GetLevelInfo()->TimeSeconds, C ? "found" : "missing" ); if( !C ) return;
	for( INT i=0; i<Level->Actors.Num(); i++ )
	{
		APawn* P = Cast<APawn>( Level->Actors(i) ); if( !P || P->bDeleteMe || !P->IsA( C ) || P->Health<=0 ) continue;
		const INT G = (INT)P->GotoState( FName( ANSI_TO_TCHAR( State ) ) ); const UBOOL L = P->GotoLabel( FName( ANSI_TO_TCHAR( Label ) ) );
		fprintf( stderr, "DS9_AI_STATE: %s to %s (%d) label %s (%d)\n", TCHAR_TO_ANSI(P->GetName()), State, G, Label, (INT)L );
	}
}
#define DS9_EXTRA_IMPLEMENTED(n,func) static BYTE GDS9Extra##n = GRegisterNative( n, (Native)&FDS9ExtraNatives::func );
Native FDS9ExtraNatives::GOrigPollMoveToward = NULL;
__attribute__((constructor)) static void DS9ExtrasInit() { FDS9ExtraNatives::GOrigPollMoveToward = GNatives[503]; GNatives[503] = (Native)&FDS9ExtraNatives::execPollMoveToward; }
DS9_EXTRA_IMPLEMENTED(412,execC3DBonedTrace)
DS9_EXTRA_IMPLEMENTED(414,execC3DDrawHelpObjects)
DS9_EXTRA_IMPLEMENTED(492,execC3DGetNextClassProps)
DS9_EXTRA_IMPLEMENTED(497,execC3DThumbDebug)
DS9_EXTRA_IMPLEMENTED(582,execPollMoveTo2)
DS9_EXTRA_IMPLEMENTED(583,execMoveTo2)
DS9_EXTRA_IMPLEMENTED(840,execPlayDialogLine)
