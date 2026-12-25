//=============================================================================
//
// JER_Crustacean
//
//=============================================================================

class JER_Crustacean expands DS9_CreatureAI;

#exec MESH C3DIMPORT MESH=MJER_Crustacean	C3DFILE=MODELS\JER_Crustacean.c3d
#exec TEXTURE IMPORT NAME=JER_CrustaceanFragment FILE=Textures\JER_Crustacean_01.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

#exec MESH NOTIFY MESH=MJER_Crustacean	SEQ=Walk	TIME=0.5	FUNCTION=PlayWalkSound		
#exec MESH NOTIFY MESH=MJER_Crustacean	SEQ=Walk	TIME=1.0	FUNCTION=PlayWalkSound		


#exec AUDIO IMPORT NAME=SUnderWater_1 FILE=Sounds\undr_wtr_1.wav
#exec AUDIO IMPORT NAME=SUnderWater_2 FILE=Sounds\undr_wtr_2.wav
#exec AUDIO IMPORT NAME=SUnderWater_3 FILE=Sounds\undr_wtr_3.wav
#exec AUDIO IMPORT NAME=SUnderWater_4 FILE=Sounds\undr_wtr_4.wav
#exec AUDIO IMPORT NAME=SUnderWater_5 FILE=Sounds\undr_wtr_5.wav

#exec AUDIO IMPORT NAME=SIntoWater_1 FILE=Sounds\crust_into_wtr_1.wav
#exec AUDIO IMPORT NAME=SIntoWater_2 FILE=Sounds\crust_into_wtr_2.wav
#exec AUDIO IMPORT NAME=SIntoWater_3 FILE=Sounds\crust_into_wtr_3.wav
#exec AUDIO IMPORT NAME=SIntoWater_4 FILE=Sounds\crust_into_wtr_4.wav
#exec AUDIO IMPORT NAME=SIntoWater_5 FILE=Sounds\crust_into_wtr_5.wav

#exec AUDIO IMPORT NAME=SFoot_1 FILE=Sounds\crustacean_ft_01.wav
#exec AUDIO IMPORT NAME=SFoot_2 FILE=Sounds\crustacean_ft_02.wav
#exec AUDIO IMPORT NAME=SFoot_3 FILE=Sounds\crustacean_ft_03.wav
#exec AUDIO IMPORT NAME=SFoot_4 FILE=Sounds\crustacean_ft_04.wav
#exec AUDIO IMPORT NAME=SFoot_5 FILE=Sounds\crustacean_ft_05.wav
#exec AUDIO IMPORT NAME=SFoot_6 FILE=Sounds\crustacean_ft_06.wav

#exec AUDIO IMPORT NAME=SScream_1 FILE=Sounds\crustacian_scrm_1.wav
#exec AUDIO IMPORT NAME=SScream_2 FILE=Sounds\crustacian_scrm_2.wav
#exec AUDIO IMPORT NAME=SScream_3 FILE=Sounds\crustacian_scrm_3.wav

#exec AUDIO IMPORT NAME=SFurled FILE=Sounds\crustacean_furled.wav
#exec AUDIO IMPORT NAME=SUnFurled FILE=Sounds\crustacean_unfurled.wav

//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================

var(JER_Crustacean) float MaxRoamDist;		// Max distance that creature should roam
											// away from its initial start point.

var(JER_Crustacean) float ActivationDist;	// When player is beyond this distance from the
											// creature, it goes into a dormant state to
											// reduce processor usage.

var float WaterWalkSpeed;
var float LandWalkSpeed;

var sound UnderWater_1, UnderWater_2, UnderWater_3, UnderWater_4, UnderWater_5;
var sound IntoWater_1, IntoWater_2, IntoWater_3, IntoWater_4, IntoWater_5;
var sound Foot_1, Foot_2, Foot_3, Foot_4, Foot_5, Foot_6;

var sound Scream_1, Scream_2, Scream_3;
var sound FurledSnd, UnFurledSnd;

var texture FragmentTexture;
var vector WalkDest;

var float DecideTime;
var float DecideVal;

var float CurrWalkSpeed;

var vector XAxis, YAxis, ZAxis;

var float CurrDist;
var float InitialHealth;

var float Delay;

//=============================================================================
//
//	Functions
//
//=============================================================================
// Tween Anim Functions


function PlayFurl()
{
	PlayAnim('Furl', 1.0, 0.1 );
}


function PlayFurlSound()
{
	local float Pitch, Volume;
	
	Pitch = 1.0;
	Volume = 0.05 + FRand() * 0.05;

	PlaySound( FurledSnd, SLOT_NONE, Volume, False, , Pitch );
}

function PlayUnFurlSound()
{
	local float Pitch, Volume;
	
	Pitch = 1.0;
	Volume = 0.05 + FRand() * 0.05;

	PlaySound( UnFurledSnd, SLOT_NONE, Volume, False, , Pitch );
}

