/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TurretMuzzleFlashHalo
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

*********************************************************************************/
class DS9_TurretMuzzleFlashHalo extends CTVE_Sprite;

//
// get the graphic resources we need
//

#exec TEXTURE IMPORT NAME=DS9_TurretMuzzleFlashHaloT FILE=Textures\JemM4RPulse.pcx


//#exec OBJ LOAD FILE=..\textures\DS9_JemM4Rifle.utx

var float ScaleFade;
var float GlowFade;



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
	event ChangeLocation( vector NewLocation, Rotator NewRotation )
	{

		//ScaleFade=0.75;
		//GlowFade=2.5;
		ScaleGlow=0.75;
		//DrawScale = 1.0;

		SetLocation(NewLocation);
		
		setRotation( NewRotation );
		bHidden =False;
		GoToState('Flashing');
	}
Begin:
	bHidden =True;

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


		//DrawScale = DeltaTime * ScaleFade;
		ScaleGlow -= DeltaTime * GlowFade;	

		
		if ( ScaleGlow < 0.3 ) 
		{
			bHidden =True;	
			//Destroy();
			GoToState('Rest');
		}
		
	}	

	/*****************************************************************************
	  FUNCTION:     ChangeLocation
	*****************************************************************************/
	event ChangeLocation( vector NewLocation, Rotator NewRotation )
	{

		//ScaleFade=0.75;
		//GlowFade=2.5;
		ScaleGlow=0.75;
		//DrawScale = 1.0;

		SetLocation(NewLocation);
		
		setRotation( NewRotation );
		bHidden =False;
	}
Begin:


}

