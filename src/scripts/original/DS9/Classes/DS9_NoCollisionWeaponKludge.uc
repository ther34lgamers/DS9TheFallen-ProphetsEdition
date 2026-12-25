/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_NoCollisionWeaponKludge
*
*  Author        Simon Hallam
*
*  Date          00-06-25
*
*  Portability   Platform dependent (unreal)
*********************************************************************************/
class DS9_NoCollisionWeaponKludge expands Decoration;

//
// <Simon 00-06-25>  **NOTE** Added this class so that we can abstract out the bajoran
//                            strike fighter from the global ds9 package which was being
//                            referenced by the DS9_BajoranPhaser class.
//

function FiredOn(Rotator r)
{
}
