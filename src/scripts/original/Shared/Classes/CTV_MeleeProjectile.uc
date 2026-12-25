

//=============================================================================
//
//	CTV_MeleeProjectile
//
//	Projectile used for melee, combat, projectile "latches" onto melee attachment Point
//
//	Notes:
//		How to use this class.....
//			1) immediately after creating the object( spawning ) set these variables
//				a) AttachmentPoint - the attachment point to use as reference for movement, must be set
//				b) ProjectileDamage - how much damage to apply : must be set
//				c) ProjectileMomentum - how much momentum to apply( multipier to the direction of the impact ) : must be set
//				d) DamType - what type of damage was inflicted  ( ie-> bitten, torn, etc...) : must be set
//				e) ImpactSound - if an impact sound is to be played : optional
//	
//		will ONLY work for CTVE_Pawn types
//
//=============================================================================

class CTV_MeleeProjectile extends Projectile;


//=============================================================================
//
//	Resources
//
//=============================================================================
//#exec OBJ LOAD FILE=D:\DS9\Sounds\DS9_Punches_SFX.uax PACKAGE=Shared.DS9_Punches_SFX

//=============================================================================
// Variables
//=============================================================================
var		Name		AttachmentPoint;
var		Sound		ImpactSound;

var		Name		DamType;
var		int			ProjectileDamage;
var		float		ProjectileMomentum;

//=============================================================================
//	Functions
//=============================================================================

simulated function Exploding(actor Other, vector HitLocation, vector HitNormal)
{
	// don't let the projectile hit it's owner or non-pawns
	if ( Other==Owner || !Other.IsA('Pawn') )
		return;

	HitActor = Other;
	Other.TakeDamage(ProjectileDamage, Owner, HitLocation, HitNormal*ProjectileMomentum, DamType);

	if ( Owner != None )
	{
		if ( ImpactSound != None )
			Owner.PlaySound(ImpactSound, SLOT_None, 1.0);
		else if ( Owner != None )
			if ( Owner.IsA('DS9_CreatureAI') )
				Owner.PlayFoleySound( FS_BoneImpact, FClamp( 0.02 * Owner.CollisionRadius, 0, 1 ) );
			else
				Owner.PlayFoleySound( FS_PunchImpact );
	}

    Destroy();
}

simulated function Miss()
{
	Destroy();
}

//=============================================================================
//	States
//=============================================================================
Auto State() Flying
{
	ignores HitWall;

	//=============================================================================
	//	Flying:Tick
	//=============================================================================
	function Tick(float DeltaTime)
	{
		local vector	ProjStart, LastLocation;
		local rotator	Rotation;
		local actor		HitActor;
		local vector	HitLocation, HitNormal, tempSelfLoc, tempEnemyLoc;

		// make sure this projectile is deletedif the pawn is no longer melee attacking
		// really, just a validity check
		if ( Owner.IsA('DS9_PawnAI') && !Owner.IsInState('MeleeAttack') )
		{
			Miss();
			return;
		}

		Owner.C3DGetAttachPtCoords( AttachmentPoint, ProjStart, Rotation );
		LastLocation = Location;
		if ( !PointCheck(ProjStart) )
		{
			Destroyed();
			return;
		}
		Setlocation(ProjStart);
/*
		// now do a trace back, incase the collision was missed
		HitActor = Trace(HitLocation, HitNormal, ProjStart, Lastlocation);
		if ( HitActor != None )
			ProcessTouch(HitActor, HitLocation);
*/		
		// need to ignore Z plane
		tempSelfLoc = Self.Location;
		tempSelfLoc.Z = 0;
		tempEnemyLoc = Pawn(Owner).Enemy.Location;
		tempEnemyLoc.Z = 0;
		//<NOTE> hack to check if projectile already starts out inside of enemy's collision cylinder
//		log("MELEE PROJECTILE-Distance to Target "$VSize(Pawn(Owner).Enemy.Location - Location));
		if ( VSize(tempEnemyLoc - tempSelfLoc) < Pawn(Owner).Enemy.CollisionRadius * 2)
//			ProcessTouch(Pawn(Owner).Enemy, Location);
			Exploding(Pawn(Owner).Enemy, Location, Normal(Location));

	}

	//=============================================================================
	//	Flying:ProcessTouch
	//=============================================================================
	simulated function ProcessTouch(Actor Other, Vector HitLocation)
	{
		// don't let the projectile hit it's owner
		if ( Other==None || Other==Owner || !Other.IsA('Pawn') )
			return;

		Exploding(Other, HitLocation,Normal(HitLocation-Other.Location));
	}


	//=============================================================================
	//	Flying:Touch
	//=============================================================================
	simulated singular function Touch(Actor Other)
	{
		if ( Other.IsA('Pawn') )
			Super.Touch(Other);
	}
	
	//=============================================================================
	//	Flying:Destroyed
	//=============================================================================
	function Destroyed()
	{
		if ( Owner != None && Owner.IsA('CTVE_Pawn') )
			CTVE_Pawn(Owner).MeleeProjectile = None;

		Super.Destroyed();
	}
}

//=============================================================================
//	Constructor, Default Values
//=============================================================================
