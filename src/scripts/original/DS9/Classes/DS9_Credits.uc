//=============================================================================
// DS9_Credits
//
// Michel de Messieres
//
//=============================================================================
class DS9_Credits expands CTVE_Engine;

#exec HUDTEXTURE NAME=MilesLogo				FILE=Textures\MSS-BW-64.pcx				Justify=1

var float DisplayTime;
var() float FadeTime;
var() float curX, curY;
var() float nameSpace, titleSpace, headingSpace, thanksSpace;
var() float DirectorTime, LeadTime, TeamTime, DesignTime, ArtTime;
var() float DirectorXP, DirectorYP, LeadXP, LeadYP, TeamXP, TeamYP, DesignXP, DesignYP, ArtXP, ArtYP;

var() bool bShiftOnTrigger;
var() float DelayOpeningTime, DelayMenuTime;

var bool bFinalCredits;
var() float scrollRate;
var localized bool bShowInternational;
var float topYP;

var bool bGoForward;

function Tick( float deltaTime )
{
	topYP -= scrollRate * deltaTime;
}

function Spawned()
{
	bFinalCredits = true; // temp dbg test
}

function Trigger( actor Other, pawn EventInstigator )
{
	bGoForward = true;
}

function Clear()
{
	local DS9_Credit c;
	foreach AllActors( class'DS9_Credit', c )
	{
		c.Lived = c.FadeTime + c.ShowTime;
		c.bRunning = true;
	}
}

function bool Waiting()
{
	if( bShiftOnTrigger == false )
		return false;

	if( bGoForward )
	{
		bGoForward = false;
		return false;
	}

	return true;
}

function SpawnBaseCredit( String theString, int type, float spacing, optional bool bForceCenter, optional texture logo )
{
	local DS9_Credit c;
	c = Spawn( class'DS9_Credit', self );
	c.theName = theString;

	c.xp = curX;
	c.yp = curY;

	if( bFinalCredits )
	{
		c.ScrollRate = ScrollRate;

		switch( type )
		{
			case 1: // title
				c.justify = 3; // left
				break;
			case 2: // name
				c.justify = 2; // right
				break;
			case 3: // heading
				c.justify = 1; // centered
				break;
			case 4: // thanks
				c.justify = 1;	// centered
				break;
		}
	}
	else
		c.justify = 1; // centered

	if( bForceCenter )
		c.justify = 1;

	if( bFinalCredits )
	{
		if( c.justify == 2 )
			c.xp -= 0.01;
		if( c.justify == 3 )
			c.xp += 0.01;
	}
	
	c.type = type;
	curY += spacing;
	if( ! bShiftOnTrigger )
	{
		c.ShowTime = DisplayTime - FadeTime * 2.0;
		c.bRunning = true;
	}
	else
		c.ShowTime = FadeTime * 2.0;

	if( bFinalCredits )
		c.FadeTime = 0;
	else
		c.FadeTime = FadeTime;

	c.logo = logo;
}

function Heading( String theHeading )
{
	if( bFinalCredits )
		curY += 0.1;

	SpawnBaseCredit( theHeading, 3, headingSpace );
}

function DC( String theName, optional string theTitle, optional texture logo )
{
	if( theTitle != "" )
	{
		if( bFinalCredits )
			SpawnBaseCredit( theTitle, 1, 0 );
		else
			SpawnBaseCredit( theTitle, 1, titleSpace );
	}

	SpawnBaseCredit( theName, 2, nameSpace, !bFinalCredits || theTitle == "", logo );
}

function ThanksString( String theThanks )
{
	SpawnBaseCredit( theThanks, 4, thanksSpace );
}

function CreditsOn()
{
	if( Level.Player.myHud != None )
		DS9_Hud( Level.Player.myHud ).Credits = self;
}

function CreditsOff()
{
	if( Level.bIntroLevel == false )
		Level.bIntroLevel = true;

	if( Level.Player.bShowMenu == false )
		Level.Player.bShowMenu = true;

	if( Level.Player.myHud != None )
		DS9_Hud( Level.Player.myHud ).Credits = None;

	Destroy();
}

