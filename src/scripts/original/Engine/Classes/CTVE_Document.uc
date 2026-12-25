/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         CTVE_Document
*
*  Author        Michel de Messieres
*
*  Description   Document manager for hud.
*
*********************************************************************************/

class CTVE_Document expands Actor
	native;

const MaxDocuments = 30;
var String DocName[ 30 ];	// the title
var String DocInfo[ 30 ];	// the tag in the file
var int NumDocuments;

var int PlayerMission;					// which mission level we are on now

const MAX_VISIBLE_DOCUMENTS = 5;		// how many doc can be visible at once
var int SelectedDocument;
var int ListID;							// used to sort list
var int Scroll;
var String CurrentDoc;
var String CurrentFile;
var int DocumentMaxY;
var localized String Title;				// the title we display in the hud info pad
var localized int  MissionLevel;		// we have to be at this level to see this doc
var localized bool bOnlyThisMission;	// do we show this doc for all later missions too?
var localized bool bActive;
var localized bool bCritical;

var int currentSize;
var int currentColor;
var int currentJust;

native(841) final function LoadDocument( String DocumentName, String theFileName );
native(842) final function LocalizeDocument( String DocumentName, String theFileName );
native(843) final function FindDocument( String theSectionName );


function Timer()
{
	// load all the objective data into levelinfo
	local String mapName, doc, file;
	local int i;

	// build the doc list for the encyclopedia
	for( i = 0; i < MaxDocuments; ++i )
		FindDocument( "Document_" $ i );	

	// load all the objective data docs into level info
	mapName = GetMapTitle();

	for( i = 1; i < Level.MaxObjectives; ++i )
	{
		doc  = "Objective_" $ i;
		file = mapName $ ".int"; 

		GetDocData( doc, file );

		Level.Objective_Title[i] = Title;

		if( bCritical )
			Level.Objective_bCritical[i] = 1;
		else
			Level.Objective_bCritical[i] = 0;

		if( bActive )
			Level.Objective_State[i] = 0;
		else
			Level.Objective_State[i] = -1;
	}

	// load in the proper save string
	Title = "";
	doc  = "SaveGameString";
	file = mapName $ ".int";
	GetDocData( doc, file );

	if( Title != "" )
		Level.Title = Title; // read in the save game string
}

/*****************************************************************************
  FUNCTION:     PostBeginPlay
*****************************************************************************/
function PostBeginPlay()
{
	SetTimer( 0.001, false ); // have to wait for everything to initialize
}

/*****************************************************************************
  FUNCTION:     GetObjectives
*****************************************************************************/
function GetObjectives( int id )
{
	local String mapName;

	mapName = GetMapTitle();

	currentDoc  = "Objective_" $ id;
	currentFile = mapName $ ".int"; 

	GetDocData( currentDoc, currentFile );
}

/*****************************************************************************
  FUNCTION:     UpdateHeight
*****************************************************************************/
function UpdateHeight( float theNewY )
{
	DocumentMaxY = theNewY - Scroll;
}

/*****************************************************************************
  FUNCTION:     Draw
*****************************************************************************/
function Draw()
{
	local int i;

	if( Level.Player.myHud == None )
			return;

	if( currentDoc == "" )
		return;
		
	currentColor = 1;
	currentSize = 0;
	currentJust = 0;

	GetDocData( currentDoc, currentFile );			// load up any variable settings for this doc
	
	LoadDocument( currentDoc, currentFile );		// load up and DRAW the actual document
}

/*****************************************************************************
  FUNCTION:     FirstInList
*****************************************************************************/
function bool FirstInList( out String theText )
{
	local int i;
	ListID = SelectedDocument - 2;

	// don't leave empty space as we scroll to bottom
	if( ListID > NumDocuments - 5 )
		ListID = NumDocuments - 5;

	// don't leave empty space as we scroll to top
	if( ListID < 0 )
		ListID = 0;

	theText = GetDocumentTitle( ListID );

	if( ListID == SelectedDocument )
		return true;
	else
		return false;
}

/*****************************************************************************
  FUNCTION:     NextInList
*****************************************************************************/
function bool NextInList( out String theText )
{
	++ListID;

	theText = GetDocumentTitle( ListID );

	if( ListID == SelectedDocument )
		return true;
	else
		return false;
}

/*****************************************************************************
  FUNCTION:     ScrollSelectedDocument
*****************************************************************************/
function ScrollSelectedDocument( int delta )
{
	SelectedDocument += delta;
	
	if( SelectedDocument < 0 )
		SelectedDocument = NumDocuments - 1;
	if( SelectedDocument >= NumDocuments )
		SelectedDocument = 0;

	SelectDocument( SelectedDocument );

	Scroll = 0;
}

/*****************************************************************************
  FUNCTION:     ScrollDocument
*****************************************************************************/
function bool ScrollDocument( int delta, int DocViewingHeight )
{
	if( delta < 0 && CanScrollDown( DocViewingHeight ) == False )
			return false;
	if( delta > 0 &&   CanScrollUp( DocViewingHeight ) == False )
			return false;

	Scroll += delta * 10;

	if( Scroll < -DocumentMaxY + DocViewingHeight )
		Scroll = -DocumentMaxY + DocViewingHeight;

	if( Scroll > 0 )
			Scroll = 0;

	return true;
}

/*****************************************************************************
  FUNCTION:     Scrolls
*****************************************************************************/
function bool Scrolls( int DocViewingHeight )
{
	if( CanScrollUp( DocViewingHeight ) == false )
	if( CanScrollDown( DocViewingHeight ) == false )
		return false;

	if( currentDoc == "" )
		return false;

	return true;
}