function PlayUnFurl()
{
	PlayAnim('UnFurl', 1.0, 0.1 );
}

function LoopWalk()
{
	LoopAnim('Walk', 1.0, 0.1 );
}

function TweenToUnFurl()
{
	TweenAnim('Furl', 0.1 );
}

function TweenToFurl()
{
	TweenAnim('UnFurl', 0.1 );
}


function PlayDeath()
{
	PlayAnim('Death', 1.0, 0.1 );
}



function PostBeginPlay()
{
	Super.PostBeginPlay();

	// Initialise state
	CurrWalkSpeed = LandWalkSpeed;	

	if ( Region.Zone.bWaterZone )
	{
		CurrWalkSpeed = WaterWalkSpeed;
	}


	InitialHealth = Health;
}


// Called by DS9_CreatureAI
function ChooseNextState()
{
	GotoState('Furled','Begin');
}


function PlayWalkSound()
{
	local float Val;
	local float Pitch, Volume;

	if ( !Region.Zone.bWaterZone )
	{
		Pitch = 1.0;
		Volume = 0.1 + FRand() * 0.2;

		Val = FRand();

		if ( Val < 0.16 )
			PlaySound( Foot_1, SLOT_NONE, Volume, False, ,Pitch );
		else if ( Val < 0.33 )
			PlaySound( Foot_2, SLOT_NONE, Volume, False, ,Pitch );
		else if ( Val < 0.50 )
			PlaySound( Foot_3, SLOT_NONE, Volume, False, ,Pitch );
		else if ( Val < 0.65 )
			PlaySound( Foot_4, SLOT_NONE, Volume, False, ,Pitch );
		else if ( Val < 0.83 )
			PlaySound( Foot_5, SLOT_NONE, Volume, False, ,Pitch );
		else
			PlaySound( Foot_6, SLOT_NONE, Volume, False, ,Pitch );
	}
}


function PlayWaterSound()
{
	local float Val;
	local float Pitch, Volume;
	
	Pitch = 1.0;
	Volume = 0.05 + FRand() * 0.05;

	Val = FRand();

	if ( Val < 0.2 )
		PlaySound( IntoWater_1, SLOT_NONE, Volume, False, , Pitch );
	else if ( Val < 0.4 )
		PlaySound( IntoWater_2, SLOT_NONE, Volume, False, , Pitch );
	else if ( Val < 0.6 )
		PlaySound( IntoWater_3, SLOT_NONE, Volume, False, , Pitch );
	else if ( Val < 0.8 )
		PlaySound( IntoWater_4, SLOT_NONE, Volume, False, , Pitch );
	else
		PlaySound( IntoWater_5, SLOT_NONE, Volume, False, , Pitch );
}


function PlayScreamSound()
{
	local float Val;
	local float Pitch, Volume;
	
	Pitch = 1.0;
	Volume = 0.1 + FRand() * 0.2;

	Val = FRand();

	if ( Val < 0.33 )
		PlaySound( Scream_1, SLOT_NONE, Volume, False, , Pitch );
	else if ( Val < 0.66 )
		PlaySound( Scream_2, SLOT_NONE, Volume, False, , Pitch );
	else
		PlaySound( Scream_3, SLOT_NONE, Volume, False, , Pitch );
}



State Furled
{

	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		local float Delay;
		
		CrustTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );

		Delay = ( 3.0 + FRand() * 5.0 );
		SetTimer( Delay, False );
	}


	function Timer()
	{
		GotoState( 'UnFurled', 'PlayAnim' );
	}


Scream:
	TweenToUnFurl();

	Delay = ( 0.15 + FRand() * 0.15 );

	Sleep( Delay );

	if ( !Region.Zone.bWaterZone ) PlayScreamSound();


Begin:
	PlayFurl();
	if ( !Region.Zone.bWaterZone ) PlayFurlSound();

	Delay = ( 3.0 + FRand() * 5.0 );


	SetTimer( Delay, False );
}




State UnFurled
{

	function TakeDamage(	int Damage,
							Actor instigatedBy,
							Vector hitlocation,
							Vector momentum,
							name damageType )
	{
		CrustTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );

		GotoState('Furled','Scream');
	}


	function Timer()
	{
		GotoState( 'Walk', 'Begin' );
	}


UTurn:
	TweenToUnFurl();

	Delay = 0.5 + FRand() * 1.0;
	Sleep( Delay );

	TurnTo( Location - ( 10.0 * vector( Rotation ) ) );

	Delay = 0.5 + FRand() * 1.0;
	Sleep( Delay );
	
	GotoState( 'Walk', 'Begin' );

TweenAnim:
	TweenToUnFurl();
	Goto('Begin');

PlayAnim:
	PlayUnFurl();
	if ( !Region.Zone.bWaterZone ) PlayUnFurlSound();

Begin:
	Delay = 2.0 + frand() * 2.0;
	SetTimer( Delay, False );

}


