//=============================================================================
// CTVE_DllObject: The base object for double linked list objects
//=============================================================================
class CTVE_DllObject extends Object
	abstract
	native;

var CTVE_DllObject	Prev;	// Previous object in list
var CTVE_DllObject	Next;	// Next object in list
var CTVE_DllObject	Head;	// Head of list (always the same, head-dummy object attached to actor, used as next iterator for head)
var CTVE_DllObject	Tail;	// Last object in list (only reliable in head-dummy object)
var bool			bDeleted;// Whether this object has been "removed" or not

//var int				Count;	// How many objects exist

// NOTE: Even removed items remain in the list, because Unreal doesn't delete objects
// till the end of a level. Because a quick particle generator could be throwing out
// hundreds of these a second, we re-use "removed" objects if available, rather than 
// orphaning them into an ever expanding memory heap. Removed objects are moved to the
// end of the list. GEP.

// NOTE: Functionality now added to delete all MultiMesh objects when controlling actor is
// destroyed. The heap no longer grows when an actor containing MultiMesh objects gets
// destroyed. If any other types of DllObjects are used, make sure that these too get cleaned
// up. See ULevel::DestroyActor() in UnLevAct.cpp for code that destroys MultiMesh objects.
// GEP.

// Add a new object to the front of the list. (Must ONLY be called on the head-dummy object)

//----------------------------
function CTVE_DllObject Create( class<CTVE_DllObject> ClassDef )
//----------------------------
{
	local CTVE_DllObject NewObject;

	// Cover our asses
	if ( Tail == None )
		Tail = self;
	// Re-use an object from the end of the list, or generate a new one
	if ( Tail.bDeleted == true )
	{
		NewObject = Tail;
		Tail.Remove();
	}
	else
	{
//		Count++;
		NewObject = new(Outer) ClassDef;
	}
	// Set it active and add it to the head of the list
	NewObject.bDeleted = false;
	AddToHead( NewObject );
	return NewObject;
}

// NOTE - if updating this function update the C function which matches - Michel
// Add an object to the head of the list. (Must ONLY be called on the head-dummy object)
//----------------------------
function AddToHead( CTVE_DllObject X )
//----------------------------
{
	X.Head = self;
	X.Prev = self;
	X.Next = Next;
	if ( Next == None )
		Tail = X;
	else
		Next.Prev = X;
	Next = X;
}

// Add an object to the tail of the list. (Must ONLY be called on the head-dummy object)
//----------------------------
function AddToTail( CTVE_DllObject X )
//----------------------------
{
	X.Head = self;
	X.Prev = Tail;
	X.Next = None;
	Tail.Next = X;
	Tail = X;
}

// Get the first object in the list. (Must ONLY be called on the head-dummy object)
//----------------------------
function CTVE_DllObject GetFirstObject()
//----------------------------
{
	if ( Next == None || Next.bDeleted == true )
		return None;
	Head = Next.Next;
	return Next;
}

// Get the next object in the list. (Must ONLY be called on the head-dummy object)
//----------------------------
function CTVE_DllObject GetNextObject()
//----------------------------
{
	local CTVE_DllObject RealNext;
	if ( Head == None || Head.bDeleted == true )
		return None;
	RealNext = Head;
	Head = Head.Next;
	return RealNext;
}

// NOTE - if updating this function update the C function which matches - Michel
// Remove an object from the list. (Must NOT be called on the head-dummy object)
//----------------------------
function Remove()
//----------------------------
{
	Prev.Next = Next;
	if ( Next != None )
		Next.Prev = Prev;
	else
		Head.Tail = Prev;
}

// Delete an object from the list. (Must NOT be called on the head-dummy object)
// Actually moves the object to the end of the list and sets it inactive.
//----------------------------
function Delete()
//----------------------------
{
	bDeleted = true;
	if ( Next != None )
	{
		Remove();
		Head.AddToTail(self);
	}
}


// Debug watch the linked list. (Must ONLY be called on the head-dummy object)
//----------------------------
function Watch()
//----------------------------
{
	local int Used, Free;
	local CTVE_DllObject X;

	X = Next;
	while( X != None )
	{
		if ( X.bDeleted == false )
			Used++;
		else
			Free++;
		X = X.Next;
	}

	log("Watch DllObject: " $self );
	log("	Used   = " $Used );
	log("	Free   = " $Free );

	if ( bDeleted != false )
		log("ERROR: Head object was removed!!");
}
