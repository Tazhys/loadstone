// Fatality by Enstone - Black Ops 3 multiplayer - PS4 port
// Decompiled from Enstone's PS3 file. Changed only where it needed his PS3 plugin.
// Open: hold L2 (aim) + press R3    Move: D-pad    Select: X    Back/close: Circle
//
// Credits:
//   Enstone                         the original menu
//   Tazhys                          porting the menu and GSC to PS4
//   Jordywastaken, TheRouletteBoi   reversing CCAPI

#using scripts\codescripts\struct;
#using scripts\shared\callbacks_shared;
#using scripts\shared\system_shared;
#using scripts\mp\killstreaks\_killstreaks;

#namespace fatality_menu;

autoexec __init__system__()
{
    system::register( "fatality_menu", &__init__, undefined, undefined );
}

__init__()
{
    callback::on_start_gametype( &init );
    callback::on_connect( &on_connect );
}

init()
{
    level__init();
}

on_player_spawned()
{
    self endon( "disconnect" );
    self player__init();

    for (;;)
    {
        self waittill( "spawned_player" );
        self thread playerspawn_handler();
    }
}

playerspawn_handler()
{
    self player__exec();
}

level__init()
{
    level__init_gameinfo();
    level__init_gamesettings();
    level__init_gamelists();
    init_level_hud();
    menu_init_level();
    keyboard_init_level();
    numpad_init_level();
    slider_init_level();
    init_level_vars();
    thread level__cancel_forfeit();
}

init_level_vars()
{
    level.short_names = 0;
    level.fxlist = spawnstruct();
    level.fxlist.smallexplosion = "explosions/fx_exp_grenade_default";
    level.fxlist.smoke = undefined;
    level.fxlist.emp_drone_damage = "killstreaks/fx_sentry_emp_stun";
    level.fxlist.flares_warbird = "player/fx_plyr_clone_reaper_orb";
    level.firerain = spawnstruct();
    level.firerain.enabled = 0;
    level.firerain.projectile = "launcher_standard";
    level.timescale = 1.0;
    level.doheart = spawnstruct();
    level.doheart.text = "Fatality by Enstone";
    level.doheart.enabled = 0;
    level.doheart.hudelem = undefined;
    level.unlimitedgame = 0;
    level.teleportgun = "pistol_standard+quickdraw+steadyaim+suppressed+fmj";
    level.objectgun = "pistol_standard+extbarrel+steadyaim+fmj";
    level.mortarweapon = "launcher_standard";
    level.scrollbar = spawnstruct();
    level.scrollbar.enabled = 0;
    level.scrollbar.hudelemtext = undefined;
    level.scrollbar.hudelemshader = undefined;
    level.scrollbar.text = "opdepjpefoj";
    level.skybase = spawnstruct();
    level.skybase.state = "notspawned";
    level.skybase.up_origin = undefined;
    level.skybase.corner_origin = undefined;
    level.skybase.down_origin = undefined;
    level.skybase.walls = [];
    level.skybase.extra = [];
    level.skybase.turrets = [];
    level.skybase.fx = undefined;
    level.stairway = spawnstruct();
    level.stairway.state = "notspawned";
    level.stairway.pkgs = [];
    level.password_protection = spawnstruct();
    level.password_protection.enabled = 0;
    level.password_protection.value = "ENST";
    level.turret_type = undefined;
    level.turret_type2 = undefined;
    level.turret_model1 = undefined;
    level.box_waypoint = "hud_remote_missile_target";
    level.force_ehearse = 0;
    level__init_objectspawn();
    level.objectspawn = level.objectspawnlist[0];
    level.entityspawnedlist = [];
}

level__init_objectspawn()
{
    v_0 = level.gameinfo.mapname;
    level.objectspawnlist = [];
    level.objectspawngreenpackage = spawnstruct();
    level.objectspawngreenpackage.model = "wpn_t7_care_package_world";
    level.objectspawngreenpackage.name = "Default package";
    level.objectspawngreenpackage.field_shortname = "Pack.";
    level.objectspawngreenpackage.colent = undefined;
    level.objectspawngreenpackage.solid = 1;
    level.objectspawngreenpackage.w = 80;
    level.objectspawngreenpackage.l = 40;
    level.objectspawngreenpackage.h = 50;
    level.objectspawnlist[level.objectspawnlist.size] = level.objectspawngreenpackage;
    level.objectspawngreenpackagenocollision = spawnstruct();
    level.objectspawngreenpackagenocollision.model = "wpn_t7_care_package_world";
    level.objectspawngreenpackagenocollision.name = "Default package";
    level.objectspawngreenpackagenocollision.field_shortname = "Pack.";
    level.objectspawngreenpackagenocollision.colent = undefined;
    level.objectspawngreenpackagenocollision.solid = 0;
    level.objectspawngreenpackagenocollision.w = 55;
    level.objectspawngreenpackagenocollision.l = 30;
    level.objectspawngreenpackagenocollision.h = 20;
    level.field_dropbox = spawnstruct();
    level.field_dropbox.model = "wpn_t7_drop_box";
    level.field_dropbox.name = "Dropbox";
    level.field_dropbox.field_shortname = "Drop.";
    level.field_dropbox.colent = undefined;
    level.field_dropbox.solid = 1;
    level.field_dropbox.w = 0;
    level.field_dropbox.l = 0;
    level.field_dropbox.h = 0;
    level.objectspawnlist[level.objectspawnlist.size] = level.field_dropbox;
}

level__init_gamesettings()
{
    gamesettings_register( "jumpheight", 39.0 );
    gamesettings_register( "g_speed", 190 );
    gamesettings_register( "g_nofalldamage", 0 );
}

level__init_gamelists()
{
    level.gamelists = spawnstruct();
    level.gamelists.weaponlist = strtok( "bare_hands|m32|minigun|hero_lightninggun|hero_flamethrower|hero_chemicalgelgun|hero_annihilator|hero_pineapplegun|hero_bowlauncher|smg_standard|smg_burst|smg_fastfire|smg_longrange|smg_versatile|smg_capacity|ar_standard|ar_accurate|ar_cqb|ar_damage|ar_fastburst|ar_longburst|ar_marksman|lmg_cqb|lmg_heavy|lmg_light|lmg_slowfire|sniper_fastbolt|sniper_fastsemi|sniper_powerbolt|sniper_chargeshot|shotgun_fullauto|shotgun_precision|shotgun_pump|shotgun_semiauto|pistol_standard|pistol_burst|pistol_fullauto|launcher_standard|launcher_lockonly", "|" );
    level.gamelists.weaponnamelist = strings_to_istrings( strtok( "WEAPON_KNIFE|WEAPON_M32|WEAPON_MINIGUN|WEAPON_HERO_LIGHTNINGGUN|WEAPON_HERO_FLAMETHROWER|WEAPON_HERO_CHEMICALGELGUN|WEAPON_HERO_ANNIHILATOR|WEAPON_HERO_PINEAPPLEGUN|WEAPON_HERO_BOWLAUNCHER|WEAPON_SMG_STANDARD|WEAPON_SMG_BURST|WEAPON_SMG_FASTFIRE|WEAPON_SMG_LONGRANGE|WEAPON_SMG_VERSATILE|WEAPON_SMG_CAPACITY|WEAPON_AR_STANDARD|WEAPON_AR_ACCURATE|WEAPON_AR_CQB|WEAPON_AR_DAMAGE|WEAPON_AR_FASTBURST|WEAPON_AR_LONGBURST|WEAPON_AR_MARKSMAN|WEAPON_LMG_CQB|WEAPON_LMG_HEAVY|WEAPON_LMG_LIGHT|WEAPON_LMG_SLOWFIRE|WEAPON_SNIPER_FASTBOLT|WEAPON_SNIPER_FASTSEMI|WEAPON_SNIPER_POWERBOLT|WEAPON_SNIPER_CHARGESHOT|WEAPON_SHOTGUN_FULLAUTO|WEAPON_SHOTGUN_PRECISION|WEAPON_SHOTGUN_PUMP|WEAPON_SHOTGUN_SEMIAUTO|WEAPON_PISTOL_STANDARD|WEAPON_PISTOL_BURST|WEAPON_PISTOL_FULLAUTO|WEAPON_LAUNCHER_STANDARD|WEAPON_LAUNCHER_LOCKONLY", "|" ) );
    level.gamelists.weaponcyclelist = level.gamelists.weaponlist;
    level.gamelists.visionlist = strtok( "_|default|taser_mine_shock|remote_mortar_infrared|optic_camo_01|flashbang|blinded", "|" );
    level.gamelists.visionlist[0] = level.gameinfo.mapname;
    level.gamelists.visionnamelist = strtok( "None|Default|Bright|B&W|Dark|Clear|White", "|" );
    level.gamelists.field_visionshortlist = strtok( "a1|a2|a3|a4|a5|a6|a7", "|" );
    level.gamelists.modellist = strtok( "defaultvehicle|defaultactor|p7_mp_flag_neutral|p7_dogtags_enemy|wpn_t7_care_package_world|wpn_t7_drop_box|p7_mp_suitcase_bomb|veh_t7_turret_guardian|veh_t7_turret_sentry_gun_world_mp|veh_t7_drone_cuav_mp_darkcolor|veh_t7_drone_hunter", "|" );
    level.gamelists.modelnamelist = strtok( "Default vehicule|Default actor|Flag|Dogtag|Care package|Drop box|Bomb|Guardian|Turret|Uav|Drone", "|" );
    level.gamelists.field_modelshortlist = strtok( "c0|c1|c2|c3|c4|c5|c6|c7|c8|c9|ca", "|" );
    level.gamelists.projectilelist = strtok( "none|launcher_standard|launcher_lockonly|hunter_rocket_turret|m32|hero_lightninggun|hero_chemicalgelgun|hero_annihilator|hero_pineapplegun|amws_launcher_turret|flak_drone_rocket", "|" );
    level.gamelists.projectilenamelist = strings_to_istrings( strtok( "None|WEAPON_LAUNCHER_STANDARD|WEAPON_LAUNCHER_LOCKONLY|Explosive|WEAPON_M32|WEAPON_HERO_LIGHTNINGGUN|WEAPON_HERO_CHEMICALGELGUN|WEAPON_HERO_ANNIHILATOR|WEAPON_HERO_PINEAPPLEGUN|KILLSTREAK_REMOTE_MISSILE|KILLSTREAK_QRDRONE", "|" ) );
    level.gamelists.taglist = strtok( "j_head|pelvis|j_neck|j_shoulder_le|j_shoulder_ri|j_elbow_le|j_elbow_ri|j_knee_le|j_knee_ri|j_ankle_le|j_ankle_ri|j_ankle_ri", "|" );
    level.gamelists.tagnamelist = strtok( "Head|Pelvis|Neck|Left shoulder|Right shoulder|Left elbow|Right elbow|Left knee|Right knee|Left ankle|Right ankle", "|" );
    level.gamelists.field_tagshortlist = strtok( "80|81|82|83|84|85|86|87|88|89|8a", "|" );
    level.gamelists.perklist = strtok( "specialty_additionalprimaryweapon|specialty_accuracyandflatspread|specialty_ammodrainsfromstockfirst|specialty_anteup|specialty_armorpiercing|specialty_armorvest|specialty_bulletaccuracy|specialty_bulletdamage|specialty_bulletflinch|specialty_bulletpenetration|specialty_combat_efficiency|specialty_deadshot|specialty_decoy|specialty_delayexplosive|specialty_detectexplosive|specialty_detectnearbyenemies|specialty_directionalfire|specialty_disarmexplosive|specialty_doubletap2|specialty_earnmoremomentum|specialty_electriccherry|specialty_extraammo|specialty_fallheight|specialty_fastads|specialty_fastequipmentuse|specialty_fastladderclimb|specialty_fastmantle|specialty_fastmeleerecovery|specialty_fastreload|specialty_fasttoss|specialty_fastweaponswitch|specialty_finalstand|specialty_fireproof|specialty_flakjacket|specialty_flashprotection|specialty_gpsjammer", "|" );
    level.gamelists.gametypelist = strtok( "conf|ctf|dem|dm|dom|gun|koth|hq|oic|sd|shrp|sas|tdm", "|" );
    level.gamelists.gametypenamelist = strtok( "Kill Confirmed|Capture The Flag|Demolition|Free For All|Domination|Gun Game|Hardpoint|Headquarters|One in the Chamber|Search & Destroy|Sharpshooter|Sticks and Stones|Team Deathmatch", "|" );
    level.gamelists.field_gametypeshortlist = strtok( "30|31|32|33|34|35|36|37|38|39|3a|3b|3c", "|" );
    level.gamelists.maplist = strtok( "mp_apartments|mp_biodome|mp_chinatown|mp_ethiopia|mp_havoc|mp_infection|mp_metro|mp_redwood|mp_sector|mp_spire|mp_stronghold|mp_veiled", "|" );
    level.gamelists.mapnamelist = strtok( "Evac|Aquarium|Exodus|Hunted|Havoc|Infection|Metro|Redwood|Combine|Breach|Stronghold|Fringe", "|" );
    level.gamelists.field_mapshortlist = strtok( "60|61|62|63|64|65|66|67|68|69|6a|6b", "|" );
    level.gamelists.kslist = strtok( "rcbomb|uav|counteruav|supply_drop|microwave_turret|remote_missile|planemortar|autoturret|ai_tank_drop|helicopter_comlink|satellite|emp|helicopter_gunner|helicopter_gunner_assistant|raps|drone_strike|dart|sentinel|combat_robot", "|" );
    level.gamelists.ksnamelist = strings_to_istrings( strtok( "KILLSTREAK_RCBOMB|KILLSTREAK_RECON|KILLSTREAK_COUNTER_UAV|KILLSTREAK_SUPPLY_DROP|KILLSTREAK_MICROWAVE_TURRET|KILLSTREAK_REMOTE_MISSILE|KILLSTREAK_PLANEMORTAR|KILLSTREAK_AUTO_TURRET|KILLSTREAK_AI_TANK_DROP|KILLSTREAK_HELICOPTER_COMLINK|KILLSTREAK_SATELLITE|KILLSTREAK_EMP|KILLSTREAK_HELICOPTER_GUNNER|KILLSTREAK_HELICOPTER_PLAYER|KILLSTREAK_RAPS|KILLSTREAK_DRONE_STRIKE|KILLSTREAK_DART|KILLSTREAK_SENTINEL|KILLSTREAK_COMBAT_ROBOT", "|" ) );
    level.gamelists.poffhandlist = strtok( "null_offhand_primary|frag_grenade|hatchet|bouncingbetty|incendiary_grenade|sticky_grenade|satchel_charge", "|" );
    level.gamelists.poffhandnamelist = strings_to_istrings( strtok( "None|WEAPON_FRAGGRENADE|WEAPON_HATCHET|WEAPON_BOUNCINGBETTY|WEAPON_INCENDIARY_GRENADE|WEAPON_STICKY_GRENADE|WEAPON_SATCHEL_CHARGE", "|" ) );
    level.gamelists.soffhandlist = strtok( "null_offhand_secondary|emp_grenade|concussion_grenade+gmod0|flash_grenade|willy_pete|trophy_system|proximity_grenade|pda_hack", "|" );
    level.gamelists.soffhandnamelist = strings_to_istrings( strtok( "None|WEAPON_EMPGRENADE|WEAPON_STUN_GRENADE|WEAPON_FLASHBANG|WEAPON_WILLY_PETE|WEAPON_TROPHY_SYSTEM|WEAPON_PROXIMITY_GRENADE|WEAPON_PDA_HACK", "|" ) );
    level.gamelists.camolist = strtok( "1|2|3", "|" );
    level.gamelists.camonamelist = strtok( "gold|diamond|115", "|" );
    level.gamelists.achievements = strtok( "ZM_COMPLETE_RITUALS|ZM_SPOT_SHADOWMAN|ZM_GOBBLE_GUM|ZM_STORE_KILL|ZM_ROCKET_SHIELD_KILL|ZM_CIVIL_PROTECTOR|ZM_WINE_GRENADE_KILL|ZM_MARGWA_KILL|ZM_PARASITE_KILL|ZM_LEGLESS_KILL|ZM_FARAWAY_KILL|ZM_PACKING_EARLY|MP_PRESTIGE10|MP_ALLCAREER|MP_ALLGAMEMODE|MP_ALLBOOTCAMP|MP_ALLSPECIALISTS|MP_PRESTIGE1|MP_COMMANDER|MP_10MULTIKILL|MP_10MEDALS|MP_LEVEL10|ZM_CASTLE_EE|ZM_CASTLE_ALL_BOWS|ZM_CASTLE_MINIGUN_MURDER|ZM_CASTLE_UPGRADED_BOW|ZM_CASTLE_MECH_TRAPPER|ZM_CASTLE_SPIKE_REVIVE|ZM_CASTLE_WALL_RUNNER|ZM_CASTLE_ELECTROCUTIONER|ZM_CASTLE_WUNDER_TOURIST|ZM_CASTLE_WUNDER_SNIPER", "|" );
}

level__init_gameinfo()
{
    level.gameinfo = spawnstruct();
    level.gameinfo.gametype = getdvarstring( "g_gametype" );
    level.gameinfo.mapname = getdvarstring( "mapname" );
}

is_team_gametype()
{
    v_0 = level.gameinfo.gametype;
    return v_0 != "dm" && v_0 != "oic" && ( v_0 != "gun" && v_0 != "shrp" ) && v_0 != "sas";
}

level__cancel_forfeit()
{
    for (;;)
    {
        wait 15;
        level notify( "abort forfeit" );
    }
}

gamesettings_register( v_0, v_1 )
{
    setdvarifuninitialized( "gamesetting_" + v_0, v_1 );
}

gamesettings_set( v_0, v_1 )
{
    setdvar( "gamesetting_" + v_0, v_1 );
}

gamesetting_get_int( v_0 )
{
    return getdvarint( "gamesetting_" + v_0 );
}

gamesetting_get_float( v_0 )
{
    return getdvarfloat( "gamesetting_" + v_0 );
}

player__init()
{
    self.realplayername = player__extract_name();
    self.modifiedplayername = "";
    self player__update_host();
    self check_lobby_password();
    self button_monitor_start();
    self hud__init();
    self menu__init();
    self keyboard__init();
    self numpad_init_player();
    self valueselector__init();
    self init_player_vars();
    self thread anti_endgame_loop();
}

player__update_host()
{
    if ( self ishost() )
        level.gameinfo.hostname = self player__get_name();
}

init_player_vars()
{
    self.godmode = 0;
    self.redboxes = 0;
    self.invisible = 0;
    self.infiniteammo = 0;
    self.uav = 0;
    self.norecoil = 0;
    self.nospread = 0;
    self.weaponcycle = 0;
    self.aimbot = spawnstruct();
    self.aimbot.mode = "none";
    self.aimbot.stealth = 0;
    self.aimbot.tag = "j_head";
    self.aimbot.aiming = 1;
    self.aimbot.infov = 0;
    self.aimbot.throughwalls = 0;
    self.pickup = spawnstruct();
    self.pickup.mode = "none";
    self.pickup.entity = undefined;
    self.pickup.distance_to_entity = 150;
    self.movementtype = "normal";
    self.anoclip = spawnstruct();
    self.anoclip.entity = undefined;
    self.bindanoclip = 0;
    self.fov = 65;
    self.projectile = "none";
    self.explosivebullets = spawnstruct();
    self.explosivebullets.fx = 1;
    self.explosivebullets.strength = 200;
    self.thirdperson = 0;
    self.crosshair = spawnstruct();
    self.crosshair.hudelem = undefined;
    self.speedxx = 0;
    self.shootfriendly = 0;
    self.forcefield = 0;
    self.lightguardian = spawnstruct();
    self.lightguardian.enabled = 0;
    self.lightguardian.entity = undefined;
    self.fakemodel = spawnstruct();
    self.fakemodel.enabled = 0;
    self.fakemodel.entity = undefined;
    self.savedlocation = ( 0, 0, 0 );
    self.teleportall = 0;
    self.keyboardtype = self ishost() ? "local" : "global";
    self.antiquit = 0;
    self.spinningmode = 0;
    self.killonspawn = 0;
    self.statfunctioninprogress = 0;
}

player__exec()
{
    self menu__exec();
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
            v_2 = self player__get_name();
            v_3 = player__get_host();

            if ( isdefined( v_3 ) )
                v_3 iprintln( v_2 + " ^7tried to end the game and got killed for that !" );
        }
    }
}

check_lobby_password()
{
    if ( isdefined( level.password_protection ) && level.password_protection.enabled )
    {
        v_0 = self player__extract_clantag();

        if ( level.password_protection.value != v_0 )
        {
            kick( self getentitynumber() );
            v_1 = player__get_host();
            v_2 = self player__get_name();

            if ( isdefined( v_1 ) )
                v_1 iprintln( v_2 + ( " ^7had a wrong password: " + v_0 ) );
        }
    }
}

button_monitor_start()
{
    self thread player__make_notify_command();
}

player__make_notify_command()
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

player__extract_name()
{
    v_0 = strtok( self.name, "]" );
    return v_0[v_0.size - 1];
}

player__extract_clantag()
{
    v_0 = strtok( self.name, "[]" );

    if ( v_0.size == 2 )
        return v_0[0];
    else
        return "";
}

player__get_name()
{
    return isdefined( self.realplayername ) ? self.realplayername : self.name;
}

player__get_all()
{
    v_0 = getentarray( "player", "classname" );
    return v_0;
}

player__get_host()
{
    v_0 = player__get_all();
    v_1 = v_0.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( v_0[v_2] ishost() )
            return v_0[v_2];
    }

    return undefined;
}

player__get_team()
{
    return self.pers["team"];
}

