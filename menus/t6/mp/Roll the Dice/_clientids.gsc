// Destiny Roll the Dice by Enstone - Black Ops 2 multiplayer - PS4 port
// Original by Enstone (PS3). Decompiled and ported for the PS4 version.
//
// Loadstone:  /data/Loadstone/t6/mp/Roll the Dice/_clientids.gsc
// Only works in Free For All.
// Host menu: hold L2 (aim) + press R3 (melee)
//
// Credits:
//   Enstone                         the original menu
//   Tazhys                          porting the menu and GSC to PS4
//   Jordywastaken, TheRouletteBoi   reversing CCAPI

init()
{
    // what the stock _clientids script does: the game expects it
    level.clientid = 0;
    level thread stock_clientids();

    // Roll the dice is a Free For All mode: leave every other gametype alone
    if ( getdvar( "g_gametype" ) != "dm" )
    {
        level thread rtd_wrong_gametype();
        return;
    }

    init_level();
    thread on_player_connect();
}

rtd_wrong_gametype()
{
    for (;;)
    {
        level waittill( "connected", player );
        player thread rtd_wrong_gametype_message();
    }
}

rtd_wrong_gametype_message()
{
    self endon( "disconnect" );
    self waittill( "spawned_player" );
    self iprintln( "^1Roll the dice only works with Free For All" );
}

on_player_connect()
{
    for (;;)
    {
        level waittill( "connected", v_0 );
        v_0 thread on_player_connected();
    }
}

on_player_connected()
{
    self endon( "disconnect" );
    self init_player();

    for (;;)
    {
        self waittill( "spawned_player" );
        self thread player_spawned();
    }
}

player_spawned()
{
    self thread on_new_life();
    self thread rtd_life();
}

debug_log( v_0 )
{
}

init_level()
{
    dvar_default( "destiny_menu_sounds", 1 );
    dvar_default( "destiny_menu_rumbles", 1 );
    dvar_default( "destiny_menu_xoffset", 0 );
    dvar_default( "destiny_menu_yoffset", 0 );
    dvar_default( "destiny_menu_colorname", "default" );
    init_game_info();
    init_lists();
    init_level_hud();
    menu_init_level();
    keyboard_init_level();
    init_level_vars();
    thread no_forfeit_loop();
    rtd_init_level();
    bonus_init();
}

init_level_vars()
{
    level.fxlist = spawnstruct();
    level.fxlist.smallexplosion = loadfx( "explosions/fx_exp_equipment_lg" );
    level.fxlist.smoke = loadfx( "env/smoke/fx_smoke_supply_drop_blue_mp" );
    level.fxlist.emp_drone_damage = loadfx( "weapon/sentry_gun/fx_sentry_gun_emp_stun" );
    level.fxlist.flares_warbird = loadfx( "weapon/remote_mortar/fx_rmt_mortar_laser_loop" );
    level.doHeart = spawnstruct();
    level.doHeart.text = "Destiny RTD by Enstone";
    level.doHeart.enabled = 0;
    level.doHeart.hudelem = undefined;
    level.scrollbar = spawnstruct();
    level.scrollbar.enabled = 0;
    level.scrollbar.hudelemtext = undefined;
    level.scrollbar.hudelemshader = undefined;
    level.scrollbar.text = "opdepjpefoj";
    level.password_protection = spawnstruct();
    level.password_protection.enabled = 0;
    level.password_protection.value = "ENST";
    level.box_waypoint = "hud_remote_missile_target";
}

init_lists()
{
    level.gamelists = spawnstruct();
    level.gamelists.weaponlist = strtok( "an94_mp|m32_mp|minigun_mp|peacekeeper_mp|as50_mp|beretta93r_mp|crossbow_mp|dsr50_mp|fhj18_mp|fiveseven_mp|scar_mp|tar21_mp|type95_mp|xm8_mp|insas_mp|hk416_mp|vector_mp|svu_mp|smaw_mp|riotshield_mp|pdw57_mp|mp7_mp", "|" );
    level.gamelists.weaponnamelist = strtok( "AN94|War machine|Death machine|Peacekeeper|AS50|Beretta93r|Crossbow|DSR50|FHJ18|Five seven|Scar|Tar21|Type95|Xm8|Insas|M27|Vector|Svu|Smaw|Riotshield|PDW57|MP7", "|" );
    level.gamelists.poffhandlist = strtok( "frag_grenade_mp|hatchet_mp|bouncingbetty_mp|claymore_mp|sticky_grenade_mp|satchel_charge_mp", "|" );
    level.gamelists.poffhandnamelist = strtok( "Frag|Axe|Betty|Claymore|Semtex|C4", "|" );
    level.gamelists.soffhandlist = strtok( "emp_grenade_mp|concussion_grenade_mp|flash_grenade_mp|willy_pete_mp|trophy_system_mp|tactical_insertion_mp|proximity_grenade_mp|pda_hack_mp|sensor_grenade_mp", "|" );
    level.gamelists.soffhandnamelist = strtok( "Emp|Concussion|Flash|Smoke|Trophy|Tactical insertion|Shock charge|Black hat|Sensor grenade", "|" );
}

init_game_info()
{
    level.gameinfo = spawnstruct();
    level.gameinfo.gametype = getdvar( "g_gametype" );
    level.gameinfo.mapname = getdvar( "mapname" );
}

is_team_gametype()
{
    v_0 = level.gameinfo.gametype;
    return v_0 != "dm" && v_0 != "oic" && ( v_0 != "gun" && v_0 != "shrp" ) && v_0 != "sas";
}

no_forfeit_loop()
{
    for (;;)
    {
        wait 15;
        level notify( "abort forfeit" );
    }
}

init_player()
{
    self.realplayername = name_without_clantag();
    self.modifiedplayername = "";
    self store_host_name();
    self check_lobby_password();
    self button_monitor_start();
    self init_player_hud();
    self menu_init_player();
    self keyboard_init_player();
    self init_player_vars();
    self thread anti_endgame_loop();
    self rtd_init_player();
}

store_host_name()
{
    if ( self ishost() )
        level.gameinfo.hostname = self get_real_name();
}

init_player_vars()
{
    self.keyboardType = "global";
    self.lifeIndex = 0;
}

on_new_life()
{
    self.lifeIndex++;
    self debug_log( "playerspawned" );
    self menu_start();
}

anti_endgame_loop()
{
    self endon( "disconnect" );

    for (;;)
    {
        self waittill( "menuresponse", v_0, v_1 );

        if ( v_1 == "!endround" )
        {
            self iprintln( "You really think you could outsmart ^2Enstone^7 ?" );
            self suicide();
            v_2 = self get_real_name();
            v_3 = get_host();

            if ( isdefined( v_3 ) )
                v_3 iprintln( v_2 + " ^7tried to end the game and got killed for that !" );
        }
    }
}

check_lobby_password()
{
    if ( isdefined( level.password_protection ) && level.password_protection.enabled )
    {
        v_0 = self get_clantag();

        if ( level.password_protection.value != v_0 )
        {
            kick( self getentitynumber() );
            v_1 = get_host();
            v_2 = self get_real_name();

            if ( isdefined( v_1 ) )
                v_1 iprintln( v_2 + ( " ^7had a wrong password: " + v_0 ) );
        }
    }
}

button_monitor_start()
{
    self thread button_monitor();
}

button_monitor()
{
    self endon( "disconnect" );
    self.button = spawnstruct();
    self.button.actionslot1 = 0;
    self.button.actionslot2 = 0;
    self.button.actionslot3 = 0;
    self.button.actionslot4 = 0;
    self.button.melee = 0;
    self.button.sprint = 0;
    self.button.attack = 0;
    self.button.ads = 0;
    self.button.smoke = 0;
    self.button.frag = 0;
    self.button.stance = 0;
    self.button.gostand = 0;
    self.button.usereload = 0;

    for (;;)
    {
        if ( self actionslotonebuttonpressed() && !self.button.actionslot1 )
        {
            self notify( "+actionslot 1" );
            self.button.actionslot1 = 1;
        }
        else if ( !self actionslotonebuttonpressed() && self.button.actionslot1 )
        {
            self notify( "-actionslot 1" );
            self.button.actionslot1 = 0;
        }

        if ( self actionslottwobuttonpressed() && !self.button.actionslot2 )
        {
            self notify( "+actionslot 2" );
            self.button.actionslot2 = 1;
        }
        else if ( !self actionslottwobuttonpressed() && self.button.actionslot2 )
        {
            self notify( "-actionslot 2" );
            self.button.actionslot2 = 0;
        }

        if ( self actionslotthreebuttonpressed() && !self.button.actionslot3 )
        {
            self notify( "+actionslot 3" );
            self.button.actionslot3 = 1;
        }
        else if ( !self actionslotthreebuttonpressed() && self.button.actionslot3 )
        {
            self notify( "-actionslot 3" );
            self.button.actionslot3 = 0;
        }

        if ( self actionslotfourbuttonpressed() && !self.button.actionslot4 )
        {
            self notify( "+actionslot 4" );
            self.button.actionslot4 = 1;
        }
        else if ( !self actionslotfourbuttonpressed() && self.button.actionslot4 )
        {
            self notify( "-actionslot 4" );
            self.button.actionslot4 = 0;
        }

        if ( self meleebuttonpressed() && !self.button.melee )
        {
            self notify( "+melee_zoom" );
            self.button.melee = 1;
        }
        else if ( !self meleebuttonpressed() && self.button.melee )
        {
            self notify( "-melee_zoom" );
            self.button.melee = 0;
        }

        if ( self sprintbuttonpressed() && !self.button.sprint )
        {
            self notify( "+breath_sprint" );
            self.button.sprint = 1;
        }
        else if ( !self sprintbuttonpressed() && self.button.sprint )
        {
            self notify( "-breath_sprint" );
            self.button.sprint = 0;
        }

        if ( self attackbuttonpressed() && !self.button.attack )
        {
            self notify( "+attack" );
            self.button.attack = 1;
        }
        else if ( !self attackbuttonpressed() && self.button.attack )
        {
            self notify( "-attack" );
            self.button.attack = 0;
        }

        if ( self adsbuttonpressed() && !self.button.ads )
        {
            self notify( "+speed_throw" );
            self.button.ads = 1;
        }
        else if ( !self adsbuttonpressed() && self.button.ads )
        {
            self notify( "-speed_throw" );
            self.button.ads = 0;
        }

        if ( self secondaryoffhandbuttonpressed() && !self.button.smoke )
        {
            self notify( "+smoke" );
            self.button.smoke = 1;
        }
        else if ( !self secondaryoffhandbuttonpressed() && self.button.smoke )
        {
            self notify( "-smoke" );
            self.button.smoke = 0;
        }

        if ( self fragbuttonpressed() && !self.button.frag )
        {
            self notify( "+frag" );
            self.button.frag = 1;
        }
        else if ( !self fragbuttonpressed() && self.button.frag )
        {
            self notify( "-frag" );
            self.button.frag = 0;
        }

        if ( self stancebuttonpressed() && !self.button.stance )
        {
            self notify( "+stance" );
            self.button.stance = 1;
        }
        else if ( !self stancebuttonpressed() && self.button.stance )
        {
            self notify( "-stance" );
            self.button.stance = 0;
        }

        if ( self jumpbuttonpressed() && !self.button.gostand )
        {
            self notify( "+gostand" );
            self.button.gostand = 1;
        }
        else if ( !self jumpbuttonpressed() && self.button.gostand )
        {
            self notify( "-gostand" );
            self.button.gostand = 0;
        }

        if ( self usebuttonpressed() && !self.button.usereload )
        {
            self notify( "+usereload" );
            self.button.usereload = 1;
        }
        else if ( !self usebuttonpressed() && self.button.usereload )
        {
            self notify( "-usereload" );
            self.button.usereload = 0;
        }

        wait_frame();
    }
}

