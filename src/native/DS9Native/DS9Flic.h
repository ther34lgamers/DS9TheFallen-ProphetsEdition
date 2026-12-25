/*=============================================================================
	DS9Flic.h: FliTexture, the game's FLIC-animated texture (HUD gauges, locks, consoles,
	animated wall textures; 793 FLIC objects across the install).

	The original (Engine.dll):
	* UFliTexture::Serialize (0x1045dd90): UTexture::Serialize, the floats Length (+0xc4) and
	  Rate (+0xd0), then the FLIC player of the C3DFLIC object in Flic (0x104b5bd0): ushort
	  frames, width, height, (one more ushort); int size; size bytes of FLIC frame chunks (the
	  file header is gone: the stream starts with frame 1); int target mode (1 = own buffer,
	  then width x height bytes); int palette mode (1 = own palette, then 0x300 bytes). On
	  load it Inits the texture to the powers of two that hold the FLIC.
	* UFliTexture::PostLoad (0x1045d9d0) points the player at Mips(0) (stride USize) and the
	  palette's colours (FColor, alpha 255); Init (0x1045d8e0) sets Length = frames / 30.
	* UFliTexture::Tick (0x1045daf0): re-targets and shows frame 1 when the mip or palette
	  moved (FrameTime 0, FrameNum 1); with Mode Once or Loop: FrameTime += dt x Rate (a dt of
	  Length or more counts as 0); at Length Once stops (FrameTime 0, Mode Stop, and with
	  bFinishAtEnd stays on the last frame), Loop wraps (fmod); the wanted frame is
	  1 + trunc(FrameTime x 30) and the player steps forward to it, wrapping through the ring
	  frame. Each step decodes one FLIC frame (0x104b5a60: chunk 0xF1FA with sub-chunks
	  4 COLOR_256 (0x104b5650), 7 DELTA_FLC (0x104b5920), 12 DELTA_FLI (0x104b5810, signed
	  skip bytes), 15 BYTE_RUN (0x104b5730), 16 FLI_COPY (0x104b5b80)); after the last frame
	  it continues from frame 2 (the stream's first frame is skipped).

	Here: the converter (tools/convert_pkg.py) moves the bytes after the texture part into a
	companion object of class Engine.FliData (same name and outer as the texture, the C3DData
	pattern); FliTexture objects get this C++ class (the script class is `native noexport`),
	(or in the package "<its package>Fli": Engine's bubbles, tools/engine_flics.py), which finds its FliData on its first Tick (not at load: the asset commandlet must save
	textures unchanged), Inits the texture if needed and decodes into Mips(0) and the palette,
	counting RealtimeChangeCount up so 469e's devices upload the new frame.
=============================================================================*/

class UFliData : public UObject
{
	DECLARE_CLASS(UFliData,UObject,0,Engine)
	INT Format; TArray<BYTE> Data;
	UFliData() : Format(1) {}
	void Serialize( FArchive& Ar ) { UObject::Serialize( Ar ); Ar << Format << Data; }
};
IMPLEMENT_CLASS(UFliData);
MAC_MODULE_CLASS(UFliData);

struct FFliVars { INT Length, FrameTime, FrameNum, Rate, Mode, FinishAtEnd, DoInitialise; UBOOL Ok; };
static const FFliVars* FliVars( UClass* C )
{
	static FFliVars F; static UBOOL Tried = 0;
	if( !Tried )
	{
		Tried = 1; F.Ok = 1;
		struct L { static INT Off( FFliVars& F, UClass* C, const TCHAR* N ) {
			UProperty* P = FindField<UProperty>( C, N ); if( !P ) { F.Ok = 0; fprintf( stderr, "DS9Flic: no FliTexture.%ls\n", N ); return 0; } return P->Offset; } };
		F.Length = L::Off( F, C, TEXT("Length") ); F.FrameTime = L::Off( F, C, TEXT("FrameTime") ); F.FrameNum = L::Off( F, C, TEXT("FrameNum") );
		F.Rate = L::Off( F, C, TEXT("Rate") ); F.Mode = L::Off( F, C, TEXT("Mode") ); F.FinishAtEnd = L::Off( F, C, TEXT("bFinishAtEnd") );
		F.DoInitialise = L::Off( F, C, TEXT("bDoInitialise") );
	}
	return F.Ok ? &F : NULL;
}

