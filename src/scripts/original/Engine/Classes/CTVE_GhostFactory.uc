//=============================================================================
// CTVE_GhostFactory.
// Created by Gary Priest 07/29/00
//=============================================================================
class CTVE_GhostFactory extends KeyPoint;

/*
	The GhostFactory is meant to replace the old CreatureFactory

	It uses "ghosted" actors as a template to clone the actors it spawns. In
	this way, you can tailor the entire property set of an actor to the exact
	way you want it, place it somewhere in the level, set it's variable
	"bIsGhost" to true (under "shutdown"), and then spawn as many clones of this
	"ghosted" actor as you want.

	Not only does this give you the altimate in flexibility to adjust an actors
	properties, but it also gives you the advantage of being able to play-test
	your actors before setting them as ghosts to use as templates.

	The "GhostFactory" spawns the cloned actors at its location, or at the
	location of any "slaves" it has control of (see below).

	The GhostFactory will spawn as many actors as you specify in the variable
	"MaxToSpawn" (if this is set to zero then the factory never stops spawning).

	You can specify how many actors should exist at any one time by setting the 
	variable "MaxAliveAtOnce".

	You can specify up to four different "ghosted" actors to clone by filling in
	the table "GhostTemplates" with the "Tag" names of the ghosted actors.

	If you wish to pick templates at random from this table, set the variable
	"bPickTemplatesTandomly" to true, otherwise the factory will clone the 
	actors in the order they appear in the table.

	You can make other Ghostfactory actors "slaves" of a main GhostFactory by
	setting the "Event" name of the main factory the same as the "Tag" names of
	other GhostFactories. If this is set correctly you'll see the usual red line
	joining the main factory to its slaves.

	If a factory has slaves, it will pick either itself or one of its slaves as
	the spawning location of actors it creates. If the slave has any ghost actors
	specified in its "GhostTemplates" then only one of these can be generated at
	the slaves location, otherwise the main factories templates are used.

	If you wish the main factory to pick a slave (or itself) at random as the
	spawn point, set the variable "bPickSlavesRandomly" to true, otherwise the 
	slaves will be used in sequence.

	NOTE: Variables other than the contents of "GhostTemplates" are ignored if
	the factory is a slave to another. The main controllng factory determines
	the number of actors to spawn, etc.

	As with most "generator" style actors you can specify whether the GhostFactory
	is turned on as soon as the game starts by setting "bInitiallyActive" to true.
	If "bInitiallyActive" is set to false, then the factory needs to be triggered
	on. If "bTriggerToggles" is set to true then the factory will toggle on and off
	each time it is triggered.

	As with other actors, you could also set the factory's "bIsGhost" variable to
	true and simply trigger it to "unghost" and start spawning when required.
*/

#exec TEXTURE IMPORT NAME=CTVE_GhostIcon FILE=Textures\CTVE_GhostIcon.pcx

// Editable Variables.
var() bool			bOnlySpawnWhenOutOfSight;	// Only spawn when out of sight of player
var() bool			bTriggerToggles;			// Trigger events trigger this on and off
var() bool			bInitiallyActive;			// Whether this is active at game start (or gets triggered on)
var() bool			bPickTemplatesRandomly;		// Whether to pick the next ghost to spawn rendomly from the list
var() bool			bPickSlavesRandomly;		// Whether to pick the next "slave" CTVE_GhostFactory randomly or just iterate through them
var() name			GhostTemplates[4];			// Names of ghosted actors you wish to use as templates
var() int			MaxAliveAtOnce;				// Stop spawning when this number are currently alive or not destroyed
var() int			MaxToSpawn;					// Maximum number to spawn before stopping. 0 = infinite
var() int			MinRespawnRate;				// Minimum amount if time that needs to elapse between spawnings (seconds)
var() int			MaxRespawnRate;				// Maximum amount if time that needs to elapse between spawnings (seconds)

// Internal variables
var   int			NumChildren;				// The number currently spawned
var   int			Count;						// How many we've spawned
var   int			NumSpecified;				// The number of template names specified
var   int			TemplateIndex;				// Index into template list
var   int			SlaveIndex;					// Index into slave list
var   int			ErrorCount;					// Number of errors encountered (will abort after a certain number)
var   int			NumSlaves;					// How many "slave" ghost factories this controls
var   bool			bControlled;				// Whether this factory is "controlled" by another
var	  int			NextRespawnTime;			// Next time to spawn

//--------------------------------
simulated function PreBeginPlay()
//--------------------------------
{
	local CTVE_GhostFactory G;

	// Find any "slave" factories
	if ( Event != '' )
	{
		foreach AllActors( class 'CTVE_GhostFactory', G, Event )
		{
			NumSlaves++;
			G.bControlled = true;
		}	
	}
}

//--------------------------------
simulated function PostBeginPlay()
//--------------------------------
{
	local actor a;
	local int	i, Verified;

	// Discover how many templates we have and check they exist as ghosts
	for ( i = 0; i < ArrayCount(GhostTemplates); i++ )
	{
		if ( GhostTemplates[i] != '' )
		{
			foreach GhostActors( class 'Actor', A, GhostTemplates[i], true )
				break;
			if ( A != None )
				NumSpecified++;
			else
			{
				log("ERROR: Unable to find ghost template '" $GhostTemplates[i] $"' in CTVE_GhostFactory.");
				GhostTemplates[i] = '';
			}
		}
	}
	// Did we find any?
	if ( NumSpecified == 0 && !bControlled )
	{
		log("ERROR: CTVE_GhostFactory contains no valid ghost templates. Destroying.");
		Destroy();
		return;
	}
	// This class only requires low maintenance, so use the timer every second
	Disable( 'Tick' );
	if ( bInitiallyActive && !bControlled )
		SetTimer( 1, true );
}

