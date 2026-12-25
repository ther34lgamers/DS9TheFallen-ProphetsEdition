/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_GrenadeLauncherGas
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   
*
*********************************************************************************/

class DS9_GrenadeLauncherGas expands CTVE_Generator;

function Destroyed()
{
	local DS9_FederationPhotonGrenadeLauncher launcher;
	launcher = DS9_FederationPhotonGrenadeLauncher( owner );
//	launcher.GasDied();
}

/*****************************************************************************
  FUNCTION:     defaultproperties
  DESCRIPTION:
  REVISIONS:    99-12-01 Michel  -started-
*****************************************************************************/
