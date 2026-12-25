/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance_BladeFX
*
*  Author        Michel de Messieres
* 
*  Date          99-12-24
*
*  Portability   Platform dependent (unreal)
*
*  Description   Only DS9_Jem_Hadar_Lance uses this class 
*				 Created to duplicate fx for player on DS9_Jem_Lance
*********************************************************************************/
class DS9_Jem_Lance_BladeFX expands Effects;
 
/*************************************************
   Import Mesh and Textures
*************************************************/
// #exec OBJ LOAD FILE=..\textures\DS9_JemLance.utx

/*************************************************
   Editable Variables
**************************************************/
var( DS9_Jem_Lance ) float	AttackTime;			// duration of sparks on lance during strike attack

/*************************************************
   Internal Blade Spark Variables
**************************************************/
const NumBladeSparks = 2;
var DS9_Jem_Lance_Spark    BladeSpark[2]; 
var float  Phase;								// what phase are we at
var bool   bPhaseUp;							// is the phase increasing

/*************************************************
   Sounds
**************************************************/
#exec AUDIO IMPORT NAME=DS9_Jem_Lance_Sparks_ElectricBurn FILE=sounds\jem_lance_alt_fnl2.wav

/*****************************************************************************
  FUNCTION:     C3DPreRender
*****************************************************************************/
event C3DPreRender()
{
//	PositionBladeSparks();	// keep the sparks positioned on the blade
}

function PositionBladeSparks()
{
	local int i;
	local vector v1, v2;
	local rotator r1, r2;
	local vector startPath, finishPath;
	local vector path;
	
	if( Owner == None )
		return;

	Owner.C3DGetAttachPtCoords( 'Spark1', v1, r1 );
	Owner.C3DGetAttachPtCoords( 'Spark2', v2, r2 );

	path = v2 - v1;
	path /= VSize( path );

	startPath = ( v2 - v1 ) * 0.02;
	finishPath = ( v1 - v2 ) * 0.02;

	for( i = 0; i < NumBladeSparks; ++i )
	{
		if( BladeSpark[i] != None )
		{
			BladeSpark[i].StartLoc		= v1 + path * phase * (i+1) * 10 + path * ( FRand() * 4 - 2 );
			BladeSpark[i].FinishLoc		= v2 - path * phase * (i+1) * 10 + path * ( FRand() * 4 - 2 ); 			
			BladeSpark[i].StartPath		= startPath + VRand();
			BladeSpark[i].FinishPath	= finishPath + VRand();
			BladeSpark[i].bUpdate		= True;
//			BladeSpark[i].Update();
		}
	}		
}

/*****************************************************************************
  STATE:        Execute
*****************************************************************************/
auto state Execute
{
	function Tick(float DeltaTime)
	{
		local int i;

//		for( i = 0; i < NumBladeSparks; ++i )
//		{
//			if( BladeSpark[i] != None )
//				BladeSpark[i].SetPhysics( PHYS_None );
//		}

		PositionBladeSparks();

		if( bPhaseUp )
		{
			if( Phase > AttackTime / 2 )
				bPhaseUp = false;
			Phase += DeltaTime;
		}
		else
			Phase -= DeltaTime;
	}
 
	function SpawnBladeSparks()
	{
		local int i;
		for( i = 0; i < NumBladeSparks; ++i )
		{
			if( BladeSpark[i] != None )
				BladeSpark[i].Destroy();

			BladeSpark[i] = Spawn( class'DS9_Jem_Lance_Spark', self,, Location, Rotation );
			BladeSpark[i].FadeSpeed = 1 / AttackTime;
			BladeSpark[i].Amplitude = 3;
			BladeSpark[i].EndSpikeMag = 1;
			BladeSpark[i].SpikeMag = 2;
		}
	}

	function DestroyBladeSparks()
	{
		local int i;
		for( i = 0; i < NumBladeSparks; ++i )
		{
			if( BladeSpark[i] != None )
				BladeSpark[i].Destroy();
		}
	}

	begin:
		SpawnBladeSparks();
		PositionBladeSparks();
		Sleep( AttackTime );
		DestroyBladeSparks();
		AmbientSound = None;
		Destroy();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