simulated function SkinnedFrag( class<fragment> FragType, texture FragSkin, vector Momentum, float DSize, int NumFrags )
{
	local int i;
	local Fragment s;

	for( i = 0; i < NumFrags; i++ )
	{
		s = Spawn( FragType, Owner);
		s.CalcVelocity( Momentum/100,0 );
		s.Skin = FragSkin;
		s.DrawScale = DSize/2 + DSize*FRand();
		s.LifeSpan = 1.0 + FRand();
		s.ImpactSound = None;
	}
}	



State CrustDie
{

	function TakeDamage(	int Damage,
							Actor instigatedBy,
							Vector hitlocation,
							Vector momentum,
							name damageType )
	{
		if ( Damage > InitialHealth/2 )
		{
			// Explode
			SkinnedFrag(class'CTV_Fragment1', FragmentTexture, Vect(300,0,0), 0.45, 8 );
			Destroy();
		}
	}


Begin:

	PlayDeath();
}



function CrustTakeDamage(	int Damage,
							Actor instigatedBy,
							Vector hitlocation,
							Vector momentum,
							name damageType )
{

		// Adjust health
		Health -= Damage;

		// Stop
		Acceleration = vect( 0.0, 0.0, 0.0 );

		// See if dead
		if ( Health < 0 )
		{
			if ( Damage > InitialHealth/2 )
			{
				// Final blow was big - so explode
				SkinnedFrag(class'CTV_Fragment1', FragmentTexture, Vect(300,0,0), 0.45, 8 );
				Destroy();
			}
			else
			{
				// Fall over and die

				GotoState('CrustDie','Begin');

				return;
			}
		}
}



State Walk
{

	function TakeDamage(	int Damage,
							Actor instigatedBy,
							Vector hitlocation,
							Vector momentum,
							name damageType)
	{		
		CrustTakeDamage( Damage, instigatedBy, hitlocation, momentum, damageType );

		GotoState( 'Furled', 'Scream' );
	}


	event Bump( Actor Other )
	{

		// Stop
		Acceleration = vect( 0.0, 0.0, 0.0 );


		if ( Other.IsA('Pawn') && !Other.IsA('JER_Crustacean') )
		{
			// Hit a pawn that is not one of us
			GotoState( 'Furled', 'Begin' );
		}
		else
		{
			// Hit decoration
			GotoState( 'UnFurled', 'UTurn' );
		}
	}

	function HitWall( vector HitNormal, actor Wall )
	{

		// Stop
		Acceleration = vect( 0.0, 0.0, 0.0 );

		GotoState( 'UnFurled', 'UTurn' );
	}


	function Timer()
	{
		GotoState( 'Walk', 'MakeDecision' );
	}


	function ZoneChange( ZoneInfo NewZone )
	{

		if ( Region.Zone.bWaterZone || NewZone.bWaterZone )
		{
			// We've moved in or out of water

			if ( Region.Zone.bWaterZone )
			{
				// Left water
				CurrWalkSpeed = LandWalkSpeed;

				PlayWaterSound();
			}
			else
			{
				// Entered water
				CurrWalkSpeed = WaterWalkSpeed;

				PlayWaterSound();
			}
		}
	}


MakeDecision:

	if ( ShouldBeDormant() ) GotoState( 'Dormant', 'Begin' );


	// Walk again or go to UnFurled state ?

	DecideVal = FRand();
	
	if ( DecideVal > 0.1 ) Goto( 'NewDest' );

	GotoState( 'UnFurled', 'TweenAnim' );


NewDest:

	GetAxes( rotation, XAxis, YAxis, ZAxis );

	WalkDest = Location;
	WalkDest += ( 10.0 + FRand() * 50.0 ) * XAxis;
	WalkDest += ( ( FRand() - 0.5 ) * 50.0 ) * YAxis;	
	

	// If outside roam range walk back towards start location
	CurrDist = VSize( WalkDest - StartingLocation );

	if ( CurrDist > MaxRoamDist )
	{
		// Walk back towards start location	
		
		WalkDest = Location + ( StartingLocation - Location ) * 35.0 / VSize( StartingLocation - Location );
	}		


	GroundSpeed = CurrWalkSpeed;
	MoveTo( WalkDest, CurrWalkSpeed );

	Goto('MakeDecision');

Begin:
	LoopWalk();

	Goto('NewDest');
}


function bool ShouldBeDormant()
{

	if ( ActivationDist * ActivationDist < VSizeSquared( Level.Player.Location - Location ) ) return True;

	return False;
}



State Dormant
{

	function Timer()
	{

		if ( ShouldBeDormant() ) SetTimer( 5.0, False );
		else GotoState( 'Walk', 'NewDest' );
	}

Begin:
	
	TweenToUnFurl();		// Stop any current animation
	SetTimer( 5.0, False );

}


//=============================================================================
//
//	DefaultProperties
//
//=============================================================================
