
//=============================================================================
//
//	DS9_JemHaddar_HeavyAssult
//
//=============================================================================

class DS9_JemHaddar_HeavyAssult expands DS9_JemHadar;


//=============================================================================
//
//	Resources
//
//=============================================================================
// animation triggers

#exec MESH C3DIMPORT	MESH=JemhaddarHS			C3DFILE=MODELS\ds9_jemhadar_HeavyAssult.c3d CHARSCALE=94
#exec MESH C3DALTMESH	MESH=JemhaddarHS			ALTMESH=shared.MaleTwo
#exec MESH C3DALTMESH	MESH=JemhaddarHS			ALTMESH=shared.Male

#exec MESH C3D_H_BONEADJ MESH=JemhaddarHS BONE=Thumb1-L H11=0.342020 H12=0.939693 H13=0.000000 H21=-0.939693 H22=0.342020 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhaddarHS BONE=Thumb1-L R11=0.202075 R12=0.644564 R13=-0.737362 R21=-0.848930 R22=-0.260139 R23=-0.460050 R31=-0.488349 R32=0.718933 R33=0.494622 R41=0.232439 R42=1.059351 R43=2.108779 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JemhaddarHS BONE=Thumb2-L H11=-0.573577 H12=-0.819153 H13=0.000000 H21=0.819153 H22=-0.573577 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhaddarHS BONE=Thumb2-L R11=0.137801 R12=0.986476 R13=0.088759 R21=-0.521553 R22=-0.003912 R23=0.853211 R31=0.842019 R32=-0.163866 R33=0.513959 R41=0.000000 R42=-0.000000 R43=2.452310 RFLAG=4
#exec MESH C3D_H_BONEADJ MESH=JemhaddarHS BONE=Thumb1-R H11=0.173648 H12=-0.984809 H13=0.000000 H21=0.984809 H22=0.173648 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhaddarHS BONE=Thumb1-R R11=0.614372 R12=0.118115 R13=0.780148 R21=-0.303563 R22=0.948029 R23=0.095527 R31=-0.728307 R32=-0.295508 R33=0.618288 R41=-1.977086 R42=0.284339 R43=1.477768 RFLAG=0
#exec MESH C3D_H_BONEADJ MESH=JemhaddarHS BONE=Thumb2-R H11=-0.258820 H12=0.965927 H13=0.000000 H21=-0.965927 H22=-0.258820 H23=0.000000 H31=0.000000 H32=0.000000 H33=1.000000 H41=0.000000 H42=0.000000 H43=0.000000 HFLAG=4
#exec MESH C3D_R_BONEADJ MESH=JemhaddarHS BONE=Thumb2-R R11=0.058358 R12=-0.983086 R13=0.173610 R21=0.499013 R22=-0.121894 R23=-0.857981 R31=0.864631 R32=0.136704 R33=0.483456 R41=0.000000 R42=0.000000 R43=2.452309 RFLAG=4

#exec MESH NOTIFY MESH=JemHaddarHS SEQ=Fire				TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireShldr		TIME=0.05	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireCrch			TIME=0.05	FUNCTION=FireWeaponCrouch
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireRunB			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireRunf			TIME=0.05	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireRunR			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireRunL			TIME=0.5	FUNCTION=FireWeaponSideStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=Throw			TIME=0.40	FUNCTION=ThrowGrenade
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=MelPnchR			Time=0.15	FUNCTION=GunWhip
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=MelPnchR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=MelKickR			Time=0.15	FUNCTION=Kick
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=MelKickR			TIME=0.90	FUNCTION=MissedEnemy		
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireDelay		TIME=0.18	FUNCTION=PreFireProjectile
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireDelay		TIME=0.60	FUNCTION=FireWeapon
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireShldrDelay	TIME=0.18	FUNCTION=PreFireProjectile
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireShldrDelay	TIME=0.60	FUNCTION=FireWeaponFromShoulder
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireCrchDelay	TIME=0.18	FUNCTION=PreFireProjectile
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=FireCrchDelay	TIME=0.60	FUNCTION=FireWeaponCrouch

