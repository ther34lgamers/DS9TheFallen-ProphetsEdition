//=============================================================================
//
// CTV_exCreatureFactory.
//
// Class to manage a group of creature spawn points (including itself)
//
//=============================================================================

class CTV_exCreatureFactory extends KeyPoint;

////////////////////////////////////////////////////////////////////////////////////
//	Variables
////////////////////////////////////////////////////////////////////////////////////
struct CreatureSpawnEntry
{
	var()	class<Pawn>			SpawnType;
	var()	float				CreationPercentage;
	var()	float				MaxAlive;
	var()	float				MaxToMake;
	var()	bool				bUse;
	var()	bool				bAlarmRunner;
	var()	bool				bBeamsIn;
	var()	Name				AlarmTag;
	var()	Name				Orders;
	var()	Name				OrdersTag;
	var()	class<inventory>	DropWhenKilled;
	var()	float				CollisionRadius;
	var()	float				CollisionHeight;
	var()	float				AwarenessRadius;
	var()	float				CallForHelpDistance;
	var()	float				HearingThreshold;
	var		int					CreatureCount;
	var		int					LivingCount;
};

var					CreatureSpawnEntry		SpawnCreature[5];
var( Creatures )	CreatureSpawnEntry		Spawn1;
var( Creatures )	CreatureSpawnEntry		Spawn2;
var( Creatures )	CreatureSpawnEntry		Spawn3;
var( Creatures )	CreatureSpawnEntry		Spawn4;
var( Creatures )	CreatureSpawnEntry		Spawn5;

var()	enum EDistribution
{
	DIST_Random,
	DIST_Constant,
	DIST_Instant
} Distribution;

var()				Name					ItemTag;				// tag assigned to all creatures spawned from this factory
var()				bool					bPlayerOnly;			// only the player can trigger this
var()				bool					bHiddenOnly;			// only spawn when the player is not viewing
var()				bool					bStops;					// stops spawning when trigger is no longer being touched
var()				float					maxCreaturesAlive;		// max creatures alive at any one time
var()				float					maxCreatures;			// max number of creatures this factory may spawn
var()				float					SpawnRate;				// rate of spawn, in seconds ( used by Constant Distributed )
var()				float					minSpawnRate;			// minimum time inbetween spawns
var()				bool					bCovert;				// whether or not it can spawn in view of the player

var					int						numSpawnSpots;			// number of places this creature factory can spawn from
var					CTV_SpawnPoint			SpawnSpots[16];			// the places this creature factory can spawn from
var					int						SpawnedCreatureCount;	// the number of active creatures created from this factory
var					int						numLiveSpawns;			// number of creatures spawned that are still alive

var()				bool					bToggles;				// stops spawning when instigator trigger event occurs again
var					Name					LastEvent;

////////////////////////////////////////////////////////////////////////////////////
//	Functions
////////////////////////////////////////////////////////////////////////////////////
function PostBeginPlay()
{
	local int				x;
	local CTV_SpawnPoint	spawnP;

	SpawnCreature[0]=Spawn1;
	SpawnCreature[1]=Spawn2;
	SpawnCreature[2]=Spawn3;
	SpawnCreature[3]=Spawn4;
	SpawnCreature[4]=Spawn5;
	
	numSpawnSpots = 0;
	SpawnedCreatureCount = 0;
	numLiveSpawns = 0;

	for( x = 0; x < 5; x++ )
	{
		SpawnCreature[x].LivingCount = 0;
		SpawnCreature[x].CreatureCount = 0;
	}

	Super.PostBeginPlay();

	foreach AllActors( class'CTV_SpawnPoint', spawnP, self.tag )
	{
		if ( numSpawnSpots < 16 )
		{
			SpawnSpots[numSpawnSpots] = spawnP;
			spawnP.SpawnManager = Self;
			numSpawnSpots++;
		}
		else
			break;
	}
}

////////////////////////////////////////////////////////////////////////////////////
//	States
////////////////////////////////////////////////////////////////////////////////////

//*****************************************************************************
//	Idle
//*****************************************************************************
Auto State() Idle
{
	//-----------------------------------------------------------------------------
	//	Idle:Trigger
	//-----------------------------------------------------------------------------
	function Trigger( actor Other, pawn EventInstigator )
	{
		local actor A;

		if ( Event != '' )
		{
			LastEvent = Event;

			foreach AllActors( class'Actor', A, Event )
			{
				A.Trigger( self, EventInstigator );
			}
		}

		//log("Trigger - Going to Spawning");
		GotoState('Spawning','Begin');
	}

	//-----------------------------------------------------------------------------
	//	Idle:Touch
	//-----------------------------------------------------------------------------
	function Touch( actor Other )
	{
		local pawn otherPawn;

		//log("Touch");

		OtherPawn = Pawn(Other);
		if ( OtherPawn != None && (!bPlayerOnly || OtherPawn.IsA('PlayerPawn')) )
		{
			//log("Touch - calling trigger");
			Trigger(Other, OtherPawn);
		}
	}

Begin:
	//log("creature factory - Begin");

}


