//=============================================================================
// Projectile.
//
// A delayed-hit projectile moves around for some time after it is created.
// An instant-hit projectile acts immediately. 
//=============================================================================
class Projectile extends Actor
	abstract
	native;

#exec Texture Import File=Textures\S_Camera.pcx Name=S_Camera Mips=Off Flags=2

//-----------------------------------------------------------------------------
// Projectile variables.

//***************************************************************
// Added by MIA
// variable indicating what the projectile hit
//***************************************************************

// Motion information.

// Damage attributes.
         

// Projectile sound effects


// explosion decal
var() float Speed;  // Initial speed of projectile.
var() float MaxSpeed;  // Limit on speed of projectile (0 means no limit)
var() float Damage;
var() int MomentumTransfer;  // Momentum imparted by impacting projectile.
var() name MyDamageType;
var() sound SpawnSound;  // Sound made when projectile is spawned.
var() sound ImpactSound;  // Sound made when projectile hits something.
var() sound MiscSound;  // Miscellaneous Sound.
var() float ExploWallOut;  // distance to move explosions out from wall
var() class<Decal> ExplosionDecal;
var actor HitActor;

//==============
// Encroachment
function bool EncroachingOn( actor Other )
{
	if ( (Other.Brush != None) || (Brush(Other) != None) )
		return true;
		
	return false;
}

//==============
// Touching
simulated singular function Touch(Actor Other)
{
	local actor HitActor;
	local vector HitLocation, HitNormal, TestLocation;
	local vector PredictLocation;
	local float Dist;
	
	if ( Other.IsA('BlockAll') )
	{
		HitWall( Normal(Location - Other.Location), Other);
		return;
	}
	if ( Other.bProjTarget || (Other.bBlockActors && Other.bBlockPlayers) )
	{
		// If the actor we are "touching" is boned then we have to 
		// handle the collision differently i.e. we don't just work
		// out the collision point now, but rather perform bone
		// based collision detection.
		if ( false ) //GARY - PC Gamer Kludge - Removed for now - Other.C3DIsBoned() )
		{
			// Generate the line segment in the same direction from
			// the old position to the new position that is guaranteed 
			// to pass all the way through the cylinder, and test this
			// for collision with the skeleton cylinders.

			// Longest dist from centre of projectile to one of the cylinder edges
			Dist = Sqrt(	CollisionRadius * CollisionRadius + 
							CollisionHeight * CollisionHeight );
			// Longest dist through the "other" actor cylinder
			Dist += 2.0 * Sqrt( Other.CollisionRadius * Other.CollisionRadius + 
								Other.CollisionHeight * Other.CollisionHeight );

			PredictLocation = Location + Dist * Normal(Location - OldLocation);

			if ( C3DBonedTrace( Other, HitLocation, OldLocation, PredictLocation ) )
			{
				ProcessTouch(Other, HitLocation); 
			}

			return;
		}

		//get exact hitlocation
	 	HitActor = Trace(HitLocation, HitNormal, Location, OldLocation, true);

		// Note there are two collision scenarios handled here as described below.
		if (HitActor == Other)
		{
			// 1 - Here the two objects are colliding, and the line between the projectile's
			// old and new position is intersecting the "Other" actor's collision cylinder.

			// If we have a Pawn then check to see if it is doing something which
			// would void this collision that we have detected - e.g. if it is ducking and
			// the collision point is above it.
			if ( (Pawn(Other) != None) 
				&& !Pawn(Other).AdjustHitLocation(HitLocation, Velocity) )
					return;
			ProcessTouch(Other, HitLocation); 
		}
		// 2 - Here the _cylinders_ for the objects are colliding, but not 
		// sufficiently for the new projectile location to be inside the 
		// "other" cylinder. Hence the line trace failed. So we just
		// find the point on the surface of the "other" actor that is on the line
		// between the centers of the actor's cylinders.
		else 
			ProcessTouch(Other, Other.Location + Other.CollisionRadius * Normal(Location - Other.Location));
	}
}

//simulated singular function UnTouch(Actor Other)
//{
//	Log( self$" UnTouch " $Other);
//}

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
	//should be implemented in subclass
}

simulated function HitWall (vector HitNormal, actor Wall)
{
	if ( Role == ROLE_Authority )
	{
		if ( (Mover(Wall) != None) && Mover(Wall).bDamageTriggered )
			Wall.TakeDamage( Damage, instigator, Location, MomentumTransfer * Normal(Velocity), '');

		MakeNoise(1.0);
	}
	Explode(Location + ExploWallOut * HitNormal, HitNormal);
	if ( ExplosionDecal != None )
		Spawn(ExplosionDecal,self,,Location, rotator(HitNormal));
}

simulated function Explode(vector HitLocation, vector HitNormal)
{
	Destroy();
}

simulated final function RandSpin(float spinRate)
{
	DesiredRotation = RotRand();
	RotationRate.Yaw = spinRate * 2 *FRand() - spinRate;
	RotationRate.Pitch = spinRate * 2 *FRand() - spinRate;
	RotationRate.Roll = spinRate * 2 *FRand() - spinRate;	
}

defaultproperties
{
      speed=0.000000
      MaxSpeed=2000.000000
      Damage=0.000000
      MomentumTransfer=0
      MyDamageType="None"
      SpawnSound=None
      ImpactSound=None
      MiscSound=None
      ExploWallOut=0.000000
      ExplosionDecal=None
      bNetTemporary=True
      bReplicateInstigator=True
      Physics=PHYS_Projectile
      LifeSpan=140.000000
      TransientSoundPriority=32
      bDirectional=True
      DrawType=DT_Mesh
      Texture=Texture'Engine.S_Camera'
      bGameRelevant=True
      SoundVolume=0
      CollisionRadius=0.000000
      CollisionHeight=0.000000
      bCollideActors=True
      bCollideWorld=True
      NetPriority=2.500000
}
