/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         CTVE_DialogInput
*
*  Author        Michel de Messieres
*
*********************************************************************************/

class CTVE_DialogInput expands CTVE_Engine
	native;

var bool bAlarmTriggered;			// are the alarms on
var bool bTurretTriggered;	// was a turret triggered
var int NumBajoransSaved;
var int LoadBalance;

native(903) final function DialogTick( float deltaTime );
// native(903) final function DialogTick( float deltaTime );

/*****************************************************************************
  EVENT:        TICK
*****************************************************************************/
event Tick( float deltaTime )
{
	// don't queue events when in cut scene
	if( Level.Player != None )
	if( Level.Player.myHud != None && ( CTVE_Hud( Level.Player.myHud ).bLetterBox == false && CTVE_Hud( Level.Player.myHud ).LetterBoxOpacity == 0 ) )
	if( Level.Player.myHud.DoDialogEvents() )
		DialogTick( deltaTime );
}

//------------------------
function PostBeginPlay()
//------------------------
{
	SetTimer( 0.15, true );
}

// Check the dialogue engine for any special hails that are now valid
//------------------------
function Timer()
//------------------------
{
	local CTVE_Communication Comm;

	// Don't bother checking if we're in a cinematic or if communication is blocked
	if( Level.Player == None || Level.Player.myHud == None || CTVE_Hud( Level.Player.myHud ).bLetterBox == true || CommunicationBlocked() )
	{
		// Clear all special flags
		Level.ClearSpecialHails(-1);
		return;
	}
	else
		// Clear a special flag
		Level.ClearSpecialHails( LoadBalance );

	// Search for a special communication actor
	foreach AllActors( class'CTVE_Communication', Comm )
		if ( Comm.IsValid() )
			break;

	// Check Sisko
	if ( LoadBalance == 0 && Level.bSisko && !Level.bBlockSisko )
		if ( Comm == None )
			Level.bWantSisko = CheckSpecialComm( 'SKO' );
		else
			Level.bWantSisko = CheckSpecialComm( 'SKO', Comm.Sisko_Tag );

	// Check Worf
	if ( LoadBalance == 1 && Level.bWorf && !Level.bBlockWorf )
		if ( Comm == None )
			Level.bWantWorf = CheckSpecialComm( 'WRF' );
		else
			Level.bWantWorf = CheckSpecialComm( 'WRF', Comm.Worf_Tag );

	// Check Kira
	if ( LoadBalance == 2 && Level.bKira && !Level.bBlockKira )
		if ( Comm == None )
			Level.bWantKira = CheckSpecialComm( 'KRA' );
		else
			Level.bWantKira = CheckSpecialComm( 'KRA', Comm.Kira_Tag );

	// Check Obrien
	if ( LoadBalance == 3 && Level.bObrien && !Level.bBlockObrien )
		if ( Comm == None )
			Level.bWantObrien = CheckSpecialComm( 'OBN' );
		else
			Level.bWantObrien = CheckSpecialComm( 'OBN', Comm.Obrien_Tag );

	// Check Dax
	if ( LoadBalance == 4 && Level.bDax && !Level.bBlockDax )
		if ( Comm == None )
			Level.bWantDax = CheckSpecialComm( 'DAX' );
		else
			Level.bWantDax = CheckSpecialComm( 'DAX', Comm.Dax_Tag );

	// Check Bashir
	if ( LoadBalance == 5 && Level.bBashir && !Level.bBlockBashir )
		if ( Comm == None )
			Level.bWantBashir = CheckSpecialComm( 'BSR' );
		else
			Level.bWantBashir = CheckSpecialComm( 'BSR', Comm.Bashir_Tag );

	// Check Odo
	if ( LoadBalance == 6 && Level.bOdo && !Level.bBlockOdo )
		if ( Comm == None )
			Level.bWantOdo = CheckSpecialComm( 'ODO' );
		else
			Level.bWantOdo = CheckSpecialComm( 'ODO', Comm.Odo_Tag );

	// Check Garak
	if ( LoadBalance == 7 && Level.bGarak && !Level.bBlockGarak )
		if ( Comm == None )
			Level.bWantGarak = CheckSpecialComm( 'GRK' );
		else
			Level.bWantGarak = CheckSpecialComm( 'GRK', Comm.Garak_Tag );

	// Check Obanak
	if ( LoadBalance == 8 && Level.bObanak && !Level.bBlockObanak )
		if ( Comm == None )
			Level.bWantObanak = CheckSpecialComm( 'OBK' );
		else
			Level.bWantObanak = CheckSpecialComm( 'OBK', Comm.Obanak_Tag );

	LoadBalance++;
	if ( LoadBalance > 8 )
		LoadBalance = 0;
}

