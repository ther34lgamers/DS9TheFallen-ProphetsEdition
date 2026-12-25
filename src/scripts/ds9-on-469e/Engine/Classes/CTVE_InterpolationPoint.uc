//=============================================================================
// CTVE_InterpolationPoint.
//=============================================================================
class CTVE_InterpolationPoint extends Keypoint
	native;

// Sprite.
#exec Texture Import File=Textures\IntrpPnt.pcx Name=S_Interp Mips=Off Flags=2

// Number in sequence sharing this tag.
var() int    Position;
var() float  RateModifier;
var() float  GameSpeedModifier;
var() float  FovModifier;
var() bool   bEndOfPath;
var() bool   bSkipNextPath;
var() float  ScreenFlashScale;
var() vector ScreenFlashFog;

// Other points in this interpolation path.
var CTVE_InterpolationPoint Prev, Next;

//
// At start of gameplay, link all matching interpolation points together.
//
function BeginPlay()
{
	local int Pos;	

	Super.BeginPlay();

	// Try to find previous.
	for ( Pos=Position-1; Pos >= 0; Pos-- )
	{
		foreach AllActors( class 'CTVE_InterpolationPoint', Prev, Tag )
			if( Prev.Position == Pos )
				break;

		if( Prev != None && Prev.Position == Pos )
			break;		
	}

	if( Prev != None )
		Prev.Next = Self;


	// Try to find next.
	for ( Pos=Position+1; Pos <= Position+20; Pos++ )
	{
		foreach AllActors( class 'CTVE_InterpolationPoint', Next, Tag )
			if( Next.Position == Pos )
				break;
		
		if ( Next != None && Next.Position == Pos )
			break;
	}

	if( Next == None )
		foreach AllActors( class 'CTVE_InterpolationPoint', Next, Tag )
			if( Next.Position == 0 )
				break;
	if( Next != None )
		Next.Prev = Self;
}

//
// Verify that we're linked up.
//
function PostBeginPlay()
{
	Super.PostBeginPlay();
}

//
// When reach an interpolation point.
//
function InterpolateEnd( actor Other )
{
//	log("InterpolateEnd: " $self $" - " $Other $" - " $bEndOfPath );
	if( bEndOfPath /*Next != None && Next.bEndOfPath*/ )	
	{
//		log("End of Path");
		if( Pawn(Other)!=None && Pawn(Other).bIsPlayer )
		{
			Other.bCollideWorld = True;
			Other.bInterpolating = false;
			if ( Pawn(Other).Health > 0 )
			{
				Other.SetCollision(true,true,true);
				Other.SetPhysics(PHYS_Falling);
				Other.AmbientSound = None;
				if ( Other.IsA('PlayerPawn') )
					Other.GotoState('PlayerWalking');
			}
		}
		else
		{
//			log("Zeroing target");
			Other.Target = None;
			Other.bInterpolating=false;
		}
	}
}

defaultproperties
{
      RateModifier=1.000000
      GameSpeedModifier=1.000000
      FovModifier=1.000000
      ScreenFlashScale=1.000000
      bStatic=False
      bDirectional=True
      Texture=Texture'Engine.S_Interp'
}