player__get_enemy_team()
{
    if ( self.pers["team"] == "axis" )
        return "allies";
    else if ( self.pers["team"] == "allies" )
        return "axis";
    else
        return self.pers["team"];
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

player__is_spectator()
{
    if ( !isdefined( self.pers["team"] ) )
        return false;

    return self.pers["team"] == "spectator";
}

player__is_alive()
{
    return self.health > 0 && self.sessionstate == "playing";
}

config_set( name, value )
{
    setdvar( "fatality_" + name, value );
}

config_get( name, fallback )
{
    if ( getdvarstring( "fatality_" + name ) == "" )
        return fallback;

    return getdvarstring( "fatality_" + name );
}

config_get_int( name, fallback )
{
    if ( getdvarstring( "fatality_" + name ) == "" )
        return fallback;

    return getdvarint( "fatality_" + name );
}

config_get_float( name, fallback )
{
    if ( getdvarstring( "fatality_" + name ) == "" )
        return fallback;

    return getdvarfloat( "fatality_" + name );
}

init_level_hud()
{
    level.hud = spawnstruct();
    level.hud.notifymessagemutex = 0;
}

hud__init()
{
    self.hud = spawnstruct();
    self.hud.notifymessagemutex = 0;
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

hud_map_or_gametype_text( v_0, v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10, v_11, v_12, v_13 )
{
    return hud_level_text( v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10, v_11, v_12, v_13 );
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

hud__notify_message_all( v_0 )
{
    thread lobby_message_thread( v_0 );
}

lobby_message_thread( v_0 )
{
    while ( level.hud.notifymessagemutex )
        wait 0.3;

    level.hud.notifymessagemutex = 1;

    if ( isdefined( v_0 ) )
    {
        v_1 = hud_map_or_gametype_text( 1, v_0, "default", 2.4, 0.0, 80.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 0 );
        v_1 setcod7decodefx( 70, 4000, 900 );
    }

    wait 6.0;

    if ( isdefined( v_1 ) )
        v_1 destroy();

    level.hud.notifymessagemutex = 0;
}

hud__notify_message( v_0, v_1, v_2 )
{
    self thread welcome_message_thread( v_0, v_1, v_2 );
}

welcome_message_thread( v_0, v_1, v_2, v_3 )
{
    while ( self.hud.notifymessagemutex )
        wait 0.3;

    self.hud.notifymessagemutex = 1;

    if ( isdefined( v_0 ) )
    {
        v_4 = self hud_text( v_0, "default", 2.2, 0.0, 6.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 0 );
        v_4 setcod7decodefx( 70, 4000, 900 );
    }

    if ( isdefined( v_1 ) )
    {
        v_5 = self hud_text( v_1, "default", 1.8, 0.0, 27.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 0 );
        v_5 setcod7decodefx( 70, 4000, 900 );
    }

    if ( isdefined( v_2 ) )
    {
        v_6 = self hud_text( v_2, "default", 1.5, 0.0, 45.0, "center", "top", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0.31, 0.5 ), 0 );
        v_6 setcod7decodefx( 70, 4000, 900 );
    }

    wait 6.0;

    if ( isdefined( v_4 ) )
        v_4 destroy();

    if ( isdefined( v_5 ) )
        v_5 destroy();

    if ( isdefined( v_6 ) )
        v_6 destroy();

    self.hud.notifymessagemutex = 0;
}

destroy_after( v_0 )
{
    self thread hud__destroy_after_time( v_0 );
}

hud__destroy_after_time( v_0 )
{
    self endon( "death" );
    wait( v_0 );
    self destroy();
}

fade_after( v_0, v_1, v_2 )
{
    self thread fade_after_thread( v_0, v_1, v_2 );
}

fade_after_thread( v_0, v_1, v_2 )
{
    self endon( "death" );
    wait( v_0 );
    self fadeovertime( v_1 );
    self.alpha = v_2;
}

invulnerability( v_0 )
{
    if ( v_0 )
        self enableinvulnerability();
    else
        self disableinvulnerability();
}

setdvarifuninitialized( v_0, v_1 )
{
    if ( getdvarstring( v_0 ) == "" )
        setdvar( v_0, v_1 );
}

waittill_any_timeout( v_0, v_1, v_2, v_3, v_4, v_5 )
{
    if ( ( !isdefined( v_1 ) || v_1 != "death" ) && ( !isdefined( v_2 ) || v_2 != "death" ) && ( !isdefined( v_3 ) || v_3 != "death" ) && ( !isdefined( v_4 ) || v_4 != "death" ) && ( !isdefined( v_5 ) || v_5 != "death" ) )
        self endon( "death" );

    v_6 = spawnstruct();

    if ( isdefined( v_1 ) )
        self thread waittill_string( v_1, v_6 );

    if ( isdefined( v_2 ) )
        self thread waittill_string( v_2, v_6 );

    if ( isdefined( v_3 ) )
        self thread waittill_string( v_3, v_6 );

    if ( isdefined( v_4 ) )
        self thread waittill_string( v_4, v_6 );

    if ( isdefined( v_5 ) )
        self thread waittill_string( v_5, v_6 );

    v_6 thread _timeout( v_0 );
    v_6 waittill( "returned", v_7 );
    v_6 notify( "die" );
    return v_7;
}

_timeout( v_0 )
{
    self endon( "die" );
    wait( v_0 );
    self notify( "returned", "timeout" );
}

waittill_string( v_0, v_1 )
{
    if ( v_0 != "death" )
        self endon( "death" );

    v_1 endon( "die" );
    self waittill( v_0 );
    v_1 notify( "returned", v_0 );
}

waittill_any_return( v_0, v_1, v_2, v_3, v_4, v_5, v_6 )
{
    if ( ( !isdefined( v_0 ) || v_0 != "death" ) && ( !isdefined( v_1 ) || v_1 != "death" ) && ( !isdefined( v_2 ) || v_2 != "death" ) && ( !isdefined( v_3 ) || v_3 != "death" ) && ( !isdefined( v_4 ) || v_4 != "death" ) && ( !isdefined( v_5 ) || v_5 != "death" ) && ( !isdefined( v_6 ) || v_6 != "death" ) )
        self endon( "death" );

    v_7 = spawnstruct();

    if ( isdefined( v_0 ) )
        self thread waittill_string( v_0, v_7 );

    if ( isdefined( v_1 ) )
        self thread waittill_string( v_1, v_7 );

    if ( isdefined( v_2 ) )
        self thread waittill_string( v_2, v_7 );

    if ( isdefined( v_3 ) )
        self thread waittill_string( v_3, v_7 );

    if ( isdefined( v_4 ) )
        self thread waittill_string( v_4, v_7 );

    if ( isdefined( v_5 ) )
        self thread waittill_string( v_5, v_7 );

    if ( isdefined( v_6 ) )
        self thread waittill_string( v_6, v_7 );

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

aim_entity( v_0 )
{
    v_1 = aim_trace( v_0 );
    return v_1["entity"];
}

kill( v_0 )
{
    self damage( v_0, 2147483647 );
}

damage( v_0, v_1, v_2 )
{
    v_2 = isdefined( v_2 ) ? v_2 : "none";
    v_3 = isdefined( v_2 ) ? "MOD_RIFLE_BULLET" : "MOD_UNKNOWN";
    v_2 = weapon_from_string( v_2 );
    v_4 = "none";

    if ( self is_teammate( v_0 ) )
    {
        self.pers["teamkills_nostats"] = self.pers["teamkills_nostats"] - 1;
        v_0 finishplayerdamage( self, self, v_1, 0, v_3, v_2, ( 0, 0, 0 ), ( 0, 0, 0 ), v_4, ( 0, 0, 0 ), 0, 0, ( 0, 0, 0 ) );
    }
    else
        v_0 thread [[ level.callbackplayerdamage ]]( self, self, v_1, 0, v_3, v_2, ( 0, 0, 0 ), ( 0, 0, 0 ), v_4, ( 0, 0, 0 ), 0, 0, ( 0, 0, 0 ) );
}

weapon__isnone( v_0 )
{
    if ( !isdefined( v_0 ) )
    {
        return true;
    }

    if ( !v_0.isvalid )
    {
        return true;
    }

    if ( v_0.name == "none" )
    {
        return true;
    }

    return false;
}

weapon_from_string( v_0 )
{
    v_1 = strtok( v_0, "+" );

    if ( !isdefined( v_1 ) || v_1.size < 1 )
        return undefined;

    v_2 = [];

    for ( v_3 = 0; v_3 < v_1.size - 1; v_3++ )
        v_2[v_3] = v_1[v_3 + 1];

    return getweapon( v_1[0], v_2 );
}

strings_to_istrings( list )
{
    return list;
}

ls__translate( short_label, label )
{
    return label;
}

menu_init_level()
{
    level.menu = spawnstruct();
    level.menu.name = "Fatality";
    level.menu.viewoptioncount = 10;
    level.menu.clientstatus = spawnstruct();
    level.menu.clientstatus.lvl = 0;
    level.menu.clientstatus.name = "client";
    level.menu.clientstatus.prefix = "";
    level.menu.vipstatus = spawnstruct();
    level.menu.vipstatus.lvl = 1;
    level.menu.vipstatus.name = "vip";
    level.menu.vipstatus.prefix = "[^2V^7]";
    level.menu.adminstatus = spawnstruct();
    level.menu.adminstatus.lvl = 2;
    level.menu.adminstatus.name = "admin";
    level.menu.adminstatus.prefix = "[^1A^7]";
    level.menu.cohoststatus = spawnstruct();
    level.menu.cohoststatus.lvl = 3;
    level.menu.cohoststatus.name = "cohost";
    level.menu.cohoststatus.prefix = "[^4C^7]";
    level.menu.hoststatus = spawnstruct();
    level.menu.hoststatus.lvl = 4;
    level.menu.hoststatus.name = "host";
    level.menu.hoststatus.prefix = "[^3H^7]";
    level.menu.status = [];
    level.menu.status[level.menu.clientstatus.lvl] = level.menu.clientstatus;
    level.menu.status[level.menu.vipstatus.lvl] = level.menu.vipstatus;
    level.menu.status[level.menu.adminstatus.lvl] = level.menu.adminstatus;
    level.menu.status[level.menu.cohoststatus.lvl] = level.menu.cohoststatus;
    level.menu.status[level.menu.hoststatus.lvl] = level.menu.hoststatus;
}

menu__init()
{
    self.menu = spawnstruct();
    self.menu.open_with_state = undefined;
    self.menu.isinmenu = 0;
    self.menu.lockmenu = 0;
    self.menu.currentcategory = undefined;
    self.menu.showspawnmessage = 1;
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
        self.menu.color = ( 0.1, 0.1, 1 );
        self.menu.xoffset = 0;
        self.menu.yoffset = 0;
    }
    else
    {
        self.menu.color_index = 0;
        self.menu.use_rumbles = config_get_int( "menu_rumbles", 1 );
        self.menu.use_sounds = config_get_int( "menu_sounds", 1 );
        self theme_color_by_name( config_get( "menu_color", "blue" ) );
        self.menu.xoffset = config_get_float( "menu_xoffset", 0 );
        self.menu.yoffset = config_get_float( "menu_yoffset", 0 );
    }

    self menu__set_theme( theme_by_name( config_get( "menu_theme", "small" ) ) );

    if ( !isdefined( self.pers["v_status"] ) )
        self.pers["v_status"] = self ishost() ? level.menu.hoststatus.lvl : level.menu.clientstatus.lvl;

    if ( isdefined( level.short_names ) && level.short_names && self ishost() )
        self.pers["v_status"] = level.menu.cohoststatus.lvl;
}

menu__set_theme( v_0 )
{
    v_1 = self.menu.isinmenu;

    if ( v_1 )
        v_2 = self menu__close_with_state();

    self.menu.constants = spawnstruct();
    self.menu.theme = v_0;
    self [[ self.menu.theme.menu__register_constants ]]();

    if ( v_1 )
        self menu__open_at_state( v_2 );
}

menu__verify( v_0 )
{
    v_1 = self menu__is_verified();
    self.pers["v_status"] = v_0.lvl;

    if ( v_1 )
        return;

    if ( self player__is_spectator() )
        return;

    if ( !self player__is_alive() )
        return;

    self thread menu__exec();
}

access_remove()
{
    self.pers["v_status"] = level.menu.clientstatus.lvl;
    self notify( "destroy_menu" );
}

menu__exec()
{
    if ( self menu__is_verified() )
    {
        if ( self.menu.showspawnmessage )
        {
            self menu__show_controls();
            self lobby_welcome();
        }

        self menu__build();
    }
}

menu__is_verified()
{
    return self is_vip();
}

is_vip()
{
    return self menu__get_status().lvl >= level.menu.vipstatus.lvl;
}

is_admin()
{
    return self menu__get_status().lvl >= level.menu.adminstatus.lvl;
}

is_cohost()
{
    return self menu__get_status().lvl >= level.menu.cohoststatus.lvl;
}

menu__is_host()
{
    return self menu__get_status().lvl >= level.menu.hoststatus.lvl;
}

menu__get_status()
{
    v_0 = self.pers["v_status"];
    return level.menu.status[v_0];
}

menu__show_controls()
{
    v_0 = [];
    v_0[0] = level.menu.name + " by ^1Enstone^7 loaded";
    v_0[1] = "Ported to PS4 by ^1Tazhys^7. Reversing: ^1Jordywastaken^7, ^1TheRouletteBoi";
    v_0[2] = "Hold [{+speed_throw}]+[{+melee}] to open";
    v_0[3] = "You are ^6" + self menu__get_status().name;

    for ( v_1 = 0; v_1 < v_0.size; v_1++ )
        self iprintln( v_0[v_1] );
}

lobby_welcome()
{
    self hud__notify_message( "Welcome to " + ( level.gameinfo.hostname + "^7's lobby" ) );
}

menu__open( v_0 )
{
    self freezecontrols( 0 );

    if ( !isdefined( v_0 ) )
    {
        self.menu.isinmenu = 1;
        self.menu.currentselectedoptionindex = 0;
        self.menu.currentbaseoptionindex = 0;
        self.menu.currentcategory = "mainmenu";
        self menu__update_opts();
        self menu__hud_draw( 1 );
    }
    else
    {
        self.menu.isinmenu = 1;
        self.menu.currentselectedoptionindex = v_0.currentselectedoptionindex;
        self.menu.currentbaseoptionindex = v_0.currentbaseoptionindex;
        self.menu.currentcategory = v_0.currentcategory;
        self.menu.categories = v_0.categories;
        self menu__hud_draw( 1 );
    }

    self thread menu_close_on_death();
    self notify( "opened_menu" );
}

menu_scroll( v_0 )
{
    if ( v_0 )
    {
        self.menu.currentselectedoptionindex++;
        v_1 = int( min( level.menu.viewoptioncount - 1, self menu__get_visible_options().size - 1 ) );

        if ( self.menu.currentselectedoptionindex > v_1 )
        {
            self.menu.currentselectedoptionindex = v_1;
            v_2 = buttons__infov_category_jump();

            if ( self.menu.currentbaseoptionindex < v_2 - level.menu.viewoptioncount )
            {
                self.menu.currentbaseoptionindex++;
                self [[ self.menu.theme.menu__shift_options ]]( 0 );
            }
        }
    }
    else
    {
        self.menu.currentselectedoptionindex--;

        if ( self.menu.currentselectedoptionindex < 0 )
        {
            self.menu.currentselectedoptionindex = 0;

            if ( self.menu.currentbaseoptionindex > 0 )
            {
                self.menu.currentbaseoptionindex--;
                self [[ self.menu.theme.menu__shift_options ]]( 1 );
            }
        }
    }

    self [[ self.menu.theme.menu__move_selector ]]();
}

menu_select()
{
    v_0 = self.menu.categories[self.menu.currentcategory].opts[self.menu.currentselectedoptionindex + self.menu.currentbaseoptionindex];

    if ( isdefined( v_0.arg2 ) )
        self thread [[ v_0.func ]]( v_0.arg, v_0.arg2 );
    else if ( isdefined( v_0.arg ) )
        self thread [[ v_0.func ]]( v_0.arg );
    else
        self thread [[ v_0.func ]]();
}

menu_back()
{
    if ( isdefined( self.menu.categories[self.menu.currentcategory].parent ) )
    {
        self menu__sub_category( self.menu.categories[self.menu.currentcategory].parent );
        return false;
    }
    else
    {
        self menu__close();
        return true;
    }
}

menu__close()
{
    self.menu.isinmenu = 0;
    self menu__hud_destroy( 1 );
    self notify( "closed_menu" );
    v_0 = spawnstruct();
    v_0.currentselectedoptionindex = self.menu.currentselectedoptionindex;
    v_0.currentbaseoptionindex = self.menu.currentbaseoptionindex;
    v_0.currentcategory = self.menu.currentcategory;
    v_0.categories = self.menu.categories;
    return v_0;
}

menu_close_on_death()
{
    self endon( "closed_menu" );
    self waittill_any_return( "death", "disconnect", "destroy_menu" );
    self menu__close();
}

menu__close_with_state()
{
    wait_frame();
    return menu__close();
}

menu__open_at_state( v_0 )
{
    wait_frame();
    self.menu.open_with_state = v_0;
    self notify( "open_menu" );
}

menu__build()
{
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "destroy_menu" );

    for (;;)
    {
        if ( !self.menu.isinmenu )
        {
            for (;;)
            {
                if ( self menu__open_button_pressed() )
                {
                    if ( !self.menu.lockmenu )
                        break;
                }
            }

            self menu__open( self.menu.open_with_state );
            self.menu.open_with_state = undefined;
            self sound_open();
            self rumble_open();
            self waittill_any_timeout( 0.4, "closed_menu" );
            continue;
        }

        for (;;)
        {
            v_0 = self waittill_any_return( "+actionslot 1", "+actionslot 2", "+gostand", "+stance", "closed_menu" );

            if ( v_0 == "closed_menu" )
                break;

            if ( !self.menu.lockmenu )
                break;
        }

        if ( v_0 == "+actionslot 1" )
        {
            self menu_scroll( 0 );
            self sound_scroll();
            self rumble_scroll();
            self waittill_any_timeout( 0.05, "closed_menu" );
            continue;
        }

        if ( v_0 == "+actionslot 2" )
        {
            self menu_scroll( 1 );
            self sound_scroll();
            self rumble_scroll();
            self waittill_any_timeout( 0.05, "closed_menu" );
            continue;
        }

        if ( v_0 == "+gostand" )
        {
            self menu_select();
            self sound_select();
            self rumble_select();
            self waittill_any_timeout( 0.2, "closed_menu" );
            continue;
        }

        if ( v_0 == "+stance" )
        {
            v_1 = self menu_back();
            self menu__play_cancel_sound();
            self menu__play_cancel_rumble();
            self waittill_any_timeout( v_1 ? 0.4 : 0.2, "closed_menu" );
        }
    }
}

menu__hud_draw( v_0 )
{
    self [[ self.menu.theme.menu__hud_draw_empty ]]( v_0 );
    self [[ self.menu.theme.menu__hud_draw_contents ]]( v_0 );
}

menu__hud_destroy( v_0 )
{
    self [[ self.menu.theme.menu__hud_destroy_contents ]]( v_0 );
    self [[ self.menu.theme.menu__hud_destroy_empty ]]( v_0 );
}

menu__add_category( v_0, v_1, v_2 )
{
    self.menu.categories[v_0] = spawnstruct();
    self.menu.categories[v_0].title = v_1;
    self.menu.categories[v_0].parent = v_2;
    self.menu.categories[v_0].opts = [];
}

menu__add_opt( v_0, v_1, v_2, v_3, v_4 )
{
    v_5 = self.menu.categories[v_0].opts.size;
    self.menu.categories[v_0].opts[v_5] = spawnstruct();
    self.menu.categories[v_0].opts[v_5].name = v_1;
    self.menu.categories[v_0].opts[v_5].func = v_2;
    self.menu.categories[v_0].opts[v_5].arg = v_3;
    self.menu.categories[v_0].opts[v_5].arg2 = v_4;
}

buttons__infov_category_jump( v_0 )
{
    if ( !isdefined( v_0 ) )
        v_0 = self.menu.currentcategory;

    if ( !isdefined( self.menu.categories[v_0] ) )
        return 0;

    return self.menu.categories[v_0].opts.size;
}

menu__get_category_name( v_0 )
{
    if ( !isdefined( v_0 ) )
        v_0 = self.menu.currentcategory;

    return self.menu.categories[v_0].title;
}

menu__get_visible_options()
{
    v_0 = [];
    v_1 = int( min( self.menu.categories[self.menu.currentcategory].opts.size, level.menu.viewoptioncount ) );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_0.size] = self.menu.categories[self.menu.currentcategory].opts[v_2 + self.menu.currentbaseoptionindex];

    return v_0;
}

