//=============================================================================
// DS9_PatternEnhancer - Michel
//
// Beams injured npcs out
//=============================================================================
class DS9_PatternEnhancer expands PickUp;

#exec TEXTURE IMPORT NAME=I_DS9_PatternEnhance FILE=TEXTURES\I_FedPatternEnhancer.flc GROUP="Icons" MIPS=OFF

#exec MESH C3DIMPORT MESH=DS9_PatternEnhancer C3DFILE=MODELS\PatternEnhancer.c3d

var() localized float CloseEnough;
var() localized Name SavedAllEvent;

var name SoundTrack1;	// will send one of these three random events
var name SoundTrack2;
var name SoundTrack3;

var localized string NoVictimHere;
var localized string AidedVictim;
var localized string TaggedAlien;
var localized string AllGuysSaved;
var localized string BadChoice;
var localized string AlreadyBeamingOut;
var localized string VictimIsDead;
var localized string UpdateMessageA;
var localized string UpdateMessageB;
var localized string UpdateMessageSingle;

var bool bDone;

var float waitTime;

var actor TargetActor;

var int DisplayCount;

var bool bAlienLine;

var float chillTime;

function PlayRandomSoundTrack()
{
	if( FRand() < 0.33 )
		SendEvent( SoundTrack1 );
	else if( FRand() < 0.5 )
		SendEvent( SoundTrack2 );
	else
		SendEvent( SoundTrack3 );
}

function SendEvent( name theEvent )
{
	local Actor A;

	if( theEvent == '' )
		theEvent = SoundTrack1;

	if( theEvent == '' )
		return;

	ForEach AllActors( class 'Actor', A, theEvent )	// send the event		
		A.Trigger( Self, None );
}

/*
function CountDecorationVictims()
{
	local DS9_InjuredBajoran A;

	foreach AllActors( class'DS9_InjuredBajoran', A )
	{
		++Decoration_VictimCount;
	}
}
*/

function bool AllVictimsSaved()
{
	local pawn a;
	local int victimCount;

	foreach AllPawns( class'Pawn', A )
	{
		if( ValidVictim( A ) )
		if( A.IsInState( 'Frozen' ) == false )
		if( A.bDeleteMe == false )
		{
//			log( "Recorded victim: " $ A );
			++victimCount;
		}
	}

	foreach GhostActors( class'Pawn', A, '', true )
	{
		if( ValidVictim( A ) )
		if( A.IsInState( 'Frozen' ) == false )
		if( A.bDeleteMe == false )
		{
//			log( "Recorded ghosted victim: " $ A );
			++victimCount;
		}
	}

//	log( "Recorded deco: " $ Decoration_VictimCount );

	/*
	a = Level.PawnList;
	
	while( a != None )
	{
		if( ValidVictim( A ) )
		if( A.IsInState( 'Frozen' ) == false )
		if( A.bDeleteMe == false )
			++victimCount;

		a = a.NextPawn;
	}
	*/

//	ForEach GhostActors( class'Actor', A )
//	{
//		if( ValidVictim( A ) )
//		if( A.IsInState( 'Frozen' ) == false )
//			++victimCount;
//	}

//	victimCount += Decoration_VictimCount; // thse are not in the pawn list but we know they can't die
	++DisplayCount;

	if( DisplayCount > 5 && victimCount > 0 )
	{
		if( Level.Player.myHud != None && Level.Player.Health > 0 )
		if( GetMissionLevel() == 1 ) // only valid for bajoran mission 1
		{
			if( victimCount == 1 )
				Level.Player.myHud.HudMessage( UpdateMessageSingle );
			else
				Level.Player.myHud.HudMessage( UpdateMessageA $ " " $victimCount $ " " $ UpdateMessageB );
		}
		
		DisplayCount = 0;
	}

//	BroadCastMessage( "The Decoration Count is " $Decoration_VictimCount );

	if( victimCount > 0 )
		return false;

	return true;
}

function bool AccessTarget( Actor A )
{
	local actor t;
	local vector v1, v2;

	t = Trace( v1, v2, A.Location, Level.Player.Location + Vect( 0,0,20 ), false );

	if( t == Level || DS9_ForceField_Mover( t ) != none )
	{
	//	BroadCastMessage( "Can't access target" );
		return false;
	}

	return true;
}

