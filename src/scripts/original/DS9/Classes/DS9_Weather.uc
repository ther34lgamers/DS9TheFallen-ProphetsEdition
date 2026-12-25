/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Weather
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   Management class for rain, snow, hail, typhoons ...
*
*********************************************************************************/

class DS9_Weather expands CTVE_Weather;

/*****************************************************************************
  FUNCTION:     PostBeginPlay
  DESCRIPTION:
*****************************************************************************/
function PostBeginPlay()
{
	LoadWeatherBlocks();
	Super.PostBeginPlay();
}

/*****************************************************************************
  FUNCTION:     LoadWeatherBlocks
  DESCRIPTION:
*****************************************************************************/
function LoadWeatherBlocks()
{
	local DS9_WeatherBlock A;
	local int attempts;
	local int arraySize;

	NumBlocks = 0;

	arraySize = ArrayCount( Block );

	ForEach AllActors( class'DS9_WeatherBlock', A )
	{
		if( NumBlocks < arraySize )
		{
			Block[ NumBlocks ].Pos	  = A.Location;
			Block[ NumBlocks ].Radius = A.CollisionRadius + 1;
			Block[ NumBlocks ].Height = A.CollisionHeight + 1 + AdjustZ;

			if( A.bBox )
				Block[ NumBlocks ].bBox = 1;
			else
				Block[ NumBlocks ].bBox = 0;

			Block[ NumBlocks ].XSize = A.Breadth;
			Block[ NumBlocks ].YSize = A.Width;
			Block[ NumBlocks ].ZSize = A.Height;

			if( Block[ NumBlocks ].XSize != 0 )
				Block[ NumBlocks ].XSize += 2;
			if( Block[ NumBlocks ].YSize != 0 )
				Block[ NumBlocks ].YSize += 2;
			if( Block[ NumBlocks ].ZSize != 0 )
				Block[ NumBlocks ].ZSize += 2 + AdjustZ;

			Block[ NumBlocks ].SpawnRange = A.WeatherSpawnRange;

			if( Block[ NumBlocks ].SpawnRange <= 0 && bInvertWeatherBlockers )
				Block[ NumBlocks ].SpawnRange = 8000;	// default for an inverted blocker

			A.Destroy(); // we store it locally, so we can delete the info

			++ NumBlocks;
		}

		++attempts;
	}

	log( "Weather System Loaded " $ NumBlocks $ " weather blockers out of " $ attempts );
}


/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
