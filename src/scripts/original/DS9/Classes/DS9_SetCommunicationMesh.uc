/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_SetCommunicationMesh
*
*  Author        Michel de Messieres
* 
*********************************************************************************/

class DS9_SetCommunicationMesh expands Triggers;

var(CommunicateMesh) enum ESiskoMesh
{
	SM_Normal,
	SM_EVA,
	SM_ES,
	SM_NoChange
} SiskoMesh;

var(CommunicateMesh) enum EKiraMesh
{
	KM_Normal,
	KM_EVA,
	KM_Cardassian,
	KM_NoChange
} KiraMesh;

var(CommunicateMesh) enum EWorfMesh
{
	WM_Normal,
	WM_EVA,
	WM_ES,
	WM_NoChange
} WorfMesh;

/*****************************************************************************
  FUNCTION:     Trigger
*****************************************************************************/
function Trigger( actor Other, pawn EventInstigator )
{
	switch( WorfMesh )
	{
		case WM_Normal:
			Level.SetWorfMesh( 0 );
			break;
		case WM_EVA:
			Level.SetWorfMesh( 1 );
			break;
		case WM_ES:
			Level.SetWorfMesh( 2 );
			break;
	}
	switch( SiskoMesh )
	{
		case SM_Normal:
			Level.SetSiskoMesh( 0 );
			break;
		case SM_EVA:
			Level.SetSiskoMesh( 1 );
			break;
		case SM_ES:
			Level.SetSiskoMesh( 2 );
			break;
	}
	switch( KiraMesh )
	{
		case KM_Normal:
			Level.SetKiraMesh( 0 );
			break;
		case KM_EVA:
			Level.SetKiraMesh( 1 );
			break;
		case KM_Cardassian:
			Level.SetKiraMesh( 2 );
			break;
	}
}

/*****************************************************************************
  FUNCTION:     defaultproperties
*****************************************************************************/