#exec MESH NOTIFY MESH=JemHaddarHS SEQ=BlownF			TIME=0.586	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=BlownB			TIME=0.462	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=BlownR			TIME=0.667	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=BlownL			TIME=0.516	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=Death2			TIME=0.50	FUNCTION=PlayBodyFall
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=Death1			TIME=0.42	FUNCTION=PlayBodyFall

#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkb			TIME=0.21	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkb			TIME=0.71	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkf			TIME=0.26	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkf			TIME=0.73	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkl			TIME=0.64	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkl			TIME=0.92	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkr			TIME=0.56	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=walkr			TIME=0.93	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runb				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runb				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runf				TIME=0.46	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runf				TIME=0.95	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runl				TIME=0.41	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runl				TIME=0.99	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runr				TIME=0.47	FUNCTION=FootStep
#exec MESH NOTIFY MESH=JemHaddarHS SEQ=runr				TIME=0.99	FUNCTION=FootStep

// attachment point pre-computes
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireGunTipLocDly			ATTACHPT=GunTip SEQ=FireDelay		TIME=0.60
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireShldrGunTipLocDly	ATTACHPT=GunTip SEQ=FireShldrDelay	TIME=0.60
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireCrchGunTipLocDly		ATTACHPT=GunTip SEQ=FireCrchDelay	TIME=0.60
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireGunTipLoc			ATTACHPT=GunTip SEQ=Fire			TIME=0.05
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireShldrGunTipLoc		ATTACHPT=GunTip SEQ=FireShldr		TIME=0.05
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireCrchGunTipLoc		ATTACHPT=GunTip SEQ=FireCrch		TIME=0.05
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireRunBGunTipLoc		ATTACHPT=GunTip SEQ=FireRunB		TIME=0.05
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireRunFGunTipLoc		ATTACHPT=GunTip SEQ=FireRunF		TIME=0.05
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireRunLGunTipLoc		ATTACHPT=GunTip SEQ=FireRunL		TIME=0.05
#exec MESH PREATTACH MESH=JemHaddarHS NAME=FireRunRGunTipLoc		ATTACHPT=GunTip SEQ=FireRunR		TIME=0.05


//#exec AUDIO IMPORT NAME=FPR_sniper_wind FILE=sounds\FPR_sniper_wind.wav
#exec AUDIO IMPORT NAME=M4Rifle_PowerUp FILE=sounds\M4_npc_fire.wav


//=============================================================================
//
//	Global Variables ( Global to this Class )
//
//=============================================================================
// modifyable vars
var(AI_MeleeCombat)			int								GunWhipDamage;
var(AI_MeleeCombat)			int								GunWhipMomentum;
var(AI_MeleeCombat)			int								KickDamage;
var(AI_MeleeCombat)			int								KickMomentum;

var							sound							M4RiflePrimaryBuildSound;

var							int								ModulationFrequency;
var							DS9_PawnShield					Shield;
var	localized				string							NoScanGrigari;


//=============================================================================
//
//	Function Definitions
//
//=============================================================================


//=============================================================================
// Misc	
//=============================================================================
function PostBeginPlay()
{
	ModulationFrequency = 125 + Rand(130);

	Extents.X = 10;
	Extents.Y = 10;
	Extents.Z = 10;

	Extents.X = 10;
	Extents.Y = 10;
	Extents.Z = 10;

	Super.PostBeginPlay();
}

////////////////////////////////////////////////////////////////////////////////////
//	Function:		DetermineProjectileExtents
//	Purpose:		determine the extents of the projectile which the pawn is firing
//	Parameters:		none
//	Return Val:		Vector, the extents of the projectile
//	Date:			4/20/00
//	Version:		1.0
////////////////////////////////////////////////////////////////////////////////////
function vector DetermineProjectileExtents()
{
	return(Extents);
}