//*****************************************************************************
//	Spawning
//*****************************************************************************
State Spawning
{
	//-----------------------------------------------------------------------------
	//	Spawning:UnTouch
	//-----------------------------------------------------------------------------
	function UnTouch( Actor Other )
	{
		if ( bStops )
		{
			GotoState('Idle','Begin');
		}
	}

	//-----------------------------------------------------------------------------
	//	Spawning:Trigger
	//-----------------------------------------------------------------------------
	function Trigger( actor Other, pawn EventInstigator )
	{
		if ( bToggles && (LastEvent==Event)	)
			GotoState('Idle');
		
	}

	//-----------------------------------------------------------------------------
	//	Spawning:BeginState
	//-----------------------------------------------------------------------------
	function BeginState()
	{
		if ( !bStops )
			Disable('UnTouch');
	}

	//-----------------------------------------------------------------------------
	//	Spawning:LostChild
	//-----------------------------------------------------------------------------
	function LostChild( Actor Other )
	{
		local int x;

		//log("Lost Child -"$Other);

		for ( x = 0; x < 5; x++ )
		{
			// per creature type
			if ( Other.Class == SpawnCreature[x].SpawnType && (Pawn(Other).Health < 0))
			{
				numLiveSpawns--;					// global count
				SpawnCreature[x].LivingCount--;
			}
		}

	}

	//-----------------------------------------------------------------------------
	//	Spawning:SetStartingOrders
	//-----------------------------------------------------------------------------
	function bool SetStartingOrders( actor spawn, int SpawnType )
	{
		if ( SpawnCreature[SpawnType].Orders == 'Patroling' )
			Pawn(Spawn).Orders = Patroling;
		else if ( SpawnCreature[SpawnType].Orders == 'Roamer' )
			Pawn(Spawn).Orders = Roamer;
		else if ( SpawnCreature[SpawnType].Orders == 'HardPatrol' )
			Pawn(Spawn).Orders = HardPatrol;
		else if ( SpawnCreature[SpawnType].Orders == 'HardGuard' )
			Pawn(Spawn).Orders = HardGuard;
		else if ( SpawnCreature[SpawnType].Orders == 'Waiter' )
			Pawn(Spawn).Orders = Waiter;
		else if ( SpawnCreature[SpawnType].Orders == 'Worker' )
			Pawn(Spawn).Orders = Worker;
		else if ( SpawnCreature[SpawnType].Orders == 'Hunter' )
			Pawn(Spawn).Orders = Hunter;
		else if ( SpawnCreature[SpawnType].Orders == 'Sniper' )
			Pawn(Spawn).Orders = Sniper;
		else
			Pawn(Spawn).Orders = Waiter;
	}
	
	//-----------------------------------------------------------------------------
	//	Spawning:TrySpawn
	//-----------------------------------------------------------------------------
	function TrySpawn( int spawntype, optional bool bfixedStart, optional int StartLoc )
	{
		local int		spawnLoc;
		local actor		temp;
		local vector	HitLocation, HitNormal;
		local actor		HitActor;
		local bool		bSpawnPointFound;
		local int		FirstChoiceSpawnLoc;


		if ( bfixedStart )
		{
			if ( StartLoc > numSpawnSpots )	// make sure we don't spawn more than we actually can
			{
				log("Attempted to spawn more creatures than we have spawn points for   :"$Self);
				return;
			}

			spawnloc = StartLoc;
		}
		else
		{
			spawnLoc = Rand(numSpawnSpots);
		}

		FirstChoiceSpawnLoc = SpawnLoc;
		bSpawnPointFound = FALSE;

		if ((SpawnCreature[SpawnType].MaxAlive > SpawnCreature[SpawnType].LivingCount ) &&
			(SpawnCreature[SpawnType].CreatureCount <= SpawnCreature[SpawnType].MaxToMake) )
		{
			// log("Attempting Spawn");
			if ( bCovert )
			{
				while ( !bSpawnPointFound )
				{
					HitActor = Trace(HitLocation, HitNormal, Level.Player.Location, SpawnSpots[spawnLoc].Location);
					if ( HitActor != None )
					{
						bSpawnPointFound = TRUE;
					}
					else
					{	
						// tried one spawn point, didn't succeed
						SpawnLoc++;									// increment which spawn point to spawn from
						if ( SpawnLoc > numSpawnSpots )				// if too many, wrap around
							SpawnLoc = 0;
						if ( FirstChoiceSpawnLoc == SpawnLoc )		// have I tried them all? if so, return
						{
							log("Tried All SpawnPoints");
							return;
						}
					}
				}					
			}

			if ( ItemTag == '' )
				ItemTag = 'Spawned';
			
			if ( SpawnCreature[SpawnType].SpawnType != None )
				temp = Spawn( SpawnCreature[SpawnType].SpawnType, self, ItemTag, SpawnSpots[spawnloc].Location, SpawnSpots[spawnloc].Rotation);
			else
				temp = None;

			// did we actually spawn it
			if ( temp != None && Temp.IsA('CTVE_Pawn'))
			{
				SetStartingOrders( temp, SpawnType );
				if ( SpawnCreature[SpawnType].AlarmTag != '' )
					Pawn(temp).AlarmPointTag = SpawnCreature[SpawnType].AlarmTag;
				if ( SpawnCreature[SpawnType].OrdersTag != '' )
					Pawn(temp).Tag = SpawnCreature[SpawnType].OrdersTag;
				if ( SpawnCreature[SpawnType].DropWhenKilled != None )
					Pawn(temp).DropWhenKilled = SpawnCreature[SpawnType].DropWhenKilled;
				if ( SpawnCreature[SpawnType].CollisionRadius != 0.0 )
					Pawn(temp).ResizeActor( SpawnCreature[SpawnType].CollisionRadius,
											SpawnCreature[SpawnType].CollisionHeight,
											TRUE,
											TRUE);
				if ( SpawnCreature[SpawnType].AwarenessRadius != 0.0 )
					CTVE_Pawn(temp).AwarenessRadius = SpawnCreature[SpawnType].AwarenessRadius;
				if ( SpawnCreature[SpawnType].CallForHelpDistance != 0.0 )
					CTV_AiPawn(temp).CallForHelpDistance = SpawnCreature[SpawnType].CallForHelpDistance;
				if ( SpawnCreature[SpawnType].HearingThreshold != 0.0 )
					CTVE_Pawn(temp).HearingThreshold = SpawnCreature[SpawnType].HearingThreshold;
				CTVE_Pawn(temp).bTransportsIn = SpawnCreature[SpawnType].bBeamsIn;
				Pawn(temp).bAlarmRunner = SpawnCreature[SpawnType].bAlarmRunner;
			}

			if ( temp != None )
			{
				SpawnCreature[SpawnType].LivingCount++;
				SpawnCreature[SpawnType].CreatureCount++;
				numLiveSpawns++;
				SpawnedCreatureCount++;
			}
		}

	}

	//-----------------------------------------------------------------------------
	//	Spawning:Instant
	//-----------------------------------------------------------------------------
	function SpawnInstant()
	{
		local int x,y,z;

		z = 0;

		for ( x = 0; x < 5; x++ )
		{
			if ( SpawnCreature[x].bUse )
			{
				for ( y = 0; y < SpawnCreature[x].MaxToMake; y++ )
				{
					if ( ( SpawnedCreatureCount < MaxCreatures ) && ( numLiveSpawns < MaxCreaturesAlive ) )
					{
						TrySpawn(x, TRUE, z);
						z++;
					}
				}
			}
		}
	}

	//-----------------------------------------------------------------------------
	//	Spawning:Tick
	//-----------------------------------------------------------------------------
	function Tick( float DeltaTime )
	{
		if ( SpawnedCreatureCount >= MaxCreatures )
			Self.Destroy();
	}

	//-----------------------------------------------------------------------------
	//	Spawning:Timer
	//-----------------------------------------------------------------------------
	function Timer()
	{
		local float totalPercentages;
		local float percentage;
		local float RunningPercentage;
		local float	temp;
		local int	x,y;

		// for instant spawning of multiple objects....
		if ( Distribution == DIST_Instant )
		{
			SpawnInstant();
			DetermineNextDistribution();
			return;
		}

		// for non-instant spawning of multiple objects......
		totalPercentages = 0;
		RunningPercentage = 0;
		percentage = 0;

		// first can I even make any more creatures?
		if ( ( SpawnedCreatureCount < MaxCreatures ) && ( numLiveSpawns < MaxCreaturesAlive ) )
		{
			// ok, I can make more, now figure out which creature to make
			for ( x = 0; x < 5; x++ )
			{
				if ( SpawnCreature[x].bUse )
				{
					percentage += SpawnCreature[x].CreationPercentage;
					totalPercentages += 1.0;
				}
			}
			
			temp = FRand();

			for ( y = 0; y<5; y++ )
			{
				if ( SpawnCreature[y].bUse && (SpawnCreature[y].CreationPercentage+RunningPercentage > temp) )
					TrySpawn(y);
				else
					RunningPercentage += SpawnCreature[y].CreationPercentage;
			}
		}

		DetermineNextDistribution();
	}

	//-----------------------------------------------------------------------------
	//	Spawning:DetermineNextDistribution
	//-----------------------------------------------------------------------------
	function DetermineNextDistribution()
	{
		local float nextSpawnTime;
		
		switch Distribution
		{
		case DIST_Random:
			nextSpawnTime = FRand() + FRand() + FRand() + minSpawnRate;	
			break;

		case DIST_Instant:
		case DIST_Constant:
			if ( SpawnRate < minSpawnRate )
				nextSpawnTime = SpawnRate + minSpawnRate;
			else
				nextSpawnTime = SpawnRate;
			break;
		}

		SetTimer( nextSpawnTime, FALSE);
	}

Begin:
//	log("spawning - Begin");

	DetermineNextDistribution();	

}