//------------------------
function bool CheckSpecialComm( name Listener, optional name SpecialTag )
//------------------------
{
	local int Matches, Index;

	if ( SpecialTag != '' )
		Listener = '';
//	log("Find Special: " $Level.Player.Speaker_Tag $" " $Listener $" " $SpecialTag );
	Matches = FindBestDialogLine( Index, "HAL", SpecialTag, Listener, Level.Player.Speaker_Tag );
	return ( Index >= 0 && IsDialogLineSpecial( Index ) );
}

/*****************************************************************************
  EVENT:        DoEvent
*****************************************************************************/
event DoEvent( name theEvent )
{
	local actor A;

	if( theEvent == '' )
		return;

	foreach AllActors( class 'Actor', A, theEvent )
		A.Trigger( Level.Player, Level.Player );
	foreach GhostActors( class 'Actor', A, theEvent )
		A.Trigger( Level.Player, Level.Player );
}

/*****************************************************************************
  EVENT:        DoSpecialEvent
*****************************************************************************/
event DoSpecialEvent( string theSpecialEvent )
{
	local actor A;
	local CTVE_Hud h;

	if( Level.Player == None )
		return;

	if( theSpecialEvent == "" )
		return;

	h = CTVE_Hud( Level.Player.myHud ); 

	if( h == None )
		return;

	if( theSpecialEvent == "BeamDownAmmo" )
		h.BeamDownAmmo();

	if( theSpecialEvent == "BeamDownMedKit" )
		h.BeamDownMedKit();

	if( theSpecialEvent == "BeamDownHealth" )
		h.BeamDownHealth();

	if( theSpecialEvent == "BeamDownShield" )
		h.BeamDownShield();
}

// Events the Input Engine calls as Conditionals

/*****************************************************************************
  EVENT:        IsPlayer
*****************************************************************************/
event bool IsPlayer( String thePlayerName )
{
	if( Level.Player == None )
		return false;

	thePlayerName = Caps( thePlayerName );

	if( thePlayerName == "KIRA" )
	{
		if( Level.Player.IsA( 'DS9_Kira' ) )		return true;
		if( Level.Player.IsA( 'DS9_KiraBeaten' ) )  return true;
		if( Level.Player.IsA( 'DS9_KiraEVA' ) )		return true;
		if( Level.Player.IsA( 'DS9_KiraCard' ) )	return true;
	}
	else if( thePlayerName == "SISKO" )
	{
		if( Level.Player.IsA( 'DS9_Sisko' ) )		return true;
		if( Level.Player.IsA( 'DS9_SiskoBeaten' ) ) return true;
		if( Level.Player.IsA( 'DS9_SiskoEVA' ) )	return true;
		if( Level.Player.IsA( 'DS9_SiskoES' ) )		return true;
	}
	else if( thePlayerName == "WORF" )
	{
		if( Level.Player.IsA( 'DS9_Worf' ) )		return true;
		if( Level.Player.IsA( 'DS9_WorfBeaten' ) )  return true;
		if( Level.Player.IsA( 'DS9_WorfEVA' ) )		return true;
		if( Level.Player.IsA( 'DS9_WorfES' ) )		return true;
	}
	else
		return false;	
}

/*****************************************************************************
  EVENT:        PlayerHoldingWeapon
*****************************************************************************/
event bool PlayerHoldingWeapon()
{
	if( Level.Player == None )
		return false;

	if( Level.Player.Weapon == None )
		return false;

	if( Level.Player.Weapon.IsA( 'DS9_Tricorder' ) )
		return false;

	return true;
}

/*****************************************************************************
  EVENT:        CanBeamDownItems
*****************************************************************************/
event bool CanBeamDownItems()
{
	return Level.bCanBeamDownItems;
}

/*****************************************************************************
  EVENT:        MissionCompleted
*****************************************************************************/
event bool ObjectiveCompleted( int id )
{
	if( id < 1 || id >= Level.MaxObjectives )
		return true;		// invalid mission

	if( Level.Objective_State[id] == 1 )
		return true;

	return false;
}

/*****************************************************************************
  EVENT:        PlayerFacingEnemy
*****************************************************************************/
event bool PlayerFaceEnemy( Actor A )
{
	local float cosFOV;
	local vector outVect;
	local Pawn Enemy;
	local vector v1, v2;
	local float dotP;

	if( Level.Player == None )
		return false;

	if( A == None || Pawn( A ) == None )
		return false;

	Enemy = Pawn( A ).Enemy;

	if( Enemy == None )
		return false;

	v1 = Enemy.Location - Level.Player.Location;
	v2 = Vector( Level.Player.Rotation );

	if( v1 dot v2 > 0 ) // enemy is in front of player
		return true; // yes we are facing enemy

	return false;
}

