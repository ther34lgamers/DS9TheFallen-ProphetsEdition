/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Explosion
*
*  Author        Michel de Messieres
* 
*  Date          00-02-17
*  
*********************************************************************************/

/*********************************************************************************


	DS9_Explosion

	To Chain Explosions, connect the events and tags.
	You can have one explosion trigger many others all at once.

	TriggerDelay
		amount of time from explosion to triggering next in chain

	Set the explosion on the wall and point the directional arrow normal to the wall.

************************************************************************************/

class DS9_Explosion expands CTVE_Quad;

#exec OBJ LOAD FILE=..\textures\ds9genfx.utx

var( DS9_Explosion ) float	GrowthRate;		// how fast explosion grows as it fades
var( DS9_Explosion ) float	FadeRate;		// how fast we fade out
var( DS9_Explosion ) bool	bFloorQuad;		// spawn a floor aligned quad to match camera facing quad 
var( DS9_Explosion ) float	TriggerDelay;	// how long to wait before sending trigger 
var( DS9_Explosion ) float	DamageRadius;	// radius of the damage 
var( DS9_Explosion ) int	Damage;			// how much damage 
var( DS9_Explosion ) Sound	ExplosionSound;	// the sound we play 

#exec AUDIO IMPORT FILE=Sounds\expl_grenade_close_1.wav	NAME=DS9_ExplosionSound_Close1	GROUP="Explosions"

var CTVE_Quad quad;

/*****************************************************************************
  STATE:     Dormant
*****************************************************************************/
state() Dormant
{
	function Trigger( actor Other, pawn EventInstigator )
	{
		GotoState( 'BlowingUp' );
	}
}

/*****************************************************************************
  STATE:     BlowingUp
*****************************************************************************/
state() BlowingUp
{
	function Tick( float deltaTime )
	{
		DrawScale += GrowthRate * deltaTime;
//		ScaleGlow -= FadeRate   * deltaTime;

		if( quad != None )
		{
			quad.ScaleGlow = ScaleGlow;
			quad.DrawScale = DrawScale;
		}
	}

	function BeginState()
	{
		bHidden = False;

		MultiSkins[0] = Skin;

		if( Instigator == None )
			Instigator = Level.Player;

		HurtRadius( Damage, DamageRadius, 'Exploded', 500, Location );

		if( ExplosionSound != None )
			PlaySound( ExplosionSound, SLOT_NONE, float(SoundVolume) / 255.0, false, float(SoundRadius) * 50.0 , 0.75 + FRand() * 0.25 );
	
		if( bFloorQuad )
			SpawnFloorQuad();	
	
		SetRotation( Rotator( Level.Player.OldCameraLocation - Location ) );

		if( FadeRate < 0.1 )
			FadeRate = 0.1;		// can't be 0
	}

	begin:
		Sleep( TriggerDelay );
		DoTrigger();
		Sleep( 1 / FadeRate - TriggerDelay );	// make sure we wait for sleep to finish
		Destroy();
}

/*****************************************************************************
  FUNCTION:     SpawnFloorQuad
*****************************************************************************/
function SpawnFloorQuad()
{
	local vector HitLocation, HitNormal;
	local actor A;
	local rotator rot;

	A = Trace( HitLocation, HitNormal, Location - Vector( Rotation ) * 50, Location + Vector( Rotation ) * 1, False );

	rot = Rotation;
	if( A == Level )
		rot = Rotator( HitNormal );

	quad = Spawn( class'CTVE_Quad', self, , Location + Vector( rot ) * 1, rot );
	quad.bUnlit = True;
	quad.Skin = Skin;
	quad.MultiSkins[0] = Skin;
	SetLocation( quad.Location );	// seamless
}

/*****************************************************************************
  FUNCTION:     DoTrigger
*****************************************************************************/
function DoTrigger()
{
	local Actor A;

	if( Event == '' )
		return;

	ForEach AllActors( class 'Actor', A, Event )	// send the event		
		A.Trigger( Self, None );
}

/*****************************************************************************
  FUNCTION:     Destroyed
*****************************************************************************/
function Destroyed()
{
	if( quad != None )
		quad.Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
