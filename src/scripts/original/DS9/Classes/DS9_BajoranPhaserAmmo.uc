//=============================================================================
// DS9_PhaserAmmo.
//=============================================================================
class DS9_BajoranPhaserAmmo expands Ammo;

var() float RechargeDelay;
var() float RechargeDelayWhenZero;

var bool bLongWaitFlag;

Auto State Idle2
{

function Timer()
{
//    if(bLongWaitFlag && AmmoAmount < 1)
//    {
//        SetTimer(RechargeDelayWhenZero, false);
//        bLongWaitFlag = FALSE;
//        return;
//    }
//    else
//        bLongWaitFlag = TRUE;

	if( AmmoAmount < MaxAmmo)
		AmmoAmount++;
    else
        AmmoAmount = MaxAmmo;

    if(AmmoAmount < 20)
        SetTimer(0.2, false);
    else
        SetTimer(0.333333, false);
}

Begin:

    bLongWaitFlag = TRUE;
//	SetTimer(RechargeDelay, false);
	SetTimer(0.2, false);
}