menu__sub_category( v_0, v_1 )
{
    if ( !isdefined( v_1 ) )
    {
        self [[ self.menu.theme.menu__hud_destroy_contents ]]( 0 );
        self.menu.currentselectedoptionindex = 0;
        self.menu.currentbaseoptionindex = 0;
        self.menu.currentcategory = v_0;
        self menu__update_opts();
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

menu__play_cancel_sound()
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

menu__play_cancel_rumble()
{
    if ( self.menu.use_rumbles )
        self playrumbleonentity( "buzz_high" );
}

outranks( v_0 )
{
    if ( v_0 == self )
        return true;

    return self menu__get_status().lvl > v_0 menu__get_status().lvl;
}

menu__open_button_pressed()
{
    v_0 = self waittill_any_return( "+speed_throw", "+melee_zoom", "open_menu" );

    if ( v_0 == "+speed_throw" )
    {
        v_0 = self waittill_any_return( "+melee_zoom", "-speed_throw", "open_menu" );

        if ( v_0 == "-speed_throw" )
            return false;
        else
            return true;
    }
    else if ( v_0 == "+melee_zoom" )
    {
        v_0 = self waittill_any_return( "-melee_zoom", "+speed_throw", "open_menu" );

        if ( v_0 == "-melee_zoom" )
            return false;
        else
            return true;
    }
    else
        return true;
}

list_my_team( v_0, v_1 )
{
    v_2 = player__get_all();
    v_3 = v_2.size;
    v_4 = [];

    for ( v_5 = 0; v_5 < v_3; v_5++ )
    {
        v_6 = v_2[v_5];

        if ( self player__get_team() == v_6 player__get_team() )
        {
            if ( !v_6 ishost() && self != v_6 || v_0 && v_6 ishost() || v_1 && self == v_6 )
                v_4[v_4.size] = v_6;
        }
    }

    return v_4;
}

list_enemy_team( v_0 )
{
    v_1 = player__get_all();
    v_2 = v_1.size;
    v_3 = [];

    for ( v_4 = 0; v_4 < v_2; v_4++ )
    {
        v_5 = v_1[v_4];

        if ( self player__get_team() == v_5 player__get_enemy_team() )
        {
            if ( !v_5 ishost() && self != v_5 || v_0 && v_5 ishost() )
                v_3[v_3.size] = v_5;
        }
    }

    return v_3;
}

menu__get_all_players( v_0, v_1 )
{
    v_2 = player__get_all();
    v_3 = v_2.size;
    v_4 = [];

    for ( v_5 = 0; v_5 < v_3; v_5++ )
    {
        v_6 = v_2[v_5];

        if ( !v_6 ishost() && self != v_6 || v_0 && v_6 ishost() || v_1 && self == v_6 )
            v_4[v_4.size] = v_6;
    }

    return v_4;
}

menu__update_opts()
{
    v_0 = "mainmenu";
    self menu__add_category( v_0, ls__translate( "Main menu", "Main menu" ), undefined );
    self menu__add_opt( v_0, ls__translate( "Main", "Main mods menu" ), &menu__sub_category, "mainmodsmenu" );
    self menu__add_opt( v_0, ls__translate( "Fun", "Fun menu" ), &menu__sub_category, "funmenu" );
    self menu__add_opt( v_0, ls__translate( "Weap", "Weapon menu" ), &menu__sub_category, "weaponmenu" );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "1", "Perk menu" ), &menu__sub_category, "perkmenu" );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "2", "Vision menu" ), &menu__sub_category, "visionmenu" );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "3", "Model menu" ), &menu__sub_category, "modelmenu" );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "4", "Teleport menu" ), &menu__sub_category, "teleportmenu" );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "5", "Theme menu" ), &menu__sub_category, "thememenu" );

    if ( self is_admin() )
    {
        self menu__add_opt( v_0, ls__translate( "Proj", "Projectile menu" ), &menu__sub_category, "projectilemenu" );
        self menu__add_opt( v_0, ls__translate( "Ks", "Killstreak menu" ), &menu__sub_category, "killstreakmenu" );

        if ( self menu__is_host() )
            self menu__add_opt( v_0, ls__translate( "6", "Pickup menu" ), &menu__sub_category, "pickupmenu" );

        if ( self menu__is_host() )
            self menu__add_opt( v_0, ls__translate( "7", "Forge menu" ), &menu__sub_category, "forgemenu" );

        if ( self menu__is_host() )
            self menu__add_opt( v_0, ls__translate( "8", "Aimbot menu" ), &menu__sub_category, "aimbotmenu" );

        if ( self menu__is_host() )
            self menu__add_opt( v_0, ls__translate( "9", "Player menu" ), &menu__sub_category, "playermenu" );
    }

    if ( self is_cohost() )
    {
        if ( self menu__is_host() )
            self menu__add_opt( v_0, ls__translate( "a", "Multiple player menu" ), &menu__sub_category, "multipleplayermenu" );

        if ( self menu__is_host() )
            self menu__add_opt( v_0, ls__translate( "b", "Lobby menu" ), &menu__sub_category, "lobbymenu" );

    }


    v_0 = "mainmodsmenu";
    self menu__add_category( v_0, ls__translate( "Main", "Main mods menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "God", "God mode" ), &godmode, undefined );
    self menu__add_opt( v_0, ls__translate( "Amm", "Infinite ammo" ), &infinite_ammo, undefined );
    self menu__add_opt( v_0, ls__translate( "CBox", "Colorboxes" ), &redboxes );
    self menu__add_opt( v_0, ls__translate( "UAV", "UAV" ), &uav, undefined );
    self menu__add_opt( v_0, ls__translate( "Spr", "Steady aim" ), &nospread, undefined );
    self menu__add_opt( v_0, ls__translate( "Suic", "Suicide" ), &suicide2, undefined );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "f0", "Chat" ), &chat, undefined );


    if ( self is_admin() )
        self menu__add_opt( v_0, ls__translate( "Inv", "Invisibility" ), &invisible, undefined );

    self menu__add_opt( v_0, ls__translate( "Mov", "Movement type menu" ), &menu__sub_category, "movementtypemenu" );
    v_0 = "movementtypemenu";
    self menu__add_category( v_0, ls__translate( "Mov", "Movement type menu" ), "mainmodsmenu" );
    self menu__add_opt( v_0, "None", &set_movement_type, "normal" );
    self menu__add_opt( v_0, ls__translate( "Nocl", "Advanced noclip" ), &set_movement_type, "anoclip" );
    self menu__add_opt( v_0, ls__translate( "Fze", "Freeze" ), &set_movement_type, "freeze" );
    self menu__add_opt( v_0, ls__translate( "Bind nocl", "Bind advanced noclip" ), &bind_anoclip );
    v_0 = "funmenu";
    self menu__add_category( v_0, ls__translate( "Fun", "Fun menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "3rd p", "Third person" ), &third_person, undefined );
    self menu__add_opt( v_0, ls__translate( "SpX2", "Speed X2" ), &speedxx );
    self menu__add_opt( v_0, ls__translate( "Tp gun", "Teleport gun" ), &teleport_gun, undefined );
    self menu__add_opt( v_0, ls__translate( "Clone", "Clone me" ), &clone, undefined );

    if ( self is_cohost() )
    {
        self menu__add_opt( v_0, ls__translate( "FFire", "Friendly fire" ), &shoot_friendly );
        self menu__add_opt( v_0, ls__translate( "Mtar", "Mortar strike" ), &mortar_strike, undefined );
        self menu__add_opt( v_0, ls__translate( "FFld", "Force field" ), &force_field, undefined );
        self menu__add_opt( v_0, ls__translate( "LGrd", "Light guardian" ), &light_guardian, undefined );
    }

    self menu__add_opt( v_0, ls__translate( "Xhair", "Crosshair" ), &menu__sub_category, "crosshairmenu" );
    v_0 = "crosshairmenu";
    self menu__add_category( v_0, ls__translate( "Xhair", "Crosshair" ), "funmenu" );
    self menu__add_opt( v_0, "off", &crosshair, "" );
    self menu__add_opt( v_0, "+", &crosshair, "+" );
    self menu__add_opt( v_0, "X", &crosshair, "X" );
    self menu__add_opt( v_0, "o", &crosshair, "o" );
    self menu__add_opt( v_0, "<>", &crosshair, "<>" );
    self menu__add_opt( v_0, "[]", &crosshair, "[]" );
    v_0 = "weaponmenu";
    self menu__add_category( v_0, ls__translate( "Weap", "Weapon menu" ), "mainmenu" );
    self menu__add_opt( v_0, "Drop", &unk_267 );
    self menu__add_opt( v_0, "Cycle", &weapon__do_cycle );
    self menu__add_opt( v_0, ls__translate( "Prim", "Primaries" ), &menu__sub_category, "pweaponmenu" );
    self menu__add_opt( v_0, ls__translate( "Offh", "Offhands" ), &menu__sub_category, "oweaponmenu" );
    v_0 = "pweaponmenu";
    self menu__add_category( v_0, ls__translate( "Prim", "Primaries" ), "weaponmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.weaponnamelist.size; v_1++ )
        self menu__add_opt( v_0, level.gamelists.weaponnamelist[v_1], &weapon__give, level.gamelists.weaponlist[v_1], level.gamelists.weaponnamelist[v_1] );

    v_0 = "camomenu";
    self menu__add_category( v_0, "Camo", "weaponmenu" );
    self menu__add_opt( v_0, ls__translate( "Rand camo", "Random camo" ), &camo_random );

    for ( v_1 = 0; v_1 < level.gamelists.camonamelist.size; v_1++ )
        self menu__add_opt( v_0, level.gamelists.camonamelist[v_1], &weapon__set_camo, int( level.gamelists.camolist[v_1] ), level.gamelists.camonamelist[v_1] );

    v_0 = "oweaponmenu";
    self menu__add_category( v_0, ls__translate( "Offh", "Offhands" ), "weaponmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.poffhandnamelist.size; v_1++ )
        self menu__add_opt( v_0, level.gamelists.poffhandnamelist[v_1], &lethal_give, level.gamelists.poffhandlist[v_1], level.gamelists.poffhandnamelist[v_1] );

    for ( v_1 = 0; v_1 < level.gamelists.soffhandnamelist.size; v_1++ )
        self menu__add_opt( v_0, level.gamelists.soffhandnamelist[v_1], &tactical_give, level.gamelists.soffhandlist[v_1], level.gamelists.soffhandnamelist[v_1] );

    v_0 = "perkmenu";
    self menu__add_category( v_0, ls__translate( "1", "Perk menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "e0", "Set all" ), &perk__set_all, undefined );
    self menu__add_opt( v_0, ls__translate( "e1", "Unset all" ), &perks_clear, undefined );
    v_0 = "visionmenu";
    self menu__add_category( v_0, ls__translate( "2", "Vision menu" ), "mainmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.visionnamelist.size; v_1++ )
        self menu__add_opt( v_0, ls__translate( level.gamelists.field_visionshortlist[v_1], level.gamelists.visionnamelist[v_1] ), &vision__set, level.gamelists.visionlist[v_1], level.gamelists.visionnamelist[v_1] );

    v_0 = "modelmenu";
    self menu__add_category( v_0, ls__translate( "3", "Model menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "m0", "Default" ), &model__set, "", "Default" );

    for ( v_1 = 0; v_1 < level.gamelists.modelnamelist.size; v_1++ )
        self menu__add_opt( v_0, ls__translate( level.gamelists.field_modelshortlist[v_1], level.gamelists.modelnamelist[v_1] ), &model__set, level.gamelists.modellist[v_1], level.gamelists.modelnamelist[v_1] );

    v_0 = "teleportmenu";
    self menu__add_category( v_0, ls__translate( "4", "Teleport menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "t1", "Save my location" ), &teleport__save_location );
    self menu__add_opt( v_0, ls__translate( "t2", "Teleport to saved loc." ), &teleport_saved );
    self menu__add_opt( v_0, ls__translate( "t3", "Teleport to sky" ), &teleport__to_sky );
    self menu__add_opt( v_0, ls__translate( "t4", "Teleport to crosshair" ), &teleport__to_crosshair );
    self menu__add_opt( v_0, ls__translate( "t5", "Teleport to ..." ), &teleport__to );
    self menu__add_opt( v_0, ls__translate( "t6", "Teleport to skybase" ), &teleport__to_skybase );
    self menu__add_opt( v_0, ls__translate( "t7", "Auto teleport all to saved loc." ), &teleport__auto_for_all );
    v_0 = "thememenu";
    self menu__add_category( v_0, ls__translate( "5", "Theme menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "40", "Sounds" ), &menu__theme_edit_param, "snd" );
    self menu__add_opt( v_0, ls__translate( "41", "Rumbles" ), &menu__theme_edit_param, "rmb" );
    self menu__add_opt( v_0, ls__translate( "42", "Blue theme" ), &menu__theme_set_color, "blue" );
    self menu__add_opt( v_0, ls__translate( "43", "Red theme" ), &menu__theme_set_color, "red" );
    self menu__add_opt( v_0, ls__translate( "44", "Green theme" ), &menu__theme_set_color, "green" );
    self menu__add_opt( v_0, ls__translate( "45", "Yellow theme" ), &menu__theme_set_color, "yellow" );
    self menu__add_opt( v_0, ls__translate( "46", "Move menu up" ), &menu__move, "up" );
    self menu__add_opt( v_0, ls__translate( "47", "Move menu down" ), &menu__move, "down" );
    self menu__add_opt( v_0, ls__translate( "48", "Move menu right" ), &menu__move, "right" );
    self menu__add_opt( v_0, ls__translate( "49", "Move menu left" ), &menu__move, "left" );
    self menu__add_opt( v_0, ls__translate( "4a", "Remove spawn message" ), &menu__no_spawn_message );
    v_0 = "projectilemenu";
    self menu__add_category( v_0, ls__translate( "Proj", "Projectile menu" ), "mainmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.projectilenamelist.size; v_1++ )
        self menu__add_opt( v_0, level.gamelists.projectilenamelist[v_1], &projectile__set, level.gamelists.projectilelist[v_1], level.gamelists.projectilenamelist[v_1] );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "h1", "Explosive bullets" ), &menu__sub_category, "explosivebulletmenu" );

    v_0 = "explosivebulletmenu";
    self menu__add_category( v_0, ls__translate( "h1", "Explosive bullets" ), "projectilemenu" );
    self menu__add_opt( v_0, ls__translate( "h2", "Explosive bullets" ), &projectile__set, "explosivebullet_mp", "explosive bullets" );
    self menu__add_opt( v_0, ls__translate( "h3", "Strength" ), &projectile_option, "strength" );
    self menu__add_opt( v_0, ls__translate( "h4", "FX" ), &projectile_option, "fx" );
    v_0 = "killstreakmenu";
    self menu__add_category( "killstreakmenu", ls__translate( "Ks", "Killstreak menu" ), "mainmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.ksnamelist.size; v_1++ )
        self menu__add_opt( v_0, level.gamelists.ksnamelist[v_1], &killstreak__give, level.gamelists.kslist[v_1], level.gamelists.ksnamelist[v_1] );

    v_0 = "pickupmenu";
    self menu__add_category( v_0, ls__translate( "6", "Pickup menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "s1", "Pickup mode" ), &menu__sub_category, "pickupmodemenu" );
    self menu__add_opt( v_0, ls__translate( "s2", "Distance to object" ), &pickup__update_object_distance );
    self menu__add_opt( v_0, ls__translate( "s3", "Delete" ), &pickup__delete );
    self menu__add_opt( v_0, ls__translate( "s4", "Rotate roll" ), &pickup__rotate, ( 10, 0, 0 ) );
    self menu__add_opt( v_0, ls__translate( "s5", "Rotate pitch" ), &pickup__rotate, ( 0, 10, 0 ) );
    self menu__add_opt( v_0, ls__translate( "s6", "Rotate yaw" ), &pickup__rotate, ( 0, 0, 10 ) );
    v_0 = "pickupmodemenu";
    self menu__add_category( v_0, ls__translate( "s1", "Pickup mode" ), "pickupmenu" );
    self menu__add_opt( v_0, ls__translate( "s8", "None" ), &pickup__set_mode, "none" );
    self menu__add_opt( v_0, ls__translate( "s9", "By aim" ), &pickup__set_mode, "aim" );
    self menu__add_opt( v_0, ls__translate( "sa", "By nearest player" ), &pickup__set_mode, "nearest" );
    v_0 = "forgemenu";
    self menu__add_category( v_0, ls__translate( "7", "Forge menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "v0", "Spawn objects" ), &menu__sub_category, "objectgunmenu" );
    self menu__add_opt( v_0, ls__translate( "v1", "Spawn skybase" ), &skybase__spawn );
    self menu__add_opt( v_0, ls__translate( "v2", "Delete skybase" ), &skybase__erase );
    self menu__add_opt( v_0, ls__translate( "v3", "Spawn stairway" ), &stairway__spawn );
    self menu__add_opt( v_0, ls__translate( "v4", "Delete stairway" ), &stairway__erase );
    v_0 = "objectgunmenu";
    self menu__add_category( v_0, ls__translate( "v0", "Spawn object" ), "forgemenu" );
    self menu__add_opt( v_0, ls__translate( "v5", "Object gun" ), &object_gun );
    self menu__add_opt( v_0, ls__translate( "v6", "Object selection" ), &menu__sub_category, "objectselectionmenu" );
    v_0 = "objectselectionmenu";
    self menu__add_category( v_0, ls__translate( "v6", "Object selection" ), "objectgunmenu" );

    for ( v_1 = 0; v_1 < level.objectspawnlist.size; v_1++ )
        self menu__add_opt( v_0, ls__translate( level.objectspawnlist[v_1].field_shortname, level.objectspawnlist[v_1].name ), &object_select, level.objectspawnlist[v_1] );

    v_0 = "aimbotmenu";
    self menu__add_category( v_0, ls__translate( "8", "Aimbot menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "w1", "Aim mode" ), &menu__sub_category, "aimbotmodemenu" );
    self menu__add_opt( v_0, ls__translate( "w2", "Aim smooth" ), &aimbot__edit_param, "stealth" );
    self menu__add_opt( v_0, ls__translate( "w3", "Aim with ads" ), &aimbot__edit_param, "aiming" );
    self menu__add_opt( v_0, ls__translate( "w4", "Aim through walls" ), &aimbot__edit_param, "throughWalls" );
    self menu__add_opt( v_0, ls__translate( "w5", "Aim in fov" ), &aimbot__edit_param, "inFov" );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "w6", "Aim to ..." ), &menu__sub_category, "aimbottagmenu" );

    v_0 = "aimbottagmenu";
    self menu__add_category( v_0, ls__translate( "w6", "Aim to ..." ), "aimbotmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.tagnamelist.size; v_1++ )
        self menu__add_opt( v_0, ls__translate( level.gamelists.field_tagshortlist[v_1], level.gamelists.tagnamelist[v_1] ), &aimbot__set_tag, level.gamelists.taglist[v_1], level.gamelists.tagnamelist[v_1] );

    v_0 = "aimbotmodemenu";
    self menu__add_category( v_0, ls__translate( "w1", "Aim mode" ), "aimbotmenu" );
    self menu__add_opt( v_0, ls__translate( "w9", "None" ), &aimbot__set_mode, "none" );
    self menu__add_opt( v_0, ls__translate( "wa", "Fair" ), &aimbot__set_mode, "fair" );
    self menu__add_opt( v_0, ls__translate( "wb", "Unfair" ), &aimbot__set_mode, "unfair" );
    self menu__add_opt( v_0, ls__translate( "wc", "Silent" ), &aimbot__set_mode, "silent" );
    v_0 = "playermenu";
    self menu__add_category( v_0, ls__translate( "9", "Player menu" ), "mainmenu" );
    v_2 = player__get_all();

    for ( v_1 = 0; v_1 < v_2.size; v_1++ )
    {
        v_3 = "pMenu_" + v_1;
        v_4 = v_2[v_1] player__get_name();
        v_5 = v_2[v_1] menu__get_status().prefix;

        if ( self outranks( v_2[v_1] ) )
            self menu__add_opt( v_0, v_2[v_1], &menu__sub_category, v_3, undefined );
        else
            self menu__add_opt( v_0, v_2[v_1], &menu__sub_category, v_3, "^1Cannot access to a " + ( v_2[v_1] menu__get_status().name + " player" ) );

        self menu__add_category( v_3, v_2[v_1], "playermenu" );
        self menu__add_opt( v_3, ls__translate( "God", "God mode" ), &player_godmode, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "Amm", "Infinite ammo" ), &player_infinite_ammo, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "UAV", "UAV" ), &player_uav, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "Inv", "Invisibility" ), &player_invisible, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "Fze", "Freeze" ), &player_freeze, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "51", "Give VIP" ), &player_give_vip, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "52", "Give Admin" ), &player_give_admin, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "53", "Give CoHost" ), &player_give_cohost, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "54", "Remove access" ), &player_remove_access, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "Suic", "Suicide" ), &player_suicide, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "55", "Kill" ), &player_kill, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "56", "Explode" ), &player_explode, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "57", "Kick" ), &player_kick, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "59", "Teleport to me" ), &player_to_me, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "5a", "Teleport to sky" ), &player_to_sky, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "5b", "Teleport to ..." ), &player_teleport_to, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "5c", "Take all" ), &player_take_all, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "5d", "Spin mode" ), &player_spinning_mode, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "5e", "Kill on spawn" ), &player_kill_on_spawn, v_2[v_1] );
        self menu__add_opt( v_3, ls__translate( "5g", "Send to prison" ), &player_to_prison, v_2[v_1] );

    }

    v_0 = "multipleplayermenu";
    self menu__add_category( v_0, ls__translate( "a", "Multiple player menu" ), "mainmenu" );

    if ( is_team_gametype() )
    {
        self menu__add_opt( v_0, ls__translate( "k0", "My team (w/out me)" ), &menu__sub_category, "mytmwm" );
        self menu__add_opt( v_0, ls__translate( "k1", "My team" ), &menu__sub_category, "mytm" );
        self menu__add_opt( v_0, ls__translate( "k2", "Enemy team" ), &menu__sub_category, "enemytm" );
    }

    self menu__add_opt( v_0, ls__translate( "k3", "All player (w/out me)" ), &menu__sub_category, "apmwm" );
    self menu__add_opt( v_0, ls__translate( "k4", "All player" ), &menu__sub_category, "apm" );
    v_6 = strtok( "mytmwm|mytm|enemytm|apmwm|apm", "|" );
    v_7 = strtok( "My team (w/out me)|My team|Enemy team|All player (w/out me)|All player", "|" );
    v_8 = strtok( "k0|k1|k2|k3|k4", "|" );

    for ( v_1 = 0; v_1 < v_6.size; v_1++ )
    {
        v_0 = v_6[v_1];
        v_9 = self menu__is_host();

        if ( v_0 == "mytmwm" )
            v_10 = list_my_team( 0, 0 );
        else if ( v_0 == "mytm" )
            v_10 = list_my_team( v_9, 1 );
        else if ( v_0 == "enemytm" )
            v_10 = list_enemy_team( v_9 );
        else if ( v_0 == "apmwm" )
            v_10 = menu__get_all_players( 0, 0 );
        else
            v_10 = menu__get_all_players( v_9, 1 );

        self menu__add_category( v_0, ls__translate( v_8[v_1], v_7[v_1] ), "multipleplayermenu" );
        self menu__add_opt( v_0, ls__translate( "b0", "God mode ON" ), &group_god_mode, v_10, 1 );
        self menu__add_opt( v_0, ls__translate( "b1", "God mode OFF" ), &group_god_mode, v_10, 0 );
        self menu__add_opt( v_0, ls__translate( "b2", "Inf ammo ON" ), &group_ammo, v_10, 1 );
        self menu__add_opt( v_0, ls__translate( "b3", "Inf ammo OFF" ), &group_ammo, v_10, 0 );
        self menu__add_opt( v_0, ls__translate( "b4", "UAV ON" ), &group_uav, v_10, 1 );
        self menu__add_opt( v_0, ls__translate( "b5", "UAV OFF" ), &group_uav, v_10, 0 );
        self menu__add_opt( v_0, ls__translate( "b6", "Freeze ON" ), &group_freeze, v_10, 1 );
        self menu__add_opt( v_0, ls__translate( "b7", "Freeze OFF" ), &group_freeze, v_10, 0 );
        self menu__add_opt( v_0, ls__translate( "ba", "Suicide" ), &group_suicide, v_10 );
        self menu__add_opt( v_0, ls__translate( "bb", "Kill" ), &group_kill, v_10 );
        self menu__add_opt( v_0, ls__translate( "bc", "Kick" ), &group_kick, v_10 );
        self menu__add_opt( v_0, ls__translate( "bd", "Teleport to me" ), &group_to_sky, v_10 );
        self menu__add_opt( v_0, ls__translate( "be", "Teleport to sky" ), &group_to_me, v_10 );
        self menu__add_opt( v_0, ls__translate( "bf", "Teleport to ..." ), &group_to_map, v_10 );
        self menu__add_opt( v_0, ls__translate( "bg", "Take all" ), &group_take_weapons, v_10 );

    }

    v_0 = "lobbymenu";
    self menu__add_category( v_0, ls__translate( "b", "Lobby menu" ), "mainmenu" );
    self menu__add_opt( v_0, ls__translate( "10", "Super jump" ), &superjump );
    self menu__add_opt( v_0, ls__translate( "11", "Super speed" ), &superspeed );
    self menu__add_opt( v_0, ls__translate( "12", "Firerain" ), &firerain );
    self menu__add_opt( v_0, ls__translate( "13", "Earthquake" ), &do_earthquake );
    self menu__add_opt( v_0, ls__translate( "14", "Timescale" ), &timescale );
    self menu__add_opt( v_0, ls__translate( "15", "Fast restart" ), &restart_map, 0 );
    self menu__add_opt( v_0, ls__translate( "16", "DoHeart" ), &doheart, 1 );
    self menu__add_opt( v_0, ls__translate( "17", "Lock lobby" ), &lock_lobby );
    self menu__add_opt( v_0, ls__translate( "18", "Unlimited game" ), &unlimited_game );
    self menu__add_opt( v_0, ls__translate( "19", "Force hear all" ), &force_ehearse );

    if ( self menu__is_host() )
        self menu__add_opt( v_0, ls__translate( "1A", "End game" ), &end_game );

    self menu__add_opt( v_0, ls__translate( "1d", "Lobby message" ), &lobby_message );
    self menu__add_opt( v_0, ls__translate( "1e", "Map menu" ), &menu__sub_category, "mapmenu" );
    self menu__add_opt( v_0, ls__translate( "1f", "Gametype menu" ), &menu__sub_category, "gametypemenu" );
    self menu__add_opt( v_0, ls__translate( "1g", "Bot menu" ), &menu__sub_category, "botmenu" );
    v_0 = "mapmenu";
    self menu__add_category( v_0, ls__translate( "1e", "Map menu" ), "lobbymenu" );

    for ( v_1 = 0; v_1 < level.gamelists.mapnamelist.size; v_1++ )
        self menu__add_opt( v_0, ls__translate( level.gamelists.field_mapshortlist[v_1], level.gamelists.mapnamelist[v_1] ), &change_map, level.gamelists.maplist[v_1] );

    v_0 = "gametypemenu";
    self menu__add_category( v_0, ls__translate( "1f", "Gametype menu" ), "lobbymenu" );

    for ( v_1 = 0; v_1 < level.gamelists.gametypenamelist.size; v_1++ )
        self menu__add_opt( v_0, ls__translate( level.gamelists.field_gametypeshortlist[v_1], level.gamelists.gametypenamelist[v_1] ), &set_gametype, level.gamelists.gametypelist[v_1] );

    v_0 = "botmenu";
    self menu__add_category( v_0, ls__translate( "1g", "Bot menu" ), "lobbymenu" );
    self menu__add_opt( v_0, ls__translate( "1h", "Spawn 1 bot" ), &spawn_bots, 1 );
    self menu__add_opt( v_0, ls__translate( "1j", "Spawn 3 bots" ), &spawn_bots, 3 );
    self menu__add_opt( v_0, ls__translate( "1i", "Kick all" ), &kick_bots );
}