// The FLIC player (the original's C3DFLIC native part), on top of a FliData blob.
struct FFliPlayer
{
	INT Frames, Width, Height, Current; const BYTE* Start; const BYTE* End; const BYTE* P;
	BYTE* Target; INT Stride; FColor* Palette;
	UBOOL Ok;
	FFliPlayer() : Frames(0), Width(0), Height(0), Current(0), Start(NULL), End(NULL), P(NULL), Target(NULL), Stride(0), Palette(NULL), Ok(0) {}
	// blob: float Length, float Rate, ushort frames, width, height, x, int size, size bytes, ...
	UBOOL Open( const TArray<BYTE>& Blob )
	{
		Ok = 0; if( Blob.Num()<8 + 8 + 4 ) return 0;
		const BYTE* B = &Blob(0) + 8;
		Frames = *(const _WORD*)(B + 0); Width = *(const _WORD*)(B + 2); Height = *(const _WORD*)(B + 4);
		INT Size = *(const INT*)(B + 8);
		if( Size<=0 || 8 + 12 + Size>Blob.Num() || !Width || !Height ) return 0;
		Start = B + 12; End = Start + Size; P = Start; Current = 0;
		return Ok = 1;
	}
	static INT I16( const BYTE* Q ) { return *(const SWORD*)Q; }
	static INT U16( const BYTE* Q ) { return *(const _WORD*)Q; }
	static INT I32( const BYTE* Q ) { return *(const INT*)Q; }
	UBOOL Inside( const BYTE* Q, INT N ) const { return Q>=Start && Q + N<=End; }
	BYTE* Row( INT y ) { return (y>=0 && y<Height) ? Target + y * Stride : NULL; }
	void Color256( const BYTE* Q, const BYTE* QEnd )
	{
		INT Packets = (SBYTE)Q[0]; Q += 2; INT Index = 0;     // the original reads the packet count as a signed byte
		for( ; Packets>0 && Q + 2<=QEnd; Packets-- )
		{
			Index += (SBYTE)Q[0]; INT N = Q[1]; Q += 2; if( N==0 ) N = 256;
			for( INT i=0; i<N && Q + 3<=QEnd; i++, Index++, Q += 3 )
				if( Palette && Index>=0 && Index<256 ) { FColor& C = Palette[Index]; C.R = Q[0]; C.G = Q[1]; C.B = Q[2]; C.A = 255; }
		}
	}
	void ByteRun( const BYTE* Q, const BYTE* QEnd )
	{
		for( INT y=0; y<Height; y++ )
		{
			BYTE* R = Row( y ); INT x = 0; if( Q>=QEnd ) return;
			INT Packets = (SBYTE)*Q++;
			for( ; Packets>0 && Q<QEnd; Packets-- )
			{
				INT C = (SBYTE)*Q++;
				if( C<0 ) { for( INT i=0; i<-C && Q<QEnd; i++, Q++ ) { if( x<Width ) R[x] = *Q; x++; } }
				else { BYTE V = Q<QEnd ? *Q : 0; Q++; for( INT i=0; i<C; i++ ) { if( x<Width ) R[x] = V; x++; } }
			}
		}
	}
	void DeltaFli( const BYTE* Q, const BYTE* QEnd )
	{
		while( Q + 4<=QEnd )
		{
			INT y = I16( Q ), Lines = I16( Q + 2 ); Q += 4;
			for( INT l=0; l<Lines && Q<QEnd; l++, y++ )
			{
				BYTE* R = Row( y ); INT x = 0; INT Packets = *Q++;
				for( INT k=0; k<Packets && Q + 2<=QEnd; k++ )
				{
					x += (SBYTE)Q[0]; INT C = (SBYTE)Q[1]; Q += 2;
					if( C>0 ) { for( INT i=0; i<C && Q<QEnd; i++, Q++, x++ ) if( R && x>=0 && x<Width ) R[x] = *Q; }
					else if( C<0 ) { BYTE V = Q<QEnd ? *Q : 0; Q++; for( INT i=0; i<-C; i++, x++ ) if( R && x>=0 && x<Width ) R[x] = V; }
				}
			}
		}
	}
	void DeltaFlc( const BYTE* Q, const BYTE* QEnd )
	{
		if( Q + 2>QEnd ) return;
		INT Lines = I16( Q ); Q += 2; INT y = 0;
		for( ; Lines>0 && Q + 2<=QEnd; Lines-- )
		{
			INT W = I16( Q ); Q += 2;
			while( (W & 0xC000)==0xC000 && Q + 2<=QEnd ) { y -= (SWORD)W; W = I16( Q ); Q += 2; }   // skip lines (W negative)
			INT Packets = W, Last = -1;
			if( (SWORD)W<0 ) { Last = W & 0xFF; Packets = I16( Q ); Q += 2; }                      // last byte of an odd-width line
			BYTE* R = Row( y ); INT x = 0;
			for( ; Packets>0 && Q + 2<=QEnd; Packets-- )
			{
				x += Q[0]; INT C = (SBYTE)Q[1]; Q += 2;
				if( C>0 ) { for( INT i=0; i<C && Q + 2<=QEnd; i++, Q += 2, x += 2 ) if( R && x>=0 && x + 1<Width ) { R[x] = Q[0]; R[x + 1] = Q[1]; } }
				else if( C<0 ) { BYTE A = Q[0], B = Q + 1<QEnd ? Q[1] : 0; Q += 2; for( INT i=0; i<-C; i++, x += 2 ) if( R && x>=0 && x + 1<Width ) { R[x] = A; R[x + 1] = B; } }
			}
			if( Last>=0 && R && x>=0 && x<Width ) R[x] = (BYTE)Last;
			y++;
		}
	}
	void Copy( const BYTE* Q, const BYTE* QEnd )
	{
		for( INT y=0; y<Height; y++ ) { BYTE* R = Row( y ); for( INT x=0; x<Width && Q<QEnd; x++ ) R[x] = *Q++; }
	}
	// One frame (0x104b5a60).
	void Step()
	{
		if( !Ok || !Target ) return;
		if( !Inside( P, 16 ) ) { P = Start; Current = 0; }
		const BYTE* F = P; INT FrameSize = I32( F );
		Current++;
		if( (_WORD)U16( F + 4 )==0xF1FA )
		{
			INT Chunks = U16( F + 6 ); const BYTE* C = F + 16; const BYTE* FEnd = F + FrameSize;
			for( INT k=0; k<Chunks && C + 6<=FEnd && Inside( C, 6 ); k++ )
			{
				INT Size = I32( C ), Type = U16( C + 4 ); const BYTE* D = C + 6; const BYTE* DEnd = Min( C + Size, End );
				switch( Type )
				{
					case 4: Color256( D, DEnd ); break;
					case 7: DeltaFlc( D, DEnd ); break;
					case 12: DeltaFli( D, DEnd ); break;
					case 15: ByteRun( D, DEnd ); break;
					case 16: Copy( D, DEnd ); break;
				}
				if( Size<=0 ) break;
				C += Size;
			}
		}
		P = F + (FrameSize>0 ? FrameSize : 16);
		if( Current>Frames )                                 // after the last frame: from frame 2 (the first is skipped)
		{
			Current = 1; P = Start + I32( Start );
		}
	}
};

