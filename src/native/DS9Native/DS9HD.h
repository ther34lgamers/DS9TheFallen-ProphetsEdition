/*=============================================================================
	DS9HD.h: the larger textures (docs/TEXTURE_DETAIL.md). tools/gen_hd.py makes NabHD_<texture package>[_n].u and
	DS9HD.txt from the player's install ("Package.Group.Name=NabHD_Package.Group.Name;masked"): each a texture whose
	CompMips hold the picture 4 (or 2) times larger as BC1, or BC3 where the original is masked. Here each loaded
	texture the table names gets those CompMips as its own, with their format and bHasComp: 469e's UTexture::Lock then
	serves them in place of the P8 mips and scales by Mips(0).USize / CompMips(0).USize, so every surface and mesh
	keeps its mapping (the mechanism NAB's 2x logos and the normal map packages rely on). Swept from the level tick
	as the materials are (DS9Materials.h): at a new level, then once a second (skins of actors that arrive later).
	Options > Video > Larger Textures (Engine.DS9Settings.bLargerTextures) switches it, in a running level too;
	DS9_HD=0 in the environment: off whatever the setting.
	No table (the pack not made): nothing happens. Render devices that cannot draw BC formats decode them (NabGpuDrv)
	or are served the P8 mips by the engine.
=============================================================================*/

struct FDS9HDEntry { FString Key, Pic; UBOOL Failed; };
static TArray<FDS9HDEntry> GHD;
static std::unordered_multimap<DWORD, INT> GHDIndex;
INT GDS9TourHD = -1;                                                              // DS9_TOUR_AB=5 (DS9Dialog.h): -1 = the setting

static void DS9HDLoadTable()
{
	FString Text;
	if( !appLoadFileToString( Text, TEXT("../System/DS9HD.txt") ) && !appLoadFileToString( Text, TEXT("DS9HD.txt") ) ) return;
	for( const TCHAR* P=*Text; *P; )
	{
		const TCHAR* E = P; while( *E && *E!='\n' && *E!='\r' ) E++;
		TCHAR Buf[512]; INT L = Min<INT>( E - P, 511 ); appMemcpy( Buf, P, L * sizeof(TCHAR) ); Buf[L] = 0;
		P = E; while( *P=='\n' || *P=='\r' ) P++;
		FString Line( Buf ); INT Eq = Line.InStr( TEXT("=") ); if( Eq<=0 || Buf[0]=='#' ) continue;
		FDS9HDEntry* M = new(GHD) FDS9HDEntry; M->Key = Line.Left( Eq ); M->Failed = 0;
		FString Rest = Line.Mid( Eq + 1 ); INT S = Rest.InStr( TEXT(";") ); M->Pic = S>=0 ? Rest.Left( S ) : Rest;
		GHDIndex.insert( std::make_pair( (DWORD)appStrihash( *M->Key ), GHD.Num() - 1 ) );
	}
	debugf( TEXT("DS9HD: %i textures in the table"), GHD.Num() );
}

static FDS9HDEntry* DS9HDFind( UTexture* T )
{
	FString Path = T->GetPathName(); DWORD H = appStrihash( *Path );
	std::pair<std::unordered_multimap<DWORD, INT>::iterator, std::unordered_multimap<DWORD, INT>::iterator> R = GHDIndex.equal_range( H );
	for( ; R.first!=R.second; ++R.first ) if( appStricmp( *GHD( R.first->second ).Key, *Path )==0 ) return &GHD( R.first->second );
	return NULL;
}

// T's larger picture: HD's CompMips copied to T's (HD keeps its own: another texture may never share them, but the
// package stays loaded and a level change collects what is unused). 1 when done.
static UBOOL DS9HDInstall( UTexture* T, UTexture* HD )
{
	if( T->bHasComp || T->CompMips.Num() || !HD->bHasComp || !HD->CompMips.Num() || !T->Mips.Num() ) return 0;
	INT TU = T->Mips(0).USize, TV = T->Mips(0).VSize, HU = HD->CompMips(0).USize, HV = HD->CompMips(0).VSize;
	if( TU<=0 || TV<=0 || HU % TU || HV % TV || HU / TU != HV / TV || HU / TU < 2 || HU / TU > 8 )
	{
		static INT Warned = 0; if( Warned++<5 ) debugf( TEXT("DS9HD: %s skipped (%ix%i for %ix%i)"), HD->GetPathName(), HU, HV, TU, TV );
		return 0;
	}
	T->CompMips.Empty( HD->CompMips.Num() );                                        // room for all at once: the entries must never move (below)
	for( INT i=0; i<HD->CompMips.Num(); i++ )
	{
		FMipmap& S = HD->CompMips(i); S.DataArray.Load(); if( !S.DataArray.Num() ) break;
		FMipmap* M = new(T->CompMips) FMipmap( S.UBits, S.VBits, S.DataArray.Num() );
		M->USize = S.USize; M->VSize = S.VSize;                                     // (not powers of two's worth of bytes: block formats)
		appMemcpy( &M->DataArray(0), &S.DataArray(0), S.DataArray.Num() ); M->DataPtr = &M->DataArray(0);
	}
	if( !T->CompMips.Num() ) return 0;
	T->CompFormat = HD->CompFormat; T->bHasComp = 1; T->bRealtimeChanged = 1; T->RealtimeChangeCount++;
	return 1;
}