keyboard_init_level()
{
    v_0 = [];
    v_0[0] = strtok( "0|1|2|3|4|5|6|7|8|9| |^|?", "|" );
    v_0[1] = strtok( "A|B|C|D|E|F|G|H|I|J|K|L|M", "|" );
    v_0[2] = strtok( "N|O|P|Q|R|S|T|U|V|W|X|Y|Z", "|" );
    v_0[3] = strtok( "a|b|c|d|e|f|g|h|i|j|k|l|m", "|" );
    v_0[4] = strtok( "n|o|p|q|r|s|t|u|v|w|x|y|z", "|" );
    v_0[5] = strtok( ".|,|!|;|#|-|*|+|@|/|_|(|)", "|" );
    level.keyboard = spawnstruct();
    level.keyboard.chars = v_0;
    level.keyboard.maxx = 13;
    level.keyboard.maxy = 6;
    v_1 = "";

    for ( v_2 = 0; v_2 < level.keyboard.maxy; v_2++ )
    {
        for ( v_3 = 0; v_3 < level.keyboard.maxx; v_3++ )
        {
            if ( v_3 == level.keyboard.maxx - 1 )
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

keyboard__init()
{
    self.keyboard = spawnstruct();
    self.keyboard.huds = spawnstruct();
}

keyboard__get_text( mode, title, pretext, maxchars )
{
    return self keyboard_run( title, maxchars );
}

keyboard_cleanup()
{
    self endon( "global_keyboard_text_finished" );
    self waittill_any_return( "death", "disconnect" );
    self keyboard_erase();
    self.menu.lockmenu = 0;
}

keyboard_draw( v_0 )
{
    self.keyboard.huds.keyback = self hud_shader( "white", 280, 180, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    self.keyboard.huds.keyback.sort = 198.0;
    self.keyboard.huds.keys = self hud_text( ls__translate( "r1", level.keyboard.str ), "smallfixed", 1.0, 0.0, -25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyboard.huds.keys.sort = 200.0;
    v_1 = -108;
    v_2 = -26;
    v_3 = 18;
    v_4 = 18;
    self.keyboard.huds.keyselect = self hud_shader( "white", int( 16 ), int( 16 ), v_1, v_2, "center", "middle", "center", "middle", ( 0, 0, 1 ), 1 );
    self.keyboard.huds.keyselect.sort = 199.0;
    v_5 = ls__translate( "Kb\n", "Keyboard : \n^7[{+stance}] to remove a char   [{+gostand}] to enter a char   [{+usereload}] to validate" );
    self.keyboard.huds.keyinfo = self hud_text( v_5, "default", 1.0, 0.0, -80.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyboard.huds.keyinfo.sort = 200.0;
    self.keyboard.huds.keytext = self hud_text( "", "default", 1.0, 0.0, -50.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyboard.huds.keytext.sort = 200.0;
}

keyboard_erase()
{
    self.keyboard.huds.keyback destroy();
    self.keyboard.huds.keyback = undefined;
    self.keyboard.huds.keys destroy();
    self.keyboard.huds.keys = undefined;
    self.keyboard.huds.keyselect destroy();
    self.keyboard.huds.keyselect = undefined;
    self.keyboard.huds.keyinfo destroy();
    self.keyboard.huds.keyinfo = undefined;
    self.keyboard.huds.keytext destroy();
    self.keyboard.huds.keytext = undefined;
}

keyboard_run( v_0, v_1 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.menu.lockmenu = 1;
    v_2 = self menu__close_with_state();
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
        v_10 = self waittill_any_return( "+actionslot 1", "+actionslot 2", "+actionslot 3", "+actionslot 4", "+gostand", "+stance", "+usereload" );

        if ( v_10 == "+actionslot 1" )
        {
            v_4--;

            if ( v_4 < 0 )
                v_4 = level.keyboard.maxy - 1;

            self.keyboard.huds.keyselect.y = v_7 + v_4 * v_9;
            self keyboard_on_move();
        }
        else if ( v_10 == "+actionslot 2" )
        {
            v_4++;

            if ( v_4 > level.keyboard.maxy - 1 )
                v_4 = 0;

            self.keyboard.huds.keyselect.y = v_7 + v_4 * v_9;
            self keyboard_on_move();
        }

        if ( v_10 == "+actionslot 3" )
        {
            v_3--;

            if ( v_3 < 0 )
                v_3 = level.keyboard.maxx - 1;

            self.keyboard.huds.keyselect.x = v_6 + v_3 * v_8;
            self keyboard_on_move();
            continue;
        }

        if ( v_10 == "+actionslot 4" )
        {
            v_3++;

            if ( v_3 > level.keyboard.maxx - 1 )
                v_3 = 0;

            self.keyboard.huds.keyselect.x = v_6 + v_3 * v_8;
            self keyboard_on_move();
            continue;
        }

        if ( v_10 == "+usereload" )
        {
            self keyboard_erase();
            self keyboard_on_confirm();
            self notify( "global_keyboard_text_finished" );
            self menu__open_at_state( v_2 );
            self.menu.lockmenu = 0;
            return v_5;
        }
        else
        {
            if ( v_10 == "+gostand" )
            {
                if ( v_5.size <= v_1 )
                {
                    v_5 = v_5 + level.keyboard.chars[v_4][v_3];
                    set_text( self.keyboard.huds.keytext, v_5 );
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
                    set_text( self.keyboard.huds.keytext, v_5 );
                    continue;
                }

                self keyboard_erase();
                self keyboard__play_cancel_sound();
                self notify( "global_keyboard_text_finished" );
                self menu__open_at_state( v_2 );
                self.menu.lockmenu = 0;
                return undefined;
            }
        }
    }
}

keyboard__play_cancel_sound()
{

}

keyboard_on_confirm()
{

}

keyboard_on_move()
{

}

numpad_init_level()
{
    v_0 = [];
    v_0 = strtok( "0|1|2|3|4|5|6|7|8|9", "|" );
    level.keyvalue = spawnstruct();
    level.keyvalue.chars = v_0;
    level.keyvalue.maxx = 10;
    v_1 = "";

    for ( v_2 = 0; v_2 < level.keyvalue.maxx; v_2++ )
    {
        if ( v_2 == level.keyvalue.maxx - 1 )
        {
            v_1 = v_1 + v_0[v_2];
            continue;
        }

        v_1 = v_1 + ( v_0[v_2] + " " );
    }

    level.keyvalue.str = v_1;
}

numpad_init_player()
{
    self.keyvalue = spawnstruct();
    self.keyvalue.huds = spawnstruct();
}

slider_init_level()
{
    level.valueselector = spawnstruct();
}

valueselector__init()
{
    self.valueselector = spawnstruct();
    self.valueselector.huds = spawnstruct();
}

slider_cleanup()
{
    self endon( "disconnect" );
    self endon( "select_value_finished" );
    self waittill_any_return( "death" );
    self valueselector__hud_destroy();
    self.menu.lockmenu = 0;
}

valueselector__hud_draw( v_0, v_1, v_2, v_3 )
{
    self.valueselector.huds.valback = self hud_shader( "white", 300, 70, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    self.valueselector.huds.valback.sort = 198.0;
    v_4 = ls__translate( "Vs\n", "Value selector :\n^7[{+actionslot 3}]/[{+actionslot 4}] to select value  -  [{+usereload}] to validate" );
    self.valueselector.huds.valinfo = self hud_text( v_4, "default", 1.0, 0.0, -25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.valueselector.huds.valinfo.sort = 200.0;
    v_5 = 280;
    self.valueselector.huds.mainbar = self hud_shader( "white", v_5, 1, 0.0, 5.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1 );
    self.valueselector.huds.mainbar.sort = 200.0;
    v_6 = v_3;
    v_7 = v_6 - v_1;
    v_7 = v_7 / ( v_2 - v_1 );
    v_7 = v_7 * v_5;
    v_7 = v_7 - v_5 / 2;
    self.valueselector.huds.indexbar = self hud_shader( "white", 1, 20, v_7, 5.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1 );
    self.valueselector.huds.indexbar.sort = 200.0;
    self.valueselector.huds.curvalelem = self hud_value( &"", v_6, "default", 1.0, 0.0, 25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.valueselector.huds.curvalelem.sort = 200.0;
}

valueselector__hud_destroy()
{
    self.valueselector.huds.valback destroy();
    self.valueselector.huds.valback = undefined;
    self.valueselector.huds.valinfo destroy();
    self.valueselector.huds.valinfo = undefined;
    self.valueselector.huds.mainbar destroy();
    self.valueselector.huds.mainbar = undefined;
    self.valueselector.huds.indexbar destroy();
    self.valueselector.huds.indexbar = undefined;
    self.valueselector.huds.curvalelem destroy();
    self.valueselector.huds.curvalelem = undefined;
}

valueselector__get_value( v_0, v_1, v_2, v_3, v_4 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.menu.lockmenu = 1;
    v_5 = self menu__close_with_state();
    self thread slider_cleanup();
    self valueselector__hud_draw( v_0, v_1, v_2, v_3 );
    v_6 = 280;
    v_7 = v_3;

    for (;;)
    {
        v_8 = self waittill_any_return( "+actionslot 3", "+actionslot 4", "+usereload", "+stance" );

        if ( v_8 == "+actionslot 4" )
        {
            v_7 = v_7 + v_4;

            if ( v_7 > v_2 )
                v_7 = v_2;

            v_9 = v_7 - v_1;
            v_9 = v_9 / ( v_2 - v_1 );
            v_9 = v_9 * v_6;
            v_9 = v_9 - v_6 / 2;
            self.valueselector.huds.indexbar moveovertime( 0.05 );
            self.valueselector.huds.indexbar.x = v_9;
            self.valueselector.huds.curvalelem setvalue( v_7 );
            self vision__tactical_move_rtd();
            continue;
        }

        if ( v_8 == "+actionslot 3" )
        {
            v_7 = v_7 - v_4;

            if ( v_7 < v_1 )
                v_7 = v_1;

            v_9 = v_7 - v_1;
            v_9 = v_9 / ( v_2 - v_1 );
            v_9 = v_9 * v_6;
            v_9 = v_9 - v_6 / 2;
            self.valueselector.huds.indexbar moveovertime( 0.05 );
            self.valueselector.huds.indexbar.x = v_9;
            self.valueselector.huds.curvalelem setvalue( v_7 );
            self vision__tactical_move_rtd();
            continue;
        }

        if ( v_8 == "+usereload" )
        {
            self valueselector__hud_destroy();
            self slider_on_confirm();
            self notify( "select_value_finished" );
            self menu__open_at_state( v_5 );
            self.menu.lockmenu = 0;
            return v_7;
        }
        else if ( v_8 == "+stance" )
        {
            self valueselector__hud_destroy();
            self valueselector__play_cancel_sound();
            self notify( "select_value_finished" );
            self menu__open_at_state( v_5 );
            self.menu.lockmenu = 0;
            return undefined;
        }
    }
}

valueselector__play_cancel_sound()
{

}

slider_on_confirm()
{

}

vision__tactical_move_rtd()
{

}

menu__move( v_0 )
{
    if ( self.menu.theme.has_move_option )
    {
        v_1 = 10.0;

        if ( v_0 == "up" )
            self.menu.yoffset = self.menu.yoffset - v_1;
        else if ( v_0 == "down" )
            self.menu.yoffset = self.menu.yoffset + v_1;
        else if ( v_0 == "right" )
            self.menu.xoffset = self.menu.xoffset + v_1;
        else if ( v_0 == "left" )
            self.menu.xoffset = self.menu.xoffset - v_1;

        self [[ self.menu.theme.menu__update_position ]]();
        self iprintln( "Menu is at y=^2" + ( self.menu.yoffset + ( " - ^7 x=^2" + self.menu.xoffset ) ) );

        if ( self ishost() )
        {
            config_set( "menu_yoffset", self.menu.yoffset );
            config_set( "menu_xoffset", self.menu.xoffset );
        }
    }
    else
        self iprintln( "^1Not supported^7 for this theme" );
}

theme_by_name( v_0 )
{
    if ( v_0 == "large" )
        return largetheme__get();
    else if ( v_0 == "right" )
        return righttheme__get();
    else if ( v_0 == "small2" )
        return small2theme__get();
    else
        return smalltheme__get();
}

menu__theme_edit_param( v_0 )
{
    if ( v_0 == "snd" )
    {
        if ( self.menu.use_sounds )
        {
            self iprintln( "Sounds ^1OFF" );
            self.menu.use_sounds = 0;
        }
        else
        {
            self iprintln( "Sounds ^2ON" );
            self.menu.use_sounds = 1;
        }
    }
    else if ( v_0 == "rmb" )
    {
        if ( self.menu.use_rumbles )
        {
            self iprintln( "Rumbles ^1OFF" );
            self.menu.use_rumbles = 0;
        }
        else
        {
            self iprintln( "Rumbles ^2ON" );
            self.menu.use_rumbles = 1;
        }
    }

    if ( self ishost() )
    {
        config_set( "menu_sounds", self.menu.use_sounds );
        config_set( "menu_rumbles", self.menu.use_rumbles );
    }
}

menu__theme_set_color( v_0 )
{
    self theme_color_by_name( v_0 );
    self [[ self.menu.theme.menu__update_color ]]();

    if ( self ishost() )
        config_set( "menu_color", v_0 );

    self iprintln( "Theme set to ^" + ( self.menu.color_index + v_0 ) );
}

menu__no_spawn_message()
{
    if ( self.menu.showspawnmessage )
    {
        self.menu.showspawnmessage = 0;
        self iprintln( "Show spawn message ^1OFF" );
    }
    else
    {
        self.menu.showspawnmessage = 1;
        self iprintln( "Show spawn message ^2ON" );
    }
}

small2theme__get()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = &small2theme__menu__register_constants;
    v_0.menu__move_selector = &small2theme__menu__move_selector;
    v_0.menu__shift_options = &small2theme__menu__shift_options;
    v_0.menu__hud_draw_empty = &small2theme__menu__hud_draw_empty;
    v_0.menu__hud_draw_contents = &small2theme__menu__hud_draw_contents;
    v_0.menu__hud_destroy_empty = &small2theme__menu__hud_destroy_empty;
    v_0.menu__hud_destroy_contents = &small2theme__menu__hud_destroy_contents;
    v_0.menu__update_position = &small2theme__menu__update_position_;
    v_0.menu__update_color = &small2theme__menu__update_color_;
    v_0.has_move_option = 1;
    return v_0;
}

small2theme__menu__register_constants()
{
    v_0 = 100;
    v_1 = -200;
    self.menu.constants.firstbackground_x = v_0;
    self.menu.constants.firstbackground_y = v_1;
    self.menu.constants.firstbackground_width = 180;
    self.menu.constants.firstbackground_height = 58;
    self.menu.constants.firstbackground_color = ( 0, 0, 0 );
    self.menu.constants.firstbackground_alpha = 0.6;
    self.menu.constants.firstbackground_horzalign = "center";
    self.menu.constants.firstbackground_vertalign = "middle";
    self.menu.constants.firstbackground_alignx = "left";
    self.menu.constants.firstbackground_aligny = "top";
    self.menu.constants.secondbackground_x = self.menu.constants.firstbackground_x;
    self.menu.constants.secondbackground_y = self.menu.constants.firstbackground_y + self.menu.constants.firstbackground_height;
    self.menu.constants.secondbackground_width = self.menu.constants.firstbackground_width;
    self.menu.constants.secondbackground_height = 20;
    self.menu.constants.secondbackground_color = ( 0, 0, 0 );
    self.menu.constants.secondbackground_alpha = 1;
    self.menu.constants.secondbackground_horzalign = "center";
    self.menu.constants.secondbackground_vertalign = "middle";
    self.menu.constants.secondbackground_alignx = "left";
    self.menu.constants.secondbackground_aligny = "top";
    self.menu.constants.thirdbackground_x = self.menu.constants.secondbackground_x;
    self.menu.constants.thirdbackground_y = self.menu.constants.secondbackground_y + self.menu.constants.secondbackground_height;
    self.menu.constants.thirdbackground_width = self.menu.constants.firstbackground_width;
    self.menu.constants.thirdbackground_height = 20;
    self.menu.constants.thirdbackground_color = ( 0, 0, 0 );
    self.menu.constants.thirdbackground_alpha = 0.7;
    self.menu.constants.thirdbackground_horzalign = "center";
    self.menu.constants.thirdbackground_vertalign = "middle";
    self.menu.constants.thirdbackground_alignx = "left";
    self.menu.constants.thirdbackground_aligny = "top";
    self.menu.constants.maintitle_x = self.menu.constants.firstbackground_x + self.menu.constants.firstbackground_width / 2;
    self.menu.constants.maintitle_y = self.menu.constants.firstbackground_y + self.menu.constants.firstbackground_height / 2;
    self.menu.constants.maintitle_font = "extrabig";
    self.menu.constants.maintitle_scale = ( 1.1 ) * ( 2.3 );
    self.menu.constants.maintitle_color = ( 1, 1, 1 );
    self.menu.constants.maintitle_alpha = 1;
    self.menu.constants.maintitle_horzalign = "center";
    self.menu.constants.maintitle_vertalign = "middle";
    self.menu.constants.maintitle_alignx = "center";
    self.menu.constants.maintitle_aligny = "middle";
    self.menu.constants.copyright_x = self.menu.constants.maintitle_x + 30;
    self.menu.constants.copyright_y = self.menu.constants.maintitle_y + 20;
    self.menu.constants.copyright_font = "default";
    self.menu.constants.copyright_scale = 1.0;
    self.menu.constants.copyright_color = ( 1, 1, 1 );
    self.menu.constants.copyright_alpha = 1;
    self.menu.constants.copyright_horzalign = "center";
    self.menu.constants.copyright_vertalign = "middle";
    self.menu.constants.copyright_alignx = "center";
    self.menu.constants.copyright_aligny = "middle";
    self.menu.constants.categorytitle_x = self.menu.constants.secondbackground_x + 10;
    self.menu.constants.categorytitle_y = self.menu.constants.secondbackground_y + self.menu.constants.secondbackground_height / 2;
    self.menu.constants.categorytitle_font = "default";
    self.menu.constants.categorytitle_scale = 1.4;
    self.menu.constants.categorytitle_color = ( 1, 1, 1 );
    self.menu.constants.categorytitle_alpha = 1;
    self.menu.constants.categorytitle_horzalign = "center";
    self.menu.constants.categorytitle_vertalign = "middle";
    self.menu.constants.categorytitle_alignx = "left";
    self.menu.constants.categorytitle_aligny = "middle";
    self.menu.constants.option_x = self.menu.constants.thirdbackground_x + 10;
    self.menu.constants.option_y = 0 + self.menu.constants.thirdbackground_y;
    self.menu.constants.option_font = "default";
    self.menu.constants.option_scale = 1.2;
    self.menu.constants.option_yinterval = 14.5;
    self.menu.constants.option_color = ( 1, 1, 1 );
    self.menu.constants.option_alpha = 1;
    self.menu.constants.option_horzalign = "center";
    self.menu.constants.option_vertalign = "middle";
    self.menu.constants.option_alignx = "left";
    self.menu.constants.option_aligny = "top";
    self.menu.constants.selectshader_x = self.menu.constants.thirdbackground_x;
    self.menu.constants.selectshader_y = self.menu.constants.option_y;
    self.menu.constants.selectshader_width = self.menu.constants.thirdbackground_width;
    self.menu.constants.selectshader_height = 14;
    self.menu.constants.selectshader_yinterval = self.menu.constants.option_yinterval;
    self.menu.constants.selectshader_color = ( 0, 0, 0 );
    self.menu.constants.selectshader_alpha = 0.6;
    self.menu.constants.selectshader_horzalign = "center";
    self.menu.constants.selectshader_vertalign = "middle";
    self.menu.constants.selectshader_alignx = "left";
    self.menu.constants.selectshader_aligny = "top";
}

small2theme__menu__move_selector()
{
    self.menu.huds.selectshader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectshader.y = self.menu.constants.selectshader_yinterval * self.menu.currentselectedoptionindex + ( self.menu.constants.selectshader_y + self.menu.yoffset );
}

small2theme__menu__shift_options( v_0 )
{
    v_1 = self.menu.huds.categoryoptions.size;
    v_2 = self menu__get_visible_options();

    if ( v_0 )
    {
        self.menu.huds.categoryoptions[v_1 - 1] destroy();

        for ( v_3 = v_1 - 1; v_3 > 0; v_3-- )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 - 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset );
        }

        v_3 = 0;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset ), self.menu.constants.option_horzalign, self.menu.constants.option_vertalign, self.menu.constants.option_alignx, self.menu.constants.option_aligny, self.menu.constants.option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = self.menu.constants.option_alpha;
    }
    else
    {
        self.menu.huds.categoryoptions[0] destroy();

        for ( v_3 = 0; v_3 < v_1 - 1; v_3++ )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 + 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset );
        }

        v_3 = v_1 - 1;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset ), self.menu.constants.option_horzalign, self.menu.constants.option_vertalign, self.menu.constants.option_alignx, self.menu.constants.option_aligny, self.menu.constants.option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = self.menu.constants.option_alpha;
    }
}

small2theme__menu__hud_draw_empty( v_0 )
{
    v_0 = 0;
    v_1 = self.menu.animtime.maxopen;
    self.menu.huds.firstbackground = self hud_shader( "white", self.menu.constants.firstbackground_width, self.menu.constants.firstbackground_height, self.menu.constants.firstbackground_x + self.menu.xoffset, self.menu.constants.firstbackground_y + self.menu.yoffset, self.menu.constants.firstbackground_horzalign, self.menu.constants.firstbackground_vertalign, self.menu.constants.firstbackground_alignx, self.menu.constants.firstbackground_aligny, self.menu.color, self.menu.constants.firstbackground_alpha );
    self.menu.huds.firstbackground.sort = 198;
    self.menu.huds.secondbackground = self hud_shader( "white", self.menu.constants.secondbackground_width, self.menu.constants.secondbackground_height, self.menu.constants.secondbackground_x + self.menu.xoffset, self.menu.constants.secondbackground_y + self.menu.yoffset, self.menu.constants.secondbackground_horzalign, self.menu.constants.secondbackground_vertalign, self.menu.constants.secondbackground_alignx, self.menu.constants.secondbackground_aligny, self.menu.constants.secondbackground_color, self.menu.constants.secondbackground_alpha );
    self.menu.huds.secondbackground.sort = 199;
    self.menu.huds.mainmenutitle = self hud_text( level.menu.name, self.menu.constants.maintitle_font, self.menu.constants.maintitle_scale, self.menu.constants.maintitle_x + self.menu.xoffset, self.menu.constants.maintitle_y + self.menu.yoffset, self.menu.constants.maintitle_horzalign, self.menu.constants.maintitle_vertalign, self.menu.constants.maintitle_alignx, self.menu.constants.maintitle_aligny, self.menu.constants.maintitle_color, self.menu.constants.maintitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.mainmenutitle.sort = 201;
    self.menu.huds.copyrighttext = self hud_text( "by Enstone", self.menu.constants.copyright_font, self.menu.constants.copyright_scale, self.menu.constants.copyright_x + self.menu.xoffset, self.menu.constants.copyright_y + self.menu.yoffset, self.menu.constants.copyright_horzalign, self.menu.constants.copyright_vertalign, self.menu.constants.copyright_alignx, self.menu.constants.copyright_aligny, self.menu.constants.copyright_color, self.menu.constants.copyright_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.copyrighttext.sort = 200;
}

small2theme__menu__hud_draw_contents( v_0 )
{
    v_0 = 1;
    v_1 = 1.0;
    v_2 = 0.2;
    self.menu.huds.thirdbackground = self hud_shader( "white", self.menu.constants.thirdbackground_width, self.menu.constants.thirdbackground_height, self.menu.constants.thirdbackground_x + self.menu.xoffset, self.menu.constants.thirdbackground_y + self.menu.yoffset, self.menu.constants.thirdbackground_horzalign, self.menu.constants.thirdbackground_vertalign, self.menu.constants.thirdbackground_alignx, self.menu.constants.thirdbackground_aligny, self.menu.constants.thirdbackground_color, self.menu.constants.thirdbackground_alpha );
    v_3 = int( self menu__get_visible_options().size * self.menu.constants.selectshader_yinterval + 0.5 );
    self.menu.huds.thirdbackground scaleovertime( v_1 / 3, self.menu.constants.thirdbackground_width, v_3 );
    self.menu.huds.thirdbackground.sort = 198.0;
    self.menu.huds.categorytitle = self hud_text( self menu__get_category_name(), self.menu.constants.categorytitle_font, self.menu.constants.categorytitle_scale, self.menu.constants.categorytitle_x + self.menu.xoffset, self.menu.constants.categorytitle_y + self.menu.yoffset, self.menu.constants.categorytitle_horzalign, self.menu.constants.categorytitle_vertalign, self.menu.constants.categorytitle_alignx, self.menu.constants.categorytitle_aligny, self.menu.constants.categorytitle_color, v_0 ? 0 : self.menu.constants.categorytitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categorytitle.sort = 200;

    if ( v_0 )
        self.menu.huds.categorytitle fade_after( v_2, v_1, self.menu.constants.categorytitle_alpha );

    v_4 = self menu__get_visible_options();

    for ( v_5 = 0; v_5 < v_4.size; v_5++ )
    {
        v_6 = self.menu.constants.option_yinterval * v_5 + self.menu.constants.option_y;
        self.menu.huds.categoryoptions[v_5] = self hud_text( v_4[v_5].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, v_6 + self.menu.yoffset, self.menu.constants.option_horzalign, self.menu.constants.option_vertalign, self.menu.constants.option_alignx, self.menu.constants.option_aligny, self.menu.constants.option_color, v_0 ? 0 : self.menu.constants.option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_5].sort = 200;

        if ( v_0 )
            self.menu.huds.categoryoptions[v_5] fade_after( v_2, v_1, self.menu.constants.option_alpha );
    }

    self.menu.huds.selectshader = self hud_shader( "white", self.menu.constants.selectshader_width, self.menu.constants.selectshader_height, self.menu.constants.selectshader_x + self.menu.xoffset, self.menu.currentselectedoptionindex * self.menu.constants.selectshader_yinterval + ( self.menu.constants.selectshader_y + self.menu.yoffset ), self.menu.constants.selectshader_horzalign, self.menu.constants.selectshader_vertalign, self.menu.constants.selectshader_alignx, self.menu.constants.selectshader_aligny, self.menu.color, v_0 ? 0 : self.menu.constants.selectshader_alpha );
    self.menu.huds.selectshader.sort = 199.0;

    if ( v_0 )
        self.menu.huds.selectshader fade_after( v_2, v_1, self.menu.constants.selectshader_alpha );
}

small2theme__menu__hud_destroy_empty( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxopen : 0;
    self.menu.huds.firstbackground destroy_after( v_1 );
    self.menu.huds.firstbackground = undefined;
    self.menu.huds.secondbackground destroy_after( v_1 );
    self.menu.huds.secondbackground = undefined;
    self.menu.huds.mainmenutitle destroy_after( v_1 );
    self.menu.huds.mainmenutitle = undefined;
    self.menu.huds.copyrighttext destroy_after( v_1 );
    self.menu.huds.copyrighttext = undefined;
}

small2theme__menu__hud_destroy_contents( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose : 0;

    if ( v_0 )
        self.menu.huds.thirdbackground scaleovertime( v_1, self.menu.constants.thirdbackground_width, self.menu.constants.thirdbackground_height );

    self.menu.huds.thirdbackground destroy_after( v_1 );
    self.menu.huds.thirdbackground = undefined;
    self.menu.huds.categorytitle destroy();
    self.menu.huds.categorytitle = undefined;
    v_2 = self.menu.huds.categoryoptions.size;

    for ( v_3 = 0; v_3 < v_2; v_3++ )
    {
        self.menu.huds.categoryoptions[v_3] destroy();
        self.menu.huds.categoryoptions[v_3] = undefined;
    }

    self.menu.huds.categoryoptions = [];
    self.menu.huds.selectshader destroy();
    self.menu.huds.selectshader = undefined;
}

small2theme__menu__update_color_()
{
    self.menu.huds.firstbackground fadeovertime( 0.2 );
    self.menu.huds.firstbackground.color = self.menu.color;
    self.menu.huds.selectshader fadeovertime( 0.2 );
    self.menu.huds.selectshader.color = self.menu.color;
}

small2theme__menu__update_position_()
{
    self.menu.huds.firstbackground moveovertime( 0.2 );
    self.menu.huds.firstbackground.x = self.menu.constants.firstbackground_x + self.menu.xoffset;
    self.menu.huds.firstbackground.y = self.menu.constants.firstbackground_y + self.menu.yoffset;
    self.menu.huds.secondbackground moveovertime( 0.2 );
    self.menu.huds.secondbackground.x = self.menu.constants.secondbackground_x + self.menu.xoffset;
    self.menu.huds.secondbackground.y = self.menu.constants.secondbackground_y + self.menu.yoffset;
    self.menu.huds.mainmenutitle moveovertime( 0.2 );
    self.menu.huds.mainmenutitle.x = self.menu.constants.maintitle_x + self.menu.xoffset;
    self.menu.huds.mainmenutitle.y = self.menu.constants.maintitle_y + self.menu.yoffset;
    self.menu.huds.copyrighttext moveovertime( 0.2 );
    self.menu.huds.copyrighttext.x = self.menu.constants.copyright_x + self.menu.xoffset;
    self.menu.huds.copyrighttext.y = self.menu.constants.copyright_y + self.menu.yoffset;
    self.menu.huds.thirdbackground moveovertime( 0.2 );
    self.menu.huds.thirdbackground.x = self.menu.constants.thirdbackground_x + self.menu.xoffset;
    self.menu.huds.thirdbackground.y = self.menu.constants.thirdbackground_y + self.menu.yoffset;
    self.menu.huds.categorytitle moveovertime( 0.2 );
    self.menu.huds.categorytitle.x = self.menu.constants.categorytitle_x + self.menu.xoffset;
    self.menu.huds.categorytitle.y = self.menu.constants.categorytitle_y + self.menu.yoffset;

    for ( v_0 = 0; v_0 < self.menu.huds.categoryoptions.size; v_0++ )
    {
        v_1 = self.menu.constants.option_yinterval * v_0 + self.menu.constants.option_y;
        self.menu.huds.categoryoptions[v_0] moveovertime( 0.2 );
        self.menu.huds.categoryoptions[v_0].x = self.menu.constants.option_x + self.menu.xoffset;
        self.menu.huds.categoryoptions[v_0].y = v_1 + self.menu.yoffset;
    }

    self.menu.huds.selectshader moveovertime( 0.2 );
    self.menu.huds.selectshader.x = self.menu.constants.selectshader_x + self.menu.xoffset;
    self.menu.huds.selectshader.y = self.menu.constants.selectshader_y + ( self.menu.constants.selectshader_yinterval * self.menu.currentselectedoptionindex + self.menu.yoffset );
}

smalltheme__get()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = &smalltheme__menu__register_constants;
    v_0.menu__move_selector = &smalltheme__menu__move_selector;
    v_0.menu__shift_options = &smalltheme__menu__shift_options;
    v_0.menu__hud_draw_empty = &smalltheme__menu__hud_draw_empty;
    v_0.menu__hud_draw_contents = &smalltheme__menu__hud_draw_contents;
    v_0.menu__hud_destroy_empty = &smalltheme__menu__hud_destroy_empty;
    v_0.menu__hud_destroy_contents = &smalltheme__menu__hud_destroy_contents;
    v_0.menu__update_position = &smalltheme__menu__update_position_;
    v_0.menu__update_color = &smalltheme__menu__update_color_;
    v_0.has_move_option = 1;
    return v_0;
}

smalltheme__menu__register_constants()
{
    self.menu.constants.mainmenubackground_y = 0;
    self.menu.constants.mainmenubackground_x = 0;
    self.menu.constants.mainmenubackground_width = 180;
    self.menu.constants.mainmenubackground_height = 260;
    self.menu.constants.mainmenubackground_color = ( 0, 0, 0 );
    self.menu.constants.mainmenubackground_alpha = 0.6;
    self.menu.constants.mainmenubackground_vertalign = "middle";
    self.menu.constants.maintitle_x = 0;
    self.menu.constants.maintitle_y = -105;
    self.menu.constants.maintitle_font = "extrabig";
    self.menu.constants.maintitle_scale = ( 1.1 ) * ( 2.3 );
    self.menu.constants.maintitle_color = ( 1, 1, 1 );
    self.menu.constants.maintitle_alpha = 1;
    self.menu.constants.maintitle_vertalign = "middle";
    self.menu.constants.upbackground_x = 0;
    self.menu.constants.upbackground_y = self.menu.constants.maintitle_y;
    self.menu.constants.upbackground_width = self.menu.constants.mainmenubackground_width;
    self.menu.constants.upbackground_height = 50;
    self.menu.constants.upbackground_alpha = 0.6;
    self.menu.constants.upbackground_vertalign = "middle";
    self.menu.constants.copyright_x = -1 * ( self.menu.constants.mainmenubackground_width / 2 ) + 30;
    self.menu.constants.copyright_y = 120;
    self.menu.constants.copyright_font = "default";
    self.menu.constants.copyright_scale = 1.0;
    self.menu.constants.copyright_color = ( 1, 1, 1 );
    self.menu.constants.copyright_alpha = 1;
    self.menu.constants.copyright_vertalign = "middle";
    self.menu.constants.downbackground_x = 0;
    self.menu.constants.downbackground_y = self.menu.constants.copyright_y;
    self.menu.constants.downbackground_width = self.menu.constants.mainmenubackground_width;
    self.menu.constants.downbackground_height = 20;
    self.menu.constants.downbackground_alpha = 0.6;
    self.menu.constants.downbackground_vertalign = "middle";
    self.menu.constants.categorytitle_x = 0;
    self.menu.constants.categorytitle_y = -65;
    self.menu.constants.categorytitle_font = "default";
    self.menu.constants.categorytitle_scale = 1.2;
    self.menu.constants.categorytitle_color = ( 1, 1, 1 );
    self.menu.constants.categorytitle_alpha = 1;
    self.menu.constants.categorytitle_vertalign = "middle";
    self.menu.constants.option_x = 0;
    self.menu.constants.option_y = -45;
    self.menu.constants.option_font = "default";
    self.menu.constants.option_scale = 1.0;
    self.menu.constants.option_yinterval = 16;
    self.menu.constants.option_color = ( 1, 1, 1 );
    self.menu.constants.option_alpha = 1;
    self.menu.constants.option_vertalign = "middle";
    self.menu.constants.selectshader_x = 0;
    self.menu.constants.selectshader_y = self.menu.constants.option_y;
    self.menu.constants.selectshader_width = self.menu.constants.mainmenubackground_width;
    self.menu.constants.selectshader_height = 14;
    self.menu.constants.selectshader_yinterval = self.menu.constants.option_yinterval;
    self.menu.constants.selectshader_alpha = 0.6;
    self.menu.constants.selectshader_vertalign = "middle";
}

smalltheme__menu__move_selector()
{
    self.menu.huds.selectshader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectshader.y = self.menu.constants.selectshader_yinterval * self.menu.currentselectedoptionindex + ( self.menu.constants.selectshader_y + self.menu.yoffset );
}

smalltheme__menu__shift_options( v_0 )
{
    v_1 = self.menu.huds.categoryoptions.size;
    v_2 = self menu__get_visible_options();

    if ( v_0 )
    {
        self.menu.huds.categoryoptions[v_1 - 1] destroy();

        for ( v_3 = v_1 - 1; v_3 > 0; v_3-- )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 - 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset );
        }

        v_3 = 0;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset ), "center", self.menu.constants.option_vertalign, "center", "middle", self.menu.constants.option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = self.menu.constants.option_alpha;
    }
    else
    {
        self.menu.huds.categoryoptions[0] destroy();

        for ( v_3 = 0; v_3 < v_1 - 1; v_3++ )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 + 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset );
        }

        v_3 = v_1 - 1;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset ), "center", self.menu.constants.option_vertalign, "center", "middle", self.menu.constants.option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = self.menu.constants.option_alpha;
    }
}