function bool DeadVictim( Actor A )
{
	if( Pawn(A) == None || Pawn(A).Health > 0 )
		return false;

	if( A.IsA( 'DS9_WoundedEnsign' ) )
			return true;
	if( A.IsA( 'DS9_BajoranInjuredCrewman' ) )
			return true;
	if( A.IsA( 'DS9_Bajoran_Security_Male' ) )
			return true;
	if( A.IsA( 'DS9_Bajoran_Security_Female' ) )
			return true;
	if( A.IsA( 'DS9_Bajoran_Scientist_Injured' ) )
			return true;
	if( A.IsA( 'DS9_InjuredBajoran' ) )
			return true;

	return false;
}

function bool ValidVictim( Actor A )
{
	if( Pawn(A) != None && Pawn(A).Health <= 0 )
		return false;

	if( A.IsA( 'DS9_WoundedEnsign' ) )
			return true;
	if( A.IsA( 'DS9_BajoranInjuredCrewman' ) )
			return true;
	if( A.IsA( 'DS9_Bajoran_Security_Male' ) )
			return true;
	if( A.IsA( 'DS9_Bajoran_Security_Female' ) )
			return true;
	if( A.IsA( 'DS9_Bajoran_Scientist_Injured' ) )
			return true;
	if( A.IsA( 'DS9_InjuredBajoran' ) )
			return true;

	return false;
}

function bool ValidEnemy( Actor A )
{
	if( Pawn(A) != None && Pawn(A).Health <= 0 )
		return false;

	if( A.IsA( 'DS9_GrigariMarauder' ) )
			return true;
	if( A.IsA( 'DS9_GrigariSentryDrone' ) )
			return true;
	if( A.IsA( 'DS9_GrigariShockTrooper' ) )
			return true;
	if( A.IsA( 'DS9_GrigariPlasmaThrower' ) )
			return true;

	return false;
}

function PostBeginPlay()
{
	waitTime = 4.0;
//	CountDecorationVictims();
}

function Activate()
{
	local Actor A, bestActor;
	local float bestDist;
	local float d;
	local bool bDeadVictim;
	
	bestDist = 99999;

	ForEach RadiusActors( class'Actor', A, CloseEnough, Level.Player.Location )
	{
		if( A != Level.Player )
		{
			if( DeadVictim( A ) )
				bDeadVictim = true;

			d = VSize( A.Location - Level.Player.Location );

			if( d < bestDist )
			if( ValidVictim( A ) || ValidEnemy( A ) )
			if( AccessTarget( A ) )
			{
				bestActor = A;
				bestDist = d;
			}
		}
	}

	TargetActor = bestActor;

	if( bestActor == None )
	{
		if( bDeadVictim )
			HudMessage( VictimIsDead );
		else
			HudMessage( NoVictimHere );
		return;
	}
	else if( Pawn( TargetActor ) != None && Pawn( TargetActor ).DropWhenKilled != None )
	{
		return; // hold out till we get the card
	}
	else if( BeamingOut( bestActor ) )
	{
		HudMessage( AlreadyBeamingOut );
		return;
	}
	else if( ValidVictim( bestActor ) )
	{
		GotoState( 'Aiding' );
	}
	else if( ValidEnemy( bestActor ) )
	{
		GotoState( 'BeamingEnemy' );
	}
	else
		HudMessage( BadChoice );
}