// Engine.DS9Settings.bLargerTextures (Options > Video > Larger Textures); DS9_HD=0 in the environment: off whatever the setting
static UBOOL DS9HDSetting()
{
	static UClass* C = NULL; static UBoolProperty* On = NULL;
	static INT Env = -1; if( Env<0 ) Env = getenv( "DS9_HD" ) && atoi( getenv( "DS9_HD" ) )==0 ? 0 : 1;
	if( GDS9TourHD>=0 ) return GDS9TourHD;
	if( !C ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("DS9Settings") ); if( C ) On = FindField<UBoolProperty>( C, TEXT("bLargerTextures") ); }
	UObject* D = C ? C->GetDefaultObject() : NULL;
	return Env && (!D || !On || (*(DWORD*)((BYTE*)D + On->Offset) & On->BitMask));
}

static void DS9HDTick( ULevel* Level )
{
	static ULevel* Last = NULL; static INT Was = -1, Tried = 0; static DOUBLE Next = 0.0;
	UClient* Client = Level->Engine ? Level->Engine->Client : NULL;                    // the level on the screen only, as the materials
	if( !Client || !Client->Viewports.Num() || !Client->Viewports(0)->Actor || Client->Viewports(0)->Actor->XLevel!=Level ) return;
	if( !Tried ) { Tried = 1; DS9HDLoadTable(); }
	if( !GHD.Num() ) return;
	INT On = DS9HDSetting() ? 1 : 0; DOUBLE Now = appSeconds().GetDouble();
	if( Level==Last && On==Was && Now<Next ) return;
	UBOOL Report = Level!=Last || On!=Was, Idle = !On && Was!=1; Last = Level; Was = On; Next = Now + 1.0;
	if( Idle ) return;
	INT Given = 0, Taken = 0; QWORD Bytes = 0;
	for( FObjectIterator It; It; ++It )
	{
		if( !It->IsA( UTexture::StaticClass() ) ) continue;
		UTexture* T = (UTexture*)*It;
		if( !On )
		{
			// Off: only the flag goes; the larger mips stay where they are. Something keeps a locked FTextureInfo of a mesh's skin
			// across frames, and that holds pointers to the texture's mip entries: emptying CompMips here left them pointing at freed
			// memory, and the next upload read nonsense sizes ("Encountered oversize texture PLYR.Skins.Tex_DS9_Worf_1 without
			// sufficient mipmaps": XOpenGL's chequerboard on the player's uniform after off and on inside a level, 2026-11-30).
			if( T->bHasComp && T->CompMips.Num() && T->Mips.Num() && T->CompMips(0).USize>T->Mips(0).USize && DS9HDFind( T ) )
			{	T->bHasComp = 0; T->bRealtimeChanged = 1; T->RealtimeChangeCount++; Taken++; }
			continue;
		}
		if( T->bHasComp ) continue;
		if( T->CompMips.Num() )                                                        // ours from before, switched off: on again
		{
			if( T->Mips.Num() && T->CompMips(0).USize>T->Mips(0).USize && DS9HDFind( T ) )
			{	T->bHasComp = 1; T->bRealtimeChanged = 1; T->RealtimeChangeCount++; Given++; }
			continue;
		}
		FDS9HDEntry* M = DS9HDFind( T ); if( !M || M->Failed ) continue;
		UTexture* HD = Cast<UTexture>( UObject::StaticLoadObject( UTexture::StaticClass(), NULL, *M->Pic, NULL, LOAD_NoWarn | LOAD_Quiet, NULL ) );
		if( !HD ) { M->Failed = 1; continue; }                                         // its package is missing: not tried again
		if( DS9HDInstall( T, HD ) ) { Given++; for( INT i=0; i<T->CompMips.Num(); i++ ) Bytes += T->CompMips(i).DataArray.Num(); }
		else M->Failed = 1;
	}
	// a texture the render device has drawn already is in its cache at the old size: the cache is emptied (the device loads what it draws again)
	static INT FlushMode = getenv( "DS9_HD_FLUSH" ) ? atoi( getenv( "DS9_HD_FLUSH" ) ) : 1;       // (experiment: 0 none, 1 Flush(1), 2 Flush(0))
	if( (Given || Taken) && Client->Viewports(0)->RenDev && FlushMode ) Client->Viewports(0)->RenDev->Flush( FlushMode==1 );
	if( Given || Taken || Report ) debugf( TEXT("DS9HD: %i textures got their larger pictures (%i MB), %i lost them (%s)"), Given, (INT)(Bytes >> 20), Taken, Level->GetOuter() ? Level->GetOuter()->GetName() : TEXT("?") );
}
