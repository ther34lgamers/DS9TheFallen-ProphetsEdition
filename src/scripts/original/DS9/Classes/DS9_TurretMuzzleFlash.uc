/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TurretMuzzleFlash
*
*  Author        Paul Im
*
*  Date          00-3-20
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
/*********************************************************************************
 Muzzle Flash with some Camera Motion blur like aikra 

*********************************************************************************/
class DS9_TurretMuzzleFlash extends Actor;

//
// get the graphic resources we need
//

#exec MESH C3DIMPORT MESH=TurretMuzzleFlash2 C3DFILE=..\ds9\MODELS\TurretMuzzleFlash2.c3d
#exec MESH C3DIMPORT MESH=TurretMuzzleFlash3 C3DFILE=..\ds9\MODELS\TurretMuzzleFlash3.c3d



var	  float fLightRadius;		//Radius rate
var   float AnimIndex;			
var	  Mesh MeshArray[4];
var   int  MaxMesh;


/*****************************************************************************
	  FUNCTION:     ChangeLocation
*****************************************************************************/
Function ChangeLocation( vector NewLocation, Rotator NewRotation )
{
	
}

/*****************************************************************************
	  STATE:     Rest
*****************************************************************************/
Auto State Rest
{

	
	/*****************************************************************************
	  FUNCTION:     ChangeLocation
	*****************************************************************************/
	Function ChangeLocation( vector NewLocation, Rotator NewRotation )
	{
			
		ScaleGlow=1.0;
		DrawScale=4.0;

		SetLocation(NewLocation);
		

		
		animIndex= rand(1);
		Mesh = MeshArray[AnimIndex];

		//NewRotation = Rotation;
		NewRotation.roll = rand( 65536 );
		setRotation( NewRotation );
		bHidden =False;
		GotoState('Flashing');
	}
Begin:
	bHidden =True;
	colorFilter.y =0.5;
	colorFilter.z =1.0;
	colorFilter.x =0.5;

}

/*****************************************************************************
	  STATE:     Flashing
*****************************************************************************/
State Flashing
{

	/*****************************************************************************
	  FUNCTION:     Tick   
	*****************************************************************************/
	event Tick( float DeltaTime )
	{

		DrawScale -= DeltaTime * 10.0;
		ScaleGlow -= DeltaTime * 3.0;
		animIndex += DeltaTime * 40.0;

		if(MaxMesh <= AnimIndex)
				AnimIndex = 0.0;

		Mesh = MeshArray[AnimIndex];
		

		if ( DrawScale < 0.0 ) 
		{
			//Destroy();
			bHidden =True;
			GotoState('Rest');
		}
		
	}	

	/*****************************************************************************
	  FUNCTION:     ChangeLocation
	*****************************************************************************/
	Function ChangeLocation( vector NewLocation, Rotator NewRotation )
	{
			
		ScaleGlow=1.0;
		DrawScale=4.0;

		SetLocation(NewLocation);
		

		
		animIndex= rand(1);
		Mesh = MeshArray[AnimIndex];

		//NewRotation = Rotation;
		NewRotation.roll = rand( 65536 );
		setRotation( NewRotation );
		bHidden =False;
		
	}
}


