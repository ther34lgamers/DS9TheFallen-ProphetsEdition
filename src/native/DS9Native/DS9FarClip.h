/*=============================================================================
	DS9FarClip.h: nothing is drawn beyond the distance fog, as the original (URender::SetDistanceClipping, Render.dll 0x10b1d540:
	the frame's NearClip plane becomes "not farther than the fog's distance"; SetDistanceFogging takes it back when the device
	draws no fog). The engine clips the level's polygons at it, so a sky past the distance is not seen (and not drawn); meshes and
	sprites wholly past it are left out (DS9PastFog, from DS9DrawActor). The devices clear the screen to the fog's colour
	(NabDistFog.h). Only with a device that draws this fog. DS9_NO_FARCLIP=1: everything is drawn, in the fog's colour.
=============================================================================*/
#include "../../../../../src/native/common/NabDistFog.h"

static FLOAT GFarClip = 0.f;        // the distance in force for the frame being drawn (0: none)
static UBOOL DS9DeviceFogs( FSceneNode* Frame )
{
	URenderDevice* D = Frame && Frame->Viewport ? Frame->Viewport->RenDev : NULL; if( !D ) return 0;
	const TCHAR* N = D->GetClass()->GetName();
	return !appStricmp( N, TEXT("XOpenGLRenderDevice") ) || !appStricmp( N, TEXT("NabGpuRenderDevice") );
}
// Owner-only actors (2026-12-02). The original's URender::SetupDynamics (Render.dll 0x10b2c400) draws an actor with bOnlyOwnerSee
// only when its owner chain reaches the viewing player and that player is in behind view, and one with bOwnerNoSee that the
// viewer owns only in behind view too: the game's whole third-person view is a behind view, and every held weapon (CTV_Weapon,
// the bat'leth, ...) has bOnlyOwnerSee. 469e follows UT (owner-only things are first-person things, left out in behind view), so
// no weapon was ever seen in a hand. For the world's drawing such actors get the original's answer: both flags cleared, bHidden
// set where the original leaves the actor out; restored afterwards. DS9_469E_OWNERSEE=1: 469e's rule; DS9_OWNERSEE_LOG=1: the
// actors so changed, every 200 frames.
struct FDS9OwnerSee { AActor* A; BITFIELD Only:1, NoSee:1, Hidden:1; };
static TArray<FDS9OwnerSee> GDS9OwnerSee;
static void DS9OwnerSeeBegin( FSceneNode* Frame )
{
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_469E_OWNERSEE" ) ? 1 : 0;
	GDS9OwnerSee.Empty();
	if( Off || GIsEditor || !Frame || !Frame->Viewport || !Frame->Level ) return;
	APlayerPawn* Viewer = Frame->Viewport->Actor; ULevel* L = Frame->Level;
	for( INT i=0; i<L->Actors.Num(); i++ )
	{
		AActor* A = L->Actors(i); if( !A || !(A->bOnlyOwnerSee || A->bOwnerNoSee) ) continue;
		UBOOL Owned = 0; for( AActor* O=A; O; O=O->Owner ) if( O==Viewer ) { Owned = 1; break; }
		const UBOOL Draw = Owned ? (Viewer && Viewer->bBehindView) : !A->bOnlyOwnerSee;
		FDS9OwnerSee E; E.A = A; E.Only = A->bOnlyOwnerSee; E.NoSee = A->bOwnerNoSee; E.Hidden = A->bHidden; GDS9OwnerSee.AddItem( E );
		A->bOnlyOwnerSee = 0; A->bOwnerNoSee = 0; if( !Draw ) A->bHidden = 1;
	}
	static INT Log = -1; if( Log<0 ) Log = getenv( "DS9_OWNERSEE_LOG" ) ? 1 : 0; static INT N = 0;
	if( Log && N++%200==0 ) for( INT i=0; i<GDS9OwnerSee.Num(); i++ ) fprintf( stderr, "DS9OwnerSee: %ls only %d nosee %d hidden %d -> hidden %d (viewer %ls behind %d)\n", GDS9OwnerSee(i).A->GetName(), GDS9OwnerSee(i).Only, GDS9OwnerSee(i).NoSee, GDS9OwnerSee(i).Hidden, GDS9OwnerSee(i).A->bHidden, Viewer ? Viewer->GetName() : TEXT("-"), Viewer ? Viewer->bBehindView : -1 );
}
static void DS9OwnerSeeEnd()
{
	for( INT i=0; i<GDS9OwnerSee.Num(); i++ ) { FDS9OwnerSee& E = GDS9OwnerSee(i); E.A->bOnlyOwnerSee = E.Only; E.A->bOwnerNoSee = E.NoSee; E.A->bHidden = E.Hidden; }
	GDS9OwnerSee.Empty();
}
typedef void (DS9_CC *FDrawWorldABI)( URender* This DS9_EDX, FSceneNode* Frame );
static void DS9DrawWorldOwnerSee( FDrawWorldABI Real, URender* This, FSceneNode* Frame );
static FSceneNode* GDS9CoronaFrame = NULL;      // the top frame of the world being drawn, else NULL (DS9Coronas.h)
static void DS9DrawWorldClipped( FDrawWorldABI Real, URender* This, FSceneNode* Frame )
{
	static INT Depth = 0;
	if( !Depth++ && Frame && !Frame->Parent ) { DS9OwnerSeeBegin( Frame ); GDS9CoronaFrame = Frame; DS9DrawWorldOwnerSee( Real, This, Frame ); GDS9CoronaFrame = NULL; DS9OwnerSeeEnd(); }
	else DS9DrawWorldOwnerSee( Real, This, Frame );
	Depth--;
}
static void DS9DrawWorldOwnerSee( FDrawWorldABI Real, URender* This, FSceneNode* Frame )
{
	static INT Off = -1; if( Off<0 ) Off = getenv( "DS9_NO_FARCLIP" ) ? 1 : 0;
	const FLOAT Was = GFarClip; FNabDistFog F; GFarClip = 0.f;
	if( !Off && Frame && !GIsEditor && !Frame->Parent && Frame->NearClip.W==0.f && DS9DeviceFogs( Frame ) && NabDistFog( Frame->Level, Frame->ZoneNumber, F ) )
	{
		Frame->NearClip = FPlane( 0, 0, -1, -F.Dist ); GFarClip = F.Dist;
	}
	Real( This DS9_EDXA, Frame );
	if( GFarClip>0.f ) Frame->NearClip = FPlane( 0, 0, 0, 0 );
	GFarClip = Was;
}
// A mesh or sprite wholly past the distance (its bounds around the actor's place; asked only for actors whose place is past it).
static INT GFarClipped = 0;
static UBOOL DS9PastFog( FSceneNode* Frame, AActor* A )
{
	if( GFarClip<=0.f || !Frame || Frame->Parent || !A ) return 0;
	const FLOAT Z = (A->Location - Frame->Coords.Origin) | Frame->Coords.ZAxis;
	if( Z<=GFarClip ) return 0;
	FLOAT R = 64.f * Max( A->DrawScale, 1.f ) + Max( A->CollisionRadius, A->CollisionHeight );
	if( A->DrawType==DT_Mesh && A->Mesh )
	{
		FBox B = A->Mesh->GetRenderBoundingBox( A, 0 ); if( !B.IsValid ) return 0;
		const FVector E( Max( Abs( B.Min.X - A->Location.X ), Abs( B.Max.X - A->Location.X ) ), Max( Abs( B.Min.Y - A->Location.Y ), Abs( B.Max.Y - A->Location.Y ) ), Max( Abs( B.Min.Z - A->Location.Z ), Abs( B.Max.Z - A->Location.Z ) ) );
		R = E.Size();
	}
	if( Z - R<=GFarClip ) return 0;
	GFarClipped++; return 1;
}
