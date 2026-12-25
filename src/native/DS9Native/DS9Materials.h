/*=============================================================================
	DS9Materials.h: the materials layer (normal maps and reflections), after NAB RePumped's and Unreal Gold's.
	tools/gen_materials.py makes NabNrm_<texture package>.u and DS9Materials.txt from the player's install; here each
	loaded texture the table names gets its normal map as BumpMap, with the reflection values in the map's Specular
	(strength), Diffuse (gloss / 16) and Alpha (1 - metal), which the patched XOpenGLDrv (tools/patch_xopengl.py) and
	NabGpuDrv read. Other render devices ignore BumpMap. Swept from the level tick: at a new level, then once a second
	(skins of actors that arrive later); Engine.DS9Settings.bMaterials (Options > Video) takes the maps off and puts
	them back at once. DS9_MATERIALS=0 in the environment: off. No table (materials not made): nothing happens.
	Textures of the class skin (faces and hands) get none, whatever the table says (tables made before 2026-12-02 list
	them): a normal map made from a face's painted shading turned that shading into relief, which greyed the skin and left
	blotches (O'Brien's and Jadzia's faces in CM01a_SW, NabGpuDrv and XOpenGL).
=============================================================================*/
#include <unordered_map>

struct FDS9Material { FString Key, Map; FLOAT Spec, Gloss, Metal; UBOOL Failed; };
static TArray<FDS9Material> GMaterials;
static std::unordered_multimap<DWORD, INT> GMaterialIndex;

static void DS9MaterialsLoadTable()
{
	FString Text;
	if( !appLoadFileToString( Text, TEXT("../System/DS9Materials.txt") ) && !appLoadFileToString( Text, TEXT("DS9Materials.txt") ) ) return;
	for( const TCHAR* P=*Text; *P; )
	{
		const TCHAR* E = P; while( *E && *E!='\n' && *E!='\r' ) E++;
		TCHAR Buf[512]; INT L = Min<INT>( E - P, 511 ); appMemcpy( Buf, P, L * sizeof(TCHAR) ); Buf[L] = 0;
		P = E; while( *P=='\n' || *P=='\r' ) P++;
		FString Line( Buf ); INT Eq = Line.InStr( TEXT("=") ); if( Eq<=0 || Buf[0]=='#' ) continue;
		FDS9Material Read; Read.Key = Line.Left( Eq ); Read.Spec = 0.f; Read.Gloss = 16.f; Read.Metal = 0.f; Read.Failed = 0;
		FString Rest = Line.Mid( Eq + 1 ), Class;
		for( INT k=0; k<5; k++ )
		{
			INT S = Rest.InStr( TEXT(";") ); FString F = S>=0 ? Rest.Left( S ) : Rest;
			if( k==0 ) Read.Map = F; else if( k==1 ) Read.Spec = appAtof( *F ); else if( k==2 ) Read.Gloss = appAtof( *F ); else if( k==3 ) Read.Metal = appAtof( *F ); else Class = F;
			if( S<0 ) break;
			Rest = Rest.Mid( S + 1 );
		}
		if( Class==TEXT("skin") ) continue;
		*new(GMaterials) FDS9Material = Read;
		GMaterialIndex.insert( std::make_pair( (DWORD)appStrihash( *Read.Key ), GMaterials.Num() - 1 ) );
	}
	debugf( TEXT("DS9Materials: %i textures in the table"), GMaterials.Num() );
}

// a normal map of this layer (its package's name starts NabNrm_), as opposed to one a mapper gave the texture
static UBOOL DS9IsMaterialMap( UObject* O )
{
	while( O && O->GetOuter() ) O = O->GetOuter();
	return O && appStrnicmp( O->GetName(), TEXT("NabNrm_"), 7 )==0;
}

extern INT GDS9TourMaterials;                                                         // DS9Dialog.h, DS9_TOUR_AB
static UBOOL DS9MaterialsSetting()
{
	static UClass* C = NULL; static UBoolProperty* On = NULL; static INT Env = -1;
	if( Env<0 ) Env = getenv( "DS9_MATERIALS" ) && atoi( getenv( "DS9_MATERIALS" ) )==0 ? 0 : 1;
	if( !C ) { C = FindObject<UClass>( ANY_PACKAGE, TEXT("DS9Settings") ); if( C ) On = FindField<UBoolProperty>( C, TEXT("bMaterials") ); }
	if( GDS9TourMaterials>=0 ) return GDS9TourMaterials;
	UObject* D = C ? C->GetDefaultObject() : NULL;
	return Env && (!D || !On || (*(DWORD*)((BYTE*)D + On->Offset) & On->BitMask));
}

