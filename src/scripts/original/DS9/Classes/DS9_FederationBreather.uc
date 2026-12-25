/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_FederationBreather
*
*  Author        Michel de Messieres
*
*  Date          00-11-00
*
*  Portability   Platform dependent (unreal)
*
*  Description	
*
*********************************************************************************/
class DS9_FederationBreather extends PickUp;

#exec TEXTURE IMPORT NAME=I_DS9_FederationBreather FILE=TEXTURES\i_FedBreather.flc GROUP="Icons" MIPS=OFF

#exec MESH C3DIMPORT MESH=DS9_FederationBreather C3DFILE=MODELS\FedBreather.c3d

#exec AUDIO IMPORT NAME=DS9_FederationBreather_Sound FILE=sounds\undrwtr_brthng.wav

/*******************
Editable
********************/
var( DS9_FederationBreather )  float UseChargeRate;
var( DS9_FederationBreather )  sound UnderWater;
var( DS9_FederationBreather )  bool  bRecharges;
var( DS9_FederationBreather )  float RechargeRate;

/********************
Internal
********************/
var float UseCharge;	

function DoAttach()
{
	bHidden = false;
	C3DAttach( Level.Player, 'Face', 'Face' );	
}

function DoDetach()
{
	bHidden = true;
	C3DDetach( Level.Player );	
}

function bool DoBeamVisualFX()
{
	return ( ! bHidden );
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
			return TricorderBig1;
			break;
		case 3:
			return ( ( TricorderBig2 $ " " ) $ Charge );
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

function int ArmorAbsorbDamage(int Damage, name DamageType, vector HitLocation)
{
	if( UsingBreather() )
	{
		if ( DamageType == 'Drowned' )	// breather lets us breath under water
			return 0;
	
		if( DamageType == 'Gas' )		// can't be hurt by gas when we have the breather
			return 0;
	}

	return Damage;
}

function Activate()
{
	Owner.PlaySound(ActivateSound);	
	if( Level.Player.MyHud != None )
		Level.Player.MyHud.HudEvent( 20 ); // queues hud to update supplies
	
	if( Charge > 0 )
		GotoState( 'Activated' );
	else if( Level.Player.myHud != None )
		Level.Player.myHud.HudMessage( ExpireMessage );	
}

state Activated
{
	event BeginState()
	{
		Super.BeginState();
		DoAttach();

		if( InSoftwareMode() )
			bHidden = true;
		else
			bHidden = false;
	}

	event EndState()
	{
		Super.EndState();
		DoDetach();
	}

	function Activate()
	{
		Owner.PlaySound(DeactivateSound);	
		if( Level.Player.MyHud != None )
			Level.Player.MyHud.HudEvent( 20 ); // queues hud to update supplies

		Super.Activate();
	}
}

state Deactivated
{

}

function bool UsingBreather()
{
	if( Level.Player.Health <= 0 )
		return false;

	if( BreatherOn() )
	{
		if( HeadUnderWater() )
			return true;

		if( InGasZone() )
			return true;
	}

	return false;
}

function bool HeadUnderWater()
{
	if( Pawn( Owner ) != None )
	if( Pawn( Owner ).HeadRegion.Zone.bWaterZone == True )
		return true;
	return false;
}

function bool InGasZone()
{
	if( Pawn( Owner ) == None )
		return false;

	if( Pawn( Owner ).Region.Zone.bPainZone == True )
	if( Pawn( Owner ).Region.Zone.DamageType == 'Gas' )
		return true;

	if( Pawn( Owner ).FootRegion.Zone.bPainZone == True )
	if( Pawn( Owner ).FootRegion.Zone.DamageType == 'Gas' )
		return true;

	return false;	
}

function bool BreatherOn()
{
	if( IsInState( 'Activated' ) && Charge > 0 )
		return true;
	return false;
}

function bool CanRecharge()
{
	if( Pawn( Owner ) != None )
	if( Pawn( Owner ).HeadRegion.Zone.bWaterZone == False )
		return true;
	return false;
}

function Tick( float deltaTime )
{
	if( UsingBreather() )
	{	
		Level.Player.bMuffledSounds = True;
		AmbientSound=Sound'DS9_FederationBreather_Sound';
		UseCharge += UseChargeRate * deltaTime;
		if( UseCharge > 0 )
		{
			Charge -= int ( UseCharge );
			UseCharge -= int ( UseCharge );
		}

		if( Charge <= 0 )
		{
			Charge = 0;

			if( Level.Player.myHud != None )
				Level.Player.myHud.HudMessage( ExpireMessage );

			Level.Player.PainTime = Level.Player.UnderWaterTime;

			Activate();	// turn it off
		}
	}
	else 
	{
		Level.Player.bMuffledSounds = False;
		if( CanRecharge() )
		{
			UseCharge -= UseChargeRate * deltaTime;
			if( UseCharge < 0 )
			{
				Charge -= int ( UseCharge );
				UseCharge -= int ( UseCharge );
			}		

			if( Charge > Default.Charge )
				Charge = Default.Charge;
		}
			
		AmbientSound = None;

	}
}

