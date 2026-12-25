//=============================================================================
// CTV_Earthquake.
//=============================================================================
class CTV_Earthquake extends Keypoint;

/*****************************************************
Editable
*****************************************************/
var() float Magnitude;		// 0 - 1 ( Distance camera moves )
var() float Duration;			// Time in Seconds
var() float Radius;			// Distance from center that pawns are affected
var() float Speed;			// Speed of motion
var() bool bHitPlayer;		// Does the player get knocked off feet
var() float HitForce;		// how much force
var() int HitDamage;		// how much damage

/*****************************************************
Internal
******************************************************/
var vector DeltaShake;
var vector Shake;
var float  RemainingTime;
var float  Mag;
var() bool   bUseOnce;

function Trigger(actor Other, pawn EventInstigator)
{
	GotoState( 'QuakeState' );
}

auto state Dormant
{
	exit:
		GotoState( 'QuakeState' );

	begin:
		Level.Player.ShakeCamera = Vect( 0, 0, 0 );
}

function Spawned()
{
	bUseOnce = true;
	GotoState( 'Dormant', 'exit' );
}

state QuakeState
{
	function Trigger(actor Other, pawn EventInstigator)
	{
	}

	function NewDeltaShake()
	{
		DeltaShake = ( 0.5 + FRand() * 0.5 ) * VRand();
	}

	function KnockPlayer()
	{
		local vector v;
		v = Level.Player.Location - Location;
		v /= VSize( v );
		v *= HitForce;
		v.z += 50;

		Level.Player.TakeDamage( HitDamage, None, Level.Player.Location, v, 'earthquake' );
	}

	function Tick( float deltaTime )
	{
		Shake += Speed * DeltaShake * DeltaTime;
		Mag = Magnitude * RemainingTime / Duration;

		if( VSize( Shake ) > Mag )
		{
			NewDeltaShake();
			Shake *= Mag / VSize( Shake );
		}

		Level.Player.ShakeCamera = Shake;

		RemainingTime -= DeltaTime;

		if( RemainingTime < 0 )	
		{
			if( bUseOnce )
				Destroy();
			else
				GotoState( 'dormant' );
		}
	}

	function BeginState()
	{
		local float distRatio;

		Magnitude = Default.Magnitude;

		distRatio = VSize( Level.Player.Location - Location );
		distRatio = Radius - distRatio;

		if( distRatio < 0 )
		{
			if( bUseOnce )
				Destroy();
			else
				GotoState( 'Dormant' );
			return;
		}

		distRatio /= Radius;

		if( Magnitude > 1 )
			Magnitude = 1;
		if( Magnitude < 0 )
			Magnitude = 0;

		Magnitude *= distRatio;

		if( bHitPlayer )
			KnockPlayer();

		Magnitude *= 17;

		Mag = Magnitude;
		RemainingTime = Duration;
		NewDeltaShake();
	}

	begin:
}


function Destroyed()
{
	Level.Player.ShakeCamera = Vect( 0, 0, 0 );
}

