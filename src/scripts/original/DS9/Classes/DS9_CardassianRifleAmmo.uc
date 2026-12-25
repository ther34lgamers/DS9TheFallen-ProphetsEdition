
//=============================================================================
//
//	DS9 Cardassian Rifle Ammo
//
//=============================================================================

class DS9_CardassianRifleAmmo expands Ammo;


//=============================================================================
// 
//	Global Variables ( Global to this Class )
//
//=============================================================================
var() float RechargeDelay;


//=============================================================================
// 
//	States
//
//=============================================================================
Auto State Idle2
{

function Timer()
{
	if( AmmoAmount < MaxAmmo)
		AmmoAmount++;
	if ( AmmoAmount < 10 )
		SetTimer(RechargeDelay, false);
	else
		SetTimer(RechargeDelay * 0.1 * AmmoAmount, false);
}

Begin:
	SetTimer(RechargeDelay, false);

}



//=============================================================================
// 
//	Constructor, Default Values
//
//=============================================================================