/*****************************************************************************
  EVENT:        EnemyIsIntelligent
*****************************************************************************/
event bool EnemyIsIntelligent( Actor A )
{
	if( A == None || Pawn( A ) == None )
		return false;

	if( Pawn( A ).Enemy == None )
		return false;

	if( Pawn( A ).Enemy.Intelligence >= BRAINS_HUMAN )
		return true;

	return false;
}

/*****************************************************************************
  EVENT:        FriendClose
*****************************************************************************/
event bool FriendClose( Actor A, float range )
{
	local Pawn P;
	
	if( A == None || CTVE_Pawn( A ) == None )
		return false;

	for( P=Level.PawnList; P!=None; P=P.nextPawn )
	{
		if( P != A )
		if( CTVE_Pawn( P ) != None )
		if( VSize( P.Location - A.Location ) < range )
		if( CTVE_Pawn( P ).RaceType == CTVE_Pawn( A ).RaceType )
			return true;
	}

	return false;
}

/*****************************************************************************
  EVENT:        EnemyIsA
*****************************************************************************/
event bool EnemyIsA( Actor A, name Type )
{
	local Pawn Enemy;

	if( A == None || Pawn( A ) == None )
		return false;

	Enemy = Pawn( A ).Enemy;

	if( Enemy == None )
		return false;

	if( Enemy.IsA( Type ) )
		return true;

	return false;
}

/*****************************************************************************
  EVENT:        CommunicationBlocked
*****************************************************************************/
event bool CommunicationBlocked()
{
	local CTVE_CommunicationBlocker A;

	if( Level.Player == None )
		return false;

	if( Level.Player.myHud != None )
	if( Level.Player.myHud.SpecialCommunicationBlock() ) // hack for the m6 levels
	{
		return true;
	}

	foreach AllActors( class'CTVE_CommunicationBlocker', A )
	{
		if( A.BlockingPlayer() )
		{
			return true;
		}
	}

	return false;
}

/*****************************************************************************
  EVENT:        AlarmTriggered
*****************************************************************************/
event bool AlarmTriggered()
{
	if( bAlarmTriggered )
		return true;
	return false;
}

/*****************************************************************************
  EVENT:        TurretTriggered
*****************************************************************************/
event bool TurretTriggered()
{
	if( bTurretTriggered )
		return true;
	return false;
}

/*****************************************************************************
  EVENT:        TagExists
*****************************************************************************/
event bool TagExists( name LookTag )
{
	local Actor A;
	foreach AllActors( class'Actor', A )
	{
		if( A.Tag == LookTag )
			return true;
	}
	return false;
}

/*****************************************************************************
  EVENT:        LowAmmo
*****************************************************************************/
event bool LowAmmo( name WeaponName, float Amount )
{
	local Weapon Wpn;
	local Inventory Inv;
	local int LowWeapons;
	local bool bHadMines;

	// note - the pawn has to be the player - pawns don't carry ammo in ds9
	if( Level.Player == None )
		return false;

	if( Level.bCanBeamDownItems == false )
		return false;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		Wpn = Weapon( Inv );

		if( Wpn != None )
		if( Wpn.IsA( 'DS9_Phaser' ) == false )
		if( Wpn.IsA( 'DS9_Tricorder' ) == false )
		{
			if( Wpn.IsA( 'DS9_FederationPhaserMines' ) )
			{
				if( Wpn.AmmoType != None )
				if( Wpn.AmmoType.AmmoAmount > 0 )
					bHadMines = true;
			}
			else if( WeaponName == '' ) // if no name, we are checking on all
			{
				// we check if all weapons are less than % ammo
				CTVE_Weapon( Wpn ).LastCheckForMinimum = Wpn.PickUpAmmoCount * Amount;
				if( Wpn.AmmoType != None )
				if( Wpn.AmmoType.AmmoAmount <= Wpn.PickUpAmmoCount * Amount )	// ammount is a percent
				if( Level.Player.ItemLyingAround( Wpn.AmmoType.Tag ) == false )
					++LowWeapons;
			}
			else if( Wpn.IsA( WeaponName ) )
			{
				CTVE_Weapon( Wpn ).LastCheckForMinimum = Amount;

				if( Wpn.AmmoType == None )
					return false; // error - can't check ammo on a non weapon

				// see if any goodies are lying on ground and available
				if( Level.Player.ItemLyingAround( Wpn.AmmoType.Tag ) )
					return false;

				if( Wpn.AmmoType.AmmoAmount <= Amount )
					return true;
			}
		} 

		Inv = Inv.Inventory;
	}

	if( Level.Player.bStartsWithMines && ! bHadMines )
	{
		if( Level.Player.ItemLyingAround( 'DS9_FederationPhaserMines' ) == false )
		{
			if( WeaponName == '' ) // if no name, we are checking on all
				++LowWeapons; // we are low
			else if( WeaponName == 'DS9_FederationPhaserMines' )
				return true;
		}
	}

	if( LowWeapons > 0 )
		return true;

	return false;
}


