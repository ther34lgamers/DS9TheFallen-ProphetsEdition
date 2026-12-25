/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GriGibbedPart
*
*  Author        Paul Im
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_GriGibbedPart expands DS9_ScavengerPhy;

var DS9_GriGibbedSparks SparkMaster;

function PostBeginPlay()
{
	Super.PostBeginPlay();
	/*if(level.bHighDetailMode)
	{
		SparkMaster = Spawn(class'DS9_GriGibbedSparks',self,,Location);
		SparkMaster.LifeSpan = 30;
		//SparkMaster.bhidden = true;
		SparkMaster.DrawScale = 0.0001;
		SparkMaster.SetPhysics(PHYS_Particle);
	}*/
}

function FlyOut(vector V)
{
	Velocity = V;	
	GotoState( 'Tumbling' );
}

function SparkOut()
{
/*local CTVE_MultiMesh MM;
	local int i;
	
	if(level.bHighDetailMode && SparkMaster != none)
	{				
		for(i=0;i<2;i++)
		{
			MM = SparkMaster.NewMultiMesh();
			if(MM != none)
			{
				MM.Location = Location + Vrand() * 3;		
				MM.LifeSpan = 1.5;
				MM.DrawScale = 0.05;
				//SparkMaster.bhidden = false;
				MM.Velocity = Vrand() * (30 + (10 * Frand())) ;		
			}
		}
	}*/
}