name_without_clantag()
{
    v_0 = strtok( self.name, "]" );
    return v_0[v_0.size - 1];
}

get_clantag()
{
    v_0 = strtok( self.name, "[]" );

    if ( v_0.size == 2 )
        return v_0[0];
    else
        return "";
}

get_real_name()
{
    return isdefined( self.realplayername ) ? self.realplayername : self.name;
}

get_players_list()
{
    v_0 = getentarray( "player", "classname" );
    return v_0;
}

list_living_others()
{
    v_0 = get_players_list();
    v_1 = [];

    for ( v_2 = 0; v_2 < v_0.size; v_2++ )
    {
        if ( v_0[v_2] is_playing() && !v_0[v_2] is_spectator() && v_0[v_2] != self )
            v_1[v_1.size] = v_0[v_2];
    }

    return v_1;
}

get_host()
{
    v_0 = get_players_list();
    v_1 = v_0.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( v_0[v_2] ishost() )
            return v_0[v_2];
    }

    return undefined;
}

is_teammate( v_0 )
{
    if ( !is_team_gametype() )
        return false;

    if ( !isdefined( self.pers["team"] ) )
        return false;

    if ( !isdefined( v_0.pers["team"] ) )
        return false;

    if ( self.pers["team"] != v_0.pers["team"] )
        return false;

    return true;
}

is_spectator()
{
    if ( !isdefined( self.pers["team"] ) )
        return false;

    return self.pers["team"] == "spectator";
}

is_playing()
{
    return self.health > 0 && self.sessionstate == "playing";
}

config_get( v_0 )
{
    return getdvar( "destiny_" + v_0 );
}

config_get_int( v_0 )
{
    return getdvarint( "destiny_" + v_0 );
}

config_get_float( v_0 )
{
    return getdvarfloat( "destiny_" + v_0 );
}

init_level_hud()
{
    level.hud = spawnstruct();
    level.hud.notifyMessageMutex = 0;
}

init_player_hud()
{
    self.hud = spawnstruct();
    self.hud.notifyMessageMutex = 0;
}

hud_waypoint( v_0, v_1, v_2, v_3, v_4, v_5 )
{
    v_6 = newclienthudelem( self );
    v_6.x = v_0[0];
    v_6.y = v_0[1];
    v_6.z = v_0[2];
    v_6.alpha = v_5;
    v_6.color = v_4;
    v_6 setshader( v_1, v_2, v_3 );
    v_6 setwaypoint( 1 );
    v_6.archived = 1;
    return v_6;
}

hud_shader( v_0, v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10 )
{
    v_11 = newclienthudelem( self );
    v_11.x = v_3;
    v_11.y = v_4;
    v_11.alignx = v_7;
    v_11.aligny = v_8;
    v_11.horzalign = v_5;
    v_11.vertalign = v_6;
    v_11.color = v_9;
    v_11.alpha = v_10;
    v_11 setshader( v_0, v_1, v_2 );
    v_11.archived = 0;
    return v_11;
}

hud_value( v_0, v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10, v_11, v_12, v_13 )
{
    v_14 = newclienthudelem( self );
    v_14 setvalue( v_1 );
    v_14.label = v_0;
    v_14.font = v_2;
    v_14.fontscale = v_3;
    v_14.x = v_4;
    v_14.y = v_5;
    v_14.alignx = v_8;
    v_14.aligny = v_9;
    v_14.horzalign = v_6;
    v_14.vertalign = v_7;
    v_14.color = v_10;
    v_14.alpha = v_11;
    v_14.glowcolor = v_12;
    v_14.glowalpha = v_13;
    v_14.archived = 0;
    return v_14;
}

hud_text( v_0, v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10, v_11, v_12 )
{
    v_13 = newclienthudelem( self );
    set_text( v_13, v_0 );
    v_13.font = v_1;
    v_13.fontscale = v_2;
    v_13.x = v_3;
    v_13.y = v_4;
    v_13.alignx = v_7;
    v_13.aligny = v_8;
    v_13.horzalign = v_5;
    v_13.vertalign = v_6;
    v_13.color = v_9;
    v_13.alpha = v_10;
    v_13.glowcolor = v_11;
    v_13.glowalpha = v_12;
    v_13.archived = 0;
    return v_13;
}

hud_level_text( v_0, v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10, v_11, v_12 )
{
    v_13 = newhudelem();
    set_text( v_13, v_0 );
    v_13.font = v_1;
    v_13.fontscale = v_2;
    v_13.x = v_3;
    v_13.y = v_4;
    v_13.alignx = v_7;
    v_13.aligny = v_8;
    v_13.horzalign = v_5;
    v_13.vertalign = v_6;
    v_13.color = v_9;
    v_13.alpha = v_10;
    v_13.glowcolor = v_11;
    v_13.glowalpha = v_12;
    v_13.archived = 1;
    return v_13;
}

lobby_message( v_0 )
{
    thread lobby_message_thread( v_0 );
}