/*****************************************************************************
  EVENT:        HasItem
*****************************************************************************/
event bool HasItem( name ItemName )
{
	local Inventory Inv;

	if( Level.Player == None )
		return false;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( ItemName ) )
			return true;

		Inv = Inv.Inventory;
	}

	return false;
}

/*****************************************************************************
  EVENT:        UsingItem
*****************************************************************************/
event bool UsingItem( name ItemName )
{
	local Inventory Inv;

	if( Level.Player == None )
		return false;

	if( ItemName == 'NoWeapon' )
	{
		if( Level.Player.Weapon == None )
			return true;
		else
			return false;
	}

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( ItemName ) )
		{
			if( Weapon( Inv ) != None )
			{
				if( Level.Player.Weapon == Inv )
					return true;
			}
			else if( Inv.IsInState( 'Activated' ) )
				return true;
		}

		Inv = Inv.Inventory;
	}

	return false;
}

/*****************************************************************************
  EVENT:        InBeamDownZone
*****************************************************************************/
event bool InBeamDownZone()
{
	if( Level.Player == None )
		return false;

	if( Level.Player.myHud == None )
		return false;

	if( CommunicationBlocked() )
		 return false;

	return Level.Player.myHud.InBeamZone();
}

/*****************************************************************************
  EVENT:        TimePassed
*****************************************************************************/
event bool TimePassed( int start, int finish )
{
	if( Level.TimeSeconds >= start && Level.TimeSeconds <= finish )
		return true;

	return false;
}

/*****************************************************************************
  EVENT:        TimePassed
*****************************************************************************/
event bool PlayerInPlace( string thePlace )
{
	local CTVE_Condition A;
	foreach AllActors( class'CTVE_Condition', A )
	{
		if( A.Condition == thePlace )
		if( A.PlayerInThisPlace() )
			return true;
	}
	return false;
}

/*****************************************************************************
  EVENT:        ItemReady
*****************************************************************************/
event bool ItemReady( name ItemName )
{
	local Inventory Inv;

	if( Level.Player == None )
		return false;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( ItemName ) )
		if( CTVE_Inventory( Inv ) != None )
		if( CTVE_Inventory( Inv ).ItemReady() )
			return true;

		Inv = Inv.Inventory;
	}

	return false;
}

/*****************************************************************************
  EVENT:        CloseToBajoranSurvivor
*****************************************************************************/
event bool CloseToBajoranSurvivor()
{
	local Actor A;

	if( Level.Player == None )
		return false;

	foreach RadiusActors( class'Actor', A, 80, Level.Player.Location )
	{
		if( A.IsA( 'DS9_BajoranInjuredCrewman' ) )		return true;
		if( A.IsA( 'DS9_Bajoran_Security_Male' ) )		return true;
		if( A.IsA( 'DS9_Bajoran_Security_Female' ) )	return true;
		if( A.IsA( 'DS9_Bajoran_Scientist_Injured' ) )	return true;
		if( A.IsA( 'DS9_InjuredBajoran' ) )				return true;
	}
	return false;
}


/*****************************************************************************
  EVENT:        RescuedMoreThan
*****************************************************************************/
event bool RescuedMoreThan( int amount )
{
	if( NumBajoransSaved > amount )
		return true;
	else
		return false;
}