/*
<NOTE> MIA - Removed as per Richards request. Wants the delay after the shot, as opposed to pre-fire
function PlayShoulderRangedAttack()
{
 	PlayAnim('FireShldrDelay', 1.1, 0.1);
}
function PlayRangedAttack()
{
 	PlayAnim('FireDelay', 1.0, 0.1);
}
function PlayCrouchRangedAttack()
{
	PlayAnim('FireCrchDelay', 1.0, 0.09);
}

*/

function bool CanTakeDamage( Name DamageType, Actor InstigatedBy )
{
	//<NOTE> as per Richards request, no shields...9/17/00
	return(TRUE);

	if  (	(DamageType == 'Grigari')		|| 
			(DamageType == 'Exploded')		|| 
			(DamageType == 'GrigariPlasma')	|| 
			(DamageType == 'Slashed')		||
			(DamageType == 'Electricity')
		)
		return(TRUE);
	else if ( DamageType == 'Disintigrated' )
	{
		if ( InstigatedBy.IsA('PlayerPawn') && (DS9_Weapon(Pawn(InstigatedBy).Weapon).ModulationFrequency == self.ModulationFrequency) )
			return(TRUE);
		else if ( InstigatedBy.IsA('CTV_AiPawn') && CTV_AiPawn(InstigatedBy).bHasMatchingPhaseModulation ) 
			return(TRUE);
	}
	else if ( Self.Region.Zone.bPainZone )
		return(TRUE);
	else
		return(FALSE);
}

function CreateShield()
{
	//<NOTE> as per Richards request, no shields...9/17/00
	return;

	if ( Shield == None )
		Shield = Spawn(class'DS9_PawnShield', self);

	if ( Shield == None )
	{
		elog("AI-JHHA : Unable to Create Shield  :"$Self);
		return;
	}

	Shield.GlowTime = 0.5;
	Shield.DoShieldFX();
}


function DestroyShield()
{
	if ( Shield != None )
		Shield.Destroy();
}

//=============================================================================
//		Tricorder Utility Functions
//=============================================================================

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetModulationString()
{
	local int num, dec;
	local string str;

	if( ModulationFrequency == 0 )
		return NoScanGrigari;
	else
	{
		num = ModulationFrequency / 10;
		dec = ModulationFrequency - num * 10;

		str = TricorderBig1 $ " " $ num;
		str = str $ ".";
		str = str $ dec;

		return ( str );
	}
}

/*****************************************************************************
  FUNCTION:     GetTricorderText
*****************************************************************************/
function String GetTricorderText( int Line )
{
	switch( Line )
	{
		case 1:
			return TricorderName;
			break;
		case 2:
			return GetModulationString();
			break;
		case 3:
			return TricorderBig2;
			break;
		case 4:
			return TricorderSub1;
			break;
		case 5:
			return TricorderSub2;
			break;
		case 6:
			return TricorderSub3;
			break;	
	}
}


//*****************************************************************************
// CoverSpotAttack
//*****************************************************************************
State CoverSpotAttack
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	CoverSpotAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI-GM : GoToNearestNode, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		} 

		CreateShield();
		GotoState(NextState, NextLabel);
	}

}


//*****************************************************************************
//	Sniper
//*****************************************************************************
State Sniper
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Sniper:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Acquisition, I (" $self $") Took Damage ");
		
		AddToActorList2( InstigatedBy, FALSE );
		NextState = 'Sniper';
		NextLabel = 'Attack';
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{	
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		}
		
		CreateShield();
		GotoState(NextState, NextLabel);
		return;
	}
}


//*****************************************************************************
//	Grenadier
//*****************************************************************************
State Grenadier
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Grenadier:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Acquisition, I (" $self $") Took Damage ");
		
		AddToActorList2( InstigatedBy, FALSE );
		NextState = 'Grenadier';
		NextLabel = 'Attack';
		if ( CanTakeDamage( DamageType, InstigatedBy ) )
		{	
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		}
		
		CreateShield();
		GotoState(NextState, NextLabel);
		return;
	}
}

