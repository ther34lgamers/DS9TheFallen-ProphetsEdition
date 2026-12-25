/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         OB_Corona
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class OB_Corona expands CTVE_Sprite;

//#exec OBJ LOAD FILE=..\textures\ds9genFX.utx
#exec OBJ LOAD FILE=textures\DS9_ObanakFx.utx PACKAGE=PAWNAI.DS9_ObanakFx



 
var int NumZaps;
var int DamagePoints;
var int Momentum;
var OB_Corona OtherCorona;
var OB_Corona OtherPair;
var float ZapLength;
var float ZapRecall;
var float ZapLengthTimer;
var bool ZapLengthOn;
var int spe;
var float ZapDamageRadi;
var DS9_ScavengerPhy ThorwActorG;
var float fxTime;
var vector OldPos;

function PostBeginPlay()
{
	spe = 0;	
	oldPos = Location;
}

function MultiMeshFX()
{
	local CTVE_MultiMesh MM;

	if( ScaleGlow <= 0 )
		return;

	MM = NewMultiMesh();
	MM.Lifespan = 1.0;
	MM.ScaleGlow = ScaleGlow;
}

/*****************************************************************************
  FUNCTION:     MoveToAttachPoint
*****************************************************************************/
function MoveToAttachPoint()
{
	local vector	loc;
	local rotator	Rot;
	local vector	path;

	Owner.C3DGetAttachPtCoords( 'HandPosR', Loc, Rot );

	path = Level.Player.OldCameraLocation - Location;
	path /= VSize( path );	

	SetLocation(Loc + path * 50); // always float in front of hand so as not to blend bad
}


/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{ 
	FireAlt(Level.Player.Location);
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
function Tick(float DeltaTime)
{
	if( VSize( OldPos - Location ) > 3 )
	{
		MultiMeshFX();
		Velocity = Location - OldPos;
		OldPos = Location;
	}

/*
	if(ZapLengthOn)
	{		

		if(ZapRecall <= 0)
		{

			GlowFX(Level.Player);			
			DrawScale = 0.2 + Frand()*0.5;
			ScaleGlow = 1.0 - DrawScale;
			ZapRecall = 0.20;
		}
		ZapRecall -= DeltaTime;
		ZapLengthTimer -= DeltaTime;
		if(ZapLengthTimer <=0)
		{

			DrawScale = 0.26;
			ScaleGlow = 1.0;
			ZapLengthOn = False;
			GlowFXOff(Level.Player);
			
		}		
	}
*/
}
/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function SetPair(OB_Corona Ob)
{ 
	OtherCorona = ob;
	ob.OtherCorona = self;
}

/*****************************************************************************
  FUNCTION:     ThorwObj
*****************************************************************************/
function ThorwObj(vector HitLocationin,DS9_ScavengerPhy ThorwActor)
{
	local OB_ElecticZap act;
	act = Spawn(class'OB_ElecticZap',self,,location);	
	act.SetupNewSparkContral(HitLocationin ,5,5, HitLocationin + Vrand() );
	ThorwActorG  = ThorwActor;
	setTimer(0.3,false);
}

/*****************************************************************************
  FUNCTION:     timer
*****************************************************************************/
function timer()
{
	if(	ThorwActorG!=None)
	{
		ThorwActorG.Velocity = (location -  level.player.location) * 700;
		ThorwActorG.GotoState( 'Tumbling' );
	}
}

/*****************************************************************************
  FUNCTION:     FireAlt
*****************************************************************************/
function FireAlt(vector HitLocationin)
{
	local vector centerv;
	local OB_ElecticZap act;
	local OB_CoronaPrj prj;
	local vector TraceStart, TraceEnd;
	local vector HitLocation, HitNormal;
	local Actor HitActor;
	local int i;
	
																// get center

	centerv = (location + OtherPair.location )/2;	


// Michel - don't lock onto player since ob can't lead the player

	// What did it hit?	
///	if(ZapDamageRadi >= vsize(Level.Player.Location - HitLocationin))
//	{
//		TraceEnd = Level.Player.Location ;
//	}
//	else
//	{
		TraceEnd = HitLocationin;
//	}

		TraceStart = centerv;
	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, TRUE );	

	if( HitActor == none )
		HitLocation = TraceEnd;	// michel - need to check for none or hitlocation is random

	
																//connect to center
	/*for(i=0; i<NumZaps; i++)
	{
		act = Spawn(class'OB_ElecticZap',self,,location);	
		act.SetupNewSparkContral(HitLocation ,5,5, centerv );	
	}*/	

	prj = Spawn(class'OB_CoronaPrj',self,,location,rotator(hitLocation - location));	// use the hitlocation so I can lead the player
	prj.startLoc = location ;
	prj.startPath = centerv;
	prj.endLoc = Hitlocation;	
	

	/* electric zap 
	if(HitActor==level.player)
	{		
		Level.Player.TakeDamage( DamagePoints, None, Level.Player.Location, Normal(Level.Player.location - location) * Momentum, 'electricity' );
		ZapLengthTimer = ZapLength;
		ZapLengthOn = True;
		Hitlocation = Hitlocation + (level.player.location - Hitlocation) * 0.2;
		prj.hitPlayer = true;
	}
	Spawn(class'OB_ElecticParticle',self,,Hitlocation,rotator(HitNormal));	
	Spawn(class'OB_ElecticZapGlow',self,,Hitlocation,rotator(HitNormal));*/
	
	

}

