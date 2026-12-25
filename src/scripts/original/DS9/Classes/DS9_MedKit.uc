//=============================================================================
// DS9_MedKit.
//=============================================================================
class DS9_MedKit expands Pickup;

#exec MESH C3DIMPORT MESH=DS9_MedKit C3DFILE=MODELS\DS9_MedKit_d.c3d

var() int NumRedHypoSpray;
var() int NumYellowHypoSpray;

var localized string MaxedOutHypos;

function bool CanPlayerHaveMe()
{
	local int maxAddRed, maxAddYellow;
	local Inventory Inv;
	local DS9_HypoSprayRed redSpray;
	local DS9_HypoSprayYellow yellowSpray;

	Inv = Level.Player.Inventory;
	
	maxAddRed = numRedHypoSpray;
	maxAddYellow = NumYellowHypoSpray;

	while( Inv != None )
	{
		if( DS9_HypoSprayRed ( Inv ) != None )
			maxAddRed = 2 - DS9_HypoSprayRed ( Inv ).NumCopies;
		if( DS9_HypoSprayYellow ( Inv ) != None )
			maxAddYellow = 2 - DS9_HypoSprayYellow ( Inv ).NumCopies;

		Inv = Inv.Inventory;
	}

	if( maxAddRed < 1 && maxAddYellow < 1 )
	{
		if( Level.Player.myHud != None )
			Level.Player.myHud.HudMessage( MaxedOutHypos );
		return false; // leave med kit we can't use any of it
	}
	
	return true;
}

auto state Pickup
{
	function Touch( actor Other )
	{
		local int i;
		local int maxAddRed, maxAddYellow;
		local Inventory Inv;
		local DS9_HypoSprayRed redSpray;
		local DS9_HypoSprayYellow yellowSpray;
		local inventory pickUp;

		if ( Level.Player == Other && Level.Player.CanYouPickMeUp( self ) )
		{
			Inv = Level.Player.Inventory;
	
			maxAddRed = numRedHypoSpray;
			maxAddYellow = NumYellowHypoSpray;

			while( Inv != None )
			{
				if( DS9_HypoSprayRed ( Inv ) != None )
				{
					maxAddRed = 2 - DS9_HypoSprayRed ( Inv ).NumCopies;
					redSpray = DS9_HypoSprayRed ( Inv );
				}

				if( DS9_HypoSprayYellow ( Inv ) != None )
				{
					maxAddYellow = 2 - DS9_HypoSprayYellow ( Inv ).NumCopies;
					yellowSpray = DS9_HypoSprayYellow( Inv );
				}

				Inv = Inv.Inventory;
			}

			if( maxAddRed < 1 && maxAddYellow < 1 )
			{
				if( Level.Player.myHud != None )
					Level.Player.myHud.HudMessage( MaxedOutHypos );
				return; // leave med kit we can't use any of it
			}

			if( maxAddRed > numRedHypoSpray )
				maxAddRed = numRedHypoSpray;
			if( maxAddYellow > NumYellowHypoSpray )
				maxAddYellow = NumYellowHypoSpray;

			if( Level.Player.myHud != None )
			{
				Level.Player.myHud.HudMessage( TricorderName );	// make sure my name appears, not hyposprays
			}

			for( i = 0; i < maxAddRed; ++i )
			{
				if( redSpray == None )
				{
					pickUp = Spawn(class'DS9_HypoSprayRed' );
					pickUp.GiveTo( Level.Player );
				}
				else
				{
					++redSpray.NumCopies;
				}
				--numRedHypoSpray;

				break; // only support 1 right now
			}
			for( i = 0; i < maxAddYellow; ++i )
			{
				if( yellowSpray == None )
				{
					pickUp = Spawn(class'DS9_HypoSprayYellow' );
					pickUp.GiveTo( Level.Player );
				}
				else
				{
					++yellowSpray.NumCopies;
				}
				--numYellowHypoSpray;

				break; // only support 1 right now
			}

			// we destroy ourself and leave extras lying on the ground
			for( i = 0; i < numRedHypoSpray; ++i )
			{
				redSpray = Spawn(class'DS9_HypoSprayRed', Level,, Location );
			}
			for( i = 0; i < numYellowHypoSpray; ++i )
			{
				yellowSpray = Spawn(class'DS9_HypoSprayYellow', Level,, Location );
			}

			Destroy();
		}
	}
}

