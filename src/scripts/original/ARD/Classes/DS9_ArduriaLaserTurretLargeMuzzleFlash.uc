/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ArduriaLaserTurretLargeMuzzleFlash
*
*  Author        Paul Im
*
*  Date          00-3-12
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
/*********************************************************************************
 Muzzle Flash with some Camera Motion blur like aikra

*********************************************************************************/
class DS9_ArduriaLaserTurretLargeMuzzleFlash extends Actor;

//
// get the graphic resources we need
//

#exec MESH C3DIMPORT MESH=TurretMuzzleFlash2 C3DFILE=MODELS\TurretMuzzleFlash2.c3d
#exec MESH C3DIMPORT MESH=TurretMuzzleFlash3 C3DFILE=MODELS\TurretMuzzleFlash3.c3d



var	  float fLightRadius;		//Radius rate
var   float AnimIndex;			
var	  Mesh MeshArray[4];
var   int  MaxMesh;
var   float DrawScaleT;

function PostBeginPlay()
{
	local Rotator r;
	
	//fLightRadius = default.lightRadius;
	animIndex= rand(1);
	Mesh = MeshArray[AnimIndex];
	
	colorFilter.x = 0;
	colorFilter.y = 0;
	colorFilter.z = 1;
	r = Rotation;
	r.roll = rand( 65536 );
	setRotation( r );
}

/*****************************************************************************
  FUNCTION:     Tick
*****************************************************************************/
event Tick( float DeltaTime )
{

	DrawScaleT -= DeltaTime * 200.0;
	//ScaleGlow -= DeltaTime * 4.0;
	animIndex += DeltaTime * 30.0;

	ScaleGlow = 0.5 +  rand(1.0);;

	if(MaxMesh <= AnimIndex)
            AnimIndex = 0.0;

    Mesh = MeshArray[AnimIndex];


	/*if(	fLightRadius > 0.0  )
	{
		fLightRadius -= 20.0 * DeltaTime;
		LightRadius = fLightRadius;
	}else{
		LightRadius = 0;
	}*/

	if ( DrawScaleT < 0.0 ) Destroy();
	if ( ScaleGlow < 0.3 )
		LightOff();
}	


/*****************************************************************************
  FUNCTION:     LightOff
*****************************************************************************/
function LightOff()
{
     LightType=LT_None;
	 LightEffect=LE_None;
}