//*****************************************************************************
//	HuntPawn
//*****************************************************************************
State HuntPawn
{
ignores HearNoise,
		EncroachingOn,
		EncroachedBy,
		AnimEnd,
		Touch,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	HuntPawn:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : HuntPawn, I (" $self $") Took Damage ");
		if ( InstigatedBy == Enemy )
		{
			bHunted = TRUE;
			NextState = 'Acquisition';
			NextLabel = 'Begin';
		}
		else if ( IsActorAnEnemy(InstigatedBy) )
		{
			bHunted = TRUE;
			NextState = 'Acquisition';
			NextLabel = 'Begin';
			Enemy = Pawn(InstigatedBy);
		}
		else
		{
			AddToActorList2( InstigatedBy, TRUE );
			NextState = 'HuntPawn';
			NextLabel = 'Begin';
		}


		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
			GotoState( NextState, NextLabel );
			return;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	Hunting
//*****************************************************************************
//	This state will cause the pawn to "Hunt" down the player on the level
//	The pawn will be seeking the player out and will attack when it does see
//	the player
State Hunting
{
ignores HearNoise,
		EncroachingOn,
		EncroachedBy,
		AnimEnd,
		Touch,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Hunting:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Hunting, I (" $self $") Took Damage ");
		
		if ( InstigatedBy == Enemy )
		{
			bHunted = TRUE;
			NextState = 'Acquisition';
			NextLabel = 'Begin';
		}
		else if ( IsActorAnEnemy(InstigatedBy) )
		{
			bHunted = TRUE;
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextState = 'Begin';
		}
		else
		{
			AddToActorList2( InstigatedBy, TRUE );
			NextState = 'Hunting';
			NextLabel = 'Begin';
		}

		// if can't take damage, still react
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Damage = 0;
			CreateShield();
			GotoState( NextState, NextLabel );
			return;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

}


//*****************************************************************************
//	Acquisition
//*****************************************************************************
State Acquisition
{
ignores	HearNoise,
		Tick,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Acquisition:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Acquisition, I (" $self $") Took Damage ");
		AddToActorList2( InstigatedBy, FALSE );
		
		if ( CanTakeDamage(DamageType, InstigatedBy) )
		{
			NextState = 'Acquisition';
			NextLabel = 'WhatToDo';
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
			return;
		}
		
		CreateShield();
		NextState = 'Acquisition';
		NextLabel = 'WhatToDo';
		GotoState(NextState, NextLabel);
		return;
	}
}


//*****************************************************************************
//	Investigate
//*****************************************************************************
State Investigate
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Investigate:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, FALSE );
		if ( bAlarmRunner )
		{
			NextState = 'Sequence';
			NextLabel = 'Begin';
		}
		else
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'ReadyToAttack';
		}
		
		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			Damage = 0;
			CreateShield();
			GotoState( NextState, NextLabel );
			return;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}



//*****************************************************************************
//	AggroSearch
//*****************************************************************************
State AgroSearch
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	AgroSearch:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
			NextState = 'DefensiveStance';
			NextLabel = 'Begin';
		}
		else if ( InstigatedBy == Enemy )
		{
			NextState = 'DefensiveStance';
			NextLabel = 'Begin';
		}
		else
		{	
			NextState = 'AgroSearch';
			NextLabel = 'Delay';
		}
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
			GotoState( NextState, NextLabel );
			return;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	Searching