// The render device's options this port wants, set once per settings file (DS9Settings.VideoDefaults counts the sets done; after
// that the Video tab's values stand): relief and reflections stronger than the driver's own 1.0, for the game's dark, even art,
// and sharper textures at an angle on the desktop.
static void DS9VideoDefaults( UObject* Dev )
{
	static UBOOL Done = 0; if( Done || !Dev ) return;
	Done = 1;
	UClass* C = FindObject<UClass>( ANY_PACKAGE, TEXT("DS9Settings") ); UObject* D = C ? C->GetDefaultObject() : NULL;
	UIntProperty* P = C ? FindField<UIntProperty>( C, TEXT("VideoDefaults") ) : NULL; if( !D || !P ) return;
	INT& N = *(INT*)((BYTE*)D + P->Offset); if( N>=1 ) return;
	UFloatProperty *B = FindField<UFloatProperty>( Dev->GetClass(), TEXT("BumpIntensity") ), *S = FindField<UFloatProperty>( Dev->GetClass(), TEXT("SpecularIntensity") );
	if( !B || !S ) return;                                                          // another device: when XOpenGL or NabGpuDrv is in use
	*(FLOAT*)((BYTE*)Dev + B->Offset) = 2.f; *(FLOAT*)((BYTE*)Dev + S->Offset) = 1.5f;
#if !defined(__aarch64__)
	if( UFloatProperty* A = FindField<UFloatProperty>( Dev->GetClass(), TEXT("MaxAnisotropy") ) ) if( *(FLOAT*)((BYTE*)Dev + A->Offset)<16.f ) *(FLOAT*)((BYTE*)Dev + A->Offset) = 16.f;
#endif
	N = 1; Dev->SaveConfig(); D->SaveConfig();
	debugf( TEXT("DS9Materials: relief, reflections and texture sharpness set (%s)"), Dev->GetClass()->GetName() );
}

static void DS9MaterialsTick( ULevel* Level )
{
	static ULevel* Last = NULL; static INT Was = -1, Tried = 0; static DOUBLE Next = 0.0;
	UClient* Client = Level->Engine ? Level->Engine->Client : NULL;                    // a server draws nothing; the level on screen only
	if( !Client || !Client->Viewports.Num() || !Client->Viewports(0)->Actor || Client->Viewports(0)->Actor->XLevel!=Level ) return;   // (Entry ticks too)
	DS9VideoDefaults( Client->Viewports(0)->RenDev );
	if( !Tried ) { Tried = 1; DS9MaterialsLoadTable(); }
	if( !GMaterials.Num() ) return;
	INT On = DS9MaterialsSetting() ? 1 : 0; DOUBLE Now = appSeconds().GetDouble();
	if( Level==Last && On==Was && Now<Next ) return;
	UBOOL Report = Level!=Last || On!=Was, Idle = !On && Was!=1; Last = Level; Was = On; Next = Now + 1.0;
	if( Idle ) return;
	INT Given = 0, Taken = 0;
	for( FObjectIterator It; It; ++It )
	{
		if( !It->IsA( UTexture::StaticClass() ) ) continue;
		UTexture* T = (UTexture*)*It;
		if( !On ) { if( T->BumpMap && DS9IsMaterialMap( T->BumpMap ) ) { T->BumpMap = NULL; Taken++; } continue; }
		if( T->BumpMap ) continue;
		FString Path = T->GetPathName(); DWORD H = appStrihash( *Path );
		std::pair<std::unordered_multimap<DWORD, INT>::iterator, std::unordered_multimap<DWORD, INT>::iterator> R = GMaterialIndex.equal_range( H );
		for( ; R.first!=R.second; ++R.first )
		{
			FDS9Material& M = GMaterials( R.first->second );
			if( M.Failed || appStricmp( *M.Key, *Path )!=0 ) continue;
			UTexture* B = Cast<UTexture>( UObject::StaticLoadObject( UTexture::StaticClass(), NULL, *M.Map, NULL, LOAD_NoWarn | LOAD_Quiet, NULL ) );
			if( !B ) { M.Failed = 1; break; }                                          // its package is missing: not tried again
			B->Specular = M.Spec; B->Diffuse = Max( M.Gloss, 1.f ) / 16.f; B->Alpha = Max( 1.f - M.Metal, 0.001f );
			T->BumpMap = B; Given++;
			break;
		}
	}
	if( Given || Taken || Report ) debugf( TEXT("DS9Materials: %i textures got their normal maps, %i lost them (%s)"), Given, Taken, Level->GetOuter() ? Level->GetOuter()->GetName() : TEXT("?") );
}
