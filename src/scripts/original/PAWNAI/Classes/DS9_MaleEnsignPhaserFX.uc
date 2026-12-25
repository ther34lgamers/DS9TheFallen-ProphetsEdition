/*********************************************************************************
*  Copyright 2000 The Collective, Inc.
*
*  Class         DS9_MaleEnsignPhaserFX
*
*  Author        Simon Hallam
*
*  Date          00-06-26
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_MaleEnsignPhaserFX expands DS9_PhaserFX;

/*****************************************************************************
  FUNCTION:     CalcWeaponTipRotationAndLocation
  DESCRIPTION:
  REVISIONS:    99-08-18 Simon  -started-
				5/30/00 Matt
*****************************************************************************/
function CalcWeaponTipRotationAndLocation(float DeltaTime)
{
    local vector	WeaponAxesY, WeaponAxesZ;
	local vector	Loc;
	local Rotator	Rot;
    local DS9_FriendlyAI TheEnsign;

    TheEnsign = DS9_FriendlyAI(Owner);

	if(TheEnsign == None)
		return;

	if(TheEnsign.Phaser != None)
		TheEnsign.Phaser.C3DGetAttachPtCoords('FirePoint', Loc, Rot);

    WeaponTipLocation = Loc;
    WeaponTipRotation = Rotator( TheEnsign.FireVector);
    GetAxes(WeaponTipRotation, WeaponAxesX, WeaponAxesY, WeaponAxesZ);
}

function Actor MuzzleFlashOwner()
{
    local DS9_FriendlyAI TheEnsign;
    TheEnsign = DS9_FriendlyAI(Owner);
	if(TheEnsign.Phaser != None)
		return theEnsign.Phaser;
	else
		return none; // this is bad - return none and let the script warnings flow
}