//*****************************************************************************
State Searching
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;


	//-----------------------------------------------------------------------------
	//	Searching:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Searching, I (" $self $") Took Damage ");

		AddToActorList2( InstigatedBy, TRUE );		// add this actor to my actor list
		if ( SearchObject == InstigatedBy && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(SearchObject);
			NextState = 'Acquisition';			// the actor I am searching for just attacked me
			NextLabel = 'ReadyToAttack';
		}
		else if ( !bIsAttacking && IsActorAnEnemy(InstigatedBy) )
		{
			AddToEnemyList( InstigatedBy );				// this actor attacked me, add to my enemy list
			Pawn(InstigatedBy).AddToEnemyList( Self );		// make this actor my current enemy, I can't find the actor I am looking for
			Enemy = Pawn(InstigatedBy);
			NextState = 'Acquisition';
			NextLabel = 'Begin';
		}
		else
		{
			NextState = 'Searching';
			NextLabel = 'SeekCover';
		}

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
		{
			CreateShield();
			Damage = 0;
			GotoState(NextState, Nextlabel);
			return;
		}
		else		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	Sequence
//*****************************************************************************
State Sequence
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Sequence:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Sequence, I ("$self$") Took Damage ");
		AddToActorList2( InstigatedBy, TRUE );
		if ( bGetToAlarmOrDie )
		{
			NextState = 'Sequence';
			NextLabel = 'Moving';
		}
		else
		{
			NextState = 'Acquisition';
			NextLabel = 'ReadyToAttack';
		}

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	DefensiveStance
//*****************************************************************************
State DefensiveStance
{
ignores	EncroachingOn,
		EncroachedBy,
		HearNoise,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	DefensiveStance:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'DefensiveStance';
		NextLabel = 'DetermineAction';
		AddToActorList2( InstigatedBy, TRUE );
		
		if ( !CanTakeDamage(DamageType, InstigatedBy ))
		{
			CreateShield();
			Damage = 0;	   
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

	//-----------------------------------------------------------------------------
	//	DefensiveStance:DetermineAction
	//-----------------------------------------------------------------------------
	function DetermineAction()
	{
		local float AttackChoice;
		local float DistToEnemy;

		DistToEnemy = VSize(Enemy.Location - Location);

		AttackChoice = (0.5*FRand()) + ( 0.70 * Aggressiveness * Courage );

		// first check if still within "Tactical Range"
		if ( DistToEnemy > ClosingRange && (ValidAttacks[ATTACK_Charge]==1) )
		{
			OrderObject = Enemy;
			if ( GetDestination() )
			{
				slog("AI-JHHA : DefensiveStance, DetermineAction, Enemy Out of range, going to charging to close  :"$Self);
				GotoState('DefensiveStance','Charging');
				return;
			}
		}

		// now check on Melee Range
		if ( CheckMeleeRange(Enemy) )
		{
			GotoState('DefensiveStance','Melee');
			return;
		}

		if ( (StimLevel < 0) && (AttackChoice < 0.15) )
		{	
			slog("AI-JHHA : DefensiveStance, DetermineAction - CoverSpotAttack  :"$Self);
			GotoState('DefensiveStance','CoverSpotAttack');
		}
		else if ( CheckMeleeRange(Enemy) && (ValidAttacks[ATTACK_Melee]==1))
		{	
			slog("AI-JHHA : DefensiveStance, DetermineAction - Melee");
			GotoState('DefensiveStance','Melee');
		}
		else if ( StimLevel > 0 && AttackChoice < 0.3)
		{
			slog("AI-JHHA : DefensiveStance, DetermineAction - DetermineTacticalMove   :"$Self);
			GotoState('DefensiveStance','RangedAttack');
		}
		else 
		{	
			slog("AI-JHHA : DefensiveStance, DetermineAction - DetermineTacticalMove   :"$Self);
			GotoState('DefensiveStance','DetermineTacticalMove');
		}
	}

}


//*****************************************************************************
//	ContinueAttacking
//*****************************************************************************
State ContinueAttacking
{
ignores	HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	ContinueAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );
		
		if ( !CanTakeDamage( DamageType, InstigatedBy) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	Dodge
//*****************************************************************************
State Dodge
{
ignores	Tick,
		Bump,
		HearNoise,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Dodge:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		local int ActualDamage;

		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
		{
			CreateShield();
			return;
		}

		if ( InstigatedBy.IsA('Pawn') )
			actualDamage = Level.Game.ReduceDamage(Damage, DamageType, self, Pawn(instigatedBy));
		
		if ( !(InstigatedBy.IsA('PlayerPawn') && Self.bFriend) )
		{
			slog("AI : Dodge, TakeDamage  - non-friendly...Applying Damage   :"$Self);
			Health -= actualDamage;
		}
		if ( Health < 0 )
		{
			// the pawn didn't make it.....
			Died(instigatedBy, damageType, HitLocation);
		}
	}
}

//*****************************************************************************
//	Holding
//*****************************************************************************
State Holding
{
ignores	EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		LostChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport,
		HearNoise;

	//-----------------------------------------------------------------------------
	//	Holding:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : Holding, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	RangedAttack
//*****************************************************************************
State RangedAttack
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	RangedAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : RangedAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage(DamageType, InstigatedBy) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

}


//*****************************************************************************
//	MeleeAttack
//*****************************************************************************
//	State handles close range combat
State MeleeAttack
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	MeleeAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : MeleeAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

}



