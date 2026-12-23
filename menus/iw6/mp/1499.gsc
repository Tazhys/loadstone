// Eternity by Enstone - Ghosts multiplayer - PS4 port
// Decompiled from Enstone's PS3 file. Changed only where it needed his PS3 plugin.
// Loadstone:  /data/Loadstone/iw6/mp/1499.gsc
// It stands in for the stock maps/mp/gametypes/_playercards script.
// Open: hold L2 (aim) + press R3    Up/down: D-pad   Pages: D-pad left/right
// Select: X    Back/close: Circle
//
// Credits:
//   Enstone                         the original menu
//   Tazhys                          porting the menu and GSC to PS4
//   Jordywastaken, TheRouletteBoi   reversing CCAPI

init()
{
    // what the stock _playercards script does: the game expects it
    level thread stock_playercards();
    setdvar_defaults();
    init_level();

    if ( get_menu_mode() == "menu" )
        thread on_player_connect();
}

on_player_connect()
{
    for (;;)
    {
        level waittill( "connected", var_0 );
        var_0 thread on_player_spawned();
        var_0 thread on_player_death();
        var_0 thread lobby_physics_watch();
    }
}

on_player_spawned()
{
    self endon( "disconnect" );
    self init_player();

    for (;;)
    {
        self waittill( "spawned_player" );
        self thread unk_7();
    }
}

on_player_death()
{
    self endon( "disconnect" );

    for (;;)
    {
        self waittill( "death" );
        self thread button_monitor_start();
    }
}

remove_death_barriers()
{
    var_0 = getentarray( "trigger_hurt", "classname" );
    var_1 = var_0.size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        var_0[var_2].origin = ( 0, 0, 40000 );
}

init_level()
{
    remove_death_barriers();
    level.x = [];
    level.x["nofalldamage"] = 0;
    level.x["damage"] = level.callbackplayerdamage;
    level.callbackplayerdamage = ::damage_filter;
    level.x["map"] = getdvar( "mapname" );
    level.x["gametype"] = getdvar( "g_gametype" );
    level.x["PI"] = 3.141592;
    level.x["timescale"] = 1.0;
    level.x["pageItemCount"] = 10;
    level.x["forcehost"] = 0;
    level.x["ks"] = strtok( "uplink|ims|guard_dog|sentry|drone_hive|helicopter|ball_drone_backup|vanguard|airdrop_juggernaut_maniac|airdrop_juggernaut|heli_pilot|odin_assault|uplink_support|deployable_ammo|deployable_vest|aa_launcher|ball_drone_radar|recon_agent|jammer|air_superiority|heli_sniper|airdrop_juggernaut_recon|odin_support|airdrop_assault|airdrop_support|nuke", "|" );
    level.x["ksnames"] = strtok( "Radar assault|IMS|Dog|Sentry gun|Trinity rockets|Helicopter|Vulture|Gryphon|Jugg maniac|Jugg|Helo Pilot|Odin assault|Radar support|Deployable ammo|Deployable vest|MAAWS|Night Owl|Support Squadmate|Jammer|Air superiority|Heli sniper|Jugg support|Odin assault|Airdrop assault|Airdrop support|KEM", "|" );
    level.x["weaponlist"] = strtok( "iw6_ak12_mp|iw6_ameli_mp|iw6_arx160_mp|iw6_bren_mp|iw6_cbjms_mp|iw6_fads_mp|iw6_fp6_mp|iw6_g28_mp|iw6_gm6_mp|iw6_honeybadger_mp|iw6_imbel_mp|iw6_k7_mp|iw6_kac_mp|iw6_kriss_mp|iw6_l115a3_mp|iw6_lsat_mp|iw6_m9a1_mp|iw6_m27_mp|iw6_maaws_mp|iw6_magnum_mp|iw6_maul_mp|iw6_microtar_mp|iw6_minigun_mp|iw6_mk14_mp|iw6_mk32_mp|iw6_mp443_mp|iw6_msbs_mp|iw6_mts255_mp|iw6_p226_mp|iw6_panzerfaust3_mp|iw6_pdw_mp|iw6_pp19_mp|iw6_r5rgp_mp|iw6_rgm_mp|iw6_sc2010_mp|iw6_svu_mp|iw6_usr_mp|iw6_uts15_mp|iw6_vepr_mp|iw6_vks_mp", "|" );
    level.x["perks"] = strtok( "specialty_bulletaccuracy|specialty_fastreload|specialty_rof|specialty_holdbreath|specialty_longersprint|specialty_detectexplosive|specialty_exposeenemy|specialty_extraammo|specialty_twoprimaries|specialty_armorvest|specialty_fraggrenade|specialty_specialgrenade|specialty_extendedmags|specialty_lightweight|specialty_marathon|specialty_quickdraw|specialty_improvedholdbreath|specialty_fastsprintrecovery|specialty_extendedmelee|specialty_fastoffhand|specialty_stalker|specialty_holdbreathwhileads|specialty_longerrange|specialty_fastermelee|specialty_reducedsway|specialty_gpsjammer|specialty_bulletpenetration|specialty_grenadepulldeath|specialty_pistoldeath|specialty_quieter|specialty_parabolic|specialty_bulletdamage|specialty_sprintreload|specialty_notused|specialty_explosivebullets|specialty_scavenger|specialty_coldblooded|specialty_blindeye|specialty_noplayertarget|specialty_heartbreaker|specialty_selectivehearing|specialty_fastsnipe|specialty_spygame|specialty_automantle|specialty_quickswap|specialty_lowprofile|specialty_empimmune|specialty_throwback|specialty_radarblip|specialty_radararrow|specialty_radarjuggernaut|specialty_silentkill|specialty_noscopeoutline", "|" );
    level.x["tags"] = strtok( "j_head;pelvis;j_neck;j_shoulder_le;j_shoulder_ri;j_elbow_le;j_elbow_ri;j_knee_le;j_knee_ri;j_ankle_le;j_ankle_ri;j_ankle_ri", ";" );
    level.x["tagname"] = strtok( "Head;Pelvis;Neck;Left shoulder;Right shoulder;Left elbow;Right elbow;Left knee;Right knee;Left ankle;Right ankle", ";" );
    level.x["teleportgun"] = "iw6_mp443_mp_silencer02";
    level.x["objectgun"] = "iw6_p226_mp_silencer02";
    level.x["visions"] = strtok( "default;ac130;ac130_inverted;thermal_mp;aftermath;default_night_mp;mpoutro;cheat_bw;missilecam", ";" );
    level.x["visions"][0] = "";
    level.x["visionnames"] = strtok( "Default;Ac130;Ac130_inverted;Thermal_mp;Aftermath;Default_night_mp;Mp_Outro;Cheat;Missile cam", ";" );
    level.x["models"] = strtok( "test_sphere_redchrome;test_sphere_silver;prop_flag_neutral;mp_missile_bombsite;defaultvehicle;vehicle_a10_warthog_iw6_mp;carepackage_enemy_iw6;carepackage_friendly_iw6", ";" );
    level.x["modelnames"] = strtok( "Red sphere;Silver sphere;Flag;Bomb site;Default vehicle;Warthog;Enemy CarePackage;Friendly CarePackage", ";" );
    level.x["gametypes"] = strtok( "dm|dom|sd|war|conf|sr|mugger|grind|blitz|cranked|infect|horde|sotf|sotf_ffa", "|" );
    level.x["gametypenames"] = strtok( "Free for all|Domination|Search & Destroy|Team deathmatch|Kill confirmed|Search & Rescue|Mugger|Grind|Blitz|Cranked|Infected|Safeguard|Hunted|Hunted FFA", "|" );
    level.x["achievements"] = strtok( "LEVEL_1|LEVEL_1A|LEVEL_2|LEVEL_2A|LEVEL_3|LEVEL_3A|LEVEL_4|LEVEL_4A|LEVEL_5|LEVEL_5A|LEVEL_6|LEVEL_6A|LEVEL_7|LEVEL_7A|LEVEL_7B|LEVEL_8|LEVEL_8A|LEVEL_9|LEVEL_9A|LEVEL_10|LEVEL_10A|LEVEL_11|LEVEL_11A|LEVEL_11B|LEVEL_12|LEVEL_12A|LEVEL_13|LEVEL_13A|LEVEL_14|LEVEL_14A|LEVEL_15|LEVEL_15A|LEVEL_16|LEVEL_16A|LEVEL_17|LEVEL_17A|LEVEL_18|LEVEL_18A|EXT_1|ESCAPE_ALL_PLAYERS|ESCAPE_IN_TIME|ESCAPE_1ST_TIME|ESCAPE_ALL_CHALLENGE|REACH_CABIN|REACH_CITY|KILL_WITH_TRAP|SCAVENGE_ITEM|ESCAPE_WITH_NERF_ON|EXTRA1|EXTRA2|REACH_COMPOUND|REACH_FACILITY|KILLBOSS_1ST_TIME|KILLBOSS_IN_TIME|KILL_WITH_SWEAPON|COMPLETE_ALL_CHALLENGE|KILLBOSS_WITH_RELIC|KILL_PHANTOMS|KILL_RHINO_PISTOL|FOUND_ALL_INTELS|GOT_THEEGGSTRA_XP|REACH_CARGO|REACH_DECK|KILL_KRAKEN_1ST_TIME|KILL_KRAKEN_WITH_RELIC|KILL_KRAKEN_AND_ALL_CHALLENGES|FOUND_ALL_INTELS_MAYDAY|KILL_SEEDER_TURRETS|HYPNO_TRAP_RHINO|GOT_THEEGGSTRA_XP_DLC2|CRAFT_ALL_ITEMS|FINISH_GATE|EXTEND_THE_BRIDGE|AWAKENING_ESCAPE|AWAKENING_RELIC_ESCAPE|AWAKENING_ALL_CHALLENGES_ESCAPE|AWAKENING_ALL_INTEL|KILL_GARG_WITH_VANGUARD|GOT_THEEGGSTRA_XP_DLC3|LIKE_A_GLOVE|AWAKENING_4_CLASS_ESCAPE|LAST_COMPLETED|LAST_RELIC_COMPLETED|LAST_ALL_CHALLENGES_COMPLETED|LAST_ALL_INTEL|LAST_COMPLETE_AN_OUTPOST|GOT_THEEGGSTRA_XP_DLC4|TIMING_IS_EVERYTHING|YOU_WISH|ALWAYS_HARD|HAT_TRICK", "|" );
    level.x["notifyMessageMutex"] = 0;
    level.x["doHeart"] = 0;
    level.x["doHeartText"] = "Eternity by Enstone";
    level.x["doHeartElem"] = undefined;
    level.x["scrollbar"] = 0;
    level.x["scrollbarText"] = "";
    level.x["scrollbarElemText"] = undefined;
    level.x["scrollbarElemShader"] = undefined;
    level.x["unlimitedGame"] = 0;
    level.x["fireRain"] = 0;
    level.x["fx"] = [];
    level.x["fx"]["smallexplosion"] = loadfx( "explosions/helicopter_explosion_secondary_small" );
    level.x["fx"]["smoke"] = loadfx( "smoke/signal_smoke_airdrop" );
    level.x["online"] = getdvarint( "onlinegame" );
    level.x["skybase"] = [];
    level.x["skybase"]["state"] = "notspawned";
    level.x["skybase"]["walls"] = [];
    level.x["skybase"]["fx"] = undefined;
    level.x["skybase"]["turrets"] = [];
    level.x["skybase"]["origin"] = ( 0, 0, 0 );
    level.x["skybase"]["corner_origin"] = ( 0, 1000, 600 );

    if ( level.x["map"] == "mp_prisonbreak" )
        level.x["skybase"]["corner_origin"] = ( -495, 360, 2533 );

    if ( level.x["map"] == "mp_paris" )
        level.x["skybase"]["corner_origin"] = ( 0, 1000, 2600 );

    if ( level.x["map"] == "mp_exchange" )
        level.x["skybase"]["corner_origin"] = ( 0, 1000, 3000 );

    if ( level.x["map"] == "mp_carbon" )
        level.x["skybase"]["corner_origin"] = ( -3200, -4000, 4700 );

    if ( level.x["map"] == "mp_alpha" )
        level.x["skybase"]["corner_origin"] = ( 140, 1374, 1105 );

    if ( level.x["map"] == "mp_village" )
        level.x["skybase"]["corner_origin"] = ( -525, 768, 1345 );

    if ( level.x["map"] == "mp_lambeth" )
        level.x["skybase"]["corner_origin"] = ( 216, -128, 1088 );

    if ( level.x["map"] == "mp_radar" )
        level.x["skybase"]["corner_origin"] = ( -4993, 2395, 2774 );

    if ( level.x["map"] == "mp_interchange" )
        level.x["skybase"]["corner_origin"] = ( 134, 66, 1935 );

    if ( level.x["map"] == "mp_bravo" )
        level.x["skybase"]["corner_origin"] = ( -226, -739, 1898 );

    level.x["skybase"]["up_origin"] = ( 0, 0, 0 );
    level.x["skybase"]["down_origin"] = ( 0, 0, 0 );
    setdvarifuninitialized( "sv_forcehost", 0 );
    setdvarifuninitialized( "g_jumpheight", 39.0 );
    setdvarifuninitialized( "g_speed2", 190 );
    setdvarifuninitialized( "g_nofalldamage", 0 );
    setdvarifuninitialized( "g_redboxes", 0 );
    setdvarifuninitialized( "g_norecoil", 0 );
    setdvarifuninitialized( "g_auav", 0 );
}

init_player()
{
    self notifyonplayercommand( "+actionslot 1", "+actionslot 1" );
    self notifyonplayercommand( "+actionslot 2", "+actionslot 2" );
    self notifyonplayercommand( "+actionslot 3", "+actionslot 3" );
    self notifyonplayercommand( "+actionslot 4", "+actionslot 4" );
    self notifyonplayercommand( "-actionslot 1", "-actionslot 1" );
    self notifyonplayercommand( "-actionslot 2", "-actionslot 2" );
    self notifyonplayercommand( "-actionslot 3", "-actionslot 3" );
    self notifyonplayercommand( "-actionslot 4", "-actionslot 4" );
    self notifyonplayercommand( "+melee_zoom", "+melee_zoom" );
    self notifyonplayercommand( "-melee_zoom", "-melee_zoom" );
    self notifyonplayercommand( "+breath_sprint", "+breath_sprint" );
    self notifyonplayercommand( "-breath_sprint", "-breath_sprint" );
    self notifyonplayercommand( "+attack", "+attack" );
    self notifyonplayercommand( "-attack", "-attack" );
    self notifyonplayercommand( "+speed_throw", "+speed_throw" );
    self notifyonplayercommand( "-speed_throw", "-speed_throw" );
    self notifyonplayercommand( "+smoke", "+smoke" );
    self notifyonplayercommand( "-smoke", "-smoke" );
    self notifyonplayercommand( "+frag", "+frag" );
    self notifyonplayercommand( "-frag", "-frag" );
    self notifyonplayercommand( "+stance", "+stance" );
    self notifyonplayercommand( "+gostand", "+gostand" );
    self notifyonplayercommand( "+usereload", "+usereload" );
    self notifyonplayercommand( "weapnext", "weapnext" );
    self notifyonplayercommand( "togglescores", "togglescores" );
    self notifyonplayercommand( "togglemenu", "togglemenu" );

    if ( !isdefined( self.pers["v_status"] ) )
        self.pers["v_status"] = "client";

    if ( self ishost() )
        self.pers["v_status"] = "host";

    self.x = [];
    self.x["lockMenu"] = 0;
    self.x["notifyMessageMutex"] = 0;
    self.x["godmode"] = 0;
    self.x["redboxes"] = 0;
    self.x["infiniteAmmo"] = 0;
    self.x["uav"] = 0;
    self.x["norecoil"] = 0;
    self.x["nospread"] = 0;
    self.x["invisible"] = 0;
    self.x["name"] = self extract_player_name();
    self.x["fov"] = 65;
    self.x["explosivebullets_perk"] = 0;
    self.x["bindanoclip"] = 0;
    self.x["movementType"] = "normal";
    self.x["anoclipEntity"] = undefined;
    self.x["thirdperson"] = 0;
    self.x["nohead"] = 0;
    self.x["speedxx"] = 0;
    self.x["weaponCycle"] = 0;
    self.x["projectile"] = "none";
    self.x["vision"] = level.x["visions"][0];
    self.x["aimbot"] = [];
    self.x["aimbot"]["mode"] = "none";
    self.x["aimbot"]["stealth"] = 0;
    self.x["aimbot"]["aiming"] = 1;
    self.x["aimbot"]["tag"] = "j_head";
    self.x["aimbot"]["throughWalls"] = 1;
    self.x["aimbot"]["inFov"] = 0;
    self.x["explosivebullets"] = [];
    self.x["explosivebullets"]["strength"] = 200.0;
    self.x["explosivebullets"]["fx"] = 1;
    self.x["savedLocation"] = ( 0, 0, 0 );
    self.x["teleportAll"] = 0;
    self.x["spinningmode"] = 0;
    self.x["antiquit"] = 0;
    self.x["killonspawn"] = 0;
    self.x["unlockallinprogress"] = 0;
    self.x["forgeMode"] = [];
    self.x["forgeMode"]["on"] = 0;
    self.x["forgeMode"]["mode"] = "aim";
    self.x["spawnobject"] = "carepackage_friendly_iw6";
    self.x["keyboardType"] = "global";
    self.x["menusounds"] = 1;
    self.x["menurumbles"] = 1;
    self.x["titleColorIndex"] = 1;
    self.x["menuColorTheme"] = ( 0.9, 0.3, 0.1 );

    if ( self ishost() )
    {
        level.x["hostname"] = self get_player_name();
        level.x["scrollbarText"] = "Menu made by ^1Enstone^7, hosted by ^1" + ( self get_player_name() + " ^7- Controls:[{+gostand}] to validate, [{+stance}] to cancel, [{+actionslot 1}]/[{+actionslot 2}]/[{+actionslot 3}]/[{+actionslot 4}] to navigate - Visit www.youtube.com/^1Enstone" );
    }
}

