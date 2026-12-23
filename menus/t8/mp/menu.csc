// Mirage by Tazhys, ported from Enstone's Fatality - Black Ops 4 multiplayer - PS4 port: the drawing half.
// menu.gsc writes what should be on the screen into dvars. This reads them and draws it with the game's own
// LUI elements. It only works on the console that hosts the match, because the dvars stay on that console.
//
// Credits:
//   Enstone                         the original menu
//   Tazhys                          porting the menu and GSC to PS4
//   Jordywastaken, TheRouletteBoi   reversing CCAPI

#using scripts\core_common\callbacks_shared;
#using scripts\core_common\system_shared;

#namespace fatality_hud;

function autoexec __init__system__()
{
    system::register( #"fatality_hud", &__init__, undefined, undefined );
}

function __init__()
{
    callback::on_localclient_connect( &on_connect );
}

function on_connect( num )
{
    if ( num == 0 )
        level thread hud_loop( num );
}

function hud_loop( num )
{
    level.fhud = spawnstruct();
    level.fhud.items = [];
    // Box names have to be ones the game already knows. These belong to Specialist HQ, so a normal match never uses them.
    level.fhud.boxnames = array( #"ct_timer_mod_ticks0", #"ct_timer_mod_ticks1", #"ct_timer_mod_ticks2", #"ct_shared_objcounter", #"ct_shared_button_prompt", #"ct_shared_desc", #"ct_progressbar_status", #"ct_shared_warning" );
    level.fhud.boxes = 8;
    level.fhud.count = 30;
    level.fhud.marks = [];
    level.fhud.isopen = 0;

    for ( i = 0; i < level.fhud.count; i++ )
    {
        item = spawnstruct();
        item.isbox = i < level.fhud.boxes;
        item.raw = "";
        item.serial = "";
        item.cache = [];
        item.now = [];

        if ( item.isbox )
            item.name = level.fhud.boxnames[ i ];

        level.fhud.items[ i ] = item;
    }

    // The game builds its own HUD around the first spawn. Anything opened before that is lost.
    while ( !local_player_ready( num ) )
    {
        waitframe( 1 );
    }

    wait 1;
    level thread esp_loop( num );
    last = "";
    idle = 0;

    for (;;)
    {
        now = getdvarstring( #"fatality_hud", "" );

        if ( now != last )
        {
            last = now;
            wanted = 0;

            for ( i = 0; i < level.fhud.count; i++ )
            {
                if ( getdvarstring( "fatality_h" + i, "" ) != "" )
                    wanted++;
            }

            if ( wanted )
            {
                idle = 0;

                if ( !level.fhud.isopen )
                    hud_open( num );
            }
            else
                idle = getrealtime();

            if ( level.fhud.isopen )
            {
                for ( i = 0; i < level.fhud.count; i++ )
                {
                    raw = getdvarstring( "fatality_h" + i, "" );

                    if ( raw != level.fhud.items[ i ].raw )
                        level.fhud.items[ i ] hud_read( num, raw, i );
                }
            }
        }

        if ( level.fhud.isopen )
        {
            for ( i = 0; i < level.fhud.count; i++ )
            {
                item = level.fhud.items[ i ];
                item hud_step( num );

                if ( !item.isbox && !isdefined( item.menu ) && item.now.size )
                    item text_open( num );
            }

            // Closed again when nothing is shown, so the next time starts clean even if the game rebuilt its HUD.
            if ( idle && getrealtime() - idle > 2000 )
            {
                hud_close( num );
                idle = 0;
            }
        }

        waitframe( 1 );
    }
}

function local_player_ready( num )
{
    players = getlocalplayers();

    if ( !isdefined( players ) || !isdefined( players[ num ] ) )
        return false;

    return isalive( players[ num ] );
}

function hud_open( num )
{
    for ( i = 0; i < level.fhud.count; i++ )
    {
        item = level.fhud.items[ i ];
        item.raw = "";
        item.serial = "";
        item.cache = [];
        item.now = [];
        item.goal = undefined;

        if ( item.isbox )
        {
            if ( !isluielemopen( num, item.name ) )
                openluielem( num, #"luielemimage", item.name );

            setluielemdata( num, item.name, "fadeOverTime", 0 );
            setluielemdata( num, item.name, "material", #"$white" );
        }

        item.menu = undefined;
        item hud_set( num, "alpha", 0.0 );
    }

    level.fhud.isopen = 1;
}

function hud_close( num )
{
    for ( i = 0; i < level.fhud.count; i++ )
    {
        item = level.fhud.items[ i ];
        item.goal = undefined;

        if ( item.isbox )
        {
            if ( isluielemopen( num, item.name ) )
                closeluielem( num, item.name );
        }
        else
            item text_close( num );
    }

    level.fhud.isopen = 0;
}

// BO4 looks normal text up as the name of a translation. These two marker characters (0x15 before, 0x14 after)
// make it show the text as written. They are invisible in most editors.
function plain( text )
{
    if ( text == "" )
        return "";

    return "" + text + "";
}

// A text only shows if its colour and its text are set before it is opened. Changing them later is fine.
// So hud_set only remembers the values until this puts them all in and opens it.
function text_open( num )
{
    self.menu = createluimenu( num, "HudElementText" );

    // Named one by one on purpose: looping over self.cache gives the names back as hashes, and the game stops on those.
    foreach ( field in array( "alignment", "x", "y", "width", "height", "red", "green", "blue", "alpha", "text" ) )
        setluimenudata( num, self.menu, field, self.cache[ field ] );

    openluimenu( num, self.menu );
}

function text_close( num )
{
    if ( isdefined( self.menu ) )
        closeluimenu( num, self.menu );

    self.menu = undefined;
}

// raw: count, serial, alignment, time, then x y width height red green blue alpha, then maybe the same eight to start from
function hud_read( num, raw, slot )
{
    self.raw = raw;
    part = strtok( raw, " " );

    if ( part.size < 12 )
    {
        self.goal = undefined;
        self.now = [];
        self hud_set( num, "alpha", 0.0 );
        return;
    }

    fresh = self.serial != part[ 1 ] || self.now.size == 0;
    self.serial = part[ 1 ];
    self.start = [];
    self.goal = [];

    for ( i = 0; i < 8; i++ )
    {
        self.goal[ i ] = float( part[ 4 + i ] );

        if ( part.size >= 20 )
            self.start[ i ] = float( part[ 12 + i ] );
        else if ( fresh )
            self.start[ i ] = self.goal[ i ];
        else
            self.start[ i ] = self.now[ i ];
    }

    self.begin = getrealtime();
    self.length = int( float( part[ 3 ] ) * 1000 );

    if ( !self.isbox )
    {
        align = int( part[ 2 ] ) * 2;      // 0 left, 2 centre, 4 right

        if ( isdefined( self.cache[ "alignment" ] ) && self.cache[ "alignment" ] != align )
            self text_close( num );

        self hud_set( num, "alignment", align );
        self hud_set( num, "text", plain( getdvarstring( "fatality_t" + slot, "" ) ) );
    }
}

function hud_step( num )
{
    if ( !isdefined( self.goal ) )
        return;

    done = 1;

    if ( self.length > 0 )
    {
        done = ( getrealtime() - self.begin ) / float( self.length );

        if ( done > 1 )
            done = 1;
    }

    for ( i = 0; i < 8; i++ )
        self.now[ i ] = self.start[ i ] + ( self.goal[ i ] - self.start[ i ] ) * done;

    if ( done >= 1 )
        self.goal = undefined;

    if ( self.isbox )
    {
        // the game counts box positions in steps of 15 pixels and sizes in steps of 4
        self hud_set( num, "x", self.now[ 0 ] / 15.0 );
        self hud_set( num, "y", self.now[ 1 ] / 15.0 );
        self hud_set( num, "width", self.now[ 2 ] / 4.0 );
        self hud_set( num, "height", self.now[ 3 ] / 4.0 );
    }
    else
    {
        x = self.now[ 0 ];
        width = self.now[ 2 ];

        // a centred text that starts left of the screen: same middle, but starting at the edge
        if ( x < 0 && self.cache[ "alignment" ] == 2 )
        {
            width = width + x * 2;
            x = 0;
        }

        // the letters sit a little high in BO4's text line, measured from a recording
        self hud_set( num, "x", int( x ) );
        self hud_set( num, "y", int( self.now[ 1 ] + self.now[ 3 ] * 0.09 + 0.5 ) );
        self hud_set( num, "width", int( width ) );
        self hud_set( num, "height", int( self.now[ 3 ] ) );
    }

    self hud_set( num, "red", self.now[ 4 ] );
    self hud_set( num, "green", self.now[ 5 ] );
    self hud_set( num, "blue", self.now[ 6 ] );
    self hud_set( num, "alpha", self.now[ 7 ] );
}

function hud_set( num, field, value )
{
    if ( isdefined( self.cache[ field ] ) && self.cache[ field ] == value )
        return;

    self.cache[ field ] = value;

    if ( self.isbox )
        setluielemdata( num, self.name, field, value );
    else if ( isdefined( self.menu ) )
        setluimenudata( num, self.menu, field, value );
}

// Colorboxes: a mark on every player. The menu says who and which colour, this puts it in the right place every frame.
function esp_loop( num )
{
    for (;;)
    {
        used = 0;
        list = strtok( getdvarstring( #"fatality_esp", "" ), " " );

        if ( list.size )
        {
            eye = project2dto3d( num, 0, 0, 12 );
            look = anglestoforward( getlocalclientangles( num ) );

            foreach ( entry in list )
            {
                part = strtok( entry, ":" );
                player = getentbynum( num, int( part[ 0 ] ) );

                if ( !isdefined( player ) || used >= 17 )
                    continue;

                spot = player.origin + ( 0, 0, 30 );

                if ( vectordot( look, spot - eye ) <= 0 )
                    continue;

                if ( !isdefined( level.fhud.marks[ used ] ) )
                {
                    mark = spawnstruct();
                    mark.isbox = 0;
                    mark.cache = [];
                    mark hud_set( num, "alignment", 2 );
                    mark hud_set( num, "width", 200 );
                    mark hud_set( num, "height", 30 );
                    mark hud_set( num, "text", plain( "[ ]" ) );
                    level.fhud.marks[ used ] = mark;
                }

                mark = level.fhud.marks[ used ];
                used++;
                screen = project3dto2d( num, spot );
                mark hud_set( num, "x", int( screen[ 0 ] ) - 100 );
                mark hud_set( num, "y", int( screen[ 1 ] ) - 15 );
                mark hud_set( num, "red", part[ 1 ] == "r" ? 1.0 : 0.0 );
                mark hud_set( num, "green", part[ 1 ] == "g" ? 1.0 : 0.0 );
                mark hud_set( num, "blue", part[ 1 ] == "b" ? 1.0 : 0.0 );
                mark hud_set( num, "alpha", 0.8 );

                if ( !isdefined( mark.menu ) )
                    mark text_open( num );
            }
        }

        for ( i = used; i < level.fhud.marks.size; i++ )
            level.fhud.marks[ i ] hud_set( num, "alpha", 0.0 );

        waitframe( 1 );
    }
}
