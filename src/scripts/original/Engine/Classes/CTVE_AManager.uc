//--------------------
class CTVE_AManager expands CTVE_Engine;
//--------------------

// Manages an array of Actors in a circular buffer
// Used primarily for decals and particles

var Actor Elements[64];
var int CurrentElement;
var int nElements;

//============================

// Calls any existing Elements destroy functions, which in turn calls DestroyElement() above.
//------------------
function PurgeElements()
//------------------
{
        local int i;

        for ( i = 0; i < nElements; i++ )
        {
                if ( Elements[i] != None )
                        Elements[i].Destroy();
        }
}

//******************
function SetNumberOfElements( int Number )
//******************
{
        if ( (Number<=0) || (Number>64))
        {
                log("ERROR: nElements must be between 1 - 64. Defaulting to 16.");
                Number=16;
        }
        nElements = Number;
}

// Add a managed Element into the circular list
//******************
event GainedChild( Actor Element )
//******************
{
        CurrentElement += 1;
        if ( CurrentElement >= nElements ) CurrentElement = 0;

        if ( Elements[CurrentElement] != None )
                Elements[CurrentElement].Destroy();
        Elements[CurrentElement] = Element;

        Element.ManagedIndex = CurrentElement;
}

// Remove reference to Element from circular list
//******************
event LostChild( Actor Element )
//******************
{
        if ( Elements[Element.ManagedIndex] == Element )
                Elements[Element.ManagedIndex] = None;
}

// If this manager is being destroyed, make sure we destroy any actor's assiciated with it.
//******************
event Destroyed()
//******************
{
        PurgeElements();
}