//*****************************************************************************
//	SideStepAttack
//*****************************************************************************
//	This state is designed to cause the pawn to make a tactical move in combat
//	the pawn will face the player and take a step to the right or left fireing
State SideStepAttack
{
ignores	HearNoise,
		Tick,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	SideStepAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : SideStepAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
// GrenadeAttack
//*****************************************************************************
//	State handles the Pawn throwing a grenade and reacting appropriately
State GrenadeAttack
{
ignores	HearNoise,
		Bump,
		EncroachingOn,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	GrenadeAttack:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : GrenadeAttack, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	Tactical Retreat
//*****************************************************************************
//	This state is designed to cause the pawn to make a tactical move in combat
//	The pawn will take a few steps backward, retreating to an extent, creating more
//	space between him and the enemy
State TacticalRetreat
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	TacticalRetreat:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else		
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

}


//*****************************************************************************
//	Tactical Advance
//*****************************************************************************
// short advance towards the enemy 6ft+(0..6)ft
State TacticalAdvance
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		AnimEnd,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	TacticalAdvance:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}

		PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

}



//*****************************************************************************
//	TacticalMove
//*****************************************************************************
State TacticalMove
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	TacticalMove:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		bIsMoving = FALSE;
		slog("AI : TacticalMove, TakeDamage - Going To ContinueAttacking:Done  "$Self);
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}



//*****************************************************************************
//	Charging
//*****************************************************************************
// Handles the pawn closing distance between the player and himself
State Charging
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	Charging:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}



//*****************************************************************************
//	SideStep
//*****************************************************************************
//	This state is designed to cause the pawn to make a tactical move in combat
//	the pawn will face the player and take a step to the right or left
State SideStep
{
ignores	HearNoise,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		HitWall,
		ZoneChange,
		UnTouch,
		BaseChange,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	SideStep:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : SideStep, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, Instigatedby ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}


//*****************************************************************************
//	PursueEnemy
//*****************************************************************************
State PursueEnemy
{
ignores HearNoise,
		Touch,
		EncroachedBy,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	PursueEnemy:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		slog( "AI : PursueEnemy, I (" $self $") Took Damage ");
		if ( (InstigatedBy != Enemy) && !bResolute && IsActorAnEnemy(InstigatedBy) )
		{
			Enemy = Pawn(InstigatedBy);
		}
		NextState = 'ContinueAttacking';
		NextLabel = 'Done';
		AddToActorList2( InstigatedBy, TRUE );

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}

}


