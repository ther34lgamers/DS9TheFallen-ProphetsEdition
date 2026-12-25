/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FishTank
*
*  Author        Michel de Messieres
*
*  Date          00-09-12
*
*********************************************************************************/

class DS9_FishTank extends Effects;

var() int NumFish;
var() float Width, Length, Height;
var() float MinSize, MaxSize;

auto state Swimming
{
begin:
	LoopAnim('sr3_smallfish' , 3 );	
}

function PostBeginPlay()
{
	local int i;

	CreateMultiMeshBase();

	if( MultiMesh == None )
	{
		Destroy();
		return;
	}

	MultiMesh.Vect1 = Location - Vect(1,0,0) * Width * 0.5 - Vect(0,1,0) * Length * 0.5 - Vect(0,0,1) * Height * 0.5;
	MultiMesh.Vect2 = Location + Vect(1,0,0) * Width * 0.5 + Vect(0,1,0) * Length * 0.5 + Vect(0,0,1) * Height * 0.5;

	for( i = 0; i < NumFish; ++i )
		NewFish();
}

function Trigger(actor Other, pawn EventInstigator)
{	
	if( MultiMesh != None )
	{
		SetTimer( 5.0 + FRand() * 5, false );
		MultiMesh.bUse = true;
	}
}

function Timer()
{
	if( MultiMesh != None )
		MultiMesh.bUse = false;
}

function NewFish()
{
	local CTVE_MultiMesh MM;

	MM = MultiMesh.NewUninitialized();

	MM.Style = 1;					// STY_Normal
	MM.ColorFilter = Vect( 1,1,1 );
	MM.ScaleGlow = 1.0;
	MM.Lifespan = 0;
	MM.Velocity = Vect( 0,0,0 );
	MM.DrawScale = MinSize + ( MaxSize - MinSize ) * FRand();
	MM.Location = Location;
	MM.Vect1 = Vect( 0,0,0 ); 
}
	
