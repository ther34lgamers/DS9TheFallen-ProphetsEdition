/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         Gri_BlowAway
*
*  Author        Paul Im
*********************************************************************************/
class Gri_BlowAway expands Effects;


//#exec MESH C3DIMPORT	MESH=GrigariMarauder		C3DFILE=MODELS\DS9_GrigariMarauder.c3d

//#exec MESHMAP NEW MESHMAP=GrigariMarauder			MESH=GrigariMarauder
//#exec MESHMAP SETTEXTURE MESHMAP=GrigariMarauder	NUM=1 TEXTURE=EyeFlick


#exec TEXTURE IMPORT NAME=GRI_PART1 FILE=Textures\Gri_Part1.pcx
#exec TEXTURE IMPORT NAME=GRI_PART2 FILE=Textures\Gri_Part2.pcx

var int NumParts;
var name StartPoints[20] , EndPoints[20];
var  class<DS9_GriGibbedPart> PartToSpawn[20]; 
var float DefxRate;				// chance of it going away
var float Damage,DamageRadius;
var vector momentum;

var DS9_GriGibbedSparks SparkMaster;

function PostBeginPlay()
{	
	local name DamageType ;
	local DS9_Grigari Gowner;

	if(level.bhighDetailMode)
	{
		SparkMaster = Spawn(class'DS9_GriGibbedSparks',self,,Location);
		SparkMaster.LifeSpan = 30;
		//SparkMaster.bhidden = true;
		SparkMaster.DrawScale = 0.0001;	
	}

	Gowner = DS9_Grigari(owner);
	if(Gowner == none)
		destroy();

	DamageType = Gowner.LastHitDamageType;
	
	if  ((DamageType == 'Grigari')		|| 
		 (DamageType == 'Exploded')		|| 			
			(DamageType == 'Slashed')			
		)
	{
		
		momentum = (-normal(owner.velocity) + vect(0.0,0.0,1.0))*(frand()+1.0)*100;
	}else{
		momentum = owner.velocity * 0.0;
	}
	
	

	
}

function SparkOut(vector outLocation)
{
	local CTVE_MultiMesh MM;
	local int i;
	
	if(level.bhighDetailMode && SparkMaster != none)
	{
		for(i=0;i<2;i++)
		{
			MM = SparkMaster.NewMultiMesh();
			if(MM != none)
			{
				MM.Location = outLocation + Vrand() * 3;		
				MM.LifeSpan = 1.3;
				MM.DrawScale = 0.15;
				MM.ScaleGlow=1.0;
				//SparkMaster.bhidden = false;
				MM.Velocity = Vrand() * (100 + (10 * Frand())) ;		
			}
		}
	}
}

/*************************************************************************************************************
  FUNCTION:     TakeDamage
  DESCRIPTION:  
*************************************************************************************************************/
function TakeDamage( int NDamage, Actor instigatedBy, Vector hitlocation, Vector momentuma, name damageType)
{
	local DS9_GriGibbedPart part;
	local vector Startv,Endv;
	local vector Startpv,Endpv;
	local rotator Rot,Rott;
	local int i;
	local ARD_LaserTurretExplosionWave ob;
	local DS9_GriDisinitFx disint;

	if(owner == none) 
	{
			
	}else{
		HurtRadius( Damage, DamageRadius, 'Exploded', 800.0, Owner.Location );
		//ob = Spawn(class'ARD.ARD_LaserTurretExplosionWave', self,, Owner.Location, Rotator(vect(1.0,0.0,0.0)));
		//ob.DrawScaleRate=30.0;
		//ob.ScaleGlow=0.4;
		//ob.DrawScale=0.4;
		//ob.lifespan=0.7;
		//ob.DrawScaleRateAcc=10.0;
		Spawn(class'DS9_ExplosionSound',self,,Location);
		for(i=0;i<NumParts;i++)
		{
			StartV=Location;
			EndV=Location;
			Startpv=Location;

		
			Owner.C3DGetAttachPtCoords( StartPoints[i], StartV, Rot );	
			Owner.C3DGetAttachPtCoords( EndPoints[i], EndV, Rott );		
			part = Spawn(PartToSpawn[i],self,,StartV, rotator(EndV - StartV) );
			SparkOut(StartV);
			SparkOut(EndV);
				if(part == none)
				{
					//	broadCastMessage("part in none");
					//	broadCastMessage(i);
				}
				else
					{
				part.C3DGetAttachPtCoords( 'starta', StartpV, Rot );		
				part.SetLocation(  ((StartV - Startpv) + part.Location) );	
				part.SetRandRotaionPaul();		
				part.FlyOut( momentum * 1 + 4 * (   Normal(  Normal(Part.Location - Location) + ( 100*VRand() )  )
									*vsize(momentum)*(0.3 + Frand())) + vect(0,0,50) );		
				if(level.bHighDetailMode)
				{ 
					if(DefxRate > Frand())
					{
						disint = Spawn(class'DS9_GriDisinitFx',part);
						//disint.bSound = false;
						Spawn(class'DS9_GriGibbedSparks',part,,EndV,Rotator(-momentum));			
					}
				}else{
					disint = Spawn(class'DS9_GriDisinitFx',part);				
					Spawn(class'DS9_GriGibbedSparks',part,,EndV,Rotator(-momentum));
				}
			}
		}
		owner.destroy();
	}	
	//destroy();	
}

