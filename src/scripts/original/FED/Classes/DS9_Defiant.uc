/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Defiant
*
*  Author        Simon Hallam & Paul Im
*
*  Date          00-03-06
*
*  Portability   Platform dependent (unreal)
*
*  Description
*********************************************************************************/
class DS9_Defiant expands DS9_Decoration_Federation;
						
//
// import the graphic resources we need
//
#exec MESH C3DIMPORT MESH=DS9_Defiant C3DFILE=MODELS\DS9_Defiant.c3d

var() float ShieldSizet;
var() float ShakeSizet;
var() float ShakeSizeX;
var() float ShakeSizeY;
var() float ShakeSizeZ;
var() float ShakeTime;
var() int	Layers;

/*****************************************************************************
  FUNCTION      TakeDamage
*****************************************************************************/
function TakeDamage(int NDamage,
                    Actor instigatedBy,
                    Vector hitlocation,
                    Vector momentum,
                    name damageType)
{		
	local DS9_DefiantShieldBig ob;
	local int i;

	for(i=0;i<Layers;i++)
	{
		ob = Spawn(class'DS9_DefiantShieldBig',self,,Location,Rotation);
		//ob.Settings(ShieldSizet ,ShakeSizet);
		ob.Settings(ShieldSizet,ShakeSizet,ShakeSizeX,ShakeSizeY,ShakeSizeZ,ShakeTime);	
	}
}

/*****************************************************************************
  FUNCTION:     CutSceneFire
  DESCRIPTION:
  REVISIONS:    00-10-04 Simon  -started-
*****************************************************************************/
function CutSceneFire(optional actor TargetActor)
{
    local FED_DefiantProj Proj;
	local vector vlu, vld, vru, vrd;
	local rotator rot;

	C3DGetAttachPtCoords('FireUpL', vlu, rot);
	C3DGetAttachPtCoords('FireDownL', vld, rot);
	C3DGetAttachPtCoords('FireUpR', vru, rot);
	C3DGetAttachPtCoords('FireDownR', vrd, rot);

    if(TargetActor != NONE)
    {
        Spawn(class'FED_DefiantProj', self,, vlu, rotator(TargetActor.Location - vlu));
        Spawn(class'FED_DefiantProj', self,, vru, rotator(TargetActor.Location - vru));
        Spawn(class'FED_DefiantProj', self,, vld, rotator(TargetActor.Location - vld));
        Spawn(class'FED_DefiantProj', self,, vrd, rotator(TargetActor.Location - vrd));
    }
    else
    {
        Spawn(class'FED_DefiantProj', self,, vlu, rotator(-vector(Rotation)));
        Spawn(class'FED_DefiantProj', self,, vru, rotator(-vector(Rotation)));
        Spawn(class'FED_DefiantProj', self,, vld, rotator(-vector(Rotation)));
        Spawn(class'FED_DefiantProj', self,, vrd, rotator(-vector(Rotation)));
    }
}

/*****************************************************************************
  FUNCTION:     Trigger
  DESCRIPTION:
  REVISIONS:    00-10-04 Simon  -started-
*****************************************************************************/
event Trigger(actor Other, pawn EventInstigator)
{
    CutSceneFire();
}

