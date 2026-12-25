//=============================================================================
// DS9_BombsForWorf - Michel
//
// Set NumCopies to dictate starting number of bombs: default 3
//
//=============================================================================
class DS9_BombsForWorf expands PickUp;

#exec TEXTURE IMPORT NAME=I_DS9_BombsForWorf FILE=TEXTURES\I_FedSeqCharge.flc GROUP="Icons" MIPS=OFF

var( DS9_BombsForWorf ) float CloseEnough;

var() localized string NoPlaceBombHere;
var() localized string PlacedBombHere;

auto state Pickup
{	
	function BeginState()
	{
		Super.BeginState();
		NumCopies = Default.NumCopies - 1; // numcopies is actually once more than we need
	}
}

function Activate()
{
	local DS9_PutBombHere A,B;
	local actor hitActor;
	local vector v1, v2;
	local int count;

	ForEach RadiusActors( class'DS9_PutBombHere', B, CloseEnough, Level.Player.Location )
	{
		++count;

		// has to have line of sight or fails
		hitActor = Trace( v1, v2, B.Location, Level.Player.Location, false );
		if( hitActor != Level && Mover( hitActor ) == None )
		{
			A = B;	// dummy line or foreach fails to execute and I get a none, curses!
			break;
		}
	}

	if( A == None )
	{
		HudMessage( NoPlaceBombHere );
		return;
	}

	HudMessage( PlacedBombHere );

	Spawn( class'DS9_PlacedBomb', Level, , A.Location );

	A.SendMyEvent();
	A.Destroy(); // bomb replaces marker

	--count;

	if( Level.Player.myHud != None )
		Level.Player.myHud.HudEvent( 60 );	// redetermine beacons

	--NumCopies;

	// search for any remaining objectives

	if( count <= 0 )
	{
		SendMyEvent();
	}

	if( NumCopies < 0 )
		Destroy();
}

function SendMyEvent()
{
	local Actor A;

	ForEach AllActors( class 'Actor', A, 'AllBombsPlaced' )	// send the event		
		A.Trigger( Self, None );
}

