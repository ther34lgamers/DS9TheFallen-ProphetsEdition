//=============================================================================
//
//	CTV_PlayerMeleeProjectile - Extension of CTV_MeleeProjectile for player pawn
//
//=============================================================================

class CTV_PlayerMeleeProjectile extends CTV_MeleeProjectile;

//=============================================================================
// Variables
//=============================================================================

var bool	bImpacted;
var bool	bHitWall;
var vector	HitLocation;
var vector	HitNormal;
var vector	LastLocation;
var bool	bCollisionOn;
var float	StartTime;

//=============================================================================
//	Functions
//=============================================================================

const cSwingSpeed = 0.25;

//-----------------------
function bool OwnerUsingSword()
//-----------------------
{
	return (  CTV_Player(Owner) != None &&
			 (CTV_Player(Owner).MeleeType == MT_LocalLeftHand || CTV_Player(Owner).MeleeType == MT_LocalRightHand) &&
			 (CTV_Human(Owner).bUsingBatleth || CTV_Human(Owner).bUsingJemLance) );
}

//-----------------------
function MeleeImpact()
//-----------------------
{
	bCollisionOn = true;
	LifeSpan = cSwingSpeed;
	StartTime = Level.TimeSeconds;
	SetLocation( GetNewLocation(0) );
	if ( Owner != None )
		LastLocation = Location - vector(Owner.Rotation);
}

//-----------------------
function vector GetNewLocation( float Delta )
//-----------------------
{
	local vector LocalProjStart, LocalProjEnd, NewLocation;
	local rotator Rot;

	if ( OwnerUsingSword() )
	{
		CTV_Human(Owner).Weapon.C3DGetAttachPtCoords( AttachmentPoint, NewLocation, Rot );
	}
	else if ( CTV_Player(Owner) != None )
	{
		switch( CTV_Player(Owner).MeleeType )
		{
			case MT_LocalLeftHand:
			case MT_LeftHand:
				LocalProjStart = vect(10,-16,1);
				LocalProjEnd = vect(52,16,1);
				break;
			case MT_RightHand:
			case MT_LocalRightHand:
				LocalProjStart = vect(10,16,1);
				LocalProjEnd = vect(52,-16,1);
				break;
			case MT_LeftFoot:
			case MT_LocalLeftFoot:
				LocalProjStart = vect(10,-16,-1);
				LocalProjEnd = vect(68,16,-1);
				break;
			default:
				LocalProjStart = vect(10,16,-1);
				LocalProjEnd = vect(68,-16,-1);
				break;
		};
	
		if ( LocalProjStart.Z > 0 )
			LocalProjStart.Z = Owner.CollisionHeight * 0.4;
		else
			LocalProjStart.Z = -Owner.CollisionHeight + CollisionHeight + 2.0;;
		LocalProjEnd.Z = LocalProjStart.Z;
	
		NewLocation = LocalProjStart + ((LocalProjEnd-LocalProjStart)*Delta);
		NewLocation = Owner.Location + (NewLocation >> Owner.Rotation);
	}
	else
		NewLocation = Location;

	NewLocation.Z = FClamp( NewLocation.Z, Owner.Location.Z - Owner.CollisionHeight, Owner.Location.Z + Owner.CollisionHeight );

	return NewLocation;
}

//-----------------------
function Impact()
//-----------------------
{
	local actor  A;
	local vector ChopPos, NeckPos, Start, End;
	local float	 AttackAngle, AttackDist;

	if ( !bImpacted )
	{
		bImpacted = true;
		// Hit wall?
		if ( HitActor == None )
		{
			// If there's some potential actor target close by, don't destroy
			foreach RadiusActors( class'Actor', A, 50 )
				if ( A != Owner && ( ( A.IsA('Pawn') && Pawn(A).Health > 0 ) || A.IsA('Decoration') || (A.IsA('Mover') && Mover(A).bDamageTriggered) ) )
					return;
			// Play a hit wall noise
			if ( OwnerUsingSword() )
			{
				PlayFoleySound( FS_SwordImpact );
				if ( CTV_Human(Owner).bUsingBatleth && Level.bHighDetailMode )
				{
					// Fire a trace to try to find the wall
					Start = Location - (vector(Owner.Rotation) * (CollisionRadius + 2.0f));
					End = Location + vector(Owner.Rotation) * CollisionRadius * 3.0f;
					if ( Trace( HitLocation, HitNormal, End, Location, false ) != None )
						Spawn( class'CTV_SparkBurst',,, HitLocation , rotator(HitNormal) );
					else
						Spawn( class'CTV_SparkBurst',,, Location , rotator(-vector(Owner.Rotation)) );
				}
			}
			else
				PlayFoleySound( FS_PunchImpact );
			bHitWall = true;
			GotoState('WaitingToDie');
			return;
		}
		else if ( HitActor.IsA('Pawn') && Pawn(HitActor).Health <= 0 && !HitActor.IsA('DS9_GrigariSentryDrone') )
			return;
	}
	else if ( HitActor == None )
		return;

	// We've hit an actor, so turn off collision (let the animation keep playing though)
	SetCollision(false,false,false);
	bCollisionOn = false;

	// Normal impact
	if ( Owner != None && Owner.IsA('CTV_Female') )
		ProjectileDamage *= 0.7;
	HitActor.TakeDamage( ProjectileDamage*0.7, Pawn(Owner), HitLocation, HitNormal*ProjectileMomentum, DamType );

	// Play a thump
	if ( OwnerUsingSword() )
	{
		PlayFoleySound( FS_SwordImpact );
		if ( /*CTV_Human(Owner).bUsingBatleth &&*/ Level.bHighDetailMode )
			if ( HitActor.IsA('Pawn') && ( !HitActor.IsA('CTVE_Pawn') || CTVE_Pawn(HitActor).RaceType != 'Grigari' ) )
				SpawnUsingString( "DS9.DS9_BloodSpurt",,, HitLocation , rotator(HitNormal) );
			else
				Spawn( class'CTV_SparkBurst',,, HitLocation , rotator(HitNormal) );

		// Hurl battle crys if using Batleth
		if ( HitActor.IsA('Pawn') && CTV_Human(Owner).bUsingBatleth && Pawn(Owner).SpeechTime < Level.TimeSeconds && FRand() > 0.8 )
		{
			Pawn(Owner).SpeechTime = Level.TimeSeconds + 2.0;
			Owner.PlayDialog("BAT");
		}
	}
	else
		PlayFoleySound( FS_PunchImpact );

	GotoState('WaitingToDie');
}

