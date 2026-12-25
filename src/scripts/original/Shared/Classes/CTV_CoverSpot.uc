//=============================================================================
// CTV_CoverSpot
//=============================================================================
class CTV_CoverSpot expands NavigationPoint;

#exec Texture Import File=Textures\HidePoint.pcx Name=S_HideOut Mips=Off Flags=2
  
var(CoverSpot)	float		MinAbandonRadius;	// if pawn is within this range, the pawn will give up the CoverPoint
var(CoverSpot)	float		MaxAbandonRadius;	// if pawn is outside this range, the pawn will give up the CoverPoint
var(CoverSpot)	float		StrafeLeft;			// how many units to strafe to the left
var(CoverSpot)	float		StrafeRight;		// how many units to strafe to the right
var(CoverSpot)	bool		bDuckCover;			// has cover when ducking
var(CoverSpot)	bool		bStandingCover;		// has cover when standing
//var(CoverSpot)	Name		Tag;				// who should go to this cover spot

var				bool		bOccupied;			// indicates whether or not this cover spot is occupied

 
