/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ScavengerProp
*
*  Author		 Paul Im
*
*********************************************************************************/

class DS9_ScavengerProp expands DS9_ScavengerPhy;

var	bool bAngled;

var float oldDeltaTimePaul;


/*****************************************************************************
  FUNCTION:     Throw
  DESCRIPTION:  Interface Functions Called by GRI Ai
*****************************************************************************/
Function Throw(vector targetv)
{
	//Velocity = ( oldLocation - Location)/oldDeltaTimePaul;
	Velocity = Normal(targetv) * 700;
	GotoState( 'Tumbling' );	
}
/*****************************************************************************
  FUNCTION:     DrapScavengerProp
  DESCRIPTION:  Interface Functions Called by GRI Ai
*****************************************************************************/
Function DrapScavengerProp()
{
	Velocity = vect(0,0,0);	
	GotoState( 'Tumbling' );	
}
/*****************************************************************************
  FUNCTION:     Pullout
  DESCRIPTION:  Interface Functions Called by GRI Ai
*****************************************************************************/
Function Pullout()
{	
	SetTimer( zapRate,false);
}
/*****************************************************************************
  FUNCTION:     Touch
*****************************************************************************/
Function Touch( Actor Other )
{
	if(Other.isa('Pawn') && !Other.isa('DS9_GrigariMarauder'))
	{
		Other.TakeDamage(10, None, Other.Location,Velocity,'flyingobject');
		Velocity = -Normal(Velocity)*10;
	}
}
/*****************************************************************************
  FUNCTION:     timer
*****************************************************************************/
function timer()
{
	
	local vector loc;
	local rotator Rot;

	C3DGetAttachPtCoords( 'connection', Loc, Rot );
	spawn(class'DS9_ConnectionSparks',self,,Loc,Rot );
	zapRateAcc += zapRateAcc;
	zapRate += zapRateAcc;
	if(zapRate<1.0){
			SetTimer( zapRate,false);
	}
}


Function Tick(float DeltaTime)
{
	oldDeltaTimePaul=DeltaTime;
}




