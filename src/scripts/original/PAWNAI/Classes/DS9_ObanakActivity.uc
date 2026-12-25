/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_ObanakActivity
*  Author        Michel de Messieres
*********************************************************************************/
class DS9_ObanakActivity expands Triggers;

var() enum EOBActivity
{
	OB_Arm,
	OB_Disarm,
	OB_TwoHanded,
	OB_Right,
	OB_Left
} Activity;

var() bool bUseLightningAttack;

//-----------------------------------
event Trigger( Actor Other, Pawn EventInstigator )
//-----------------------------------
{
	local DS9_ObanakWraith A;

	log( "Obanak Activity: " $ Activity );
	
	foreach AllPawns( class'DS9_ObanakWraith', A )
	{
		A.Arm();

		switch( Activity )
		{
			case OB_Arm:
				A.bGlowArmR = true;
				A.bGlowArmL = true;
				break;
			case OB_DisArm:
				A.bGlowArmR = false;
				A.bGlowArmL = false;
				break;
			case OB_TwoHanded:
				A.CIN_AttackRight( Location, bUseLightningAttack );
				A.CIN_AttackLeft( Location, bUseLightningAttack );
				break;
			case OB_Right:
				A.CIN_AttackRight( Location, bUseLightningAttack );
				break;
			case OB_Left:
				A.CIN_AttackLeft( Location, bUseLightningAttack );
				break;
		}
	}
}