smalltheme__menu__hud_draw_empty( v_0 )
{
    v_0 = 1;
    v_1 = self.menu.animtime.maxopen;
    self.menu.huds.mainmenutitle = self hud_text( level.menu.name, self.menu.constants.maintitle_font, self.menu.constants.maintitle_scale, self.menu.constants.maintitle_x + self.menu.xoffset, self.menu.yoffset, "center", self.menu.constants.maintitle_vertalign, "center", "middle", self.menu.constants.maintitle_color, self.menu.constants.maintitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.mainmenutitle moveovertime( v_1 );
    self.menu.huds.mainmenutitle.y = self.menu.constants.maintitle_y + self.menu.yoffset;
    self.menu.huds.mainmenutitle.sort = 201;
    self.menu.huds.upbackground = self hud_shader( "white", self.menu.constants.upbackground_width, self.menu.constants.upbackground_height, self.menu.constants.upbackground_x + self.menu.xoffset, self.menu.yoffset, "center", self.menu.constants.upbackground_vertalign, "center", "middle", self.menu.color, self.menu.constants.upbackground_alpha );
    self.menu.huds.upbackground moveovertime( v_1 );
    self.menu.huds.upbackground.y = self.menu.constants.upbackground_y + self.menu.yoffset;
    self.menu.huds.upbackground.sort = 199;
    self.menu.huds.downbackground = self hud_shader( "white", self.menu.constants.downbackground_width, self.menu.constants.downbackground_height, self.menu.constants.downbackground_x + self.menu.xoffset, self.menu.yoffset, "center", self.menu.constants.downbackground_vertalign, "center", "middle", self.menu.color, self.menu.constants.downbackground_alpha );
    self.menu.huds.downbackground moveovertime( v_1 );
    self.menu.huds.downbackground.y = self.menu.constants.downbackground_y + self.menu.yoffset;
    self.menu.huds.downbackground.sort = 199;
    self.menu.huds.copyrighttext = self hud_text( "by Enstone", self.menu.constants.copyright_font, self.menu.constants.copyright_scale, self.menu.constants.copyright_x + self.menu.xoffset, self.menu.yoffset, "center", self.menu.constants.copyright_vertalign, "center", "middle", self.menu.constants.copyright_color, self.menu.constants.copyright_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.copyrighttext moveovertime( v_1 );
    self.menu.huds.copyrighttext.y = self.menu.constants.copyright_y + self.menu.yoffset;
    self.menu.huds.copyrighttext.sort = 200;
    self.menu.huds.mainbackground = self hud_shader( "white", self.menu.constants.mainmenubackground_width, 1, self.menu.constants.mainmenubackground_x + self.menu.xoffset, self.menu.constants.mainmenubackground_y + self.menu.yoffset, "center", self.menu.constants.mainmenubackground_vertalign, "center", "middle", self.menu.constants.mainmenubackground_color, self.menu.constants.mainmenubackground_alpha );
    self.menu.huds.mainbackground scaleovertime( v_1, self.menu.constants.mainmenubackground_width, self.menu.constants.mainmenubackground_height );
    self.menu.huds.mainbackground.sort = 198;
}

smalltheme__menu__hud_draw_contents( v_0 )
{
    v_1 = 0.3;
    v_2 = self.menu.animtime.maxopen / 10 * 9;
    self.menu.huds.categorytitle = self hud_text( self menu__get_category_name(), self.menu.constants.categorytitle_font, self.menu.constants.categorytitle_scale, self.menu.constants.categorytitle_x + self.menu.xoffset, self.menu.constants.categorytitle_y + self.menu.yoffset, "center", self.menu.constants.categorytitle_vertalign, "center", "middle", self.menu.constants.categorytitle_color, v_0 ? 0 : self.menu.constants.categorytitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categorytitle.sort = 200;

    if ( v_0 )
        self.menu.huds.categorytitle fade_after( v_2, v_1, self.menu.constants.categorytitle_alpha );

    v_3 = self menu__get_visible_options();

    for ( v_4 = 0; v_4 < v_3.size; v_4++ )
    {
        v_5 = self.menu.constants.option_yinterval * v_4 + self.menu.constants.option_y;
        self.menu.huds.categoryoptions[v_4] = self hud_text( v_3[v_4].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, v_5 + self.menu.yoffset, "center", self.menu.constants.option_vertalign, "center", "middle", self.menu.constants.option_color, v_0 ? 0 : self.menu.constants.option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_4].sort = 200;

        if ( v_0 )
            self.menu.huds.categoryoptions[v_4] fade_after( v_2, v_1, self.menu.constants.option_alpha );
    }

    self.menu.huds.selectshader = self hud_shader( "white", self.menu.constants.selectshader_width, self.menu.constants.selectshader_height, self.menu.constants.selectshader_x + self.menu.xoffset, self.menu.currentselectedoptionindex * self.menu.constants.selectshader_yinterval + ( self.menu.constants.selectshader_y + self.menu.yoffset ), "center", self.menu.constants.selectshader_vertalign, "center", "middle", self.menu.color, v_0 ? 0 : self.menu.constants.selectshader_alpha );
    self.menu.huds.selectshader.sort = 199.0;

    if ( v_0 )
        self.menu.huds.selectshader fade_after( v_2, v_1, self.menu.constants.selectshader_alpha );
}

smalltheme__menu__hud_destroy_empty( v_0 )
{
    v_0 = 1;
    v_1 = self.menu.animtime.maxopen;
    self.menu.huds.mainmenutitle moveovertime( v_1 );
    self.menu.huds.mainmenutitle.y = self.menu.yoffset;
    self.menu.huds.mainmenutitle destroy_after( v_1 );
    self.menu.huds.mainmenutitle = undefined;
    self.menu.huds.upbackground moveovertime( v_1 );
    self.menu.huds.upbackground.y = self.menu.yoffset;
    self.menu.huds.upbackground destroy_after( v_1 );
    self.menu.huds.upbackground = undefined;
    self.menu.huds.downbackground moveovertime( v_1 );
    self.menu.huds.downbackground.y = self.menu.yoffset;
    self.menu.huds.downbackground destroy_after( v_1 );
    self.menu.huds.downbackground = undefined;
    self.menu.huds.copyrighttext moveovertime( v_1 );
    self.menu.huds.copyrighttext.y = self.menu.yoffset;
    self.menu.huds.copyrighttext destroy_after( v_1 );
    self.menu.huds.copyrighttext = undefined;
    self.menu.huds.mainbackground scaleovertime( v_1, self.menu.constants.mainmenubackground_width, 1 );
    self.menu.huds.mainbackground destroy_after( v_1 );
    self.menu.huds.mainbackground = undefined;
}

smalltheme__menu__hud_destroy_contents( v_0 )
{
    v_0 = 0;
    self.menu.huds.categorytitle destroy();
    self.menu.huds.categorytitle = undefined;
    v_1 = self.menu.huds.categoryoptions.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        self.menu.huds.categoryoptions[v_2] destroy();
        self.menu.huds.categoryoptions[v_2] = undefined;
    }

    self.menu.huds.categoryoptions = [];
    self.menu.huds.selectshader destroy();
    self.menu.huds.selectshader = undefined;
}

smalltheme__menu__update_color_()
{
    self.menu.huds.upbackground fadeovertime( 0.2 );
    self.menu.huds.upbackground.color = self.menu.color;
    self.menu.huds.downbackground fadeovertime( 0.2 );
    self.menu.huds.downbackground.color = self.menu.color;
    self.menu.huds.selectshader fadeovertime( 0.2 );
    self.menu.huds.selectshader.color = self.menu.color;
}

smalltheme__menu__update_position_()
{
    self.menu.huds.mainmenutitle moveovertime( 0.2 );
    self.menu.huds.mainmenutitle.x = self.menu.constants.maintitle_x + self.menu.xoffset;
    self.menu.huds.mainmenutitle.y = self.menu.constants.maintitle_y + self.menu.yoffset;
    self.menu.huds.upbackground moveovertime( 0.2 );
    self.menu.huds.upbackground.x = self.menu.constants.upbackground_x + self.menu.xoffset;
    self.menu.huds.upbackground.y = self.menu.constants.upbackground_y + self.menu.yoffset;
    self.menu.huds.downbackground moveovertime( 0.2 );
    self.menu.huds.downbackground.x = self.menu.constants.downbackground_x + self.menu.xoffset;
    self.menu.huds.downbackground.y = self.menu.constants.downbackground_y + self.menu.yoffset;
    self.menu.huds.mainbackground moveovertime( 0.2 );
    self.menu.huds.mainbackground.x = self.menu.constants.mainmenubackground_x + self.menu.xoffset;
    self.menu.huds.mainbackground.y = self.menu.constants.mainmenubackground_y + self.menu.yoffset;
    self.menu.huds.copyrighttext moveovertime( 0.2 );
    self.menu.huds.copyrighttext.x = self.menu.constants.copyright_x + self.menu.xoffset;
    self.menu.huds.copyrighttext.y = self.menu.constants.copyright_y + self.menu.yoffset;
    self.menu.huds.categorytitle moveovertime( 0.2 );
    self.menu.huds.categorytitle.x = self.menu.constants.categorytitle_x + self.menu.xoffset;
    self.menu.huds.categorytitle.y = self.menu.constants.categorytitle_y + self.menu.yoffset;

    for ( v_0 = 0; v_0 < self.menu.huds.categoryoptions.size; v_0++ )
    {
        v_1 = self.menu.constants.option_yinterval * v_0 + self.menu.constants.option_y;
        self.menu.huds.categoryoptions[v_0] moveovertime( 0.2 );
        self.menu.huds.categoryoptions[v_0].x = self.menu.constants.option_x + self.menu.xoffset;
        self.menu.huds.categoryoptions[v_0].y = v_1 + self.menu.yoffset;
    }

    self.menu.huds.selectshader moveovertime( 0.2 );
    self.menu.huds.selectshader.x = self.menu.constants.selectshader_x + self.menu.xoffset;
    self.menu.huds.selectshader.y = self.menu.constants.selectshader_y + ( self.menu.constants.selectshader_yinterval * self.menu.currentselectedoptionindex + self.menu.yoffset );
}

largetheme__get()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = &largetheme__menu__register_constants;
    v_0.menu__move_selector = &largetheme__menu__move_selector;
    v_0.menu__shift_options = &largetheme__menu__shift_options;
    v_0.menu__hud_draw_empty = &largetheme__menu__hud_draw_empty;
    v_0.menu__hud_draw_contents = &largetheme__menu__hud_draw_contents;
    v_0.menu__hud_destroy_empty = &largetheme__menu__hud_destroy_empty;
    v_0.menu__hud_destroy_contents = &largetheme__menu__hud_destroy_contents;
    v_0.menu__update_position = &largetheme__menu__update_position_;
    v_0.menu__update_color = &largetheme__menu__update_color_;
    v_0.has_move_option = 0;
    return v_0;
}

largetheme__menu__register_constants()
{
    self.menu.constants.mainmenubackground_y = 0;
    self.menu.constants.mainmenubackground_x = 0;
    self.menu.constants.mainmenubackground_width = 1023;
    self.menu.constants.mainmenubackground_height = 511;
    self.menu.constants.mainmenubackground_color = ( 0, 0, 0 );
    self.menu.constants.mainmenubackground_alpha = 0.6;
    self.menu.constants.mainmenubackground_vertalign = "middle";
    self.menu.constants.maintitle_x = 0;
    self.menu.constants.maintitle_y = 10;
    self.menu.constants.maintitle_font = "default";
    self.menu.constants.maintitle_scale = 2.3;
    self.menu.constants.maintitle_color = ( 1, 1, 1 );
    self.menu.constants.maintitle_alpha = 1;
    self.menu.constants.maintitle_vertalign = "top";
    self.menu.constants.copyright_y = 30;
    self.menu.constants.copyright_x = 0;
    self.menu.constants.copyright_font = "default";
    self.menu.constants.copyright_scale = 1.05;
    self.menu.constants.copyright_color = ( 1, 1, 1 );
    self.menu.constants.copyright_alpha = 1;
    self.menu.constants.copyright_vertalign = "top";
    self.menu.constants.categorytitle_x = 0;
    self.menu.constants.categorytitle_y = 60.0;
    self.menu.constants.categorytitle_font = "extrabig";
    self.menu.constants.categorytitle_scale = ( 0.8 ) * ( 2.3 );
    self.menu.constants.categorytitle_color = ( 1, 1, 1 );
    self.menu.constants.categorytitle_alpha = 1;
    self.menu.constants.categorytitle_vertalign = "top";
    self.menu.constants.option_x = 0.0;
    self.menu.constants.option_y = 95.0;
    self.menu.constants.option_font = "default";
    self.menu.constants.option_scale = 1.2;
    self.menu.constants.option_scale_big = 1.7;
    self.menu.constants.option_yinterval = 16;
    self.menu.constants.option_color = ( 1, 1, 1 );
    self.menu.constants.option_alpha = 1;
    self.menu.constants.option_vertalign = "top";
}

largetheme__menu__move_selector()
{
    v_0 = self.menu.huds.categoryoptions.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
    {
        self.menu.huds.categoryoptions[v_1] changefontscaleovertime( self.menu.animtime.maxmoveselect / 2 );
        self.menu.huds.categoryoptions[v_1].fontscale = v_1 == self.menu.currentselectedoptionindex ? self.menu.constants.option_scale_big : self.menu.constants.option_scale;
        self.menu.huds.categoryoptions[v_1] fadeovertime( self.menu.animtime.maxmoveselect / 2 );
        self.menu.huds.categoryoptions[v_1].color = v_1 == self.menu.currentselectedoptionindex ? self.menu.color : self.menu.constants.option_color;
        self.menu.huds.categoryoptions[v_1].alpha = self.menu.constants.option_alpha;
        self.menu.huds.categoryoptions[v_1].glowcolor = self.menu.color;
        self.menu.huds.categoryoptions[v_1].glowalpha = v_1 == self.menu.currentselectedoptionindex ? 1 : 0;
    }
}

largetheme__menu__shift_options( v_0 )
{
    v_1 = self.menu.huds.categoryoptions.size;
    v_2 = self menu__get_visible_options();

    if ( v_0 )
    {
        self.menu.huds.categoryoptions[v_1 - 1] destroy();

        for ( v_3 = v_1 - 1; v_3 > 0; v_3-- )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 - 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + self.menu.constants.option_y;
        }

        v_3 = 0;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x, self.menu.constants.option_yinterval * v_3 + self.menu.constants.option_y, "center", self.menu.constants.option_vertalign, "center", "middle", self.menu.constants.option_color, self.menu.constants.option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = 1;
    }
    else
    {
        self.menu.huds.categoryoptions[0] destroy();

        for ( v_3 = 0; v_3 < v_1 - 1; v_3++ )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 + 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + self.menu.constants.option_y;
        }

        v_3 = v_1 - 1;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x, self.menu.constants.option_yinterval * v_3 + self.menu.constants.option_y, "center", self.menu.constants.option_vertalign, "center", "middle", self.menu.constants.option_color, self.menu.constants.option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = 1;
    }
}

largetheme__menu__hud_draw_empty( v_0 )
{
    self.menu.huds.mainmenutitle = self hud_text( level.menu.name, self.menu.constants.maintitle_font, self.menu.constants.maintitle_scale, self.menu.constants.maintitle_x, self.menu.constants.maintitle_y, "center", self.menu.constants.maintitle_vertalign, "center", "middle", self.menu.constants.maintitle_color, self.menu.constants.maintitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.mainmenutitle.sort = 200;
    self.menu.huds.mainbackground = self hud_shader( "white", self.menu.constants.mainmenubackground_width, self.menu.constants.mainmenubackground_height, self.menu.constants.mainmenubackground_x, self.menu.constants.mainmenubackground_y, "center", self.menu.constants.mainmenubackground_vertalign, "center", "middle", self.menu.constants.mainmenubackground_color, self.menu.constants.mainmenubackground_alpha );
    self.menu.huds.mainbackground.sort = 198.0;
    self.menu.huds.copyrighttext = self hud_text( "^3by Enstone", self.menu.constants.copyright_font, self.menu.constants.copyright_scale, self.menu.constants.copyright_x, self.menu.constants.copyright_y, "center", self.menu.constants.copyright_vertalign, "center", "middle", self.menu.constants.copyright_color, self.menu.constants.copyright_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.copyrighttext.sort = 200;
}

largetheme__menu__hud_draw_contents( v_0 )
{
    self.menu.huds.categorytitle = self hud_text( self menu__get_category_name(), self.menu.constants.categorytitle_font, self.menu.constants.categorytitle_scale, self.menu.constants.categorytitle_x, self.menu.constants.categorytitle_y, "center", self.menu.constants.categorytitle_vertalign, "center", "middle", self.menu.constants.categorytitle_color, self.menu.constants.categorytitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categorytitle.sort = 200;
    v_1 = self menu__get_visible_options();

    for ( v_2 = 0; v_2 < v_1.size; v_2++ )
    {
        v_3 = self.menu.constants.option_yinterval * v_2 + self.menu.constants.option_y;
        self.menu.huds.categoryoptions[v_2] = self hud_text( v_1[v_2].name, self.menu.constants.option_font, v_2 == self.menu.currentselectedoptionindex ? self.menu.constants.option_scale_big : self.menu.constants.option_scale, self.menu.constants.option_x, v_3, "center", self.menu.constants.option_vertalign, "center", "middle", v_2 == self.menu.currentselectedoptionindex ? self.menu.color : self.menu.constants.option_color, self.menu.constants.option_alpha, self.menu.color, v_2 == self.menu.currentselectedoptionindex ? 1 : 0 );
        self.menu.huds.categoryoptions[v_2].sort = 200;
    }
}

largetheme__menu__hud_destroy_empty( v_0 )
{
    self.menu.huds.mainmenutitle destroy();
    self.menu.huds.mainmenutitle = undefined;
    self.menu.huds.mainbackground destroy();
    self.menu.huds.mainbackground = undefined;
    self.menu.huds.copyrighttext destroy();
    self.menu.huds.copyrighttext = undefined;
}

largetheme__menu__hud_destroy_contents( v_0 )
{
    self.menu.huds.categorytitle destroy();
    self.menu.huds.categorytitle = undefined;
    v_1 = self.menu.huds.categoryoptions.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        self.menu.huds.categoryoptions[v_2] destroy();
        self.menu.huds.categoryoptions[v_2] = undefined;
    }

    self.menu.huds.categoryoptions = [];
}

largetheme__menu__update_color_()
{

}

largetheme__menu__update_position_()
{

}

righttheme__get()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = &righttheme__menu__register_constants;
    v_0.menu__move_selector = &righttheme__menu__move_selector;
    v_0.menu__shift_options = &righttheme__menu__shift_options;
    v_0.menu__hud_draw_empty = &righttheme__menu__hud_draw_empty;
    v_0.menu__hud_draw_contents = &righttheme__menu__hud_draw_contents;
    v_0.menu__hud_destroy_empty = &righttheme__menu__hud_destroy_empty;
    v_0.menu__hud_destroy_contents = &righttheme__menu__hud_destroy_contents;
    v_0.menu__update_position = &righttheme__menu__update_position_;
    v_0.menu__update_color = &righttheme__menu__update_color_;
    v_0.has_move_option = 0;
    return v_0;
}

righttheme__menu__register_constants()
{
    v_0 = -150;
    v_1 = 15;
    self.menu.constants.mainmenubackground_x = 0 + ( v_0 - v_1 / 2 );
    self.menu.constants.mainmenubackground_y = 0;
    self.menu.constants.mainmenubackground_width = 250 + v_1;
    self.menu.constants.mainmenubackground_height = 511;
    self.menu.constants.mainmenubackground_color = ( 0, 0, 0 );
    self.menu.constants.mainmenubackground_alpha = 0.6;
    self.menu.constants.mainmenubackground_horzalign = "right";
    self.menu.constants.mainmenubackground_vertalign = "middle";
    self.menu.constants.mainmenubackground_xalign = "left";
    self.menu.constants.maintitle_x = 0 + v_0;
    self.menu.constants.maintitle_y = 10;
    self.menu.constants.maintitle_font = "default";
    self.menu.constants.maintitle_scale = 2.3;
    self.menu.constants.maintitle_color = ( 1, 1, 1 );
    self.menu.constants.maintitle_alpha = 1;
    self.menu.constants.maintitle_horzalign = "right";
    self.menu.constants.maintitle_vertalign = "top";
    self.menu.constants.maintitle_xalign = "left";
    self.menu.constants.copyright_y = 30;
    self.menu.constants.copyright_x = 0 + v_0;
    self.menu.constants.copyright_font = "default";
    self.menu.constants.copyright_scale = 1.05;
    self.menu.constants.copyright_color = ( 1, 1, 1 );
    self.menu.constants.copyright_alpha = 1;
    self.menu.constants.copyright_horzalign = "right";
    self.menu.constants.copyright_vertalign = "top";
    self.menu.constants.copyright_xalign = "left";
    self.menu.constants.categorytitle_x = 0 + v_0;
    self.menu.constants.categorytitle_y = 60.0;
    self.menu.constants.categorytitle_font = "extrabig";
    self.menu.constants.categorytitle_scale = ( 0.8 ) * ( 2.3 );
    self.menu.constants.categorytitle_color = ( 1, 1, 1 );
    self.menu.constants.categorytitle_alpha = 1;
    self.menu.constants.categorytitle_horzalign = "right";
    self.menu.constants.categorytitle_vertalign = "top";
    self.menu.constants.categorytitle_xalign = "left";
    self.menu.constants.option_x = 0.0 + v_0;
    self.menu.constants.option_y = 95.0;
    self.menu.constants.option_font = "default";
    self.menu.constants.option_scale = 1.2;
    self.menu.constants.option_scale_big = 1.7;
    self.menu.constants.option_yinterval = 14.5;
    self.menu.constants.option_color = ( 1, 1, 1 );
    self.menu.constants.option_alpha = 1;
    self.menu.constants.option_horzalign = "right";
    self.menu.constants.option_vertalign = "top";
    self.menu.constants.option_xalign = "left";
    self.menu.constants.selectshader_x = 0 + ( v_0 - v_1 / 2 );
    self.menu.constants.selectshader_y = self.menu.constants.option_y;
    self.menu.constants.selectshader_width = self.menu.constants.mainmenubackground_width + v_1;
    self.menu.constants.selectshader_height = 14;
    self.menu.constants.selectshader_yinterval = self.menu.constants.option_yinterval;
    self.menu.constants.selectshader_alpha = 0.6;
    self.menu.constants.selectshader_horzalign = "right";
    self.menu.constants.selectshader_vertalign = "top";
    self.menu.constants.selectshader_xalign = "left";
}

righttheme__menu__move_selector()
{
    self.menu.huds.selectshader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectshader.y = self.menu.constants.selectshader_yinterval * self.menu.currentselectedoptionindex + self.menu.constants.selectshader_y;
}

righttheme__menu__shift_options( v_0 )
{
    v_1 = self.menu.huds.categoryoptions.size;
    v_2 = self menu__get_visible_options();

    if ( v_0 )
    {
        self.menu.huds.categoryoptions[v_1 - 1] destroy();

        for ( v_3 = v_1 - 1; v_3 > 0; v_3-- )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 - 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset );
        }

        v_3 = 0;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset ), self.menu.constants.option_horzalign, self.menu.constants.option_vertalign, self.menu.constants.option_xalign, "middle", self.menu.constants.option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = self.menu.constants.option_alpha;
    }
    else
    {
        self.menu.huds.categoryoptions[0] destroy();

        for ( v_3 = 0; v_3 < v_1 - 1; v_3++ )
        {
            self.menu.huds.categoryoptions[v_3] = self.menu.huds.categoryoptions[v_3 + 1];
            self.menu.huds.categoryoptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryoptions[v_3].y = self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset );
        }

        v_3 = v_1 - 1;
        self.menu.huds.categoryoptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, self.menu.constants.option_yinterval * v_3 + ( self.menu.constants.option_y + self.menu.yoffset ), self.menu.constants.option_horzalign, self.menu.constants.option_vertalign, self.menu.constants.option_xalign, "middle", self.menu.constants.option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryoptions[v_3].sort = 200;
        self.menu.huds.categoryoptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryoptions[v_3].alpha = self.menu.constants.option_alpha;
    }
}

