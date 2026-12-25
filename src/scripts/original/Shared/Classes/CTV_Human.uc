//=============================================================================
// Human.
//=============================================================================
class CTV_Human expands CTV_Player
	abstract;

// Temporary Sisko talk variables
var sound	TempSound;

var float ClamberTweenFrame;
var float WobbleAnimRate;

var bool	bMeleeCombo;
var bool	bMeleeAlt;

//-----------------------------------------------------------------------------
// Animation functions


//============================================================================
state Frozen
//============================================================================
{
	function Timer()
	{
		SetPhysics(PHYS_Walking);
		TransporterBeamIn( class'CTV_TransporterBeamIn', self );
		bHidden=false;
	}
}


function PlayLocalPunch( bool Left );

//---------------------------------
function bool PlayMeleeAttack( bool Alt )
//---------------------------------
{
	local actor A;
	local name MyAnimGroup;
	local float Random;
	local bool bLockPitch, bLockYaw, bLockRoll;

	bMeleeCombo = false;
	MyAnimGroup = GetAnimGroup(AnimSequence);

	if ( (Physics != PHYS_Walking && Physics != PHYS_Swimming) ) //MeleeProjectile != None || MyAnimGroup == 'Melee' )
		return false;

	if ( MeleeType != MT_None )
	{
		bMeleeCombo = true;
		bMeleeAlt = Alt;
		return false;
	}

	if ( Physics != PHYS_Swimming )
	{
		bLockYaw = true;
		bLockRoll = true;
		bLockPitch = true;
	}

	Random = FRand();
	if ( bUsingBatleth )
	{
		MeleeDamage = BatlethDamage;
		MeleeMomentum = BatlethMomentum;
	}
	else if ( bUsingJemLance )
	{
		MeleeDamage = JemLanceDamage;
		MeleeMomentum = JemLanceMomentum;
	}
	else
	{
		MeleeDamage = PunchDamage;
		MeleeMomentum = PunchMomentum;
	}

	if ( bSneak != 0 && !bUsingBatleth && !bUsingJemLance )
	{
		// Make sure ChopPos is not within a wall
		if ( PointCheck( GetChopPos() ) )
		{
//			PlayFoleySound( FS_MeleeMiss, 0.05 );
			C3DPlayAnim( 'UpperTorso', 'MelSneakChop', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
			MeleeType = MT_LocalLeftHand;
		}
		return false;
//		MeleeDamage = ChopDamage;
//		MeleeMomentum = ChopMomentum;
	}
	else if ( (Alt && !bUsingJemLance) && !bIsCrouching && (MyAnimGroup == 'Waiting' || MyAnimGroup == 'Turning' || MyAnimGroup == 'Melee') && Physics == PHYS_Walking )
	{
		if ( Alt )
		{
			MeleeDamage = KickDamage;
			if ( Random < 0.5 )
			{
				if ( bUsingJemLance )
				{
					PlayAnim( 'LanceR' );
					MeleeType = MT_RightHand;
				}
				else
				{
					PlayAnim( 'MelKickR' );
					MeleeType = MT_RightFoot;
				}
			}
			else
			{
				if ( bUsingJemLance )
				{
					PlayAnim( 'LanceL' );
					MeleeType = MT_LeftHand;
				}
				else
				{
					PlayAnim( 'MelKickL' );
					MeleeType = MT_LeftFoot;
				}
			}
			MeleeMomentum = KickMomentum;
		}
		else
		{
			if ( Random < 0.5 )
			{
				if ( bUsingBatleth )
					PlayAnim( 'BatlethR' );
				else
					PlayAnim( 'MelPnchR' );
				MeleeType = MT_RightHand;
			}
			else
			{
				if ( bUsingBatleth )
					PlayAnim( 'BatlethL' );
				else
					PlayAnim( 'MelPnchL' );
				MeleeType = MT_LeftHand;
			}
		}
	}
	else
	{
/*
		if ( Alt )
		{
			return false;
		}
		else
		{
*/
			// If we're using a melee weapon and our target is small (close to floor) use the "swipe down" animation
			if ( bUsingBatleth || bUsingJemLance )
				foreach RadiusPawns( None, A, 100 )
					if ( A.CollisionHeight <= 30 || (Pawn(A).Health <= 0 && A.IsA('DS9_GrigariSentryDrone')) )
					{
						Random = 0.0;
						break;
					}

			if ( Random < 0.5 )
			{
				if ( bUsingBatleth )
				{
					C3DPlayAnim( 'UpperTorso', 'BatlethRunR', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
					MeleeType = MT_LocalLeftHand; // This is correct. Gary.
				}
				else if ( bUsingJemLance )
				{
					C3DPlayAnim( 'UpperTorso', 'LanceRunR', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
					MeleeType = MT_LocalRightHand;
				}
				else
				{
					C3DPlayAnim( 'UpperTorso', 'MelRunPnchR', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
					MeleeType = MT_LocalRightHand;
				}
			}
			else
			{
				if ( bUsingBatleth )
					C3DPlayAnim( 'UpperTorso', 'BatlethRunL', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
				else if ( bUsingJemLance )
					C3DPlayAnim( 'UpperTorso', 'LanceRunL', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
				else
					C3DPlayAnim( 'UpperTorso', 'MelRunPnchL', true, 1.0, 0.1, 'Bip01_Spine', bLockYaw, bLockPitch, bLockRoll );
				MeleeType = MT_LocalLeftHand;
			}
//		}
	}

	// Spawn melee projectile
	if ( MeleeType == MT_LeftHand || MeleeType == MT_LocalLeftHand )
	{
		if ( bUsingBatleth )
			SpawnMeleeProjectile( 'LeftBlade', MeleeDamage, MeleeMomentum, 'slashed' );
		else if ( bUsingJemLance )
			SpawnMeleeProjectile( 'Spark1', MeleeDamage, MeleeMomentum, 'electrocuted' );
		else if ( bSneak == 0 )
			SpawnMeleeProjectile( 'LeftHand', MeleeDamage, MeleeMomentum, 'pummelled' );
		else
			SpawnMeleeProjectile( 'LeftHand', MeleeDamage, MeleeMomentum, 'chopped' );
	}
	else if ( MeleeType == MT_RightHand || MeleeType == MT_LocalRightHand )
	{
		if ( bUsingBatleth )
			SpawnMeleeProjectile( 'RightBlade', MeleeDamage, MeleeMomentum, 'slashed' );
		else if ( bUsingJemLance )
			SpawnMeleeProjectile( 'Spark1', MeleeDamage, MeleeMomentum, 'electrocuted' );
		else
			SpawnMeleeProjectile( 'RightHand', MeleeDamage, MeleeMomentum, 'pummelled' );
	}
	else if ( MeleeType == MT_LeftFoot || MeleeType == MT_LocalLeftFoot )
		SpawnMeleeProjectile( 'LeftFoot', MeleeDamage, MeleeMomentum, 'pummelled' );
	else
		SpawnMeleeProjectile( 'RightFoot', MeleeDamage, MeleeMomentum, 'pummelled' );

//	log("MELEE: " $bUsingJemLance $" " $AnimSequence $" " $MeleeType );

	return true;
}

//---------------------------------
function StopMeleeAttack( optional bool bStopAnimation )
//---------------------------------
{
	if ( bStopAnimation )
	{
		if ( MeleeType == MT_LocalLeftHand || MeleeType == MT_LocalRightHand )
			C3DTweenOutAnim( 'UpperTorso', 0.1 );
		else if ( GetAnimGroup(AnimSequence) == 'Melee' && IsInState('PlayerWalking') )
			PlayWaiting();
	}
	MeleeType = MT_None;
	if ( bMeleeCombo )
	{
		if ( bMeleeAlt )
			AltFire();
		else
			Fire();
		bMeleeCombo = false;
	}
}
/*
//---------------------------------
function bool TweenToClambering( float tweentime )
//---------------------------------
{
	local float Diff;
	Diff = LedgeHeight - (Location.Z - CollisionHeight);
//	log("Diff 0: " $Diff );
	if ( Diff < 45 && HeadRoom >= StandCollisionHeight )
	{
		Diff = 1.0 - FClamp( (Diff * 0.01 + 0.01), 0.0, 1.0 );
		TweenAnim('bigstep',0.05);
		TweenAnimFrame = Diff;
		ClamberTweenFrame=Diff;
		return false;
	}
	else
	{
		Diff = 1.0 - FClamp( (Diff * 0.005 + 0.36), 0.0, 1.0 );
		TweenAnim('ledgeu',tweentime);
		TweenAnimFrame = Diff;
		ClamberTweenFrame=Diff;
		PlaySound( S_ClamberSound, SLOT_None, 0.5, false, 320.0, 0.9+(FRand()*0.2) );
		return true;
	}
//	log("Diff 1: " $Diff );
}
*/
//---------------------------------
function bool TweenToClambering( float tweentime )
//---------------------------------
{
	local float Diff;
	Diff = LedgeHeight - (Location.Z - CollisionHeight);
//	log("Diff 0: " $Diff );
	if ( Diff < 40 && HeadRoom >= StandCollisionHeight )
	{
//		Diff = 1.0 - FClamp( (Diff * 0.01 + 0.01), 0.0, 1.0 );
		Diff = fmin( 32.0f, Diff );
		Diff = 0.77 - ((Diff / 32.0f) * 0.24); //1.0 - FClamp( (Diff * 0.005 + 0.36), 0.0, 1.0 );
		TweenAnim('bigstep', 0.05 );
		TweenAnimFrame = Diff;
		ClamberTweenFrame = TweenAnimFrame;
		return false;
	}
	else
	{
		Diff -= 40;
		if ( Diff < 65 )
			Diff = FClamp( 0.39 - ((Diff / 70.0f) * 0.37), 0.0, 1.0 ); //1.0 - FClamp( (Diff * 0.005 + 0.36), 0.0, 1.0 );
		else
			Diff = 0.035;
//		if ( Diff <= 0.05 )
//			DodgeClickTimer = 92;
//		log("DiffTT: " $tweentime );
		TweenAnim('ledgeu', tweentime );
		TweenAnimFrame = Diff;
		PlaySound( S_ClamberSound, SLOT_None, 0.5, false, 320.0, 0.9+(FRand()*0.2) );
		ClamberTweenFrame = TweenAnimFrame;
//		log("Diff 1: " $Diff );
		return true;
	}
}

//---------------------------------
function bool PlayClambering()
//---------------------------------
{
	if ( AnimSequence == 'ledgeu' )
	{
		if ( ClamberTweenFrame > 0.0 )
			DodgeClickTimer = 100;
		PlayFoleySound( FS_MaleBreath, 0.1 + FRand()*0.2 );
		PlayAnim( 'ledgeu', 0.9 );
		AnimFrame = ClamberTweenFrame;
		return true;
	}
	else
	{
		DodgeClickTimer = 130;
		FootStep();
		PlayAnim( 'bigstep', 1.0 );
		AnimFrame = ClamberTweenFrame;
		return false;
	}
}

//---------------------------------
function TweenToClimbing( float tweentime )
//---------------------------------
{
	PlayFoleySound( FS_MaleBreath, 0.1 + FRand()*0.2 );
	TweenAnim('climbu',tweentime);
}

//---------------------------------
function PlayClimbing( float Z )
//---------------------------------
{
	local float LastAnimFrame;
//	log("PC: " $Level.TimeSeconds $" Z: " $Z $" AF: " $AnimFrame $" AR: " $AnimRate );

	if ( AnimFrame < 0.0 )
		return;
	LastAnimFrame = AnimFrame;

	if ( Z > 0.0 && (bAnimReversed || AnimRate == 0.0) )
	{
		if ( AnimSequence == 'ClimbStop' )
		{
			LoopAnim( 'Climbu', 1.8, 0.1 );
			AnimFrame = LastAnimFrame;
			TweenAnimFrame = LastAnimFrame;
		}
		else if ( AnimFrame == 0.0 )
			LoopAnim( 'Climbu', 1.8 );
		bAnimReversed = false;
		AnimRate = 1.8;
	}
	else if ( Z < 0.0 && (!bAnimReversed || AnimRate == 0.0) )
	{
		if ( AnimSequence == 'ClimbStop' )
		{
			LoopAnim( 'Climbu', 1.8, 0.1 );
			AnimFrame = LastAnimFrame;
			TweenAnimFrame = LastAnimFrame;
		}
		else if ( AnimFrame == 0.0 )
		{
			LoopAnim( 'Climbu', 1.8 );
			AnimFrame = 1.0;
		}
		bAnimReversed = true;
		AnimRate = 1.8;
	}
	else if ( Z == 0.0 && AnimRate != 0.0 )
	{
		LastAnimFrame = AnimFrame;
		TweenAnim( 'ClimbStop', 0.1 );
		TweenAnimFrame = LastAnimFrame;
		AnimRate = 0.0;
	}
}

//---------------------------------
function TweenToHanging( float tweentime )
//---------------------------------
{
	PlayFoleySound( FS_HandImpact, 0.25 );
	TweenAnim('ledgehang',tweentime);
}

//---------------------------------
function PlayHanging( float Strafe )
//---------------------------------
{
	if ( Strafe > 0.0 && AnimSequence != 'ledger' )
		LoopAnim( 'ledger', 1.6, 0.1 );
	else if ( Strafe < 0.0 && AnimSequence != 'ledgel' )
		LoopAnim( 'ledgel', 1.6, 0.1 );
	else if ( Strafe == 0.0 && AnimSequence != 'ledgehang' )
		LoopAnim( 'ledgehang', 1.0, 0.1 );
}

//---------------------------------
function PlayTurning()
//---------------------------------
{
//	log("PC CTV_Human : PlayTurning() ");

//	log("TODO - TURN: " $aTurn );

	if ( AnimFrame != 0.0 && GetAnimGroup(AnimSequence) == 'Turning' )
		return;

	if ( bIsCrouching )
	{
		if ( bIsCrawling )
			PlayAnim('CrawlF', 1.0, 0.1 );
		else
			PlayAnim('CrchTurnL', 2.0, 0.1 );
	}
	else
		PlayAnim('Turnl',,0.1);

//	PlayFoleySound( FS_FootStepStop, 0.2 );
}

//---------------------------------
function PlayWalking()
//---------------------------------
{
	local float TweenTime;
//	log("*** CTV_Human : PlayWalking() ");

	if ( bSneak != 0 )
		PlaySneaking();
	else if ( bKneeDeepWater )
		PlayWading();
	else
	{
		if ( GetAnimGroup(AnimSequence) != 'Walking' || bChangedDirection )
			TweenTime = 0.1;
	
		if ( bWasForward )
			LoopAnim('WalkF',,TweenTime);
		else if ( bWasBack )
			LoopAnim('WalkB',,TweenTime);
		else if ( bWasLeft )
			LoopAnim('WalkL',,TweenTime);
		else
			LoopAnim('WalkR',,TweenTime);
	}
}

//---------------------------------
function PlayRunning()
//---------------------------------
{
	local float TweenTime;
//	log("*** CTV_Human : PlayRunning() ");

	if ( GetAnimGroup(AnimSequence) != 'Running' || bChangedDirection )
		TweenTime = 0.1;

	if ( bWasForward )
		LoopAnim('RunF',,TweenTime);
	else if ( bWasBack )
		LoopAnim('RunB',,TweenTime);
	else if ( bWasLeft )
		LoopAnim('RunL',,TweenTime);
	else
		LoopAnim('RunR',,TweenTime);

	if ( FRand() > 0.6 )
		PlayFoleySound( FS_MaleBreath, 0.1 );
}

//---------------------------------
function PlaySneaking()
//---------------------------------
{
	local float TweenTime;
//	log("*** CTV_Human : PlaySneaking() ");

	if ( GetAnimGroup(AnimSequence) != 'Sneaking' || bChangedDirection )
		TweenTime = 0.1;

	if ( bWasForward )
		LoopAnim('SneakF',,TweenTime);
	else if ( bWasBack )
		LoopAnim('SneakB',,TweenTime);
	else if ( bWasLeft )
		LoopAnim('SneakL',,TweenTime);
	else
		LoopAnim('SneakR',,TweenTime);
}

//---------------------------------
function PlayWading()
//---------------------------------
{
	local float TweenTime;
//	log("*** CTV_Human : PlayWading() ");

	if ( GetAnimGroup(AnimSequence) != 'Wading' || bChangedDirection )
		TweenTime = 0.1;

	if ( bWasForward )
		LoopAnim('WadeF',,TweenTime);
	else if ( bWasBack )
		LoopAnim('WadeB',,TweenTime);
	else if ( bWasLeft )
		LoopAnim('WadeL',,TweenTime);
	else
		LoopAnim('WadeR',,TweenTime);
}

//---------------------------------
function PlayRising()
//---------------------------------
{
	//log("*** CTV_Human : PlayRising() ");
}

//---------------------------------
function PlayFeignDeath()
//---------------------------------
{
	//log("*** CTV_Human : PlayFeignDeath() ");
}

//---------------------------------
function PlayDying(name DamageType, vector HitLoc)
//---------------------------------
{
//	log("*** CTV_Human : PlayDying(name DamageType, vector HitLoc) ");
	local float Rand;

	if ( GetAnimGroup(AnimSequence) == 'Dying' )
	{
		if ( Physics == PHYS_Swimming )
		{
			if ( AnimSequence == 'SwimDeath1' )
				LoopAnim( 'SwimDeath1Idle',,0.1 );
			else if ( AnimSequence == 'SwimDeath2' )
				LoopAnim( 'SwimDeath2Idle',,0.1 );
			else if ( AnimSequence == 'SwimDeath3' || AnimSequence == 'Drown' )
				LoopAnim( 'SwimDeath3Idle',,0.1 );
		}
		return;
	}

	Rand = FRand();

	if ( (IsInState('PlayerSwimming')) || (Physics == PHYS_Swimming) )
	{
		if ( DamageType == 'Drowned' )
			PlayAnim('Drown',,0.1);
		else if ( Rand < 0.33 )
			PlayAnim('SwimDeath1',,0.1);
		else if ( Rand < 0.66 )
			PlayAnim('SwimDeath2',,0.1);
		else
			PlayAnim('SwimDeath3',,0.1);
	}
	else if ( bIsCrouching )
	{
		if ( bIsCrawling )
			PlayAnim('CrawlDeath',,0.1);
		else if ( Rand < 0.5 )
			PlayAnim('CrchDeath1',,0.1);
		else
			PlayAnim('CrchDeath2',,0.1);
	}
	else
	{
		if ( Velocity.Z < -1000 && DamageType == 'Fell' )
			PlayAnim('DeathFall',,0.1);
		else if ( Rand < 0.25 )
			PlayAnim('Death1',,0.1);
		else if ( Rand < 0.5 )
			PlayAnim('Death2',,0.1);
		else if ( Rand < 0.75 )
			PlayAnim('Death3',,0.1);
		else
			PlayAnim('Death4',,0.1);
/*
		else if ( Rand > 0.2 )
			PlayAnim('MelKO',,0.1);
		else
			PlayAnim('SurrenderDeath',,0.1);
*/
	}
	Acceleration = vect(0,0,0);
	Velocity = vect(0,0,0);
	Weapon=None;
}

//---------------------------------
function PlayZapped()
//---------------------------------
{
	if ( bIsCrouching )
	{
		if ( bIsCrawling )
			PlayOrLoopAnim('ElecCrawlIdle',1.0);
		else
			PlayOrLoopAnim('ElecCrchIdle',1.0);
	}
	else
		PlayOrLoopAnim('ElecIdle',1.0);
}

//---------------------------------
function PlayZapRecovery()
//---------------------------------
{
	if ( bIsCrouching )
	{
		if ( bIsCrawling )
			PlayAnim('ElecCrawlEnd',1.5);
		else
			PlayAnim('ElecCrchEnd',1.5);
	}
	else
		PlayAnim('ElecEnd',1.5);
}

//---------------------------------
function PlayGettingBlown( string Dir )
//---------------------------------
{
	if ( Dir == "F" )
		PlayAnim( 'BlownF',1.5, 0.1 );
	else if ( Dir == "B" )
		PlayAnim( 'BlownB',1.5, 0.1 );
	else if ( Dir == "L" )
		PlayAnim( 'BlownR',1.5, 0.1 );
	else
		PlayAnim( 'BlownL',1.5, 0.1 );
}

//---------------------------------
function PlayGetUp()
//---------------------------------
{
	if ( AnimSequence == 'BlownF' )
		PlayAnim( 'BlownUF',1.2, 0.1 );
	else if ( AnimSequence == 'BlownB' )
		PlayAnim( 'BlownUB',1.2, 0.1 );
	else if ( AnimSequence == 'BlownL' )
		PlayAnim( 'BlownUL',1.2, 0.1 );
	else
		PlayAnim( 'BlownUR',1.2, 0.1 );
}

//---------------------------------
function PlayGettingHit( string BodyPart, string Dir )
//---------------------------------
{
	local bool bRand;

	bWobbling = false;
	if ( GetAnimGroup(AnimSequence) == 'TakeHit' || MeleeType != MT_None )
		return;

	if ( FRand() > 0.5 )
		bRand = true;

	if ( (IsInState('PlayerSwimming')) || (Physics == PHYS_Swimming) )
	{
		if ( bRand )
			PlayAnim( 'SwimHit1', 2.0, 0.1 );
		else
			PlayAnim( 'SwimHit2', 2.0, 0.1 );
	}
	else if ( bIsCrouching )
	{
		if ( bIsCrawling )
		{
			if ( bRand )
				PlayAnim( 'CrawlHit1', 2.0, 0.1 );
			else
				PlayAnim( 'CrawlHit2', 2.0, 0.1 );
		}
		else
		{
			if ( bRand )
				PlayAnim( 'CrchHit1', 2.0, 0.1 );
			else
				PlayAnim( 'CrchHit2', 2.0, 0.1 );
		}
	}
	else
	{
		// Hit in head
		if ( BodyPart == "Head" )
		{
			if ( Dir == "F" )
			{
				if ( bRand )
					PlayAnim( 'HitHead1F', 2.0, 0.1 );
				else
					PlayAnim( 'HitHead2F', 2.0, 0.1 );
			}
			else if ( Dir == "B" )
			{
				if ( bRand )
					PlayAnim( 'HitHead1B', 2.0, 0.1 );
				else
					PlayAnim( 'HitHead2B', 2.0, 0.1 );
			}
			else if ( Dir == "L" )
			{
				if ( bRand )
					PlayAnim( 'HitHead1L', 2.0, 0.1 );
				else
					PlayAnim( 'HitHead2L', 2.0, 0.1 );
			}
			else
			{
				if ( bRand )
					PlayAnim( 'HitHead1R', 2.0, 0.1 );
				else
					PlayAnim( 'HitHead2R', 2.0, 0.1 );
			}
		}
		// Hit in stomach
		else if ( BodyPart == "Gut" )
		{
			if ( bRand )
				PlayAnim( 'HitStomach1', 2.0, 0.1 );
			else
				PlayAnim( 'HitStomach2', 2.0, 0.1 );
		}
		// Anywhere else
		else
		{
			if ( Dir == "F" )
			{
				if ( bRand )
					PlayAnim( 'Hit1F', 2.0, 0.1 );
				else
					PlayAnim( 'Hit2F', 2.0, 0.1 );
			}
			else if ( Dir == "B" )
			{
				if ( bRand )
					PlayAnim( 'Hit1B', 2.0, 0.1 );
				else
					PlayAnim( 'Hit2B', 2.0, 0.1 );
			}
			else if ( Dir == "L" )
			{
				if ( bRand )
					PlayAnim( 'Hit1L', 2.0, 0.1 );
				else
					PlayAnim( 'Hit2L', 2.0, 0.1 );
			}
			else
			{
				if ( bRand )
					PlayAnim( 'Hit1R', 2.0, 0.1 );
				else
					PlayAnim( 'Hit2R', 2.0, 0.1 );
			}
		}
	}
}

/*
//---------------------------------
function PlayGutHit(float tweentime)
//---------------------------------
{
//	log("*** CTV_Human : PlayGutHit(float tweentime) ");
	PlayAnim('HitStomach1',2.5,0.05);
}

//---------------------------------
function PlayHeadHit(float tweentime)
//---------------------------------
{
//	log("*** CTV_Human : PlayHeadHit(float tweentime) ");
	PlayAnim('HitHead1b',2.5,0.05);
}

//---------------------------------
function PlayLeftHit(float tweentime)
//---------------------------------
{
//	log("*** CTV_Human : PlayLeftHit(float tweentime) ");
	PlayAnim('Hit1L',2.5,0.05);
}

//---------------------------------
function PlayRightHit(float tweentime)
//---------------------------------
{
//	log("*** CTV_Human : PlayRightHit(float tweentime) ");
	PlayAnim('Hit1R',2.5,0.1);
}
*/


//---------------------------------
function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum )
//---------------------------------
{
//	log("*** GARY *** PlayDeathHit");

	PlayerTakeHitSound( Damage, damageType );

//	PlayAnim('Death1',,0.1);
}

//---------------------------------
function PlayLanded(float impactVel)
//---------------------------------
{
	local float ImpactVolume;

	if ( GetAnimGroup(AnimSequence) == 'Dodge' )
		return;
//	log("*** CTV_Human : PlayLanded(float impactVel) ");
	if ( impactVel < -100 )
	{
		ImpactVolume = Min( 1.0, Abs(impactVel)*0.001 );
//		log("Impact: " $impactVel $" " $ImpactVolume );
		PlayFoleySound( FS_FootStepLand, ImpactVolume );
		TweenAnim('LeapLand',0.1);
		TweenAnimFrame = 0.54;
	}
}

//---------------------------------
function PlayInAir()
//---------------------------------
{
// log("*** CTV_Human : PlayInAir() " $bExtra1 $" AF:" $AnimFrame $" AS:" $AnimSequence $" aup:" $AuP );
	
	if ( AnimSequence == 'jump' ) // /*aUp > 0 || VSize2D(Velocity) < 50*/ ) //bExtra1 != 0 )
	{
//		if ( AnimSequence != 'LeapIdleU' )
			LoopAnim( 'LeapIdleU', 1.0, 0.1 );
	}
	else if ( AnimSequence != 'LeapIdleD' && AnimSequence != 'LeapIdleU' )
		LoopAnim('LeapIdleD', 1.0, 0.1 );
}

//---------------------------------
function bool PlayJump()
//---------------------------------
{
//	log("*** CTV_Human : PlayJump() ");
//	if ((Velocity.X * Velocity.X + Velocity.Y * Velocity.Y) < 100)

	if ( FRand() > 0.5 )
		PlayFoleySound( FS_MaleBreath, 0.1 + FRand()*0.05 );
	else
		PlayFoleySound( FS_MaleExertion, 0.3 );

	if ( VSize2D(Velocity) < 50 )
	{
		PlayAnim('Jump', 2.0, 0.1 );
		return false;
	}
	else
	{
		PlayAnim('Leap', 4.0, 0.05 );
		TweenAnimFrame=0.24;
		AnimFrame=0.24;
		return true;
	}
}

//---------------------------------
function PlayDuck()
//---------------------------------
{
//	log("*** CTV_Human : PlayDuck() ");
	bAnimReversed = false;

	switch( DuckStage )
	{
		case DST_Ducking:
		case DST_StandToDuck:
			TweenAnim('CrchIdle1', 0.15 );
//			PlayAnim('StandToCrch',, 0.1 );
			break;
		case DST_DuckToCrawl:
			PlayAnim('CrchToCrawl', 2.5, 0.05 );
			break;
		case DST_CrawlToDuck:
			PlayAnim('CrchToCrawl', 2.5);
			AnimFrame = 1.0;
			bAnimReversed = true;
			break;
		case DST_DuckToStand:
			if ( bSneak != 0 )
				TweenAnim( 'SneakIdle', 0.15 );
			else if ( bUsingBatleth )
				TweenAnim( 'BatlethIdle', 0.15 );
			else if ( MeleeTimer > 0 )
				TweenAnim( 'MelIdle', 0.15 );
			else
				TweenAnim('IdleReady1', 0.15 );
			break;
		case DST_Crawling:
			TweenAnim('Crawlf', 0.15 );
	}

//	log("PlayDuck: " $AnimSequence $"  " $DuckStage );
}

//---------------------------------
function PlayOrLoopAnim( name AnimName, float Rate )
//---------------------------------
{
	if ( AnimSequence == AnimName )
		PlayAnim( AnimName, Rate );
	else
		PlayAnim( AnimName, Rate, 0.1 );
}

//---------------------------------
function PlayCrawling()
//---------------------------------
{
	local float Rate, TweenTime;
//	log("*** CTV_Human : PlayCrawling() ");

	Rate = 1.2;

	if ( !bIsCrawling )
	{
		if ( GetAnimGroup(AnimSequence) != 'Ducking' || bChangedDirection )
			TweenTime = 0.1;
	
		if ( bWasForward )
			LoopAnim('CrchWalkF', Rate, TweenTime);
		else if ( bWasBack )
			LoopAnim('CrchWalkB', Rate, TweenTime);
		else if ( bWasLeft )
			LoopAnim('CrchWalkL', Rate, TweenTime);
		else
			LoopAnim('CrchWalkR', Rate, TweenTime);
	}
	else
	{
		if ( GetAnimGroup(AnimSequence) != 'Crawling' || bChangedDirection )
			TweenTime = 0.1;
	
		if ( bWasForward )
			LoopAnim('CrawlF', Rate, TweenTime);
		else if ( bWasBack )
			LoopAnim('CrawlB', Rate, TweenTime);
		else if ( bWasLeft )
			LoopAnim('CrawlL', Rate, TweenTime);
		else
			LoopAnim('CrawlR', Rate, TweenTime);
	}
}

//---------------------------------
function PlayDodge(eDodgeDir DodgeMove)
//---------------------------------
{
	if (DodgeMove == DODGE_Forward)
		PlayAnim('Leap');
	else if (DodgeMove == DODGE_Back)
		PlayAnim('Leap');
	else if (DodgeMove == DODGE_Left)
		PlayAnim('DodgeR',1.5);
	else if (DodgeMove == DODGE_Right)
		PlayAnim('DodgeL',1.5);
	AnimFrame=0.3;
}

//---------------------------------
function PlayWobbling( float DeltaTime )
//---------------------------------
{
	local float CurrentRate, TweenTime;

	if ( GetAnimGroup(AnimSequence) == 'Wobbling' )
	{
		TweenTime = 0.1;
		if ( bWobbling && AnimFrame >= 0.0 )
		{
			// Every 20 ticks (or so) adjust the direction and rate of wobble
			if ( FRand() < 0.03 ) 
			{
				WobbleAnimRate = 0.8 + FRand() * 0.4;
				if ( FRand() > 0.5 )
					WobbleAnimRate *= -1;
			}
			// Determine whether we're playing the preferred rate
			CurrentRate = AnimRate;
			if ( bAnimReversed )
				CurrentRate *= -1;
			CurrentRate += ((WobbleAnimRate - CurrentRate) * FClamp( DeltaTime * 6.0, 0.0, 1.0 )); 
			AnimRate = Abs( CurrentRate );
			bAnimReversed = (CurrentRate < 0);
			bAnimLoop=true;
			return;
		}
	}
	else
	{
		TweenTime = 0.3;
		if ( !bWobbling )
			return;
	}

	if ( bIsCrouching )
	{
		if ( bLHanging && AnimSequence != 'WobbleCrchR' )
			LoopAnim( 'WobbleCrchR', 1.0, TweenTime );
		else if ( bRHanging && AnimSequence != 'WobbleCrchL' )
			LoopAnim( 'WobbleCrchL', 1.0, TweenTime );
	}
	else
	{
		if ( bLHanging && AnimSequence != 'WobbleR' )
			LoopAnim( 'WobbleR', 1.0, TweenTime );
		else if ( bRHanging && AnimSequence != 'WobbleL' )
			LoopAnim( 'WobbleL', 1.0, TweenTime );
	}
}

//---------------------------------
function PlayWaiting()
//---------------------------------
{
	PlayWaitingX( 0.0 );
}

//---------------------------------
function PlayWaitingX( float TweenTime )
//---------------------------------
{
//	log("*** CTV_Human : PlayWaiting() - " $GetAnimGroup(AnimSequence) $" - " $AnimSequence);
	if ( bWobbling )
		return;

	if ( (IsInState('PlayerSwimming')) || (Physics == PHYS_Swimming) )
	{
		if ( bOnWaterSurface )
		{
			if ( AnimSequence != 'TreadWaterF' ) //Idle
				TweenTime = 0.1;
			LoopAnim( 'TreadWaterF',, TweenTime ); //Idle
		}
		else
		{
			if ( AnimSequence != 'SwimIdle' )
				TweenTime = 0.1;
			LoopAnim( 'SwimIdle', 0.5, TweenTime );
		}
	}
	else
	{
		if ( GetAnimGroup(AnimSequence) != 'Waiting' )
		{
			TweenTime = 0.1;
			if ( GetAnimGroup(AnimSequence) == 'Running' )
			{
				PlayFoleySound( FS_FootStepStop, 0.3 );
				if ( AnimSequence == 'RunF' && (VSize2D(Velocity) > (GroundSpeed * 0.9)) )
				{
					TweenAnim('RunStop',0.1);
					TweenAnimFrame=0.95;
					return;
				}
			}
			else if ( MeleeTimer <= 0.0 && GetAnimGroup(AnimSequence) != 'Turning')
				FootStep();
		}

		if ( !bIsCrouching )
		{
			if ( AnimSequence == 'MelIdle' || AnimSequence == 'SneakIdle' || AnimSequence == 'RunStop' )
				TweenTime = 0.2;
			if ( bSneak != 0 )
			{
				TweenTime = 0.2;
				LoopAnim('SneakIdle', 0.4, TweenTime );
			}
			else if ( MeleeTimer > 0.0 )
			{
				LoopAnim('MelIdle', 1.0, TweenTime );
			}
			else if ( bUsingBatleth )
			{
				if ( FRand() < 0.95 )
					LoopAnim('BatlethIdle', 1.0, TweenTime );
				else
					LoopAnim('BatlethIdleLook', 1.0, TweenTime );
			}
			else
			{
				if ( AnimSequence == 'SneakIdle' )
					TweenTime = 0.2;
				if ( FRand() < 0.95 )
					LoopAnim('IdleReady1', 0.4, TweenTime );
				else if ( FRand() > 0.5 )
					LoopAnim('IdleReadyLookL', 0.4, 0.1 );
				else
					LoopAnim('IdleReadyLookR', 0.4, 0.1 );
			}
		}
		else
		{
			if ( DuckStage == DST_Ducking )
				LoopAnim('CrchIdle1',,TweenTime);
			else
				LoopAnim('CrawlIdle',,TweenTime);
		}
	}
}



//---------------------------------
function PlayFiring()
//---------------------------------
{
//	//log("*** CTV_Human : PlayFiring() ");
}

//---------------------------------
function PlayWeaponSwitch(Weapon NewWeapon)
//---------------------------------
{
}

//---------------------------------
function PlaySwimming()
//---------------------------------
{
	local float TweenTime;
//	log("*** CTV_Human : PlaySwimming() ");

	if ( GetAnimGroup(AnimSequence) != 'Swimming' || bChangedDirection )
		TweenTime = 0.3;
	
	if ( bWasForward )
		LoopAnim('SwimF',, TweenTime);
	else if ( bWasBack )
		LoopAnim('SwimB',, TweenTime);
	else if ( bWasLeft )
		LoopAnim('SwimL', 0.7, TweenTime);
	else
		LoopAnim('SwimR', 0.7, TweenTime);
}

//---------------------------------
function PlayTreading()
//---------------------------------
{
	local float TweenTime;
//	log("*** CTV_Human : PlayTreading() ");

	if ( GetAnimGroup(AnimSequence) != 'Treading' || bChangedDirection )
		TweenTime = 0.3;
	
	if ( bWasForward )
		LoopAnim('TreadWaterF',, TweenTime);
	else if ( bWasBack )
		LoopAnim('TreadWaterB',, TweenTime);
	else if ( bWasLeft )
		LoopAnim('TreadWaterL',, TweenTime);
	else
		LoopAnim('TreadWaterR',, TweenTime);
}

//---------------------------------
//---------------------------------
//---------------------------------