state Aiding
{
	function Activate()
	{
	//	CastMessage( "Got Activate in Aiding" );
	}

	event Execute()
	{
		local DS9_PatternEnhancerPlaced enhancer;

//		if( Decoration( TargetActor ) != None )
//			--Decoration_VictimCount;

		PlayRandomSoundTrack();

		enhancer = Spawn( class'DS9_PatternEnhancerPlaced', TargetActor,, TargetActor.Location );

		if( TargetActor != None && TargetActor.IsA( 'DS9_WoundedEnsign' ) )
			WaitTime = 5.0; // kludge pattern to think ensign is grigari - ie - no attachment point

//		HudMessage( AidedVictim );

		if( Level.DialogInput.NumBajoransSaved > 0 ) // don't talk on first - it was triggered automatically
		{
			if( FRand() < 0.5 )
				PlayDialog( "HAL", 'TAG_SURVIVOR1' );	
			else 
				PlayDialog( "HAL", 'TAG_SURVIVOR2' );
		}

		if( Level.DialogInput != None )
			Level.DialogInput.NumBajoransSaved += 1;	

		// DLG ENGINE
//		if( TargetActor.Speaker_Tag == 'BMI' )
//			TargetActor.PlayDialog( "TTP", 'Pattern' );	// thanks
		GotoState( '' );
	}

	event EndEvent()
	{
		GotoState( '' );
	}

	event BeginState()
	{
		local vector v;
		local rotator r;

		chillTime = 0;

		if( TargetActor == None )
		{
			GotoState( '' );
			return;
		}

		if( Pawn( TargetActor ) != None && Pawn( TargetActor ).DropWhenKilled != None )
		{
			// don't touch him if he is about to cough up a card or we'll break the sequence
		}
		else if( CTVE_Pawn (TargetActor) != none )
			CTVE_Pawn( TargetActor ).GotoState( 'AboutToBeam' );

		// we need to shift away from the pawn by an appropiate distance
		v = Level.Player.Location - TargetActor.Location;
		v *= 20 / VSize( v );
		v += TargetActor.Location;

		r = Rotator( TargetActor.Location - Level.Player.Location );

		if( DS9_InjuredBajoran( TargetActor ) != None || DS9_WoundedEnsign( TargetActor ) != None )
		{
			if( Level.Player.SetPlayerActivate( v, r, true, true, 'ActivateCard', self ) == false )
				GotoState( '' );
		}
		else if( Level.Player.SetPlayerActivate( v, r, true, false, 'ActivateCard', self ) == false )
			GotoState( '' );
	}

wait:
	chillTime += 0.25;
	if( chillTime > 3.0 )
		GotoState( '' ); // got stuck
	Sleep( 0.25 );
	if( Pawn( TargetActor ) != None && Pawn( TargetActor ).DropWhenKilled != None )
		Goto( 'wait' );
	else
	{

		Goto( 'begin' );
	}

begin:
	if( Pawn( TargetActor ) != None && Pawn( TargetActor ).DropWhenKilled != None )
		Goto( 'wait' );
	else
	{
		DisplayCount = 4;	// so we will record change in about 4 seconds
		Sleep( 1.5 );	// some time for animation to play out
		Execute(); // actually beam him out once we have the card
	}
}

state BeamingEnemy
{
	function Activate()
	{
	}

	event BeginEvent()
	{
		local DS9_PatternEnhancerPlaced enhancer;
		enhancer = Spawn( class'DS9_PatternEnhancerPlaced', TargetActor,, TargetActor.Location );
		enhancer.waitTime = 5.0;
		enhancer.bHidden = true;

		// tagged alien line
		bAlienLine = ! bAlienLine;
		if( bAlienLine )
			PlayDialog( "HAL", 'TAG_HOSTILE1' );	
		else 
			PlayDialog( "HAL", 'TAG_HOSTILE2' );	

	//	if( Level.Player.myHud != None )
	//		Level.Player.myHud.HudText( TaggedAlien, 6.0, 'SKO', Level.Player );

		GotoState( '' );
	}

	event EndEvent()
	{
		GotoState( '' );
	}

	event BeginState()
	{
		local vector v;
		local rotator r;

		if( TargetActor == None )
		{
			GotoState( '' );
			return;
		}

		v = Level.Player.Location - TargetActor.Location;
		v *= 20 / VSize( v );
		v += TargetActor.Location;

		r = Rotator( TargetActor.Location - Level.Player.Location );

		if( Level.Player.SetPlayerActivate( v, r, true, false, 'ActivateCard', self ) == false )
			GotoState( '' );
	}
}

function bool BeamingOut( Actor A )
{
	local DS9_PatternEnhancerPlaced p;

	if( A.IsInState( 'Frozen' ) )
		return true;

	foreach AllActors( class'DS9_PatternEnhancerPlaced', p )
	{
		if( p.Owner == A )
			return true;
	}

	return false;
}

function Tick( float deltaTime )
{
	waitTime -= deltaTime;
	if( waitTime <= 0 )
	{
		CheckSave();
		waitTime = 4.0;
	}
}

function CheckSave()
{
	if( bDone )
		return;

	if( AllVictimsSaved() )
	{
		SendMyEvent();
//		HudMessage( AllGuysSaved );	
		bDone = true;
	}
}

function SendMyEvent()
{
	local Actor A;
	ForEach AllActors( class 'Actor', A, SavedAllEvent )	// send the event		
		A.Trigger( Self, None );
}