//-----------------------
function Destroyed()
//-----------------------
{
	if ( Owner != None && Owner.IsA('CTV_Human') )
	{
		CTV_Human(Owner).MeleeProjectile = None;
		CTV_Human(Owner).StopMeleeAttack( bHitWall );
	}
}

//=============================================================================
//	States
//=============================================================================
Auto State() Flying
{
	ignores Timer,HitWall;

	function Tick(float DeltaTime)
	{
		local actor	 TraceActor, A;
		local Pawn	P;
		local vector Delta, FirePoint;
		local rotator Rot;

		if ( !bCollisionOn )
			return;

		LastLocation = Location;
		Delta = GetNewLocation(1.0-(LifeSpan/cSwingSpeed)) - Location;
		Velocity = Delta/DeltaTime;
		Move( Delta );

		// Trace a line to see if hit a damage mover
		TraceActor = Trace( HitLocation, HitNormal, Owner.Location + vector(Owner.Rotation) * 50, Owner.Location );
		if ( TraceActor != None && TraceActor.IsA('Mover') && Mover(TraceActor).bDamageTriggered )
		{
			HitActor = TraceActor;
			Impact();
		}
		// Check for hitting a wall
		else if ( !bImpacted && !PointCheck( Location, vect(10,10,10) ) )
		{
			Impact();
		}
		// If using the lance, kludge like a mofo
		else if ( Owner != None && CTV_Human(Owner) != None && CTV_Human(Owner).bUsingJemLance && Location != LastLocation ) //&& LifeSpan < (cSwingSpeed - 0.1) )
		{
			foreach RadiusPawns( None, A, 80 )
			{
				P = Pawn(A);
				if ( P.Health > 0 )
				{
					Delta = P.Location - Owner.Location;
					if ( Normal(Delta) dot vector(Owner.Rotation) > 0.8 )
						Touch( P );
				}
			}
/*
			CTV_Human(Owner).Weapon.C3DGetAttachPtCoords( 'FirePoint', FirePoint, Rot );
			FirePoint.Z = Location.Z;
			Delta = FirePoint - Location;
			FirePoint = Location + (Delta * (50 / VSize2D(Delta)));
			HitActor = Trace( HitLocation, HitNormal, FirePoint, LastLocation, true, vect(15,15,15) );
			if( HitActor != None )
				Touch( HitActor );
*/
		}
	}

	singular function Touch( Actor Other )
	{
		if ( Other==Owner || !(Other.bBlockActors || Other.bBlockPlayers) || (CTVE_Pawn( Other ) != None && CTVE_Pawn( Other ).bFriend ) )
			return;

		HitActor = Other;
		HitNormal = Normal(Location-LastLocation);
		HitLocation = Other.Location - (HitNormal*Other.CollisionRadius);
		HitLocation.Z = FClamp( Location.Z, Other.Location.Z - Other.CollisionHeight, Other.Location.Z + Other.CollisionHeight );
		Impact();
	}

	function Destroyed()
	{
		Global.Destroyed();
	}
}

State WaitingToDie
{
	ignores Tick, HitWall, Touch;

	function BeginState()
	{
		SetCollision(false,false,false);
		if ( LifeSpan > 0.12 )
			LifeSpan = 0.12;
	}
}

//=============================================================================
//	Constructor, Default Values
//=============================================================================