/*****************************************************************************
  FUNCTION:     CanScrollUp
*****************************************************************************/
function bool CanScrollUp( int DocViewingHeight )
{
	if( Scroll < 0 )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     CanScrollDown
*****************************************************************************/
function bool CanScrollDown( int DocViewingHeight )
{
	if( Scroll > -DocumentMaxY + DocViewingHeight )
		return true;
	return false;
}

/*****************************************************************************
  FUNCTION:     GetDocumentTitle
*****************************************************************************/
function String GetDocumentTitle( int theDoc )
{
	if( theDoc >= NumDocuments )
		return "";

	return DocName[ theDoc ];
}

/*****************************************************************************
  FUNCTION:     DocumentSelected
*****************************************************************************/
function bool DocumentSelected( int theDoc )
{
	return ( SelectedDocument == theDoc );
}

/*****************************************************************************
  FUNCTION:     SelectDocument
*****************************************************************************/
function SelectDocument( int theDoc )
{
	if( theDoc >= NumDocuments || theDoc < 0 )
		return;

	SelectedDocument = theDoc;

	GetDocument( DocInfo[ theDoc ] );
}

/*****************************************************************************
  FUNCTION:     UpdateSelected
*****************************************************************************/
function UpdateSelected()
{
	if( SelectedDocument >= NumDocuments || SelectedDocument < 0 )
		SelectedDocument = 0;

	SelectDocument( SelectedDocument );
}

/*****************************************************************************
  EVENT:        FoundDocument
*****************************************************************************/
event FoundDocument( String DocumentName )
{
	if( NumDocuments >= MaxDocuments )
	{
		log( "ERROR - CTVE_Document: Too many documents." ); 
		return;
	}

	PlayerMission = GetMissionLevel();

	MissionLevel = -1; // default
	bOnlyThisMission = False;

	Title = "Untitled Document";

	GetDocData( DocumentName, "Document.int" );	// get the title

	if( MissionLevel > PlayerMission )
		return;		// we can't see this yet

	if( bOnlyThisMission && MissionLevel != PlayerMission )
		return;		// this mission not for this level

	DocName[ NumDocuments ] = Title;
	DocInfo[ NumDocuments ] = DocumentName;

	++NumDocuments;
}

/*****************************************************************************
  FUNCTION:     GetDocData
*****************************************************************************/
function GetDocData( String DocumentName, optional String theFileName )
{
	Clear();

	if( theFileName == "" )
		theFileName = "Document.int";

	LocalizeDocument( DocumentName, theFileName );	
	currentDoc  = DocumentName;
	currentFile = theFileName;
}

/*****************************************************************************
  FUNCTION:     GetDocument
*****************************************************************************/
function GetDocument( coerce String DocumentName, optional String theFileName )
{
	if( theFileName == "" )				// we look for this doc in the Document.int if not defined
		currentFile = "Document.int";
	else
		currentFile = theFileName;

	currentDoc = DocumentName;	
}

/*****************************************************************************
  EVENT:        Clear
*****************************************************************************/
function Clear()
{
	Title = "";
	bCritical = false;				// by default convention
	bActive = true;					// by default convention
	bOnlyThisMission = false;		// by default convention
}

/*****************************************************************************
  EVENT:        NoScroll
*****************************************************************************/
function NoScroll()
{
	Scroll = 0;
}


/*****************************************************************************
  EVENT:        NoDocument
*****************************************************************************/
function NoDocument()
{
	Clear();
	currentDoc = "";
	currentFile = "";
}

/*****************************************************************************
  EVENT:        LoadText
*****************************************************************************/
event LoadText( String theText )
{
	Level.Player.myHud.HudDrawString( theText, currentColor, currentSize, currentJust );

	currentColor = 1;
	currentSize = 0;
//	currentJust = 0;
}

/*****************************************************************************
  EVENT:        SetTitle
*****************************************************************************/
event SetTitle( String theTitle )
{
	Title = theTitle;
}

/*****************************************************************************
  EVENT:        SetColor
*****************************************************************************/
event SetColor( String theColor )
{
	theColor = Caps( theColor );

	if( theColor == "ORANGE" )
		currentColor = 1;
	else if( theColor == "PURPLE" )
		currentColor = 2;
	else if( theColor == "GOLD" )
		currentColor = 3;
	else if( theColor == "BLUE" )
		currentColor = 4;
	if( theColor == "ORANGEBRIGHT" )
		currentColor = 5;
	else if( theColor == "PURPLEBRIGHT" )
		currentColor = 6;
	else if( theColor == "GOLDBRIGHT" )
		currentColor = 7;
	else if( theColor == "BLUEBRIGHT" )
		currentColor = 8;
}

event SetFontSize( int theSize )
{
	currentSize = theSize;
}

event SetFontJust( int theJust )
{
//	currentJust = theJust;
}

/*****************************************************************************
  EVENT:        DefineImage
*****************************************************************************/
event DefineImage( String theImageName, byte just, byte style )
{
	local Texture theTex;

	if( Level.Player.myHud == None )
			return;

	theTex = Texture( DynamicLoadObject( theImageName, class'Texture' ) );

	Level.Player.myHud.HudDrawPicture( theTex, just, style );	// don't have it yet
}

/*****************************************************************************
  FUNCTION:        DefaultProperties
*****************************************************************************/