unk_7()
{
    self.x["defaultmodel"] = self.model;
    self.x["vision"] = "";
    self.x["fov"] = 65;
    self commit_mflag_change();
    self unk_90();

    if ( self unk_9() )
        self unk_17();
}

button_monitor_start()
{
}

unk_9()
{
    var_0 = self.pers["v_status"];

    if ( var_0 == "host" || var_0 == "admin" || ( var_0 == "vip" || var_0 == "cohost" ) )
        return 1;

    return 0;
}

is_admin_or_higher()
{
    return self.pers["v_status"] == "admin" || self is_cohost_or_higher();
}

is_cohost_or_higher()
{
    return self.pers["v_status"] == "cohost" || self is_host();
}

is_host()
{
    return self.pers["v_status"] == "host";
}

wait_for_unfreeze()
{
    self endon( "death" );
    self endon( "closed_menu" );
    level waittill( "prematch_over" );
    self freezecontrols( 1 );
    self setblurforplayer( 8, 0.5 );
}

unk_15()
{
    self unk_46();
    self freezecontrols( 1 );
    self setblurforplayer( 8, 0.5 );
    self thread wait_for_unfreeze();
    self.x["isInMenu"] = 1;
    self.x["previousOptIndex"] = 0;
    self.x["currentOptIndex"] = 0;
    self.x["previousPageIndex"] = 0;
    self.x["currentPageIndex"] = 0;
    self.x["currentMenu"] = "mainmenu";
    self unk_22();
    self unk_23( undefined );
    self unk_24();
    self unk_41();
    self notify( "opened_menu" );
}

unk_16()
{
    self setblurforplayer( 0, 0 );
    self.x["isInMenu"] = 0;
    self unk_38();
    self freezecontrols( 0 );
    self commit_mflag_change();
    self unk_39();
    self notify( "closed_menu" );
}

unk_17()
{
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "destroyed_menu" );
    self.x["currentMenu"] = "none";
    self.x["isInMenu"] = 0;
    self unk_21();
    self hud__notify_message( "Welcome to " + ( level.x["hostname"] + "^7's modded lobby" ), "Your status is: ^6" + self.pers["v_status"], "Enjoy" );

    for (;;)
    {
        if ( !self.x["isInMenu"] )
        {
            for (;;)
            {
                if ( self button_for_menu_pressed() )
                {
                    if ( !self.x["lockMenu"] )
                        break;
                }
            }

            self unk_15();
            continue;
        }

        for (;;)
        {
            var_0 = self waittill_any_return( "+actionslot 1", "+actionslot 2", "+actionslot 3", "+actionslot 4", "+gostand", "+stance" );

            if ( !self.x["lockMenu"] )
                break;
        }

        if ( var_0 == "+actionslot 1" )
        {
            self.x["previousOptIndex"] = self.x["currentOptIndex"];
            self.x["currentOptIndex"]--;
            var_1 = self unk_32( self.x["currentMenu"], self.x["currentPageIndex"] );
            var_1--;

            if ( self.x["currentOptIndex"] < 0 )
                self.x["currentOptIndex"] = var_1;

            self unk_24();
            self unk_41();
            self play_navigate_rumble();
            wait 0.1;
            continue;
        }

        if ( var_0 == "+actionslot 2" )
        {
            self.x["previousOptIndex"] = self.x["currentOptIndex"];
            self.x["currentOptIndex"]++;
            var_1 = self unk_32( self.x["currentMenu"], self.x["currentPageIndex"] );
            var_1--;

            if ( self.x["currentOptIndex"] > var_1 )
                self.x["currentOptIndex"] = 0;

            self unk_24();
            self unk_41();
            self play_navigate_rumble();
            wait 0.1;
            continue;
        }

        if ( var_0 == "+actionslot 3" )
        {
            self.x["previousOptIndex"] = self.x["currentOptIndex"];
            self.x["currentOptIndex"] = 0;
            self.x["previousPageIndex"] = self.x["currentPageIndex"];
            self.x["currentPageIndex"]--;
            var_2 = self unk_31( self.x["currentMenu"] );
            var_2--;

            if ( self.x["currentPageIndex"] < 0 )
                self.x["currentPageIndex"] = var_2;

            self unk_23( "right->center" );
            self unk_24();
            self unk_41();
            self play_navigate_rumble();
            wait 0.1;
            continue;
        }

        if ( var_0 == "+actionslot 4" )
        {
            self.x["previousOptIndex"] = self.x["currentOptIndex"];
            self.x["currentOptIndex"] = 0;
            self.x["previousPageIndex"] = self.x["currentPageIndex"];
            self.x["currentPageIndex"]++;
            var_2 = self unk_31( self.x["currentMenu"] );
            var_2--;

            if ( self.x["currentPageIndex"] > var_2 )
                self.x["currentPageIndex"] = 0;

            self unk_23( "left->center" );
            self unk_24();
            self unk_41();
            self play_navigate_rumble();
            wait 0.1;
            continue;
        }

        if ( var_0 == "+gostand" )
        {
            var_3 = self unk_34( self.x["currentMenu"], self.x["currentPageIndex"], self.x["currentOptIndex"] );
            var_4 = self unk_35( self.x["currentMenu"], self.x["currentPageIndex"], self.x["currentOptIndex"] );
            var_5 = self unk_36( self.x["currentMenu"], self.x["currentPageIndex"], self.x["currentOptIndex"] );
            self thread [[ var_3 ]]( var_4, var_5 );
            self unk_40();
            self play_validate_rumble();
            wait 0.2;
            continue;
        }

        if ( var_0 == "+stance" )
        {
            self unk_45();
            self unk_42();

            if ( isdefined( self.x["menus"][self.x["currentMenu"]]["parent"] ) )
            {
                self sub_menu( self.x["menus"][self.x["currentMenu"]]["parent"] );
                wait 0.1;
                continue;
            }

            self unk_16();
            wait 0.2;
        }
    }
}

unk_18()
{
    self endon( "disconnect" );
    self endon( "death" );
    self.x["mainMenuTitle"] endon( "death" );

    for (;;)
    {
        wait 5;
        self.x["mainMenuTitle"].glowcolor = self.x["menuColorTheme"];
        self.x["mainMenuTitle"] moveovertime( 0.2 );
        self.x["mainMenuTitle"].x = 500;
        wait 0.5;
        self.x["mainMenuTitle"].glowcolor = self.x["menuColorTheme"];
        self.x["mainMenuTitle"].x = -500;
        self.x["mainMenuTitle"] moveovertime( 0.2 );
        self.x["mainMenuTitle"].x = 0;
    }
}

erase_help_menu()
{
    if ( isdefined( self.x["helpText"] ) )
    {
        self.x["helpText"] destroy();
        self.x["helpText"] = undefined;
    }

    if ( isdefined( self.x["helpShader"] ) )
    {
        self.x["helpShader"] destroy();
        self.x["helpShader"] = undefined;
    }
}

unk_21()
{
    var_0 = [];
    var_0[0] = "Eternity by ^1Enstone^7 loaded";
    var_0[1] = "Hold [{+speed_throw}]+[{+melee}] to open";

    for ( var_1 = 0; var_1 < var_0.size; var_1++ )
        self iprintln( var_0[var_1] );
}

unk_22()
{
    if ( isdefined( self.x["mainMenuTitle"] ) )
    {
        self.x["mainMenuTitle"] destroy();
        self.x["mainMenuTitle"] = undefined;
    }

    self.x["mainMenuTitle"] = self hud_value( "Eternity", "default", 2.3, 0.0, 10.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );

    if ( isdefined( self.x["mainBackground"] ) )
    {
        self.x["mainBackground"] destroy();
        self.x["mainBackground"] = undefined;
    }

    self.x["mainBackground"] = self hud_shader( "white", 1023, 511, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.6 );
    self.x["mainBackground"].sort = 198.0;

    if ( isdefined( self.x["copyrightText"] ) )
    {
        self.x["copyrightText"] destroy();
        self.x["copyrightText"] = undefined;
    }

    self.x["copyrightText"] = self hud_value( "^3by Enstone", "objective", 1.05, 0.0, 30.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 0, ( 0, 0, 0 ), 0 );
    self.x["copyrightText"] fadeovertime( 0.2 );
    self.x["copyrightText"].alpha = 1;
    self thread unk_18();
}