//--------------------------------
function name GetTemplateName()
//--------------------------------
{
	local name Template;

	// Pick a random template?
	if ( bPickTemplatesRandomly )
		TemplateIndex = Rand(ArrayCount(GhostTemplates));
	// Find a template name to spawn
	while( NumSpecified > 0 && GhostTemplates[TemplateIndex] == '' )
	{
		TemplateIndex++;
		if ( TemplateIndex >= ArrayCount(GhostTemplates) )
			TemplateIndex = 0;
	}
	Template = GhostTemplates[TemplateIndex];
	TemplateIndex++;
	if ( TemplateIndex >= ArrayCount(GhostTemplates) )
		TemplateIndex = 0;
	return Template;
}

//--------------------------------
function bool SpawnGhost()
//--------------------------------
{
	local int		i;
	local CTVE_GhostFactory G;
	local name		Template;
	local actor		A;
	local vector	SpawnLocation, HitLocation, HitNormal;
	local rotator	SpawnRotation;

	// Pick location and name from a slave?
	if ( NumSlaves > 0 )
	{
		if ( bPickSlavesRandomly )
			SlaveIndex = Rand( NumSlaves+1 );
		if ( SlaveIndex > 0 )
		{
			foreach AllActors( class 'CTVE_GhostFactory', G, Event )
			{
				i++;
				if ( SlaveIndex == i )
					break;
			}
		}
		SlaveIndex++;
	}
	if ( SlaveIndex > NumSlaves )
		SlaveIndex = 0;
	// Pick location and rotation from slave or this GhostFactory
	if ( G != None )
	{
		Template = G.GetTemplateName();
		SpawnLocation = G.Location;
		SpawnRotation = G.Rotation;
	}
	else
	{
		SpawnLocation = Location;
		SpawnRotation = Rotation;
	}
	// Make sure the player cannot see the spawn point?
	if ( bOnlySpawnWhenOutOfSight )
		// Check if player's facing towards spawn location
		if ( (SpawnLocation - Level.Player.Location) dot (vector(Level.Player.Rotation)) > 0.f )
			// Check if a trace can be drawn between player and spawn location
			if ( Trace( HitLocation, HitNormal, SpawnLocation, Level.Player.Location, false ) != None )
				return false;
	
	// Get a template name from this actor if slaves failed
	if ( Template == '' )
		Template = GetTemplateName();
	// Search through the ghost actors for the template
	foreach GhostActors( class 'Actor', A, Template, true )
		break;
	// Did we find a template?
	if ( A == None )
	{
		log("ERROR: Could not find ghost template '" $Template $"'. Destroying Ghost Factory." );
		Destroy();
		return false;
	}
	// Spawn the actor using the template
	A = Spawn( A.class, self,, SpawnLocation, SpawnRotation, A );
	// Check whether the spawn succeeded
	if ( A == None )
	{
		ErrorCount++;
		return false;
	}
	NextRespawnTime = Level.TimeSeconds + MinRespawnRate + (FRand() * (MaxRespawnRate - MinRespawnRate));
	Count++;
	return true;
}

//--------------------------------
function Timer()
//--------------------------------
{
	local float SpawnTime;
	local actor	A;
	local int	NumAlive;

	// Count how many children are still alive n' kickin'
	NumAlive = NumChildren;
	foreach ChildActors( class 'Actor', A )
		if ( !A.bDeleteMe && A.IsA('Pawn') && Pawn(A).Health <= 0 )
			NumAlive--;
	// If we don't have enough alive yet, spawn more until we're done or get an error
	while( NumAlive < MaxAliveAtOnce && Level.TimeSeconds >= NextRespawnTime && SpawnGhost() )
		NumAlive++;
	// If we've already spawned our quota or we've had too many errors, destroy
	if ( (MaxToSpawn > 0 && Count >= MaxToSpawn) || ErrorCount >= 40 )
		Destroy();
}

//--------------------------------
function GainedChild( Actor Other )
//--------------------------------
{
	NumChildren++;
}

//--------------------------------
function LostChild( Actor Other )
//--------------------------------
{
	NumChildren--;
}

//--------------------------------
function Trigger( actor Other, pawn EventInstigator )
//--------------------------------
{
	if ( bControlled )
		return;
	if ( bTriggerToggles || !bInitiallyActive )
		bInitiallyActive = !bInitiallyActive;
	if ( bInitiallyActive )
		SetTimer( 1, true );
	else
		SetTimer( 0, false );
}

//--------------------------------
function Destroyed()
//--------------------------------
{
	local CTVE_GhostFactory G;

	if ( ErrorCount >= 40 )
		log("ERROR: CTVE_GhostFactory was destroyed due to too many errors (problems spawning)");
	if ( NumSlaves > 0 )
		foreach AllActors( class 'CTVE_GhostFactory', G, Event )
			G.Destroy();
}