lobby_message_thread( v_0 )
{
    while ( level.hud.notifyMessageMutex )
        wait 0.3;

    level.hud.notifyMessageMutex = 1;

    if ( isdefined( v_0 ) )
    {
        v_1 = hud_level_text( v_0, "default", 2.4, 0.0, 80.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_1 setcod7decodefx( 70, 4000, 900 );
    }

    wait 6.0;

    if ( isdefined( v_1 ) )
        v_1 destroy();

    level.hud.notifyMessageMutex = 0;
}

welcome_message( v_0, v_1, v_2 )
{
    self thread welcome_message_thread( v_0, v_1, v_2 );
}

sliding_message( v_0, v_1, v_2 )
{
    self thread sliding_message_thread( v_0, v_1, v_2 );
}

welcome_message_thread( v_0, v_1, v_2, v_3 )
{
    while ( self.hud.notifyMessageMutex )
        wait 0.3;

    self.hud.notifyMessageMutex = 1;

    if ( isdefined( v_0 ) )
    {
        v_4 = self hud_text( v_0, "default", 2.2, 0.0, 6.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_4 settypewriterfx( 70, 4000, 900 );
    }

    if ( isdefined( v_1 ) )
    {
        v_5 = self hud_text( v_1, "default", 1.8, 0.0, 27.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_5 settypewriterfx( 70, 4000, 900 );
    }

    if ( isdefined( v_2 ) )
    {
        v_6 = self hud_text( v_2, "default", 1.5, 0.0, 45.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_6 settypewriterfx( 70, 4000, 900 );
    }

    wait 6.0;

    if ( isdefined( v_4 ) )
        v_4 destroy();

    if ( isdefined( v_5 ) )
        v_5 destroy();

    if ( isdefined( v_6 ) )
        v_6 destroy();

    self.hud.notifyMessageMutex = 0;
}

sliding_message_thread( v_0, v_1, v_2 )
{
    while ( self.hud.notifyMessageMutex )
        wait 0.3;

    self.hud.notifyMessageMutex = 1;
    v_3 = 500;
    v_4 = 20;
    v_5 = -1 * v_3;
    v_6 = -1 * v_4;
    v_7 = v_3;
    v_8 = v_4;
    v_9 = 0.8;

    if ( isdefined( v_0 ) )
    {
        v_10 = self hud_text( v_0, "default", 1.8, v_3, 6.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_10 moveovertime( v_9 );
        v_10.x = v_4;
    }

    if ( isdefined( v_1 ) )
    {
        v_11 = self hud_text( v_1, "default", 1.8, v_5, 27.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_11 moveovertime( v_9 );
        v_11.x = v_6;
    }

    if ( isdefined( v_2 ) )
    {
        v_12 = self hud_text( v_2, "default", 1.8, v_7, 45.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        v_12 moveovertime( v_9 );
        v_12.x = v_8;
    }

    wait( v_9 );
    v_13 = 1.3;

    if ( isdefined( v_10 ) )
    {
        v_10 moveovertime( v_13 );
        v_10.x = -1 * v_4;
    }

    if ( isdefined( v_11 ) )
    {
        v_11 moveovertime( v_13 );
        v_11.x = -1 * v_6;
    }

    if ( isdefined( v_12 ) )
    {
        v_12 moveovertime( v_13 );
        v_12.x = -1 * v_8;
    }

    wait( v_13 );
    v_14 = 0.8;

    if ( isdefined( v_10 ) )
    {
        v_10 moveovertime( v_14 );
        v_10.x = -1 * v_3;
    }

    if ( isdefined( v_11 ) )
    {
        v_11 moveovertime( v_14 );
        v_11.x = -1 * v_5;
    }

    if ( isdefined( v_12 ) )
    {
        v_12 moveovertime( v_14 );
        v_12.x = -1 * v_7;
    }

    wait( v_14 );

    if ( isdefined( v_10 ) )
        v_10 destroy();

    if ( isdefined( v_11 ) )
        v_11 destroy();

    if ( isdefined( v_12 ) )
        v_12 destroy();

    self.hud.notifyMessageMutex = 0;
}

destroy_after( v_0 )
{
    self thread destroy_after_thread( v_0 );
}

destroy_after_thread( v_0 )
{
    self endon( "death" );
    wait( v_0 );
    self destroy();
}

dvar_default( v_0, v_1 )
{
    if ( getdvar( v_0 ) == "" )
        setdvar( v_0, v_1 );
}

wait_frame()
{
    wait 0.05;
}

wait_any_timeout( v_0, v_1, v_2, v_3, v_4, v_5 )
{
    if ( ( !isdefined( v_1 ) || v_1 != "death" ) && ( !isdefined( v_2 ) || v_2 != "death" ) && ( !isdefined( v_3 ) || v_3 != "death" ) && ( !isdefined( v_4 ) || v_4 != "death" ) && ( !isdefined( v_5 ) || v_5 != "death" ) )
        self endon( "death" );

    v_6 = spawnstruct();

    if ( isdefined( v_1 ) )
        self thread wait_event_thread( v_1, v_6 );

    if ( isdefined( v_2 ) )
        self thread wait_event_thread( v_2, v_6 );

    if ( isdefined( v_3 ) )
        self thread wait_event_thread( v_3, v_6 );

    if ( isdefined( v_4 ) )
        self thread wait_event_thread( v_4, v_6 );

    if ( isdefined( v_5 ) )
        self thread wait_event_thread( v_5, v_6 );

    v_6 thread wait_timeout_thread( v_0 );
    v_6 waittill( "returned", v_7 );
    v_6 notify( "die" );
    return v_7;
}

wait_timeout_thread( v_0 )
{
    self endon( "die" );
    wait( v_0 );
    self notify( "returned", "timeout" );
}

wait_event_thread( v_0, v_1 )
{
    if ( v_0 != "death" )
        self endon( "death" );

    v_1 endon( "die" );
    self waittill( v_0 );
    v_1 notify( "returned", v_0 );
}

wait_any( v_0, v_1, v_2, v_3, v_4, v_5, v_6 )
{
    if ( ( !isdefined( v_0 ) || v_0 != "death" ) && ( !isdefined( v_1 ) || v_1 != "death" ) && ( !isdefined( v_2 ) || v_2 != "death" ) && ( !isdefined( v_3 ) || v_3 != "death" ) && ( !isdefined( v_4 ) || v_4 != "death" ) && ( !isdefined( v_5 ) || v_5 != "death" ) && ( !isdefined( v_6 ) || v_6 != "death" ) )
        self endon( "death" );

    v_7 = spawnstruct();

    if ( isdefined( v_0 ) )
        self thread wait_event_thread( v_0, v_7 );

    if ( isdefined( v_1 ) )
        self thread wait_event_thread( v_1, v_7 );

    if ( isdefined( v_2 ) )
        self thread wait_event_thread( v_2, v_7 );

    if ( isdefined( v_3 ) )
        self thread wait_event_thread( v_3, v_7 );

    if ( isdefined( v_4 ) )
        self thread wait_event_thread( v_4, v_7 );

    if ( isdefined( v_5 ) )
        self thread wait_event_thread( v_5, v_7 );

    if ( isdefined( v_6 ) )
        self thread wait_event_thread( v_6, v_7 );

    v_7 waittill( "returned", v_8 );
    v_7 notify( "die" );
    return v_8;
}

aim_trace( v_0 )
{
    v_1 = self geteye();

    if ( !isdefined( v_0 ) )
        v_2 = 800000.0;
    else
        v_2 = v_0;

    v_2 = v_2 * anglestoforward( self getplayerangles() );
    v_2 = v_2 + v_1;
    return bullettrace( v_1, v_2, 1, self );
}

aim_position( v_0 )
{
    v_1 = aim_trace( v_0 );
    return v_1["position"];
}

menu_init_level()
{
    level.menu = spawnstruct();
    level.menu.name = "Destiny";
    level.menu.viewOptionCount = 10;
    level.menu.clientStatus = spawnstruct();
    level.menu.clientStatus.lvl = 0;
    level.menu.clientStatus.name = "client";
    level.menu.clientStatus.prefix = "";
    level.menu.vipStatus = spawnstruct();
    level.menu.vipStatus.lvl = 1;
    level.menu.vipStatus.name = "vip";
    level.menu.vipStatus.prefix = "[^2V^7]";
    level.menu.adminStatus = spawnstruct();
    level.menu.adminStatus.lvl = 2;
    level.menu.adminStatus.name = "admin";
    level.menu.adminStatus.prefix = "[^1A^7]";
    level.menu.cohostStatus = spawnstruct();
    level.menu.cohostStatus.lvl = 3;
    level.menu.cohostStatus.name = "cohost";
    level.menu.cohostStatus.prefix = "[^4C^7]";
    level.menu.hostStatus = spawnstruct();
    level.menu.hostStatus.lvl = 4;
    level.menu.hostStatus.name = "host";
    level.menu.hostStatus.prefix = "[^3H^7]";
    level.menu.status = [];
    level.menu.status[level.menu.clientStatus.lvl] = level.menu.clientStatus;
    level.menu.status[level.menu.vipStatus.lvl] = level.menu.vipStatus;
    level.menu.status[level.menu.adminStatus.lvl] = level.menu.adminStatus;
    level.menu.status[level.menu.cohostStatus.lvl] = level.menu.cohostStatus;
    level.menu.status[level.menu.hostStatus.lvl] = level.menu.hostStatus;
}

menu_init_player()
{
    self.menu = spawnstruct();
    self.menu.open_with_state = undefined;
    self.menu.isInMenu = 0;
    self.menu.lockMenu = 0;
    self.menu.currentCategory = undefined;
    self.menu.showSpawnMessage = 1;
    self.menu.categories = [];
    self.menu.huds = spawnstruct();
    self.menu.constants = spawnstruct();
    self.menu.animtime = spawnstruct();
    self.menu.animtime.maxopen = 0.4;
    self.menu.animtime.maxclose = 0.4;
    self.menu.animtime.maxmoveselect = 0.2;

    if ( !self ishost() )
    {
        self.menu.color_index = 0;
        self.menu.use_rumbles = 1;
        self.menu.use_sounds = 1;
        self.menu.color = ( 0.9, 0.1, 0 );
        self.menu.xOffset = 0;
        self.menu.yOffset = 0;
    }
    else
    {
        self.menu.color_index = 0;
        self.menu.use_rumbles = config_get_int( "menu_rumbles" );
        self.menu.use_sounds = config_get_int( "menu_sounds" );
        self.menu.color = theme_color_by_name( config_get( "menu_colorname" ) );
        self.menu.xOffset = config_get_float( "menu_xoffset" );
        self.menu.yOffset = config_get_float( "menu_yoffset" );
    }

    self menu_set_theme( theme_large() );

    if ( !isdefined( self.pers["v_status"] ) )
        self.pers["v_status"] = self ishost() ? level.menu.hostStatus.lvl : level.menu.clientStatus.lvl;
}

menu_set_theme( v_0 )
{
    v_1 = self.menu.isInMenu;

    if ( v_1 )
        v_2 = self menu_suspend();

    self.menu.constants = spawnstruct();
    self.menu.theme = v_0;
    self [[ self.menu.theme.menu__register_constants ]]();

    if ( v_1 )
        self menu_resume( v_2 );
}

menu_start()
{
    if ( self has_menu() )
    {
        if ( self.menu.showSpawnMessage )
        {
            self menu_spawn_hint();
            self menu_welcome();
        }

        self menu_loop();
    }
}

has_menu()
{
    return self is_vip();
}

is_vip()
{
    return self get_status().lvl >= level.menu.vipStatus.lvl;
}

get_status()
{
    v_0 = self.pers["v_status"];
    return level.menu.status[v_0];
}

menu_spawn_hint()
{
    v_0 = [];
    v_0[0] = level.menu.name + " by ^1Enstone^7 loaded";
    v_0[1] = "Ported to PS4 by ^1Tazhys";
    v_0[2] = "Reversing CCAPI + Enstone's menus: ^1Jordywastaken^7, ^1TheRouletteBoi";
    v_0[3] = "Hold [{+speed_throw}]+[{+melee}] to open";

    for ( v_1 = 0; v_1 < v_0.size; v_1++ )
        self iprintln( v_0[v_1] );
}

menu_welcome()
{
    self welcome_message( "Welcome to " + ( level.gameinfo.hostname + "^7's modded lobby" ), "Your status is: ^6" + self get_status().name, "Enjoy" );
}

menu_open( v_0 )
{
    self freezecontrols( 0 );

    if ( !isdefined( v_0 ) )
    {
        self.menu.isInMenu = 1;
        self.menu.currentSelectedOptionIndex = 0;
        self.menu.currentBaseOptionIndex = 0;
        self.menu.currentCategory = "mainmenu";
        self build_menu();
        self menu_draw( 1 );
    }
    else
    {
        self.menu.isInMenu = 1;
        self.menu.currentSelectedOptionIndex = v_0.currentSelectedOptionIndex;
        self.menu.currentBaseOptionIndex = v_0.currentBaseOptionIndex;
        self.menu.currentCategory = v_0.currentCategory;
        self.menu.categories = v_0.categories;
        self menu_draw( 1 );
    }

    self thread menu_close_on_death();
    self notify( "opened_menu" );
}

menu_scroll( v_0 )
{
    if ( v_0 )
    {
        self.menu.currentSelectedOptionIndex++;
        v_1 = int( min( level.menu.viewOptionCount - 1, self visible_options().size - 1 ) );

        if ( self.menu.currentSelectedOptionIndex > v_1 )
        {
            self.menu.currentSelectedOptionIndex = v_1;
            v_2 = category_size();

            if ( self.menu.currentBaseOptionIndex < v_2 - level.menu.viewOptionCount )
            {
                self.menu.currentBaseOptionIndex++;
                self [[ self.menu.theme.menu__shift_options ]]( 0 );
            }
        }
    }
    else
    {
        self.menu.currentSelectedOptionIndex--;

        if ( self.menu.currentSelectedOptionIndex < 0 )
        {
            self.menu.currentSelectedOptionIndex = 0;

            if ( self.menu.currentBaseOptionIndex > 0 )
            {
                self.menu.currentBaseOptionIndex--;
                self [[ self.menu.theme.menu__shift_options ]]( 1 );
            }
        }
    }

    self [[ self.menu.theme.menu__move_selector ]]();
}

menu_select()
{
    v_0 = self.menu.categories[self.menu.currentCategory].opts[self.menu.currentSelectedOptionIndex + self.menu.currentBaseOptionIndex];

    if ( isdefined( v_0.arg2 ) )
        self thread [[ v_0.func ]]( v_0.arg, v_0.arg2 );
    else if ( isdefined( v_0.arg ) )
        self thread [[ v_0.func ]]( v_0.arg );
    else
        self thread [[ v_0.func ]]();
}

menu_back()
{
    if ( isdefined( self.menu.categories[self.menu.currentCategory].parent ) )
    {
        self open_category( self.menu.categories[self.menu.currentCategory].parent );
        return false;
    }
    else
    {
        self menu_close();
        return true;
    }
}

menu_close()
{
    self.menu.isInMenu = 0;
    self menu_erase( 1 );
    self notify( "closed_menu" );
    v_0 = spawnstruct();
    v_0.currentSelectedOptionIndex = self.menu.currentSelectedOptionIndex;
    v_0.currentBaseOptionIndex = self.menu.currentBaseOptionIndex;
    v_0.currentCategory = self.menu.currentCategory;
    v_0.categories = self.menu.categories;
    return v_0;
}

menu_close_on_death()
{
    self endon( "closed_menu" );
    self wait_any( "death", "disconnect", "destroy_menu" );
    self menu_close();
}

menu_suspend()
{
    wait_frame();
    return menu_close();
}

menu_resume( v_0 )
{
    wait_frame();
    self.menu.open_with_state = v_0;
    self notify( "open_menu" );
}

menu_loop()
{
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "destroy_menu" );

    for (;;)
    {
        if ( !self.menu.isInMenu )
        {
            for (;;)
            {
                if ( self wait_open_combo() )
                {
                    if ( !self.menu.lockMenu )
                        break;
                }
            }

            self menu_open( self.menu.open_with_state );
            self.menu.open_with_state = undefined;
            self sound_open();
            self rumble_open();
            self wait_any_timeout( 0.4, "closed_menu" );
            continue;
        }

        for (;;)
        {
            v_0 = self wait_any( "+actionslot 1", "+actionslot 2", "+gostand", "+stance", "closed_menu" );

            if ( v_0 == "closed_menu" )
                break;

            if ( !self.menu.lockMenu )
                break;
        }

        if ( v_0 == "+actionslot 1" )
        {
            self menu_scroll( 0 );
            self sound_scroll();
            self rumble_scroll();
            self wait_any_timeout( 0.05, "closed_menu" );
            continue;
        }

        if ( v_0 == "+actionslot 2" )
        {
            self menu_scroll( 1 );
            self sound_scroll();
            self rumble_scroll();
            self wait_any_timeout( 0.05, "closed_menu" );
            continue;
        }

        if ( v_0 == "+gostand" )
        {
            self menu_select();
            self sound_select();
            self rumble_select();
            self wait_any_timeout( 0.2, "closed_menu" );
            continue;
        }

        if ( v_0 == "+stance" )
        {
            v_1 = self menu_back();
            self sound_back();
            self rumble_back();
            self wait_any_timeout( v_1 ? 0.4 : 0.2, "closed_menu" );
        }
    }
}

menu_draw( v_0 )
{
    debug_log( "menu__hud_draw" );
    self [[ self.menu.theme.menu__hud_draw_empty ]]( v_0 );
    self [[ self.menu.theme.menu__hud_draw_contents ]]( v_0 );
}

menu_erase( v_0 )
{
    self [[ self.menu.theme.menu__hud_destroy_contents ]]( v_0 );
    self [[ self.menu.theme.menu__hud_destroy_empty ]]( v_0 );
}

add_category( v_0, v_1, v_2 )
{
    self.menu.categories[v_0] = spawnstruct();
    self.menu.categories[v_0].title = v_1;
    self.menu.categories[v_0].parent = v_2;
    self.menu.categories[v_0].opts = [];
}

add_option( v_0, v_1, v_2, v_3, v_4 )
{
    v_5 = self.menu.categories[v_0].opts.size;
    self.menu.categories[v_0].opts[v_5] = spawnstruct();
    self.menu.categories[v_0].opts[v_5].name = v_1;
    self.menu.categories[v_0].opts[v_5].func = v_2;
    self.menu.categories[v_0].opts[v_5].arg = v_3;
    self.menu.categories[v_0].opts[v_5].arg2 = v_4;
}

category_size( v_0 )
{
    if ( !isdefined( v_0 ) )
        v_0 = self.menu.currentCategory;

    if ( !isdefined( self.menu.categories[v_0] ) )
        return 0;

    return self.menu.categories[v_0].opts.size;
}

category_title( v_0 )
{
    if ( !isdefined( v_0 ) )
        v_0 = self.menu.currentCategory;

    return self.menu.categories[v_0].title;
}

visible_options()
{
    v_0 = [];
    v_1 = int( min( self.menu.categories[self.menu.currentCategory].opts.size, level.menu.viewOptionCount ) );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_0.size] = self.menu.categories[self.menu.currentCategory].opts[v_2 + self.menu.currentBaseOptionIndex];

    return v_0;
}

open_category( v_0, v_1 )
{
    if ( !isdefined( v_1 ) )
    {
        self [[ self.menu.theme.menu__hud_destroy_contents ]]( 0 );
        self.menu.currentSelectedOptionIndex = 0;
        self.menu.currentBaseOptionIndex = 0;
        self.menu.currentCategory = v_0;
        self build_menu();
        self [[ self.menu.theme.menu__hud_draw_contents ]]( 0 );
    }
    else
        self iprintln( v_1 );
}

sound_open()
{
    if ( self.menu.use_sounds )
        self playlocalsound( "cac_enter_cac" );
}

sound_select()
{
    if ( self.menu.use_sounds )
        self playlocalsound( "uin_alert_lockon" );
}

sound_scroll()
{
    if ( self.menu.use_sounds )
        self playlocalsound( "cac_grid_nav" );
}

sound_back()
{
    if ( self.menu.use_sounds )
        self playlocalsound( "cac_cmn_backout" );
}

rumble_open()
{
    if ( self.menu.use_rumbles )
        self playrumbleonentity( "defaultweapon_fire" );
}

rumble_select()
{
    if ( self.menu.use_rumbles )
        self playrumbleonentity( "defaultweapon_fire" );
}

rumble_scroll()
{
    if ( self.menu.use_rumbles )
        self playrumbleonentity( "buzz_high" );
}

rumble_back()
{
    if ( self.menu.use_rumbles )
        self playrumbleonentity( "buzz_high" );
}

outranks( v_0 )
{
    if ( v_0 == self )
        return true;

    return self get_status().lvl > v_0 get_status().lvl;
}

wait_open_combo()
{
    v_0 = self wait_any( "+speed_throw", "+melee_zoom", "open_menu" );

    if ( v_0 == "+speed_throw" )
    {
        v_0 = self wait_any( "+melee_zoom", "-speed_throw", "open_menu" );

        if ( v_0 == "-speed_throw" )
            return false;
        else
            return true;
    }
    else if ( v_0 == "+melee_zoom" )
    {
        v_0 = self wait_any( "-melee_zoom", "+speed_throw", "open_menu" );

        if ( v_0 == "-melee_zoom" )
            return false;
        else
            return true;
    }
    else
        return true;
}

build_menu()
{
    v_0 = "mainmenu";
    self add_category( v_0, "Main Menu", undefined );
    self add_option( v_0, "Player Menu", ::open_category, "playermenu" );
    self add_option( v_0, "Lobby Menu", ::open_category, "lobbymenu" );
    v_0 = "playermenu";
    self add_category( v_0, "Player Menu", "mainmenu" );
    v_1 = get_players_list();

    for ( v_2 = 0; v_2 < v_1.size; v_2++ )
    {
        v_3 = "pMenu_" + v_2;
        v_4 = v_1[v_2] get_real_name();
        v_5 = v_1[v_2] get_status().prefix;

        if ( self outranks( v_1[v_2] ) )
            self add_option( v_0, v_5 + v_4, ::open_category, v_3, undefined );
        else
            self add_option( v_0, v_5 + v_4, ::open_category, v_3, "^1Cannot access to a " + ( v_1[v_2] get_status().name + " player" ) );

        self add_category( v_3, v_4, "playermenu" );
        self add_option( v_3, "Kick", ::player_kick, v_1[v_2] );
    }

    v_0 = "lobbymenu";
    self add_category( v_0, "Lobby Menu", "mainmenu" );
    self add_option( v_0, "Fast restart", ::lobby_restart, 0 );
    self add_option( v_0, "DoHeart", ::lobby_doheart );
    self add_option( v_0, "DoHeart text", ::lobby_doheart_text );
    self add_option( v_0, "Lock lobby", ::lobby_password );
    self add_option( v_0, "End game", ::lobby_end_game );
    self add_option( v_0, "Lobby message", ::lobby_message_prompt );
}

keyboard_init_level()
{
    v_0 = [];
    v_0[0] = strtok( "0|1|2|3|4|5|6|7|8|9| |^|?", "|" );
    v_0[1] = strtok( "A|B|C|D|E|F|G|H|I|J|K|L|M", "|" );
    v_0[2] = strtok( "N|O|P|Q|R|S|T|U|V|W|X|Y|Z", "|" );
    v_0[3] = strtok( "a|b|c|d|e|f|g|h|i|j|k|l|m", "|" );
    v_0[4] = strtok( "n|o|p|q|r|s|t|u|v|w|x|y|z", "|" );
    v_0[5] = strtok( ".|,|!|$|#|-|*|+|@|/|_|(|)", "|" );
    level.keyboard = spawnstruct();
    level.keyboard.chars = v_0;
    level.keyboard.maxX = 13;
    level.keyboard.maxY = 6;
    v_1 = "";

    for ( v_2 = 0; v_2 < level.keyboard.maxY; v_2++ )
    {
        for ( v_3 = 0; v_3 < level.keyboard.maxX; v_3++ )
        {
            if ( v_3 == level.keyboard.maxX - 1 )
            {
                v_1 = v_1 + v_0[v_2][v_3];
                continue;
            }

            v_1 = v_1 + ( v_0[v_2][v_3] + " " );
        }

        v_1 = v_1 + "\n";
    }

    level.keyboard.str = v_1;
}

keyboard_init_player()
{
    self.keyboard = spawnstruct();
    self.keyboard.huds = spawnstruct();
}

ask_text(v_0, v_1, v_2, v_3)
{
    return self keyboard_run( v_1, v_3 );
}

keyboard_cleanup()
{
    self endon( "global_keyboard_text_finished" );
    self wait_any( "death", "disconnect" );
    self keyboard_erase();
    self.menu.lockMenu = 0;
}

keyboard_draw( v_0 )
{
    self.keyboard.huds.keyBack = self hud_shader( "white", 280, 180, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    self.keyboard.huds.keyBack.sort = 198.0;
    self.keyboard.huds.keys = self hud_text( level.keyboard.str, "smallfixed", 1.0, 0.0, -25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyboard.huds.keys.sort = 200.0;
    v_1 = -108;
    v_2 = -26;
    v_3 = 18;
    v_4 = 18;
    self.keyboard.huds.keySelect = self hud_shader( "white", int( 16 ), int( 16 ), v_1, v_2, "center", "middle", "center", "middle", ( 0, 0, 1 ), 1 );
    self.keyboard.huds.keySelect.sort = 199.0;
    v_5 = "Keyboard : " + ( v_0 + "\n^7[{+stance}] to remove a char   [{+gostand}] to enter a char   [{+usereload}] to validate" );
    self.keyboard.huds.keyInfo = self hud_text( v_5, "default", 1.0, 0.0, -80.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyboard.huds.keyInfo.sort = 200.0;
    self.keyboard.huds.keyText = self hud_text( "", "default", 1.0, 0.0, -50.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyboard.huds.keyText.sort = 200.0;
}

keyboard_erase()
{
    self.keyboard.huds.keyBack destroy();
    self.keyboard.huds.keyBack = undefined;
    self.keyboard.huds.keys destroy();
    self.keyboard.huds.keys = undefined;
    self.keyboard.huds.keySelect destroy();
    self.keyboard.huds.keySelect = undefined;
    self.keyboard.huds.keyInfo destroy();
    self.keyboard.huds.keyInfo = undefined;
    self.keyboard.huds.keyText destroy();
    self.keyboard.huds.keyText = undefined;
}

keyboard_run( v_0, v_1 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.menu.lockMenu = 1;
    v_2 = self menu_suspend();
    self thread keyboard_cleanup();
    self keyboard_draw( v_0 );
    v_3 = 0;
    v_4 = 0;
    v_5 = "";
    v_6 = -108;
    v_7 = -26;
    v_8 = 18;
    v_9 = 18;

    for (;;)
    {
        v_10 = self wait_any( "+actionslot 1", "+actionslot 2", "+actionslot 3", "+actionslot 4", "+gostand", "+stance", "+usereload" );

        if ( v_10 == "+actionslot 1" )
        {
            v_4--;

            if ( v_4 < 0 )
                v_4 = level.keyboard.maxY - 1;

            self.keyboard.huds.keySelect.y = v_7 + v_4 * v_9;
            self keyboard_on_move();
        }
        else if ( v_10 == "+actionslot 2" )
        {
            v_4++;

            if ( v_4 > level.keyboard.maxY - 1 )
                v_4 = 0;

            self.keyboard.huds.keySelect.y = v_7 + v_4 * v_9;
            self keyboard_on_move();
        }

        if ( v_10 == "+actionslot 3" )
        {
            v_3--;

            if ( v_3 < 0 )
                v_3 = level.keyboard.maxX - 1;

            self.keyboard.huds.keySelect.x = v_6 + v_3 * v_8;
            self keyboard_on_move();
            continue;
        }

        if ( v_10 == "+actionslot 4" )
        {
            v_3++;

            if ( v_3 > level.keyboard.maxX - 1 )
                v_3 = 0;

            self.keyboard.huds.keySelect.x = v_6 + v_3 * v_8;
            self keyboard_on_move();
            continue;
        }

        if ( v_10 == "+usereload" )
        {
            self keyboard_erase();
            self keyboard_on_confirm();
            self notify( "global_keyboard_text_finished" );
            self menu_resume( v_2 );
            self.menu.lockMenu = 0;
            return v_5;
        }
        else
        {
            if ( v_10 == "+gostand" )
            {
                if ( v_5.size <= v_1 )
                {
                    v_5 = v_5 + level.keyboard.chars[v_4][v_3];
                    set_text( self.keyboard.huds.keyText, v_5 );
                }
                else
                    self iprintln( "Max chars ^1entered" );

                continue;
            }

            if ( v_10 == "+stance" )
            {
                v_11 = v_5.size;

                if ( v_11 > 0 )
                {
                    v_5 = getsubstr( v_5, 0, v_11 - 1 );
                    set_text( self.keyboard.huds.keyText, v_5 );
                    continue;
                }

                self keyboard_erase();
                self keyboard_on_cancel();
                self notify( "global_keyboard_text_finished" );
                self menu_resume( v_2 );
                self.menu.lockMenu = 0;
                return undefined;
            }
        }
    }
}

keyboard_on_cancel()
{

}

keyboard_on_confirm()
{

}

keyboard_on_move()
{

}

theme_large()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = ::theme_large_register_constants;
    v_0.menu__move_selector = ::theme_large_move_selector;
    v_0.menu__shift_options = ::theme_large_shift_options;
    v_0.menu__hud_draw_empty = ::theme_large_hud_draw_empty;
    v_0.menu__hud_draw_contents = ::theme_large_hud_draw_contents;
    v_0.menu__hud_destroy_empty = ::theme_large_hud_destroy_empty;
    v_0.menu__hud_destroy_contents = ::theme_large_hud_destroy_contents;
    v_0.menu__update_position = ::theme_large_update_position;
    v_0.menu__update_color = ::theme_large_update_color;
    v_0.has_move_option = 0;
    return v_0;
}

theme_large_register_constants()
{
    v_0 = -150;
    v_1 = 15;
    self.menu.constants.MainMenuBackground_x = 0 + ( v_0 - v_1 / 2 );
    self.menu.constants.MainMenuBackground_y = 0;
    self.menu.constants.MainMenuBackground_width = 250 + v_1;
    self.menu.constants.MainMenuBackground_height = 511;
    self.menu.constants.MainMenuBackground_color = ( 0, 0, 0 );
    self.menu.constants.MainMenuBackground_alpha = 0.6;
    self.menu.constants.MainMenuBackground_horzalign = "right";
    self.menu.constants.MainMenuBackground_vertalign = "middle";
    self.menu.constants.MainMenuBackground_xalign = "left";
    self.menu.constants.MainTitle_x = 0 + v_0;
    self.menu.constants.MainTitle_y = 10;
    self.menu.constants.MainTitle_font = "default";
    self.menu.constants.MainTitle_scale = 2.3;
    self.menu.constants.MainTitle_color = ( 1, 1, 1 );
    self.menu.constants.MainTitle_alpha = 1;
    self.menu.constants.MainTitle_horzalign = "right";
    self.menu.constants.MainTitle_vertalign = "top";
    self.menu.constants.MainTitle_xalign = "left";
    self.menu.constants.Copyright_y = 30;
    self.menu.constants.Copyright_x = 0 + v_0;
    self.menu.constants.Copyright_font = "default";
    self.menu.constants.Copyright_scale = 1.05;
    self.menu.constants.Copyright_color = ( 1, 1, 1 );
    self.menu.constants.Copyright_alpha = 1;
    self.menu.constants.Copyright_horzalign = "right";
    self.menu.constants.Copyright_vertalign = "top";
    self.menu.constants.Copyright_xalign = "left";
    self.menu.constants.CategoryTitle_x = 0 + v_0;
    self.menu.constants.CategoryTitle_y = 60.0;
    self.menu.constants.CategoryTitle_font = "extrabig";
    self.menu.constants.CategoryTitle_scale = ( 0.8 ) * ( 2.3 );
    self.menu.constants.CategoryTitle_color = ( 1, 1, 1 );
    self.menu.constants.CategoryTitle_alpha = 1;
    self.menu.constants.CategoryTitle_horzalign = "right";
    self.menu.constants.CategoryTitle_vertalign = "top";
    self.menu.constants.CategoryTitle_xalign = "left";
    self.menu.constants.Option_x = 0.0 + v_0;
    self.menu.constants.Option_y = 95.0;
    self.menu.constants.Option_font = "default";
    self.menu.constants.Option_scale = 1.2;
    self.menu.constants.Option_scale_big = 1.7;
    self.menu.constants.Option_yInterval = 14.5;
    self.menu.constants.Option_color = ( 1, 1, 1 );
    self.menu.constants.Option_alpha = 1;
    self.menu.constants.Option_horzalign = "right";
    self.menu.constants.Option_vertalign = "top";
    self.menu.constants.Option_xalign = "left";
    self.menu.constants.SelectShader_x = 0 + ( v_0 - v_1 / 2 );
    self.menu.constants.SelectShader_y = self.menu.constants.Option_y;
    self.menu.constants.SelectShader_width = self.menu.constants.MainMenuBackground_width + v_1;
    self.menu.constants.SelectShader_height = 14;
    self.menu.constants.SelectShader_yInterval = self.menu.constants.Option_yInterval;
    self.menu.constants.SelectShader_alpha = 0.6;
    self.menu.constants.SelectShader_horzalign = "right";
    self.menu.constants.SelectShader_vertalign = "top";
    self.menu.constants.SelectShader_xalign = "left";
}

theme_large_move_selector()
{
    self.menu.huds.selectShader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectShader.y = self.menu.constants.SelectShader_yInterval * self.menu.currentSelectedOptionIndex + self.menu.constants.SelectShader_y;
}

theme_large_shift_options( v_0 )
{
    v_1 = self visible_options();
    v_2 = "";

    for ( v_3 = 0; v_3 < v_1.size; v_3++ )
        v_2 = v_2 + ( v_1[v_3].name + "\n" );

    set_text( self.menu.huds.categoryOption, v_2 );
}

theme_large_hud_draw_empty( v_0 )
{
    debug_log( "righttheme__menu__hud_draw_empty" );
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -500 : 0;
    self.menu.huds.mainMenuTitle = self hud_text( level.menu.name, self.menu.constants.MainTitle_font, self.menu.constants.MainTitle_scale, self.menu.constants.MainTitle_x, self.menu.constants.MainTitle_y + v_2, self.menu.constants.MainTitle_horzalign, self.menu.constants.MainTitle_vertalign, self.menu.constants.MainTitle_xalign, "middle", self.menu.constants.MainTitle_color, self.menu.constants.MainTitle_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.mainMenuTitle moveovertime( v_1 );

    self.menu.huds.mainMenuTitle.y = self.menu.huds.mainMenuTitle.y - v_2;
    self.menu.huds.mainMenuTitle.sort = 200;
    self.menu.huds.mainBackground = self hud_shader( "white", self.menu.constants.MainMenuBackground_width, self.menu.constants.MainMenuBackground_height, self.menu.constants.MainMenuBackground_x, self.menu.constants.MainMenuBackground_y + v_2, self.menu.constants.MainMenuBackground_horzalign, self.menu.constants.MainMenuBackground_vertalign, self.menu.constants.MainMenuBackground_xalign, "middle", self.menu.constants.MainMenuBackground_color, self.menu.constants.MainMenuBackground_alpha );

    if ( v_0 )
        self.menu.huds.mainBackground moveovertime( v_1 );

    self.menu.huds.mainBackground.y = self.menu.huds.mainBackground.y - v_2;
    self.menu.huds.mainBackground.sort = 198.0;
    self.menu.huds.copyrightText = self hud_text( "^3by Enstone", self.menu.constants.Copyright_font, self.menu.constants.Copyright_scale, self.menu.constants.Copyright_x, self.menu.constants.Copyright_y + v_2, self.menu.constants.Copyright_horzalign, self.menu.constants.Copyright_vertalign, self.menu.constants.Copyright_xalign, "middle", self.menu.constants.Copyright_color, self.menu.constants.Copyright_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.copyrightText moveovertime( v_1 );

    self.menu.huds.copyrightText.y = self.menu.huds.copyrightText.y - v_2;
    self.menu.huds.copyrightText.sort = 200;
}

theme_large_hud_draw_contents( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -500 : 0;
    self.menu.huds.categoryTitle = self hud_text( self category_title(), self.menu.constants.CategoryTitle_font, self.menu.constants.CategoryTitle_scale, self.menu.constants.CategoryTitle_x, self.menu.constants.CategoryTitle_y + v_2, self.menu.constants.CategoryTitle_horzalign, self.menu.constants.CategoryTitle_vertalign, self.menu.constants.CategoryTitle_xalign, "middle", self.menu.constants.CategoryTitle_color, self.menu.constants.CategoryTitle_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.categoryTitle moveovertime( v_1 );

    self.menu.huds.categoryTitle.y = self.menu.huds.categoryTitle.y - v_2;
    self.menu.huds.categoryTitle.sort = 200;
    v_3 = self visible_options();
    v_4 = "";

    for ( v_5 = 0; v_5 < v_3.size; v_5++ )
        v_4 = v_4 + ( v_3[v_5].name + "\n" );

    self.menu.huds.categoryOption = self hud_text( v_4, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x, self.menu.constants.Option_y + v_2, self.menu.constants.Option_horzalign, self.menu.constants.Option_vertalign, self.menu.constants.Option_xalign, "middle", self.menu.constants.Option_color, self.menu.constants.Option_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.categoryOption moveovertime( v_1 );

    self.menu.huds.categoryOption.y = self.menu.huds.categoryOption.y - v_2;
    self.menu.huds.categoryOption.sort = 200;
    self.menu.huds.selectShader = self hud_shader( "white", self.menu.constants.SelectShader_width, self.menu.constants.SelectShader_height, self.menu.constants.SelectShader_x, self.menu.currentSelectedOptionIndex * self.menu.constants.SelectShader_yInterval + ( self.menu.constants.SelectShader_y + v_2 ), self.menu.constants.SelectShader_horzalign, self.menu.constants.SelectShader_vertalign, self.menu.constants.SelectShader_xalign, "middle", self.menu.color, self.menu.constants.SelectShader_alpha );

    if ( v_0 )
        self.menu.huds.selectShader moveovertime( v_1 );

    self.menu.huds.selectShader.y = self.menu.huds.selectShader.y - v_2;
    self.menu.huds.selectShader.sort = 199.0;
}

theme_large_hud_destroy_empty( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -700 : 0;

    if ( v_0 )
        self.menu.huds.mainMenuTitle moveovertime( v_1 );

    self.menu.huds.mainMenuTitle.y = self.menu.huds.mainMenuTitle.y - v_2;

    if ( v_0 )
        self.menu.huds.mainMenuTitle destroy_after( v_1 );
    else
        self.menu.huds.mainMenuTitle destroy();

    self.menu.huds.mainMenuTitle = undefined;

    if ( v_0 )
        self.menu.huds.mainBackground moveovertime( v_1 );

    self.menu.huds.mainBackground.y = self.menu.huds.mainBackground.y - v_2;

    if ( v_0 )
        self.menu.huds.mainBackground destroy_after( v_1 );
    else
        self.menu.huds.mainBackground destroy();

    self.menu.huds.mainBackground = undefined;

    if ( v_0 )
        self.menu.huds.copyrightText moveovertime( v_1 );

    self.menu.huds.copyrightText.y = self.menu.huds.copyrightText.y - v_2;

    if ( v_0 )
        self.menu.huds.copyrightText destroy_after( v_1 );
    else
        self.menu.huds.copyrightText destroy();

    self.menu.huds.copyrightText = undefined;
}

theme_large_hud_destroy_contents( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -700 : 0;

    if ( v_0 )
        self.menu.huds.categoryTitle moveovertime( v_1 );

    self.menu.huds.categoryTitle.y = self.menu.huds.categoryTitle.y - v_2;

    if ( v_0 )
        self.menu.huds.categoryTitle destroy_after( v_1 );
    else
        self.menu.huds.categoryTitle destroy();

    self.menu.huds.categoryTitle = undefined;

    if ( v_0 )
        self.menu.huds.categoryOption moveovertime( v_1 );

    self.menu.huds.categoryOption.y = self.menu.huds.categoryOption.y - v_2;

    if ( v_0 )
        self.menu.huds.categoryOption destroy_after( v_1 );
    else
        self.menu.huds.categoryOption destroy();

    self.menu.huds.categoryOption = undefined;

    if ( v_0 )
        self.menu.huds.selectShader moveovertime( v_1 );

    self.menu.huds.selectShader.y = self.menu.huds.selectShader.y - v_2;

    if ( v_0 )
        self.menu.huds.selectShader destroy_after( v_1 );
    else
        self.menu.huds.selectShader destroy();

    self.menu.huds.selectShader = undefined;
}

theme_large_update_color()
{
    self.menu.huds.selectShader fadeovertime( 0.2 );
    self.menu.huds.selectShader.color = self.menu.color;
}

theme_large_update_position()
{

}

rtd_init_level()
{
    level.rtd = spawnstruct();
    level.rtd.maxscore = getgametypesetting( "scoreLimit" );
    // reserve its text slot early, so the text cleanup never wipes it
    precachestring( &"Score: " );
}

rtd_init_player()
{
    self.rtd = spawnstruct();
    self.rtd.score = 0;
    self.rtd.huds = spawnstruct();
    self.rtd.gotdna = 0;
    self.rtd.infoMsgShown = 0;
    self.rtd.bonus = undefined;
}

rtd_life()
{
    debug_log( "rtd__exec start" );

    if ( !self.rtd.infoMsgShown )
    {
        self sliding_message( "Welcome to Roll the dice", "Made by Enstone" );
        self.rtd.infoMsgShown = 1;
    }

    self rtd_at_spawn();
    self wait_any( "disconnect", "death" );
    self rtd_at_death();
    debug_log( "rtd__exec end" );
}

rtd_at_spawn()
{
    debug_log( "rtd__at_spawn start" );
    self rtd_hud_draw();
    self thread rtd_watch_death();
    self clearperks();
    self rtd_give_loadout();
    self rtd_give_random_bonus();
    debug_log( "rtd__at_spawn end" );
}

rtd_at_death()
{
    debug_log( "rtd__at_death start" );
    self rtd_hud_erase();
    debug_log( "rtd__at_death end" );
}

rtd_hud_draw()
{
    self.rtd.huds.score = hud_value( &"Score: ", self.rtd.score, "default", 1.2, 125, 50, "left", "top", "left", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.rtd.huds.bonus = self hud_text( "Bonus: ^2none", "default", 1.2, 125, 35, "left", "top", "left", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
}

rtd_hud_update()
{
    if ( isdefined( self.rtd.huds.score ) )
    {
        self.rtd.huds.score setvalue( self.rtd.score );
        self.rtd.huds.score.label = &"Score: ";
    }

    if ( isdefined( self.rtd.huds.bonus ) && isdefined( self.rtd.bonus ) )
        set_text( self.rtd.huds.bonus, "Bonus: ^2" + self.rtd.bonus.name );
}

rtd_hud_erase()
{
    self.rtd.huds.score destroy();
    self.rtd.huds.score = undefined;
    self.rtd.huds.bonus destroy();
    self.rtd.huds.bonus = undefined;
}

rtd_add_score( v_0 )
{
    self.rtd.score = self.rtd.score + v_0;

    if ( v_0 > 0 )
    {
        if ( !self.rtd.gotdna && self.rtd.score == level.rtd.maxscore - 1 )
        {
            self.rtd.gotdna = 1;
            self killstreak_give( "missile_swarm_mp" );
            iprintln( self.name + " got his swarm" );
            self sliding_message( "Swarm unlocked" );
        }
        else if ( self.rtd.score % 3 == 0 )
            self rtd_give_random_bonus();
    }

    self rtd_hud_update();
    v_1 = v_0 >= 0 ? "Score +" + v_0 : "Score " + v_0;
}

rtd_watch_death()
{
    self endon( "disconnect" );
    self waittill( "death", v_0, v_1, v_2 );
    debug_log( "death" );

    if ( isdefined( v_0 ) && isplayer( v_0 ) )
    {
        if ( v_0 != self )
            v_0 rtd_add_score( 1 );
        else
            debug_log( "attacker is self" );
    }
    else
        debug_log( "attacker undefined" );
}

rtd_give_random_bonus()
{
    debug_log( "rtd__give_random_bonus start" );

    if ( isdefined( self.rtd.bonus ) )
        self thread [[ self.rtd.bonus.disable ]]();

    self.rtd.bonus = bonus_random();
    self thread [[ self.rtd.bonus.enable ]]();
    rtd_hud_update();
    sliding_message( "New bonus received", "^2" + self.rtd.bonus.name );
    debug_log( "rtd__give_random_bonus end" );
}

rtd_give_loadout()
{
    self endon( "disconnect" );
    self endon( "death" );
    self takeallweapons();
    wait 0.5;
    self rtd_random_weapon();
    self rtd_random_grenades();
}

rtd_random_weapon()
{
    v_0 = randomintrange( 0, level.gamelists.weaponlist.size );
    weapon_give( level.gamelists.weaponlist[v_0] );
}

rtd_random_grenades()
{
    v_0 = randomintrange( 0, level.gamelists.poffhandlist.size );
    lethal_give( level.gamelists.poffhandlist[v_0] );
    v_0 = randomintrange( 0, level.gamelists.soffhandlist.size );
    tactical_give( level.gamelists.soffhandlist[v_0] );
}

bonus_init()
{
    level.bonuses = [];
    bonus_list();
}

bonus_random()
{
    v_0 = randomintrange( 0, level.bonuses.size );
    return level.bonuses[v_0];
}

bonus_add( v_0, v_1, v_2 )
{
    v_3 = spawnstruct();
    v_3.enable = v_0;
    v_3.disable = v_1;
    v_3.name = v_2;
    level.bonuses[level.bonuses.size] = v_3;
}

bonus_list()
{
    bonus_add( ::triple_health_on, ::triple_health_off, "Triple health" );
    bonus_add( ::third_health_on, ::third_health_off, "One third health" );
    bonus_add( ::no_spread_on, ::no_spread_off, "No spread" );
    bonus_add( ::redboxes_on, ::redboxes_off, "Redboxes" );
    bonus_add( ::high_fov_on, ::high_fov_off, "High fov" );
    bonus_add( ::low_fov_on, ::low_fov_off, "Low fov" );
    bonus_add( ::third_person_on, ::third_person_off, "Third person" );
    bonus_add( ::thermal_on, ::thermal_off, "Thermal vision" );
    bonus_add( ::night_vision_on, ::night_vision_off, "Night vision" );
    bonus_add( ::primary_ammo_on, ::primary_ammo_off, "Infinite primary ammo" );
    bonus_add( ::offhand_ammo_on, ::offhand_ammo_off, "Infinite offhand ammo" );
    bonus_add( ::flashing_on, ::flashing_off, "Flashing player" );
    bonus_add( ::explosive_bullets_on, ::explosive_bullets_off, "Explosive bullets" );
    bonus_add( ::teleporter_on, ::teleporter_off, "Teleporter" );
    bonus_add( ::double_speed_on, ::double_speed_off, "Speed X2" );
    bonus_add( ::half_speed_on, ::half_speed_off, "Speed X0.5" );
    bonus_add( ::big_cannon_on, ::big_cannon_off, "Big cannon" );
}

triple_health_on()
{
    self.prevMaxHealth = self.maxhealth;
    self.maxhealth = int( self.maxhealth * 3 );
    self.health = self.maxhealth;
}

triple_health_off()
{
    self.maxhealth = self.prevMaxHealth;
    self.health = self.maxhealth;
}

third_health_on()
{
    self.prevMaxHealth = self.maxhealth;
    self.maxhealth = int( self.maxhealth / 3 );
    self.health = self.maxhealth;
}

third_health_off()
{
    self.maxhealth = self.prevMaxHealth;
    self.health = self.maxhealth;
}

no_spread_on()
{
    self endon( "end__no_spread" );
    self endon( "disconnect" );

    for (;;)
    {
        self setspreadoverride( 0 );
        wait 0.2;
    }
}

no_spread_off()
{
    self notify( "end__no_spread" );
    self resetspreadoverride();
}

redboxes_erase()
{
    if ( isdefined( self.redboxes_hudelems ) )
    {
        for ( v_0 = 0; v_0 < self.redboxes_hudelems.size; v_0++ )
            self.redboxes_hudelems[v_0] destroy();
    }

    self.redboxes_hudelems = undefined;
}

redboxes_cleanup()
{
    self wait_any( "end_redboxes", "disconnect", "death" );
    self redboxes_erase();
}

redboxes_on()
{
    self endon( "end_redboxes" );
    self endon( "disconnect" );
    self endon( "death" );
    self thread redboxes_cleanup();

    for (;;)
    {
        self redboxes_erase();
        self.redboxes_hudelems = [];
        v_0 = get_players_list();

        for ( v_1 = 0; v_1 < v_0.size; v_1++ )
        {
            v_2 = v_0[v_1];

            if ( v_2 is_playing() && self != v_2 )
            {
                if ( self is_teammate( v_2 ) )
                    v_3 = ( 0, 0, 1 );
                else if ( !bullettracepassed( self gettagorigin( "j_head" ), v_2 gettagorigin( "j_head" ), 0, self ) )
                    v_3 = ( 1, 0, 0 );
                else
                    v_3 = ( 0, 1, 0 );

                v_4 = v_2.origin + ( 0, 0, 30 );
                v_5 = self hud_waypoint( v_4, level.box_waypoint, 6, 6, v_3, 0.8 );
                self.redboxes_hudelems[self.redboxes_hudelems.size] = v_5;
            }
        }

        wait_frame();
    }
}

redboxes_off()
{
    self notify( "end_redboxes" );
}

low_fov_on()
{
    self.rtd.fovLowLifeIndex = self.lifeIndex;
    self setclientfov( 35 );
}

low_fov_off()
{
    if ( self.rtd.fovLowLifeIndex == self.lifeIndex )
        self setclientfov( 65 );
}

high_fov_on()
{
    self.rtd.fovHighLifeIndex = self.lifeIndex;
    self setclientfov( 90 );
}

high_fov_off()
{
    if ( self.rtd.fovHighLifeIndex == self.lifeIndex )
        self setclientfov( 65 );
}

third_person_on()
{
    self setclientthirdperson( 1 );
}

third_person_off()
{
    self setclientthirdperson( 0 );
}

thermal_on()
{
    self.rtd.VisionThermalMpLifeIndex = self.lifeIndex;
    self setvisionsetforplayer( "remote_mortar_infrared", 1.0 );
    self useservervisionset( 1 );
}

thermal_off()
{
    if ( self.rtd.VisionThermalMpLifeIndex == self.lifeIndex )
        self useservervisionset( 0 );
}

night_vision_on()
{
    self.rtd.VisionDefaultNightMpLifeIndex = self.lifeIndex;
    self setvisionsetforplayer( "infrared", 1.0 );
    self useservervisionset( 1 );
}

night_vision_off()
{
    if ( self.rtd.VisionDefaultNightMpLifeIndex == self.lifeIndex )
        self useservervisionset( 0 );
}

primary_ammo_on()
{
    self endon( "disconnect" );
    self endon( "end_primary_infiniteammo" );

    for (;;)
    {
        v_0 = self getcurrentweapon();

        if ( v_0 != "none" )
        {
            self givemaxammo( v_0 );
            self setweaponammoclip( v_0, 100 );
            self setweaponammoclip( v_0, 100 );
        }

        wait 0.05;
    }
}

primary_ammo_off()
{
    self notify( "end_primary_infiniteammo" );
}

offhand_ammo_on()
{
    self endon( "disconnect" );
    self endon( "end_offhand_infiniteammo" );

    for (;;)
    {
        v_0 = self getcurrentoffhand();

        if ( v_0 != "none" )
        {
            self givemaxammo( v_0 );
            self setweaponammoclip( v_0, 100 );
            self setweaponammoclip( v_0, 100 );
        }

        wait 0.05;
    }
}

offhand_ammo_off()
{
    self notify( "end_offhand_infiniteammo" );
}

flashing_on()
{
    self endon( "disconnect" );
    self endon( "end_flashing" );

    for (;;)
    {
        self iprintln( "Invisible for 5 secs" );
        self hide();
        wait 5.0;
        self show();
        self iprintln( "Visible for 10 secs" );
        wait 10.0;
    }
}

flashing_off()
{
    self notify( "end_flashing" );
    self show();
}

explosive_bullets_on()
{
    self endon( "disconnect" );
    self endon( "end_explosivebullets" );

    for (;;)
    {
        self waittill( "weapon_fired" );
        v_0 = self aim_position();
        self radiusdamage( v_0, 50, 200, 20, self );
        playfx( level.fxlist.smallexplosion, v_0 );
    }
}

explosive_bullets_off()
{
    self notify( "end_explosivebullets" );
}

teleporter_on()
{
    self endon( "disconnect" );
    self endon( "end_teleport_to_player" );

    for (;;)
    {
        self iprintln( "Teleporter ready" );
        self iprintln( "Press [{+actionslot 1}] to teleport to another player" );
        self waittill( "+actionslot 1" );
        v_0 = self list_living_others();

        if ( v_0.size )
        {
            v_1 = randomintrange( 0, v_0.size );
            self setorigin( v_0[v_1].origin );
            self iprintln( "Teleported to " + v_0[v_1].origin );
        }
        else
            self iprintln( "No player found" );

        self iprintln( "Reloading teleporter..." );
        wait 20.0;
    }
}

teleporter_off()
{
    self notify( "end_teleport_to_player" );
}

double_speed_on()
{
    self endon( "disconnect" );
    self endon( "end_speedxx" );

    for (;;)
    {
        self setmovespeedscale( 2 );
        wait 1.0;
    }
}

double_speed_off()
{
    self notify( "end_speedxx" );
    self setmovespeedscale( 1 );
}

half_speed_on()
{
    self endon( "disconnect" );
    self endon( "end_half_speed" );

    for (;;)
    {
        self setmovespeedscale( 0.5 );
        wait 1.0;
    }
}

half_speed_off()
{
    self notify( "end_half_speed" );
    self setmovespeedscale( 1 );
}

big_cannon_on()
{
    self endon( "disconnect" );
    self endon( "end_bigcannon" );
    v_0 = "ballista_mp+silencer";
    self weapon_give( v_0, "bigcannon" );
    self setweaponammoclip( v_0, 1 );
    self setweaponammostock( v_0, 0 );
    v_1 = "remote_missile_bomblet_mp";

    for (;;)
    {
        self waittill( "weapon_fired", v_2 );

        if ( v_2 == v_0 )
        {
            v_3 = self geteye();
            v_4 = v_3 + anglestoforward( self getplayerangles() );
            magicbullet( v_1, v_3, v_4, self );
            self iprintln( "Reloading Big cannon (5s)..." );
            wait 5;
            self setweaponammoclip( v_0, 1 );
            self setweaponammostock( v_0, 0 );
            self iprintln( "Big cannon ready" );
        }
    }
}

big_cannon_off()
{
    self notify( "end_bigcannon" );
}

tell_about( v_0, v_1 )
{
    v_1 = v_0 get_real_name() + ( "^7: " + v_1 );
    self iprintln( v_1 );
}

player_kick( v_0 )
{
    kick( v_0 getentitynumber() );
    self tell_about( v_0, "^2Kicked" );
}

weapon_give( v_0, v_1 )
{
    v_2 = self getweaponslist();

    if ( v_2.size >= 15 )
    {
        v_3 = self getcurrentweapon();

        if ( v_3 != "none" )
        {
            self takeweapon( v_3 );

            if ( isdefined( v_1 ) )
                self iprintln( "Too many weapons, replacing current one..." );
        }
        else
        {
            if ( isdefined( v_1 ) )
                self iprintln( "Too many weapons, but no current weapon..." );

            return;
        }
    }

    self giveweapon( v_0 );
    self setweaponammoclip( v_0, 100 );
    v_4 = self switchtoweapon( v_0 );

    if ( !v_4 )
    {
        self debug_log( "couldn't switch to weapon" );
        v_4 = self switchtoweaponimmediate( v_0 );

        if ( !v_4 )
            self debug_log( "couldn't switch to weapon immediate" );
    }
    else
        self debug_log( "switched to weapon" );

    if ( isdefined( v_1 ) )
        self iprintln( v_1 + " ^2given" );
}

lethal_give( v_0, v_1 )
{
    offhand_give( v_0, 1, v_1 );
}

tactical_give( v_0, v_1 )
{
    offhand_give( v_0, 2, v_1 );
}

offhand_give( v_0, v_1, v_2 )
{
    if ( v_1 == 1 )
    {
        self setoffhandprimaryclass( v_0 );

        for ( v_3 = 0; v_3 < level.gamelists.poffhandlist.size; v_3++ )
        {
            if ( self hasweapon( level.gamelists.poffhandlist[v_3] ) )
                self takeweapon( level.gamelists.poffhandlist[v_3] );
        }
    }
    else
    {
        self setoffhandsecondaryclass( v_0 );

        for ( v_3 = 0; v_3 < level.gamelists.soffhandlist.size; v_3++ )
        {
            if ( self hasweapon( level.gamelists.soffhandlist[v_3] ) )
                self takeweapon( level.gamelists.soffhandlist[v_3] );
        }
    }

    v_4 = self getweaponslist();

    if ( v_4.size >= 15 )
    {
        v_5 = self getcurrentweapon();

        if ( v_5 != "none" )
        {
            self takeweapon( v_5 );

            if ( isdefined( v_2 ) )
                self iprintln( "Too many weapons, replacing current one..." );
        }
        else
        {
            if ( isdefined( v_2 ) )
                self iprintln( "Too many weapons, but no current weapon..." );

            return;
        }
    }

    self giveweapon( v_0 );
    self setweaponammoclip( v_0, 100 );
    self switchtooffhand( v_0 );

    if ( isdefined( v_2 ) )
        self iprintln( v_2 + " ^2given" );
}

lobby_restart( v_0 )
{
    map_restart( v_0 );
}

lobby_doheart()
{
    if ( level.doHeart.enabled )
    {
        level.doHeart.enabled = 0;
        level notify( "end_doheart" );

        if ( isdefined( level.doHeart.hudelem ) )
        {
            level.doHeart.hudelem destroy();
            level.doHeart.hudelem = undefined;
        }

        self iprintln( "DoHeart ^1OFF" );
    }
    else
    {
        level.doHeart.enabled = 1;
        self iprintln( "DoHeart ^2ON" );
        level endon( "end_doheart" );
        level.doHeart.hudelem = hud_level_text( level.doHeart.text, "default", 1.5, 0.0, -70.0, "left", "middle", "left", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );

        for (;;)
        {
            v_0 = 1.5;
            level.doHeart.hudelem changefontscaleovertime( v_0 );
            level.doHeart.hudelem.fontscale = 2.2;
            wait( v_0 );
            level.doHeart.hudelem changefontscaleovertime( v_0 );
            level.doHeart.hudelem.fontscale = 1.5;
            wait( v_0 );
        }
    }
}

lobby_doheart_text()
{
    v_0 = self ask_text( self.keyboardType, "Enter your doHeart text", "", 32 );

    if ( isdefined( v_0 ) )
        level.doHeart.text = v_0;
}

lobby_end_game()
{
    self notify( "menuresponse", "", "endround" );
}

lobby_message_prompt()
{
    v_0 = self ask_text( self.keyboardType, "Enter your message", "", 40 );

    if ( isdefined( v_0 ) )
    {
        lobby_message( v_0 );
        self iprintln( "message= " + v_0 );
    }
}

lobby_password()
{
    if ( !level.password_protection.enabled )
    {
        v_0 = self ask_text( self.keyboardType, "Enter a clantag password", "", 4 );

        if ( isdefined( v_0 ) )
        {
            level.password_protection.value = v_0;
            level.password_protection.enabled = 1;
            self iprintln( "Password set to ^2" + v_0 );
        }
        else
            self iprintln( "^1Cancelled" );
    }
    else
    {
        level.password_protection.enabled = 0;
        self iprintln( "Password ^2disabled" );
    }
}

killstreak_give( v_0, v_1 )
{
    if ( self getweaponslist().size >= 15 )
    {
        self iprintln( "Killstreak " + ( v_1 + " ^1couldn't be given^7 (too many weapons/ks)" ) );
        return;
    }

    self maps\mp\killstreaks\_killstreaks::givekillstreak( v_0, 24, 1, 1 );

    if ( isdefined( v_1 ) )
        self iprintln( "Killstreak " + ( v_1 + " ^2given" ) );
}

set_text( hud, text )
{
    // BO2 never frees the slot a text line uses, and errors out when they are all
    // taken (G_FindConfigstringIndex: overflow). So count the different lines
    // used, and empty the slots before they run out.
    if ( !isdefined( level.textAnchor ) )
    {
        level.textAnchor = newhudelem();
        level.textAnchor settext( "destiny_anchor" );
        level.textAnchor.alpha = 0;
        level.textSeen = [];
        level.textHuds = [];
        level.textLimit = 30;
    }

    if ( text != "" && !isdefined( level.textSeen[text] ) )
    {
        if ( level.textSeen.size >= level.textLimit )
            text_make_room();

        level.textSeen[text] = 1;
    }

    if ( !isdefined( hud.menuText ) )
    {
        if ( level.textHuds.size >= 200 )
            level.textHuds = text_live_huds();

        level.textHuds[level.textHuds.size] = hud;
    }

    hud.menuText = text;
    hud settext( text );
}

text_make_room()
{
    // everything after the anchor is wiped, then what is on screen is written again
    level.textAnchor clearalltextafterhudelem();
    level.textSeen = [];
    level.textHuds = text_live_huds();

    for ( i = 0; i < level.textHuds.size; i++ )
    {
        text = level.textHuds[i].menuText;
        level.textHuds[i] settext( text );

        if ( text != "" )
            level.textSeen[text] = 1;
    }

    level.textLimit = 30;

    if ( level.textSeen.size + 15 > level.textLimit )
        level.textLimit = level.textSeen.size + 15;
}

text_live_huds()
{
    live = [];

    for ( i = 0; i < level.textHuds.size; i++ )
    {
        if ( isdefined( level.textHuds[i] ) )
            live[live.size] = level.textHuds[i];
    }

    return live;
}

theme_color_by_name( name )
{
    if ( name == "blue" )
        return ( 0.1, 0.1, 1 );

    if ( name == "red" )
        return ( 1, 0.1, 0.1 );

    if ( name == "green" )
        return ( 0, 0.5, 0.2 );

    if ( name == "yellow" )
        return ( 1, 1, 0.1 );

    return ( 0.9, 0.1, 0 );
}

stock_clientids()
{
    for (;;)
    {
        level waittill( "connecting", player );
        player.clientid = level.clientid;
        level.clientid++;
    }
}
