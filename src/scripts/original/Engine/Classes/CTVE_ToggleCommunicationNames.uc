/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_ToggleCommunicationNames
*
*  Author        Michel de Messieres
*********************************************************************************/

class CTVE_ToggleCommunicationNames extends Triggers;

var() bool bTriggerOnce;

var(BlockCommunication) bool bBlockSisko;
var(BlockCommunication) bool bBlockWorf;
var(BlockCommunication) bool bBlockKira;
var(BlockCommunication) bool bBlockObrien;
var(BlockCommunication) bool bBlockDax;
var(BlockCommunication) bool bBlockBashir;
var(BlockCommunication) bool bBlockOdo;
var(BlockCommunication) bool bBlockGarak;
var(BlockCommunication) bool bBlockObanak;

var(Communicate) bool bSisko;
var(Communicate) bool bWorf;
var(Communicate) bool bKira;
var(Communicate) bool bObrien;
var(Communicate) bool bDax;
var(Communicate) bool bBashir;
var(Communicate) bool bOdo;
var(Communicate) bool bGarak;
var(Communicate) bool bObanak;

/*****************************************************************************
  FUNCTION:        Trigger
*****************************************************************************/
event Trigger( Actor Other, Pawn EventInstigator )
{
	if( bBlockSisko )	Level.bBlockSisko	= ! Level.bBlockSisko;
	if( bBlockWorf )	Level.bBlockWorf	= ! Level.bBlockWorf;
	if( bBlockKira )	Level.bBlockKira	= ! Level.bBlockKira;
	if( bBlockObrien )	Level.bBlockObrien	= ! Level.bBlockObrien;
	if( bBlockDax )		Level.bBlockDax		= ! Level.bBlockDax;
	if( bBlockBashir )	Level.bBlockBashir	= ! Level.bBlockBashir;
	if( bBlockOdo )		Level.bBlockOdo		= ! Level.bBlockOdo;
	if( bBlockGarak )	Level.bBlockGarak	= ! Level.bBlockGarak;
	if( bBlockObanak )	Level.bBlockObanak	= ! Level.bBlockObanak;

	if( bSisko )		Level.bSisko		= ! Level.bSisko;
	if( bWorf )			Level.bWorf			= ! Level.bWorf;
	if( bKira )			Level.bKira			= ! Level.bKira;
	if( bObrien )		Level.bObrien		= ! Level.bObrien;
	if( bDax )			Level.bDax			= ! Level.bDax;
	if( bBashir )		Level.bBashir		= ! Level.bBashir;
	if( bOdo )			Level.bOdo			= ! Level.bOdo;
	if( bGarak )		Level.bGarak		= ! Level.bGarak;
	if( bObanak )		Level.bObanak		= ! Level.bObanak;

	Level.Player.myHud.HudEvent( 6000 );

	if( bTriggerOnce )
		Destroy();
}

/*****************************************************************************
  FUNCTION:        defaultproperties
*****************************************************************************/
