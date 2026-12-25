//=============================================================================
// CTV_Shadow.
//=============================================================================
class CTV_Shadow expands CTV_Quad;

#exec TEXTURE IMPORT NAME=JCTV_Shadow_01 FILE=Textures\shadow.PCX GROUP=Skins

// Draws a subtractive shadow beneath actor.

// Performs a trace from owners location straight down.
// Length of trace depends on collision cylinder radius of owner.
// Size of shadow depends on distance of trace and size of collision cylinder.

//*******************
auto state Alive
//*******************
{
	function bool TraceToFloor( vector Start )
	{
		local vector HitLocation, HitNormal, End;
		local float  ShadowSize;

		End = Start;
		End.z -= (Owner.CollisionRadius * 6.0);

		if( Trace( HitLocation, HitNormal, End, Start, False ) != None )
		{
			ShadowSize = 1.0-((Start.Z - HitLocation.Z)/(Owner.CollisionRadius*6.0));
			DrawScale = ShadowSize * 0.8; // Scalar
			if ( DrawScale > 0.0 )
			{
//				AmbientGlow = DrawScale * 25.0;
				HitLocation.X = Owner.Location.X + Owner.PrePivot.X;
				HitLocation.Y = Owner.Location.Y + Owner.PrePivot.Y;
				SetLocation(HitLocation+(HitNormal*0.1));
				SetRotation(Rotator(HitNormal));
				return false;
			}

		}
		return true;
	}

	function CalculateShadowPos()
	{
		local vector Start;

		Start.X = Owner.Location.X + Owner.PrePivot.X;
		Start.Y = Owner.Location.Y + Owner.PrePivot.Y;
		Start.Z = Owner.Location.Z - (Owner.CollisionHeight*0.5);
	
		bHidden = TraceToFloor( Start );
		if ( bHidden && Pawn(Owner).bIsPlayer )
		{
			Start.X += (Owner.CollisionRadius * 0.95);
			Start.Y += (Owner.CollisionRadius * 0.95);
			bHidden = TraceToFloor( Start );
			if ( bHidden )
			{
				Start.X -= (Owner.CollisionRadius * 0.95 * 2.0 );
				Start.Y -= (Owner.CollisionRadius * 0.95 * 2.0 );
				bHidden = TraceToFloor( Start );
			}
		}

		if ( bHidden && Owner.Physics == PHYS_Walking )
		{
			Start.X = Owner.Location.X + Owner.PrePivot.X;
			Start.Y = Owner.Location.Y + Owner.PrePivot.Y;
			Start.Z = Owner.Location.Z - Owner.CollisionHeight;
			SetLocation(Start);
			DrawScale = 1.0-((Owner.CollisionHeight*0.5)/(Owner.CollisionRadius*6.0)) * 0.8;
			bHidden = false;
		}
	}

	function Tick(float DeltaTime)
	{
		if ( Owner == None || Owner.bIsGhost || Owner.bForceStasis || ((GetRendererFlags()&2)==2) || AmbientGlow <= 1 )
		{
			bHidden = true;
			return;
		}

		CalculateShadowPos();
	}
}