function LoadFinalCredits()
{
	topYP = 0.0;
	SetPos( 0.3, 1.0 );

	Directors();
	Leads();
	Technology();
	Design();
	Art();

	curY += 0.5;

	SimonAndSchuster();
	Paramount();
	Testing();
	PocketBooks();
	SimonAndSchusterOnline();
	SimonAndSchusterLegal();
	Script();
	Voices();
	Copyright();

	if( bShowInternational )
		International();

	curY += 0.5;
	SpecialThanks();
}

state FinalCredits
{
begin:
	// total distance = curY
	Sleep( cury / scrollRate + 1.0 );	
	CreditsOff();
	Destroy();
}

auto state() DisplayCredits
{
begin:
	if( Level.bIntroLevel )
	{
		CreditsOn();
	}
	else
	{
		Destroy();
	}

	Sleep( 0.001 );	// give it one tick to clear some bug stuff
	if( bFinalCredits )
	{
		LoadFinalCredits();
		GotoState( 'FinalCredits' );
		Sleep( 1.0 ); // don't continue here
	}

	Sleep( DelayOpeningTime );

	// DIRECTORS

	while( Waiting() )			// wait to trigger on
	{
		Sleep( 0.1 );
	}

	Directors();
	if( ! bShiftOnTrigger )	
		Sleep( DisplayTime );

	while( Waiting() )			// wait to clear
		Sleep( 0.1 );

	Clear();

	// LEADS

	while( Waiting() )			// wait to trigger on
		Sleep( 0.1 );

	Leads();
	if( ! bShiftOnTrigger )	
		Sleep( DisplayTime );

	while( Waiting() )
		Sleep( 0.1 );

	Clear();

	// TECHNOLOGY

	while( Waiting() )			// wait to trigger on
		Sleep( 0.1 );

	Technology();
	if( ! bShiftOnTrigger )
		Sleep( DisplayTime );

	while( Waiting() )			// wait to trigger off
		Sleep( 0.1 );

	Clear();

	// DESIGN

	while( Waiting() )			// wait to trigger on
		Sleep( 0.1 );

	Design();
	if( ! bShiftOnTrigger )
		Sleep( DisplayTime );

	while( Waiting() )			// wait to trigger off
		Sleep( 0.1 );

	Clear();

	// ART

	while( Waiting() )			// wait to trigger on
		Sleep( 0.1 );

	Art();
	if( ! bShiftOnTrigger )
		Sleep( DisplayTime );

	while( Waiting() )			// wait to trigger off
		Sleep( 0.1 );

	Clear();

	while( Waiting() )			// wait to trigger off
		Sleep( 0.1 );

	if( ! bShiftOnTrigger )
		Sleep( DelayMenuTime );

	CreditsOff();
	Destroy();
}

function SetPos( float xp, float yp )
{
	curX = xp;
	curY = yp;
}

function Directors()
{
	if( bFinalCredits == false )
	{
		SetPos( DirectorXP, DirectorYP );
		DisplayTime = DirectorTime;
	}

	Heading( "PROJECT DIRECTORS" );

	DC( "Gary Priest",			"Technology"	);
	DC( "Richard Hare",			"Design"		);
	DC( "Douglas Hare",			"Production"	);
	DC( "Chris Aguilar",		"Art"			);
	DC( "Steven von Kampen",	"Music"			);
}

function Leads()
{
	if( bFinalCredits == false )
	{
		SetPos( LeadXP, LeadYP );
		DisplayTime = LeadTime;
	}

	Heading( "PROJECT LEADS" );

	DC( "Simon Hallam", "Technology" );
	DC( "Tony Barnes", "Design" );
	DC( "Dan Mycka", "Art" );
}

function Technology()
{
	if( bFinalCredits == false )
	{
		SetPos( TeamXP, TeamYP );
		DisplayTime = TeamTime;
	}

	Heading( "TECHNOLOGY" );

	DC( "Matthew Altman" );
	DC( "Boris Batkin" );
	DC( "Lee Cooper" );
	DC( "Michel de Messieres" );
	DC( "Paul Junsung Im" );
}