/*****************************************************************************
  FUNCTION:     FireZap
*****************************************************************************/
function FireZap(vector HitLocationin )
{
	local int i;
	local OB_ElecticZap act;
	local vector TraceStart, TraceEnd;
	local vector HitLocation, HitNormal;
	local Actor HitActor;


															// What did it hit?		

	if(ZapDamageRadi >= vsize(Level.Player.Location - HitLocationin) )
	{
		TraceEnd = Level.Player.Location ;
	}
	else
	{
		TraceEnd = HitLocationin;
	}	
	TraceStart = Location;
	HitActor = Trace( HitLocation, HitNormal, TraceEnd, TraceStart, TRUE );		

	// michel - added checks for none 
	if( HitActor == None )
		HitLocation = TraceEnd;

	if( HitActor != None )
	{
		Spawn(class'OB_ElecticZapSomke',self,,Hitlocation);	
		Spawn(class'OB_ElecticParticle',self,,Hitlocation,rotator(HitNormal));	
		Spawn(class'OB_ElecticZapGlow',self,,Hitlocation,rotator(HitNormal));	
	}

	
	for(i=0; i<NumZaps; i++)
	{
		act = Spawn(class'OB_ElecticZap',self,,location);	
		act.SetupNewSpark(HitLocation ,200,5);	
	}	
	if(HitActor==level.player)
	{
//		Spawn(class'OB_ElecticSparkSound',self,,Hitlocation,rotator(HitNormal));
		Level.Player.TakeDamage( DamagePoints, None, Level.Player.Location, Normal(Level.Player.location - location) * Momentum, 'OB' );
		// Spawn( class'OB_Zaps', Level.Player ); // wayyyy toooo sloooooowwwwww
		//	ZapLengthTimer = ZapLength;
	//	ZapLengthOn = True;
	}
	// destroy barrels and the like
	else if( HitActor != None )
		HitActor.TakeDamage( 1000, None, HitActor.Location, Vect(0,0,0), 'OB' );


}
/*****************************************************************************
  FUNCTION:     GlowFX
  DECRIPTION:   Turn the electricity effect on on the target JoltActor
*****************************************************************************/
function GlowFX(Actor JoltActor)
{
	if( JoltActor == None )
		return;

	JoltActor.bMultiTextureOn = True;
	JoltActor.MultiTextureTwo = Texture'OBForceField_1';
	JoltActor.MultiTextureOneScaleGlow = 1.0;
	JoltActor.MultiTextureTwoScaleGlow = FRand();
	JoltActor.MultiTextureOneStyle = STY_Normal;
	JoltActor.MultiTextureTwoStyle = STY_Translucent;
	JoltActor.MultiTextureTwoFatness = 150;
	JoltActor.bMultiTextureOneUnlit = true;	
	JoltActor.bMultiTextureTwoUnlit = true;	

}
/*****************************************************************************
  FUNCTION:     GlowFXOff
  DECRIPTION:   Turn the electricity effect off on the target JoltActor
*****************************************************************************/
function GlowFXOff(Actor JoltActor)
{
	if( JoltActor == None )
		return;

	JoltActor.bMultiTextureOn = False;
	JoltActor.bMultiTextureOneUnlit = false;	
	JoltActor.bMultiTextureTwoUnlit = false;
}