// Per-texture state (no C++ members: the script class's variables follow UTexture directly).
struct FFliState { FFliPlayer* Player; UFliData* Data; BYTE* LastTarget; FColor* LastPalette; };
static TMap<TDS9Key<UObject>,FFliState> GFliStates;

class UFliTexture : public UTexture
{
	DECLARE_CLASS(UFliTexture,UTexture,0,Engine)
	UFliTexture() {}
	void Tick( FLOAT DeltaSeconds )
	{
		UTexture::Tick( DeltaSeconds );
		const FFliVars* V = FliVars( GetClass() ); if( !V ) return;
		FFliState* S = GFliStates.Find( this );
		if( !S )
		{
			FFliState New; New.Player = NULL; New.LastTarget = NULL; New.LastPalette = NULL;
			New.Data = (UFliData*)UObject::StaticFindObject( UFliData::StaticClass(), GetOuter(), GetName() );
			if( !New.Data && GetLinker() ) New.Data = (UFliData*)UObject::StaticLoadObject( UFliData::StaticClass(), GetOuter(), GetName(), NULL, LOAD_NoWarn | LOAD_Quiet, NULL );
			// a texture of a package compiled from scripts (Engine's bubbles) keeps its FLIC data in "<package>Fli"
			// (tools/engine_flics.py writes EngineFli.u)
			if( !New.Data )
			{
				UObject* Top = this; while( Top->GetOuter() ) Top = Top->GetOuter();
				New.Data = (UFliData*)UObject::StaticLoadObject( UFliData::StaticClass(), NULL, *FString::Printf( TEXT("%sFli.%s"), Top->GetName(), GetName() ), NULL, LOAD_NoWarn | LOAD_Quiet, NULL );
				if( New.Data && NativeLog() ) fprintf( stderr, "DS9Flic: %ls plays %ls\n", GetPathName(), New.Data->GetPathName() );
			}
			if( New.Data ) { New.Data->AddToRoot(); New.Player = new FFliPlayer; if( !New.Player->Open( New.Data->Data ) ) { delete New.Player; New.Player = NULL; } }
			if( New.Player )
			{
				INT U = 1, Ub = 0, Vv = 1, Vb = 0;
				while( Ub<8 && U<New.Player->Width ) { U *= 2; Ub++; }
				while( Vb<8 && Vv<New.Player->Height ) { Vv *= 2; Vb++; }
				if( USize!=U || VSize!=Vv || !Mips.Num() ) Init( U, Vv );
				*(FLOAT*)((BYTE*)this + V->Length) = New.Player->Frames * 0.033333335f;
				bRealtime = 1;
				if( NativeLog() ) fprintf( stderr, "DS9Flic: %ls: %d frames %dx%d in %dx%d\n", GetPathName(), New.Player->Frames, New.Player->Width, New.Player->Height, USize, VSize );
			}
			else if( NativeLog() ) fprintf( stderr, "DS9Flic: %ls: no FLIC data\n", GetPathName() );
			GFliStates.Set( this, New ); S = GFliStates.Find( this );
		}
		FFliPlayer* Player = S->Player;
		if( !Player || !Mips.Num() || !Palette ) return;
		Mips(0).DataArray.Load(); if( Mips(0).DataArray.Num()<USize * VSize ) return;
		if( Palette->Colors.Num()<256 ) Palette->Colors.AddZeroed( 256 - Palette->Colors.Num() );
		FLOAT& FrameTime = *(FLOAT*)((BYTE*)this + V->FrameTime); INT& FrameNum = *(INT*)((BYTE*)this + V->FrameNum);
		FLOAT Length = *(FLOAT*)((BYTE*)this + V->Length), Rate = *(FLOAT*)((BYTE*)this + V->Rate);
		BYTE& Mode = *((BYTE*)this + V->Mode); INT& DoInit = *(INT*)((BYTE*)this + V->DoInitialise);
		UBOOL Changed = 0;
		if( DeltaSeconds>=Length ) DeltaSeconds = 0.f;
		BYTE* Target = &Mips(0).DataArray(0); FColor* Pal = &Palette->Colors(0);
		if( Target!=S->LastTarget || Pal!=S->LastPalette )
		{
			FrameTime = 0.f; FrameNum = 1; Player->Target = Target; Player->Stride = USize; Player->Palette = Pal;
			Player->P = Player->Start; Player->Current = 0; S->LastTarget = Target; S->LastPalette = Pal; DoInit = 1;
		}
		if( DoInit ) { Player->Step(); DoInit = 0; Changed = 1; }
		if( Mode==1 || Mode==2 )
		{
			UBOOL Finish = 0;
			FLOAT T = DeltaSeconds * Rate + FrameTime; FrameTime = T;
			if( Length<=T )
			{
				if( Mode==1 ) { FrameTime = 0.f; Mode = 0; if( *(INT*)((BYTE*)this + V->FinishAtEnd) ) Finish = 1; }
				else FrameTime = (FLOAT)appFmod( T, Length );
			}
			INT Want = 1 + (INT)(FrameTime * 30.0);
			INT Steps = Want>=FrameNum ? Want - FrameNum : Player->Frames - FrameNum + Want;
			FrameNum = Want;
			if( Finish && Steps>0 ) { Steps--; FrameNum--; }
			for( INT i=0; i<Steps; i++ ) Player->Step();
			if( Steps>0 ) Changed = 1;
		}
		if( Changed ) { bRealtimeChanged = 1; RealtimeChangeCount++; }
	}
	void Destroy()
	{
		FFliState* S = GFliStates.Find( this );
		if( S ) { if( S->Player ) delete S->Player; GFliStates.Remove( this ); }
		UTexture::Destroy();
	}
};
IMPLEMENT_CLASS(UFliTexture);
MAC_MODULE_CLASS(UFliTexture);