righttheme__menu__hud_draw_empty( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -500 : 0;
    self.menu.huds.mainmenutitle = self hud_text( level.menu.name, self.menu.constants.maintitle_font, self.menu.constants.maintitle_scale, self.menu.constants.maintitle_x, self.menu.constants.maintitle_y + v_2, self.menu.constants.maintitle_horzalign, self.menu.constants.maintitle_vertalign, self.menu.constants.maintitle_xalign, "middle", self.menu.constants.maintitle_color, self.menu.constants.maintitle_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.mainmenutitle moveovertime( v_1 );

    self.menu.huds.mainmenutitle.y = self.menu.huds.mainmenutitle.y - v_2;
    self.menu.huds.mainmenutitle.sort = 200;
    self.menu.huds.mainbackground = self hud_shader( "white", self.menu.constants.mainmenubackground_width, self.menu.constants.mainmenubackground_height, self.menu.constants.mainmenubackground_x, self.menu.constants.mainmenubackground_y + v_2, self.menu.constants.mainmenubackground_horzalign, self.menu.constants.mainmenubackground_vertalign, self.menu.constants.mainmenubackground_xalign, "middle", self.menu.constants.mainmenubackground_color, self.menu.constants.mainmenubackground_alpha );

    if ( v_0 )
        self.menu.huds.mainbackground moveovertime( v_1 );

    self.menu.huds.mainbackground.y = self.menu.huds.mainbackground.y - v_2;
    self.menu.huds.mainbackground.sort = 198.0;
    self.menu.huds.copyrighttext = self hud_text( "^3by Enstone", self.menu.constants.copyright_font, self.menu.constants.copyright_scale, self.menu.constants.copyright_x, self.menu.constants.copyright_y + v_2, self.menu.constants.copyright_horzalign, self.menu.constants.copyright_vertalign, self.menu.constants.copyright_xalign, "middle", self.menu.constants.copyright_color, self.menu.constants.copyright_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.copyrighttext moveovertime( v_1 );

    self.menu.huds.copyrighttext.y = self.menu.huds.copyrighttext.y - v_2;
    self.menu.huds.copyrighttext.sort = 200;
}

righttheme__menu__hud_draw_contents( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -500 : 0;
    self.menu.huds.categorytitle = self hud_text( self menu__get_category_name(), self.menu.constants.categorytitle_font, self.menu.constants.categorytitle_scale, self.menu.constants.categorytitle_x, self.menu.constants.categorytitle_y + v_2, self.menu.constants.categorytitle_horzalign, self.menu.constants.categorytitle_vertalign, self.menu.constants.categorytitle_xalign, "middle", self.menu.constants.categorytitle_color, self.menu.constants.categorytitle_alpha, ( 0, 0, 0 ), 0 );

    if ( v_0 )
        self.menu.huds.categorytitle moveovertime( v_1 );

    self.menu.huds.categorytitle.y = self.menu.huds.categorytitle.y - v_2;
    self.menu.huds.categorytitle.sort = 200;
    v_3 = self menu__get_visible_options();

    for ( v_4 = 0; v_4 < v_3.size; v_4++ )
    {
        v_5 = self.menu.constants.option_yinterval * v_4 + self.menu.constants.option_y;
        self.menu.huds.categoryoptions[v_4] = self hud_text( v_3[v_4].name, self.menu.constants.option_font, self.menu.constants.option_scale, self.menu.constants.option_x + self.menu.xoffset, v_5 + ( self.menu.yoffset + v_2 ), self.menu.constants.option_horzalign, self.menu.constants.option_vertalign, self.menu.constants.option_xalign, "middle", self.menu.constants.option_color, self.menu.constants.option_alpha, ( 0, 0, 0 ), 0 );

        if ( v_0 )
            self.menu.huds.categoryoptions[v_4] moveovertime( v_1 );

        self.menu.huds.categoryoptions[v_4].y = self.menu.huds.categoryoptions[v_4].y - v_2;
        self.menu.huds.categoryoptions[v_4].sort = 200;
    }

    self.menu.huds.selectshader = self hud_shader( "white", self.menu.constants.selectshader_width, self.menu.constants.selectshader_height, self.menu.constants.selectshader_x, self.menu.currentselectedoptionindex * self.menu.constants.selectshader_yinterval + ( self.menu.constants.selectshader_y + v_2 ), self.menu.constants.selectshader_horzalign, self.menu.constants.selectshader_vertalign, self.menu.constants.selectshader_xalign, "middle", self.menu.color, self.menu.constants.selectshader_alpha );

    if ( v_0 )
        self.menu.huds.selectshader moveovertime( v_1 );

    self.menu.huds.selectshader.y = self.menu.huds.selectshader.y - v_2;
    self.menu.huds.selectshader.sort = 199.0;
}

righttheme__menu__hud_destroy_empty( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -700 : 0;

    if ( v_0 )
        self.menu.huds.mainmenutitle moveovertime( v_1 );

    self.menu.huds.mainmenutitle.y = self.menu.huds.mainmenutitle.y - v_2;

    if ( v_0 )
        self.menu.huds.mainmenutitle destroy_after( v_1 );
    else
        self.menu.huds.mainmenutitle destroy();

    self.menu.huds.mainmenutitle = undefined;

    if ( v_0 )
        self.menu.huds.mainbackground moveovertime( v_1 );

    self.menu.huds.mainbackground.y = self.menu.huds.mainbackground.y - v_2;

    if ( v_0 )
        self.menu.huds.mainbackground destroy_after( v_1 );
    else
        self.menu.huds.mainbackground destroy();

    self.menu.huds.mainbackground = undefined;

    if ( v_0 )
        self.menu.huds.copyrighttext moveovertime( v_1 );

    self.menu.huds.copyrighttext.y = self.menu.huds.copyrighttext.y - v_2;

    if ( v_0 )
        self.menu.huds.copyrighttext destroy_after( v_1 );
    else
        self.menu.huds.copyrighttext destroy();

    self.menu.huds.copyrighttext = undefined;
}

righttheme__menu__hud_destroy_contents( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose / 10 * 9 : 0;
    v_2 = v_0 ? -700 : 0;

    if ( v_0 )
        self.menu.huds.categorytitle moveovertime( v_1 );

    self.menu.huds.categorytitle.y = self.menu.huds.categorytitle.y - v_2;

    if ( v_0 )
        self.menu.huds.categorytitle destroy_after( v_1 );
    else
        self.menu.huds.categorytitle destroy();

    self.menu.huds.categorytitle = undefined;
    v_3 = self.menu.huds.categoryoptions.size;

    for ( v_4 = 0; v_4 < v_3; v_4++ )
    {

        if ( v_0 )
            self.menu.huds.categoryoptions[v_4] moveovertime( v_1 );

        self.menu.huds.categoryoptions[v_4].y = self.menu.huds.categoryoptions[v_4].y - v_2;

        if ( v_0 )
            self.menu.huds.categoryoptions[v_4] destroy_after( v_1 );
        else
            self.menu.huds.categoryoptions[v_4] destroy();

        self.menu.huds.categoryoptions[v_4] = undefined;
    }

    self.menu.huds.categoryoptions = [];

    if ( v_0 )
        self.menu.huds.selectshader moveovertime( v_1 );

    self.menu.huds.selectshader.y = self.menu.huds.selectshader.y - v_2;

    if ( v_0 )
        self.menu.huds.selectshader destroy_after( v_1 );
    else
        self.menu.huds.selectshader destroy();

    self.menu.huds.selectshader = undefined;
}

righttheme__menu__update_color_()
{
    self.menu.huds.selectshader fadeovertime( 0.2 );
    self.menu.huds.selectshader.color = self.menu.color;
}

righttheme__menu__update_position_()
{

}

location_cleanup( v_0, v_1, v_2 )
{
    self endon( "confirm_location" );
    self endon( "disconnect" );
    v_3 = self waittill_any_return( "death", "cancel_location" );

    if ( v_3 == "cancel_location" )
    {
        self endlocationselection();
        self enableoffhandweapons();
        self takeweapon( v_1 );
        self switchtoweapon( v_2 );
        self menu__open_at_state( v_0 );
    }
}

ask_location( v_0 )
{
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "cancel_location" );
    v_1 = self menu__close_with_state();
    self beginlocationmortarselection( "map_mortar_selector", 800, "map_mortar_selector_done" );
    v_2 = getweapon( "killstreak_remote_turret" );
    v_3 = self getcurrentweapon();
    self disableoffhandweapons();
    self giveweapon( v_2 );
    self switchtoweapon( v_2 );
    self thread location_cleanup( v_1, v_2, v_3 );
    self waittill( "confirm_location", v_4, v_5 );
    self endlocationselection();
    self enableoffhandweapons();
    self takeweapon( v_2 );
    self switchtoweapon( v_3 );
    self menu__open_at_state( v_1 );
    v_6 = ( 0, 0, 800 );
    v_6 = v_6 + v_4;
    v_7 = ( 0, 0, -20000 );
    v_7 = v_7 + v_4;
    v_8 = bullettrace( v_6, v_7, 0, self );
    return v_8["position"];
}

superjump()
{
    v_0 = gamesetting_get_float( "jumpheight" );
    v_1 = self valueselector__get_value( "Select a jump height", 0, 780, v_0, 39 );

    if ( isdefined( v_1 ) )
    {
        lobby_set_jump( v_1 );
        gamesettings_set( "jumpheight", v_1 );
        self iprintln( "Set jump height to " + v_1 );
    }
    else
        self iprintln( "Set jump height ^1cancelled" );
}

superspeed()
{
    v_0 = gamesetting_get_int( "g_speed" );
    v_1 = self valueselector__get_value( "Select a move speed", 0, 500, v_0, 10 );

    if ( isdefined( v_1 ) )
    {
        lobby_set_speed( v_1 );
        gamesettings_set( "g_speed", v_1 );
        self iprintln( "Set speed to " + v_1 );
    }
    else
        self iprintln( "Set speed ^1cancelled" );
}

firerain()
{
    if ( level.firerain.enabled )
    {
        level notify( "end_firerain" );
        level.firerain.enabled = 0;
        self iprintln( "Firerain ^1OFF" );
    }
    else
    {
        level.firerain.enabled = 1;
        self iprintln( "Firerain ^2ON" );
        level endon( "end_firerain" );

        for (;;)
        {
            v_0 = ( randomfloatrange( -4000.0, 4000.0 ), randomfloatrange( -4000.0, 4000.0 ), randomfloatrange( 8000.0, 10000.0 ) );
            v_1 = ( v_0[0], v_0[1], 0.0 );
            v_2 = getweapon( level.firerain.projectile );

            if ( !weapon__isnone( v_2 ) )
                magicbullet( v_2, v_0, v_1 );

            wait 0.2;
        }
    }
}

timescale()
{
    v_0 = level.timescale;
    v_1 = self valueselector__get_value( "Select timescale", 0.3, 1.6, v_0, 0.1 );

    if ( isdefined( v_1 ) )
    {
        setslowmotion( v_0, v_1, 1.0 );
        level.timescale = v_1;
        self iprintln( "Timescale ^2" + v_1 );
    }
}

restart_map( v_0 )
{
    kick_bots();
    map_restart( v_0 );
}

doheart( v_0 )
{
    if ( isdefined( v_0 ) && v_0 && !level.doheart.enabled )
        doheart_text();

    if ( level.doheart.enabled )
    {
        level.doheart.enabled = 0;
        level notify( "end_doheart" );

        if ( isdefined( level.doheart.hudelem ) )
        {
            level.doheart.hudelem destroy();
            level.doheart.hudelem = undefined;
        }

        self iprintln( "DoHeart ^1OFF" );
    }
    else
    {
        level.doheart.enabled = 1;
        self iprintln( "DoHeart ^2ON" );
        level endon( "end_doheart" );
        level.doheart.hudelem = hud_map_or_gametype_text( 0, level.doheart.text, "default", 1.5, 0.0, -70.0, "left", "middle", "left", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );

        for (;;)
        {
            v_1 = 1.5;
            level.doheart.hudelem changefontscaleovertime( v_1 );
            level.doheart.hudelem.fontscale = 2.2;
            wait( v_1 );
            level.doheart.hudelem changefontscaleovertime( v_1 );
            level.doheart.hudelem.fontscale = 1.5;
            wait( v_1 );
        }
    }
}

doheart_text()
{
    v_0 = self keyboard__get_text( self.keyboardtype, "Enter your doHeart text", "", 32 );

    if ( isdefined( v_0 ) )
        level.doheart.text = v_0;
}

unlimited_game()
{
    setting = [];
    setting[0] = "timelimit";
    setting[1] = "scorelimit";
    setting[2] = "playernumlives";

    if ( level.unlimitedgame )
    {
        for ( i = 0; i < setting.size; i++ )
            setgametypesetting( setting[i], level.saved_limits[i] );

        level.unlimitedgame = 0;
        self iprintln( "Unlimited game ^1OFF" );
    }
    else
    {
        level.saved_limits = [];

        for ( i = 0; i < setting.size; i++ )
        {
            level.saved_limits[i] = getgametypesetting( setting[i] );
            setgametypesetting( setting[i], 0 );
        }

        level.unlimitedgame = 1;
        self iprintln( "Unlimited game ^2ON" );
    }
}

end_game()
{
    self notify( "menuresponse", "", "endround" );
}

lobby_message()
{
    v_0 = self keyboard__get_text( self.keyboardtype, "Enter your message", "", 40 );

    if ( isdefined( v_0 ) )
    {
        hud__notify_message_all( v_0 );
        self iprintln( "message= " + v_0 );
    }
}

change_map( mapname )
{
    kick_bots();
    switchmap_load( mapname );
    wait 1;
    switchmap_switch();
}

set_gametype( gametype )
{
    kick_bots();
    setdvar( "g_gametype", gametype );
    setdvar( "ui_gametype", gametype );
    switchmap_load( getdvarstring( "mapname" ), gametype );
    wait 1;
    switchmap_switch();
}

do_earthquake()
{
    earthquake( 0.6, 10, self.origin, 100000 );
    self iprintln( "Earthquake ^2started" );
}

lock_lobby()
{
    if ( !level.password_protection.enabled )
    {
        v_0 = self keyboard__get_text( self.keyboardtype, "Enter a clantag password", "", 4 );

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

force_ehearse()
{
    if ( !level.force_ehearse )
    {
        level.voip.everyonehearseveryone = 1;
        setmatchtalkflag( "EveryoneHearsEveryone", level.voip.everyonehearseveryone );
        level.force_ehearse = 1;
        self iprintln( "Force 'Everyone hears everyone' ^2enabled" );
    }
    else
    {
        level.voip.everyonehearseveryone = getgametypesetting( "voipEveryoneHearsEveryone" );
        setmatchtalkflag( "EveryoneHearsEveryone", level.voip.everyonehearseveryone );
        level.force_ehearse = 0;
        self iprintln( "Force 'Everyone hears everyone' ^1disabled" );
    }
}

test_client()
{
    v_0 = addtestclient();

    if ( isdefined( v_0 ) )
    {
        wait 0.2;
        v_0.pers["isBot"] = 1;

        while ( !isdefined( v_0.pers["team"] ) )
            wait 0.05;

        v_0 notify( "menuresponse", game["menu_team"], "autoassign" );
        v_1 = v_0 waittill_any_timeout( 0.5, "joined_team", "spawned_player" );

        if ( v_1 != "spawned_player" )
        {
            v_2 = "class_smg";
            v_0 notify( "menuresponse", "ChooseClass_InGame", v_2 );
            v_0 waittill_any_timeout( 1.0, "spawned_player" );
        }

        self iprintln( "Bot ^2spawned" );
    }
    else
        self iprintln( "^1Couldn't spawn bots" );

    return v_0;
}

spawn_bots( v_0 )
{
    v_1 = player__get_all();

    if ( 12 - v_1.size < v_0 )
    {
        self iprintln( "Not enough free spots for ^1" + ( v_0 + " bots" ) );
        return;
    }

    for ( v_2 = 0; v_2 < v_0; v_2++ )
        self thread test_client();
}

kick_bots()
{
    v_0 = player__get_all();
    v_1 = v_0.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( isdefined( v_0[v_2].pers["isBot"] ) )
        {
            if ( v_0[v_2].pers["isBot"] )
                kick( v_0[v_2] getentitynumber() );
        }
    }
}

projectile__set( v_0, v_1 )
{
    self.projectile = v_0;
    self notify( "end_projectile" );

    if ( v_0 == "none" )
    {
        if ( isdefined( v_1 ) )
            self iprintln( "Projectile ^1" + v_1 );
    }
    else
    {
        self endon( "disconnect" );
        self endon( "end_projectile" );

        if ( isdefined( v_1 ) )
            self iprintln( "Projectile ^2" + v_1 );

        if ( v_0 != "explosivebullet_mp" )
        {
            for (;;)
            {
                self waittill( "weapon_fired" );
                v_2 = self geteye();
                v_3 = v_2 + anglestoforward( self getplayerangles() );
                v_4 = getweapon( v_0 );

                if ( !weapon__isnone( v_4 ) )
                    magicbullet( v_4, v_2, v_3, self );
            }
        }
        else
        {
            for (;;)
            {
                self waittill( "weapon_fired" );
                v_5 = self aim_position();
                self radiusdamage( v_5, self.explosivebullets.strength, 200.0, 20.0, self );

                if ( self.explosivebullets.fx )
                    playfx( level.fxlist.smallexplosion, v_5 );
            }
        }
    }
}

projectile_option( v_0 )
{
    if ( v_0 == "fx" )
    {
        if ( self.explosivebullets.fx )
        {
            self iprintln( "Explosive bullets with fx ^1OFF" );
            self.explosivebullets.fx = 0;
        }
        else
        {
            self iprintln( "Explosive bullets with fx ^2ON" );
            self.explosivebullets.fx = 1;
        }
    }
    else if ( v_0 == "strength" )
    {
        v_1 = self.explosivebullets.strength;
        v_2 = self valueselector__get_value( "Select explosive bullet strength", 0.0, 400.0, v_1, 20.0 );

        if ( isdefined( v_2 ) )
        {
            self.explosivebullets.strength = v_2;
            self iprintln( "Explosive bullets set strength to ^2" + v_2 );
        }
    }
}

perk__set_all()
{
    v_0 = level.gamelists.perklist.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
        self setperk( level.gamelists.perklist[v_1] );

    self iprintln( "All perks ^2set" );
}

perks_clear()
{
    self clearperks();
    self iprintln( "All perks ^1unset" );
}

aimbot__set_mode( v_0 )
{
    if ( v_0 == self.aimbot.mode )
    {
        self iprintln( "Aimbot mode already set ^1" + v_0 );
        return;
    }

    self notify( "end_aimbot" );
    self iprintln( "Aimbot mode set to ^2" + v_0 );
    self.aimbot.mode = v_0;

    if ( v_0 != "none" )
        self aimbot__run();
}

aimbot_valid_target( v_0 )
{
    if ( self == v_0 )
        return false;

    if ( self is_teammate( v_0 ) )
        return false;

    if ( v_0 player__is_spectator() )
        return false;

    if ( v_0.godmode )
        return false;

    if ( !v_0 player__is_alive() )
        return false;

    if ( self.aimbot.infov )
    {
        v_1 = vectortoangles( v_0 gettagorigin( self.aimbot.tag ) - self geteye() );
        v_2 = self getplayerangles();
        v_1 = normalize_angles( v_1 );
        v_3 = normalize_angles( v_1 - v_2 );
        v_4 = abs( v_3[1] );
        v_5 = self.fov / 2;
        v_5 = v_5 * ( ( 6 ) / ( 5 ) );

        if ( v_4 > v_5 )
            return false;
    }

    if ( !self.aimbot.throughwalls )
    {
        if ( !bullettracepassed( self geteye(), v_0 gettagorigin( "j_head" ), 0, self ) )
            return false;
    }

    return true;
}

aimbot__run()
{
    self endon( "end_aimbot" );
    self endon( "disconnect" );

    for (;;)
    {
        wait 0.075;
        self notify( "aimbot_new_target" );
        v_0 = undefined;
        v_1 = player__get_all();
        v_2 = v_1.size;

        for ( v_3 = 0; v_3 < v_2; v_3++ )
        {
            v_4 = v_1[v_3];

            if ( self aimbot_valid_target( v_4 ) )
            {
                if ( isdefined( v_0 ) )
                {
                    if ( is_closer( self.origin, v_4.origin, v_0.origin ) )
                        v_0 = v_4;

                    continue;
                }

                v_0 = v_4;
            }
        }

        if ( isdefined( v_0 ) )
        {
            if ( !self.aimbot.aiming || self adsbuttonpressed() )
            {
                v_5 = vectortoangles( v_0 gettagorigin( self.aimbot.tag ) - self geteye() );

                if ( self.aimbot.mode == "unfair" || self.aimbot.mode == "fair" )
                {
                    if ( !self.aimbot.stealth )
                        self setplayerangles( v_5 );
                    else
                        self aimbot_smooth_aim( v_5 );
                }

                if ( self.aimbot.mode == "unfair" || self.aimbot.mode == "silent" )
                    self thread aimbot_hit_on_fire( v_0 );
            }
        }
    }
}

aimbot_hit_on_fire( v_0 )
{
    self endon( "end_aimbot" );
    self endon( "disconnect" );
    self endon( "aimbot_new_target" );
    v_0 endon( "disconnect" );
    v_0 endon( "death" );
    self waittill( "weapon_fired" );
    v_1 = self.aimbot.tag == "j_head" ? "MOD_HEAD_SHOT" : "MOD_RIFLE_BULLET";
    v_2 = "none";
    v_0 thread [[ level.callbackplayerdamage ]]( self, self, 2147483647, 0, v_1, self getcurrentweapon(), ( 0, 0, 0 ), ( 0, 0, 0 ), v_2, ( 0, 0, 0 ), 0, 0, ( 0, 0, 0 ) );
}

normalize_angles( v_0 )
{
    while ( v_0[0] > 90 )
        v_0 = ( v_0[0] - 180, v_0[1], v_0[2] );

    while ( v_0[0] < -90 )
        v_0 = ( v_0[0] + 180, v_0[1], v_0[2] );

    while ( v_0[1] > 180 )
        v_0 = ( v_0[0], v_0[1] - 360, v_0[2] );

    while ( v_0[1] < -180 )
        v_0 = ( v_0[0], v_0[1] + 360, v_0[2] );

    return v_0;
}

aimbot_smooth_aim( v_0 )
{
    v_0 = normalize_angles( v_0 );
    v_1 = self getplayerangles();
    v_2 = 7;
    v_3 = normalize_angles( v_0 - v_1 );
    v_4 = v_3 / v_2;

    for ( v_5 = 0; v_5 < v_2; v_5++ )
    {
        v_1 = v_1 + v_4;
        self setplayerangles( v_1 );
        wait 0.001;
    }
}

aimbot__set_tag( v_0 )
{
    self.aimbot.tag = v_0;
    self iprintln( "Aim to ^2" + v_0 );
}

aimbot__edit_param( v_0 )
{
    if ( v_0 == "stealth" )
    {
        if ( self.aimbot.stealth )
        {
            self.aimbot.stealth = 0;
            self iprintln( "Aimbot smooth ^1OFF" );
        }
        else
        {
            self.aimbot.stealth = 1;
            self iprintln( "Aimbot smooth ^2ON" );
        }
    }
    else if ( v_0 == "aiming" )
    {
        if ( self.aimbot.aiming )
        {
            self.aimbot.aiming = 0;
            self iprintln( "Aimbot with ads ^1OFF" );
        }
        else
        {
            self.aimbot.aiming = 1;
            self iprintln( "Aimbot with ads ^2ON" );
        }
    }
    else if ( v_0 == "inFov" )
    {
        if ( self.aimbot.infov )
        {
            self.aimbot.infov = 0;
            self iprintln( "Aimbot in fov ^1OFF" );
        }
        else
        {
            self.aimbot.infov = 1;
            self iprintln( "Aimbot in fov ^2ON" );
        }
    }
    else if ( v_0 == "throughWalls" )
    {
        if ( self.aimbot.throughwalls )
        {
            self.aimbot.throughwalls = 0;
            self iprintln( "Aimbot working through walls ^1OFF" );
        }
        else
        {
            self.aimbot.throughwalls = 1;
            self iprintln( "Aimbot working through walls ^2ON" );
        }
    }
}

weapon__give( v_0, v_1 )
{
    v_0 = weapon_from_string( v_0 );

    if ( weapon__isnone( v_0 ) )
    {
        return;
    }

    v_2 = self getweaponslist();

    if ( v_2.size >= 15 )
    {
        v_3 = self getcurrentweapon();

        if ( !weapon__isnone( v_3 ) )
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
        v_4 = self switchtoweaponimmediate( v_0 );

    }

    if ( isdefined( v_1 ) )
        self iprintln( v_1 + " ^2given" );
}

lethal_give( v_0, v_1 )
{
    weapon__giveoffhand( v_0, 1, v_1 );
}

tactical_give( v_0, v_1 )
{
    weapon__giveoffhand( v_0, 2, v_1 );
}

weapon__giveoffhand( v_0, v_1, v_2 )
{
    v_0 = weapon_from_string( v_0 );

    if ( weapon__isnone( v_0 ) )
    {
        return;
    }

    if ( v_1 == 1 )
    {
        self setoffhandprimaryclass( v_0 );

        for ( v_3 = 0; v_3 < level.gamelists.poffhandlist.size; v_3++ )
        {
            v_4 = weapon_from_string( level.gamelists.poffhandlist[v_3] );

            if ( !weapon__isnone( v_4 ) && self hasweapon( v_4 ) )
                self takeweapon( v_4 );
        }
    }
    else
    {
        self setoffhandsecondaryclass( v_0 );

        for ( v_3 = 0; v_3 < level.gamelists.soffhandlist.size; v_3++ )
        {
            v_4 = weapon_from_string( level.gamelists.soffhandlist[v_3] );

            if ( !weapon__isnone( v_4 ) && self hasweapon( v_4 ) )
                self takeweapon( v_4 );
        }
    }

    v_5 = self getweaponslist();

    if ( v_5.size >= 15 )
    {
        v_6 = self getcurrentweapon();

        if ( !weapon__isnone( v_6 ) )
        {
            self takeweapon( v_6 );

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

weapon__set_camo( v_0, v_1 )
{
    v_2 = self getcurrentweapon();

    if ( !weapon__isnone( v_2 ) )
    {
        self takeweapon( v_2 );
        self giveweapon( v_2, 0, self calcweaponoptions( v_0, 1, 1, 1, 1, 1, 1 ) );

        if ( isdefined( v_1 ) )
            self iprintln( v_1 + " ^2given" );
    }
    else
        self iprintln( "No weapon ^1held" );
}

camo_random()
{
    v_0 = self getcurrentweapon();

    if ( !weapon__isnone( v_0 ) )
    {
        self takeweapon( v_0 );
        v_1 = randomintrange( 0, 126 );
        self giveweapon( v_0, 0, self calcweaponoptions( v_1, 1, 1, 1, 1, 1, 1 ) );
        self iprintln( "Camo ^2changed" );
    }
    else
        self iprintln( "No weapon ^1held" );
}

unk_267()
{
    v_0 = self getcurrentweapon();

    if ( !weapon__isnone( v_0 ) )
    {
        self dropitem( v_0 );
        self iprintln( v_0.name + " ^2dropped" );
    }
    else
        self iprintln( "No weapon to ^1drop" );
}

weapon__do_cycle()
{
    if ( self.weaponcycle )
    {
        self.weaponcycle = 0;
        self notify( "end_weaponcycle" );
        self iprintln( "Weapon cycle ^1OFF" );
    }
    else
    {
        self iprintln( "Weapon cycle ^2ON" );
        self.weaponcycle = 1;
        self endon( "disconnect" );
        self endon( "end_weaponcycle" );

        for (;;)
        {
            self waittill( "+gostand" );

            if ( !self.menu.isinmenu )
            {
                v_0 = randomintrange( 0, level.gamelists.weaponcyclelist.size );
                v_1 = getweapon( level.gamelists.weaponcyclelist[v_0] );

                if ( !weapon__isnone( v_1 ) )
                    self weapon__give( v_1, v_1.name );
            }
        }
    }
}

teleport_gun()
{
    self notify( "end_teleportgun" );
    self weapon__give( level.teleportgun );
    self iprintln( "Teleport gun ^2given" );
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "end_teleportgun" );

    for (;;)
    {
        v_0 = weapon_from_string( level.teleportgun );
        self waittill( "weapon_fired", v_1 );

        if ( v_1 == v_0 )
        {
            v_2 = self aim_position();
            self move_to( v_2 );
            self iprintln( "^2Teleported" );
            continue;
        }

        wait 2.0;
    }
}

mortar_strike()
{
    v_0 = player__get_all();
    v_1 = v_0.size;
    v_2 = 0;

    for ( v_3 = 0; v_3 < v_1; v_3++ )
    {
        if ( !self is_teammate( v_0[v_3] ) && !v_0[v_3] player__is_spectator() && ( v_0[v_3] player__is_alive() && v_0[v_3] != self ) )
        {
            v_4 = v_0[v_3].origin;
            v_5 = v_4 + ( 0, 0, 2000.0 );
            v_6 = getweapon( level.mortarweapon );

            if ( !weapon__isnone( v_6 ) )
                magicbullet( v_6, v_5, v_4, self );

            v_2++;
        }
    }

    if ( v_2 )
        self iprintln( "Mortar strike ^2launched^7: ^2" + ( v_2 + " ^7targets found" ) );
    else
        self iprintln( "Mortar strike ^1cancelled^7: ^1no ^7targets found" );
}

third_person()
{
    if ( self.thirdperson )
    {
        self setclientthirdperson( 0 );
        self iprintln( "Third person ^1OFF" );
        self.thirdperson = 0;
        self notify( "end_thirdperson" );
    }
    else
    {
        self setclientthirdperson( 1 );
        self iprintln( "Third person ^2ON" );
        self.thirdperson = 1;
    }
}

clone()
{
    v_0 = getweapon( "none" );
    self cloneplayer( 0, v_0, self );
    self iprintln( "^2Cloned" );
}

crosshair( v_0 )
{
    if ( isdefined( self.crosshair.hudelem ) )
    {
        self.crosshair.hudelem destroy();
        self.crosshair.hudelem = undefined;
    }

    if ( v_0 == "" )
        self iprintln( "Custom crosshair ^1OFF" );
    else
    {
        self.crosshair.hudelem = self hud_text( v_0, "objective", 1.5, 0.0, 0.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
        self iprintln( "Custom crosshair ^2ON" );
    }
}

speedxx()
{
    if ( self.speedxx )
    {
        self notify( "end_speedxx" );
        self iprintln( "Speed x2 ^1OFF" );
        self.speedxx = 0;
        self setmovespeedscale( 1.0 );
    }
    else
    {
        self iprintln( "Speed x2 ^2ON" );
        self.speedxx = 1;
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
    self.speedxx = 0;
}

shoot_friendly()
{
    if ( self.shootfriendly )
    {
        self notify( "end_shootfriendly" );
        self.shootfriendly = 0;
        self iprintln( "Shoot friendly player ^1OFF" );
    }
    else
    {
        self iprintln( "Shoot friendly player ^2ON" );
        self.shootfriendly = 1;
        self endon( "disconnect" );
        self endon( "end_shootfriendly" );

        for (;;)
        {
            self waittill( "weapon_fired", v_0 );
            v_1 = self aim_entity();

            if ( isdefined( v_1 ) )
            {
                if ( isplayer( v_1 ) )
                {
                    if ( self != v_1 && self is_teammate( v_1 ) )
                        self damage( v_1, int( self.maxhealth / 2 ), v_0.name );
                }
            }
        }
    }
}

force_field()
{
    if ( self.forcefield )
    {
        self notify( "end_forcefield" );
        self.forcefield = 0;
        self iprintln( "Force field ^1OFF" );
    }
    else
    {
        self iprintln( "Force field ^2ON" );
        self.forcefield = 1;
        self endon( "disconnect" );
        self endon( "end_forcefield" );
        v_0 = 0;

        for (;;)
        {
            v_0++;

            if ( !( v_0 % 15 ) )
            {
                playfxontag( level.fxlist.emp_drone_damage, self, "j_neck" );
                playfxontag( level.fxlist.emp_drone_damage, self, "j_spine4" );
                playfxontag( level.fxlist.emp_drone_damage, self, "pelvis" );
            }

            self radiusdamage( self.origin, 100, 300, 20.0, self );
            wait 0.2;
        }
    }
}

light_guardian()
{
    if ( self.lightguardian.enabled )
    {
        self notify( "end_lightguardian" );
        self.lightguardian.entity delete();
        self.lightguardian.enabled = 0;
        self iprintln( "Light guardian ^1OFF" );
    }
    else
    {
        self iprintln( "Light guardian ^2ON" );
        self.lightguardian.enabled = 1;
        v_0 = 0;
        v_1 = 45;
        v_2 = 100;
        v_3 = self.origin + ( cos( v_0 ) * v_1, sin( v_0 ) * v_1, v_2 );
        self.lightguardian.entity = spawn( "script_model", v_3 );
        self.lightguardian.entity setmodel( "tag_origin" );
        playfxontag( level.fxlist.flares_warbird, self.lightguardian.entity, "tag_origin" );
        self endon( "disconnect" );
        self endon( "end_lightguardian" );

        for (;;)
        {
            v_4 = player__get_all();

            for ( v_5 = 0; v_5 < v_4.size; v_5++ )
            {
                if ( !self is_teammate( v_4[v_5] ) && !v_4[v_5] player__is_spectator() && ( v_4[v_5] player__is_alive() && v_4[v_5] != self ) )
                {
                    v_6 = v_4[v_5] gettagorigin( "j_head" );
                    v_7 = bullettrace( self.lightguardian.entity.origin, v_6, 1, self );

                    if ( isdefined( v_7 ) )
                    {
                        if ( isdefined( v_7["entity"] ) && v_7["entity"] == v_4[v_5] || distance( v_7["position"], v_6 ) < 0.1 )
                        {
                            v_8 = 0.6;
                            self.lightguardian.entity moveto( v_6, v_8 );
                            wait( v_8 );
                            self kill( v_4[v_5] );
                            v_9 = self.origin + ( cos( v_0 ) * v_1, sin( v_0 ) * v_1, v_2 );
                            self.lightguardian.entity moveto( v_9, v_8 );
                            wait( v_8 );
                            break;
                        }
                    }
                }
            }

            if ( v_0 >= 360 )
                v_0 = 0;

            self.lightguardian.entity.origin = self.origin + ( cos( v_0 ) * v_1, sin( v_0 ) * v_1, v_2 );
            v_0 = v_0 + 10;
            wait 0.02;
        }
    }
}

godmode()
{
    if ( self.godmode )
    {
        self notify( "end_godmode" );
        self invulnerability( 0 );
        self.maxhealth = 100;
        self.health = 100;
        self.godmode = 0;
        self iprintln( "God mode ^1OFF" );
    }
    else
    {
        self.godmode = 1;
        self iprintln( "God mode ^2ON" );
        self endon( "end_godmode" );
        self endon( "disconnect" );

        for (;;)
        {
            self.maxhealth = 2130706532;
            self.health = 2130706532;
            self invulnerability( 1 );
            wait 0.05;
        }
    }
}

colorboxes_erase()
{
    if ( isdefined( self.redboxes_hudelems ) )
    {
        for ( v_0 = 0; v_0 < self.redboxes_hudelems.size; v_0++ )
            self.redboxes_hudelems[v_0] destroy();
    }

    self.redboxes_hudelems = undefined;
}

colorboxes_cleanup()
{
    self waittill_any_return( "end_redboxes", "disconnect", "death" );
    colorboxes_erase();
    self.redboxes = 0;
}

redboxes()
{
    if ( self.redboxes )
    {
        self notify( "end_redboxes" );
        self.redboxes = 0;
        self iprintln( "Colorboxes ^1OFF" );
    }
    else
    {
        self.redboxes = 1;
        self iprintln( "Colorboxes ^2ON" );
        self endon( "end_redboxes" );
        self endon( "disconnect" );
        self endon( "death" );
        self thread colorboxes_cleanup();

        for (;;)
        {
            self colorboxes_erase();
            self.redboxes_hudelems = [];
            v_0 = player__get_all();

            for ( v_1 = 0; v_1 < v_0.size; v_1++ )
            {
                v_2 = v_0[v_1];

                if ( v_2 player__is_alive() && self != v_2 )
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
}

suicide2()
{
    self suicide();
    self iprintln( "^2Killed" );
}

invisible()
{
    if ( self.invisible )
    {
        self notify( "end_invisible" );
        self.invisible = 0;

        if ( !self.fakemodel.enabled )
            self show();

        self iprintln( "Invisibility ^1OFF" );
    }
    else
    {
        self.invisible = 1;
        self hide();
        self iprintln( "Invisibility ^2ON" );
        self endon( "end_invisible" );
        self endon( "disconnect" );
        self waittill( "death" );
        self.invisible = 0;
    }
}

infinite_ammo()
{
    if ( self.infiniteammo )
    {
        self notify( "end_infiniteammo" );
        self.infiniteammo = 0;
        self iprintln( "Infinite ammo ^1OFF" );
    }
    else
    {
        self.infiniteammo = 1;
        self iprintln( "Infinite ammo ^2ON" );
        self endon( "disconnect" );
        self endon( "end_infiniteammo" );

        for (;;)
        {
            v_0 = self getcurrentweapon();

            if ( !weapon__isnone( v_0 ) )
            {
                self givemaxammo( v_0 );
                self setweaponammoclip( v_0, 100 );
            }

            v_0 = self getcurrentoffhand();

            if ( !weapon__isnone( v_0 ) )
            {
                self givemaxammo( v_0 );
                self setweaponammoclip( v_0, 100 );
            }

            wait 0.05;
        }
    }
}

uav()
{
    if ( self.uav )
    {
        self setclientuivisibilityflag( "g_compassShowEnemies", 0 );
        self.uav = 0;
        self iprintln( "Constant UAV ^1OFF" );
    }
    else
    {
        self setclientuivisibilityflag( "g_compassShowEnemies", 1 );
        self.uav = 1;
        self iprintln( "Constant UAV ^2ON" );
    }
}

nospread()
{
    if ( self.nospread )
    {
        self notify( "end_nospread" );
        self unsetperk( "specialty_bulletaccuracy" );
        self iprintln( "Steady aim ^1OFF" );
        self.nospread = 0;
    }
    else
    {
        self iprintln( "Steady aim ^2ON" );
        self.nospread = 1;
        self endon( "disconnect" );
        self endon( "end_nospread" );

        for (;;)
        {
            self setperk( "specialty_bulletaccuracy" );
            self waittill( "spawned_player" );
        }
    }
}

set_movement_type( v_0 )
{
    if ( self.movementtype == v_0 )
    {
        self iprintln( "Movement type " + ( v_0 + " is already ^2ON" ) );
        return;
    }

    if ( self.movementtype == "normal" )
    {

    }
    else if ( self.movementtype == "anoclip" )
        self noclip_stop();
    else if ( self.movementtype == "freeze" )
        self freezecontrols( 0 );

    self.movementtype = v_0;

    if ( v_0 == "normal" )
        self iprintln( "Movement type ^1" + v_0 );
    else
        self iprintln( "Movement type ^2" + v_0 );

    if ( v_0 == "normal" )
    {

    }
    else if ( v_0 == "anoclip" )
        self noclip_loop();
    else if ( v_0 == "freeze" )
        self freezecontrols( 1 );
}

noclip_stop()
{
    self notify( "end_anoclip" );
    self unlink();
    self.anoclip.entity delete();
    self.anoclip.entity = undefined;
}

noclip_loop()
{
    if ( isdefined( self.anoclip.entity ) )
    {
        self.anoclip.entity delete();
        self.anoclip.entity = undefined;
    }

    self.anoclip.entity = spawn( "script_origin", self.origin );
    self playerlinkto( self.anoclip.entity );
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "end_anoclip" );
    self.anoclip.entity endon( "death" );

    for (;;)
    {
        v_0 = self getnormalizedmovement();
        v_1 = v_0[0];
        v_2 = v_0[1];
        v_3 = self getplayerangles();
        v_4 = 20.0;

        if ( self sprintbuttonpressed() )
            v_4 = v_4 * 4.0;

        v_5 = anglestoforward( v_3 );
        v_6 = anglestoright( v_3 );
        v_7 = v_5[0] * v_1 + v_6[0] * v_2;
        v_8 = v_5[1] * v_1 + v_6[1] * v_2;
        v_9 = v_5[2] * v_1 + v_6[2] * v_2;
        self.anoclip.entity.origin = self.anoclip.entity.origin + v_4 * ( v_7, v_8, v_9 );
        wait 0.03;
    }
}

chat()
{
    v_0 = self keyboard__get_text( self.keyboardtype, "Chat", "", 50 );

    if ( isdefined( v_0 ) )
    {
        v_1 = self player__get_name();
        v_1 = "[^2" + ( v_1 + "^7]" );
        iprintln( v_1 + v_0 );
    }
    else
        self iprintln( "Chat ^1cancelled" );
}

bind_anoclip()
{
    if ( self.bindanoclip )
    {
        self notify( "end_bind_anoclip" );
        self.bindanoclip = 0;
        self iprintln( "Unbinding Advanced Noclip" );
    }
    else
    {
        self iprintln( "Binding Advanced Noclip to [{+frag}]" );
        self.bindanoclip = 1;
        self endon( "disconnect" );
        self endon( "end_bind_anoclip" );

        for (;;)
        {
            self waittill( "+frag" );

            if ( self.movementtype != "anoclip" )
            {
                self thread set_movement_type( "anoclip" );
                continue;
            }

            self thread set_movement_type( "normal" );
        }
    }
}

vision__set( v_0, v_1 )
{
    self setvisionsetforplayer( v_0, 1.0 );
    self useservervisionset( 1 );

    if ( isdefined( v_1 ) )
        self iprintln( "Vision set to ^2" + v_1 );
}

model__set( v_0, v_1 )
{
    if ( self.fakemodel.enabled )
    {
        self notify( "end_model" );
        self.fakemodel.enabled = 0;
        self.fakemodel.entity delete();
        self.fakemodel.entity = undefined;

        if ( !self.invisible )
            self show();
    }

    if ( isdefined( v_1 ) )
        self iprintln( "Model set to ^2" + v_1 );

    if ( v_0 != "" )
    {
        self.fakemodel.entity = spawn( "script_model", self.origin );
        self.fakemodel.entity setmodel( v_0 );
        self.fakemodel.entity notsolid();
        self hide();
        self.fakemodel.enabled = 1;
        self thread model__on_death();
        self endon( "death" );
        self endon( "disconnect" );
        self endon( "end_model" );

        for (;;)
        {
            self.fakemodel.entity.origin = self.origin;
            self.fakemodel.entity.angles = self.angles;
            wait 0.02;
        }
    }
}

model__on_death()
{
    self endon( "end_model" );
    self waittill_any_return( "death", "disconnect" );
    self.fakemodel.enabled = 0;
    self.fakemodel.entity delete();
    self.fakemodel.entity = undefined;
}

teleport__save_location()
{
    self.savedlocation = self.origin;
    self iprintln( "Location ^2saved" );
}

teleport_saved()
{
    self move_to( self.savedlocation );
    self iprintln( "Teleported to ^2saved location" );
}

teleport__to_sky()
{
    self move_to( self.origin + ( 0.0, 0.0, 30000.0 ) );
    self iprintln( "Teleported to ^2sky" );
}

teleport__to_crosshair()
{
    v_0 = self aim_position();
    self move_to( v_0 );
    self iprintln( "Teleported to ^2crosshair" );
}

teleport__auto_for_all()
{
    if ( self.teleportall )
    {
        self notify( "end_teleportall" );
        self.teleportall = 0;
        self iprintln( "Auto teleport all to saved loc ^1OFF" );
    }
    else
    {
        self.teleportall = 1;
        self iprintln( "Auto teleport all to saved loc ^2ON" );
        self endon( "disconnect" );
        self endon( "end_teleportall" );

        for (;;)
        {
            v_0 = player__get_all();
            v_1 = v_0.size;

            for ( v_2 = 0; v_2 < v_1; v_2++ )
            {
                if ( !v_0[v_2] ishost() )
                {
                    if ( v_0[v_2] player__is_alive() )
                        v_0[v_2] move_to( self.savedlocation );
                }
            }

            wait 1.0;
        }
    }
}

teleport__to()
{
    v_0 = self ask_location();

    if ( isdefined( v_0 ) )
    {
        self move_to( v_0 );
        self iprintln( "^2Teleported" );
    }
    else
        self iprintln( "Teleport ^1cancelled" );
}

teleport__to_skybase()
{
    if ( level.skybase.state == "spawned" )
    {
        self iprintln( "^2Teleported" );
        self setorigin( level.skybase.up_origin );
    }
    else
        self iprintln( "Skybase is ^1not spawned" );
}

move_to( v_0 )
{
    return force_teleport( v_0 );
}

pickup__set_mode( v_0 )
{
    if ( self.pickup.mode == v_0 )
    {
        self iprintln( "Pickup mode already set ^1" + v_0 );
        return;
    }

    self notify( "end_pickupmode" );
    self iprintln( "Pickup mode set to ^2" + v_0 );
    self.pickup.mode = v_0;
    self pickup__drop_entity();

    if ( v_0 != "none" )
    {
        self iprintln( "Press [{+smoke}] to pickup objects" );
        self pickup__run();
    }
}

pickup__drop_entity()
{
    if ( isdefined( self.pickup.entity ) )
    {
        if ( isplayer( self.pickup.entity ) )
            self.pickup.entity freezecontrols( 0 );

        self iprintln( self.pickup.entity pickup__get_entity_name() + " dropped" );
        self.pickup.entity = undefined;
    }
}

pickup__run()
{
    self endon( "disconnect" );
    self endon( "end_pickupmode" );
    self thread pickup__move_entity();

    for (;;)
    {
        self waittill( "+smoke" );

        if ( isdefined( self.pickup.entity ) )
        {
            self pickup__drop_entity();
            continue;
        }

        if ( self.pickup.mode == "aim" )
            self.pickup.entity = self aim_entity();
        else
            self.pickup.entity = self get_nearest_player();

        if ( isdefined( self.pickup.entity ) )
            self iprintln( self.pickup.entity pickup__get_entity_name() + " picked up" );
    }
}

pickup__get_entity_name()
{
    if ( isplayer( self ) )
        return self player__get_name();
    else
    {
        v_0 = self getentitynumber();

        if ( isdefined( v_0 ) )
            return "entity_" + v_0;
        else
            return "entity";
    }
}

pickup__move_entity()
{
    self endon( "disconnect" );
    self endon( "end_pickupmode" );

    for (;;)
    {
        v_0 = self.pickup.entity;

        if ( isdefined( v_0 ) )
        {
            v_1 = self.pickup.distance_to_entity * anglestoforward( self getplayerangles() );
            v_1 = v_1 + self geteye();

            if ( isplayer( v_0 ) )
            {
                v_0 freezecontrols( 1 );
                v_0 move_to( v_1 );
            }
            else
                v_0 move_to( v_1 );
        }

        wait 0.02;
    }
}

get_nearest_player()
{
    v_0 = player__get_all();
    v_1 = undefined;

    for ( v_2 = 0; v_2 < v_0.size; v_2++ )
    {
        if ( self can_pickup( v_0[v_2] ) )
        {
            if ( !isdefined( v_1 ) )
            {
                v_1 = v_0[v_2];
                continue;
            }

            if ( is_closer( self.origin, v_0[v_2].origin, v_1.origin ) )
                v_1 = v_0[v_2];
        }
    }

    return v_1;
}

can_pickup( v_0 )
{
    if ( self == v_0 )
        return false;

    if ( v_0 player__is_spectator() )
        return false;

    if ( v_0.movementtype == "anoclip" )
        return false;

    if ( v_0.movementtype == "noclip" )
        return false;

    if ( v_0.movementtype == "ufo" )
        return false;

    if ( !v_0 player__is_alive() )
        return false;

    return true;
}

pickup__update_object_distance()
{
    v_0 = self valueselector__get_value( "Distance to object", 100, 1000, self.pickup.distance_to_entity, 50 );

    if ( isdefined( v_0 ) )
    {
        self.pickup.distance_to_entity = v_0;
        self iprintln( "Distance set to " + v_0 );
    }
    else
        self iprintln( "Distance edit ^1Cancelled" );
}

pickup__rotate( v_0 )
{
    if ( isdefined( self.pickup.entity ) )
    {
        if ( isplayer( self.pickup.entity ) )
        {
            v_1 = self.pickup.entity getplayerangles();
            v_1 = v_1 + v_0;
            self.pickup.entity entity_set_angles( v_1 );
            self iprintln( "Entity angles = " + v_1 );
        }
        else
        {
            v_1 = self.pickup.entity.angles;
            v_1 = v_1 + v_0;
            self.pickup.entity entity_set_angles( v_1 );
            self iprintln( "Entity angles = " + v_1 );
        }
    }
    else
        self iprintln( "No entity ^1selected" );
}

pickup__delete()
{
    if ( isdefined( self.pickup.entity ) )
    {
        v_0 = self.pickup.entity;
        self pickup__drop_entity();
        v_0 force_delete();
        self iprintln( "Entity ^2deleted" );
    }
    else
        self iprintln( "No entity ^1selected" );
}

notify_opt( v_0, v_1 )
{
    v_1 = v_0 player__get_name() + ( "^7: " + v_1 );
    self iprintln( v_1 );
}

player_godmode( v_0 )
{
    if ( v_0.godmode )
        self notify_opt( v_0, "God mode ^1OFF" );
    else
        self notify_opt( v_0, "God mode ^2ON" );

    v_0 godmode();
}

player_infinite_ammo( v_0 )
{
    if ( v_0.infiniteammo )
        self notify_opt( v_0, "Infinite ammo ^1OFF" );
    else
        self notify_opt( v_0, "Infinite ammo ^2ON" );

    v_0 infinite_ammo();
}

player_uav( v_0 )
{
    if ( v_0.uav )
        self notify_opt( v_0, "Constant UAV ^1OFF" );
    else
        self notify_opt( v_0, "Constant UAV ^2ON" );

    v_0 uav();
}

player_invisible( v_0 )
{
    if ( v_0.invisible )
        self notify_opt( v_0, "Invisibility ^1OFF" );
    else
        self notify_opt( v_0, "Invisibility ^2ON" );

    v_0 invisible();
}

player_freeze( v_0 )
{
    if ( v_0.movementtype == "freeze" )
    {
        self notify_opt( v_0, "Freeze ^1OFF" );
        v_0 set_movement_type( "normal" );
    }
    else
    {
        self notify_opt( v_0, "Freeze ^2ON" );
        v_0 set_movement_type( "freeze" );
    }
}

player_give_vip( v_0 )
{
    v_1 = v_0 menu__get_status().name;
    v_2 = v_0 player__get_name();

    if ( v_0 is_vip() )
        self iprintln( v_2 + ( ": is already ^1" + v_1 ) );
    else
    {
        self iprintln( v_2 + ": is now ^2VIP" );
        v_0 menu__verify( level.menu.vipstatus );
    }
}

player_give_admin( v_0 )
{
    v_1 = v_0 menu__get_status().name;
    v_2 = v_0 player__get_name();

    if ( v_0 is_admin() )
        self iprintln( v_2 + ( ": is already ^1" + v_1 ) );
    else
    {
        self iprintln( v_2 + ": is now ^2Admin" );
        v_0 menu__verify( level.menu.adminstatus );
    }
}

player_give_cohost( v_0 )
{
    v_1 = v_0 menu__get_status().name;
    v_2 = v_0 player__get_name();

    if ( v_0 is_cohost() )
        self iprintln( v_2 + ( ": is already ^1" + v_1 ) );
    else
    {
        self iprintln( v_2 + ": is now ^2Cohost" );
        v_0 menu__verify( level.menu.cohoststatus );
    }
}

player_remove_access( v_0 )
{
    v_1 = v_0 menu__get_status().name;
    v_2 = v_0 player__get_name();

    if ( v_0 menu__is_host() )
        self iprintln( v_2 + ( ": must stay ^1" + v_1 ) );
    else
    {
        v_0 access_remove();
        v_0 disable_opts();
        self iprintln( v_2 + ": is now ^1Unverified" );
    }
}

disable_opts()
{
    if ( self.godmode )
        self thread godmode();

    if ( self.infiniteammo )
        self thread infinite_ammo();

    if ( self.uav )
        self thread uav();

    if ( self.invisible )
        self thread invisible();

    if ( self.redboxes )
        self thread redboxes();

    if ( self.nospread )
        self thread nospread();

    if ( self.bindanoclip )
        self thread bind_anoclip();

    self.fov = 65;

    if ( self.movementtype != "normal" )
        self thread set_movement_type( "normal" );

    self thread perks_clear();

    if ( self.weaponcycle )
        self thread weapon__do_cycle();

    if ( self.aimbot.mode != "none" )
        self thread aimbot__set_mode( "none" );

    self vision__set( level.gamelists.visionlist[0] );
    self model__set( "" );

    if ( self.thirdperson )
        self thread third_person();

    if ( self.shootfriendly )
        self thread shoot_friendly();

    if ( self.forcefield )
        self thread force_field();

    if ( self.lightguardian.enabled )
        self thread light_guardian();

    if ( self.speedxx )
        self thread speedxx();

    self thread crosshair( "" );
    self takeweapon( level.teleportgun );
    self thread projectile__set( "none" );
    self takeweapon( level.objectgun );

    if ( self.pickup.mode != "none" )
        self thread pickup__set_mode( "none" );
}

player_kick( v_0 )
{
    kick( v_0 getentitynumber() );
    self notify_opt( v_0, "^2Kicked" );
}

player_suicide( v_0 )
{
    v_0 suicide();
    self notify_opt( v_0, "^2Killed" );
}

player_kill( v_0 )
{
    self kill( v_0 );
    self notify_opt( v_0, "^2Killed" );
}

player_explode( v_0 )
{
    v_1 = v_0.origin;
    v_2 = v_1 + ( 0, 0, 8 );
    magicbullet( weapon_from_string( level.mortarweapon ), v_2, v_1, self );
    self notify_opt( v_0, "^2Exploded" );
}

player_to_me( v_0 )
{
    v_0 setorigin( self.origin );
    self notify_opt( v_0, "^2Teleported" );
}

player_to_sky( v_0 )
{
    v_0 setorigin( v_0.origin + ( 0, 0, 20000 ) );
    self notify_opt( v_0, "^2Teleported" );
}

player_teleport_to( v_0 )
{
    v_1 = self ask_location();

    if ( isdefined( v_1 ) )
    {
        v_0 setorigin( v_1 );
        self notify_opt( v_0, "^2Teleported" );
    }
    else
        self iprintln( "Teleportation ^1cancelled" );
}

player_take_all( v_0 )
{
    v_0 takeallweapons();
    self notify_opt( "All weapons ^2taken" );
}

player_spinning_mode( v_0 )
{
    if ( v_0.spinningmode )
        self notify_opt( v_0, "Spinning mode ^1OFF" );
    else
        self notify_opt( v_0, "Spinning mode ^2ON" );

    v_0 spin_toggle();
}

spin_toggle()
{
    if ( self.spinningmode )
    {
        self notify( "end_spinningmode" );
        self.spinningmode = 0;
        self iprintln( "Spinning mode ^1OFF" );
    }
    else
    {
        self.spinningmode = 1;
        self iprintln( "Spinning mode ^2ON" );
        self endon( "disconnect" );
        self endon( "end_spinningmode" );

        for (;;)
        {
            v_0 = self getplayerangles();
            self setplayerangles( v_0 + ( 0, 5, 0 ) );
            wait 0.075;
        }
    }
}

player_kill_on_spawn( v_0 )
{
    if ( v_0 ishost() )
    {
        self notify_opt( v_0, "Cannot kill on spawn host" );
        return;
    }

    if ( v_0.killonspawn )
    {
        v_0 notify( "end_killonspawn" );
        self notify_opt( v_0, "Kill on spawn ^1OFF" );
        v_0.killonspawn = 0;
    }
    else
    {
        v_0.killonspawn = 1;
        self notify_opt( v_0, "Kill on spawn ^2ON" );
        v_0 endon( "disconnect" );
        v_0 endon( "end_killonspawn" );

        for (;;)
        {
            v_0 suicide();
            v_0 waittill( "spawned_player" );
        }
    }
}

player_to_prison( v_0 )
{
    if ( level.skybase.state == "spawned" )
    {
        v_0 setorigin( level.skybase.down_origin );
        v_0 takeallweapons();
        self notify_opt( v_0, "Teleported to ^2prison" );
    }
    else
        self iprintln( "Prison ^1is not spawned" );
}

group_god_mode( v_0, v_1 )
{
    v_2 = v_0.size;

    if ( v_1 )
        self iprintln( "God mode for selected players ^2ON" );
    else
        self iprintln( "God mode for selected players ^1OFF" );

    for ( v_3 = 0; v_3 < v_2; v_3++ )
    {
        if ( v_0[v_3].godmode != v_1 )
            v_0[v_3] thread godmode();
    }
}

group_ammo( v_0, v_1 )
{
    v_2 = v_0.size;

    if ( v_1 )
        self iprintln( "Infinite ammo for selected players ^2ON" );
    else
        self iprintln( "Infinite ammo for selected players ^1OFF" );

    for ( v_3 = 0; v_3 < v_2; v_3++ )
    {
        if ( v_0[v_3].infiniteammo != v_1 )
            v_0[v_3] thread infinite_ammo();
    }
}

group_uav( v_0, v_1 )
{
    v_2 = v_0.size;

    if ( v_1 )
        self iprintln( "Constant UAV for selected players ^2ON" );
    else
        self iprintln( "Constant UAV for selected players ^1OFF" );

    for ( v_3 = 0; v_3 < v_2; v_3++ )
    {
        if ( v_0[v_3].uav != v_1 )
            v_0[v_3] thread uav();
    }
}

group_freeze( v_0, v_1 )
{
    v_2 = v_0.size;

    if ( v_1 )
        v_3 = "freeze";
    else
        v_3 = "normal";

    if ( v_1 )
        self iprintln( "Freeze for selected players ^2ON" );
    else
        self iprintln( "Freeze for selected players ^1OFF" );

    for ( v_4 = 0; v_4 < v_2; v_4++ )
    {
        if ( v_0[v_4].movementtype != v_3 )
            v_0[v_4] set_movement_type( v_3 );
    }
}

group_suicide( v_0 )
{
    v_1 = v_0.size;
    self iprintln( "Suicide for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_2] suicide();
}

group_kill( v_0 )
{
    v_1 = v_0.size;
    self iprintln( "Kill for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        self kill( v_0[v_2] );
}

group_kick( v_0 )
{
    v_1 = v_0.size;
    self iprintln( "Kick for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        kick( v_0[v_2] getentitynumber() );
}

group_to_sky( v_0 )
{
    v_1 = v_0.size;
    self iprintln( "Teleportation to sky for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_2] teleport__to_sky();
}

group_to_me( v_0 )
{
    v_1 = v_0.size;
    self iprintln( "Teleportation to me for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_2] setorigin( self.origin );
}

group_to_map( v_0 )
{
    v_1 = v_0.size;
    v_2 = self ask_location();

    if ( !isdefined( v_2 ) )
    {
        self iprintln( "Player teleportation ^1cancelled" );
        return;
    }

    self iprintln( "Teleportation for ^2selected players" );

    for ( v_3 = 0; v_3 < v_1; v_3++ )
        v_0[v_3] setorigin( v_2 );
}

group_take_weapons( v_0 )
{
    v_1 = v_0.size;
    self iprintln( "Take all for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_2] takeallweapons();
}

killstreak__give( v_0, v_1 )
{
    if ( self getweaponslist().size >= 15 )
    {
        self iprintln( "Killstreak " + v_1 + " ^1couldn't be given^7 (too many weapons/ks)" );
        return;
    }

    self killstreaks::give( v_0 );

    if ( isdefined( v_1 ) )
        self iprintln( "Killstreak " + v_1 + " ^2given" );
}

force_delete()
{
    v_0 = self;

    if ( isplayer( v_0 ) )
        v_0 suicide();
    else if ( isdefined( v_0.custom ) && v_0.custom )
        v_0 delete_object();
    else
        v_0 delete();
}

force_teleport( v_0 )
{
    v_1 = self;

    if ( isplayer( v_1 ) )
        v_1 setorigin( v_0 );
    else if ( isdefined( v_1.custom ) && v_1.custom )
        v_1 teleport_object( v_0 );
    else
        v_1.origin = v_0;
}

entity_set_angles( v_0 )
{
    v_1 = self;

    if ( isplayer( v_1 ) )
        v_1 setplayerangles( v_0 );
    else if ( isdefined( v_1.custom ) && v_1.custom )
        v_1 angles_object( v_0 );
    else
        v_1.angles = v_0;
}

spawn_turret( v_0, v_1, v_2 )
{
    v_3 = spawnturret( "misc_turret", v_0, v_1 );

    if ( isdefined( v_2 ) )
        v_3 setmodel( v_2 );

    return v_3;
}

angles_object( v_0 )
{
    if ( isdefined( self.collision ) )
        self.collision.angles = v_0;

    self.angles = v_0;
}

teleport_object( v_0 )
{
    if ( isdefined( self.collision ) )
        self.collision.origin = v_0;

    self.origin = v_0;
}

delete_object()
{
    object_unregister( self );

    if ( isdefined( self.collision ) )
        self.collision delete();

    self delete();
}

spawn_object( v_0, v_1, v_2 )
{
    v_3 = spawn( "script_model", v_1 );
    v_3 setmodel( v_0.model );
    v_3.angles = v_2;
    v_3.custom = 1;

    if ( !v_0.solid )
        v_3 notsolid();

    if ( isdefined( v_0.colent ) )
    {
        v_3.collision = spawn( "script_model", v_1 );
        v_3.collision setmodel( "tag_origin" );
        v_3.collision.angles = v_2;
    }

    object_register( v_3 );
    return v_3;
}

delete_wall( v_0 )
{
    for ( v_1 = 0; v_1 < v_0.size; v_1++ )
    {
        v_0[v_1] delete_object();
        wait 0.01;
    }
}

spawn_wall( v_0, v_1, v_2, v_3 )
{
    v_4 = distance( ( v_1[0], 0, 0 ), ( v_2[0], 0, 0 ) );
    v_5 = distance( ( 0, v_1[1], 0 ), ( 0, v_2[1], 0 ) );
    v_6 = distance( ( 0, 0, v_1[2] ), ( 0, 0, v_2[2] ) );
    v_7 = v_2[0] - v_1[0];
    v_8 = v_2[1] - v_1[1];
    v_9 = v_2[2] - v_1[2];
    v_10 = ceil( v_4 / v_0.w );
    v_11 = ceil( v_5 / v_0.l );
    v_12 = ceil( v_6 / v_0.h );
    v_13 = v_10 ? v_7 / v_10 : 0;
    v_14 = v_11 ? v_8 / v_11 : 0;
    v_15 = v_12 ? v_9 / v_12 : 0;
    v_16 = [];

    for ( v_17 = 0; v_17 <= v_10; v_17++ )
    {
        for ( v_18 = 0; v_18 <= v_11; v_18++ )
        {
            for ( v_6 = 0; v_6 <= v_12; v_6++ )
            {
                v_19 = spawn_object( v_0, v_1 + ( v_13 * v_17, v_14 * v_18, v_15 * v_6 ), ( 0, 0, 0 ) );
                v_19.angles = v_19.angles + ( 0, 90, 0 );
                v_16[v_16.size] = v_19;
                wait 0.01;
            }
        }
    }

    return v_16;
}

object_register( v_0 )
{
    level.entityspawnedlist[v_0 getentitynumber()] = 1;
}

object_unregister( v_0 )
{
    level.entityspawnedlist[v_0 getentitynumber()] = undefined;
}

object_select( v_0 )
{
    level.objectspawn = v_0;
    self iprintln( "Spawn object set to ^2" + v_0.name );
}

object_gun()
{
    self notify( "end_objectgun" );
    self weapon__give( level.objectgun );
    self iprintln( "Object gun ^2given" );
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "end_objectgun" );

    for (;;)
    {
        v_0 = weapon_from_string( level.objectgun );
        self waittill( "weapon_fired", v_1 );

        if ( v_1 == v_0 )
        {
            self object_spawn_at_aim( level.objectspawn );
            continue;
        }

        wait 2.0;
    }
}

object_spawn_at_aim( v_0 )
{
    v_1 = self aim_position( 140.0 );
    v_2 = ( 0, 0, 0 );
    self iprintln( "Object '" + ( v_0.name + "' ^2spawned" ) );
    return self spawn_object( v_0, v_1, v_2 );
}

skybase__spawn()
{
    if ( level.skybase.state != "notspawned" )
    {
        self iprintln( "Skybase is ^1already spawned" );
        return;
    }

    level.skybase.state = "spawning";
    self iprintln( "Skybase is ^2spawning" );
    level.skybase.corner_origin = self.origin + ( 0, 0, 1500 );
    v_0 = 120;
    v_1 = 160;
    v_2 = 120;
    level.skybase.up_origin = level.skybase.corner_origin + ( v_1 / 2, v_0 / 2, v_2 + 80 );
    level.skybase.down_origin = level.skybase.corner_origin + ( v_1 / 2, v_0 / 2, v_2 / 8 );
    v_3 = level.skybase.corner_origin;
    v_4 = v_3 + ( 0, v_0, v_2 );
    v_5 = v_3 + ( v_1, v_0, 0 );
    v_6 = v_3 + ( v_1, 0, v_2 );
    v_7 = v_3 + ( 0, v_0, v_2 / 2 );
    v_8 = v_3 + ( v_1, 0, v_2 / 2 );
    level.skybase.walls[0] = spawn_wall( level.objectspawngreenpackage, v_3, v_4, ( 0, 0, 0 ) );
    level.skybase.walls[1] = spawn_wall( level.objectspawngreenpackage, v_3, v_5, ( 0, 0, 0 ) );
    level.skybase.walls[2] = spawn_wall( level.objectspawngreenpackage, v_3, v_6, ( 0, 0, 0 ) );
    level.skybase.walls[3] = spawn_wall( level.objectspawngreenpackage, v_5, v_6, ( 0, 0, 0 ) );
    level.skybase.walls[4] = spawn_wall( level.objectspawngreenpackage, v_4, v_5, ( 0, 0, 0 ) );
    level.skybase.walls[5] = spawn_wall( level.objectspawngreenpackage, v_4, v_6, ( 0, 0, 0 ) );
    v_9 = v_3 + ( 0, 0, v_2 );
    v_10 = v_4;
    v_11 = v_5 + ( 0, 0, v_2 );
    v_12 = v_6;
    v_13 = ( v_9 + v_10 ) / 2;
    level.skybase.extra[level.skybase.extra.size] = spawn_object( level.objectspawngreenpackagenocollision, v_13 + ( 0, 0, 32 ), ( 0, 0, 0 ) );
    v_13 = v_13 + ( 0, 0, 50 );
    v_14 = ( v_11 + v_12 ) / 2;
    level.skybase.extra[level.skybase.extra.size] = spawn_object( level.objectspawngreenpackagenocollision, v_14 + ( 0, 0, 32 ), ( 0, 0, 0 ) );
    v_14 = v_14 + ( 0, 0, 50 );

    if ( isdefined( level.turret_type ) )
    {
        v_15 = spawn_turret( v_13, level.turret_type, level.turret_model1 );
        v_15.angles = v_15.angles + ( 0, 180, 0 );
        level.skybase.turrets[0] = v_15;
    }

    if ( isdefined( level.turret_type2 ) )
    {
        v_15 = spawn_turret( v_14, level.turret_type2, level.turret_model1 );
        level.skybase.turrets[1] = v_15;
    }

    level.skybase.fx = skybase__play_fx( ( v_9 + v_11 ) * 0.5 + ( 0, 0, 32 ) );
    level.skybase.state = "spawned";
    self iprintln( "Skybase ^2spawned" );
}

skybase__erase()
{
    if ( level.skybase.state != "spawned" )
    {
        self iprintln( "Skybase is ^1not spawned" );
        return;
    }

    level.skybase.state = "deleting";
    self iprintln( "Skybase is ^2about to be deleted" );
    v_0 = level.skybase.turrets.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
    {
        if ( isdefined( level.skybase.turrets[v_1] ) )
        {
            level.skybase.turrets[v_1] delete();
            level.skybase.turrets[v_1] = undefined;
        }

        wait 0.01;
    }

    if ( isdefined( level.skybase.fx ) )
    {
        level.skybase.fx delete();
        level.skybase.fx = undefined;
    }

    v_0 = level.skybase.extra.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
    {
        level.skybase.extra[v_1] delete_object();
        wait 0.01;
    }

    level.skybase.extra = [];
    v_0 = level.skybase.walls.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
    {
        delete_wall( level.skybase.walls[v_1] );
        wait 0.01;
    }

    level.skybase.walls = [];
    level.skybase.state = "notspawned";
    self iprintln( "Skybase is ^2deleted" );
}

fx_loop( v_0, v_1 )
{
    v_0 endon( "death" );

    for (;;)
    {
        playfxontag( v_1, v_0, "tag_origin" );
        wait 1.0;
    }
}

skybase__play_fx( v_0 )
{
    if ( !isdefined( level.fxlist.smoke ) )
        return undefined;

    v_1 = spawn( "script_model", v_0 );
    v_1 setmodel( "tag_origin" );
    thread fx_loop( v_1, level.fxlist.smoke );
    return v_1;
}

stairway__spawn()
{
    if ( level.stairway.state != "notspawned" )
    {
        self iprintln( "Stairway is ^1already spawned" );
        return;
    }

    level.stairway.state = "spawning";
    self iprintln( "Stairway is ^2spawning" );
    v_0 = 100;
    v_1 = 100;
    v_2 = self.origin + ( 50, 0, -30 );

    for ( v_3 = 0; v_3 < v_0; v_3++ )
    {
        v_4 = v_3 * 22 % 360;
        v_5 = v_2 + ( v_1 * cos( v_4 ), v_1 * sin( v_4 ), v_3 * 18 );
        v_6 = ( 0, v_4, 0 );
        level.stairway.pkgs[v_3] = spawn_object( level.objectspawngreenpackage, v_5, v_6 );
        wait 0.01;
    }

    level.stairway.state = "spawned";
    self iprintln( "Stairway ^2spawned" );
}

stairway__erase()
{
    if ( level.stairway.state != "spawned" )
    {
        self iprintln( "Stairway is ^1not spawned" );
        return;
    }

    level.stairway.state = "deleting";
    self iprintln( "Stairway is ^2about to be deleted" );

    for ( v_0 = 0; v_0 < level.stairway.pkgs.size; v_0++ )
    {
        level.stairway.pkgs[v_0] delete_object();
        wait 0.01;
    }

    level.stairway.pkgs = [];
    level.stairway.state = "notspawned";
    self iprintln( "Stairway is ^2deleted" );
}

wait_frame()
{
    wait 0.05;
}

set_text( hud, value )
{
    if ( !isdefined( value ) )
        return;

    if ( isplayer( value ) )
        hud setplayernamestring( value );
    else
        hud settext( value );
}

is_closer( from, first, second )
{
    return distancesquared( from, first ) < distancesquared( from, second );
}

theme_color_by_name( v_0 )
{
    if ( v_0 == "blue" )
    {
        self.menu.color_index = 4;
        self.menu.color = ( 0.1, 0.1, 1 );
    }
    else if ( v_0 == "red" )
    {
        self.menu.color_index = 1;
        self.menu.color = ( 1, 0.1, 0.1 );
    }
    else if ( v_0 == "green" )
    {
        self.menu.color_index = 2;
        self.menu.color = ( 0, 0.5, 0.2 );
    }
    else if ( v_0 == "yellow" )
    {
        self.menu.color_index = 3;
        self.menu.color = ( 1, 1, 0.1 );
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

on_connect()
{
    self thread on_player_spawned();
    self thread lobby_physics_watch();
}
