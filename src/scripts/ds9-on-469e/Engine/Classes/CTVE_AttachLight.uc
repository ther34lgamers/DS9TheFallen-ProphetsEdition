/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_AttachLight
*
*  Author        Gary Priest
*
*  Date          00-09-02
*
*********************************************************************************/

class CTVE_AttachLight expands Light;

var() name AttachTag;

function PostBeginPlay()
{
	local Actor A;

	if ( AttachTag != '' )
	{
		foreach AllActors( class 'Actor', A, AttachTag )
		{
//			log("********* Found Base **********");
			SetBase( A );
			return;
		}
		foreach GhostActors( class 'Actor', A, AttachTag, true )
		{
			SetBase( A );
			return;
		}
	}

//	log("********* Could not find Base **********");
}

defaultproperties
{
      bStatic=False
      bNoDelete=False
      bMovable=True
}