//*****************************************************************************
//	RunAway
//*****************************************************************************
State RunAway
{
ignores HearNoise,
		Tick,
		AnimEnd,
		EncroachingOn,
		EncroachedBy,
		Touch,
		Spawned,
		GainedChild,
		Trigger,
		UnTrigger,
		BeginEvent,
		EndEvent,
		ZoneChange,
		UnTouch,
		Attach,
		Detach,
		PreTeleport,
		PostTeleport;

	//-----------------------------------------------------------------------------
	//	RunAway:TakeDamage
	//-----------------------------------------------------------------------------
	function TakeDamage( int Damage, Actor instigatedBy, Vector hitlocation,
							Vector momentum, name damageType)
	{
		AddToActorList2( InstigatedBy, TRUE );
		NextState = 'RunAway';
		NextLabel = 'GetToRunAwayPoint';

		if ( !CanTakeDamage( DamageType, InstigatedBy ) )
		{
			CreateShield();
			Damage = 0;
		}
		else
			PawnTakeDamage( Damage, instigatedBy, HitLocation, Momentum, DamageType);
	}
}



//*****************************************************************************
//*****************************************************************************
//
//		ATTACX
//
//*****************************************************************************
//*****************************************************************************
function PreFireProjectile()
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );

    Spawn(class'DS9_M4RifleMuzzleFlash', self,, WeaponTipLocation);
    PlaySound(M4RiflePrimaryBuildSound, SLOT_None, 1.0, FALSE, 1200.0, 1.0);
}

//=============================================================================
//	RangedAttack
//=============================================================================
function FireProjectile(vector StartOffset)
{
	local vector	WeaponTipLocation;
	local rotator	tRotation;

	lastFireTime = Level.TimeSeconds;

	C3DGetAttachPtCoords( 'GunTip', WeaponTipLocation, tRotation );
	
    Spawn(RangedProjectile ,self,'',WeaponTipLocation+((CollisionRadius+10)*Vector(Rotation)),Rotator(FireVector));

	PreFireProjectile();
}

//=============================================================================
//	SideStepAttack
//=============================================================================
function FireWeaponSideStep()
{
	local Vector	Temp;
	local Float		Ang;
	
	if ( Self.IsInState('Frozen') )
		return;

	// make sure that this is not a crazy shot
	Ang = Normal(Vector(Self.Rotation)) dot Normal(Enemy.Location - Self.Location);

	if ( Ang < 0.9 )
		return;

	// replot firing vector
	if ( !CanFireAtEnemy(FIRE_Shoulder,,DetermineProjectileExtents()) )
		return;

	FireProjectile( temp );
}


//=============================================================================
//	ShoulderAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeaponFromShoulder()
{
	local vector temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot firing vector
	CanFireAtEnemy(FIRE_Shoulder,,Extents);

	FireProjectile( temp );
}

//=============================================================================
//	StandingAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeapon()
{
	local vector temp;
	local actor	 Target;

	if ( Self.IsInState('Frozen') )
		return;

	if ( bShootSpecial )
		Target = SpecialTarget;
	else
		Target = Enemy;


	// replot firing vector
	CanFireAtEnemy(FIRE_Waist, Target, Extents);

	FireProjectile( temp );
}

//=============================================================================
//	CrouchAttack - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireWeaponCrouch()
{
	local vector temp;

	if ( Self.IsInState('Frozen') )
		return;

	// replot the firing vector
	CanFireAtEnemy(FIRE_Crouch,,Extents);

	FireProjectile( temp );
}


//=============================================================================
//	RunningAndFiring - <NOTE> ok, animations spawn from appropriate local
//=============================================================================
function FireProjectileRunning(vector StartOffset, float Accuracy)
{
	local Vector	Temp;
	local Float		Ang;
	
	if ( Self.IsInState('Frozen') )
		return;

	// make sure that this is not a crazy shot
	Ang = Normal(Vector(Self.Rotation)) dot Normal(Enemy.Location - Self.Location);

	if ( Ang < 0.9 )
		return;

	// replot firing vector
	if ( !CanFireAtEnemy(FIRE_Waist,,DetermineProjectileExtents()) )
		return;

	FireProjectile( temp );
}