unk_23( var_0 )
{
    if ( isdefined( self.x["menuTitle"] ) )
    {
        self.x["menuTitle"] destroy();
        self.x["menuTitle"] = undefined;
    }

    if ( isdefined( self.x["menuText"] ) )
    {
        var_1 = self.x["menuText"].size;

        for ( var_2 = 0; var_2 < var_1; var_2++ )
        {
            if ( isdefined( self.x["menuText"][var_2] ) )
            {
                self.x["menuText"][var_2] destroy();
                self.x["menuText"][var_2] = undefined;
            }
        }
    }

    self init_menu_opts();
    var_3 = 50.0 + 45.0;
    var_4 = 15.0 + 45.0;
    var_5 = "center";

    if ( isdefined( var_0 ) )
    {
        if ( var_0 == "right->center" )
            var_5 = "right";
        else if ( var_0 == "left->center" )
            var_5 = "left";
    }
    else
    {
        self visionsetnakedforplayer( "ac130_inverted", 0.0 );
        wait 0.1;
    }

    var_6 = self.x["menus"][self.x["currentMenu"]]["title"];
    var_7 = self unk_31( self.x["currentMenu"] );
    var_6 = var_6 + ( " (" + ( self.x["currentPageIndex"] + 1 + ( "/" + ( var_7 + ")" ) ) ) );
    self.x["menuTitle"] = self hud_value( var_6, "hudbig", 0.8, 0.0, var_4, var_5, "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.x["menuTitle"] moveovertime( 0.1 );
    self.x["menuTitle"].horzalign = "center";
    self.x["menuText"] = [];
    var_8 = self unk_32( self.x["currentMenu"], self.x["currentPageIndex"] );

    for ( var_2 = 0; var_2 < var_8; var_2++ )
    {
        var_9 = 16.0 * var_2 + var_3;
        var_10 = self unk_33( self.x["currentMenu"], self.x["currentPageIndex"], var_2 );
        self.x["menuText"][var_2] = self hud_value( var_10, "big", 1.2, 0.0, var_9, var_5, "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
        self.x["menuText"][var_2] moveovertime( 0.1 );
        self.x["menuText"][var_2].horzalign = "center";
    }
}

unk_24()
{
    var_0 = self.x["currentOptIndex"];
    var_1 = self.x["previousOptIndex"];

    if ( isdefined( self.x["menuText"][var_1] ) )
    {
        if ( var_0 != var_1 )
        {
            var_2 = self.x["menuText"][var_1];
            var_2 changefontscaleovertime( 0.075 );
            var_2.fontscale = 1.2;
            var_2.glowcolor = ( 0, 0, 0 );
            var_2.glowalpha = 0;
        }
    }

    if ( isdefined( self.x["menuText"][var_0] ) )
    {
        var_2 = self.x["menuText"][var_0];
        var_2 changefontscaleovertime( 0.075 );
        var_2.fontscale = 1.7;
        var_2.glowcolor = self.x["menuColorTheme"];
        var_2.glowalpha = 1;
    }
}

init_menu_opts()
{
    var_0 = "mainmenu";
    self add_menu( var_0, "Main Menu", undefined );
    self add_opt( var_0, "Main mods Menu", ::sub_menu, "mainmodsmenu" );
    self add_opt( var_0, "Fun Menu", ::sub_menu, "funmenu" );
    self add_opt( var_0, "Weapon Menu", ::sub_menu, "weaponmenu" );
    self add_opt( var_0, "Perk Menu", ::sub_menu, "perkmenu" );
    self add_opt( var_0, "Vision Menu", ::sub_menu, "visionmenu" );
    self add_opt( var_0, "Model Menu", ::sub_menu, "modelmenu" );
    self add_opt( var_0, "Teleport Menu", ::sub_menu, "teleportmenu" );
    self add_opt( var_0, "Theme Menu", ::sub_menu, "thememenu" );

    if ( self is_admin_or_higher() )
    {
        self add_opt( var_0, "Forge Menu", ::sub_menu, "forgemenu" );
        self add_opt( var_0, "Aimbot Menu", ::sub_menu, "aimbotmenu" );
        self add_opt( var_0, "Projectile Menu", ::sub_menu, "projectilemenu" );
        self add_opt( var_0, "Killstreak Menu", ::sub_menu, "killstreakmenu" );
        self add_opt( var_0, "Player Menu", ::sub_menu, "playermenu" );
        self add_opt( var_0, "Multiple player Menu", ::sub_menu, "multipleplayermenu" );
    }

    if ( self is_cohost_or_higher() )
    {
        self add_opt( var_0, "Lobby Menu", ::sub_menu, "lobbymenu" );
    }


    var_0 = "mainmodsmenu";
    self add_menu( var_0, "Main Mods Menu", "mainmenu" );
    self add_opt( var_0, "God mode", ::godmode, undefined );
    self add_opt( var_0, "Infinite ammo", ::infinite_ammo, undefined );
    self add_opt( var_0, "Redboxes", ::opt_redboxes );
    self add_opt( var_0, "Constant UAV", ::uav, undefined );
    self add_opt( var_0, "No recoil", ::opt_no_recoil, undefined );
    self add_opt( var_0, "No spread", ::nospread, undefined );
    self add_opt( var_0, "Fov", ::fov, undefined );
    self add_opt( var_0, "Suicide", ::suicide2, undefined );
    self add_opt( var_0, "Chat", ::chat, undefined );

    if ( self is_admin_or_higher() )
        self add_opt( var_0, "Invisibility", ::invisible, undefined );

    self add_opt( var_0, "Movement type Menu", ::sub_menu, "movementtypemenu" );
    var_0 = "movementtypemenu";
    self add_menu( var_0, "Movement type Menu", "mainmodsmenu" );
    self add_opt( var_0, "Normal", ::set_movement_type, "normal" );
    self add_opt( var_0, "Noclip", ::set_movement_type, "anoclip" );
    self add_opt( var_0, "Freeze", ::set_movement_type, "freeze" );
    self add_opt( var_0, "Bind noclip", ::bind_anoclip );
    var_0 = "funmenu";
    self add_menu( var_0, "Fun Menu", "mainmenu" );
    self add_opt( var_0, "Third person", ::third_person, undefined );
    self add_opt( var_0, "Speed X2", ::speedxx );
    self add_opt( var_0, "Teleport gun", ::teleport_gun, undefined );
    self add_opt( var_0, "Clone me", ::clone, undefined );
    self add_opt( var_0, "No head", ::opt_no_head, undefined );
    self add_opt( var_0, "Custom crosshair", ::sub_menu, "crosshairmenu" );

    if ( self is_cohost_or_higher() )
        self add_opt( var_0, "Mortar strike", ::mortar_strike, undefined );

    var_0 = "crosshairmenu";
    self add_menu( var_0, "Crosshair Menu", "funmenu" );
    self add_opt( var_0, "Crosshair off", ::crosshair, "" );
    self add_opt( var_0, "Crosshair +", ::crosshair, "+" );
    self add_opt( var_0, "Crosshair x", ::crosshair, "X" );
    self add_opt( var_0, "Crosshair o", ::crosshair, "o" );
    self add_opt( var_0, "Crosshair <>", ::crosshair, "<>" );
    self add_opt( var_0, "Crosshair []", ::crosshair, "[]" );
    var_0 = "perkmenu";
    self add_menu( var_0, "Perk Menu", "mainmenu" );
    var_1 = level.x["perks"].size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        self add_opt( var_0, level.x["perks"][var_2], ::toggle_perk, level.x["perks"][var_2] );

    self add_opt( var_0, "Set all perks", ::opt_set_all_perks, undefined );
    self add_opt( var_0, "Unset all perks", ::opt_unset_all_perks, undefined );
    var_0 = "visionmenu";
    self add_menu( var_0, "Vision Menu", "mainmenu" );
    var_1 = level.x["visions"].size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        self add_opt( var_0, level.x["visionnames"][var_2], ::set_vision, level.x["visions"][var_2], level.x["visionnames"][var_2] );

    var_0 = "modelmenu";
    self add_menu( var_0, "Model Menu", "mainmenu" );
    var_1 = level.x["models"].size;
    self add_opt( var_0, "Default", ::opt_default, self.x["defaultmodel"], 1 );

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        self add_opt( var_0, level.x["modelnames"][var_2], ::opt_default, level.x["models"][var_2], 0 );

    var_0 = "killstreakmenu";
    self add_menu( var_0, "Killstreak Menu", "mainmenu" );
    var_1 = level.x["ks"].size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        self add_opt( var_0, level.x["ksnames"][var_2], ::give_killstreak, level.x["ks"][var_2], level.x["ksnames"][var_2] );

    var_0 = "aimbotmenu";
    self add_menu( var_0, "Aimbot Menu", "mainmenu" );
    self add_opt( var_0, "Aim mode", ::sub_menu, "aimbotmodemenu" );
    self add_opt( var_0, "Aim smooth", ::edit_aimbot_param, "stealth" );
    self add_opt( var_0, "Aim with ads", ::edit_aimbot_param, "aiming" );
    self add_opt( var_0, "Aim through walls", ::edit_aimbot_param, "throughWalls" );
    self add_opt( var_0, "Aim in fov", ::edit_aimbot_param, "inFov" );
    self add_opt( var_0, "Aim to ...", ::sub_menu, "aimbottagmenu" );
    var_0 = "aimbottagmenu";
    self add_menu( var_0, "Aim to ...", "aimbotmenu" );
    var_1 = level.x["tags"].size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        self add_opt( var_0, level.x["tagname"][var_2], ::edit_aimbot_param_tag, level.x["tags"][var_2], level.x["tagname"][var_2] );

    var_0 = "aimbotmodemenu";
    self add_menu( var_0, "Aim mode", "aimbotmenu" );
    self add_opt( var_0, "None", ::aimbot_set_mode, "none" );
    self add_opt( var_0, "Fair", ::aimbot_set_mode, "fair" );
    self add_opt( var_0, "Unfair", ::aimbot_set_mode, "unfair" );
    self add_opt( var_0, "Silent", ::aimbot_set_mode, "silent" );
    var_0 = "weaponmenu";
    self add_menu( var_0, "Weapon Menu", "mainmenu" );
    self add_opt( var_0, "defaultweapon", ::give_weapon, "defaultweapon_mp" );
    self add_opt( var_0, "AK12", ::give_weapon, "iw6_ak12_mp" );
    self add_opt( var_0, "M27", ::give_weapon, "iw6_m27_mp" );
    self add_opt( var_0, "VKS", ::give_weapon, "iw6_vks_mp" );
    self add_opt( var_0, "USR", ::give_weapon, "iw6_usr_mp" );
    self add_opt( var_0, "SC2010", ::give_weapon, "iw6_sc2010_mp" );
    self add_opt( var_0, "MK32", ::give_weapon, "iw6_mk32_mp" );
    self add_opt( var_0, "MTAR", ::give_weapon, "iw6_microtar_mp" );
    self add_opt( var_0, "Vector", ::give_weapon, "iw6_kriss_mp" );
    self add_opt( var_0, "Magnum", ::give_weapon, "iw6_magnum_mp" );
    self add_opt( var_0, "Panzerfaust", ::give_weapon, "iw6_panzerfaust3_mp" );
    self add_opt( var_0, "Minigun", ::give_weapon, "iw6_minigun_mp" );
    self add_opt( var_0, "Weapon cycle", ::weapon_cycle );
    var_0 = "projectilemenu";
    self add_menu( var_0, "Projectile Menu", "mainmenu" );
    self add_opt( var_0, "None", ::projectile, "none" );
    self add_opt( var_0, "Odin large", ::projectile, "odin_projectile_large_rod_mp" );
    self add_opt( var_0, "Odin small", ::projectile, "odin_projectile_small_rod_mp" );
    self add_opt( var_0, "Tank", ::projectile, "remote_tank_projectile_mp" );
    self add_opt( var_0, "IMS", ::projectile, "ims_projectile_mp" );
    self add_opt( var_0, "Helicopter", ::projectile, "hind_missile_mp" );
    self add_opt( var_0, "MK32", ::projectile, "iw6_mk32_mp" );
    self add_opt( var_0, "Panzerfaust", ::projectile, "iw6_panzerfaust3_mp" );
    self add_opt( var_0, "AA-Missile", ::projectile, "aamissile_projectile_mp" );
    self add_opt( var_0, "Explosive bullet Menu", ::sub_menu, "explosivebulletmenu" );
    var_0 = "explosivebulletmenu";
    self add_menu( var_0, "Explosive bullet Menu", "projectilemenu" );
    self add_opt( var_0, "Explosive bullets", ::projectile, "explosivebullet_mp" );
    self add_opt( var_0, "Strength", ::edit_explosive_bullets, "strength" );
    self add_opt( var_0, "FX", ::edit_explosive_bullets, "fx" );
    var_0 = "playermenu";
    self add_menu( var_0, "Player Menu", "mainmenu" );
    var_3 = get_players_list();
    var_4 = var_3.size;

    for ( var_2 = 0; var_2 < var_4; var_2++ )
    {
        var_5 = "pMenu_" + var_2;
        var_6 = var_3[var_2] get_player_name();
        var_7 = var_3[var_2].pers["v_status"];
        var_8 = "";

        if ( var_7 == "host" )
            var_8 = "[^3H^7]";
        else if ( var_7 == "cohost" )
            var_8 = "[^4C^7]";
        else if ( var_7 == "admin" )
            var_8 = "[^1A^7]";
        else if ( var_7 == "vip" )
            var_8 = "[^2V^7]";

        if ( self can_access_to_player( var_3[var_2] ) )
            self add_opt( var_0, var_8 + var_6, ::sub_menu, var_5, undefined );
        else
            self add_opt( var_0, var_8 + var_6, ::sub_menu, var_5, "^1Cannot access to a " + ( var_3[var_2].pers["v_status"] + " player" ) );

        self add_menu( var_5, var_6, "playermenu" );
        self add_opt( var_5, "God mode", ::player_godmode, var_3[var_2] );
        self add_opt( var_5, "Infinite ammo", ::player_infinite_ammo, var_3[var_2] );
        self add_opt( var_5, "Constant UAV", ::player_uav, var_3[var_2] );
        self add_opt( var_5, "Invisibility", ::player_invisible, var_3[var_2] );
        self add_opt( var_5, "Freeze", ::player_freeze, var_3[var_2] );
        self add_opt( var_5, "Give VIP menu", ::player_give_vip, var_3[var_2] );
        self add_opt( var_5, "Give Admin menu", ::player_give_admin, var_3[var_2] );

        if ( self is_cohost_or_higher() )
            self add_opt( var_5, "Give CoHost menu", ::player_give_cohost, var_3[var_2] );

        if ( self is_host() )
            self add_opt( var_5, "Remove menu access", ::player_remove_access, var_3[var_2] );

        self add_opt( var_5, "Suicide", ::player_suicide, var_3[var_2] );
        self add_opt( var_5, "Kill", ::player_kill, var_3[var_2] );
        self add_opt( var_5, "Explode", ::player_explode, var_3[var_2] );
        self add_opt( var_5, "Kick", ::player_kick, var_3[var_2] );
        self add_opt( var_5, "Teleport to me", ::player_teleport_to_me, var_3[var_2] );
        self add_opt( var_5, "Teleport to sky", ::player_teleport_to_sky, var_3[var_2] );
        self add_opt( var_5, "Take all", ::player_take_all, var_3[var_2] );
        self add_opt( var_5, "Spinning mode", ::player_spinning_mode, var_3[var_2] );
        self add_opt( var_5, "Kill on spawn", ::player_kill_on_spawn, var_3[var_2] );
        self add_opt( var_5, "Send to prison", ::player_to_prison, var_3[var_2] );

    }

    var_0 = "multipleplayermenu";
    self add_menu( var_0, "Multiple player Menu", "mainmenu" );

    if ( is_team_based() )
    {
        self add_opt( var_0, "My team Menu", ::sub_menu, "myteammenu" );
        self add_opt( var_0, "Enemy team Menu", ::sub_menu, "enemyteammenu" );
    }

    self add_opt( var_0, "All player except host Menu", ::sub_menu, "allplayerexcepthostmenu" );
    self add_opt( var_0, "All player Menu", ::sub_menu, "allplayermenu" );
    var_0 = "myteammenu";
    self add_menu( var_0, "My team Menu", "multipleplayermenu" );
    self add_opt( var_0, "God mode ON", ::multiple_player_godmode_on, "myteam" );
    self add_opt( var_0, "God mode OFF", ::multiple_player_godmode_off, "myteam" );
    self add_opt( var_0, "Infinite ammo ON", ::multiple_player_ammo_on, "myteam" );
    self add_opt( var_0, "Infinite ammo OFF", ::multiple_player_ammo_off, "myteam" );
    self add_opt( var_0, "Constant UAV ON", ::multiple_player_uav_on, "myteam" );
    self add_opt( var_0, "Constant UAV OFF", ::multiple_player_uav_off, "myteam" );
    self add_opt( var_0, "Freeze ON", ::multiple_player_freeze_on, "myteam" );
    self add_opt( var_0, "Freeze OFF", ::multiple_player_freeze_off, "myteam" );
    self add_opt( var_0, "Suicide", ::multiple_player_suicide, "myteam" );
    self add_opt( var_0, "Kick", ::multiple_player_kick, "myteam" );
    self add_opt( var_0, "Teleport to sky", ::multiple_player_to_sky, "myteam" );
    self add_opt( var_0, "Teleport to me", ::multiple_player_to_me, "myteam" );
    self add_opt( var_0, "Take all", ::multiple_player_take_all, "myteam" );
    var_0 = "enemyteammenu";
    self add_menu( var_0, "Enemy team Menu", "multipleplayermenu" );
    self add_opt( var_0, "God mode ON", ::multiple_player_godmode_on, "enemyteam" );
    self add_opt( var_0, "God mode OFF", ::multiple_player_godmode_off, "enemyteam" );
    self add_opt( var_0, "Infinite ammo ON", ::multiple_player_ammo_on, "enemyteam" );
    self add_opt( var_0, "Infinite ammo OFF", ::multiple_player_ammo_off, "enemyteam" );
    self add_opt( var_0, "Constant UAV ON", ::multiple_player_uav_on, "enemyteam" );
    self add_opt( var_0, "Constant UAV OFF", ::multiple_player_uav_off, "enemyteam" );
    self add_opt( var_0, "Freeze ON", ::multiple_player_freeze_on, "enemyteam" );
    self add_opt( var_0, "Freeze OFF", ::multiple_player_freeze_off, "enemyteam" );
    self add_opt( var_0, "Suicide", ::multiple_player_suicide, "enemyteam" );
    self add_opt( var_0, "Kick", ::multiple_player_kick, "enemyteam" );
    self add_opt( var_0, "Teleport to sky", ::multiple_player_to_sky, "enemyteam" );
    self add_opt( var_0, "Teleport to me", ::multiple_player_to_me, "enemyteam" );
    self add_opt( var_0, "Take all", ::multiple_player_take_all, "enemyteam" );
    var_0 = "allplayerexcepthostmenu";
    self add_menu( var_0, "All player except host Menu", "multipleplayermenu" );
    self add_opt( var_0, "God mode ON", ::multiple_player_godmode_on, "allexcepthost" );
    self add_opt( var_0, "God mode OFF", ::multiple_player_godmode_off, "allexcepthost" );
    self add_opt( var_0, "Infinite ammo ON", ::multiple_player_ammo_on, "allexcepthost" );
    self add_opt( var_0, "Infinite ammo OFF", ::multiple_player_ammo_off, "allexcepthost" );
    self add_opt( var_0, "Constant UAV ON", ::multiple_player_uav_on, "allexcepthost" );
    self add_opt( var_0, "Constant UAV OFF", ::multiple_player_uav_off, "allexcepthost" );
    self add_opt( var_0, "Freeze ON", ::multiple_player_freeze_on, "allexcepthost" );
    self add_opt( var_0, "Freeze OFF", ::multiple_player_freeze_off, "allexcepthost" );
    self add_opt( var_0, "Suicide", ::multiple_player_suicide, "allexcepthost" );
    self add_opt( var_0, "Kick", ::multiple_player_kick, "allexcepthost" );
    self add_opt( var_0, "Teleport to sky", ::multiple_player_to_sky, "allexcepthost" );
    self add_opt( var_0, "Teleport to me", ::multiple_player_to_me, "allexcepthost" );
    self add_opt( var_0, "Take all", ::multiple_player_take_all, "allexcepthost" );


    var_0 = "allplayermenu";
    self add_menu( var_0, "All player Menu", "multipleplayermenu" );
    self add_opt( var_0, "God mode ON", ::multiple_player_godmode_on, "all" );
    self add_opt( var_0, "God mode OFF", ::multiple_player_godmode_off, "all" );
    self add_opt( var_0, "Infinite ammo ON", ::multiple_player_ammo_on, "all" );
    self add_opt( var_0, "Infinite ammo OFF", ::multiple_player_ammo_off, "all" );
    self add_opt( var_0, "Constant UAV ON", ::multiple_player_uav_on, "all" );
    self add_opt( var_0, "Constant UAV OFF", ::multiple_player_uav_off, "all" );
    self add_opt( var_0, "Freeze ON", ::multiple_player_freeze_on, "all" );
    self add_opt( var_0, "Freeze OFF", ::multiple_player_freeze_off, "all" );
    self add_opt( var_0, "Suicide", ::multiple_player_suicide, "all" );
    self add_opt( var_0, "Kick", ::multiple_player_kick, "all" );
    self add_opt( var_0, "Teleport to sky", ::multiple_player_to_sky, "all" );
    self add_opt( var_0, "Teleport to me", ::multiple_player_to_me, "all" );
    self add_opt( var_0, "Take all", ::multiple_player_take_all, "all" );
    var_0 = "teleportmenu";
    self add_menu( var_0, "Teleport Menu", "mainmenu" );
    self add_opt( var_0, "Save my location", ::teleport__save_location );
    self add_opt( var_0, "Teleport me to saved loc.", ::teleport_saved );
    self add_opt( var_0, "Teleport me to sky", ::teleport__to_sky );
    self add_opt( var_0, "Teleport me to crosshair", ::teleport__to_crosshair );
    self add_opt( var_0, "Teleport to skybase", ::teleport__to_skybase );

    if ( self is_host() )
        self add_opt( var_0, "Auto teleport all to saved loc.", ::teleport__auto_for_all );

    var_0 = "lobbymenu";
    self add_menu( var_0, "Lobby Menu", "mainmenu" );
    self add_opt( var_0, "Super jump", ::opt_super_jump );
    self add_opt( var_0, "Super speed", ::opt_super_speed );
    self add_opt( var_0, "No fall damage", ::opt_no_fall_damage );
    self add_opt( var_0, "Firerain", ::firerain );
    self add_opt( var_0, "Timescale", ::timescale );
    self add_opt( var_0, "Fast restart", ::opt_fast_restart, 0 );
    self add_opt( var_0, "Scrollbar", ::scrollbar );
    self add_opt( var_0, "DoHeart", ::doheart );
    self add_opt( var_0, "DoHeart text", ::doheart_text );
    self add_opt( var_0, "Unlimited game", ::unlimited_game );
    self add_opt( var_0, "Typewriter message", ::opt_typewriter_message );
    self add_opt( var_0, "Bot Menu", ::sub_menu, "botmenu" );
    var_0 = "gametypemenu";
    self add_menu( var_0, "Gametype Menu", "lobbymenu" );
    var_1 = level.x["gametypes"].size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
        self add_opt( var_0, level.x["gametypenames"][var_2], ::unk_148, level.x["gametypes"][var_2] );

    var_0 = "botmenu";
    self add_menu( var_0, "Bot Menu", "lobbymenu" );
    self add_opt( var_0, "Spawn 1 bot", ::spawn_bots, 1 );
    self add_opt( var_0, "Spawn 3 bots", ::spawn_bots, 3 );
    self add_opt( var_0, "Kick bots", ::opt_kick_bots );
    var_0 = "forgemenu";
    self add_menu( var_0, "Forge Menu", "mainmenu" );
    self add_opt( var_0, "Forge mode", ::opt_forge_mode );
    self add_opt( var_0, "Pickup mode", ::opt_pickup_mode );
    self add_opt( var_0, "Spawn menu", ::sub_menu, "spawnmenu" );

    if ( self is_cohost_or_higher() )
    {
        self add_opt( var_0, "Spawn skybase", ::opt_spawn_skybase );
        self add_opt( var_0, "Delete skybase", ::opt_delete_skybase );
    }

    var_0 = "spawnmenu";
    self add_menu( var_0, "Spawn Menu", "forgemenu" );
    self add_opt( var_0, "Spawn gun", ::opt_spawn_gun );
    self add_opt( var_0, "Green package", ::unk_247, "carepackage_friendly_iw6", "Green package" );
    self add_opt( var_0, "Red package", ::unk_247, "carepackage_enemy_iw6", "Red package" );
    var_0 = "thememenu";
    self add_menu( var_0, "Theme Menu", "mainmenu" );
    self add_opt( var_0, "Sounds", ::unk_266, "snd" );
    self add_opt( var_0, "Rumbles", ::unk_266, "rmb" );
    self add_opt( var_0, "Blue theme", ::unk_267, "blue" );
    self add_opt( var_0, "Red theme", ::unk_267, "red" );
    self add_opt( var_0, "Green theme", ::unk_267, "green" );
    self add_opt( var_0, "Yellow theme", ::unk_267, "yellow" );
}

add_menu( var_0, var_1, var_2 )
{
    if ( !isdefined( self.x["menus"] ) )
        self.x["menus"] = [];

    self.x["menus"][var_0] = [];
    self.x["menus"][var_0]["title"] = var_1;
    self.x["menus"][var_0]["parent"] = var_2;
    self.x["menus"][var_0]["opts"] = [];
    self.x["menus"][var_0]["func"] = [];
    self.x["menus"][var_0]["arg"] = [];
    self.x["menus"][var_0]["arg2"] = [];
}

add_opt( var_0, var_1, var_2, var_3, var_4 )
{
    var_5 = self.x["menus"][var_0]["opts"].size;
    self.x["menus"][var_0]["opts"][var_5] = var_1;
    self.x["menus"][var_0]["func"][var_5] = var_2;
    self.x["menus"][var_0]["arg"][var_5] = var_3;
    self.x["menus"][var_0]["arg2"][var_5] = var_4;
}

unk_31( var_0 )
{
    var_1 = self.x["menus"][var_0]["opts"].size;
    return int( ( var_1 - 1 ) / level.x["pageItemCount"] ) + 1;
}

unk_32( var_0, var_1 )
{
    var_2 = self.x["menus"][var_0]["opts"].size;
    var_3 = self unk_31( var_0 );

    if ( var_1 >= var_3 )
        return 0;

    if ( var_1 == var_3 - 1 )
    {
        var_4 = var_2 % level.x["pageItemCount"];

        if ( var_4 == 0 )
            return level.x["pageItemCount"];
        else
            return var_4;
    }
    else
        return level.x["pageItemCount"];
}

unk_33( var_0, var_1, var_2 )
{
    var_3 = var_1 * level.x["pageItemCount"];
    var_3 = var_3 + var_2;
    return self.x["menus"][var_0]["opts"][var_3];
}

unk_34( var_0, var_1, var_2 )
{
    var_3 = var_1 * level.x["pageItemCount"];
    var_3 = var_3 + var_2;
    return self.x["menus"][var_0]["func"][var_3];
}

unk_35( var_0, var_1, var_2 )
{
    var_3 = var_1 * level.x["pageItemCount"];
    var_3 = var_3 + var_2;
    return self.x["menus"][var_0]["arg"][var_3];
}

unk_36( var_0, var_1, var_2 )
{
    var_3 = var_1 * level.x["pageItemCount"];
    var_3 = var_3 + var_2;
    return self.x["menus"][var_0]["arg2"][var_3];
}

sub_menu( var_0, var_1 )
{
    if ( !isdefined( var_1 ) )
    {
        self.x["previousOptIndex"] = self.x["currentOptIndex"];
        self.x["currentOptIndex"] = 0;
        self.x["previousPageIndex"] = self.x["currentPageIndex"];
        self.x["currentPageIndex"] = 0;
        self.x["currentMenu"] = var_0;
        self unk_23( undefined );
        self unk_24();
    }
    else
        self iprintln( var_1 );
}

unk_38()
{
    if ( isdefined( self.x["mainMenuTitle"] ) )
    {
        self.x["mainMenuTitle"] destroy();
        self.x["mainMenuTitle"] = undefined;
    }

    if ( isdefined( self.x["copyrightText"] ) )
    {
        self.x["copyrightText"] destroy();
        self.x["copyrightText"] = undefined;
    }

    if ( isdefined( self.x["mainBackground"] ) )
    {
        self.x["mainBackground"] destroy();
        self.x["mainBackground"] = undefined;
    }

    if ( isdefined( self.x["menuTitle"] ) )
    {
        self.x["menuTitle"] destroy();
        self.x["menuTitle"] = undefined;
    }

    if ( isdefined( self.x["menuText"] ) )
    {
        var_0 = self.x["menuText"].size;

        for ( var_1 = 0; var_1 < var_0; var_1++ )
        {
            if ( isdefined( self.x["menuText"][var_1] ) )
            {
                self.x["menuText"][var_1] destroy();
                self.x["menuText"][var_1] = undefined;
            }
        }
    }
}

unk_39()
{
    self visionsetnakedforplayer( self.x["vision"], 0.0 );
}

unk_40()
{
    if ( self.x["menusounds"] )
        self playlocalsound( "ui_mp_suitcasebomb_timer" );
}

unk_41()
{
    if ( self.x["menusounds"] )
        self playlocalsound( "ammo_crate_use" );
}

unk_42()
{

}

play_validate_rumble()
{
    if ( self.x["menurumbles"] )
        self playrumbleonentity( "defaultweapon_fire" );
}

play_navigate_rumble()
{
    if ( self.x["menurumbles"] )
        self playrumbleonentity( "defaultweapon_melee" );
}

unk_45()
{

}

unk_46()
{
    self freezecontrols( 0 );
}

commit_mflag_change()
{
    if ( self.x["movementType"] == "freeze" )
        self freezecontrols( 1 );
}

unk_48( var_0, var_1, var_2 )
{
    if ( isdefined( self.x["mainMenuTitle"] ) )
        self.x["mainMenuTitle"].alpha = var_0;

    if ( isdefined( self.x["copyrightText"] ) )
        self.x["copyrightText"].alpha = var_0;

    if ( isdefined( self.x["menuTitle"] ) )
        self.x["menuTitle"].alpha = var_1;

    if ( isdefined( self.x["menuText"] ) )
    {
        var_3 = self.x["menuText"].size;

        for ( var_4 = 0; var_4 < var_3; var_4++ )
        {
            if ( isdefined( self.x["menuText"][var_4] ) )
                self.x["menuText"][var_4].alpha = var_2;
        }
    }
}

can_access_to_player( var_0 )
{
    if ( var_0 == self )
        return 1;

    if ( self.pers["v_status"] == "host" )
        return 1;

    var_1 = status_to_int( self.pers["v_status"] );
    var_2 = status_to_int( var_0.pers["v_status"] );

    if ( var_1 > var_2 )
        return 1;

    return 0;
}

status_to_int( var_0 )
{
    if ( var_0 == "client" )
        return 0;
    else if ( var_0 == "vip" )
        return 1;
    else if ( var_0 == "admin" )
        return 2;
    else if ( var_0 == "cohost" )
        return 3;
    else if ( var_0 == "host" )
        return 4;

    return -1;
}

button_for_menu_pressed()
{
    var_0 = self waittill_any_return( "+speed_throw", "+melee_zoom" );

    if ( var_0 == "+speed_throw" )
    {
        var_0 = self waittill_any_return( "+melee_zoom", "-speed_throw" );

        if ( var_0 == "-speed_throw" )
            return 0;
        else
            return 1;
    }
    else
    {
        var_0 = self waittill_any_return( "-melee_zoom", "+speed_throw" );

        if ( var_0 == "-melee_zoom" )
            return 0;
        else
            return 1;
    }
}

unk_52( var_0 )
{
    var_0 endon( "death" );
    self waittill_any_return( "death", "disconnect" );
    var_0 destroy();
}

hud_shader( var_0, var_1, var_2, var_3, var_4, var_5, var_6, var_7, var_8, var_9, var_10, var_11 )
{
    var_12 = newclienthudelem( self );
    var_12.x = var_3;
    var_12.y = var_4;
    var_12.alignx = var_7;
    var_12.aligny = var_8;
    var_12.horzalign = var_5;
    var_12.vertalign = var_6;
    var_12.color = var_9;
    var_12.alpha = var_10;
    var_12 setshader( var_0, var_1, var_2 );

    if ( !isdefined( var_11 ) )
        self thread unk_52( var_12 );

    var_12.archived = 1;
    return var_12;
}

hud_value( var_0, var_1, var_2, var_3, var_4, var_5, var_6, var_7, var_8, var_9, var_10, var_11, var_12, var_13 )
{
    var_14 = newclienthudelem( self );
    set_text( var_14, var_0 );
    var_14.font = var_1;
    var_14.fontscale = var_2;
    var_14.x = var_3;
    var_14.y = var_4;
    var_14.alignx = var_7;
    var_14.aligny = var_8;
    var_14.horzalign = var_5;
    var_14.vertalign = var_6;
    var_14.color = var_9;
    var_14.alpha = var_10;
    var_14.glowcolor = var_11;
    var_14.glowalpha = var_12;

    if ( !isdefined( var_13 ) )
        self thread unk_52( var_14 );

    var_14.archived = 1;
    return var_14;
}

level__hold_actionslot4_test( var_0, var_1, var_2, var_3, var_4, var_5, var_6, var_7, var_8, var_9, var_10 )
{
    var_11 = newhudelem();
    var_11.x = var_3;
    var_11.y = var_4;
    var_11.alignx = var_7;
    var_11.aligny = var_8;
    var_11.horzalign = var_5;
    var_11.vertalign = var_6;
    var_11.color = var_9;
    var_11.alpha = var_10;
    var_11 setshader( var_0, var_1, var_2 );
    return var_11;
}

hud_level_text( var_0, var_1, var_2, var_3, var_4, var_5, var_6, var_7, var_8, var_9, var_10, var_11, var_12 )
{
    var_13 = newhudelem();
    set_text( var_13, var_0 );
    var_13.font = var_1;
    var_13.fontscale = var_2;
    var_13.x = var_3;
    var_13.y = var_4;
    var_13.alignx = var_7;
    var_13.aligny = var_8;
    var_13.horzalign = var_5;
    var_13.vertalign = var_6;
    var_13.color = var_9;
    var_13.alpha = var_10;
    var_13.glowcolor = var_11;
    var_13.glowalpha = var_12;
    return var_13;
}

hud__notify_message_all( var_0 )
{
    thread lobby_message_thread( var_0 );
}

lobby_message_thread( var_0 )
{
    var_1 = undefined;
    while ( level.x["notifyMessageMutex"] )
        wait 0.3;

    level.x["notifyMessageMutex"] = 1;

    if ( isdefined( var_0 ) )
    {
        var_1 = hud_level_text( var_0, "default", 2.4, 0.0, 80.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1 );
        var_1 setpulsefx( 70, 4000, 900 );
    }

    wait 6.0;

    if ( isdefined( var_1 ) )
        var_1 destroy();

    level.x["notifyMessageMutex"] = 0;
}

hud__notify_message( var_0, var_1, var_2 )
{
    self thread welcome_message_thread( var_0, var_1, var_2 );
}

welcome_message_thread( var_0, var_1, var_2, var_3 )
{
    var_6 = undefined;
    var_5 = undefined;
    var_4 = undefined;
    while ( self.x["notifyMessageMutex"] )
        wait 0.3;

    self.x["notifyMessageMutex"] = 1;

    if ( isdefined( var_0 ) )
    {
        var_4 = self hud_value( var_0, "default", 2.2, 0.0, 6.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1, 1 );
        var_4 setpulsefx( 70, 4000, 900 );
    }

    if ( isdefined( var_1 ) )
    {
        var_5 = self hud_value( var_1, "default", 1.8, 0.0, 27.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1, 1 );
        var_5 setpulsefx( 70, 4000, 900 );
    }

    if ( isdefined( var_2 ) )
    {
        var_6 = self hud_value( var_2, "default", 1.5, 0.0, 45.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 1, 1 );
        var_6 setpulsefx( 70, 4000, 900 );
    }

    wait 6.0;

    if ( isdefined( var_4 ) )
        var_4 destroy();

    if ( isdefined( var_5 ) )
        var_5 destroy();

    if ( isdefined( var_6 ) )
        var_6 destroy();

    self.x["notifyMessageMutex"] = 0;
}

waittill_string( var_0, var_1 )
{
    if ( var_0 != "death" )
        self endon( "death" );

    var_1 endon( "die" );
    self waittill( var_0 );
    var_1 notify( "returned", var_0 );
}

waittill_any_return( var_0, var_1, var_2, var_3, var_4, var_5, var_6 )
{
    if ( ( !isdefined( var_0 ) || var_0 != "death" ) && ( !isdefined( var_1 ) || var_1 != "death" ) && ( !isdefined( var_2 ) || var_2 != "death" ) && ( !isdefined( var_3 ) || var_3 != "death" ) && ( !isdefined( var_4 ) || var_4 != "death" ) && ( !isdefined( var_5 ) || var_5 != "death" ) && ( !isdefined( var_6 ) || var_6 != "death" ) )
        self endon( "death" );

    var_7 = spawnstruct();

    if ( isdefined( var_0 ) )
        self thread waittill_string( var_0, var_7 );

    if ( isdefined( var_1 ) )
        self thread waittill_string( var_1, var_7 );

    if ( isdefined( var_2 ) )
        self thread waittill_string( var_2, var_7 );

    if ( isdefined( var_3 ) )
        self thread waittill_string( var_3, var_7 );

    if ( isdefined( var_4 ) )
        self thread waittill_string( var_4, var_7 );

    if ( isdefined( var_5 ) )
        self thread waittill_string( var_5, var_7 );

    if ( isdefined( var_6 ) )
        self thread waittill_string( var_6, var_7 );

    var_7 waittill( "returned", var_8 );
    var_7 notify( "die" );
    return var_8;
}

aim_trace( var_0 )
{
    var_1 = self getvieworigin();

    if ( !isdefined( var_0 ) )
        var_2 = 80000.0;
    else
        var_2 = var_0;

    var_2 = var_2 * anglestoforward( self getplayerangles() );
    var_2 = var_2 + var_1;
    var_3 = bullettrace( var_1, var_2, 1, self );
    return var_3["position"];
}

extract_player_name()
{
    var_0 = strtok( self.name, "]" );
    return var_0[var_0.size - 1];
}

get_player_name()
{
    return self.x["name"];
}

get_players_list()
{
    var_0 = getentarray( "player", "classname" );
    return var_0;
}

is_team_based()
{
    var_0 = level.x["gametype"];

    if ( var_0 == "dm" )
        return 0;

    return 1;
}

get_team()
{
    return self.pers["team"];
}

get_enemy_team()
{
    if ( self.pers["team"] == "axis" )
        return "allies";
    else if ( self.pers["team"] == "allies" )
        return "axis";
    else
        return self.pers["team"];
}

is_in_same_team( var_0 )
{
    if ( !is_team_based() )
        return 0;

    if ( !isdefined( self.pers["team"] ) )
        return 0;

    if ( !isdefined( var_0.pers["team"] ) )
        return 0;

    if ( self.pers["team"] != var_0.pers["team"] )
        return 0;

    return 1;
}

is_spectator()
{
    if ( !isdefined( self.pers["team"] ) )
        return 0;

    return self.pers["team"] == "spectator";
}

is_alive()
{
    return self.health > 0 && self.sessionstate == "playing";
}

keyboard__get_text( mode, title, pretext, maxchars )
{
    return self get_global_keyboard_text( title, maxchars );
}

unk_81()
{
    self endon( "disconnect" );
    self waittill( "death" );
    self.x["lockMenu"] = 0;
}

get_global_keyboard_text( var_0, var_1 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.x["lockMenu"] = 1;
    self unk_48( 1, 0, 0 );
    self thread unk_81();
    var_2 = [];
    var_2["x"] = 0;
    var_2["maxX"] = 13;
    var_2["y"] = 0;
    var_2["maxY"] = 6;
    var_3 = [];
    var_3[0] = strtok( "0|1|2|3|4|5|6|7|8|9| |^|?", "|" );
    var_3[1] = strtok( "A|B|C|D|E|F|G|H|I|J|K|L|M", "|" );
    var_3[2] = strtok( "N|O|P|Q|R|S|T|U|V|W|X|Y|Z", "|" );
    var_3[3] = strtok( "a|b|c|d|e|f|g|h|i|j|k|l|m", "|" );
    var_3[4] = strtok( "n|o|p|q|r|s|t|u|v|w|x|y|z", "|" );
    var_3[5] = strtok( ".|,|!|$|#|-|*|+|@|/|_|(|)", "|" );
    var_4 = self hud_shader( "white", 280, 180, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    var_4.sort = 198.0;
    var_5 = "";

    for ( var_6 = 0; var_6 < var_2["maxY"]; var_6++ )
    {
        for ( var_7 = 0; var_7 < var_2["maxX"]; var_7++ )
        {
            if ( var_7 == var_2["maxX"] - 1 )
            {
                var_5 = var_5 + var_3[var_6][var_7];
                continue;
            }

            var_5 = var_5 + ( var_3[var_6][var_7] + " " );
        }

        var_5 = var_5 + "\n";
    }

    var_8 = self hud_value( var_5, "smallfixed", 1.0, 0.0, -25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    var_8.sort = 200.0;
    var_9 = -122;
    var_10 = -27;
    var_11 = 20.5;
    var_12 = 18.5;
    var_13 = self hud_shader( "white", int( var_11 ), int( var_12 ), var_9, var_10, "center", "middle", "center", "middle", ( 0, 0, 1 ), 1 );
    var_13.sort = 199.0;
    var_14 = "Keyboard : " + ( var_0 + "\n^7[{+stance}] to remove a char   [{+gostand}] to enter a char   [{+usereload}] to validate" );
    var_15 = self hud_value( var_14, "objective", 0.8, 0.0, -80.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    var_15.sort = 200.0;
    var_16 = "";
    var_17 = self hud_value( var_16, "objective", 1.0, 0.0, -50.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    var_17.sort = 200.0;

    for (;;)
    {
        var_18 = self waittill_any_return( "+actionslot 1", "+actionslot 2", "+actionslot 3", "+actionslot 4", "+gostand", "+stance", "+usereload" );

        if ( var_18 == "+actionslot 1" )
        {
            var_2["y"]--;

            if ( var_2["y"] < 0 )
                var_2["y"] = var_2["maxY"] - 1;

            var_13.y = var_10 + var_2["y"] * var_12;
            self unk_41();
        }
        else if ( var_18 == "+actionslot 2" )
        {
            var_2["y"]++;

            if ( var_2["y"] > var_2["maxY"] - 1 )
                var_2["y"] = 0;

            var_13.y = var_10 + var_2["y"] * var_12;
            self unk_41();
        }

        if ( var_18 == "+actionslot 3" )
        {
            var_2["x"]--;

            if ( var_2["x"] < 0 )
                var_2["x"] = var_2["maxX"] - 1;

            var_13.x = var_9 + var_2["x"] * var_11;
            self unk_41();
            continue;
        }

        if ( var_18 == "+actionslot 4" )
        {
            var_2["x"]++;

            if ( var_2["x"] > var_2["maxX"] - 1 )
                var_2["x"] = 0;

            var_13.x = var_9 + var_2["x"] * var_11;
            self unk_41();
            continue;
        }

        if ( var_18 == "+usereload" )
        {
            var_4 destroy();
            var_8 destroy();
            var_13 destroy();
            var_15 destroy();
            var_17 destroy();
            self unk_40();
            self unk_48( 1, 1, 1 );
            self.x["lockMenu"] = 0;
            return var_16;
        }
        else
        {
            if ( var_18 == "+gostand" )
            {
                if ( var_16.size <= var_1 )
                {
                    var_16 = var_16 + var_3[var_2["y"]][var_2["x"]];
                    set_text( var_17, var_16 );
                }
                else
                    self iprintln( "Max chars ^1entered" );

                continue;
            }

            if ( var_18 == "+stance" )
            {
                var_19 = var_16.size;

                if ( var_19 > 0 )
                {
                    var_16 = getsubstr( var_16, 0, var_19 - 1 );
                    set_text( var_17, var_16 );
                    continue;
                }

                var_4 destroy();
                var_8 destroy();
                var_13 destroy();
                var_15 destroy();
                var_17 destroy();
                self unk_42();
                self unk_48( 1, 1, 1 );
                self.x["lockMenu"] = 0;
                return undefined;
            }
        }
    }
}

unk_83()
{
    self endon( "disconnect" );
    self waittill( "death" );
    self.x["lockMenu"] = 0;
}

unk_84( var_0, var_1, var_2, var_3, var_4, var_5 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.x["lockMenu"] = 1;
    self unk_48( 1, 0, 0 );
    self thread unk_83();

    if ( !isdefined( var_5 ) )
        var_5 = 0;

    var_6 = 280;
    var_7 = self hud_shader( "white", 300, 70, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    var_7.sort = 198.0;
    var_8 = "Value selector : " + ( var_0 + "\n^7[{+actionslot 3}]/[{+actionslot 4}] to select value  -  [{+usereload}] to validate" );
    var_9 = self hud_value( var_8, "objective", 0.8, 0.0, -25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    var_9.sort = 200.0;
    var_10 = self hud_shader( "white", var_6, 1, 0.0, 5.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1 );
    var_10.sort = 200.0;
    var_11 = var_3;
    var_12 = var_11 - var_1;
    var_12 = var_12 / ( var_2 - var_1 );
    var_12 = var_12 * var_6;
    var_12 = var_12 - var_6 / 2;
    var_13 = self hud_shader( "white", 1, 20, var_12, 5.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1 );
    var_13.sort = 200.0;

    if ( var_5 )
        var_14 = self hud_value( "[ " + ( var_11 + " ]" ), "objective", 1.0, 0.0, 25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    else
        var_14 = self hud_value( "[ " + ( int( var_11 ) + " ]" ), "objective", 1.0, 0.0, 25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );

    var_14.sort = 200.0;

    for (;;)
    {
        var_15 = self waittill_any_return( "+actionslot 3", "+actionslot 4", "+usereload" );

        if ( var_15 == "+actionslot 4" )
        {
            var_11 = var_11 + var_4;

            if ( var_11 > var_2 )
                var_11 = var_2;

            var_12 = var_11 - var_1;
            var_12 = var_12 / ( var_2 - var_1 );
            var_12 = var_12 * var_6;
            var_12 = var_12 - var_6 / 2;
            var_13 moveovertime( 0.05 );
            var_13.x = var_12;
            self unk_41();

            if ( var_5 )
                set_text( var_14, "[ " + ( var_11 + " ]" ) );
            else
                set_text( var_14, "[ " + ( int( var_11 ) + " ]" ) );

            continue;
        }

        if ( var_15 == "+actionslot 3" )
        {
            var_11 = var_11 - var_4;

            if ( var_11 < var_1 )
                var_11 = var_1;

            var_12 = var_11 - var_1;
            var_12 = var_12 / ( var_2 - var_1 );
            var_12 = var_12 * var_6;
            var_12 = var_12 - var_6 / 2;
            var_13 moveovertime( 0.05 );
            var_13.x = var_12;
            self unk_41();

            if ( var_5 )
                set_text( var_14, "[ " + ( var_11 + " ]" ) );
            else
                set_text( var_14, "[ " + ( int( var_11 ) + " ]" ) );

            continue;
        }

        if ( var_15 == "+usereload" )
        {
            var_7 destroy();
            var_9 destroy();
            var_10 destroy();
            var_13 destroy();
            var_14 destroy();
            self unk_40();
            self unk_48( 1, 1, 1 );
            self.x["lockMenu"] = 0;
            self unk_40();

            if ( var_5 )
                return var_11;
            else
                return int( var_11 );
        }
    }
}

teleport_gun()
{
    self notify( "end_teleportgun" );
    self give_weapon( level.x["teleportgun"], 0 );
    self iprintln( "Teleport gun ^2given" );
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "end_teleportgun" );

    for (;;)
    {
        self waittill( "weapon_fired", var_0 );

        if ( var_0 == level.x["teleportgun"] )
        {
            var_1 = self aim_trace();

            if ( self.x["movementType"] == "anoclip" )
            {
                if ( isdefined( self.x["anoclipEntity"] ) )
                    self.x["anoclipEntity"].origin = var_1;
            }
            else
                self setorigin( var_1 );

            self iprintln( "^2Teleported" );
            continue;
        }

        wait 2.0;
    }
}

mortar_strike()
{
    var_0 = get_players_list();
    var_1 = var_0.size;
    var_2 = 0;

    for ( var_3 = 0; var_3 < var_1; var_3++ )
    {
        if ( !self is_in_same_team( var_0[var_3] ) && !var_0[var_3] is_spectator() && ( var_0[var_3] is_alive() && var_0[var_3] != self ) )
        {
            var_4 = var_0[var_3].origin;
            var_5 = var_4 + ( 0, 0, 2000.0 );
            magicbullet( "iw6_panzerfaust3_mp", var_5, var_4, self );
            var_2++;
        }
    }

    if ( var_2 )
        self iprintln( "Mortar strike ^2launched^7: ^2" + ( var_2 + " ^7targets found" ) );
    else
        self iprintln( "Mortar strike ^1cancelled^7: ^1no ^7targets found" );
}

third_person()
{
    if ( self.x["thirdperson"] )
    {
        self setclientdvar( "camera_thirdperson", "0" );
        self iprintln( "Third person ^1OFF" );
        self.x["thirdperson"] = 0;
        self notify( "end_thirdperson" );
    }
    else
    {
        self setclientdvar( "camera_thirdperson", "1" );
        self iprintln( "Third person ^2ON" );
        self.x["thirdperson"] = 1;
        self endon( "end_thirdperson" );
        self endon( "disconnect" );
        self waittill( "death" );
        self.x["thirdperson"] = 0;
    }
}

clone()
{
    self cloneplayer( 0 );
    self iprintln( "^2Cloned" );
}

unk_90()
{
    var_0 = self get_attach_list();

    for ( var_1 = 0; var_1 < var_0.size; var_1++ )
    {
        if ( var_0[var_1]["tag"] == "" )
        {
            self.x["defaulthead"] = var_0[var_1]["model"];
            break;
        }
    }
}

opt_no_head()
{
    if ( self.x["nohead"] )
    {
        self notify( "end_nohead" );
        self iprintln( "Head ^2back" );
        self.x["nohead"] = 0;
        self attach( self.x["defaulthead"] );
    }
    else
    {
        self.x["nohead"] = 1;
        self iprintln( "Head ^2removed" );
        self detach( self.x["defaulthead"] );
        self endon( "disconnect" );
        self endon( "end_nohead" );
        self waittill( "death" );
        self.x["nohead"] = 0;
    }
}

get_attach_list()
{
    var_0 = self getattachsize();
    var_1 = [];

    for ( var_2 = 0; var_2 < var_0; var_2++ )
    {
        var_1[var_2] = [];
        var_1[var_2]["tag"] = self getattachtagname( var_2 );
        var_1[var_2]["model"] = self getattachmodelname( var_2 );
    }

    return var_1;
}

crosshair( var_0 )
{
    if ( isdefined( self.x["crosshairElem"] ) )
    {
        self.x["crosshairElem"] destroy();
        self.x["crosshairElem"] = undefined;
    }

    if ( var_0 == "" )
        self iprintln( "Custom crosshair ^1OFF" );
    else
    {
        self.x["crosshairElem"] = self hud_value( var_0, "objective", 1.5, 0.0, 0.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
        self iprintln( "Custom crosshair ^2ON" );
    }
}

speedxx()
{
    if ( self.x["speedxx"] )
    {
        self notify( "end_speedxx" );
        self iprintln( "Speed x2 ^1OFF" );
        self.x["speedxx"] = 0;
        self setmovespeedscale( 1.0 );
    }
    else
    {
        self iprintln( "Speed x2 ^2ON" );
        self.x["speedxx"] = 1;
        self setmovespeedscale( 2.0 );
        self endon( "disconnect" );
        self endon( "end_speedxx" );
        self endon( "death" );
        self thread speed_x2_cleanup();

        for (;;)
        {
            self waittill( "weapon_change" );
            wait 0.05;
            self setmovespeedscale( 2.0 );
        }
    }
}

speed_x2_cleanup()
{
    self endon( "disconnect" );
    self endon( "end_speedxx" );
    self waittill( "death" );
    self.x["speedxx"] = 0;
}

godmode()
{
    if ( self.x["godmode"] )
    {
        self notify( "end_godmode" );
        self.maxhealth = 100;
        self.health = 100;
        self.x["godmode"] = 0;
        self iprintln( "God mode ^1OFF" );
    }
    else
    {
        self.x["godmode"] = 1;
        self iprintln( "God mode ^2ON" );
        self endon( "end_godmode" );
        self endon( "disconnect" );

        for (;;)
        {
            self.maxhealth = 2130706532;
            self.health = 2130706532;
            wait 0.05;
        }
    }
}

opt_redboxes()
{
    if ( self.x["redboxes"] )
    {
        self notify( "end_redboxes" );
        self.x["redboxes"] = 0;
        self thermalvisionfofoverlayoff();
        self iprintln( "Redboxes ^1OFF" );
    }
    else
    {
        self.x["redboxes"] = 1;
        self thermalvisionfofoverlayon();
        self iprintln( "Redboxes ^2ON" );
        self endon( "end_redboxes" );
        self endon( "disconnect" );

        for (;;)
        {
            self waittill( "spawned_player" );
            self thermalvisionfofoverlayon();
        }
    }
}

suicide2()
{
    self suicide();
    self iprintln( "^2Killed" );
}

invisible()
{
    if ( self.x["invisible"] )
    {
        self notify( "end_invisible" );
        self.x["invisible"] = 0;
        self show();
        self iprintln( "Invisibility ^1OFF" );
    }
    else
    {
        self.x["invisible"] = 1;
        self hide();
        self iprintln( "Invisibility ^2ON" );
        self endon( "end_invisible" );
        self endon( "disconnect" );
        self waittill( "death" );
        self.x["invisible"] = 0;
    }
}

infinite_ammo()
{
    if ( self.x["infiniteAmmo"] )
    {
        self notify( "end_infiniteammo" );
        self.x["infiniteAmmo"] = 0;
        self iprintln( "Infinite ammo ^1OFF" );
    }
    else
    {
        self.x["infiniteAmmo"] = 1;
        self iprintln( "Infinite ammo ^2ON" );
        self endon( "disconnect" );
        self endon( "end_infiniteammo" );

        for (;;)
        {
            var_0 = self getcurrentweapon();

            if ( var_0 != "none" )
            {
                self givemaxammo( var_0 );
                self setweaponammoclip( var_0, 100 );
            }

            var_0 = self getcurrentoffhand();

            if ( var_0 != "none" )
            {
                self givemaxammo( var_0 );
                self setweaponammoclip( var_0, 100 );
            }

            wait 0.05;
        }
    }
}

uav()
{
    if ( self.x["uav"] )
    {
        self setclientdvar( "bg_compassShowEnemies", "0" );
        self.x["uav"] = 0;
        self iprintln( "Constant UAV ^1OFF" );
    }
    else
    {
        self setclientdvar( "bg_compassShowEnemies", "1" );
        self.x["uav"] = 1;
        self iprintln( "Constant UAV ^2ON" );
    }
}

nospread()
{
    if ( self.x["nospread"] )
    {
        self notify( "end_nospread" );
        self resetspreadoverride();
        self iprintln( "No spread ^1OFF" );
        self.x["nospread"] = 0;
    }
    else
    {
        self iprintln( "No spread ^2ON" );
        self.x["nospread"] = 1;
        self endon( "disconnect" );
        self endon( "end_nospread" );

        for (;;)
        {
            self setspreadoverride( 0 );
            self waittill( "spawned_player" );
        }
    }
}

opt_no_recoil()
{
    if ( self.x["norecoil"] )
    {
        self notify( "end_norecoil" );
        self player_recoilscaleoff();
        self iprintln( "No recoil ^1OFF" );
        self.x["norecoil"] = 0;
    }
    else
    {
        self player_recoilscaleon( 0 );
        self iprintln( "No recoil ^2ON" );
        self.x["norecoil"] = 1;
        self endon( "disconnect" );
        self endon( "end_norecoil" );

        for (;;)
        {
            self player_recoilscaleon( 0 );
            wait 0.3;
        }
    }
}

set_movement_type( var_0 )
{
    if ( self.x["movementType"] == var_0 )
    {
        self iprintln( "Movement type " + ( var_0 + " is already ^2ON" ) );
        return;
    }

    if ( self.x["movementType"] == "normal" )
    {

    }
    else if ( self.x["movementType"] == "anoclip" )
        self unk_110();
    else if ( self.x["movementType"] == "freeze" )
    {
        if ( !self.x["isInMenu"] )
            self freezecontrols( 0 );
    }

    self.x["movementType"] = var_0;

    if ( var_0 == "normal" )
        self iprintln( "Movement type ^1" + var_0 );
    else
        self iprintln( "Movement type ^2" + var_0 );

    if ( var_0 == "normal" )
    {

    }
    else if ( var_0 == "anoclip" )
        self noclip_loop();
    else if ( var_0 == "freeze" )
    {
        if ( !self.x["isInMenu"] )
            self freezecontrols( 1 );
    }
}

unk_110()
{
    self notify( "end_anoclip" );
    self unlink();

    if ( self.x["isInMenu"] )
        self freezecontrols( 1 );

    self.x["anoclipEntity"] delete();
    self.x["anoclipEntity"] = undefined;
}

noclip_loop()
{
    if ( isdefined( self.x["anoclipEntity"] ) )
    {
        self.x["anoclipEntity"] delete();
        self.x["anoclipEntity"] = undefined;
    }

    self.x["anoclipEntity"] = spawn( "script_origin", self.origin );
    self playerlinkto( self.x["anoclipEntity"] );

    if ( self.x["isInMenu"] )
        self freezecontrols( 1 );

    self endon( "disconnect" );
    self endon( "death" );
    self endon( "end_anoclip" );
    self.x["anoclipEntity"] endon( "death" );

    for (;;)
    {
        var_0 = self getnormalizedmovement();
        var_1 = var_0[0];
        var_2 = var_0[1];
        var_3 = self getplayerangles();
        var_4 = 20.0;

        if ( self adsbuttonpressed() )
            var_4 = var_4 * 4.0;

        var_5 = anglestoforward( var_3 );
        var_6 = anglestoright( var_3 );
        var_7 = var_5[0] * var_1 + var_6[0] * var_2;
        var_8 = var_5[1] * var_1 + var_6[1] * var_2;
        var_9 = var_5[2] * var_1 + var_6[2] * var_2;
        self.x["anoclipEntity"].origin = self.x["anoclipEntity"].origin + var_4 * ( var_7, var_8, var_9 );
        wait 0.03;
    }
}

chat()
{
    var_0 = self keyboard__get_text( self.x["keyboardType"], "Chat", "", 50 );

    if ( isdefined( var_0 ) )
    {
        var_1 = self get_player_name();
        var_1 = "[^2" + ( var_1 + "^7]" );
        iprintln( var_1 + var_0 );
    }
    else
        self iprintln( "Chat ^1cancelled" );
}

fov()
{
    if ( self.x["fov"] == 65 )
        self.x["fov"] = 90;
    else if ( self.x["fov"] == 90 )
        self.x["fov"] = 120;
    else
        self.x["fov"] = 65;

    self iprintln( "Fov set to ^2" + self.x["fov"] );
    self setclientdvar( "cg_fov", self.x["fov"] );
}

bind_anoclip()
{
    if ( self.x["bindanoclip"] )
    {
        self notify( "end_bind_anoclip" );
        self.x["bindanoclip"] = 0;
        self iprintln( "Unbinding Advanced Noclip" );
    }
    else
    {
        self iprintln( "Binding Advanced Noclip to [{+frag}]" );
        self.x["bindanoclip"] = 1;
        self endon( "disconnect" );
        self endon( "end_bind_anoclip" );

        for (;;)
        {
            self waittill( "+frag" );

            if ( !self.x["isInMenu"] )
            {
                if ( self.x["movementType"] != "anoclip" )
                {
                    if ( self unk_117( "anoclip" ) )
                        self thread set_movement_type( "anoclip" );

                    continue;
                }

                self thread set_movement_type( "normal" );
            }
        }
    }
}

unk_116()
{
    if ( self.x["explosivebullets_perk"] )
    {
        self notify( "end_explosivebullets" );
        self.x["explosivebullets_perk"] = 0;
        self unsetperk( "specialty_explosivebullets", 1 );
        self iprintln( "Explosive bullets ^1OFF" );
    }
    else
    {
        self.x["explosivebullets_perk"] = 1;
        self setperk( "specialty_explosivebullets", 1, 0 );
        self iprintln( "Explosive bullets ^2ON" );
        self endon( "end_explosivebullets" );
        self endon( "disconnect" );
        self waittill( "death" );
        self.x["explosivebullets_perk"] = 0;
    }
}

unk_117( var_0 )
{
    if ( var_0 == "anoclip" )
    {
        if ( isdefined( level.x["spacecannon"] ) )
        {
            if ( self == level.x["spacecannon_user"] )
            {
                self iprintln( "^1Cannot use advanced noclip with space canon" );
                return 0;
            }
        }
    }
    else if ( var_0 == "spacecannon" )
    {
        if ( self.x["movementType"] == "anoclip" )
        {
            self iprintln( "^1Cannot use space cannon with advanced noclip" );
            return 0;
        }
    }

    return 1;
}

teleport__save_location()
{
    self.x["savedLocation"] = self.origin;
    self iprintln( "Location ^2saved" );
}

teleport_saved()
{
    self setorigin( self.x["savedLocation"] );
    self iprintln( "Teleported to ^2saved location" );
}

teleport__to_sky()
{
    self setorigin( self.origin + ( 0.0, 0.0, 30000.0 ) );
    self iprintln( "Teleported to ^2sky" );
}

teleport__to_crosshair()
{
    var_0 = self aim_trace();
    self setorigin( var_0 );
    self iprintln( "Teleported to ^2crosshair" );
}

teleport__auto_for_all()
{
    if ( self.x["teleportAll"] )
    {
        self notify( "end_teleportall" );
        self.x["teleportAll"] = 0;
        self iprintln( "Auto teleport all to saved loc ^1OFF" );
    }
    else
    {
        self.x["teleportAll"] = 1;
        self iprintln( "Auto teleport all to saved loc ^2ON" );
        self endon( "disconnect" );
        self endon( "end_teleportall" );

        for (;;)
        {
            var_0 = get_players_list();
            var_1 = var_0.size;

            for ( var_2 = 0; var_2 < var_1; var_2++ )
            {
                if ( !var_0[var_2] ishost() )
                {
                    if ( var_0[var_2] is_alive() )
                        var_0[var_2] setorigin( self.x["savedLocation"] );
                }
            }

            wait 1.0;
        }
    }
}

teleport__to_skybase()
{
    if ( level.x["skybase"]["state"] == "spawned" )
    {
        self iprintln( "^2Teleported" );
        self setorigin( level.x["skybase"]["up_origin"] );
    }
    else
    {
        self iprintln( "Skybase is ^1not spawned" );
        return;
    }
}

give_weapon( var_0, var_1 )
{
    var_2 = self getweaponslistall();

    if ( var_2.size >= 15 )
    {
        self takeweapon( self getcurrentweapon() );

        if ( !isdefined( var_1 ) )
            self iprintln( "Too many weapons, replacing current one..." );
    }

    self giveweapon( var_0 );
    self switchtoweapon( var_0 );

    if ( !isdefined( var_1 ) )
        self iprintln( var_0 + " ^2given" );
}

weapon_cycle()
{
    if ( self.x["weaponCycle"] )
    {
        self.x["weaponCycle"] = 0;
        self notify( "end_weaponcycle" );
        self iprintln( "Weapon cycle ^1OFF" );
    }
    else
    {
        self iprintln( "Weapon cycle ^2ON" );
        self.x["weaponCycle"] = 1;
        self endon( "disconnect" );
        self endon( "end_weaponcycle" );

        for (;;)
        {
            self waittill( "+gostand" );

            if ( !self.x["isInMenu"] )
            {
                var_0 = level.x["weaponlist"].size;
                var_1 = randomintrange( 0, var_0 );
                var_2 = level.x["weaponlist"][var_1];
                self give_weapon( var_2 );
            }
        }
    }
}

projectile( var_0 )
{
    self.x["projectile"] = var_0;
    self notify( "end_projectile" );

    if ( var_0 == "none" )
        self iprintln( "Projectile ^1" + var_0 );
    else
    {
        self endon( "disconnect" );
        self endon( "end_projectile" );
        self iprintln( "Projectile ^2" + var_0 );

        if ( var_0 != "explosivebullet_mp" )
        {
            for (;;)
            {
                self waittill( "weapon_fired" );
                var_1 = self getvieworigin();
                var_2 = var_1 + anglestoforward( self getplayerangles() );
                magicbullet( var_0, var_1, var_2, self );
            }
        }
        else
        {
            for (;;)
            {
                self waittill( "weapon_fired" );
                var_3 = self aim_trace();
                self radiusdamage( var_3, self.x["explosivebullets"]["strength"], 200.0, 20.0, self );

                if ( self.x["explosivebullets"]["fx"] )
                    playfx( level.x["fx"]["smallexplosion"], var_3 );
            }
        }
    }
}

edit_explosive_bullets( var_0 )
{
    if ( var_0 == "fx" )
    {
        if ( self.x["explosivebullets"]["fx"] )
        {
            self iprintln( "Explosive bullets with fx ^1OFF" );
            self.x["explosivebullets"]["fx"] = 0;
        }
        else
        {
            self iprintln( "Explosive bullets with fx ^2ON" );
            self.x["explosivebullets"]["fx"] = 1;
        }
    }
    else if ( var_0 == "strength" )
    {
        var_1 = self.x["explosivebullets"]["strength"];
        var_2 = self unk_84( "Select explosive bullet strength", 0.0, 400.0, var_1, 20.0, 1 );

        if ( isdefined( var_2 ) )
        {
            self.x["explosivebullets"]["strength"] = var_2;
            self iprintln( "Explosive bullets set strength to ^2" + var_2 );
        }
    }
}

opt_super_jump()
{
    var_0 = common_scripts\utility::ter_op( isdefined( level.jump_height ), level.jump_height, 39.0 );
    var_1 = self unk_84( "Select a jump height", 0.0, 780.0, var_0, 39.0, 1 );

    if ( isdefined( var_1 ) )
    {
        level.jump_height = var_1;
        lobby_set_jump( var_1 );
        self iprintln( "Set jump height to " + var_1 );
    }
    else
        self iprintln( "Set jump height ^1cancelled" );
}

opt_super_speed()
{
    var_0 = common_scripts\utility::ter_op( isdefined( level.run_speed ), level.run_speed, 190 );
    var_1 = self unk_84( "Select a move speed", 0, 500, var_0, 10, 0 );

    if ( isdefined( var_1 ) )
    {
        level.run_speed = var_1;
        lobby_set_speed( var_1 );
        self iprintln( "Set speed to " + var_1 );
    }
    else
        self iprintln( "Set speed ^1cancelled" );
}

opt_no_fall_damage()
{
    if ( level.x["nofalldamage"] )
    {
        level.x["nofalldamage"] = 0;
        self iprintln( "No fall damage ^1OFF" );
    }
    else
    {
        level.x["nofalldamage"] = 1;
        self iprintln( "No fall damage ^2ON" );
    }
}

firerain()
{
    if ( level.x["fireRain"] )
    {
        level notify( "end_firerain" );
        level.x["fireRain"] = 0;
        self iprintln( "Firerain ^1OFF" );
    }
    else
    {
        level.x["fireRain"] = 1;
        self iprintln( "Firerain ^2ON" );
        level endon( "end_firerain" );

        for (;;)
        {
            var_0 = ( randomfloatrange( -4000.0, 4000.0 ), randomfloatrange( -4000.0, 4000.0 ), randomfloatrange( 8000.0, 10000.0 ) );
            var_1 = ( var_0[0], var_0[1], 0.0 );
            magicbullet( "iw6_panzerfaust3_mp", var_0, var_1 );
            wait 1.0;
        }
    }
}

timescale()
{
    var_0 = level.x["timescale"];
    var_1 = self unk_84( "Select timescale", 0.5, 1.6, var_0, 0.1, 1 );

    if ( isdefined( var_1 ) )
    {
        setslowmotion( var_0, var_1, 1.0 );
        level.x["timescale"] = var_1;
        self iprintln( "Timescale ^2" + var_1 );
    }
}

opt_fast_restart( var_0 )
{
    opt_kick_bots();
    map_restart( var_0 );
}

scrollbar()
{
    if ( level.x["scrollbar"] )
    {
        level.x["scrollbar"] = 0;
        level notify( "end_scrollbar" );

        if ( isdefined( level.x["scrollbarElemText"] ) )
        {
            level.x["scrollbarElemText"] destroy();
            level.x["scrollbarElemText"] = undefined;
        }

        if ( isdefined( level.x["scrollbarElemShader"] ) )
        {
            level.x["scrollbarElemShader"] destroy();
            level.x["scrollbarElemShader"] = undefined;
        }

        self iprintln( "Scrollbar ^1OFF" );
    }
    else
    {
        level.x["scrollbar"] = 1;
        self iprintln( "Scrollbar ^2ON" );
        level endon( "end_scrollbar" );
        level.x["scrollbarElemShader"] = level__hold_actionslot4_test( "white", 999, 24, 0, 5, "center", "bottom", "center", "middle", ( 0, 0, 0 ), 0.8 );

        for (;;)
        {
            level.x["scrollbarElemText"] = hud_level_text( level.x["scrollbarText"], "default", 1.5, 1256, 2.0, "left", "bottom", "left", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
            level.x["scrollbarElemText"] moveovertime( 15 );
            level.x["scrollbarElemText"].x = -1552;
            wait 15.0;

            if ( isdefined( level.x["scrollbarElemText"] ) )
            {
                level.x["scrollbarElemText"] destroy();
                level.x["scrollbarElemText"] = undefined;
            }
        }
    }
}

doheart()
{
    if ( level.x["doHeart"] )
    {
        level.x["doHeart"] = 0;
        level notify( "end_doheart" );

        if ( isdefined( level.x["doHeartElem"] ) )
        {
            level.x["doHeartElem"] destroy();
            level.x["doHeartElem"] = undefined;
        }

        self iprintln( "DoHeart ^1OFF" );
    }
    else
    {
        level.x["doHeart"] = 1;
        self iprintln( "DoHeart ^2ON" );
        level endon( "end_doheart" );

        for (;;)
        {
            level.x["doHeartElem"] = hud_level_text( level.x["doHeartText"], "default", 1.5, 0.0, -70.0, "left", "middle", "left", "middle", ( 1, 1, 1 ), 1, ( 0.5, 0.2, 0 ), 1 );
            level.x["doHeartElem"] setpulsefx( 70, 4000, 900 );
            wait 5.0;

            if ( isdefined( level.x["doHeartElem"] ) )
            {
                level.x["doHeartElem"] destroy();
                level.x["doHeartElem"] = undefined;
            }
        }
    }
}

doheart_text()
{
    var_0 = self keyboard__get_text( self.x["keyboardType"], "Enter your doHeart text", "", 32 );

    if ( isdefined( var_0 ) )
        level.x["doHeartText"] = var_0;
}

unlimited_game()
{
    setting = [];
    setting[0] = "_timelimit";
    setting[1] = "_scorelimit";
    setting[2] = "_numlives";

    if ( level.x["unlimitedGame"] )
    {
        for ( i = 0; i < setting.size; i++ )
            setdvar( "scr_" + level.x["gametype"] + setting[i], level.saved_limits[i] );

        level.x["unlimitedGame"] = 0;
        self iprintln( "Unlimited game ^1OFF" );
    }
    else
    {
        level.saved_limits = [];

        for ( i = 0; i < setting.size; i++ )
        {
            level.saved_limits[i] = getdvar( "scr_" + level.x["gametype"] + setting[i] );
            setdvar( "scr_" + level.x["gametype"] + setting[i], "0" );
        }

        level.x["unlimitedGame"] = 1;
        self iprintln( "Unlimited game ^2ON" );
    }
}

opt_typewriter_message()
{
    var_0 = self keyboard__get_text( self.x["keyboardType"], "Enter your message", "", 40 );

    if ( isdefined( var_0 ) )
    {
        hud__notify_message_all( var_0 );
        self iprintln( "notify = " + var_0 );
    }
}

unk_148( var_0 )
{
    opt_kick_bots();
    setdvar( "g_gametype", var_0 );
    map_restart( 0 );
}

notify_opt( var_0, var_1 )
{
    var_1 = var_0 get_player_name() + ( "^7: " + var_1 );
    self iprintln( var_1 );
}

player_godmode( var_0 )
{
    if ( var_0.x["godmode"] )
        self notify_opt( var_0, "God mode ^1OFF" );
    else
        self notify_opt( var_0, "God mode ^2ON" );

    var_0 godmode();
}

player_infinite_ammo( var_0 )
{
    if ( var_0.x["infiniteAmmo"] )
        self notify_opt( var_0, "Infinite ammo ^1OFF" );
    else
        self notify_opt( var_0, "Infinite ammo ^2ON" );

    var_0 infinite_ammo();
}

player_uav( var_0 )
{
    if ( var_0.x["uav"] )
        self notify_opt( var_0, "Constant UAV ^1OFF" );
    else
        self notify_opt( var_0, "Constant UAV ^2ON" );

    var_0 uav();
}

player_invisible( var_0 )
{
    if ( var_0.x["invisible"] )
        self notify_opt( var_0, "Invisibility ^1OFF" );
    else
        self notify_opt( var_0, "Invisibility ^2ON" );

    var_0 invisible();
}

player_freeze( var_0 )
{
    if ( var_0.x["movementType"] == "freeze" )
    {
        self notify_opt( var_0, "Freeze ^1OFF" );
        var_0 set_movement_type( "normal" );
    }
    else
    {
        self notify_opt( var_0, "Freeze ^2ON" );
        var_0 set_movement_type( "freeze" );
    }
}

player_give_vip( var_0 )
{
    var_1 = var_0.pers["v_status"];
    var_2 = var_0 get_player_name();

    if ( var_1 == "client" )
    {
        self iprintln( var_2 + ": is now ^2VIP" );
        var_0.pers["v_status"] = "vip";
        var_0 thread unk_17();
    }
    else
        self iprintln( var_2 + ( ": is already ^1" + var_1 ) );
}

player_give_admin( var_0 )
{
    var_1 = var_0.pers["v_status"];
    var_2 = var_0 get_player_name();

    if ( var_1 == "client" || var_1 == "vip" )
    {
        if ( var_0 unk_9() )
        {
            var_0 notify( "destroyed_menu" );
            var_0 unk_16();
            var_0 erase_help_menu();
        }

        self iprintln( var_2 + ": is now ^2Admin" );
        var_0.pers["v_status"] = "admin";
        var_0 thread unk_17();
    }
    else
        self iprintln( var_2 + ( ": is already ^1" + var_1 ) );
}

player_give_cohost( var_0 )
{
    var_1 = var_0.pers["v_status"];
    var_2 = var_0 get_player_name();

    if ( var_1 == "client" || var_1 == "vip" || var_1 == "admin" )
    {
        if ( var_0 unk_9() )
        {
            var_0 notify( "destroyed_menu" );
            var_0 unk_16();
            var_0 erase_help_menu();
        }

        self iprintln( var_2 + ": is now ^2CoHost" );
        var_0.pers["v_status"] = "cohost";
        var_0 thread unk_17();
    }
    else
        self iprintln( var_2 + ( ": is already ^1" + var_1 ) );
}

player_remove_access( var_0 )
{
    var_1 = var_0.pers["v_status"];
    var_2 = var_0 get_player_name();

    if ( var_1 != "host" )
    {
        if ( var_0 unk_9() )
        {
            var_0 notify( "destroyed_menu" );
            var_0 unk_16();
            var_0 erase_help_menu();
            var_0 unk_159();
        }

        self iprintln( var_2 + ": is now ^1Unverified" );
        var_0.pers["v_status"] = "client";
    }
    else
        self iprintln( var_2 + ( ": must stay ^1" + var_1 ) );
}

unk_159()
{
    if ( self.x["godmode"] )
        self thread godmode();

    if ( self.x["infiniteAmmo"] )
        self thread infinite_ammo();

    if ( self.x["uav"] )
        self thread uav();

    if ( self.x["invisible"] )
        self thread invisible();

    if ( self.x["redboxes"] )
        self thread opt_redboxes();

    if ( self.x["explosivebullets_perk"] )
        self thread unk_116();

    if ( self.x["norecoil"] )
        self thread opt_no_recoil();

    if ( self.x["nospread"] )
        self thread nospread();

    if ( self.x["bindanoclip"] )
        self thread bind_anoclip();

    self.x["fov"] = 65;
    self setclientdvar( "cg_fov", self.x["fov"] );

    if ( self.x["movementType"] != "normal" )
        self thread set_movement_type( "normal" );

    self thread opt_unset_all_perks();

    if ( self.x["weaponCycle"] )
        self thread weapon_cycle();

    if ( self.x["aimbot"]["mode"] != "none" )
        self thread aimbot_set_mode( "none" );

    self.x["vision"] = level.x["visions"][0];
    self setmodel( self.x["defaultmodel"] );

    if ( self.x["thirdperson"] )
        self thread third_person();

    if ( self.x["speedxx"] )
        self thread speedxx();

    self notify( "end_spacecannon" );
    self thread crosshair( "" );
    self takeweapon( level.x["teleportgun"] );
    self thread projectile( "none" );
    self takeweapon( level.x["objectgun"] );

    if ( self.x["forgeMode"]["on"] )
        self thread opt_forge_mode();
}

player_kick( var_0 )
{
    var_1 = var_0 get_player_name();
    kick( var_0 getentitynumber() );
    self iprintln( var_1 + ": ^2Kicked" );
}

player_suicide( var_0 )
{
    var_1 = var_0 get_player_name();
    var_0 suicide();
    self iprintln( var_1 + ": ^2Killed" );
}

player_kill( var_0 )
{
    var_1 = var_0 get_player_name();
    self kill_player( var_0, "MOD_HEAD_SHOT" );
    self iprintln( var_1 + ": ^2Killed" );
}

player_explode( var_0 )
{
    var_1 = var_0 get_player_name();
    var_2 = var_0.origin;
    var_3 = var_2 + ( 0, 0, 8 );
    magicbullet( "iw6_panzerfaust3_mp", var_3, var_2, self );
    self iprintln( var_1 + ": ^2Exploded" );
}

player_teleport_to_me( var_0 )
{
    var_1 = var_0 get_player_name();
    var_0 setorigin( self.origin );
    self iprintln( var_1 + "^7: ^2Teleported" );
    var_0 iprintln( "^2Teleported" );
}

player_teleport_to_sky( var_0 )
{
    var_1 = var_0 get_player_name();
    var_0 setorigin( var_0.origin + ( 0, 0, 20000 ) );
    self iprintln( var_1 + "^7: ^2Teleported" );
    var_0 iprintln( "^2Teleported" );
}

player_take_all( var_0 )
{
    var_1 = var_0 get_player_name();
    var_0 takeallweapons();
    self iprintln( var_1 + "^7: All weapons ^2taken" );
    var_0 iprintln( "All weapons ^2taken" );
}

player_spinning_mode( var_0 )
{
    if ( var_0.x["spinningmode"] )
        self notify_opt( var_0, "Spinning mode ^1OFF" );
    else
        self notify_opt( var_0, "Spinning mode ^2ON" );

    var_0 spin_toggle();
}

spin_toggle()
{
    if ( self.x["spinningmode"] )
    {
        self notify( "end_spinningmode" );
        self.x["spinningmode"] = 0;
        self iprintln( "Spinning mode ^1OFF" );
    }
    else
    {
        self.x["spinningmode"] = 1;
        self iprintln( "Spinning mode ^2ON" );
        self endon( "disconnect" );
        self endon( "end_spinningmode" );

        for (;;)
        {
            var_0 = self getplayerangles();
            self setplayerangles( var_0 + ( 0, 5, 0 ) );
            wait 0.075;
        }
    }
}

player_kill_on_spawn( var_0 )
{
    if ( var_0 is_host() )
    {
        self notify_opt( var_0, "Cannot kill on spawn host" );
        return;
    }

    if ( var_0.x["killonspawn"] )
    {
        var_0 notify( "end_killonspawn" );
        self notify_opt( var_0, "Kill on spawn ^1OFF" );
        var_0.x["killonspawn"] = 0;
    }
    else
    {
        var_0.x["killonspawn"] = 1;
        self notify_opt( var_0, "Kill on spawn ^2ON" );
        var_0 endon( "disconnect" );
        var_0 endon( "end_killonspawn" );

        for (;;)
        {
            var_0 suicide();
            var_0 waittill( "spawned_player" );
        }
    }
}

player_to_prison( var_0 )
{
    if ( level.x["skybase"]["state"] == "spawned" )
    {
        var_0 setorigin( level.x["skybase"]["down_origin"] );
        var_0 takeallweapons();
        self notify_opt( var_0, "Teleported to ^2prison" );
    }
    else
        self iprintln( "Prison ^1is not spawned" );
}

multiple_player_godmode_off( var_0 )
{
    unk_179( var_0, 0 );
}

multiple_player_godmode_on( var_0 )
{
    unk_179( var_0, 1 );
}

unk_179( var_0, var_1 )
{
    var_2 = get_players_list();
    var_3 = var_2.size;
    var_4 = self get_enemy_team();
    var_5 = self get_team();

    if ( var_0 == "myteam" )
    {
        if ( var_1 )
            self iprintln( "God mode for my team ^2ON" );
        else
            self iprintln( "God mode for my team ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6] get_team() == var_5 )
            {
                if ( var_2[var_6].x["godmode"] != var_1 )
                    var_2[var_6] thread godmode();
            }
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        if ( var_1 )
            self iprintln( "God mode for enemy team ^2ON" );
        else
            self iprintln( "God mode for enemy team ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6] get_team() == var_4 )
            {
                if ( var_2[var_6].x["godmode"] != var_1 )
                    var_2[var_6] thread godmode();
            }
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        if ( var_1 )
            self iprintln( "God mode for all except host ^2ON" );
        else
            self iprintln( "God mode for all except host ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( !var_2[var_6] is_host() )
            {
                if ( var_2[var_6].x["godmode"] != var_1 )
                    var_2[var_6] thread godmode();
            }
        }
    }
    else
    {
        if ( var_1 )
            self iprintln( "God mode for all ^2ON" );
        else
            self iprintln( "God mode for all ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6].x["godmode"] != var_1 )
                var_2[var_6] thread godmode();
        }
    }
}

multiple_player_ammo_off( var_0 )
{
    unk_182( var_0, 0 );
}

multiple_player_ammo_on( var_0 )
{
    unk_182( var_0, 1 );
}

unk_182( var_0, var_1 )
{
    var_2 = get_players_list();
    var_3 = var_2.size;
    var_4 = self get_enemy_team();
    var_5 = self get_team();

    if ( var_0 == "myteam" )
    {
        if ( var_1 )
            self iprintln( "Infinite ammo for my team ^2ON" );
        else
            self iprintln( "Infinite ammo for my team ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6] get_team() == var_5 )
            {
                if ( var_2[var_6].x["infiniteAmmo"] != var_1 )
                    var_2[var_6] thread infinite_ammo();
            }
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        if ( var_1 )
            self iprintln( "Infinite ammo for enemy team ^2ON" );
        else
            self iprintln( "Infinite ammo for enemy team ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6] get_team() == var_4 )
            {
                if ( var_2[var_6].x["infiniteAmmo"] != var_1 )
                    var_2[var_6] thread infinite_ammo();
            }
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        if ( var_1 )
            self iprintln( "Infinite ammo for all except host ^2ON" );
        else
            self iprintln( "Infinite ammo for all except host ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( !var_2[var_6] is_host() )
            {
                if ( var_2[var_6].x["infiniteAmmo"] != var_1 )
                    var_2[var_6] thread infinite_ammo();
            }
        }
    }
    else
    {
        if ( var_1 )
            self iprintln( "Infinite ammo for all ^2ON" );
        else
            self iprintln( "Infinite ammo for all ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6].x["infiniteAmmo"] != var_1 )
                var_2[var_6] thread infinite_ammo();
        }
    }
}

multiple_player_uav_off( var_0 )
{
    unk_185( var_0, 0 );
}

multiple_player_uav_on( var_0 )
{
    unk_185( var_0, 1 );
}

unk_185( var_0, var_1 )
{
    var_2 = get_players_list();
    var_3 = var_2.size;
    var_4 = self get_enemy_team();
    var_5 = self get_team();

    if ( var_0 == "myteam" )
    {
        if ( var_1 )
            self iprintln( "Constant UAV for my team ^2ON" );
        else
            self iprintln( "Constant UAV for my team ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6] get_team() == var_5 )
            {
                if ( var_2[var_6].x["uav"] != var_1 )
                    var_2[var_6] thread uav();
            }
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        if ( var_1 )
            self iprintln( "Constant UAV for enemy team ^2ON" );
        else
            self iprintln( "Constant UAV for enemy team ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6] get_team() == var_4 )
            {
                if ( var_2[var_6].x["uav"] != var_1 )
                    var_2[var_6] thread uav();
            }
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        if ( var_1 )
            self iprintln( "Constant UAV for all except host ^2ON" );
        else
            self iprintln( "Constant UAV for all except host ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( !var_2[var_6] is_host() )
            {
                if ( var_2[var_6].x["uav"] != var_1 )
                    var_2[var_6] thread uav();
            }
        }
    }
    else
    {
        if ( var_1 )
            self iprintln( "Constant UAV for all ^2ON" );
        else
            self iprintln( "Constant UAV for all ^1OFF" );

        for ( var_6 = 0; var_6 < var_3; var_6++ )
        {
            if ( var_2[var_6].x["uav"] != var_1 )
                var_2[var_6] thread uav();
        }
    }
}

multiple_player_freeze_on( var_0 )
{
    unk_189( var_0, 1 );
}

multiple_player_freeze_off( var_0 )
{
    unk_189( var_0, 0 );
}

unk_189( var_0, var_1 )
{
    var_2 = get_players_list();
    var_3 = var_2.size;
    var_4 = self get_enemy_team();
    var_5 = self get_team();

    if ( var_1 )
        var_6 = "freeze";
    else
        var_6 = "normal";

    if ( var_0 == "myteam" )
    {
        if ( var_1 )
            self iprintln( "Freeze for my team ^2ON" );
        else
            self iprintln( "Freeze for my team ^1OFF" );

        for ( var_7 = 0; var_7 < var_3; var_7++ )
        {
            if ( var_2[var_7] get_team() == var_5 )
            {
                if ( var_2[var_7].x["movementType"] != var_6 )
                    var_2[var_7] set_movement_type( var_6 );
            }
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        if ( var_1 )
            self iprintln( "Freeze for enemy team ^2ON" );
        else
            self iprintln( "Freeze for enemy team ^1OFF" );

        for ( var_7 = 0; var_7 < var_3; var_7++ )
        {
            if ( var_2[var_7] get_team() == var_4 )
            {
                if ( var_2[var_7].x["movementType"] != var_6 )
                    var_2[var_7] set_movement_type( var_6 );
            }
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        if ( var_1 )
            self iprintln( "Freeze for all except host ^2ON" );
        else
            self iprintln( "Freeze for all except host ^1OFF" );

        for ( var_7 = 0; var_7 < var_3; var_7++ )
        {
            if ( !var_2[var_7] is_host() )
            {
                if ( var_2[var_7].x["movementType"] != var_6 )
                    var_2[var_7] set_movement_type( var_6 );
            }
        }
    }
    else
    {
        if ( var_1 )
            self iprintln( "Freeze for all ^2ON" );
        else
            self iprintln( "Freeze for all ^1OFF" );

        for ( var_7 = 0; var_7 < var_3; var_7++ )
        {
            if ( var_2[var_7].x["movementType"] != var_6 )
                var_2[var_7] set_movement_type( var_6 );
        }
    }
}

multiple_player_suicide( var_0 )
{
    var_1 = get_players_list();
    var_2 = var_1.size;
    var_3 = self get_enemy_team();
    var_4 = self get_team();

    if ( var_0 == "myteam" )
    {
        self iprintln( "Suicide for ^2my team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_4 )
                var_1[var_5] suicide();
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        self iprintln( "Suicide for ^2enemy team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_3 )
                var_1[var_5] suicide();
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        self iprintln( "Suicide for ^2all except host" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( !var_1[var_5] is_host() )
                var_1[var_5] suicide();
        }
    }
    else
    {
        self iprintln( "Suicide for all ^2ON" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
            var_1[var_5] suicide();
    }
}

multiple_player_kick( var_0 )
{
    var_1 = get_players_list();
    var_2 = var_1.size;
    var_3 = self get_enemy_team();
    var_4 = self get_team();

    if ( var_0 == "myteam" )
    {
        self iprintln( "Kick for ^2my team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_4 )
                kick( var_1[var_5] getentitynumber() );
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        self iprintln( "Kick for ^2enemy team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_3 )
                kick( var_1[var_5] getentitynumber() );
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        self iprintln( "Kick for ^2all except host" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( !var_1[var_5] is_host() )
                kick( var_1[var_5] getentitynumber() );
        }
    }
    else
    {
        self iprintln( "Kick for all ^2ON" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
            kick( var_1[var_5] getentitynumber() );
    }
}

multiple_player_to_sky( var_0 )
{
    var_1 = get_players_list();
    var_2 = var_1.size;
    var_3 = self get_enemy_team();
    var_4 = self get_team();

    if ( var_0 == "myteam" )
    {
        self iprintln( "Teleportation to sky for ^2my team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_4 )
                var_1[var_5] teleport__to_sky();
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        self iprintln( "Teleportation to sky for ^2enemy team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_3 )
                var_1[var_5] teleport__to_sky();
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        self iprintln( "Teleportation to sky for ^2all except host" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( !var_1[var_5] is_host() )
                var_1[var_5] teleport__to_sky();
        }
    }
    else
    {
        self iprintln( "Teleportation to sky for all ^2ON" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
            var_1[var_5] teleport__to_sky();
    }
}

multiple_player_to_me( var_0 )
{
    var_1 = get_players_list();
    var_2 = var_1.size;
    var_3 = self get_enemy_team();
    var_4 = self get_team();

    if ( var_0 == "myteam" )
    {
        self iprintln( "Teleportation to me for ^2my team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_4 )
                var_1[var_5] setorigin( self.origin );
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        self iprintln( "Teleportation to me for ^2enemy team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_3 )
                var_1[var_5] setorigin( self.origin );
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        self iprintln( "Teleportation to me for ^2all except host" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( !var_1[var_5] is_host() )
                var_1[var_5] setorigin( self.origin );
        }
    }
    else
    {
        self iprintln( "Teleportation to me for all ^2ON" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
            var_1[var_5] setorigin( self.origin );
    }
}

multiple_player_take_all( var_0 )
{
    var_1 = get_players_list();
    var_2 = var_1.size;
    var_3 = self get_enemy_team();
    var_4 = self get_team();

    if ( var_0 == "myteam" )
    {
        self iprintln( "Take all for ^2my team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_4 )
                var_1[var_5] takeallweapons();
        }
    }
    else if ( var_0 == "enemyteam" )
    {
        self iprintln( "Take all for ^2enemy team" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( var_1[var_5] get_team() == var_3 )
                var_1[var_5] takeallweapons();
        }
    }
    else if ( var_0 == "allexcepthost" )
    {
        self iprintln( "Take all for ^2all except host" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
        {
            if ( !var_1[var_5] is_host() )
                var_1[var_5] takeallweapons();
        }
    }
    else
    {
        self iprintln( "Take all for all ^2ON" );

        for ( var_5 = 0; var_5 < var_2; var_5++ )
            var_1[var_5] takeallweapons();
    }
}

aimbot_set_mode( var_0 )
{
    if ( var_0 == self.x["aimbot"]["mode"] )
    {
        self iprintln( "Aimbot mode already set ^1" + var_0 );
        return;
    }

    self notify( "end_aimbot" );
    self iprintln( "Aimbot mode set to ^2" + var_0 );
    self.x["aimbot"]["mode"] = var_0;

    if ( var_0 != "none" )
        self unk_203();
}

unk_202( var_0 )
{
    if ( self == var_0 )
        return 0;

    if ( self is_in_same_team( var_0 ) )
        return 0;

    if ( var_0 is_spectator() )
        return 0;

    if ( var_0.x["godmode"] )
        return 0;

    if ( !var_0 is_alive() )
        return 0;

    if ( self.x["aimbot"]["inFov"] )
    {
        var_1 = vectortoangles( var_0 gettagorigin( self.x["aimbot"]["tag"] ) - self getvieworigin() );
        var_2 = self getplayerangles();
        var_1 = unk_205( var_1 );
        var_3 = unk_205( var_1 - var_2 );
        var_4 = abs( var_3[1] );
        var_5 = self.x["fov"] / 2;
        var_5 = var_5 * ( 6 / 5 );

        if ( var_4 > var_5 )
            return 0;
    }

    if ( !self.x["aimbot"]["throughWalls"] )
    {
        if ( !bullettracepassed( self getvieworigin(), var_0 gettagorigin( "j_head" ), 0, self ) )
            return 0;
    }

    return 1;
}

unk_203()
{
    self endon( "end_aimbot" );
    self endon( "disconnect" );

    for (;;)
    {
        wait 0.075;
        self notify( "aimbot_new_target" );
        var_0 = undefined;
        var_1 = get_players_list();
        var_2 = var_1.size;

        for ( var_3 = 0; var_3 < var_2; var_3++ )
        {
            var_4 = var_1[var_3];

            if ( self unk_202( var_4 ) )
            {
                if ( isdefined( var_0 ) )
                {
                    if ( closer( self.origin, var_4.origin, var_0.origin ) )
                        var_0 = var_4;

                    continue;
                }

                var_0 = var_4;
            }
        }

        if ( isdefined( var_0 ) )
        {
            if ( !self.x["aimbot"]["aiming"] || self adsbuttonpressed() )
            {
                var_5 = vectortoangles( var_0 gettagorigin( self.x["aimbot"]["tag"] ) - self getvieworigin() );

                if ( self.x["aimbot"]["mode"] == "unfair" || self.x["aimbot"]["mode"] == "fair" )
                {
                    if ( !self.x["aimbot"]["stealth"] )
                        self setplayerangles( var_5 );
                    else
                        self unk_206( var_5 );
                }

                if ( self.x["aimbot"]["mode"] == "unfair" || self.x["aimbot"]["mode"] == "silent" )
                    self thread unk_204( var_0 );
            }
        }
    }
}

unk_204( var_0 )
{
    self endon( "disconnect" );
    self endon( "aimbot_new_target" );
    var_0 endon( "disconnect" );
    var_0 endon( "death" );
    self waittill( "weapon_fired" );
    var_1 = "MOD_RIFLE_BULLET";

    if ( self.x["aimbot"]["tag"] == "j_head" )
        var_1 = "MOD_HEAD_SHOT";

    var_0 thread [[ level.callbackplayerdamage ]]( self, self, 2147483647, 0, var_1, self getcurrentweapon(), ( 0, 0, 0 ), ( 0, 0, 0 ), "none", 0 );
}

unk_205( var_0 )
{
    while ( var_0[0] > 90 )
        var_0 = ( var_0[0] - 180, var_0[1], var_0[2] );

    while ( var_0[0] < -90 )
        var_0 = ( var_0[0] + 180, var_0[1], var_0[2] );

    while ( var_0[1] > 180 )
        var_0 = ( var_0[0], var_0[1] - 360, var_0[2] );

    while ( var_0[1] < -180 )
        var_0 = ( var_0[0], var_0[1] + 360, var_0[2] );

    return var_0;
}

unk_206( var_0 )
{
    var_0 = unk_205( var_0 );
    var_1 = self getplayerangles();
    var_2 = 7;
    var_3 = unk_205( var_0 - var_1 );
    var_4 = var_3 / var_2;

    for ( var_5 = 0; var_5 < var_2; var_5++ )
    {
        var_1 = var_1 + var_4;
        self setplayerangles( var_1 );
        wait 0.00001;
    }
}

edit_aimbot_param_tag( var_0 )
{
    self.x["aimbot"]["tag"] = var_0;
    self iprintln( "Aim to ^2" + var_0 );
}

edit_aimbot_param( var_0 )
{
    if ( var_0 == "stealth" )
    {
        if ( self.x["aimbot"]["stealth"] )
        {
            self.x["aimbot"]["stealth"] = 0;
            self iprintln( "Aimbot smooth ^1OFF" );
        }
        else
        {
            self.x["aimbot"]["stealth"] = 1;
            self iprintln( "Aimbot smooth ^2ON" );
        }
    }
    else if ( var_0 == "aiming" )
    {
        if ( self.x["aimbot"]["aiming"] )
        {
            self.x["aimbot"]["aiming"] = 0;
            self iprintln( "Aimbot with ads ^1OFF" );
        }
        else
        {
            self.x["aimbot"]["aiming"] = 1;
            self iprintln( "Aimbot with ads ^2ON" );
        }
    }
    else if ( var_0 == "inFov" )
    {
        if ( self.x["aimbot"]["inFov"] )
        {
            self.x["aimbot"]["inFov"] = 0;
            self iprintln( "Aimbot in fov ^1OFF" );
        }
        else
        {
            self.x["aimbot"]["inFov"] = 1;
            self iprintln( "Aimbot in fov ^2ON" );
        }
    }
    else if ( var_0 == "throughWalls" )
    {
        if ( self.x["aimbot"]["throughWalls"] )
        {
            self.x["aimbot"]["throughWalls"] = 0;
            self iprintln( "Aimbot working through walls ^1OFF" );
        }
        else
        {
            self.x["aimbot"]["throughWalls"] = 1;
            self iprintln( "Aimbot working through walls ^2ON" );
        }
    }
}

set_vision( var_0, var_1 )
{
    self.x["vision"] = var_0;
    self iprintln( "Vision set to ^2" + var_1 );
}

opt_default( var_0, var_1 )
{
    self setmodel( var_0 );

    if ( var_1 )
    {
        if ( self.x["nohead"] )
            self thread opt_no_head();
    }
    else if ( !self.x["nohead"] )
        self thread opt_no_head();

    self iprintln( "Model set to ^2" + var_0 );
}

opt_set_all_perks()
{
    var_0 = level.x["perks"].size;

    for ( var_1 = 0; var_1 < var_0; var_1++ )
        self setperk( level.x["perks"][var_1], 1, 0 );

    self iprintln( "All perks ^2set" );
}

toggle_perk( var_0 )
{
    if ( self hasperk( var_0, 1 ) )
    {
        self unsetperk( var_0, 1 );
        self iprintln( var_0 + " ^1unset" );
    }
    else
    {
        self setperk( var_0, 1, 0 );
        self iprintln( var_0 + " ^2set" );
    }
}

opt_unset_all_perks()
{
    self clearperks();
    self iprintln( "All perks ^1unset" );
}

give_killstreak( name, label )
{
    self thread maps\mp\killstreaks\_killstreaks::givekillstreak( name );
    self iprintln( "Killstreak " + label + " ^2given" );
}

unk_246( var_0, var_1, var_2 )
{
    var_3 = spawn( "script_model", var_1 );
    var_3 setmodel( var_0 );
    var_3.angles = var_2;
    var_3 solid();
    var_3 clonebrushmodeltoscriptmodel( level.airdropcratecollision );
    return var_3;
}

unk_247( var_0, var_1 )
{
    self.x["spawnobject"] = var_0;
    self iprintln( "Spawned object set to^2" + var_1 );
}

opt_spawn_gun()
{
    self notify( "end_objectgun" );
    self give_weapon( level.x["objectgun"], 0 );
    self iprintln( "Object gun ^2given" );
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "end_objectgun" );

    for (;;)
    {
        self waittill( "weapon_fired", var_0 );

        if ( var_0 == level.x["objectgun"] )
        {
            unk_249( self.x["spawnobject"] );
            continue;
        }

        wait 2.0;
    }
}

unk_249( var_0 )
{
    var_1 = self aim_trace( 140.0 );
    var_2 = ( 0, 0, 0 );
    self iprintln( "Care package ^2spawned" );
    return unk_246( var_0, var_1, var_2 );
}

opt_forge_mode()
{
    if ( self.x["forgeMode"]["on"] )
    {
        self notify( "end_forgemode" );
        self.x["forgeMode"]["on"] = 0;
        self iprintln( "Forge mode ^1OFF" );
    }
    else
    {
        self.x["forgeMode"]["on"] = 1;
        self iprintln( "Forge mode ^2ON" );
        self iprintln( "Press [{+smoke}] to pickup objects" );
        self endon( "disconnect" );
        self endon( "end_forgemode" );

        for (;;)
        {
            self waittill( "+smoke" );

            if ( !self.x["isInMenu"] )
            {
                var_0 = undefined;

                if ( self.x["forgeMode"]["mode"] == "aim" )
                    var_0 = self unk_253();
                else
                    var_0 = self unk_254();

                if ( isdefined( var_0 ) )
                {
                    self thread unk_252( var_0 );
                    self unk_251( var_0 );
                    continue;
                }

            }
        }
    }
}

unk_251( var_0 )
{
    self endon( "disconnect" );
    var_0 endon( "death" );
    self endon( "death" );
    self endon( "end_forgemode" );
    self endon( "-smoke" );

    for (;;)
    {
        var_1 = 140 * anglestoforward( self getplayerangles() );
        var_1 = var_1 + self getvieworigin();

        if ( isplayer( var_0 ) )
            var_0 setorigin( var_1 );
        else
            var_0.origin = var_1;

        wait 0.02;
    }
}

unk_252( var_0 )
{
    self endon( "disconnect" );
    var_0 endon( "death" );
    self endon( "end_forgemode" );

    if ( isplayer( var_0 ) )
    {
        if ( var_0.x["movementType"] == "normal" )
        {
            if ( !var_0.x["isInMenu"] )
            {
                var_0 freezecontrols( 1 );
                self waittill( "-smoke" );
                var_0 freezecontrols( 0 );
            }
        }
    }
}

unk_253()
{
    var_0 = self getvieworigin();
    var_1 = 8000000.0 * anglestoforward( self getplayerangles() );
    var_1 = var_1 + var_0;
    var_2 = bullettrace( var_0, var_1, 1, self );
    return var_2["entity"];
}

unk_254()
{
    var_0 = get_players_list();
    var_1 = var_0.size;
    var_2 = undefined;

    for ( var_3 = 0; var_3 < var_1; var_3++ )
    {
        if ( self unk_255( var_0[var_3] ) )
        {
            if ( !isdefined( var_2 ) )
            {
                var_2 = var_0[var_3];
                continue;
            }

            if ( closer( self.origin, var_0[var_3].origin, var_2.origin ) )
                var_2 = var_0[var_3];
        }
    }

    return var_2;
}

unk_255( var_0 )
{
    if ( self == var_0 )
        return 0;

    if ( var_0 is_spectator() )
        return 0;

    if ( var_0.x["movementType"] == "anoclip" )
        return 0;

    if ( var_0.x["movementType"] == "noclip" )
        return 0;

    if ( var_0.x["movementType"] == "ufo" )
        return 0;

    if ( !var_0 is_alive() )
        return 0;

    return 1;
}

opt_pickup_mode()
{
    if ( self.x["forgeMode"]["mode"] == "aim" )
    {
        self.x["forgeMode"]["mode"] = "nearest";
        self iprintln( "Pickup nearest ^2player" );
    }
    else
    {
        self.x["forgeMode"]["mode"] = "aim";
        self iprintln( "Pickup aimed ^2entity" );
    }
}

opt_spawn_skybase()
{
    if ( level.x["skybase"]["state"] != "notspawned" )
    {
        self iprintln( "Skybase is ^1already spawned" );
        return;
    }

    level.x["skybase"]["state"] = "spawning";
    self iprintln( "Skybase is ^2spawning" );
    level.x["skybase"]["corner_origin"] = self.origin + ( 0, 0, 1500 );
    level.x["skybase"]["up_origin"] = level.x["skybase"]["corner_origin"];
    level.x["skybase"]["down_origin"] = level.x["skybase"]["corner_origin"];
    var_0 = 120;
    var_1 = 160;
    var_2 = 120;
    level.x["skybase"]["up_origin"] = level.x["skybase"]["up_origin"] + ( var_1 / 2, var_0 / 2, var_2 + 80 );
    level.x["skybase"]["down_origin"] = level.x["skybase"]["down_origin"] + ( var_1 / 2, var_0 / 2, var_2 / 8 );
    var_3 = level.x["skybase"]["corner_origin"];
    var_4 = var_3 + ( 0, var_0, var_2 );
    var_5 = var_3 + ( var_1, var_0, 0 );
    var_6 = var_3 + ( var_1, 0, var_2 );
    var_7 = var_3 + ( 0, var_0, var_2 / 2 );
    var_8 = var_3 + ( var_1, 0, var_2 / 2 );
    level.x["skybase"]["walls"] = [];
    spawn_wall( var_3, var_4, ( 0, 0, 0 ) );
    spawn_wall( var_3, var_5, ( 0, 0, 0 ) );
    spawn_wall( var_3, var_6, ( 0, 0, 0 ) );
    spawn_wall( var_5, var_6, ( 0, 0, 0 ) );
    spawn_wall( var_4, var_5, ( 0, 0, 0 ) );
    spawn_wall( var_4, var_6, ( 0, 0, 0 ) );
    var_9 = var_3 + ( 0, 0, var_2 );
    var_10 = var_4;
    var_11 = var_5 + ( 0, 0, var_2 );
    var_12 = var_6;
    var_13 = ( var_9 + var_10 ) / 2;
    var_13 = var_13 + ( 0, 0, 27 );
    var_14 = ( var_11 + var_12 ) / 2;
    var_14 = var_14 + ( 0, 0, 27 );
    level.x["skybase"]["turrets"][0] = unk_260( var_13, "sentry_minigun_mp", "weapon_sentry_chaingun" );
    level.x["skybase"]["turrets"][0].angles = level.x["skybase"]["turrets"][0].angles + ( 0, 180, 0 );
    level.x["skybase"]["turrets"][0] setrightarc( 80 );
    level.x["skybase"]["turrets"][0] setleftarc( 80 );
    level.x["skybase"]["turrets"][0] settoparc( 80 );
    level.x["skybase"]["turrets"][0] setbottomarc( 80 );
    level.x["skybase"]["turrets"][1] = unk_260( var_14, "sentry_minigun_mp", "weapon_sentry_chaingun" );
    level.x["skybase"]["turrets"][1] setrightarc( 80 );
    level.x["skybase"]["turrets"][1] setleftarc( 80 );
    level.x["skybase"]["turrets"][1] settoparc( 80 );
    level.x["skybase"]["turrets"][1] setbottomarc( 80 );
    level.x["skybase"]["fx"] = unk_259( ( var_9 + var_11 ) / 2 );
    level.x["skybase"]["state"] = "spawned";
    self iprintln( "Skybase ^2spawned" );
}

opt_delete_skybase()
{
    if ( level.x["skybase"]["state"] != "spawned" )
    {
        self iprintln( "Skybase is ^1not spawned" );
        return;
    }

    level.x["skybase"]["state"] = "deleting";
    self iprintln( "Skybase is ^2about to be deleted" );

    if ( isdefined( level.x["skybase"]["turrets"][0] ) )
    {
        level.x["skybase"]["turrets"][0] delete();
        level.x["skybase"]["turrets"][0] = undefined;
    }

    if ( isdefined( level.x["skybase"]["turrets"][1] ) )
    {
        level.x["skybase"]["turrets"][1] delete();
        level.x["skybase"]["turrets"][1] = undefined;
    }

    if ( isdefined( level.x["skybase"]["fx"] ) )
    {
        level.x["skybase"]["fx"] delete();
        level.x["skybase"]["fx"] = undefined;
    }

    var_0 = level.x["skybase"]["walls"].size;

    for ( var_1 = 0; var_1 < var_0; var_1++ )
        level.x["skybase"]["walls"][var_1] delete();

    level.x["skybase"]["walls"] = [];
    level.x["skybase"]["state"] = "notspawned";
    self iprintln( "Skybase is ^2deleted" );
}

unk_259( var_0 )
{
    return playloopedfx( level.x["fx"]["smoke"], 1.0, var_0 );
}

unk_260( var_0, var_1, var_2 )
{
    var_3 = spawnturret( "misc_turret", var_0, var_1 );

    if ( isdefined( var_2 ) )
        var_3 setmodel( var_2 );

    return var_3;
}

spawn_wall( var_0, var_1, var_2 )
{
    var_3 = distance( ( var_0[0], 0, 0 ), ( var_1[0], 0, 0 ) );
    var_4 = distance( ( 0, var_0[1], 0 ), ( 0, var_1[1], 0 ) );
    var_5 = distance( ( 0, 0, var_0[2] ), ( 0, 0, var_1[2] ) );
    var_6 = var_1[0] - var_0[0];
    var_7 = var_1[1] - var_0[1];
    var_8 = var_1[2] - var_0[2];
    var_9 = ceil( var_3 / 55 );
    var_10 = ceil( var_4 / 30 );
    var_11 = ceil( var_5 / 20 );
    var_12 = var_6 / var_9;
    var_13 = var_7 / var_10;
    var_14 = var_8 / var_11;
    var_15 = spawn( "script_model", var_0 );

    for ( var_16 = 0; var_16 <= var_9; var_16++ )
    {
        for ( var_17 = 0; var_17 <= var_10; var_17++ )
        {
            for ( var_5 = 0; var_5 <= var_11; var_5++ )
            {
                level.x["skybase"]["walls"][level.x["skybase"]["walls"].size] = unk_246( "carepackage_enemy_iw6", var_0 + ( var_12 * var_16, var_13 * var_17, var_14 * var_5 ), ( 0, 0, 0 ) );
                wait 0.01;
            }
        }
    }

    var_15.angles = var_2;
}

spawn_bots( count )
{
    players = get_players_list();

    if ( 18 - players.size < count )
    {
        self iprintln( "Not enough free spots for ^1" + count + " bots" );
        return;
    }

    team = undefined;

    if ( level.teambased )
        team = common_scripts\utility::ter_op( self.pers["team"] == "allies", "axis", "allies" );

    level thread maps\mp\bots\_bots::spawn_bots( count, team, ::bot_mark );
    self iprintln( "Bots ^2on their way" );
}

opt_kick_bots()
{
    var_0 = get_players_list();
    var_1 = var_0.size;

    for ( var_2 = 0; var_2 < var_1; var_2++ )
    {
        if ( isdefined( var_0[var_2].pers["isBot"] ) )
        {
            if ( var_0[var_2].pers["isBot"] )
                kick( var_0[var_2] getentitynumber() );
        }
    }
}

unk_266( var_0 )
{
    if ( var_0 == "snd" )
    {
        if ( self.x["menusounds"] )
        {
            self iprintln( "Sounds ^1OFF" );
            self.x["menusounds"] = 0;
        }
        else
        {
            self iprintln( "Sounds ^2ON" );
            self.x["menusounds"] = 1;
        }
    }
    else if ( var_0 == "rmb" )
    {
        if ( self.x["menurumbles"] )
        {
            self iprintln( "Rumbles ^1OFF" );
            self.x["menurumbles"] = 0;
        }
        else
        {
            self iprintln( "Rumbles ^2ON" );
            self.x["menurumbles"] = 1;
        }
    }
}

unk_267( var_0 )
{
    if ( var_0 == "blue" )
    {
        self.x["titleColorIndex"] = 4;
        self.x["menuColorTheme"] = ( 0.1, 0.1, 1 );
    }
    else if ( var_0 == "red" )
    {
        self.x["titleColorIndex"] = 1;
        self.x["menuColorTheme"] = ( 1, 0.1, 0.1 );
    }
    else if ( var_0 == "green" )
    {
        self.x["titleColorIndex"] = 2;
        self.x["menuColorTheme"] = ( 0.1, 1, 0.1 );
    }
    else if ( var_0 == "yellow" )
    {
        self.x["titleColorIndex"] = 3;
        self.x["menuColorTheme"] = ( 1, 1, 0.1 );
    }

    self iprintln( "Theme set to ^" + ( self.x["titleColorIndex"] + var_0 ) );
}

setdvar_defaults()
{
    if ( !isdefined( game["custom_gamemode"] ) )
        game["custom_gamemode"] = "menu";
}

get_menu_mode()
{
    return game["custom_gamemode"];
}

set_text( hud, text )
{
    // the game never frees the slot a text line uses, and errors out when all of
    // them are taken. Count the different lines, empty the slots before that.
    if ( !isdefined( level.textanchor ) )
    {
        level.textanchor = newhudelem();
        level.textanchor settext( "enstone_anchor" );
        level.textanchor.alpha = 0;
        level.textseen = [];
        level.texthuds = [];
        level.textlimit = 30;
    }

    text = "" + text;

    if ( text != "" && !isdefined( level.textseen[text] ) )
    {
        if ( level.textseen.size >= level.textlimit )
            text_make_room();

        level.textseen[text] = 1;
    }

    if ( !isdefined( hud.menutext ) )
    {
        if ( level.texthuds.size >= 200 )
            level.texthuds = text_live_huds();

        level.texthuds[level.texthuds.size] = hud;
    }

    hud.menutext = text;
    hud settext( text );
}

text_make_room()
{
    // everything after the anchor is wiped, then what is on screen is written again
    level.textanchor clearalltextafterhudelem();
    level.textseen = [];
    level.texthuds = text_live_huds();

    for ( i = 0; i < level.texthuds.size; i++ )
    {
        text = level.texthuds[i].menutext;
        level.texthuds[i] settext( text );

        if ( text != "" )
            level.textseen[text] = 1;
    }

    level.textlimit = 30;

    if ( level.textseen.size + 15 > level.textlimit )
        level.textlimit = level.textseen.size + 15;
}

text_live_huds()
{
    live = [];

    for ( i = 0; i < level.texthuds.size; i++ )
    {
        if ( isdefined( level.texthuds[i] ) )
            live[live.size] = level.texthuds[i];
    }

    return live;
}

stock_playercards()
{
    for (;;)
    {
        level waittill( "connected", player );

        if ( !isai( player ) )
        {
            player.playercardpatch = player getcacplayerdata( "patch" );
            player.playercardpatchbacking = player getcacplayerdata( "patchbacking" );
            player.playercardbackground = player getcacplayerdata( "background" );
        }
    }
}

lobby_physics_watch()
{
    self endon( "disconnect" );
    grounded = 1;
    scaled = 0;

    for (;;)
    {
        now = self isonground();

        if ( grounded && !now && isdefined( level.jump_speed ) && isalive( self ) )
        {
            vel = self getvelocity();

            if ( vel[2] > 50 )
                self setvelocity( ( vel[0], vel[1], level.jump_speed ) );
        }

        grounded = now;

        if ( isdefined( level.run_scale ) )
        {
            self setmovespeedscale( level.run_scale );
            scaled = 1;
        }
        else if ( scaled )
        {
            self setmovespeedscale( 1.0 );
            scaled = 0;
        }

        wait 0.05;
    }
}

lobby_set_jump( height )
{
    if ( height <= 39 )
        level.jump_speed = undefined;
    else
        level.jump_speed = sqrt( 1600 * height );
}

lobby_set_speed( speed )
{
    if ( speed == 190 )
        level.run_scale = undefined;
    else
        level.run_scale = speed / 190;
}

damage_filter( inflictor, attacker, damage, flags, means, weapon, point, dir, hitloc, timeoffset )
{
    if ( level.x["nofalldamage"] && isdefined( means ) && means == "MOD_FALLING" )
        return;

    [[ level.x["damage"] ]]( inflictor, attacker, damage, flags, means, weapon, point, dir, hitloc, timeoffset );
}

bot_mark()
{
    self.pers["isBot"] = 1;
}

kill_player( var_0, var_1 )
{
    var_0 thread [[ level.callbackplayerdamage ]]( var_0, self, 2147483647, 0, var_1, self getcurrentweapon(), ( 0, 0, 0 ), ( 0, 0, 0 ), "none", 0 );
}