// ucc Engine.DS9FliCheck <Package.Texture> ...: loads each FLIC texture as the game does, ticks it for two seconds and reports
// its class, whether its FLIC data was found and how many times the picture changed (a check for the build: Engine's bubbles
// are FliTextures only after tools/engine_flics.py, their data in EngineFli.u).
class UDS9FliCheckCommandlet : public UCommandlet
{
	DECLARE_CLASS(UDS9FliCheckCommandlet,UCommandlet,CLASS_Transient,Engine)
	void StaticConstructor() { LogToStdout = 1; IsClient = 0; IsEditor = 1; IsServer = 0; LazyLoad = 0; ShowErrorCount = 1; }
	INT Main( const TCHAR* Parms )
	{
		FString Name; INT Bad = 0;
		while( ParseToken( Parms, Name, 0 ) )
		{
			if( Name.Left( 1 )==TEXT("-") || Name.InStr( TEXT("=") )>=0 ) continue;          // the command line's switches
			UTexture* T = (UTexture*)StaticLoadObject( UTexture::StaticClass(), NULL, *Name, NULL, LOAD_NoWarn, NULL );
			if( !T ) { GWarn->Logf( TEXT("DS9FliCheck %s: not found"), *Name ); Bad++; continue; }
			INT Changes = 0; TArray<BYTE> Last;
			for( INT i=0; i<40; i++ )
			{
				T->Tick( 0.05f );
				if( T->Mips.Num() ) { T->Mips(0).DataArray.Load(); if( Last.Num() && appMemcmp( &Last(0), &T->Mips(0).DataArray(0), Last.Num() ) ) Changes++; Last = T->Mips(0).DataArray; }
			}
			FFliState* S = GFliStates.Find( T );
			GWarn->Logf( TEXT("DS9FliCheck %s: class %s, %s, %ix%i, %i picture changes in 2 s"), *Name, T->GetClass()->GetName(),
				S && S->Data ? *FString::Printf( TEXT("FLIC data %s (%i frames)"), S->Data->GetPathName(), S->Player ? S->Player->Frames : 0 ) : TEXT("NO FLIC data"), T->USize, T->VSize, Changes );
			if( !S || !S->Player || !Changes ) Bad++;
		}
		GIsRequestingExit = 1;
		return Bad ? 1 : 0;
	}
};
IMPLEMENT_CLASS(UDS9FliCheckCommandlet);
MAC_MODULE_CLASS(UDS9FliCheckCommandlet);
