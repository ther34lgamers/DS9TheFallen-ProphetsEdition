/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_CommunicationBlocker
*
*  Author        Michel de Messieres
*
*  Date          00-11-00
*
*********************************************************************************/
class CTVE_CommunicationBlocker extends CTVE_Engine;

var() bool bValidIfPlayerSameZone;

function bool BlockingPlayer()
{
	local Actor A;
	local vector v;

	if( Level.Player == None )
		return false;

	if( bValidIfPlayerSameZone )
	{
		if( Level.Player.Region.Zone == Region.Zone )
			return true;
		else
			return false;
	}
	else
	{
		v = Level.Player.Location - Location;
		if( Abs( v.Z ) < CollisionHeight + Level.Player.CollisionHeight )
		{		
			v.z = 0;
			if( VSize( v ) < CollisionRadius + Level.Player.CollisionRadius )
				return true;
		}
	}

	return false;
}

defaultproperties
{
      bHidden=True
      CollisionRadius=50.000000
      CollisionHeight=100.000000
      bCollideActors=True
}
