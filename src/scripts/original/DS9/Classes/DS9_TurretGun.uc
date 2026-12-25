/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_TurretGun
*
*  Author        Simon Hallam
*
*  Date          99-07-27
*
*  Portability   Platform dependent (unreal)
*
*  Description   Baseclass for all gun turret type objects, contains no
*                functionality, is only used to keep the hierarchy neat & tidy
*********************************************************************************/
class DS9_TurretGun expands Decoration abstract;

/*****************************************************************************
  FUNCTION      MinRotation
  DESCRIPTION:
  REVISIONS:    99-??-?? Stu    -started-
*****************************************************************************/
//function float MinRotation(int Diff)
//{
//    local float AbsDiff;
//
//    AbsDiff = Abs( Diff ) & 65535;
//
//    // if rotation is more tham half a circle flip direction
//    if( AbsDiff > 32768 )
//    {
//        return 65536-AbsDiff;
//    }
//    else
//    {
//        return  AbsDiff;
//    }
//}