function Design()
{
	if( bFinalCredits == false )
	{
		SetPos( DesignXP, DesignYP );
		DisplayTime = DesignTime;
	}

	Heading( "DESIGN" );

	DC( "Tony Giovannini" );
	DC( "Nick Parde" );

	curY += 0.05;

	DC( "Simon West-Bulford" );
	DC( "Elya Isaykin" );
	DC( "Jason Poots" );
	DC( "Eric Reuter" );

	curY += 0.05;
	
	ThanksString( "Thanks to Mick Beard, Elliot Cannon," );
	ThanksString( "Kevin Deadrick, Crista Forest, & Don McDermott" );

}

function Art()
{
	if( bFinalCredits == false )
	{
		SetPos( ArtXP, ArtYP );
		DisplayTime = ArtTime;
	}

	Heading( "ART" );

	DC( "David Robert Donatucci" );
	DC( "Allen Kerry" );
	DC( "James Ma" );
	DC( "Daniel 'El Guapo' Tamez" );

	curY += 0.05;

	ThanksString( "Thanks to Christian Bradley" );

	curY += 0.05;

	Heading( "Animation" );

	DC( "David Carter" );
	DC( "Paul 'Grim' Lee" );
	DC( "David Nilsen" );
}

function SpecialThanks()
{
	Heading( "Special Thanks" );

	DC( "Kelly Johnke" );
	DC( "Daniel Salzedo" );

	curY += 0.05;

	DC( "Tim Sweeney" );
	DC( "Erik de Neve" );
	DC( "Jeff Roberts" );
	DC( "Seth Sowerby" );
	DC( "Rick Ganulin" );
	DC( "Hugh Moran" );
	DC( "Diane Hinch" );
	DC( "Jeff Rose" );

	curY += 0.05;

	DC( "Kimberly Priest, Andrew and Irene Hare," );
	DC( "Liz, Ivy, Calum, and Zoe Hare," );
	DC( "Patricia and Elva Aguilar," );
	DC( "Gary and Gaby von Kampen," );
	DC( "Alan, William and Jennifer Barnes," );
	DC( "Ali Hallam, Lisa and Tyler Mycka," );
	DC( "Helene Altman, Irina Batkin, Theresa Bell," );
	DC( "Elaine and Myung Im, Patricia Grann," );
	DC( "Claude and Cathy Giovannini, Lisa Johansson," );
	DC( "Tony, Darlene, Lee, Chris and Monica," );
	DC( "Kouman and Bo Lee, Susan Kim," );
	DC( "Gino, Nicole, and Sandra Donatucci," );
	DC( "Valeria Pavlova, Sara Ma, Youlini Thay" );
}

function SimonAndSchuster()
{
	Heading( "Simon & Schuster Interactive" );

	DC( "Gilles Dana",				"SVP, Publisher"	);
	DC( "Jeff Siegel",				"VP, Creative Director"	);
	DC( "Peter von Schlossberg",	"VP, Director of Marketing / Business Development"	);
	DC( "John Crowe",				"Business Manager"	);
	DC( "Peter Binazeski",			"Publicity Director"	);
	DC( "Susan Daulton",			"Art Director"	);	
	DC( "Christina Kuzma",			"Sales and Marketing Manager"	);
	DC( "Ellen Goldberg",			"Marketing Services Manager"	);
	DC( "David S. Rheinhardt",		"Designer"	);
	DC( "Meng Meng Lim",			"Production Manager"	);
	DC( "Ken Gordon",				"Executive Producer"	);
	DC( "Mike Wallis",				"Senior Producer"	);
	DC( "Liz Braswell",				"Contributing Producer"	);
	DC( "Bill Mooney",				"Assistant"	);
	DC( "Daniel Will",				"Intern"	);
}

function Paramount()
{
	Heading( "Paramount" );

	DC( "Harry Lang",				"Director, Product Development Interactive & Technology"	);
	DC( "Dan Felts",				"Supervisor, Product Development Interactive & Technology"	);
}

