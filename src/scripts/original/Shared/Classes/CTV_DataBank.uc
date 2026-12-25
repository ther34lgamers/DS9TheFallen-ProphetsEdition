//=============================================================================
// CTV_DataBank - Michel
//
//	This class is spawned by the player - it should not be placed by LD's
//
//=============================================================================
class CTV_DataBank expands PickUp;

const MaxLogLines = 256;
const BufferLogCount = 64;
var String DataLog[ 256 ];	// make sure this matches MaxLogLines
var String Speaker[ 256 ];
var byte	LineCode[256];	// 0 means first in group / 1 means body of group

var int NumLines;			// which line we are on
var int PlaceLine;

function bool FirstLineInGroup( int i )
{
	if( LineCode[i] == 0 )
		return true;
	return false;
}

function RecordLine( String newLine, String theSpeaker, int code )
{
	if( PlaceLine >= MaxLogLines )
		ReorganizeLog();

	DataLog[ PlaceLine ] = newLine;
	Speaker[ PlaceLine ] = theSpeaker;
	LineCode[ PlaceLine ] = code;

	if( PlaceLine > NumLines )
		NumLines = PlaceLine;

	++NumLines;
	++PlaceLine;
}

function ReorganizeLog()
{
	// erase 100 lines and buffer back to front

	local int i;

	for( i = 0; i < MaxLogLines - BufferLogCount; ++i )
		DataLog[i] = DataLog[i+BufferLogCount];

	PlaceLine -= BufferLogCount;
	NumLines -= BufferLogCount;
}

