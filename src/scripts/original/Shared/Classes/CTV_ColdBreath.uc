/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_ColdBreath
*
*  Author        Michel de Messieres
*
*  Date          99-12-01  
*********************************************************************************/
class CTV_ColdBreath expands CTVE_Generator;

function GetPosition()
{
	local vector v;
	local rotator r;
	local vector path;
	local vector x, y, z;

	if( Owner == None )
		return;

	Owner.C3DGetJointWorldPos( 'Bip01_Head', v, r );

	GetAxes( r, x, y, z );

	v -= z * 8;
	v -= x * 2;

	SetLocation( v );
	
	SetRotation( Rotator( - z ) );

	if( InitialActor != None )
		InitialActor.SetLocation( v );

}

function SetUpMultiMesh( CTVE_MultiMesh MM, int Index )
{
	MM.Acceleration = Vect( 0, 0, 4 ) + VRand() * 10 - MM.Velocity * FRand();
	MM.ScaleGlow = MaxScaleGlow;
}

function bool OwnerTooFast()
{
	if( Owner == None )
	{
		Destroy();
		return false;
	}
	if( VSize( Owner.Velocity ) > 3 )
		return true;
	return false;
}

function bool TooFar()
{
	if( VSize( Level.Player.Location - Location ) > 800 )
		return true;
	return false;
}

/*****************************************************************************
  STATE:		Start   
*****************************************************************************/
auto state Start
{
	function BeginState()
	{
		if( InitialActor != None )
			InitialActor.Destroy();
		InitialActor = None;
	}

	begin:
		if( TooFar() )
			GotoState( 'Dormant' );

		Sleep( 3.0 );

		if( OwnerTooFast() )
			Goto( 'begin' );
		else
			GotoState('Generating');		// Start immediately if not triggered			// Wait for a trigger
}

/*****************************************************************************
  STATE:		Dormant   
*****************************************************************************/
state Dormant
{
	function Timer()
	{
		if( OwnerTooFast() == false && TooFar() == false )
			GotoState( 'Repeating' );
	}

	function BeginState()
	{
		SetTimer( 6.0, true );
	}
}

state Repeating
{
	function Activate()
	{
	}

	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );
		
		if( Owner == Level.Player )
		if( Level.Player.bForceFirstPerson )
			GotoState( 'Start' );	
	}
}

function Activate()
{
	GotoState( 'Repeating' );
}

state Generating
{
	function Activate()
	{
	}

	function Tick( float DeltaTime )
	{
		GetPosition();
		Super.Tick( DeltaTime );
	
		if( OwnerTooFast() )
			GotoState( 'Dormant' );	

		if( Owner == Level.Player && Level.Player.bForceFirstPerson )
			GotoState( 'Start' );
	}

	function BeginState()
	{
		GetPosition();

		if( TooFar() )
			GotoState( 'Dormant' );

		if( Pawn( Owner ) != None )
		if( Pawn( Owner ).Health <= 0 )
			Destroy();
	
		Super.BeginState();
	}
}

function Destroyed()
{
	Super.Destroyed();

	if( Owner == Level.Player )
		CTV_Player( Level.Player ).ColdBreath = None;
	else if( CTV_AiPawn( Owner ) != None )
		CTV_AiPawn( Owner ).ColdBreath = None;
}