function Testing()
{
	Heading( "Testing: Absolute Quality" );

	DC( "Fran Katsimpiris",			"Project Lead"	);
	DC( "Erik Melen",				"Project Second"	);

	Heading( "Testers" );

	DC( "Adrian Miller" );
	DC( "Scott Wood" );
	DC( "Jeremiah Sanders" );
	DC( "Justin Dull" );
	DC( "Jeff Edmunds" );
	DC( "Evan Jalbert" );
	DC( "Eric Konzal" );
	DC( "Ed Piper" );
	DC( "Tony Beddis" );
	DC( "James Copestake" );
	DC( "Adam Breakey" );
	DC( "Joe Aliberti" );
	DC( "John Kuhn" );
}

function PocketBooks()
{
	Heading( "Pocket Books" );

	DC( "Scott Shannon",	"Director"	);
	DC( "Margaret Clark" );
	DC( "John Ordover" );
	DC( "Marco Palmieri" );
}

function SimonAndSchusterOnline()
{
	Heading( "Simon & Schuster Online" );

	DC( "Sallie Hirsch",				"Producer"	);
}

function SimonAndSchusterLegal()
{
	Heading( "Simon & Schuster Legal" );

	DC( "Jill Wallach" );
	DC( "Jennifer Weidman" );
}

function Script()
{
	Heading( "Script" );

	DC( "Richard Hare" );
	DC( "David Mack" );
	DC( "Brad Santos", "Support Writer" );
	DC( "Based on a story by Judith and Garfield Reeves-Stevens" );
}

function Voices()
{
	Heading( "Voices" );

	DC( "Michael Dorn",			"Worf"	);
	DC( "Nana Visitor",			"Kira"	);
	DC( "Kevin Richardson",		"Voice of Sisko"	);
	DC( "Terry Farrel",			"Jadzia Dax"	);
	DC( "Andrew Robinson",		"Garak"	);
	DC( "Rene Auberjonois",		"Odo"	);
	DC( "Alexander Siddig",		"Bashir"	);
	DC( "Armin Shimerman",		"Quark"	);
	DC( "Michael Gough",		"Voice of O'brien, Obsidian Order Male, Bajoran Monk"	);
	DC( "Michael Bell",			"Obanak / Wraith Obanak, Bajoran Man"	);
	DC( "Nancy Linari",			"Terrell / Dejar, Obsidian Order Female, Bajoran Female"	);
	DC( "B.J. Ward",			"Computer Voice, Obsidian Order Female, Starfleet Officer Female, Bajoran Nun"	);
	DC( "Paul Eiding",			"Bajoran Scientist 1,2,3, Starfleet Officer, Vorta Male, Zurris"	);
	DC( "Kitty Swink",			"Bajoran Officer Female, Vorta Female, Kijana"	);	
	DC( "Richard Doyle",		"Bajoran Fanatic, Bajoran Officer Male, Obsidian Soldier, Rogon'Ogar"	);	
	DC( "David Graf",			"Bajoran Officer, Tugol'atan, Obsidian Soldier"	);	
	DC( "Andre Ware",			"Bajoran Officer, Tugol'atan, Obsidian Soldier"	);	
	DC( "Zachary Harris",		"Klingon Warrior, Xono'Clan, Bajoran Monk"	);	
	
	ThanksString( "Recorded at Simon & Schuster Audio, New York" );
	
	DC( "Paul Fowlie",			"Recording Engineer, Editor"	);

	ThanksString( "New York" );

	DC( "Jan Werner",			"Voice Recording Director"	);

	ThanksString( "Recorded at Salami Studios, North Hollywood, California" );

	DC( "Devon Bowman",			"Recording Engineer, Supervising Editor"	);
	DC( "Mark Marcado",			"Editor"	);

	ThanksString( "Los Angeles" );
	
	DC( "Kris Zimmerman",		"Voice Recording Director"	);
}

function Copyright()
{
	Heading( "Copyright Notices" );

	DC( "Uses Miles Sound System. Copyright (c) 1991-2000 by RAD Game Tools, Inc.", , texture'MilesLogo'	);
}

function International()
{
	Heading( "Pan Interactive Publishing / Infinite Loop" );

	DC( "Henrik  Eklund",			"Executive Producer"	);
	DC( "Magnus Schelin",			"Producer"	);
	DC( "Asa Lundkvist",			"Localization Manager"	);
	DC( "Erik Titusson",			"International Sales"	);
	DC( "Sara Hedin",				"Production Assistant"	);
}

