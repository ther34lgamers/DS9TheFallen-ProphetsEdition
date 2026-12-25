//=============================================================================
// CTVE_MusicEvent.
//=============================================================================
class CTVE_MusicEvent extends Triggers;

#exec TEXTURE IMPORT NAME=CTVE_MusicIcon FILE=Textures\CTVE_MusicIcon.pcx

// Variables.
var() bool			bInitiallyActive;			// Whether it needs a trigger to turn on
var() sound			SoundTrack;					// The music to play
var() byte			SoundVolume;				// The volume of the music
var() bool			bTriggerOnceOnly;			// Only trigger once, then deactivate
var() bool			bUntriggerWhenEnemiesGone;	// When enemies are dead or gone, stop the music
var() name			EnemyTag;					// Optional tag that indicates enemies. If this
												// isn't set, just looks for agressive pawns.
var() class<actor>	ClassProximityType;			// Specific class type that triggers this event

// Trigger type.
var() enum ETriggerType
{
	TT_PlayerProximity,	// Trigger is activated by player proximity.
	TT_PawnProximity,	// Trigger is activated by any pawn's proximity
	TT_ClassProximity,	// Trigger is activated by actor of that class only
	TT_AnyProximity,    // Trigger is activated by any actor in proximity.
	TT_Shoot,		    // Trigger is activated by player shooting it.
} TriggerType;

var bool bTriggered;

//--------------------------------
simulated function PostBeginPlay()
//--------------------------------
{
	Disable( 'Tick' );
}

//--------------------------------
function bool IsValid( Pawn P )
//--------------------------------
{
	local float Distance;

	if ( P.bIsPlayer || P.Health <= 0 || P.bForceStasis )
		return false;

	if ( P.Enemy == Level.Player )
		return true;

	Distance = VSize(P.Location-Level.Player.Location);
	if ( Distance > 2000 )
		return false;
	if ( Distance < 800 || P.PlayerCanSeeMe() )
		return true;

	return false;
}

//--------------------------------
function Tick( float DeltaTime )
//--------------------------------
{
	local actor A;
	local Pawn	P;

	// If music still playing, search for enemies and shut off if all dead and gone
	if ( SoundTrack == Level.Player.CurrentMusic )
	{
		if( EnemyTag != '' )
		{
			foreach AllActors( class 'Actor', A, EnemyTag )
			{
				if ( A.IsA('Pawn') )
				{
					P = Pawn(A);
					if ( !P.bIsPlayer && P.Health > 0 )
						return;
				}
				else
					return;
			}
		}
		else
		{
			for( P = Level.PawnList; P != None; P = P.nextPawn )
				if ( IsValid( P ) )
					return;
		}
	}
	Level.Player.CurrentMusic = None;
	Disable( 'Tick' );
}

//
// See whether the other actor is relevant to this trigger.
//
final function bool IsRelevant( actor Other )
{
	switch( TriggerType )
	{
		case TT_PlayerProximity:
			return Pawn(Other)!=None && Pawn(Other).bIsPlayer;
		case TT_PawnProximity:
			return Pawn(Other)!=None && ( Pawn(Other).Intelligence > BRAINS_None );
		case TT_ClassProximity:
			return ClassIsChildOf(Other.Class, ClassProximityType);
		case TT_AnyProximity:
			return true;
		case TT_Shoot:
			return ( Projectile(Other) != None );
	}
}

//
// Called when something touches the trigger.
//
function Touch( actor Other )
{
	if( bInitiallyActive && IsRelevant( Other ) )
	{
		Trigger( None, None );
		if( bTriggerOnceOnly )
			SetCollision(False);
	}
}

// When triggered.
function Trigger( actor Other, pawn EventInstigator )
{
	if ( !bInitiallyActive )
	{
		bInitiallyActive = true;
		return;
	}
	if ( bTriggered && bTriggerOnceOnly )
		return;
	bTriggered = true;

	if ( SoundTrack != None )
	{
		Level.Player.myHud.StartTimeOffset = StartTimeOffset;
		Level.Player.myHud.PlaySound(SoundTrack,SLOT_None,float(SoundVolume)/128,true,1000000);
		Level.Player.myHud.StartTimeOffset = 0;
		if ( bUntriggerWhenEnemiesGone )
			Enable('Tick');
	}
	else
		Level.Player.CurrentMusic = None;
}

defaultproperties
{
      bInitiallyActive=True
      SoundVolume=255
      bTriggerOnceOnly=True
      Style=2
      Texture=Texture'Engine.CTVE_MusicIcon'
      DrawScale=0.700000
}