/*****************************************************************************
  EVENT:        OpsLevel
*****************************************************************************/
event bool OpsLevel( string character, int thePhase )
{
	if( Level.Player == None )
		return false;

	if( Level.Player.OpsPhase != thePhase )
		return false;

	if( character == "" )
		return true;

	character = Caps( character );

	switch( character )
	{
		case "SISKO":
			if( Level.Player.IsA( 'DS9_Sisko' ) )
				return true;
			if( Level.Player.IsA( 'DS9_SiskoBeaten' ) )
				return true;
			if( Level.Player.IsA( 'DS9_SiskoEVA' ) )
				return true;
			if( Level.Player.IsA( 'DS9_SiskoES' ) )
				return true;
			break;
		case "KIRA":
			if( Level.Player.IsA( 'DS9_Kira' ) )
				return true;
			if( Level.Player.IsA( 'DS9_KiraBeaten' ) )
				return true;
			if( Level.Player.IsA( 'DS9_KiraEVA' ) )
				return true;
			if( Level.Player.IsA( 'DS9_KiraCard' ) )
				return true;
			break;
		case "WORF":
			if( Level.Player.IsA( 'DS9_Worf' ) )
				return true;
			if( Level.Player.IsA( 'DS9_WorfBeaten' ) )
				return true;
			if( Level.Player.IsA( 'DS9_WorfEVA' ) )
				return true;
			if( Level.Player.IsA( 'DS9_WorfES' ) )
				return true;
			break;
	}
}

/*****************************************************************************
  EVENT:        LowShield
*****************************************************************************/
event bool LowShield( int amount )
{
	local Inventory Inv;

	if( Level.Player == None )
		return false;

	// see if any goodies are lying on ground and available
	if( Level.Player.ItemLyingAround( 'DS9_ArmorBeltEnergyCell' ) )
		return false;

	Inv = Level.Player.Inventory;

	while( Inv != None )
	{
		if( Inv.IsA( 'DS9_ArmorBelt' ) )
		if( Inv.Charge <= amount )
		{
			CTVE_Inventory( Inv ).LastCheckForMinimum = amount;
			return true;
		}
		Inv = Inv.Inventory;
	}

	return false;
}

/*****************************************************************************
  EVENT:        LowHealth
*****************************************************************************/
event bool LowHealth( int amount )
{
	local Inventory Inv;

	if( Level.Player == None )
		return false;

	if( Level.Player.Health > amount )
		return false;

	Inv = Level.Player.Inventory;
	while( Inv != None )
	{
		if( Inv.IsA( 'DS9_CardassianHypoSpray' ) ||
			Inv.IsA( 'DS9_HypoSprayRed' ) ||
			Inv.IsA( 'DS9_BajoranHypoSpray' ) ||
			Inv.IsA( 'DS9_JemHadarHypoSpray' ) )
				return false; // no help since we already have item

		Inv = Inv.Inventory;
	}

	// see if any federation goodies are lying on ground and available
	if( Level.Player.ItemLyingAround( 'DS9_HypoSprayRed' ) )
		return false;

	return true;
}

/*****************************************************************************
  EVENT:        Poisoned
*****************************************************************************/
event bool Poisoned()
{
	local Inventory Inv;

	if( Level.Player == None )
		return false;

	if( !Level.Player.bPoisoned )
		return false;

	Inv = Level.Player.Inventory;
	while( Inv != None )
	{
		if( Inv.Tag == 'DS9_HypoSprayYellow')
			return false; // no help since we already have item
		Inv = Inv.Inventory;
	}

	// see if any goodies are lying on ground and available
	if( Level.Player.ItemLyingAround( 'DS9_HypoSprayYellow' ) )
		return false;

	return true;
}

/*****************************************************************************
  EVENT:        SpecialCondition
*****************************************************************************/
event bool SpecialCondition( String Condition )
{
	local CTVE_Condition A;

	foreach AllActors( class'CTVE_Condition', A )
	{
		if( Caps(A.Condition) == Caps(Condition) )
		{
			if( A.bTrue )
				return true;
			else
				return false;
		}
	}

	return false; // error - could not find it
}

// Helper functions for the Input Engine

/*****************************************************************************
  EVENT:        PawnPlayerEnemy
*****************************************************************************/
event bool PawnPlayerEnemy( CTVE_Pawn p )
{
	if( Level.Player == None )
		return false;

	if( p.IsActorAnEnemy( Level.Player ) )
		return true;
	else
		return false;
}

/*****************************************************************************
  EVENT:        PawnStateName
*****************************************************************************/
event bool PawnSurrenderOrPray( CTVE_Pawn p )
{
	if ( p.IsInState('Cowering') || p.IsInState('Surrender') )
		return true;
/*
	local name theAnimGroup;

	theAnimGroup = p.GetAnimGroup( p.AnimSequence );

	if( theAnimGroup == 'Surrendering' || theAnimGroup == 'Praying' )
		return true;
*/
	return false;
}
	
/*****************************************************************************
  FUNCTION:        DefaultProperties
*****************************************************************************/
