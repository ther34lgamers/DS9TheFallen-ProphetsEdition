/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTV_TeleportDestination
*
*  Author        Michel de Messieres
*********************************************************************************/
class CTV_TeleportDestination expands Effects;

var() bool bBeamOut;
var() bool bBeamIn;
var() float DelayBeamOutTime;

var bool bUsed;

var CTV_TransporterBeamOut beamOut;

event Trigger( actor Other, pawn EventInstigator )
{
	bUsed = true;

	if( Level.Player.Health <= 0 )
		Level.Player.Fire( 0 ); // shouldn't happen but just in case force restart
	else if( bBeamOut )
		GotoState( 'BeamingOut' );
	else if( bBeamIn )
		GotoState( 'BeamingIn' );
	else
		MovePlayer();
}

function vector GetPlayerStandPoint()
{
	local actor a;
	local vector hitLocation, hitNormal;
	a = Trace( hitLocation, hitNormal, Location - Vect( 0,0,500), Location + Vect(0,0,20), true );
	
	if( a == None )
		return Location;
	else
		return ( hitLocation + Vect(0,0,1) * Level.Player.CollisionHeight );

}
state BeamingOut
{
	begin:
		if( DelayBeamOutTime > 0 )
			Sleep( DelayBeamOutTime );

		beamOut = Spawn( class'CTV_TransporterBeamOut', Level.Player, , Level.Player.Location );
		Level.Player.bAnimLoop = false;
		Level.Player.GotoState( 'Frozen' );

		if( Level.Player.myHud != None )
			CTVE_Hud(Level.Player.myHud).FadeOut( 5.0 );

		while( Level.Player.MultiTextureOneScaleGlow > 0 && beamOut != None && beamOut.bDeleteMe == false )
			Sleep( 0.2 );

		if( beamOut != None && beamOut.bDeleteMe == false )
		{
			beamOut.GotoState( '' );
			Level.Player.bHidden = true;
			beamOut.Destroy();
		}

		MovePlayer();

		if( bBeamIn )
			GotoState( 'BeamingIn' );
		else
			Level.Player.bMultiTextureOn = false;
}

state BeamingIn
{
	begin:
		Level.Player.PlayWaiting();
		Spawn( class'CTV_TransporterBeamIn', Level.Player, , Level.Player.Location);
		if( Level.Player.myHud != None )
			CTVE_Hud(Level.Player.myHud).FadeIn( 5.0 );
}

function MovePlayer()
{
	local rotator r;
	r = Rotation;
	r.Pitch = 0;

	Level.Player.CameraFlag = 0;
	Level.Player.ViewRotation = r;
	Level.Player.SetRotation( r );
	Level.Player.SetLocation( GetPlayerStandPoint() );
}

