/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_Jem_Lance_Muzzle_Flash
*
*  Author        Michel de Messieres
*
*  Date          99-11-17
*********************************************************************************/
class DS9_Jem_Lance_Muzzle_Flash expands CTV_MuzzleFlash;

#exec TEXTURE IMPORT NAME=DS9_Jem_Lance_Muzzle_Flash FILE=Textures\JLmuzzleflash.PCX GROUP=Skins

function WhatShouldIDoAfterFadeIn()
{
    GoToState('Idle');
}

state Idle
{
    function Tick(float DeltaTime)
    {
        LockToWeaponTip();
    }
}

//event C3DPreRender()
//{
//	if( DS9_Jem_Lance( Owner ) != None )
//		SetLocation( DS9_Jem_Lance( Owner ).WeaponTipLocation );
//	Super.C3DPreRender();
//}

