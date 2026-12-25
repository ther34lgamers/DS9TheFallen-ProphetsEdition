/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class		CTVE_ModelTest
*
*  Author		Lee Cooper
*
*  Date			00-09-16
*
*  Portability	Platform dependent (unreal)
*
*  Description	Test file for displaying all game classes.
*
*********************************************************************************/

class CTVE_ModelTest expands Actor;

var actor CurrAct;
var name ClassName;

var int AnimIndex;
var name SourceName;

var int NumAnims;
var int NumAttachPts;


event PreBeginPlay()
{
	// Setup initial mesh etc.
	MoveOn( 0 );
}


function UpdateAnim()
{
	local name AnimName;

	AnimName = C3DGetAnimName(AnimIndex);

	if ( AnimName == '' )
	{
		AnimIndex = 0;
		AnimName = C3DGetAnimName(AnimIndex);
	}

	LoopAnim( AnimName, 1.0 );

	SourceName = C3DGetAnimSource( AnimIndex );
	broadcastmessage( ClassName$ " " $Mesh$ " " $AnimIndex$ "/" $NumAnims$ " " $AnimName$ " " $SourceName$ " " $NumAttachPts );

}


function MoveOn( int Flag )
{
	local vector pos;

	C3DGetNextClassProps( CurrAct, ClassName, Flag );

	Mesh = CurrAct.Mesh;
	SetCollisionSize( CurrAct.CollisionRadius, CurrAct.CollisionHeight );
	DrawScale = CurrAct.DrawScale;

    CurrAct.C3DGetNumAnims( NumAnims );
	CurrAct.C3DGetNumAttachPts( NumAttachPts );

	// Place model at correct height
	pos = Location;


	// If this model is world collidable and has CollisionHeight set up then
	// position on floor, else place it hovering at player height.
	if ( CollisionHeight != 0 && CurrAct.bCollideWorld == True ) 
		pos.Z = level.player.Location.Z - level.player.CollisionHeight + CurrAct.CollisionHeight;
	else pos.Z = level.player.Location.Z;

	SetLocation( pos );


	C3DInitAltMeshes( Mesh );
	UpdateMultiSkins();


	UpdateAnim();
}


// Control functions called from player.
function DBG_NextActor()
{
	MoveOn( 0 );
}

function DBG_NextPawn()
{
	MoveOn( 1 );
}

function DBG_NextAnim()
{
	AnimIndex++;
	UpdateAnim();
}

function DBG_NextAnim10()
{
	AnimIndex += 10;
	UpdateAnim();
}

function DBG_BackAnim10()
{
	AnimIndex -= 10;
	UpdateAnim();
}


function DBG_Thumb( int Op )
{
	C3DThumbDebug( Op );
}

defaultproperties
{
      DrawType=2
      CollisionRadius=0.000000
      CollisionHeight=0.000000
      bProjectsShadows=True
}