//=============================================================================
//	GrenadeAttack
//=============================================================================
function ThrowGrenade()
{
	local vector ProjStart, HandLocation;
	local Rotator Rotation;

	if ( Self.IsInState('Frozen') )
		return;

	LastGrenadeTime = Level.TimeSeconds;

	// can't throw a grenade if there are none
	if ( numGrenades <= 0 || bThreatening )
	{
		slog("AI-JHHA : ThrowGrenade(), "$self$" doesn't have any grenades or is just threatening");
		return;
	}
	else
		numGrenades--;

	if ( numGrenades <=	0 )	// safety check
		numGrenades = 0;

	C3DGetAttachPtCoords( 'GrenadePoint', HandLocation, Rotation );
	spawn(class'JEM_Grenade' ,self,'', HandLocation+((CollisionRadius+10)*Vector(Rotation)), Self.Rotation);

}


//=============================================================================
//	MeleeAttack
//=============================================================================
function PlayMeleeAttack(optional int AttackType)
{
	if ( Enemy.IsA('PlayerPawn') && PlayerPawn(Enemy).bIsCrouching )
		PlayMeleeKick();
	else
		PlayMeleeGunButt();
}

function MissedEnemy()
{
	if ( MeleeProjectile != None )
		CTV_MeleeProjectile(MeleeProjectile).Miss();

	if ( MeleeProjectile2 != None )
		CTV_MeleeProjectile(MeleeProjectile2).Miss();
}

function Kick()
{
	local Rotator	Rotation;
	local vector	ProjStart;

	C3DGetAttachPtCoords( 'KickPoint', ProjStart, Rotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'KickPoint';
	CTV_MeleeProjectile(MeleeProjectile).DamType = 'Kicked';
	CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = KickDamage;
	CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = KickMomentum;
	CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
}

function GunWhip()
{
	local Rotator	Rotation;
	local Vector	ProjStart;

	local Rotator	secRotation;
	local Vector	secProjStart;

	C3DGetAttachPtCoords( 'GunWhipPoint', ProjStart, Rotation );
	C3DGetAttachPtCoords( 'GunTip', secProjStart, secRotation );

	MeleeProjectile = spawn( class'CTV_MeleeProjectile',self,'',projStart,	Self.Rotation);
	if ( MeleeProjectile != None )
	{
		CTV_MeleeProjectile(MeleeProjectile).AttachmentPoint = 'GunWhipPoint';
		CTV_MeleeProjectile(MeleeProjectile).DamType = 'Bashed';
		CTV_MeleeProjectile(MeleeProjectile).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile).ImpactSound = None;
	}
	
	MeleeProjectile2 = spawn( class'CTV_MeleeProjectile',self,'', secProjStart,	Self.Rotation);
	if ( MeleeProjectile2 != None )
	{
		CTV_MeleeProjectile(MeleeProjectile2).AttachmentPoint = 'GunTip';
		CTV_MeleeProjectile(MeleeProjectile2).DamType = 'Bashed';
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileDamage = GunWhipDamage;
		CTV_MeleeProjectile(MeleeProjectile2).ProjectileMomentum = GunWhipMomentum;
		CTV_MeleeProjectile(MeleeProjectile2).ImpactSound = None;
	}
}


//=============================================================================
//	General Functions
//=============================================================================
////////////////////////////////////////////////////////////////////////////////////
//	Function:		ChooseLeader
//	Purpose:		To Choose A Leader among a group of attackers
//	Parameters:		none
//	Return Val:		none
//	Date:			8/30/99
//	Version:		1.0
//	NOTE:			this should handle all cases
//					1) if the pawn is the only entry in the enemy list he becomes the leader
//					2) as each item is added to the enemy list of the enemy they check the first entry
//						and get the leadership info from them
//					so by default the first one on the scene becomes the leader, and all later additions
//					will follow that one
////////////////////////////////////////////////////////////////////////////////////
function ChooseLeader( float Radius )
{
}


//=============================================================================
//
//	Constructor, Default Values
//
//=============================================================================
