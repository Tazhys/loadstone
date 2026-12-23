// Destiny by Enstone - Black Ops 2 multiplayer - PS4 port
// Original menu by Enstone (PS3). Decompiled and ported for the PS4 version.
//
// Loadstone:  /data/Loadstone/t6/mp/Destiny/_clientids.gsc
// Open:     hold L2 (aim) + press R3 (melee)
// Up/down:  D-pad     Select: X     Back/close: Circle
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
    init_level();
    thread on_player_connect();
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
        self thread on_player_spawned();
    }
}

on_player_spawned()
{
    self player_spawned();
}

debug_log( v_0 )
{
}

debug_get_text( v_0 )
{
    v_1 = self ask_text( v_0, "TITLE", "", 31 );

    if ( isdefined( v_1 ) )
        self iprintln( "text is " + v_1 );
    else
        self iprintln( "cancelled" );
}

debug_get_pos()
{
    v_0 = self ask_location();

    if ( isdefined( v_0 ) )
        self iprintln( "pos is " + v_0 );
    else
        self iprintln( "cancelled" );
}

debug_get_value()
{
    v_0 = self ask_slider( "TITLE", 100, 200, 150, 10 );

    if ( isdefined( v_0 ) )
        self iprintln( "val is " + v_0 );
    else
        self iprintln( "cancelled" );
}

debug_get_number()
{
    v_0 = self ask_number( "TITLE", 100, 200, 150 );

    if ( isdefined( v_0 ) )
        self iprintln( "val is " + v_0 );
    else
        self iprintln( "cancelled" );
}

debug_weapon_name()
{
    self iprintln( "weapon: " + self getcurrentweapon() );
}

debug_origin()
{
    self iprintln( "origin: " + self.origin );
}

debug_entities()
{
    self notify( "end_debug_entities" );
    self endon( "end_debug_entities" );
    self endon( "disconnect" );

    v_8 = getentarray();

    for ( v_0 = 0; v_0 < v_8.size; v_0++ )
    {
        v_1 = v_8[v_0];

        if ( isdefined( v_1 ) )
        {
            v_2 = isdefined( v_1.classname ) ? v_1.classname : "none";
            v_3 = isdefined( v_1.code_classname ) ? v_1.code_classname : "none";
            v_4 = isdefined( v_1.targetname ) ? v_1.targetname : "none";
            v_5 = isdefined( v_1.script_linkname ) ? v_1.script_linkname : "none";
            v_6 = isdefined( v_1.model ) ? v_1.model : "none";
            v_7 = v_1.origin;
            self iprintln( v_1 getentitynumber() + ( "-> classname:" + ( v_2 + ( " code_classname:" + ( v_3 + ( " targetname:" + ( v_4 + ( " script_linkname:" + ( v_5 + ( " model:" + ( v_6 + ( " origin:" + v_7 ) ) ) ) ) ) ) ) ) ) ) );
            wait 0.25;
        }
    }
}

debug_field_info()
{

}

debug_tabs( v_0 )
{
    v_1 = "";

    for ( v_2 = 0; v_2 < v_0; v_2++ )
        v_1 = v_1 + "  ";

    return v_1;
}

debug_print_category( v_0, v_1 )
{
    v_2 = v_0.title;
    v_3 = v_0.opts;

    for ( v_4 = 0; v_4 < v_3.size; v_4++ )
    {
        if ( isdefined( v_3[v_4].arg ) && isdefined( self.menu.categories[v_3[v_4].arg] ) )
        {
            v_5 = self.menu.categories[v_3[v_4].arg];
            self iprintln( debug_tabs( v_1 + 1 ) + ( "*" + v_5.title ) );
            wait 0.1;
            self debug_print_category( v_5, v_1 + 1 );
            continue;
        }

        self iprintln( debug_tabs( v_1 ) + v_3[v_4].name );
        wait 0.1;
    }
}

debug_print_menu()
{
    self debug_print_category( self.menu.categories["mainmenu"], 0 );
}

init_level()
{
    init_game_info();
    init_lobby_dvars();
    init_lists();
    init_level_hud();
    menu_init_level();
    keyboard_init_level();
    numpad_init_level();
    slider_init_level();
    stats_init();
    init_level_vars();
    thread no_forfeit_loop();
    thread no_fall_damage_restore();
}

init_level_vars()
{
    level.fxlist = spawnstruct();
    level.fxlist.smallexplosion = loadfx( "explosions/fx_exp_equipment_lg" );
    level.fxlist.smoke = loadfx( "env/smoke/fx_smoke_supply_drop_blue_mp" );
    level.fxlist.emp_drone_damage = loadfx( "weapon/sentry_gun/fx_sentry_gun_emp_stun" );
    level.fxlist.flares_warbird = loadfx( "weapon/remote_mortar/fx_rmt_mortar_laser_loop" );
    level.firerain = spawnstruct();
    level.firerain.enabled = 0;
    level.firerain.projectile = "ai_tank_drone_rocket_mp";
    level.timescale = 1.0;
    level.doHeart = spawnstruct();
    level.doHeart.text = "Destiny by Enstone";
    level.doHeart.enabled = 0;
    level.doHeart.hudelem = undefined;
    level.unlimitedGame = 0;
    level.teleportGun = "judge_mp+silencer+steadyaim";
    level.objectGun = "fiveseven_mp+silencer+steadyaim";
    level.mortarWeapon = "remote_missile_bomblet_mp";
    level.scrollbar = spawnstruct();
    level.scrollbar.enabled = 0;
    level.scrollbar.hudelemtext = undefined;
    level.scrollbar.hudelemshader = undefined;
    level.scrollbar.text = "opdepjpefoj";
    level.skybase = spawnstruct();
    level.skybase.state = "notspawned";
    level.skybase.up_origin = undefined;
    level.skybase.corner_origin = undefined;
    level.skybase_down_origin = undefined;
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
    level.turret_type = "auto_gun_turret_mp";
    level.turret_type2 = "straferun_rockets_mp";
    level.turret_model1 = "t6_wpn_turret_sentry_gun";
    level.box_waypoint = "hud_remote_missile_target";
    level.force_ehearse = 0;
    init_object_list();
    level.objectSpawn = level.objectSpawnList[0];
    level.entityspawnedlist = [];
}

init_object_list()
{
    v_0 = level.gameinfo.mapname;
    level.objectSpawnList = [];
    level.objectSpawnGreenPackage = spawnstruct();
    level.objectSpawnGreenPackage.model = "t6_wpn_supply_drop_ally";
    level.objectSpawnGreenPackage.name = "Green package";
    level.objectSpawnGreenPackage.colent = undefined;
    level.objectSpawnGreenPackage.solid = 1;
    level.objectSpawnGreenPackage.w = 60;
    level.objectSpawnGreenPackage.l = 40;
    level.objectSpawnGreenPackage.h = 30;
    level.objectSpawnList[level.objectSpawnList.size] = level.objectSpawnGreenPackage;
    level.objectSpawnGreenPackageNoCollision = spawnstruct();
    level.objectSpawnGreenPackageNoCollision.model = "t6_wpn_supply_drop_ally";
    level.objectSpawnGreenPackageNoCollision.name = "Green package";
    level.objectSpawnGreenPackageNoCollision.colent = undefined;
    level.objectSpawnGreenPackageNoCollision.solid = 0;
    level.objectSpawnGreenPackageNoCollision.w = 55;
    level.objectSpawnGreenPackageNoCollision.l = 30;
    level.objectSpawnGreenPackageNoCollision.h = 20;
    level.objectSpawnRedPackage = spawnstruct();
    level.objectSpawnRedPackage.model = "t6_wpn_supply_drop_axis";
    level.objectSpawnRedPackage.name = "Default package";
    level.objectSpawnRedPackage.colent = undefined;
    level.objectSpawnRedPackage.solid = 1;
    level.objectSpawnRedPackage.w = 55;
    level.objectSpawnRedPackage.l = 30;
    level.objectSpawnRedPackage.h = 20;
    level.objectSpawnList[level.objectSpawnList.size] = level.objectSpawnRedPackage;
    level.objectSpawnRedGlowPackage = spawnstruct();
    level.objectSpawnRedGlowPackage.model = "t6_wpn_supply_drop_detect";
    level.objectSpawnRedGlowPackage.name = "Red glow package";
    level.objectSpawnRedGlowPackage.colent = undefined;
    level.objectSpawnRedGlowPackage.solid = 1;
    level.objectSpawnRedGlowPackage.w = 55;
    level.objectSpawnRedGlowPackage.l = 30;
    level.objectSpawnRedGlowPackage.h = 20;
    level.objectSpawnList[level.objectSpawnList.size] = level.objectSpawnRedGlowPackage;
    level.objectSpawnBlackPackage = spawnstruct();
    level.objectSpawnBlackPackage.model = "t6_wpn_supply_drop_trap";
    level.objectSpawnBlackPackage.name = "Black package";
    level.objectSpawnBlackPackage.colent = undefined;
    level.objectSpawnBlackPackage.solid = 1;
    level.objectSpawnBlackPackage.w = 55;
    level.objectSpawnBlackPackage.l = 30;
    level.objectSpawnBlackPackage.h = 20;
    level.objectSpawnList[level.objectSpawnList.size] = level.objectSpawnBlackPackage;
    level.objectSpawnDroneTank = spawnstruct();
    level.objectSpawnDroneTank.model = "veh_t6_drone_tank";
    level.objectSpawnDroneTank.name = "Drone tank";
    level.objectSpawnDroneTank.colent = undefined;
    level.objectSpawnDroneTank.solid = 1;
    level.objectSpawnDroneTank.w = 55;
    level.objectSpawnDroneTank.l = 30;
    level.objectSpawnDroneTank.h = 20;
    level.objectSpawnList[level.objectSpawnList.size] = level.objectSpawnDroneTank;

    for ( v_1 = 0; v_1 < level.objectSpawnList.size; v_1++ )
        precachemodel( level.objectSpawnList[v_1].model );
}

init_lobby_dvars()
{
    gamesetting_default( "jumpheight", 39.0 );
    gamesetting_default( "g_speed", 190 );
    gamesetting_default( "g_nofalldamage", 0 );
    dvar_default( "destiny_menu_theme", "small" );
    dvar_default( "destiny_menu_sounds", 1 );
    dvar_default( "destiny_menu_rumbles", 1 );
    dvar_default( "destiny_menu_xoffset", 0 );
    dvar_default( "destiny_menu_yoffset", 0 );
    dvar_default( "destiny_menu_colorname", "default" );
}

init_lists()
{
    level.gamelists = spawnstruct();
    level.gamelists.weaponlist = strtok( "an94_mp|m32_mp|minigun_mp|peacekeeper_mp|as50_mp|ballista_mp|beretta93r_mp|crossbow_mp|dsr50_mp|fhj18_mp|fiveseven_mp|scar_mp|tar21_mp|type95_mp|xm8_mp|insas_mp|hk416_mp|vector_mp|svu_mp|smaw_mp|riotshield_mp|pdw57_mp|mp7_mp", "|" );
    level.gamelists.weaponnamelist = strtok( "AN94|War machine|Death machine|Peacekeeper|AS50|Ballista|Beretta93r|Crossbow|DSR50|FHJ18|Five seven|Scar|Tar21|Type95|Xm8|Insas|M27|Vector|Svu|Smaw|Riotshield|PDW57|MP7", "|" );
    level.gamelists.weaponcyclelist = level.gamelists.weaponlist;
    level.gamelists.visionlist = strtok( "_|default|taser_mine_shock|remote_mortar_infrared|infrared", "|" );
    level.gamelists.visionlist[0] = level.gameinfo.mapname;
    level.gamelists.visionnamelist = strtok( "None|Default|Bright|Black & white|Night", "|" );
    level.gamelists.modellist = strtok( "defaultvehicle|defaultactor|mp_flag_neutral|p6_dogtags|t6_wpn_supply_drop_ally|t6_wpn_supply_drop_axis|t6_wpn_supply_drop_detect|t6_wpn_supply_drop_trap|t6_wpn_turret_sentry_gun|veh_t6_drone_pegasus_mp|prop_suitcase_bomb", "|" );
    level.gamelists.modelnamelist = strtok( "Default vehicule|Default actor|Flag|Dogtag|Green package|Red package|Red glow package|Black package|Sentry gun|Drone|Bomb", "|" );

    for ( v_0 = 0; v_0 < level.gamelists.modellist.size; v_0++ )
        precachemodel( level.gamelists.modellist[v_0] );

    level.gamelists.projectilelist = strtok( "none|smaw_mp|usrpg_mp|inventory_m32_mp|ai_tank_drone_rocket_mp|remote_missile_bomblet_mp|missile_swarm_projectile_mp", "|" );
    level.gamelists.projectilenamelist = strtok( "None|Smaw|RPG|Grenade launcher|AGR rocket|Missile|Swarm", "|" );
    level.gamelists.taglist = strtok( "j_head|pelvis|j_neck|j_shoulder_le|j_shoulder_ri|j_elbow_le|j_elbow_ri|j_knee_le|j_knee_ri|j_ankle_le|j_ankle_ri|j_ankle_ri", "|" );
    level.gamelists.tagnamelist = strtok( "Head|Pelvis|Neck|Left shoulder|Right shoulder|Left elbow|Right elbow|Left knee|Right knee|Left ankle|Right ankle", "|" );
    level.gamelists.perklist = strtok( "specialty_additionalprimaryweapon|specialty_armorpiercing|specialty_armorvest|specialty_bulletaccuracy|specialty_bulletdamage|specialty_bulletflinch|specialty_bulletpenetration|specialty_deadshot|specialty_delayexplosive|specialty_detectexplosive|specialty_disarmexplosive|specialty_earnmoremomentum|specialty_explosivedamage|specialty_extraammo|specialty_fallheight|specialty_fastads|specialty_fastequipmentuse|specialty_fastladderclimb|specialty_fastmantle|specialty_fastmeleerecovery|specialty_fastreload|specialty_fasttoss|specialty_fastweaponswitch|specialty_finalstand|specialty_fireproof|specialty_flakjacket|specialty_flashprotection|specialty_gpsjammer|specialty_grenadepulldeath|specialty_healthregen|specialty_holdbreath|specialty_immunecounteruav|specialty_immuneemp|specialty_immunemms|specialty_immunenvthermal|specialty_immunerangefinder|specialty_killstreak|specialty_longersprint|specialty_loudenemies|specialty_marksman|specialty_movefaster|specialty_nomotionsensor|specialty_noname|specialty_nottargetedbyairsupport|specialty_nokillstreakreticle|specialty_nottargettedbysentry|specialty_pin_back|specialty_pistoldeath|specialty_proximityprotection|specialty_quickrevive|specialty_quieter|specialty_reconnaissance|specialty_rof|specialty_scavenger|specialty_showenemyequipment|specialty_stunprotection|specialty_shellshock|specialty_sprintrecovery|specialty_stalker|specialty_twogrenades|specialty_twoprimaries|specialty_unlimitedsprint", "|" );
    level.gamelists.gametypelist = strtok( "ctf|dem|dom|dm|gun|koth|hq|conf|oic|sd|shrp|sas|tdm", "|" );
    level.gamelists.gametypenamelist = strtok( "Capture The Flag|Demolition|Domination|Free For All|Gun Game|Hardpoint|Headquarters|Kill Confirmed|One in the Chamber|Search & Destroy|Sharpshooter|Sticks and Stones|Team Deathmatch", "|" );
    level.gamelists.maplist = strtok( "mp_la|mp_dockside|mp_carrier|mp_drone|mp_express|mp_hijacked|mp_meltdown|mp_overflow|mp_nightclub|mp_raid|mp_slums|mp_village|mp_turbine|mp_socotra|mp_nuketown_2020", "|" );
    level.gamelists.mapnamelist = strtok( "Aftermath|Cargo|Carrier|Drone|Express|Hijacked|Meltdown|Overflow|Plaza|Raid|Slums|Standoff|Turbine|Yemen|Nuketown2025", "|" );
    level.gamelists.kslist = strtok( "radar_mp|rcbomb_mp|inventory_missile_drone_mp|inventory_supply_drop_mp|counteruav_mp|microwaveturret_mp|remote_missile_mp|planemortar_mp|autoturret_mp|qrdrone_mp|inventory_ai_tank_drop_mp|helicopter_comlink_mp|radardirection_mp|helicopter_guard_mp|emp_mp|straferun_mp|remote_mortar_mp|helicopter_player_gunner_mp|dogs_mp|missile_swarm_mp|microwaveturret_drop_mp", "|" );
    level.gamelists.ksnamelist = strtok( "UAV|RC-XD|Hunter killer|Care package|Counter UAV|Guardian|Hellstorm|Mortar|Turret|DragonFire|AGR|Stealth chopper|VSat|Escort drone|Emp|Warthog|Lodestar|Warship|Dogs|Swarm|Package marker", "|" );
    level.gamelists.poffhandlist = strtok( "frag_grenade_mp|hatchet_mp|bouncingbetty_mp|claymore_mp|sticky_grenade_mp|satchel_charge_mp", "|" );
    level.gamelists.poffhandnamelist = strtok( "Frag|Axe|Betty|Claymore|Semtex|C4", "|" );
    level.gamelists.soffhandlist = strtok( "emp_grenade_mp|concussion_grenade_mp|flash_grenade_mp|willy_pete_mp|trophy_system_mp|tactical_insertion_mp|proximity_grenade_mp|pda_hack_mp|sensor_grenade_mp", "|" );
    level.gamelists.soffhandnamelist = strtok( "Emp|Concussion|Flash|Smoke|Trophy|Tactical insertion|Shock charge|Black hat|Sensor grenade", "|" );
    level.gamelists.camolist = strtok( "0|1|2|3|4|5|6|7|8|9|10|11|12|13|14|15|16|17|18|19|20|21|22|23|24|25|26|27|28|29|30|31|32|33|34|35|36|37|38|39|40|41|42|43|44", "|" );
    level.gamelists.camonamelist = strtok( "None|DEVGRU|A-TACS AU|ERDL|Siberia|Choco|Blue Tiger|Bloodshot|Ghostex: Delta 6|Kryptek: Typhon|Carbon Fiber|Cherry Blossom|Art of War|Ronin|Skulls|Gold|Diamond|Elite Member|CE Digital|Jungle Warfare|UK Punk|Benjamins|Dia De Muertos|Graffiti|Kawaii|Party Rock|Zombies|Viper|Bacon|Ghosts|Paladin|Cyborg|Dragon|Comics|Aqua|Breach|Coyote|Glam|Rogue|Pack-a-Punch|Dead Man's Hand|Beast|Octane|Weaponized 115|Afterlife", "|" );
    level.gamelists.achievements = strtok( "ZM_DLC2_TRAPPED_IN_TIME|ZM_DLC2_POP_GOES_THE_WEASEL|ZM_DLC2_FULL_LOCKDOWN|ZM_DLC2_GG_BRIDGE|ZM_DLC2_PARANORMAL_PROGRESS|ZM_DLC2_A_BURST_OF_FLAVOR|ZM_DLC2_FEED_THE_BEAST|ZM_DLC2_ACID_DRIP|ZM_DLC2_MAKING_THE_ROUNDS|ZM_DLC1_MONKEY_SEE_MONKEY_DOOM|ZM_DLC2_PRISON_SIDEQUEST|ZM_DLC1_I_SEE_LIVE_PEOPLE|ZM_DLC1_FACING_THE_DRAGON|ZM_DLC1_POLYARMORY|ZM_DLC1_IM_MY_OWN_BEST_FRIEND|ZM_DLC1_MAD_WITHOUT_POWER|ZM_DLC1_SLIPPERY_WHEN_UNDEAD|ZM_DLC1_SHAFTED|ZM_HAPPY_HOUR|ZM_DLC1_VERTIGONER|ZM_DLC1_HIGHRISE_SIDEQUEST|ZM_YOU_HAVE_NO_POWER_OVER_ME|ZM_FUEL_EFFICIENT|ZM_I_DONT_THINK_THEY_EXIST|ZM_UNDEAD_MANS_PARTY_BUS|ZM_STANDARD_EQUIPMENT_MAY_VARY|ZM_DANCE_ON_MY_GRAVE|ZM_TRANSIT_SIDEQUEST|ZM_THE_LIGHTS_OF_THEIR_EYES|ZM_DONT_FIRE_UNTIL_YOU_SEE|MP_MISC_3|MP_MISC_5|MP_MISC_4|SP_MISC_10K_SCORE_ALL|MP_MISC_2|MP_MISC_1|SP_BACK_TO_FUTURE|SP_MISC_WEAPONS|SP_STORY_99PERCENT|SP_STORY_CHLOE_LIVES|SP_MISC_ALL_INTEL|SP_STORY_MENENDEZ_CAPTURED|SP_STORY_HARPER_LIVES|SP_STORY_LINK_CIA|SP_STORY_OBAMA_SURVIVES|ZM_DLC3_WHEN_THE_REVOLUTION_COMES|SP_STORY_FARID_DUEL|SP_STORY_HARPER_FACE|SP_STORY_MASON_LIVES|SP_RTS_SOCOTRA|SP_RTS_PAKISTAN|SP_RTS_CARRIER|SP_RTS_DRONE|SP_RTS_AFGHANISTAN|SP_RTS_DOCKSIDE|SP_ONE_CHALLENGE|SP_ALL_CHALLENGES_IN_LEVEL|SP_ALL_CHALLENGES_IN_GAME|SP_VETERAN_FUTURE|SP_VETERAN_PAST|SP_COMPLETE_HAITI|SP_COMPLETE_LA|SP_COMPLETE_BLACKOUT|SP_COMPLETE_YEMEN|SP_COMPLETE_PANAMA|SP_COMPLETE_KARMA|SP_COMPLETE_PAKISTAN|SP_COMPLETE_NICARAGUA|SP_COMPLETE_AFGHANISTAN|SP_COMPLETE_MONSOON|SP_COMPLETE_ANGOLA|ZM_DLC3_FSIRT_AGAINST_THE_WALL|ZM_DLC3_AWAKEN_THE_GAZEBO|ZM_DLC3_MAZED_AND_CONFUSED|ZM_DLC3_BURIED_SIDEQUEST|ZM_DLC3_IM_YOUR_HUCKLEBERRY|ZM_DLC3_ECTOPLASMIC_RESIDUE|ZM_DLC3_DEATH_FROM_BELOW|ZM_DLC3_CANDYGRAM|ZM_DLC3_REVISIONIST_HISTORIAN|ZM_DLC4_TOMB_SIDEQUEST|ZM_DLC4_ALL_YOUR_BASE|ZM_DLC4_PLAYING_WITH_POWER|ZM_DLC4_OVERACHIEVER|ZM_DLC4_NOT_A_GOLD_DIGGER|ZM_DLC4_KUNG_FU_GRIP|ZM_DLC4_IM_ON_A_TANK|ZM_DLC4_SAVING_THE_DAY_ALL_DAY|ZM_DLC4_MASTER_OF_DISGUISE|ZM_DLC4_MASTER_WIZARD|ZM_PRISON_PERK_CHERRY", "|" );
}

init_game_info()
{
    level.gameinfo = spawnstruct();
    level.gameinfo.gametype = getdvar( "g_gametype" );
    level.gameinfo.mapname = getdvar( "mapname" );
}

remove_death_barriers()
{
    v_0 = getentarray( "trigger_hurt", "classname" );
    v_1 = v_0.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
        v_0[v_2].origin = ( 0, 0, 40000 );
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

gamesetting_default( v_0, v_1 )
{
    dvar_default( "gamesetting_" + v_0, v_1 );
}

gamesetting_set( v_0, v_1 )
{
    setdvar( "gamesetting_" + v_0, v_1 );
}

gamesetting_get( v_0 )
{
    return getdvar( "gamesetting_" + v_0 );
}

gamesetting_get_int( v_0 )
{
    return getdvarint( "gamesetting_" + v_0 );
}

gamesetting_get_float( v_0 )
{
    return getdvarfloat( "gamesetting_" + v_0 );
}

gamesetting_get_vector( v_0 )
{
    return getdvarvector( "gamesetting_" + v_0 );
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
    self numpad_init_player();
    self slider_init_player();
    self init_player_vars();
    self stats_player_init();
    self thread anti_endgame_loop();
}

store_host_name()
{
    if ( self ishost() )
        level.gameinfo.hostname = self get_real_name();
}

init_player_vars()
{
    self.godmode = 0;
    self.redboxes = 0;
    self.invisible = 0;
    self.infiniteAmmo = 0;
    self.uav = 0;
    self.norecoil = 0;
    self.nospread = 0;
    self.weaponCycle = 0;
    self.aimbot = spawnstruct();
    self.aimbot.mode = "none";
    self.aimbot.stealth = 0;
    self.aimbot.tag = "j_head";
    self.aimbot.aiming = 1;
    self.aimbot.infov = 0;
    self.aimbot.throughWalls = 0;
    self.pickup = spawnstruct();
    self.pickup.mode = "none";
    self.pickup.entity = undefined;
    self.pickup.distance_to_entity = 150;
    self.movementType = "normal";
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
    self.shootFriendly = 0;
    self.forceField = 0;
    self.lightGuardian = spawnstruct();
    self.lightGuardian.enabled = 0;
    self.lightGuardian.entity = undefined;
    self.fakemodel = spawnstruct();
    self.fakemodel.enabled = 0;
    self.fakemodel.entity = undefined;
    self.savedLocation = ( 0, 0, 0 );
    self.teleportAll = 0;
    self.keyboardType = "global";
    self.antiquit = 0;
    self.spinningmode = 0;
    self.killonspawn = 0;
    self.statfunctioninprogress = 0;
}

player_spawned()
{
    self thread reapply_name();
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

button_repeat_start()
{
    v_0 = 0.15;
    v_1 = strtok( "actionslot 1|actionslot 2|actionslot 3|actionslot 4", "|" );

    for ( v_2 = 0; v_2 < v_1.size; v_2++ )
        self thread button_repeat( v_0, v_1[v_2] );
}

button_repeat( v_0, v_1 )
{
    self endon( "disconnect" );
    self endon( "end_notify_command_repeat" );
    v_2 = "+" + v_1;
    v_3 = "-" + v_1;

    for (;;)
    {
        v_4 = self wait_any( v_3, v_2 );

        if ( v_2 == v_4 )
        {
            self notify( v_1 );

            for (;;)
            {
                v_4 = self wait_any_timeout( v_0, v_3, "death" );

                if ( v_4 == "timeout" )
                {
                    self notify( v_1 );
                    continue;
                }

                break;
            }
        }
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

reapply_name()
{
    if ( isdefined( self.modifiedplayername ) )
    {
        if ( self.modifiedplayername != "" )
            self set_name( self.modifiedplayername );
    }
}

set_name( v_0 )
{
    v_1 = v_0;

    if ( v_1 == "" )
        v_1 = self.realplayername;

    self.modifiedplayername = v_0;
    return self native_call( "name " + self getentitynumber() + " " + v_1 );
}

get_players_list()
{
    v_0 = getentarray( "player", "classname" );
    return v_0;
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

unused_stub( v_0, v_1 )
{

}

config_set( v_0, v_1 )
{
    setdvar( "destiny_" + v_0, v_1 );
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

config_get_vector( v_0 )
{
    return getdvarvector( "destiny_" + v_0 );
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

hud_level_shader( v_0, v_1, v_2, v_3, v_4, v_5, v_6, v_7, v_8, v_9, v_10 )
{
    v_11 = newhudelem();
    v_11.x = v_3;
    v_11.y = v_4;
    v_11.alignx = v_7;
    v_11.aligny = v_8;
    v_11.horzalign = v_5;
    v_11.vertalign = v_6;
    v_11.color = v_9;
    v_11.alpha = v_10;
    v_11 setshader( v_0, v_1, v_2 );
    v_11.archived = 1;
    return v_11;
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

destroy_list_after( v_0, v_1 )
{
    wait( v_1 );

    for ( v_2 = 0; v_2 < v_0.size; v_2++ )
        v_0[v_2] destroy();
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

make_list( v_0, v_1, v_2, v_3, v_4, v_5, v_6 )
{
    v_7 = [];

    if ( isdefined( v_0 ) )
        v_7[v_7.size] = v_0;

    if ( isdefined( v_1 ) )
        v_7[v_7.size] = v_1;

    if ( isdefined( v_2 ) )
        v_7[v_7.size] = v_2;

    if ( isdefined( v_3 ) )
        v_7[v_7.size] = v_3;

    if ( isdefined( v_4 ) )
        v_7[v_7.size] = v_4;

    if ( isdefined( v_5 ) )
        v_7[v_7.size] = v_5;

    if ( isdefined( v_6 ) )
        v_7[v_7.size] = v_6;

    return v_7;
}

set_invulnerable( v_0 )
{
    if ( v_0 )
        self enableinvulnerability();
    else
        self disableinvulnerability();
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

native_call( request )
{
    // A few things can not be done by a script on PS4. The Destiny sprx does them:
    // it reads destiny_req, and puts the number of the request in destiny_ack.
    if ( !isdefined( level.nativeNumber ) )
    {
        level.nativeNumber = 0;
        level.nativeBusy = 0;
    }

    for ( i = 0; i < 40 && level.nativeBusy; i++ )
        wait_frame();

    level.nativeBusy = 1;
    level.nativeNumber++;
    number = "" + level.nativeNumber;
    setdvar( "destiny_ack", "none" );
    setdvar( "destiny_req", number + " " + request );
    done = 0;

    for ( i = 0; i < 20 && !done; i++ )
    {
        wait_frame();

        if ( getdvar( "destiny_ack" ) == number )
            done = 1;
    }

    setdvar( "destiny_req", "none" );
    level.nativeBusy = 0;
    return done;
}

native_missing()
{
    self iprintln( "^1Not done: ^7this needs the Destiny sprx (and to be offline)" );
}

native_keyboard( title, length )
{
    // the PS4's own keyboard, host only
    level.nativeText = undefined;
    self.menu.lockMenu = 1;
    setdvar( "destiny_kb", "wait" );

    if ( !self native_call( "kb " + length + " " + title ) )
    {
        self.menu.lockMenu = 0;
        return false;
    }

    while ( getdvar( "destiny_kb" ) == "wait" )
        wait_frame();

    if ( getdvar( "destiny_kb" ) == "ok" )
        level.nativeText = getdvar( "destiny_text" );

    wait 0.3;
    self.menu.lockMenu = 0;
    return true;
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

kill_player( v_0 )
{
    self damage_player( v_0, 2147483647 );
}

damage_player( v_0, v_1, v_2 )
{
    v_2 = isdefined( v_2 ) ? v_2 : "none";
    v_3 = isdefined( v_2 ) ? "MOD_RIFLE_BULLET" : "MOD_UNKNOWN";
    v_4 = "none";

    if ( self is_teammate( v_0 ) )
    {
        self.pers["teamkills_nostats"] = self.pers["teamkills_nostats"] - 1;
        v_0 finishplayerdamage( self, self, v_1, 0, v_3, v_2, ( 0, 0, 0 ), ( 0, 0, 0 ), v_4, 0, 0 );
        self maps\mp\gametypes\_damagefeedback::updatedamagefeedback();
    }
    else
        v_0 thread [[ level.callbackplayerdamage ]]( self, self, v_1, 0, v_3, v_2, ( 0, 0, 0 ), ( 0, 0, 0 ), v_4, 0, 0 );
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

    self menu_set_theme( theme_by_name( config_get( "menu_theme" ) ) );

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

access_give( v_0 )
{
    v_1 = self has_menu();
    self.pers["v_status"] = v_0.lvl;

    if ( v_1 )
        return;

    if ( self is_spectator() )
        return;

    if ( !self is_playing() )
        return;

    self thread menu_start();
}

access_remove()
{
    self.pers["v_status"] = level.menu.clientStatus.lvl;
    self notify( "destroy_menu" );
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

is_admin()
{
    return self get_status().lvl >= level.menu.adminStatus.lvl;
}

is_cohost()
{
    return self get_status().lvl >= level.menu.cohostStatus.lvl;
}

is_menu_host()
{
    return self get_status().lvl >= level.menu.hostStatus.lvl;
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

list_my_team( v_0, v_1 )
{
    v_2 = get_players_list();
    v_3 = v_2.size;
    v_4 = [];

    for ( v_5 = 0; v_5 < v_3; v_5++ )
    {
        v_6 = v_2[v_5];

        if ( self get_team() == v_6 get_team() )
        {
            if ( !v_6 ishost() && self != v_6 || v_0 && v_6 ishost() || v_1 && self == v_6 )
                v_4[v_4.size] = v_6;
        }
    }

    return v_4;
}

list_enemy_team( v_0 )
{
    v_1 = get_players_list();
    v_2 = v_1.size;
    v_3 = [];

    for ( v_4 = 0; v_4 < v_2; v_4++ )
    {
        v_5 = v_1[v_4];

        if ( self get_team() == v_5 get_enemy_team() )
        {
            if ( !v_5 ishost() && self != v_5 || v_0 && v_5 ishost() )
                v_3[v_3.size] = v_5;
        }
    }

    return v_3;
}

list_everyone( v_0, v_1 )
{
    v_2 = get_players_list();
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

build_menu()
{
    v_0 = "mainmenu";
    self add_category( v_0, "Main Menu", undefined );
    self add_option( v_0, "Main mods Menu", ::open_category, "mainmodsmenu" );
    self add_option( v_0, "Fun Menu", ::open_category, "funmenu" );
    self add_option( v_0, "Weapon Menu", ::open_category, "weaponmenu" );
    self add_option( v_0, "Perk Menu", ::open_category, "perkmenu" );
    self add_option( v_0, "Vision Menu", ::open_category, "visionmenu" );
    self add_option( v_0, "Model Menu", ::open_category, "modelmenu" );
    self add_option( v_0, "Teleport Menu", ::open_category, "teleportmenu" );
    self add_option( v_0, "Theme Menu", ::open_category, "thememenu" );

    if ( self is_admin() )
    {
        self add_option( v_0, "Projectile Menu", ::open_category, "projectilemenu" );
        self add_option( v_0, "Killstreak Menu", ::open_category, "killstreakmenu" );
        self add_option( v_0, "Pickup Menu", ::open_category, "pickupmenu" );
        self add_option( v_0, "Forge Menu", ::open_category, "forgemenu" );
        self add_option( v_0, "Aimbot Menu", ::open_category, "aimbotmenu" );
        self add_option( v_0, "Player Menu", ::open_category, "playermenu" );
    }

    if ( self is_cohost() )
    {
        self add_option( v_0, "Multiple player Menu", ::open_category, "multipleplayermenu" );
        self add_option( v_0, "Lobby Menu", ::open_category, "lobbymenu" );
        self add_option( v_0, "Account Menu", ::open_category, "accountmenu" );
    }

    if ( self is_menu_host() )
        self add_option( v_0, "Host Menu", ::open_category, "hostmenu" );

    v_0 = "mainmodsmenu";
    self add_category( v_0, "Main Mods Menu", "mainmenu" );
    self add_option( v_0, "God mode", ::god_mode, undefined );
    self add_option( v_0, "Infinite ammo", ::infinite_ammo, undefined );
    self add_option( v_0, "Colorboxes", ::colorboxes );
    self add_option( v_0, "Constant UAV", ::constant_uav, undefined );
    self add_option( v_0, "No spread", ::no_spread, undefined );
    self add_option( v_0, "Fov", ::fov_cycle, undefined );
    self add_option( v_0, "Suicide", ::suicide_me, undefined );
    self add_option( v_0, "Chat", ::chat, undefined );
    self add_option( v_0, "Rename", ::rename_me, undefined );

    if ( self is_admin() )
        self add_option( v_0, "Invisibility", ::invisibility, undefined );

    self add_option( v_0, "Movement type Menu", ::open_category, "movementtypemenu" );
    v_0 = "movementtypemenu";
    self add_category( v_0, "Movement type Menu", "mainmodsmenu" );
    self add_option( v_0, "Normal", ::movement_set, "normal" );
    self add_option( v_0, "Advanced noclip", ::movement_set, "anoclip" );
    self add_option( v_0, "Freeze", ::movement_set, "freeze" );
    self add_option( v_0, "Bind advanced noclip", ::noclip_bind );
    v_0 = "funmenu";
    self add_category( v_0, "Fun Menu", "mainmenu" );
    self add_option( v_0, "Third person", ::third_person, undefined );
    self add_option( v_0, "Speed X2", ::speed_x2 );
    self add_option( v_0, "Teleport gun", ::teleport_gun, undefined );
    self add_option( v_0, "Clone me", ::clone_me, undefined );

    if ( self is_cohost() )
    {
        self add_option( v_0, "Friendly fire", ::friendly_fire );
        self add_option( v_0, "Mortar strike", ::mortar_strike, undefined );
        self add_option( v_0, "Force field", ::force_field, undefined );
        self add_option( v_0, "Light guardian", ::light_guardian, undefined );
    }

    self add_option( v_0, "Custom crosshair", ::open_category, "crosshairmenu" );
    v_0 = "crosshairmenu";
    self add_category( v_0, "Crosshair Menu", "funmenu" );
    self add_option( v_0, "Crosshair off", ::crosshair_set, "" );
    self add_option( v_0, "Crosshair +", ::crosshair_set, "+" );
    self add_option( v_0, "Crosshair x", ::crosshair_set, "X" );
    self add_option( v_0, "Crosshair o", ::crosshair_set, "o" );
    self add_option( v_0, "Crosshair <>", ::crosshair_set, "<>" );
    self add_option( v_0, "Crosshair []", ::crosshair_set, "[]" );
    v_0 = "weaponmenu";
    self add_category( v_0, "Weapon Menu", "mainmenu" );
    self add_option( v_0, "Drop weapon", ::weapon_drop );
    self add_option( v_0, "Weapon cycle", ::weapon_cycle );
    self add_option( v_0, "Camo", ::open_category, "camomenu" );
    self add_option( v_0, "Primaries", ::open_category, "pweaponmenu" );
    self add_option( v_0, "Offhands", ::open_category, "oweaponmenu" );
    v_0 = "pweaponmenu";
    self add_category( v_0, "Primaries", "weaponmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.weaponnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.weaponnamelist[v_1], ::weapon_give, level.gamelists.weaponlist[v_1], level.gamelists.weaponnamelist[v_1] );

    v_0 = "camomenu";
    self add_category( v_0, "Camo", "weaponmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.camonamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.camonamelist[v_1], ::camo_set, int( level.gamelists.camolist[v_1] ), level.gamelists.camonamelist[v_1] );

    v_0 = "oweaponmenu";
    self add_category( v_0, "Offhands", "weaponmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.poffhandnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.poffhandnamelist[v_1], ::lethal_give, level.gamelists.poffhandlist[v_1], level.gamelists.poffhandnamelist[v_1] );

    for ( v_1 = 0; v_1 < level.gamelists.soffhandnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.soffhandnamelist[v_1], ::tactical_give, level.gamelists.soffhandlist[v_1], level.gamelists.soffhandnamelist[v_1] );

    v_0 = "perkmenu";
    self add_category( v_0, "Perk Menu", "mainmenu" );
    self add_option( v_0, "Set all perks", ::perks_all, undefined );
    self add_option( v_0, "Unset all perks", ::perks_clear, undefined );

    for ( v_1 = 0; v_1 < level.gamelists.perklist.size; v_1++ )
        self add_option( v_0, level.gamelists.perklist[v_1], ::perk_toggle, level.gamelists.perklist[v_1] );

    v_0 = "visionmenu";
    self add_category( v_0, "Vision Menu", "mainmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.visionnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.visionnamelist[v_1], ::vision_set, level.gamelists.visionlist[v_1], level.gamelists.visionnamelist[v_1] );

    v_0 = "modelmenu";
    self add_category( v_0, "Model Menu", "mainmenu" );
    self add_option( v_0, "Default", ::model_set, "", "Default" );

    for ( v_1 = 0; v_1 < level.gamelists.modelnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.modelnamelist[v_1], ::model_set, level.gamelists.modellist[v_1], level.gamelists.modelnamelist[v_1] );

    v_0 = "teleportmenu";
    self add_category( v_0, "Teleport Menu", "mainmenu" );
    self add_option( v_0, "Save my location", ::location_save );
    self add_option( v_0, "Teleport me to saved loc.", ::teleport_saved );
    self add_option( v_0, "Teleport me to sky", ::teleport_sky );
    self add_option( v_0, "Teleport me to crosshair", ::teleport_crosshair );
    self add_option( v_0, "Teleport me to ...", ::teleport_map );
    self add_option( v_0, "Teleport to skybase", ::teleport_skybase );

    if ( self is_menu_host() )
        self add_option( v_0, "Auto teleport all to saved loc.", ::teleport_all_loop );

    v_0 = "thememenu";
    self add_category( v_0, "Theme Menu", "mainmenu" );
    self add_option( v_0, "Set small theme", ::theme_set_layout, "small" );
    self add_option( v_0, "Set large theme", ::theme_set_layout, "large" );
    self add_option( v_0, "Set right theme", ::theme_set_layout, "right" );
    self add_option( v_0, "Set small2 theme", ::theme_set_layout, "small2" );
    self add_option( v_0, "Sounds", ::theme_toggle_feedback, "snd" );
    self add_option( v_0, "Rumbles", ::theme_toggle_feedback, "rmb" );
    self add_option( v_0, "Blue theme", ::theme_set_color, "blue" );
    self add_option( v_0, "Red theme", ::theme_set_color, "red" );
    self add_option( v_0, "Green theme", ::theme_set_color, "green" );
    self add_option( v_0, "Yellow theme", ::theme_set_color, "yellow" );
    self add_option( v_0, "Move up", ::theme_move, "up" );
    self add_option( v_0, "Move down", ::theme_move, "down" );
    self add_option( v_0, "Move right", ::theme_move, "right" );
    self add_option( v_0, "Move left", ::theme_move, "left" );
    self add_option( v_0, "Remove spawn message", ::theme_toggle_spawn_message );
    v_0 = "projectilemenu";
    self add_category( v_0, "Projectile Menu", "mainmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.projectilenamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.projectilenamelist[v_1], ::projectile_set, level.gamelists.projectilelist[v_1], level.gamelists.projectilenamelist[v_1] );

    self add_option( v_0, "Explosive bullet Menu", ::open_category, "explosivebulletmenu" );
    v_0 = "explosivebulletmenu";
    self add_category( v_0, "Explosive bullet Menu", "projectilemenu" );
    self add_option( v_0, "Explosive bullets", ::projectile_set, "explosivebullet_mp", "explosive bullets" );
    self add_option( v_0, "Strength", ::projectile_option, "strength" );
    self add_option( v_0, "FX", ::projectile_option, "fx" );
    v_0 = "killstreakmenu";
    self add_category( "killstreakmenu", "Killstreak Menu", "mainmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.ksnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.ksnamelist[v_1], ::killstreak_give, level.gamelists.kslist[v_1], level.gamelists.ksnamelist[v_1] );

    v_0 = "pickupmenu";
    self add_category( v_0, "Pickup Menu", "mainmenu" );
    self add_option( v_0, "Pickup mode", ::open_category, "pickupmodemenu" );
    self add_option( v_0, "Distance to object", ::pickup_distance );
    self add_option( v_0, "Delete", ::pickup_delete );
    self add_option( v_0, "Rotate roll+", ::pickup_rotate, ( 10, 0, 0 ) );
    self add_option( v_0, "Rotate roll-", ::pickup_rotate, ( -10, 0, 0 ) );
    self add_option( v_0, "Rotate pitch+", ::pickup_rotate, ( 0, 10, 0 ) );
    self add_option( v_0, "Rotate pitch-", ::pickup_rotate, ( 0, -10, 0 ) );
    self add_option( v_0, "Rotate yaw+", ::pickup_rotate, ( 0, 0, 10 ) );
    self add_option( v_0, "Rotate yaw-", ::pickup_rotate, ( 0, 0, -10 ) );
    v_0 = "pickupmodemenu";
    self add_category( v_0, "Pickup mode", "pickupmenu" );
    self add_option( v_0, "None", ::pickup_set_mode, "none" );
    self add_option( v_0, "By aim", ::pickup_set_mode, "aim" );
    self add_option( v_0, "By nearest player", ::pickup_set_mode, "nearest" );
    v_0 = "forgemenu";
    self add_category( v_0, "Forge Menu", "mainmenu" );
    self add_option( v_0, "Spawn objects", ::open_category, "objectgunmenu" );
    self add_option( v_0, "Spawn skybase", ::skybase_spawn );
    self add_option( v_0, "Delete skybase", ::skybase_delete );
    self add_option( v_0, "Spawn stairway", ::stairway_spawn );
    self add_option( v_0, "Delete stairway", ::stairway_delete );
    v_0 = "objectgunmenu";
    self add_category( v_0, "Spawn objects", "forgemenu" );
    self add_option( v_0, "Object gun", ::object_gun );
    self add_option( v_0, "Object selection", ::open_category, "objectselectionmenu" );
    v_0 = "objectselectionmenu";
    self add_category( v_0, "Spawn objects", "objectgunmenu" );

    for ( v_1 = 0; v_1 < level.objectSpawnList.size; v_1++ )
        self add_option( v_0, level.objectSpawnList[v_1].name, ::object_select, level.objectSpawnList[v_1] );

    v_0 = "aimbotmenu";
    self add_category( v_0, "Aimbot Menu", "mainmenu" );
    self add_option( v_0, "Aim mode", ::open_category, "aimbotmodemenu" );
    self add_option( v_0, "Aim smooth", ::aimbot_toggle_option, "stealth" );
    self add_option( v_0, "Aim with ads", ::aimbot_toggle_option, "aiming" );
    self add_option( v_0, "Aim through walls", ::aimbot_toggle_option, "throughWalls" );
    self add_option( v_0, "Aim in fov", ::aimbot_toggle_option, "inFov" );
    self add_option( v_0, "Aim to ...", ::open_category, "aimbottagmenu" );
    v_0 = "aimbottagmenu";
    self add_category( v_0, "Aim to ...", "aimbotmenu" );

    for ( v_1 = 0; v_1 < level.gamelists.tagnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.taglist[v_1], ::aimbot_set_tag, level.gamelists.taglist[v_1], level.gamelists.tagnamelist[v_1] );

    v_0 = "aimbotmodemenu";
    self add_category( v_0, "Aim mode", "aimbotmenu" );
    self add_option( v_0, "None", ::aimbot_set_mode, "none" );
    self add_option( v_0, "Fair", ::aimbot_set_mode, "fair" );
    self add_option( v_0, "Unfair", ::aimbot_set_mode, "unfair" );
    self add_option( v_0, "Silent", ::aimbot_set_mode, "silent" );
    v_0 = "playermenu";
    self add_category( v_0, "Player Menu", "mainmenu" );
    v_2 = get_players_list();

    for ( v_1 = 0; v_1 < v_2.size; v_1++ )
    {
        v_3 = "pMenu_" + v_1;
        v_4 = v_2[v_1] get_real_name();
        v_5 = v_2[v_1] get_status().prefix;

        if ( self outranks( v_2[v_1] ) )
            self add_option( v_0, v_5 + v_4, ::open_category, v_3, undefined );
        else
            self add_option( v_0, v_5 + v_4, ::open_category, v_3, "^1Cannot access to a " + ( v_2[v_1] get_status().name + " player" ) );

        self add_category( v_3, v_4, "playermenu" );
        self add_option( v_3, "God mode", ::player_god_mode, v_2[v_1] );
        self add_option( v_3, "Infinite ammo", ::player_ammo, v_2[v_1] );
        self add_option( v_3, "Constant UAV", ::player_uav, v_2[v_1] );
        self add_option( v_3, "Invisibility", ::player_invisible, v_2[v_1] );
        self add_option( v_3, "Freeze", ::player_freeze, v_2[v_1] );
        self add_option( v_3, "Give VIP menu", ::player_give_vip, v_2[v_1] );
        self add_option( v_3, "Give Admin menu", ::player_give_admin, v_2[v_1] );

        if ( self is_cohost() )
            self add_option( v_3, "Give CoHost menu", ::player_give_cohost, v_2[v_1] );

        if ( self is_menu_host() )
            self add_option( v_3, "Remove menu access", ::player_remove_access, v_2[v_1] );

        self add_option( v_3, "Suicide", ::player_suicide, v_2[v_1] );
        self add_option( v_3, "Kill", ::player_kill, v_2[v_1] );
        self add_option( v_3, "Explode", ::player_explode, v_2[v_1] );
        self add_option( v_3, "Kick", ::player_kick, v_2[v_1] );
        self add_option( v_3, "Antiquit", ::player_antiquit, v_2[v_1] );
        self add_option( v_3, "Teleport to me", ::player_to_me, v_2[v_1] );
        self add_option( v_3, "Teleport to sky", ::player_to_sky, v_2[v_1] );
        self add_option( v_3, "Teleport to ...", ::player_to_map, v_2[v_1] );
        self add_option( v_3, "Take all", ::player_take_weapons, v_2[v_1] );
        self add_option( v_3, "Spinning mode", ::player_spin, v_2[v_1] );
        self add_option( v_3, "Kill on spawn", ::player_kill_on_spawn, v_2[v_1] );
        self add_option( v_3, "Rename", ::player_rename, v_2[v_1] );
        self add_option( v_3, "Send to prison", ::player_to_prison, v_2[v_1] );

        if ( self is_menu_host() )
        {
            self add_option( v_3, "Lite derank", ::player_lite_derank, v_2[v_1] );
            self add_option( v_3, "Derank", ::player_derank, v_2[v_1] );
            self add_option( v_3, "Rank", ::player_rank, v_2[v_1] );
        }
    }

    v_0 = "multipleplayermenu";
    self add_category( v_0, "Multiple player Menu", "mainmenu" );

    if ( is_team_gametype() )
    {
        if ( is_menu_host() )
            self add_option( v_0, "My team (w/out me)", ::open_category, "mytmwm" );
        else
            self add_option( v_0, "My team (w/out me & host)", ::open_category, "mytmwm" );

        if ( is_menu_host() )
            self add_option( v_0, "My team", ::open_category, "mytm" );
        else
            self add_option( v_0, "My team (w/out host)", ::open_category, "mytm" );

        if ( is_menu_host() )
            self add_option( v_0, "Enemy team", ::open_category, "enemytm" );
        else
            self add_option( v_0, "Enemy team (w/out host)", ::open_category, "enemytm" );
    }

    if ( is_menu_host() )
        self add_option( v_0, "All player", ::open_category, "apm" );
    else
        self add_option( v_0, "All player (w/out host)", ::open_category, "apm" );

    if ( is_menu_host() )
        self add_option( v_0, "All player (w/out me)", ::open_category, "apmwm" );
    else
        self add_option( v_0, "All player (w/out me & host)", ::open_category, "apmwm" );

    v_6 = strtok( "mytmwm|mytm|enemytm|apmwm|apm", "|" );

    if ( is_menu_host() )
        v_7 = strtok( "My team (w/out me)|My team|Enemy team|All player (w/out me)|All player", "|" );
    else
        v_7 = strtok( "My team (w/out me & host)|My team (w/out host)|Enemy team (w/out host)|All player (w/out me & host)|All player (w/out host)", "|" );

    for ( v_1 = 0; v_1 < v_6.size; v_1++ )
    {
        v_0 = v_6[v_1];
        v_8 = self is_menu_host();

        if ( v_0 == "mytmwm" )
            v_9 = list_my_team( 0, 0 );
        else if ( v_0 == "mytm" )
            v_9 = list_my_team( v_8, 1 );
        else if ( v_0 == "enemytm" )
            v_9 = list_enemy_team( v_8 );
        else if ( v_0 == "apmwm" )
            v_9 = list_everyone( 0, 0 );
        else
            v_9 = list_everyone( v_8, 1 );

        self add_category( v_0, v_7[v_1], "multipleplayermenu" );
        self add_option( v_0, "God mode ON", ::group_god_mode, v_9, 1 );
        self add_option( v_0, "God mode OFF", ::group_god_mode, v_9, 0 );
        self add_option( v_0, "Infinite ammo ON", ::group_ammo, v_9, 1 );
        self add_option( v_0, "Infinite ammo OFF", ::group_ammo, v_9, 0 );
        self add_option( v_0, "Constant UAV ON", ::group_uav, v_9, 1 );
        self add_option( v_0, "Constant UAV OFF", ::group_uav, v_9, 0 );
        self add_option( v_0, "Rename", ::group_rename, v_9 );
        self add_option( v_0, "Freeze ON", ::group_freeze, v_9, 1 );
        self add_option( v_0, "Freeze OFF", ::group_freeze, v_9, 0 );
        self add_option( v_0, "Antiquit ON", ::group_antiquit, v_9, 1 );
        self add_option( v_0, "Antiquit OFF", ::group_antiquit, v_9, 0 );
        self add_option( v_0, "Suicide", ::group_suicide, v_9 );
        self add_option( v_0, "Kill", ::group_kill, v_9 );
        self add_option( v_0, "Kick", ::group_kick, v_9 );
        self add_option( v_0, "Teleport to sky", ::group_to_sky, v_9 );
        self add_option( v_0, "Teleport to me", ::group_to_me, v_9 );
        self add_option( v_0, "Teleport to ...", ::group_to_map, v_9 );
        self add_option( v_0, "Take all", ::group_take_weapons, v_9 );

        if ( self is_menu_host() )
        {
            self add_option( v_0, "Lite derank", ::group_lite_derank, v_9 );
            self add_option( v_0, "Derank", ::group_derank, v_9 );
            self add_option( v_0, "Rank", ::group_rank, v_9 );
        }
    }

    v_0 = "lobbymenu";
    self add_category( v_0, "Lobby Menu", "mainmenu" );
    self add_option( v_0, "Super jump", ::lobby_super_jump );
    self add_option( v_0, "Super speed", ::lobby_super_speed );
    self add_option( v_0, "No fall damage", ::lobby_no_fall_damage );
    self add_option( v_0, "Remove death barriers", ::lobby_remove_barriers );
    self add_option( v_0, "Firerain", ::lobby_firerain );
    self add_option( v_0, "Earthquake", ::lobby_earthquake );
    self add_option( v_0, "Timescale", ::lobby_timescale );
    self add_option( v_0, "Fast restart", ::lobby_restart, 0 );
    self add_option( v_0, "Scrollbar", ::lobby_scrollbar );
    self add_option( v_0, "DoHeart", ::lobby_doheart );
    self add_option( v_0, "DoHeart text", ::lobby_doheart_text );
    self add_option( v_0, "Lock lobby", ::lobby_password );
    self add_option( v_0, "Unlimited game", ::lobby_unlimited_game );
    self add_option( v_0, "Force hear all", ::lobby_everyone_hears );

    if ( self is_menu_host() )
        self add_option( v_0, "End game", ::lobby_end_game );

    self add_option( v_0, "Console command", ::console_command );
    self add_option( v_0, "Server command", ::server_command );
    self add_option( v_0, "Lobby message", ::lobby_message_prompt );
    self add_option( v_0, "Map Menu", ::open_category, "mapmenu" );
    self add_option( v_0, "Gametype Menu", ::open_category, "gametypemenu" );
    self add_option( v_0, "Bot Menu", ::open_category, "botmenu" );
    v_0 = "mapmenu";
    self add_category( v_0, "Map Menu", "lobbymenu" );

    for ( v_1 = 0; v_1 < level.gamelists.mapnamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.mapnamelist[v_1], ::lobby_change_map, level.gamelists.maplist[v_1] );

    v_0 = "gametypemenu";
    self add_category( v_0, "Gametype Menu", "lobbymenu" );

    for ( v_1 = 0; v_1 < level.gamelists.gametypenamelist.size; v_1++ )
        self add_option( v_0, level.gamelists.gametypenamelist[v_1], ::lobby_change_gametype, level.gamelists.gametypelist[v_1] );

    v_0 = "botmenu";
    self add_category( v_0, "Bot Menu", "lobbymenu" );
    self add_option( v_0, "Spawn 1 bot", ::bots_add, 1 );
    self add_option( v_0, "Spawn 3 bots", ::bots_add, 3 );
    self add_option( v_0, "Kick bots", ::bots_kick );
    v_0 = "accountmenu";
    self add_category( v_0, "Account Menu", "mainmenu" );
    self add_option( v_0, "Clan tag", ::clantag_set );
    self add_option( v_0, "Level max", ::stat_max_level );
    self add_option( v_0, "Level 1", ::stat_level_one );
    self add_option( v_0, "Prestige max", ::stat_max_prestige );
    self add_option( v_0, "Prestige", ::stat_prestige );
    self add_option( v_0, "Kills", ::stat_kills );
    self add_option( v_0, "Deaths", ::stat_deaths );
    self add_option( v_0, "Killstreak", ::stat_killstreak );
    self add_option( v_0, "Deathstreak", ::stat_deathstreak );
    self add_option( v_0, "Wins", ::stat_wins );
    self add_option( v_0, "Losses", ::stat_losses );
    self add_option( v_0, "Ties", ::stat_ties );
    self add_option( v_0, "Winstreak", ::stat_winstreak );
    self add_option( v_0, "Headshots", ::stat_headshots );
    self add_option( v_0, "Hits", ::stat_hits );
    self add_option( v_0, "Misses", ::stat_misses );
    self add_option( v_0, "Assists", ::stat_assists );
    self add_option( v_0, "Score", ::stat_score );
    self add_option( v_0, "Time played", ::stat_time_played );
    self add_option( v_0, "Unlock tokens", ::stat_unlock_tokens );
    self add_option( v_0, "Unlock challenges", ::challenges_unlock, 1 );
    self add_option( v_0, "Lock challenges", ::challenges_lock, 1 );
    self add_option( v_0, "Unlock all trophies", ::trophies_unlock );
    v_0 = "hostmenu";
    self add_category( v_0, "Host Menu", "mainmenu" );
    self add_option( v_0, "Keyboard type", ::toggle_keyboard );
    self add_option( v_0, "Debug Menu", ::open_category, "debugmenu" );
    v_0 = "debugmenu";
    self add_category( v_0, "Debug Menu", "hostmenu" );
    self add_option( v_0, "Get global text", ::debug_get_text, "global" );
    self add_option( v_0, "Get local text", ::debug_get_text, "local" );
    self add_option( v_0, "Get pos", ::debug_get_pos );
    self add_option( v_0, "Get valuesel", ::debug_get_value );
    self add_option( v_0, "Get keyval", ::debug_get_number );
    self add_option( v_0, "Set large theme", ::menu_set_theme, theme_large() );
    self add_option( v_0, "Set small theme", ::menu_set_theme, theme_small() );
    self add_option( v_0, "Set right theme", ::menu_set_theme, theme_right() );
    self add_option( v_0, "Current weapon name", ::debug_weapon_name );
    self add_option( v_0, "show entities", ::debug_entities );
    self add_option( v_0, "myorigin", ::debug_origin );
    self add_option( v_0, "weapon attach", ::debug_attach );
    self add_option( v_0, "debug__field_info", ::debug_field_info );
    self add_option( v_0, "unlock all", ::challenges_unlock, 1 );
    self add_option( v_0, "lock all", ::challenges_lock, 1 );
    self add_option( v_0, "print menu", ::debug_print_menu );
    self add_option( v_0, "spawned objects", ::debug_objects );
    self add_option( v_0, "sliding message", ::sliding_message, "Destiny", "by Enstone" );
}

debug_attach()
{
    self list_attachments();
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

ask_text( v_0, v_1, v_2, v_3 )
{
    if ( v_0 == "local" && self ishost() )
    {
        if ( self native_keyboard( v_1, v_3 ) )
            return level.nativeText;
    }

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

numpad_init_level()
{
    v_0 = [];
    v_0 = strtok( "0|1|2|3|4|5|6|7|8|9", "|" );
    level.keyvalue = spawnstruct();
    level.keyvalue.chars = v_0;
    level.keyvalue.maxX = 10;
    v_1 = "";

    for ( v_2 = 0; v_2 < level.keyvalue.maxX; v_2++ )
    {
        if ( v_2 == level.keyvalue.maxX - 1 )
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

numpad_cleanup()
{
    self endon( "global_keyboard_value_finished" );
    self wait_any( "death", "disconnect" );
    self numpad_erase();
    self.menu.lockMenu = 0;
}

numpad_draw( v_0 )
{
    self.keyvalue.huds.keyBack = self hud_shader( "white", 280, 100, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    self.keyvalue.huds.keyBack.sort = 198.0;
    self.keyvalue.huds.keys = self hud_text( level.keyvalue.str, "smallfixed", 1.0, 0.0, 15.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyvalue.huds.keys.sort = 200.0;
    v_1 = -80.0;
    v_2 = 15.0;
    v_3 = 18;
    v_4 = 18;
    self.keyvalue.huds.keySelect = self hud_shader( "white", int( 16 ), int( 16 ), v_1, v_2, "center", "middle", "center", "middle", ( 0, 0, 1 ), 1 );
    self.keyvalue.huds.keySelect.sort = 199.0;
    v_5 = "Keyboard : " + ( v_0 + "\n^7[{+stance}] to remove a char   [{+gostand}] to enter a char   [{+usereload}] to validate" );
    self.keyvalue.huds.keyInfo = self hud_text( v_5, "default", 1.0, 0.0, -38.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyvalue.huds.keyInfo.sort = 200.0;
    self.keyvalue.huds.keyText = self hud_text( "", "default", 1.0, 0.0, -10.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.keyvalue.huds.keyText.sort = 200.0;
}

numpad_erase()
{
    self.keyvalue.huds.keyBack destroy();
    self.keyvalue.huds.keyBack = undefined;
    self.keyvalue.huds.keys destroy();
    self.keyvalue.huds.keys = undefined;
    self.keyvalue.huds.keySelect destroy();
    self.keyvalue.huds.keySelect = undefined;
    self.keyvalue.huds.keyInfo destroy();
    self.keyvalue.huds.keyInfo = undefined;
    self.keyvalue.huds.keyText destroy();
    self.keyvalue.huds.keyText = undefined;
}

ask_number( v_0, v_1, v_2, v_3 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.menu.lockMenu = 1;
    v_4 = self menu_suspend();
    self thread numpad_cleanup();
    self numpad_draw( v_0 );
    v_5 = 0;
    v_6 = "" + v_3;
    set_text( self.keyvalue.huds.keyText, v_6 );
    v_7 = -80.0;
    v_8 = 15.0;
    v_9 = 18;
    v_10 = 18;

    for (;;)
    {
        v_11 = self wait_any( "+actionslot 3", "+actionslot 4", "+gostand", "+stance", "+usereload" );

        if ( v_11 == "+actionslot 3" )
        {
            v_5--;

            if ( v_5 < 0 )
                v_5 = level.keyvalue.maxX - 1;

            self.keyvalue.huds.keySelect.x = v_7 + v_5 * v_9;
            self numpad_on_move();
            continue;
        }

        if ( v_11 == "+actionslot 4" )
        {
            v_5++;

            if ( v_5 > level.keyvalue.maxX - 1 )
                v_5 = 0;

            self.keyvalue.huds.keySelect.x = v_7 + v_5 * v_9;
            self numpad_on_move();
            continue;
        }

        if ( v_11 == "+usereload" )
        {
            v_12 = int( v_6 );

            if ( v_12 > v_2 )
                self iprintln( "Value should be less than ^1" + v_2 );
            else if ( v_12 < v_1 )
                self iprintln( "Value should be more than ^1" + v_1 );
            else
            {
                self numpad_erase();
                self numpad_on_confirm();
                self notify( "global_keyboard_value_finished" );
                self menu_resume( v_4 );
                self.menu.lockMenu = 0;
                return v_12;
            }
        }
        else
        {
            if ( v_11 == "+gostand" )
            {
                if ( v_6.size <= 15 )
                {
                    v_6 = v_6 + level.keyvalue.chars[v_5];
                    set_text( self.keyvalue.huds.keyText, v_6 );
                }
                else
                    self iprintln( "Max chars ^1entered" );

                continue;
            }

            if ( v_11 == "+stance" )
            {
                v_13 = v_6.size;

                if ( v_13 > 0 )
                {
                    v_6 = getsubstr( v_6, 0, v_13 - 1 );
                    set_text( self.keyvalue.huds.keyText, v_6 );
                    continue;
                }

                self numpad_erase();
                self numpad_on_cancel();
                self notify( "global_keyboard_value_finished" );
                self menu_resume( v_4 );
                self.menu.lockMenu = 0;
                return undefined;
            }
        }
    }
}

numpad_on_cancel()
{

}

numpad_on_confirm()
{

}

numpad_on_move()
{

}

slider_init_level()
{
    level.valueselector = spawnstruct();
}

slider_init_player()
{
    self.valueselector = spawnstruct();
    self.valueselector.huds = spawnstruct();
}

slider_cleanup()
{
    self endon( "select_value_finished" );
    self wait_any( "death", "disconnect" );
    self slider_erase();
    self.menu.lockMenu = 0;
}

slider_draw( v_0, v_1, v_2, v_3 )
{
    self.valueselector.huds.valBack = self hud_shader( "white", 300, 70, 0.0, 0.0, "center", "middle", "center", "middle", ( 0, 0, 0 ), 0.9 );
    self.valueselector.huds.valBack.sort = 198.0;
    v_4 = "Value selector : " + ( v_0 + "\n^7[{+actionslot 3}]/[{+actionslot 4}] to select value  -  [{+usereload}] to validate" );
    self.valueselector.huds.valInfo = self hud_text( v_4, "default", 1.0, 0.0, -25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.valueselector.huds.valInfo.sort = 200.0;
    v_5 = 280;
    self.valueselector.huds.mainBar = self hud_shader( "white", v_5, 1, 0.0, 5.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1 );
    self.valueselector.huds.mainBar.sort = 200.0;
    v_6 = v_3;
    v_7 = v_6 - v_1;
    v_7 = v_7 / ( v_2 - v_1 );
    v_7 = v_7 * v_5;
    v_7 = v_7 - v_5 / 2;
    self.valueselector.huds.indexBar = self hud_shader( "white", 1, 20, v_7, 5.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1 );
    self.valueselector.huds.indexBar.sort = 200.0;
    self.valueselector.huds.curValElem = self hud_text( "[ " + ( v_6 + " ]" ), "default", 1.0, 0.0, 25.0, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    self.valueselector.huds.curValElem.sort = 200.0;
}

slider_erase()
{
    self.valueselector.huds.valBack destroy();
    self.valueselector.huds.valBack = undefined;
    self.valueselector.huds.valInfo destroy();
    self.valueselector.huds.valInfo = undefined;
    self.valueselector.huds.mainBar destroy();
    self.valueselector.huds.mainBar = undefined;
    self.valueselector.huds.indexBar destroy();
    self.valueselector.huds.indexBar = undefined;
    self.valueselector.huds.curValElem destroy();
    self.valueselector.huds.curValElem = undefined;
}

ask_slider( v_0, v_1, v_2, v_3, v_4 )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.menu.lockMenu = 1;
    v_5 = self menu_suspend();
    self thread slider_cleanup();
    self slider_draw( v_0, v_1, v_2, v_3 );
    v_6 = 280;
    v_7 = v_3;

    for (;;)
    {
        v_8 = self wait_any( "+actionslot 3", "+actionslot 4", "+usereload", "+stance" );

        if ( v_8 == "+actionslot 4" )
        {
            v_7 = v_7 + v_4;

            if ( v_7 > v_2 )
                v_7 = v_2;

            v_9 = v_7 - v_1;
            v_9 = v_9 / ( v_2 - v_1 );
            v_9 = v_9 * v_6;
            v_9 = v_9 - v_6 / 2;
            self.valueselector.huds.indexBar moveovertime( 0.05 );
            self.valueselector.huds.indexBar.x = v_9;
            set_text( self.valueselector.huds.curValElem, "[ " + ( v_7 + " ]" ) );
            self slider_on_move();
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
            self.valueselector.huds.indexBar moveovertime( 0.05 );
            self.valueselector.huds.indexBar.x = v_9;
            set_text( self.valueselector.huds.curValElem, "[ " + ( v_7 + " ]" ) );
            self slider_on_move();
            continue;
        }

        if ( v_8 == "+usereload" )
        {
            self slider_erase();
            self slider_on_confirm();
            self notify( "select_value_finished" );
            self menu_resume( v_5 );
            self.menu.lockMenu = 0;
            return v_7;
        }
        else if ( v_8 == "+stance" )
        {
            self slider_erase();
            self slider_on_cancel();
            self notify( "select_value_finished" );
            self menu_resume( v_5 );
            self.menu.lockMenu = 0;
            return undefined;
        }
    }
}

slider_on_cancel()
{

}

slider_on_confirm()
{

}

slider_on_move()
{

}

theme_move( v_0 )
{
    if ( self.menu.theme.has_move_option )
    {
        v_1 = 10.0;

        if ( v_0 == "up" )
            self.menu.yOffset = self.menu.yOffset - v_1;
        else if ( v_0 == "down" )
            self.menu.yOffset = self.menu.yOffset + v_1;
        else if ( v_0 == "right" )
            self.menu.xOffset = self.menu.xOffset + v_1;
        else if ( v_0 == "left" )
            self.menu.xOffset = self.menu.xOffset - v_1;

        self [[ self.menu.theme.menu__update_position ]]();
        self iprintln( "Menu is at y=^2" + ( self.menu.yOffset + ( " - ^7 x=^2" + self.menu.xOffset ) ) );

        if ( self ishost() )
        {
            config_set( "menu_yoffset", self.menu.yOffset );
            config_set( "menu_xoffset", self.menu.xOffset );
        }
    }
    else
        self iprintln( "^1Not supported^7 for this theme" );
}

theme_by_name( v_0 )
{
    if ( v_0 == "large" )
        return theme_large();
    else if ( v_0 == "right" )
        return theme_right();
    else if ( v_0 == "small2" )
        return theme_small2();
    else
        return theme_small();
}

theme_set_layout( name )
{
    config_set( "menu_theme", name );
    self menu_set_theme( theme_by_name( name ) );
    self iprintln( "Theme set ^2" + name );
}

theme_toggle_feedback( v_0 )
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

theme_set_color( v_0 )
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

    self [[ self.menu.theme.menu__update_color ]]();

    if ( self ishost() )
        config_set( "menu_colorname", v_0 );

    self iprintln( "Theme set to ^" + ( self.menu.color_index + v_0 ) );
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

theme_toggle_spawn_message()
{
    if ( self.menu.showSpawnMessage )
    {
        self.menu.showSpawnMessage = 0;
        self iprintln( "Show spawn message ^1OFF" );
    }
    else
    {
        self.menu.showSpawnMessage = 1;
        self iprintln( "Show spawn message ^2ON" );
    }
}

theme_small2()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = ::theme_small2_register_constants;
    v_0.menu__move_selector = ::theme_small2_move_selector;
    v_0.menu__shift_options = ::theme_small2_shift_options;
    v_0.menu__hud_draw_empty = ::theme_small2_hud_draw_empty;
    v_0.menu__hud_draw_contents = ::theme_small2_hud_draw_contents;
    v_0.menu__hud_destroy_empty = ::theme_small2_hud_destroy_empty;
    v_0.menu__hud_destroy_contents = ::theme_small2_hud_destroy_contents;
    v_0.menu__update_position = ::theme_small2_update_position;
    v_0.menu__update_color = ::theme_small2_update_color;
    v_0.has_move_option = 1;
    return v_0;
}

theme_small2_register_constants()
{
    v_0 = 100;
    v_1 = -200;
    self.menu.constants.FirstBackground_x = v_0;
    self.menu.constants.FirstBackground_y = v_1;
    self.menu.constants.FirstBackground_width = 180;
    self.menu.constants.FirstBackground_height = 58;
    self.menu.constants.FirstBackground_color = ( 0, 0, 0 );
    self.menu.constants.FirstBackground_alpha = 0.6;
    self.menu.constants.FirstBackground_horzalign = "center";
    self.menu.constants.FirstBackground_vertalign = "middle";
    self.menu.constants.FirstBackground_alignx = "left";
    self.menu.constants.FirstBackground_aligny = "top";
    self.menu.constants.SecondBackground_x = self.menu.constants.FirstBackground_x;
    self.menu.constants.SecondBackground_y = self.menu.constants.FirstBackground_y + self.menu.constants.FirstBackground_height;
    self.menu.constants.SecondBackground_width = self.menu.constants.FirstBackground_width;
    self.menu.constants.SecondBackground_height = 20;
    self.menu.constants.SecondBackground_color = ( 0, 0, 0 );
    self.menu.constants.SecondBackground_alpha = 1;
    self.menu.constants.SecondBackground_horzalign = "center";
    self.menu.constants.SecondBackground_vertalign = "middle";
    self.menu.constants.SecondBackground_alignx = "left";
    self.menu.constants.SecondBackground_aligny = "top";
    self.menu.constants.ThirdBackground_x = self.menu.constants.SecondBackground_x;
    self.menu.constants.ThirdBackground_y = self.menu.constants.SecondBackground_y + self.menu.constants.SecondBackground_height;
    self.menu.constants.ThirdBackground_width = self.menu.constants.FirstBackground_width;
    self.menu.constants.ThirdBackground_height = 20;
    self.menu.constants.ThirdBackground_color = ( 0, 0, 0 );
    self.menu.constants.ThirdBackground_alpha = 0.7;
    self.menu.constants.ThirdBackground_horzalign = "center";
    self.menu.constants.ThirdBackground_vertalign = "middle";
    self.menu.constants.ThirdBackground_alignx = "left";
    self.menu.constants.ThirdBackground_aligny = "top";
    self.menu.constants.MainTitle_x = self.menu.constants.FirstBackground_x + self.menu.constants.FirstBackground_width / 2;
    self.menu.constants.MainTitle_y = self.menu.constants.FirstBackground_y + self.menu.constants.FirstBackground_height / 2;
    self.menu.constants.MainTitle_font = "extrabig";
    self.menu.constants.MainTitle_scale = ( 1.1 ) * ( 2.3 );
    self.menu.constants.MainTitle_color = ( 1, 1, 1 );
    self.menu.constants.MainTitle_alpha = 1;
    self.menu.constants.MainTitle_horzalign = "center";
    self.menu.constants.MainTitle_vertalign = "middle";
    self.menu.constants.MainTitle_alignx = "center";
    self.menu.constants.MainTitle_aligny = "middle";
    self.menu.constants.Copyright_x = self.menu.constants.MainTitle_x + 30;
    self.menu.constants.Copyright_y = self.menu.constants.MainTitle_y + 20;
    self.menu.constants.Copyright_font = "default";
    self.menu.constants.Copyright_scale = 1.0;
    self.menu.constants.Copyright_color = ( 1, 1, 1 );
    self.menu.constants.Copyright_alpha = 1;
    self.menu.constants.Copyright_horzalign = "center";
    self.menu.constants.Copyright_vertalign = "middle";
    self.menu.constants.Copyright_alignx = "center";
    self.menu.constants.Copyright_aligny = "middle";
    self.menu.constants.CategoryTitle_x = self.menu.constants.SecondBackground_x + 10;
    self.menu.constants.CategoryTitle_y = self.menu.constants.SecondBackground_y + self.menu.constants.SecondBackground_height / 2;
    self.menu.constants.CategoryTitle_font = "default";
    self.menu.constants.CategoryTitle_scale = 1.4;
    self.menu.constants.CategoryTitle_color = ( 1, 1, 1 );
    self.menu.constants.CategoryTitle_alpha = 1;
    self.menu.constants.CategoryTitle_horzalign = "center";
    self.menu.constants.CategoryTitle_vertalign = "middle";
    self.menu.constants.CategoryTitle_alignx = "left";
    self.menu.constants.CategoryTitle_aligny = "middle";
    self.menu.constants.Option_x = self.menu.constants.ThirdBackground_x + 10;
    self.menu.constants.Option_y = 0 + self.menu.constants.ThirdBackground_y;
    self.menu.constants.Option_font = "default";
    self.menu.constants.Option_scale = 1.2;
    self.menu.constants.Option_yInterval = 14.5;
    self.menu.constants.Option_color = ( 1, 1, 1 );
    self.menu.constants.Option_alpha = 1;
    self.menu.constants.Option_horzalign = "center";
    self.menu.constants.Option_vertalign = "middle";
    self.menu.constants.Option_alignx = "left";
    self.menu.constants.Option_aligny = "top";
    self.menu.constants.SelectShader_x = self.menu.constants.ThirdBackground_x;
    self.menu.constants.SelectShader_y = self.menu.constants.Option_y;
    self.menu.constants.SelectShader_width = self.menu.constants.ThirdBackground_width;
    self.menu.constants.SelectShader_height = 14;
    self.menu.constants.SelectShader_yInterval = self.menu.constants.Option_yInterval;
    self.menu.constants.SelectShader_color = ( 0, 0, 0 );
    self.menu.constants.SelectShader_alpha = 0.6;
    self.menu.constants.SelectShader_horzalign = "center";
    self.menu.constants.SelectShader_vertalign = "middle";
    self.menu.constants.SelectShader_alignx = "left";
    self.menu.constants.SelectShader_aligny = "top";
}

theme_small2_move_selector()
{
    self.menu.huds.selectShader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectShader.y = self.menu.constants.SelectShader_yInterval * self.menu.currentSelectedOptionIndex + ( self.menu.constants.SelectShader_y + self.menu.yOffset );
}

theme_small2_shift_options( v_0 )
{
    v_1 = self visible_options();
    v_2 = "";

    for ( v_3 = 0; v_3 < v_1.size; v_3++ )
        v_2 = v_2 + ( v_1[v_3].name + "\n" );

    set_text( self.menu.huds.categoryOption, v_2 );
}

theme_small2_hud_draw_empty( v_0 )
{
    v_0 = 0;
    v_1 = self.menu.animtime.maxopen;
    self.menu.huds.firstBackground = self hud_shader( "white", self.menu.constants.FirstBackground_width, self.menu.constants.FirstBackground_height, self.menu.constants.FirstBackground_x + self.menu.xOffset, self.menu.constants.FirstBackground_y + self.menu.yOffset, self.menu.constants.FirstBackground_horzalign, self.menu.constants.FirstBackground_vertalign, self.menu.constants.FirstBackground_alignx, self.menu.constants.FirstBackground_aligny, self.menu.color, self.menu.constants.FirstBackground_alpha );
    self.menu.huds.firstBackground.sort = 198;
    self.menu.huds.secondBackground = self hud_shader( "white", self.menu.constants.SecondBackground_width, self.menu.constants.SecondBackground_height, self.menu.constants.SecondBackground_x + self.menu.xOffset, self.menu.constants.SecondBackground_y + self.menu.yOffset, self.menu.constants.SecondBackground_horzalign, self.menu.constants.SecondBackground_vertalign, self.menu.constants.SecondBackground_alignx, self.menu.constants.SecondBackground_aligny, self.menu.constants.SecondBackground_color, self.menu.constants.SecondBackground_alpha );
    self.menu.huds.secondBackground.sort = 199;
    self.menu.huds.mainMenuTitle = self hud_text( level.menu.name, self.menu.constants.MainTitle_font, self.menu.constants.MainTitle_scale, self.menu.constants.MainTitle_x + self.menu.xOffset, self.menu.constants.MainTitle_y + self.menu.yOffset, self.menu.constants.MainTitle_horzalign, self.menu.constants.MainTitle_vertalign, self.menu.constants.MainTitle_alignx, self.menu.constants.MainTitle_aligny, self.menu.constants.MainTitle_color, self.menu.constants.MainTitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.mainMenuTitle.sort = 201;
    self.menu.huds.copyrightText = self hud_text( "by Enstone", self.menu.constants.Copyright_font, self.menu.constants.Copyright_scale, self.menu.constants.Copyright_x + self.menu.xOffset, self.menu.constants.Copyright_y + self.menu.yOffset, self.menu.constants.Copyright_horzalign, self.menu.constants.Copyright_vertalign, self.menu.constants.Copyright_alignx, self.menu.constants.Copyright_aligny, self.menu.constants.Copyright_color, self.menu.constants.Copyright_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.copyrightText.sort = 200;
}

theme_small2_hud_draw_contents( v_0 )
{
    v_0 = 1;
    v_1 = 1.0;
    v_2 = 0.2;
    self.menu.huds.thirdBackground = self hud_shader( "white", self.menu.constants.ThirdBackground_width, self.menu.constants.ThirdBackground_height, self.menu.constants.ThirdBackground_x + self.menu.xOffset, self.menu.constants.ThirdBackground_y + self.menu.yOffset, self.menu.constants.ThirdBackground_horzalign, self.menu.constants.ThirdBackground_vertalign, self.menu.constants.ThirdBackground_alignx, self.menu.constants.ThirdBackground_aligny, self.menu.constants.ThirdBackground_color, self.menu.constants.ThirdBackground_alpha );
    v_3 = int( self visible_options().size * self.menu.constants.SelectShader_yInterval + 0.5 );
    self.menu.huds.thirdBackground scaleovertime( v_1 / 3, self.menu.constants.ThirdBackground_width, v_3 );
    self.menu.huds.thirdBackground.sort = 198.0;
    self.menu.huds.categoryTitle = self hud_text( self category_title(), self.menu.constants.CategoryTitle_font, self.menu.constants.CategoryTitle_scale, self.menu.constants.CategoryTitle_x + self.menu.xOffset, self.menu.constants.CategoryTitle_y + self.menu.yOffset, self.menu.constants.CategoryTitle_horzalign, self.menu.constants.CategoryTitle_vertalign, self.menu.constants.CategoryTitle_alignx, self.menu.constants.CategoryTitle_aligny, self.menu.constants.CategoryTitle_color, v_0 ? 0 : self.menu.constants.CategoryTitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categoryTitle.sort = 200;

    if ( v_0 )
        self.menu.huds.categoryTitle fade_after( v_2, v_1, self.menu.constants.CategoryTitle_alpha );

    v_4 = self visible_options();
    v_5 = "";

    for ( v_6 = 0; v_6 < v_4.size; v_6++ )
        v_5 = v_5 + ( v_4[v_6].name + "\n" );

    self.menu.huds.categoryOption = self hud_text( v_5, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x + self.menu.xOffset, self.menu.constants.Option_y + self.menu.yOffset, self.menu.constants.Option_horzalign, self.menu.constants.Option_vertalign, self.menu.constants.Option_alignx, self.menu.constants.Option_aligny, self.menu.constants.Option_color, v_0 ? 0 : self.menu.constants.Option_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categoryOption.sort = 200;

    if ( v_0 )
        self.menu.huds.categoryOption fade_after( v_2, v_1, self.menu.constants.Option_alpha );

    self.menu.huds.selectShader = self hud_shader( "white", self.menu.constants.SelectShader_width, self.menu.constants.SelectShader_height, self.menu.constants.SelectShader_x + self.menu.xOffset, self.menu.currentSelectedOptionIndex * self.menu.constants.SelectShader_yInterval + ( self.menu.constants.SelectShader_y + self.menu.yOffset ), self.menu.constants.SelectShader_horzalign, self.menu.constants.SelectShader_vertalign, self.menu.constants.SelectShader_alignx, self.menu.constants.SelectShader_aligny, self.menu.color, v_0 ? 0 : self.menu.constants.SelectShader_alpha );
    self.menu.huds.selectShader.sort = 199.0;

    if ( v_0 )
        self.menu.huds.selectShader fade_after( v_2, v_1, self.menu.constants.SelectShader_alpha );
}

theme_small2_hud_destroy_empty( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxopen : 0;
    self.menu.huds.firstBackground destroy_after( v_1 );
    self.menu.huds.firstBackground = undefined;
    self.menu.huds.secondBackground destroy_after( v_1 );
    self.menu.huds.secondBackground = undefined;
    self.menu.huds.mainMenuTitle destroy_after( v_1 );
    self.menu.huds.mainMenuTitle = undefined;
    self.menu.huds.copyrightText destroy_after( v_1 );
    self.menu.huds.copyrightText = undefined;
}

theme_small2_hud_destroy_contents( v_0 )
{
    v_1 = v_0 ? self.menu.animtime.maxclose : 0;

    if ( v_0 )
        self.menu.huds.thirdBackground scaleovertime( v_1, self.menu.constants.ThirdBackground_width, self.menu.constants.ThirdBackground_height );

    self.menu.huds.thirdBackground destroy_after( v_1 );
    self.menu.huds.thirdBackground = undefined;
    self.menu.huds.categoryTitle destroy();
    self.menu.huds.categoryTitle = undefined;
    self.menu.huds.categoryOption destroy();
    self.menu.huds.categoryOption = undefined;
    self.menu.huds.selectShader destroy();
    self.menu.huds.selectShader = undefined;
}

theme_small2_update_color()
{
    self.menu.huds.firstBackground fadeovertime( 0.2 );
    self.menu.huds.firstBackground.color = self.menu.color;
    self.menu.huds.selectShader fadeovertime( 0.2 );
    self.menu.huds.selectShader.color = self.menu.color;
}

theme_small2_update_position()
{
    self.menu.huds.firstBackground moveovertime( 0.2 );
    self.menu.huds.firstBackground.x = self.menu.constants.FirstBackground_x + self.menu.xOffset;
    self.menu.huds.firstBackground.y = self.menu.constants.FirstBackground_y + self.menu.yOffset;
    self.menu.huds.secondBackground moveovertime( 0.2 );
    self.menu.huds.secondBackground.x = self.menu.constants.SecondBackground_x + self.menu.xOffset;
    self.menu.huds.secondBackground.y = self.menu.constants.SecondBackground_y + self.menu.yOffset;
    self.menu.huds.mainMenuTitle moveovertime( 0.2 );
    self.menu.huds.mainMenuTitle.x = self.menu.constants.MainTitle_x + self.menu.xOffset;
    self.menu.huds.mainMenuTitle.y = self.menu.constants.MainTitle_y + self.menu.yOffset;
    self.menu.huds.copyrightText moveovertime( 0.2 );
    self.menu.huds.copyrightText.x = self.menu.constants.Copyright_x + self.menu.xOffset;
    self.menu.huds.copyrightText.y = self.menu.constants.Copyright_y + self.menu.yOffset;
    self.menu.huds.thirdBackground moveovertime( 0.2 );
    self.menu.huds.thirdBackground.x = self.menu.constants.ThirdBackground_x + self.menu.xOffset;
    self.menu.huds.thirdBackground.y = self.menu.constants.ThirdBackground_y + self.menu.yOffset;
    self.menu.huds.categoryTitle moveovertime( 0.2 );
    self.menu.huds.categoryTitle.x = self.menu.constants.CategoryTitle_x + self.menu.xOffset;
    self.menu.huds.categoryTitle.y = self.menu.constants.CategoryTitle_y + self.menu.yOffset;
    self.menu.huds.categoryOption moveovertime( 0.2 );
    self.menu.huds.categoryOption.x = self.menu.constants.Option_x + self.menu.xOffset;
    self.menu.huds.categoryOption.y = self.menu.constants.Option_y + self.menu.yOffset;
    self.menu.huds.selectShader moveovertime( 0.2 );
    self.menu.huds.selectShader.x = self.menu.constants.SelectShader_x + self.menu.xOffset;
    self.menu.huds.selectShader.y = self.menu.constants.SelectShader_y + ( self.menu.constants.SelectShader_yInterval * self.menu.currentSelectedOptionIndex + self.menu.yOffset );
}

theme_small()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = ::theme_small_register_constants;
    v_0.menu__move_selector = ::theme_small_move_selector;
    v_0.menu__shift_options = ::theme_small_shift_options;
    v_0.menu__hud_draw_empty = ::theme_small_hud_draw_empty;
    v_0.menu__hud_draw_contents = ::theme_small_hud_draw_contents;
    v_0.menu__hud_destroy_empty = ::theme_small_hud_destroy_empty;
    v_0.menu__hud_destroy_contents = ::theme_small_hud_destroy_contents;
    v_0.menu__update_position = ::theme_small_update_position;
    v_0.menu__update_color = ::theme_small_update_color;
    v_0.has_move_option = 1;
    return v_0;
}

theme_small_register_constants()
{
    self.menu.constants.MainMenuBackground_y = 0;
    self.menu.constants.MainMenuBackground_x = 0;
    self.menu.constants.MainMenuBackground_width = 180;
    self.menu.constants.MainMenuBackground_height = 260;
    self.menu.constants.MainMenuBackground_color = ( 0, 0, 0 );
    self.menu.constants.MainMenuBackground_alpha = 0.6;
    self.menu.constants.MainMenuBackground_vertalign = "middle";
    self.menu.constants.MainTitle_x = 0;
    self.menu.constants.MainTitle_y = -105;
    self.menu.constants.MainTitle_font = "extrabig";
    self.menu.constants.MainTitle_scale = ( 1.1 ) * ( 2.3 );
    self.menu.constants.MainTitle_color = ( 1, 1, 1 );
    self.menu.constants.MainTitle_alpha = 1;
    self.menu.constants.MainTitle_vertalign = "middle";
    self.menu.constants.UpBackground_x = 0;
    self.menu.constants.UpBackground_y = self.menu.constants.MainTitle_y;
    self.menu.constants.UpBackground_width = self.menu.constants.MainMenuBackground_width;
    self.menu.constants.UpBackground_height = 50;
    self.menu.constants.UpBackground_alpha = 0.6;
    self.menu.constants.UpBackground_vertalign = "middle";
    self.menu.constants.Copyright_x = -1 * ( self.menu.constants.MainMenuBackground_width / 2 ) + 30;
    self.menu.constants.Copyright_y = 120;
    self.menu.constants.Copyright_font = "default";
    self.menu.constants.Copyright_scale = 1.0;
    self.menu.constants.Copyright_color = ( 1, 1, 1 );
    self.menu.constants.Copyright_alpha = 1;
    self.menu.constants.Copyright_vertalign = "middle";
    self.menu.constants.DownBackground_x = 0;
    self.menu.constants.DownBackground_y = self.menu.constants.Copyright_y;
    self.menu.constants.DownBackground_width = self.menu.constants.MainMenuBackground_width;
    self.menu.constants.DownBackground_height = 20;
    self.menu.constants.DownBackground_alpha = 0.6;
    self.menu.constants.DownBackground_vertalign = "middle";
    self.menu.constants.CategoryTitle_x = 0;
    self.menu.constants.CategoryTitle_y = -65;
    self.menu.constants.CategoryTitle_font = "default";
    self.menu.constants.CategoryTitle_scale = 1.2;
    self.menu.constants.CategoryTitle_color = ( 1, 1, 1 );
    self.menu.constants.CategoryTitle_alpha = 1;
    self.menu.constants.CategoryTitle_vertalign = "middle";
    self.menu.constants.Option_x = 0;
    self.menu.constants.Option_y = -45;
    self.menu.constants.Option_font = "default";
    self.menu.constants.Option_scale = 1.0;
    self.menu.constants.Option_yInterval = 16;
    self.menu.constants.Option_color = ( 1, 1, 1 );
    self.menu.constants.Option_alpha = 1;
    self.menu.constants.Option_vertalign = "middle";
    self.menu.constants.SelectShader_x = 0;
    self.menu.constants.SelectShader_y = self.menu.constants.Option_y;
    self.menu.constants.SelectShader_width = self.menu.constants.MainMenuBackground_width;
    self.menu.constants.SelectShader_height = 14;
    self.menu.constants.SelectShader_yInterval = self.menu.constants.Option_yInterval;
    self.menu.constants.SelectShader_alpha = 0.6;
    self.menu.constants.SelectShader_vertalign = "middle";
}

theme_small_move_selector()
{
    self.menu.huds.selectShader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectShader.y = self.menu.constants.SelectShader_yInterval * self.menu.currentSelectedOptionIndex + ( self.menu.constants.SelectShader_y + self.menu.yOffset );
}

theme_small_shift_options( v_0 )
{
    v_1 = self.menu.huds.categoryOptions.size;
    v_2 = self visible_options();

    if ( v_0 )
    {
        self.menu.huds.categoryOptions[v_1 - 1] destroy();

        for ( v_3 = v_1 - 1; v_3 > 0; v_3-- )
        {
            self.menu.huds.categoryOptions[v_3] = self.menu.huds.categoryOptions[v_3 - 1];
            self.menu.huds.categoryOptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryOptions[v_3].y = self.menu.constants.Option_yInterval * v_3 + ( self.menu.constants.Option_y + self.menu.yOffset );
        }

        v_3 = 0;
        self.menu.huds.categoryOptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x + self.menu.xOffset, self.menu.constants.Option_yInterval * v_3 + ( self.menu.constants.Option_y + self.menu.yOffset ), "center", self.menu.constants.Option_vertalign, "center", "middle", self.menu.constants.Option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryOptions[v_3].sort = 200;
        self.menu.huds.categoryOptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryOptions[v_3].alpha = self.menu.constants.Option_alpha;
    }
    else
    {
        self.menu.huds.categoryOptions[0] destroy();

        for ( v_3 = 0; v_3 < v_1 - 1; v_3++ )
        {
            self.menu.huds.categoryOptions[v_3] = self.menu.huds.categoryOptions[v_3 + 1];
            self.menu.huds.categoryOptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryOptions[v_3].y = self.menu.constants.Option_yInterval * v_3 + ( self.menu.constants.Option_y + self.menu.yOffset );
        }

        v_3 = v_1 - 1;
        self.menu.huds.categoryOptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x + self.menu.xOffset, self.menu.constants.Option_yInterval * v_3 + ( self.menu.constants.Option_y + self.menu.yOffset ), "center", self.menu.constants.Option_vertalign, "center", "middle", self.menu.constants.Option_color, 0, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryOptions[v_3].sort = 200;
        self.menu.huds.categoryOptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryOptions[v_3].alpha = self.menu.constants.Option_alpha;
    }
}

theme_small_hud_draw_empty( v_0 )
{
    v_0 = 1;
    v_1 = self.menu.animtime.maxopen;
    self.menu.huds.mainMenuTitle = self hud_text( level.menu.name, self.menu.constants.MainTitle_font, self.menu.constants.MainTitle_scale, self.menu.constants.MainTitle_x + self.menu.xOffset, self.menu.yOffset, "center", self.menu.constants.MainTitle_vertalign, "center", "middle", self.menu.constants.MainTitle_color, self.menu.constants.MainTitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.mainMenuTitle moveovertime( v_1 );
    self.menu.huds.mainMenuTitle.y = self.menu.constants.MainTitle_y + self.menu.yOffset;
    self.menu.huds.mainMenuTitle.sort = 201;
    self.menu.huds.upBackground = self hud_shader( "white", self.menu.constants.UpBackground_width, self.menu.constants.UpBackground_height, self.menu.constants.UpBackground_x + self.menu.xOffset, self.menu.yOffset, "center", self.menu.constants.UpBackground_vertalign, "center", "middle", self.menu.color, self.menu.constants.UpBackground_alpha );
    self.menu.huds.upBackground moveovertime( v_1 );
    self.menu.huds.upBackground.y = self.menu.constants.UpBackground_y + self.menu.yOffset;
    self.menu.huds.upBackground.sort = 199;
    self.menu.huds.downBackground = self hud_shader( "white", self.menu.constants.DownBackground_width, self.menu.constants.DownBackground_height, self.menu.constants.DownBackground_x + self.menu.xOffset, self.menu.yOffset, "center", self.menu.constants.DownBackground_vertalign, "center", "middle", self.menu.color, self.menu.constants.DownBackground_alpha );
    self.menu.huds.downBackground moveovertime( v_1 );
    self.menu.huds.downBackground.y = self.menu.constants.DownBackground_y + self.menu.yOffset;
    self.menu.huds.downBackground.sort = 199;
    self.menu.huds.copyrightText = self hud_text( "by Enstone", self.menu.constants.Copyright_font, self.menu.constants.Copyright_scale, self.menu.constants.Copyright_x + self.menu.xOffset, self.menu.yOffset, "center", self.menu.constants.Copyright_vertalign, "center", "middle", self.menu.constants.Copyright_color, self.menu.constants.Copyright_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.copyrightText moveovertime( v_1 );
    self.menu.huds.copyrightText.y = self.menu.constants.Copyright_y + self.menu.yOffset;
    self.menu.huds.copyrightText.sort = 200;
    self.menu.huds.mainBackground = self hud_shader( "white", self.menu.constants.MainMenuBackground_width, 1, self.menu.constants.MainMenuBackground_x + self.menu.xOffset, self.menu.constants.MainMenuBackground_y + self.menu.yOffset, "center", self.menu.constants.MainMenuBackground_vertalign, "center", "middle", self.menu.constants.MainMenuBackground_color, self.menu.constants.MainMenuBackground_alpha );
    self.menu.huds.mainBackground scaleovertime( v_1, self.menu.constants.MainMenuBackground_width, self.menu.constants.MainMenuBackground_height );
    self.menu.huds.mainBackground.sort = 198;
}

theme_small_hud_draw_contents( v_0 )
{
    v_1 = 0.3;
    v_2 = self.menu.animtime.maxopen / 10 * 9;
    self.menu.huds.categoryTitle = self hud_text( self category_title(), self.menu.constants.CategoryTitle_font, self.menu.constants.CategoryTitle_scale, self.menu.constants.CategoryTitle_x + self.menu.xOffset, self.menu.constants.CategoryTitle_y + self.menu.yOffset, "center", self.menu.constants.CategoryTitle_vertalign, "center", "middle", self.menu.constants.CategoryTitle_color, v_0 ? 0 : self.menu.constants.CategoryTitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categoryTitle.sort = 200;

    if ( v_0 )
        self.menu.huds.categoryTitle fade_after( v_2, v_1, self.menu.constants.CategoryTitle_alpha );

    v_3 = self visible_options();

    for ( v_4 = 0; v_4 < v_3.size; v_4++ )
    {
        v_5 = self.menu.constants.Option_yInterval * v_4 + self.menu.constants.Option_y;
        self.menu.huds.categoryOptions[v_4] = self hud_text( v_3[v_4].name, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x + self.menu.xOffset, v_5 + self.menu.yOffset, "center", self.menu.constants.Option_vertalign, "center", "middle", self.menu.constants.Option_color, v_0 ? 0 : self.menu.constants.Option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryOptions[v_4].sort = 200;

        if ( v_0 )
            self.menu.huds.categoryOptions[v_4] fade_after( v_2, v_1, self.menu.constants.Option_alpha );
    }

    self.menu.huds.selectShader = self hud_shader( "white", self.menu.constants.SelectShader_width, self.menu.constants.SelectShader_height, self.menu.constants.SelectShader_x + self.menu.xOffset, self.menu.currentSelectedOptionIndex * self.menu.constants.SelectShader_yInterval + ( self.menu.constants.SelectShader_y + self.menu.yOffset ), "center", self.menu.constants.SelectShader_vertalign, "center", "middle", self.menu.color, v_0 ? 0 : self.menu.constants.SelectShader_alpha );
    self.menu.huds.selectShader.sort = 199.0;

    if ( v_0 )
        self.menu.huds.selectShader fade_after( v_2, v_1, self.menu.constants.SelectShader_alpha );
}

theme_small_hud_destroy_empty( v_0 )
{
    v_0 = 1;
    v_1 = self.menu.animtime.maxopen;
    self.menu.huds.mainMenuTitle moveovertime( v_1 );
    self.menu.huds.mainMenuTitle.y = self.menu.yOffset;
    self.menu.huds.mainMenuTitle destroy_after( v_1 );
    self.menu.huds.mainMenuTitle = undefined;
    self.menu.huds.upBackground moveovertime( v_1 );
    self.menu.huds.upBackground.y = self.menu.yOffset;
    self.menu.huds.upBackground destroy_after( v_1 );
    self.menu.huds.upBackground = undefined;
    self.menu.huds.downBackground moveovertime( v_1 );
    self.menu.huds.downBackground.y = self.menu.yOffset;
    self.menu.huds.downBackground destroy_after( v_1 );
    self.menu.huds.downBackground = undefined;
    self.menu.huds.copyrightText moveovertime( v_1 );
    self.menu.huds.copyrightText.y = self.menu.yOffset;
    self.menu.huds.copyrightText destroy_after( v_1 );
    self.menu.huds.copyrightText = undefined;
    self.menu.huds.mainBackground scaleovertime( v_1, self.menu.constants.MainMenuBackground_width, 1 );
    self.menu.huds.mainBackground destroy_after( v_1 );
    self.menu.huds.mainBackground = undefined;
}

theme_small_hud_destroy_contents( v_0 )
{
    v_0 = 0;
    self.menu.huds.categoryTitle destroy();
    self.menu.huds.categoryTitle = undefined;
    v_1 = self.menu.huds.categoryOptions.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        self.menu.huds.categoryOptions[v_2] destroy();
        self.menu.huds.categoryOptions[v_2] = undefined;
    }

    self.menu.huds.categoryOptions = [];
    self.menu.huds.selectShader destroy();
    self.menu.huds.selectShader = undefined;
}

theme_small_update_color()
{
    self.menu.huds.upBackground fadeovertime( 0.2 );
    self.menu.huds.upBackground.color = self.menu.color;
    self.menu.huds.downBackground fadeovertime( 0.2 );
    self.menu.huds.downBackground.color = self.menu.color;
    self.menu.huds.selectShader fadeovertime( 0.2 );
    self.menu.huds.selectShader.color = self.menu.color;
}

theme_small_update_position()
{
    self.menu.huds.mainMenuTitle moveovertime( 0.2 );
    self.menu.huds.mainMenuTitle.x = self.menu.constants.MainTitle_x + self.menu.xOffset;
    self.menu.huds.mainMenuTitle.y = self.menu.constants.MainTitle_y + self.menu.yOffset;
    self.menu.huds.upBackground moveovertime( 0.2 );
    self.menu.huds.upBackground.x = self.menu.constants.UpBackground_x + self.menu.xOffset;
    self.menu.huds.upBackground.y = self.menu.constants.UpBackground_y + self.menu.yOffset;
    self.menu.huds.downBackground moveovertime( 0.2 );
    self.menu.huds.downBackground.x = self.menu.constants.DownBackground_x + self.menu.xOffset;
    self.menu.huds.downBackground.y = self.menu.constants.DownBackground_y + self.menu.yOffset;
    self.menu.huds.mainBackground moveovertime( 0.2 );
    self.menu.huds.mainBackground.x = self.menu.constants.MainMenuBackground_x + self.menu.xOffset;
    self.menu.huds.mainBackground.y = self.menu.constants.MainMenuBackground_y + self.menu.yOffset;
    self.menu.huds.copyrightText moveovertime( 0.2 );
    self.menu.huds.copyrightText.x = self.menu.constants.Copyright_x + self.menu.xOffset;
    self.menu.huds.copyrightText.y = self.menu.constants.Copyright_y + self.menu.yOffset;
    self.menu.huds.categoryTitle moveovertime( 0.2 );
    self.menu.huds.categoryTitle.x = self.menu.constants.CategoryTitle_x + self.menu.xOffset;
    self.menu.huds.categoryTitle.y = self.menu.constants.CategoryTitle_y + self.menu.yOffset;

    for ( v_0 = 0; v_0 < self.menu.huds.categoryOptions.size; v_0++ )
    {
        v_1 = self.menu.constants.Option_yInterval * v_0 + self.menu.constants.Option_y;
        self.menu.huds.categoryOptions[v_0] moveovertime( 0.2 );
        self.menu.huds.categoryOptions[v_0].x = self.menu.constants.Option_x + self.menu.xOffset;
        self.menu.huds.categoryOptions[v_0].y = v_1 + self.menu.yOffset;
    }

    self.menu.huds.selectShader moveovertime( 0.2 );
    self.menu.huds.selectShader.x = self.menu.constants.SelectShader_x + self.menu.xOffset;
    self.menu.huds.selectShader.y = self.menu.constants.SelectShader_y + ( self.menu.constants.SelectShader_yInterval * self.menu.currentSelectedOptionIndex + self.menu.yOffset );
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
    self.menu.constants.MainMenuBackground_y = 0;
    self.menu.constants.MainMenuBackground_x = 0;
    self.menu.constants.MainMenuBackground_width = 1023;
    self.menu.constants.MainMenuBackground_height = 511;
    self.menu.constants.MainMenuBackground_color = ( 0, 0, 0 );
    self.menu.constants.MainMenuBackground_alpha = 0.6;
    self.menu.constants.MainMenuBackground_vertalign = "middle";
    self.menu.constants.MainTitle_x = 0;
    self.menu.constants.MainTitle_y = 10;
    self.menu.constants.MainTitle_font = "default";
    self.menu.constants.MainTitle_scale = 2.3;
    self.menu.constants.MainTitle_color = ( 1, 1, 1 );
    self.menu.constants.MainTitle_alpha = 1;
    self.menu.constants.MainTitle_vertalign = "top";
    self.menu.constants.Copyright_y = 30;
    self.menu.constants.Copyright_x = 0;
    self.menu.constants.Copyright_font = "default";
    self.menu.constants.Copyright_scale = 1.05;
    self.menu.constants.Copyright_color = ( 1, 1, 1 );
    self.menu.constants.Copyright_alpha = 1;
    self.menu.constants.Copyright_vertalign = "top";
    self.menu.constants.CategoryTitle_x = 0;
    self.menu.constants.CategoryTitle_y = 60.0;
    self.menu.constants.CategoryTitle_font = "extrabig";
    self.menu.constants.CategoryTitle_scale = ( 0.8 ) * ( 2.3 );
    self.menu.constants.CategoryTitle_color = ( 1, 1, 1 );
    self.menu.constants.CategoryTitle_alpha = 1;
    self.menu.constants.CategoryTitle_vertalign = "top";
    self.menu.constants.Option_x = 0.0;
    self.menu.constants.Option_y = 95.0;
    self.menu.constants.Option_font = "default";
    self.menu.constants.Option_scale = 1.2;
    self.menu.constants.Option_scale_big = 1.7;
    self.menu.constants.Option_yInterval = 16;
    self.menu.constants.Option_color = ( 1, 1, 1 );
    self.menu.constants.Option_alpha = 1;
    self.menu.constants.Option_vertalign = "top";
}

theme_large_move_selector()
{
    v_0 = self.menu.huds.categoryOptions.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
    {
        self.menu.huds.categoryOptions[v_1] changefontscaleovertime( self.menu.animtime.maxmoveselect / 2 );
        self.menu.huds.categoryOptions[v_1].fontscale = v_1 == self.menu.currentSelectedOptionIndex ? self.menu.constants.Option_scale_big : self.menu.constants.Option_scale;
        self.menu.huds.categoryOptions[v_1] fadeovertime( self.menu.animtime.maxmoveselect / 2 );
        self.menu.huds.categoryOptions[v_1].color = v_1 == self.menu.currentSelectedOptionIndex ? self.menu.color : self.menu.constants.Option_color;
        self.menu.huds.categoryOptions[v_1].alpha = self.menu.constants.Option_alpha;
        self.menu.huds.categoryOptions[v_1].glowcolor = self.menu.color;
        self.menu.huds.categoryOptions[v_1].glowalpha = v_1 == self.menu.currentSelectedOptionIndex ? 1 : 0;
    }
}

theme_large_shift_options( v_0 )
{
    v_1 = self.menu.huds.categoryOptions.size;
    v_2 = self visible_options();

    if ( v_0 )
    {
        self.menu.huds.categoryOptions[v_1 - 1] destroy();

        for ( v_3 = v_1 - 1; v_3 > 0; v_3-- )
        {
            self.menu.huds.categoryOptions[v_3] = self.menu.huds.categoryOptions[v_3 - 1];
            self.menu.huds.categoryOptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryOptions[v_3].y = self.menu.constants.Option_yInterval * v_3 + self.menu.constants.Option_y;
        }

        v_3 = 0;
        self.menu.huds.categoryOptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x, self.menu.constants.Option_yInterval * v_3 + self.menu.constants.Option_y, "center", self.menu.constants.Option_vertalign, "center", "middle", self.menu.constants.Option_color, self.menu.constants.Option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryOptions[v_3].sort = 200;
        self.menu.huds.categoryOptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryOptions[v_3].alpha = 1;
    }
    else
    {
        self.menu.huds.categoryOptions[0] destroy();

        for ( v_3 = 0; v_3 < v_1 - 1; v_3++ )
        {
            self.menu.huds.categoryOptions[v_3] = self.menu.huds.categoryOptions[v_3 + 1];
            self.menu.huds.categoryOptions[v_3] moveovertime( self.menu.animtime.maxmoveselect / 4 );
            self.menu.huds.categoryOptions[v_3].y = self.menu.constants.Option_yInterval * v_3 + self.menu.constants.Option_y;
        }

        v_3 = v_1 - 1;
        self.menu.huds.categoryOptions[v_3] = self hud_text( v_2[v_3].name, self.menu.constants.Option_font, self.menu.constants.Option_scale, self.menu.constants.Option_x, self.menu.constants.Option_yInterval * v_3 + self.menu.constants.Option_y, "center", self.menu.constants.Option_vertalign, "center", "middle", self.menu.constants.Option_color, self.menu.constants.Option_alpha, ( 0, 0, 0 ), 0 );
        self.menu.huds.categoryOptions[v_3].sort = 200;
        self.menu.huds.categoryOptions[v_3] fadeovertime( self.menu.animtime.maxmoveselect / 4 );
        self.menu.huds.categoryOptions[v_3].alpha = 1;
    }
}

theme_large_hud_draw_empty( v_0 )
{
    self.menu.huds.mainMenuTitle = self hud_text( level.menu.name, self.menu.constants.MainTitle_font, self.menu.constants.MainTitle_scale, self.menu.constants.MainTitle_x, self.menu.constants.MainTitle_y, "center", self.menu.constants.MainTitle_vertalign, "center", "middle", self.menu.constants.MainTitle_color, self.menu.constants.MainTitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.mainMenuTitle.sort = 200;
    self.menu.huds.mainBackground = self hud_shader( "white", self.menu.constants.MainMenuBackground_width, self.menu.constants.MainMenuBackground_height, self.menu.constants.MainMenuBackground_x, self.menu.constants.MainMenuBackground_y, "center", self.menu.constants.MainMenuBackground_vertalign, "center", "middle", self.menu.constants.MainMenuBackground_color, self.menu.constants.MainMenuBackground_alpha );
    self.menu.huds.mainBackground.sort = 198.0;
    self.menu.huds.copyrightText = self hud_text( "^3by Enstone", self.menu.constants.Copyright_font, self.menu.constants.Copyright_scale, self.menu.constants.Copyright_x, self.menu.constants.Copyright_y, "center", self.menu.constants.Copyright_vertalign, "center", "middle", self.menu.constants.Copyright_color, self.menu.constants.Copyright_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.copyrightText.sort = 200;
}

theme_large_hud_draw_contents( v_0 )
{
    self.menu.huds.categoryTitle = self hud_text( self category_title(), self.menu.constants.CategoryTitle_font, self.menu.constants.CategoryTitle_scale, self.menu.constants.CategoryTitle_x, self.menu.constants.CategoryTitle_y, "center", self.menu.constants.CategoryTitle_vertalign, "center", "middle", self.menu.constants.CategoryTitle_color, self.menu.constants.CategoryTitle_alpha, ( 0, 0, 0 ), 0 );
    self.menu.huds.categoryTitle.sort = 200;
    v_1 = self visible_options();

    for ( v_2 = 0; v_2 < v_1.size; v_2++ )
    {
        v_3 = self.menu.constants.Option_yInterval * v_2 + self.menu.constants.Option_y;
        self.menu.huds.categoryOptions[v_2] = self hud_text( v_1[v_2].name, self.menu.constants.Option_font, v_2 == self.menu.currentSelectedOptionIndex ? self.menu.constants.Option_scale_big : self.menu.constants.Option_scale, self.menu.constants.Option_x, v_3, "center", self.menu.constants.Option_vertalign, "center", "middle", v_2 == self.menu.currentSelectedOptionIndex ? self.menu.color : self.menu.constants.Option_color, self.menu.constants.Option_alpha, self.menu.color, v_2 == self.menu.currentSelectedOptionIndex ? 1 : 0 );
        self.menu.huds.categoryOptions[v_2].sort = 200;
    }
}

theme_large_hud_destroy_empty( v_0 )
{
    self.menu.huds.mainMenuTitle destroy();
    self.menu.huds.mainMenuTitle = undefined;
    self.menu.huds.mainBackground destroy();
    self.menu.huds.mainBackground = undefined;
    self.menu.huds.copyrightText destroy();
    self.menu.huds.copyrightText = undefined;
}

theme_large_hud_destroy_contents( v_0 )
{
    self.menu.huds.categoryTitle destroy();
    self.menu.huds.categoryTitle = undefined;
    v_1 = self.menu.huds.categoryOptions.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        self.menu.huds.categoryOptions[v_2] destroy();
        self.menu.huds.categoryOptions[v_2] = undefined;
    }

    self.menu.huds.categoryOptions = [];
}

theme_large_update_color()
{

}

theme_large_update_position()
{

}

theme_right()
{
    v_0 = spawnstruct();
    v_0.menu__register_constants = ::theme_right_register_constants;
    v_0.menu__move_selector = ::theme_right_move_selector;
    v_0.menu__shift_options = ::theme_right_shift_options;
    v_0.menu__hud_draw_empty = ::theme_right_hud_draw_empty;
    v_0.menu__hud_draw_contents = ::theme_right_hud_draw_contents;
    v_0.menu__hud_destroy_empty = ::theme_right_hud_destroy_empty;
    v_0.menu__hud_destroy_contents = ::theme_right_hud_destroy_contents;
    v_0.menu__update_position = ::theme_right_update_position;
    v_0.menu__update_color = ::theme_right_update_color;
    v_0.has_move_option = 0;
    return v_0;
}

theme_right_register_constants()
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

theme_right_move_selector()
{
    self.menu.huds.selectShader moveovertime( self.menu.animtime.maxmoveselect );
    self.menu.huds.selectShader.y = self.menu.constants.SelectShader_yInterval * self.menu.currentSelectedOptionIndex + self.menu.constants.SelectShader_y;
}

theme_right_shift_options( v_0 )
{
    v_1 = self visible_options();
    v_2 = "";

    for ( v_3 = 0; v_3 < v_1.size; v_3++ )
        v_2 = v_2 + ( v_1[v_3].name + "\n" );

    set_text( self.menu.huds.categoryOption, v_2 );
}

theme_right_hud_draw_empty( v_0 )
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

theme_right_hud_draw_contents( v_0 )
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

theme_right_hud_destroy_empty( v_0 )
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

theme_right_hud_destroy_contents( v_0 )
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

theme_right_update_color()
{
    self.menu.huds.selectShader fadeovertime( 0.2 );
    self.menu.huds.selectShader.color = self.menu.color;
}

theme_right_update_position()
{

}

location_cleanup( v_0 )
{
    self endon( "confirm_location" );
    v_1 = self wait_any( "death", "disconnect", "cancel_location" );
    self endlocationselection();

    if ( v_1 == "cancel_location" )
        self menu_resume( v_0 );
}

ask_location( v_0 )
{
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "cancel_location" );
    v_1 = self menu_suspend();
    self beginlocationselection( "map_mortar_selector", 650 );
    self thread location_cleanup( v_1 );
    self waittill( "confirm_location", v_2, v_3 );
    self endlocationselection();
    self menu_resume( v_1 );
    v_4 = ( 0, 0, 800 );
    v_4 = v_4 + v_2;
    v_5 = ( 0, 0, -20000 );
    v_5 = v_5 + v_2;
    v_6 = bullettrace( v_4, v_5, 0, self );
    return v_6["position"];
}

lobby_super_jump()
{
    v_0 = gamesetting_get_float( "jumpheight" );
    v_1 = self ask_slider( "Select a jump height", 0, 780, v_0, 39 );

    if ( isdefined( v_1 ) )
    {
        setdvar( "jump_height", v_1 );
        gamesetting_set( "jumpheight", v_1 );
        self iprintln( "Set jump height to " + v_1 );
    }
    else
        self iprintln( "Set jump height ^1cancelled" );
}

lobby_super_speed()
{
    v_0 = gamesetting_get_int( "g_speed" );
    v_1 = self ask_slider( "Select a move speed", 0, 500, v_0, 10 );

    if ( isdefined( v_1 ) )
    {
        setdvar( "g_speed", v_1 );
        gamesetting_set( "g_speed", v_1 );
        self iprintln( "Set speed to " + v_1 );
    }
    else
        self iprintln( "Set speed ^1cancelled" );
}

lobby_no_fall_damage()
{
    if ( gamesetting_get_int( "g_nofalldamage" ) )
    {
        gamesetting_set( "g_nofalldamage", 0 );
        self iprintln( "No fall damage ^1OFF" );
    }
    else
    {
        gamesetting_set( "g_nofalldamage", 1 );
        no_fall_damage_install();
        self iprintln( "No fall damage ^2ON" );
    }
}

no_fall_damage_install()
{
    // every hit goes through this callback first, so a fall can be ignored
    if ( isdefined( level.fallDamageCallback ) )
        return;

    level.fallDamageCallback = level.callbackplayerdamage;
    level.callbackplayerdamage = ::no_fall_damage_callback;
}

no_fall_damage_callback( inflictor, attacker, damage, flags, mod, weapon, point, dir, hitloc, offset, bone )
{
    if ( mod == "MOD_FALLING" && gamesetting_get_int( "g_nofalldamage" ) )
        return;

    self [[ level.fallDamageCallback ]]( inflictor, attacker, damage, flags, mod, weapon, point, dir, hitloc, offset, bone );
}

no_fall_damage_restore()
{
    // left on in the match before this one
    wait 1;

    if ( gamesetting_get_int( "g_nofalldamage" ) )
        no_fall_damage_install();
}

lobby_remove_barriers()
{
    remove_death_barriers();
    self iprintln( "Death barriers ^2removed" );
}

lobby_firerain()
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
            magicbullet( level.firerain.projectile, v_0, v_1 );
            wait 0.2;
        }
    }
}

lobby_timescale()
{
    v_0 = level.timescale;
    v_1 = self ask_slider( "Select timescale", 0.3, 1.6, v_0, 0.1 );

    if ( isdefined( v_1 ) )
    {
        setslowmotion( v_0, v_1, 1.0 );
        level.timescale = v_1;
        self iprintln( "Timescale ^2" + v_1 );
    }
}

lobby_restart( v_0 )
{
    bots_kick();
    map_restart( v_0 );
}

lobby_scrollbar()
{
    if ( level.scrollbar.enabled )
    {
        level.scrollbar.enabled = 0;
        level notify( "end_scrollbar" );

        if ( isdefined( level.scrollbar.hudelemtext ) )
        {
            level.scrollbar.hudelemtext destroy();
            level.scrollbar.hudelemtext = undefined;
        }

        if ( isdefined( level.scrollbar.hudelemshader ) )
        {
            level.scrollbar.hudelemshader destroy();
            level.scrollbar.hudelemshader = undefined;
        }

        self iprintln( "Scrollbar ^1OFF" );
    }
    else
    {
        level.scrollbar.enabled = 1;
        self iprintln( "Scrollbar ^2ON" );
        level endon( "end_scrollbar" );
        level.scrollbar.hudelemshader = hud_level_shader( "white", 999, 24, 0, 5, "center", "bottom", "center", "middle", ( 0, 0, 0 ), 0.8 );

        for (;;)
        {
            level.scrollbar.text = "Menu made by ^1Enstone^7, hosted by ^1" + ( level.gameinfo.hostname + " ^7- Controls:[{+gostand}] to validate, [{+stance}] to cancel, [{+actionslot 1}]/[{+actionslot 2}] to navigate - Visit www.youtube.com/^1Enstone" );
            level.scrollbar.hudelemtext = hud_level_text( level.scrollbar.text, "default", 1.5, 1256, 2.0, "left", "bottom", "left", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
            level.scrollbar.hudelemtext moveovertime( 15 );
            level.scrollbar.hudelemtext.x = -1552;
            wait 15.0;

            if ( isdefined( level.scrollbar.hudelemtext ) )
            {
                level.scrollbar.hudelemtext destroy();
                level.scrollbar.hudelemtext = undefined;
            }
        }
    }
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

lobby_unlimited_game()
{
    if ( level.unlimitedGame )
    {
        setgametypesetting( "timelimit", level.savedLimits.timelimit );
        setgametypesetting( "scorelimit", level.savedLimits.scorelimit );
        setgametypesetting( "playernumlives", level.savedLimits.playernumlives );
        level.unlimitedGame = 0;
        self iprintln( "Unlimited game ^1OFF" );
    }
    else
    {
        level.savedLimits = spawnstruct();
        level.savedLimits.timelimit = getgametypesetting( "timelimit" );
        level.savedLimits.scorelimit = getgametypesetting( "scorelimit" );
        level.savedLimits.playernumlives = getgametypesetting( "playernumlives" );
        setgametypesetting( "timelimit", 0 );
        setgametypesetting( "scorelimit", 0 );
        setgametypesetting( "playernumlives", 0 );
        level.unlimitedGame = 1;
        self iprintln( "Unlimited game ^2ON" );
    }
}

lobby_end_game()
{
    self notify( "menuresponse", "", "endround" );
}

console_command()
{
    v_0 = self ask_text( self.keyboardType, "Enter your cmd text", "", 40 );

    if ( isdefined( v_0 ) )
    {
        if ( self native_call( "cmd " + v_0 ) )
            self iprintln( "console cmd= " + v_0 );
        else
            self native_missing();
    }
}

server_command()
{
    v_0 = self ask_text( self.keyboardType, "Enter your servercmd text", "", 40 );

    if ( isdefined( v_0 ) )
    {
        if ( self native_call( "srv " + v_0 ) )
            self iprintln( "server cmd= " + v_0 );
        else
            self native_missing();
    }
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

lobby_change_map( v_0 )
{
    bots_kick();
    map( v_0 );
}

lobby_change_gametype( v_0 )
{
    bots_kick();
    setdvar( "g_gametype", v_0 );
    setdvar( "ui_gametype", v_0 );
    map( getdvar( "mapname" ) );
}

lobby_earthquake()
{
    earthquake( 0.6, 10, self.origin, 100000 );
    self iprintln( "Earthquake ^2started" );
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

lobby_everyone_hears()
{
    if ( !level.force_ehearse )
    {
        level.voip.everyoneHearsEveryone = 1;
        setmatchtalkflag( "EveryoneHearsEveryone", level.voip.everyoneHearsEveryone );
        level.force_ehearse = 1;
        self iprintln( "Force 'Everyone hears everyone' ^2enabled" );
    }
    else
    {
        level.voip.everyoneHearsEveryone = getgametypesetting( "voipEveryoneHearsEveryone" );
        setmatchtalkflag( "EveryoneHearsEveryone", level.voip.everyoneHearsEveryone );
        level.force_ehearse = 0;
        self iprintln( "Force 'Everyone hears everyone' ^1disabled" );
    }
}

kick_everyone()
{
    v_0 = get_players_list();
    v_1 = v_0.size;

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( !v_0[v_2] ishost() )
            kick( v_0[v_2] getentitynumber() );
    }
}

toggle_ranked()
{
    // only Enstone's PS3 plugin could switch this
    self iprintln( "Cannot switch to ranked" );
}

bot_spawn()
{
    v_0 = addtestclient();

    if ( isdefined( v_0 ) )
    {
        wait 0.2;
        v_0.pers["isBot"] = 1;
        self debug_log( "spawning it" );

        while ( !isdefined( v_0.pers["team"] ) )
            wait 0.05;

        v_0 notify( "menuresponse", game["menu_team"], "autoassign" );
        wait 0.5;
        self debug_log( "joined team" );
        v_1 = "class_smg";
        v_0 notify( "menuresponse", "changeclass", v_1 );
        v_0 waittill( "spawned_player" );
        self iprintln( "Bot ^2spawned" );
    }
    else
        self iprintln( "^1Couldn't spawn bots" );

    return v_0;
}

bots_add( v_0 )
{
    v_1 = get_players_list();

    if ( 18 - v_1.size < v_0 )
    {
        self iprintln( "Not enough free spots for ^1" + ( v_0 + " bots" ) );
        return;
    }

    for ( v_2 = 0; v_2 < v_0; v_2++ )
        self thread bot_spawn();
}

bots_kick()
{
    v_0 = get_players_list();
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

toggle_dvar( v_0 )
{
    v_1 = getdvarint( v_0 );

    if ( v_1 )
        self iprintln( v_0 + " set to ^1OFF" );
    else
        self iprintln( v_0 + " set to ^2ON" );

    setdvar( v_0, !v_1 );
}

toggle_keyboard()
{
    if ( self.keyboardType == "global" )
    {
        self iprintln( "Keyboard set to host mode" );
        self.keyboardType = "local";
    }
    else
    {
        self iprintln( "Keyboard set to client mode" );
        self.keyboardType = "global";
    }
}

projectile_set( v_0, v_1 )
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
                magicbullet( v_0, v_2, v_3, self );
            }
        }
        else
        {
            for (;;)
            {
                self waittill( "weapon_fired" );
                v_4 = self aim_position();
                self radiusdamage( v_4, self.explosivebullets.strength, 200.0, 20.0, self );

                if ( self.explosivebullets.fx )
                    playfx( level.fxlist.smallexplosion, v_4 );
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
        v_2 = self ask_slider( "Select explosive bullet strength", 0.0, 400.0, v_1, 20.0 );

        if ( isdefined( v_2 ) )
        {
            self.explosivebullets.strength = v_2;
            self iprintln( "Explosive bullets set strength to ^2" + v_2 );
        }
    }
}

perks_all()
{
    v_0 = level.gamelists.perklist.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
        self setperk( level.gamelists.perklist[v_1] );

    self iprintln( "All perks ^2set" );
}

perk_toggle( v_0 )
{
    if ( self hasperk( v_0 ) )
    {
        self unsetperk( v_0 );
        self iprintln( v_0 + " ^1unset" );
    }
    else
    {
        self setperk( v_0 );
        self iprintln( v_0 + " ^2set" );
    }
}

perks_clear()
{
    self clearperks();
    self iprintln( "All perks ^1unset" );
}

aimbot_set_mode( v_0 )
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
        self aimbot_loop();
}

aimbot_valid_target( v_0 )
{
    if ( self == v_0 )
        return false;

    if ( self is_teammate( v_0 ) )
        return false;

    if ( v_0 is_spectator() )
        return false;

    if ( v_0.godmode )
        return false;

    if ( !v_0 is_playing() )
        return false;

    if ( self.aimbot.infov )
    {
        v_1 = vectortoangles( v_0 gettagorigin( self.aimbot.tag ) - self geteye() );
        v_2 = self getplayerangles();
        v_1 = normalize_angles( v_1 );
        v_3 = normalize_angles( v_1 - v_2 );
        v_4 = abs( v_3[1] );
        v_5 = self.fov / 2;
        v_5 = v_5 * ( 6 / ( 5 ) );

        if ( v_4 > v_5 )
            return false;
    }

    if ( !self.aimbot.throughWalls )
    {
        if ( !bullettracepassed( self geteye(), v_0 gettagorigin( "j_head" ), 0, self ) )
            return false;
    }

    return true;
}

aimbot_loop()
{
    self endon( "end_aimbot" );
    self endon( "disconnect" );

    for (;;)
    {
        wait 0.075;
        self notify( "aimbot_new_target" );
        v_0 = undefined;
        v_1 = get_players_list();
        v_2 = v_1.size;

        for ( v_3 = 0; v_3 < v_2; v_3++ )
        {
            v_4 = v_1[v_3];

            if ( self aimbot_valid_target( v_4 ) )
            {
                if ( isdefined( v_0 ) )
                {
                    if ( closer( self.origin, v_4.origin, v_0.origin ) )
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
    v_0 thread [[ level.callbackplayerdamage ]]( self, self, 2147483647, 0, v_1, self getcurrentweapon(), ( 0, 0, 0 ), ( 0, 0, 0 ), v_2, 0, 0 );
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

aimbot_set_tag( v_0, v_1 )
{
    self.aimbot.tag = v_0;
    self iprintln( "Aim to ^2" + v_0 );
}

aimbot_toggle_option( v_0 )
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
        if ( self.aimbot.throughWalls )
        {
            self.aimbot.throughWalls = 0;
            self iprintln( "Aimbot working through walls ^1OFF" );
        }
        else
        {
            self.aimbot.throughWalls = 1;
            self iprintln( "Aimbot working through walls ^2ON" );
        }
    }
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

camo_set( v_0, v_1 )
{
    v_2 = self getcurrentweapon();

    if ( v_2 != "none" )
    {
        self takeweapon( v_2 );
        self giveweapon( v_2, 0, self calcweaponoptions( v_0, 0, 0, 0, 0 ) );

        if ( isdefined( v_1 ) )
            self iprintln( v_1 + " ^2given" );
    }
    else
        self iprintln( "No weapon ^1held" );
}

weapon_drop()
{
    v_0 = self getcurrentweapon();

    if ( v_0 != "none" )
    {
        self dropitem( v_0 );
        self iprintln( v_0 + " ^2dropped" );
    }
    else
        self iprintln( "No weapon to ^1drop" );
}

weapon_cycle()
{
    if ( self.weaponCycle )
    {
        self.weaponCycle = 0;
        self notify( "end_weaponcycle" );
        self iprintln( "Weapon cycle ^1OFF" );
    }
    else
    {
        self iprintln( "Weapon cycle ^2ON" );
        self.weaponCycle = 1;
        self endon( "disconnect" );
        self endon( "end_weaponcycle" );

        for (;;)
        {
            self waittill( "+gostand" );

            if ( !self.menu.isInMenu )
            {
                v_0 = randomintrange( 0, level.gamelists.weaponcyclelist.size );
                v_1 = level.gamelists.weaponcyclelist[v_0];
                self weapon_give( v_1, v_1 );
            }
        }
    }
}

teleport_gun()
{
    self notify( "end_teleportgun" );
    self weapon_give( level.teleportGun );
    self iprintln( "Teleport gun ^2given" );
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "end_teleportgun" );

    for (;;)
    {
        self waittill( "weapon_fired", v_0 );

        if ( v_0 == level.teleportGun )
        {
            v_1 = self aim_position();
            self move_to( v_1 );
            self iprintln( "^2Teleported" );
            continue;
        }

        wait 2.0;
    }
}

mortar_strike()
{
    v_0 = get_players_list();
    v_1 = v_0.size;
    v_2 = 0;

    for ( v_3 = 0; v_3 < v_1; v_3++ )
    {
        if ( !self is_teammate( v_0[v_3] ) && !v_0[v_3] is_spectator() && ( v_0[v_3] is_playing() && v_0[v_3] != self ) )
        {
            v_4 = v_0[v_3].origin;
            v_5 = v_4 + ( 0, 0, 2000.0 );
            magicbullet( level.mortarWeapon, v_5, v_4, self );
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

clone_me()
{
    self cloneplayer( 0 );
    self iprintln( "^2Cloned" );
}

list_attachments()
{
    v_0 = self getattachsize();
    v_1 = [];

    for ( v_2 = 0; v_2 < v_0; v_2++ )
    {
        v_1[v_2] = [];
        v_1[v_2]["tag"] = self getattachtagname( v_2 );
        v_1[v_2]["model"] = self getattachmodelname( v_2 );
        self iprintln( v_1[v_2]["tag"] + ( " - " + v_1[v_2]["model"] ) );
    }

    return v_1;
}

crosshair_set( v_0 )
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

speed_x2()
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

friendly_fire()
{
    if ( self.shootFriendly )
    {
        self notify( "end_shootfriendly" );
        self.shootFriendly = 0;
        self iprintln( "Shoot friendly player ^1OFF" );
    }
    else
    {
        self iprintln( "Shoot friendly player ^2ON" );
        self.shootFriendly = 1;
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
                        self damage_player( v_1, int( self.maxhealth / 2 ), v_0 );
                }
            }
        }
    }
}

force_field()
{
    if ( self.forceField )
    {
        self notify( "end_forcefield" );
        self.forceField = 0;
        self iprintln( "Force field ^1OFF" );
    }
    else
    {
        self iprintln( "Force field ^2ON" );
        self.forceField = 1;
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
    if ( self.lightGuardian.enabled )
    {
        self notify( "end_lightguardian" );
        self.lightGuardian.entity delete();
        self.lightGuardian.enabled = 0;
        self iprintln( "Light guardian ^1OFF" );
    }
    else
    {
        self iprintln( "Light guardian ^2ON" );
        self.lightGuardian.enabled = 1;
        v_0 = 0;
        v_1 = 45;
        v_2 = 100;
        v_3 = self.origin + ( cos( v_0 ) * v_1, sin( v_0 ) * v_1, v_2 );
        self.lightGuardian.entity = spawn( "script_model", v_3 );
        self.lightGuardian.entity setmodel( "tag_origin" );
        playfxontag( level.fxlist.flares_warbird, self.lightGuardian.entity, "tag_origin" );
        self endon( "disconnect" );
        self endon( "end_lightguardian" );

        for (;;)
        {
            v_4 = get_players_list();

            for ( v_5 = 0; v_5 < v_4.size; v_5++ )
            {
                if ( !self is_teammate( v_4[v_5] ) && !v_4[v_5] is_spectator() && ( v_4[v_5] is_playing() && v_4[v_5] != self ) )
                {
                    v_6 = v_4[v_5] gettagorigin( "j_head" );
                    v_7 = bullettrace( self.lightGuardian.entity.origin, v_6, 1, self );

                    if ( isdefined( v_7["entity"] ) && v_7["entity"] == v_4[v_5] || distance( v_7["position"], v_6 ) < 0.1 )
                    {
                        v_8 = 0.6;
                        self.lightGuardian.entity moveto( v_6, v_8 );
                        wait( v_8 );
                        self kill_player( v_4[v_5] );
                        v_9 = self.origin + ( cos( v_0 ) * v_1, sin( v_0 ) * v_1, v_2 );
                        self.lightGuardian.entity moveto( v_9, v_8 );
                        wait( v_8 );
                        break;
                    }
                }
            }

            if ( v_0 >= 360 )
                v_0 = 0;

            self.lightGuardian.entity.origin = self.origin + ( cos( v_0 ) * v_1, sin( v_0 ) * v_1, v_2 );
            v_0 = v_0 + 10;
            wait 0.02;
        }
    }
}

god_mode()
{
    if ( self.godmode )
    {
        self notify( "end_godmode" );
        self set_invulnerable( 0 );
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
            self set_invulnerable( 1 );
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
    self wait_any( "end_redboxes", "disconnect", "death" );
    colorboxes_erase();
    self.redboxes = 0;
}

colorboxes()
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
}

suicide_me()
{
    self suicide();
    self iprintln( "^2Killed" );
}

invisibility()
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
    if ( self.infiniteAmmo )
    {
        self notify( "end_infiniteammo" );
        self.infiniteAmmo = 0;
        self iprintln( "Infinite ammo ^1OFF" );
    }
    else
    {
        self.infiniteAmmo = 1;
        self iprintln( "Infinite ammo ^2ON" );
        self endon( "disconnect" );
        self endon( "end_infiniteammo" );

        for (;;)
        {
            v_0 = self getcurrentweapon();

            if ( v_0 != "none" )
            {
                self givemaxammo( v_0 );
                self setweaponammoclip( v_0, 100 );
            }

            v_0 = self getcurrentoffhand();

            if ( v_0 != "none" )
            {
                self givemaxammo( v_0 );
                self setweaponammoclip( v_0, 100 );
            }

            wait 0.05;
        }
    }
}

constant_uav()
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

no_spread()
{
    if ( self.nospread )
    {
        self notify( "end_nospread" );
        self resetspreadoverride();
        self iprintln( "No spread ^1OFF" );
        self.nospread = 0;
    }
    else
    {
        self iprintln( "No spread ^2ON" );
        self.nospread = 1;
        self endon( "disconnect" );
        self endon( "end_nospread" );

        for (;;)
        {
            self setspreadoverride( 0 );
            self waittill( "spawned_player" );
        }
    }
}

movement_set( v_0 )
{
    if ( self.movementType == v_0 )
    {
        self iprintln( "Movement type " + ( v_0 + " is already ^2ON" ) );
        return;
    }

    if ( self.movementType == "normal" )
    {

    }
    else if ( self.movementType == "anoclip" )
        self noclip_stop();
    else if ( self.movementType == "freeze" )
        self freezecontrols( 0 );

    self.movementType = v_0;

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

rename_me()
{
    v_0 = self ask_text( self.keyboardType, "Rename", "", 31 );

    if ( isdefined( v_0 ) )
    {
        if ( self set_name( v_0 ) )
            self iprintln( "Renamed to " + v_0 );
        else
            self native_missing();
    }
    else
        self iprintln( "Rename ^1cancelled" );
}

chat()
{
    v_0 = self ask_text( self.keyboardType, "Chat", "", 50 );

    if ( isdefined( v_0 ) )
    {
        v_1 = self get_real_name();
        v_1 = "[^2" + ( v_1 + "^7]" );
        iprintln( v_1 + v_0 );
    }
    else
        self iprintln( "Chat ^1cancelled" );
}

fov_cycle()
{
    if ( self.fov == 65 )
        self.fov = 90;
    else if ( self.fov == 90 )
        self.fov = 120;
    else
        self.fov = 65;

    self iprintln( "Fov set to ^2" + self.fov );
    self setclientfov( self.fov );
    self notify( "set_fov" );
    self endon( "set_fov" );
    self waittill( "spawned_player" );
    self.fov = 65;
}

noclip_bind()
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

            if ( self.movementType != "anoclip" )
            {
                self thread movement_set( "anoclip" );
                continue;
            }

            self thread movement_set( "normal" );
        }
    }
}

vision_set( v_0, v_1 )
{
    self setvisionsetforplayer( v_0, 1.0 );
    self useservervisionset( 1 );

    if ( isdefined( v_1 ) )
        self iprintln( "Vision set to ^2" + v_1 );
}

model_set( v_0, v_1 )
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
        self thread model_cleanup();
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

unused_angles()
{
    v_0 = self getplayerangles()[1];
}

model_cleanup()
{
    self endon( "end_model" );
    self wait_any( "death", "disconnect" );
    self.fakemodel.enabled = 0;
    self.fakemodel.entity delete();
    self.fakemodel.entity = undefined;
}

location_save()
{
    self.savedLocation = self.origin;
    self iprintln( "Location ^2saved" );
}

teleport_saved()
{
    self move_to( self.savedLocation );
    self iprintln( "Teleported to ^2saved location" );
}

teleport_sky()
{
    self move_to( self.origin + ( 0.0, 0.0, 30000.0 ) );
    self iprintln( "Teleported to ^2sky" );
}

teleport_crosshair()
{
    v_0 = self aim_position();
    self move_to( v_0 );
    self iprintln( "Teleported to ^2crosshair" );
}

teleport_all_loop()
{
    if ( self.teleportAll )
    {
        self notify( "end_teleportall" );
        self.teleportAll = 0;
        self iprintln( "Auto teleport all to saved loc ^1OFF" );
    }
    else
    {
        self.teleportAll = 1;
        self iprintln( "Auto teleport all to saved loc ^2ON" );
        self endon( "disconnect" );
        self endon( "end_teleportall" );

        for (;;)
        {
            v_0 = get_players_list();
            v_1 = v_0.size;

            for ( v_2 = 0; v_2 < v_1; v_2++ )
            {
                if ( !v_0[v_2] ishost() )
                {
                    if ( v_0[v_2] is_playing() )
                        v_0[v_2] move_to( self.savedLocation );
                }
            }

            wait 1.0;
        }
    }
}

teleport_map()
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

teleport_skybase()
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
    return entity_set_origin( v_0 );
}

pickup_set_mode( v_0 )
{
    if ( self.pickup.mode == v_0 )
    {
        self iprintln( "Pickup mode already set ^1" + v_0 );
        return;
    }

    self notify( "end_pickupmode" );
    self iprintln( "Pickup mode set to ^2" + v_0 );
    self.pickup.mode = v_0;
    self pickup_release();

    if ( v_0 != "none" )
    {
        self iprintln( "Press [{+smoke}] to pickup objects" );
        self pickup_loop();
    }
}

pickup_release()
{
    if ( isdefined( self.pickup.entity ) )
    {
        if ( isplayer( self.pickup.entity ) )
            self.pickup.entity freezecontrols( 0 );

        self iprintln( self.pickup.entity entity_label() + " dropped" );
        self.pickup.entity = undefined;
    }
}

pickup_loop()
{
    self endon( "disconnect" );
    self endon( "end_pickupmode" );
    self thread pickup_hold();

    for (;;)
    {
        self waittill( "+smoke" );

        if ( isdefined( self.pickup.entity ) )
        {
            self pickup_release();
            continue;
        }

        if ( self.pickup.mode == "aim" )
            self.pickup.entity = self aim_entity();
        else
            self.pickup.entity = self nearest_player();

        if ( isdefined( self.pickup.entity ) )
            self iprintln( self.pickup.entity entity_label() + " picked up" );
    }
}

entity_label()
{
    if ( isplayer( self ) )
        return self get_real_name();
    else
    {
        v_0 = self getentitynumber();

        if ( isdefined( v_0 ) )
            return "entity_" + v_0;
        else
            return "entity";
    }
}

pickup_hold()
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

nearest_player()
{
    v_0 = get_players_list();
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

            if ( closer( self.origin, v_0[v_2].origin, v_1.origin ) )
                v_1 = v_0[v_2];
        }
    }

    return v_1;
}

can_pickup( v_0 )
{
    if ( self == v_0 )
        return false;

    if ( v_0 is_spectator() )
        return false;

    if ( v_0.movementType == "anoclip" )
        return false;

    if ( v_0.movementType == "noclip" )
        return false;

    if ( v_0.movementType == "ufo" )
        return false;

    if ( !v_0 is_playing() )
        return false;

    return true;
}

pickup_distance()
{
    v_0 = self ask_slider( "Distance to object", 100, 1000, self.pickup.distance_to_entity, 50 );

    if ( isdefined( v_0 ) )
    {
        self.pickup.distance_to_entity = v_0;
        self iprintln( "Distance set to " + v_0 );
    }
    else
        self iprintln( "Distance edit ^1Cancelled" );
}

pickup_rotate( v_0 )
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

pickup_delete()
{
    if ( isdefined( self.pickup.entity ) )
    {
        v_0 = self.pickup.entity;
        self pickup_release();
        v_0 entity_delete();
        self iprintln( "Entity ^2deleted" );
    }
    else
        self iprintln( "No entity ^1selected" );
}

tell_about( v_0, v_1 )
{
    v_1 = v_0 get_real_name() + ( "^7: " + v_1 );
    self iprintln( v_1 );
}

player_god_mode( v_0 )
{
    if ( v_0.godmode )
        self tell_about( v_0, "God mode ^1OFF" );
    else
        self tell_about( v_0, "God mode ^2ON" );

    v_0 god_mode();
}

player_ammo( v_0 )
{
    if ( v_0.infiniteAmmo )
        self tell_about( v_0, "Infinite ammo ^1OFF" );
    else
        self tell_about( v_0, "Infinite ammo ^2ON" );

    v_0 infinite_ammo();
}

player_uav( v_0 )
{
    if ( v_0.uav )
        self tell_about( v_0, "Constant UAV ^1OFF" );
    else
        self tell_about( v_0, "Constant UAV ^2ON" );

    v_0 constant_uav();
}

player_invisible( v_0 )
{
    if ( v_0.invisible )
        self tell_about( v_0, "Invisibility ^1OFF" );
    else
        self tell_about( v_0, "Invisibility ^2ON" );

    v_0 invisibility();
}

player_freeze( v_0 )
{
    if ( v_0.movementType == "freeze" )
    {
        self tell_about( v_0, "Freeze ^1OFF" );
        v_0 movement_set( "normal" );
    }
    else
    {
        self tell_about( v_0, "Freeze ^2ON" );
        v_0 movement_set( "freeze" );
    }
}

player_give_vip( v_0 )
{
    v_1 = v_0 get_status().name;
    v_2 = v_0 get_real_name();

    if ( v_0 is_vip() )
        self iprintln( v_2 + ( ": is already ^1" + v_1 ) );
    else
    {
        self iprintln( v_2 + ": is now ^2VIP" );
        v_0 access_give( level.menu.vipStatus );
    }
}

player_give_admin( v_0 )
{
    v_1 = v_0 get_status().name;
    v_2 = v_0 get_real_name();

    if ( v_0 is_admin() )
        self iprintln( v_2 + ( ": is already ^1" + v_1 ) );
    else
    {
        self iprintln( v_2 + ": is now ^2Admin" );
        v_0 access_give( level.menu.adminStatus );
    }
}

player_give_cohost( v_0 )
{
    v_1 = v_0 get_status().name;
    v_2 = v_0 get_real_name();

    if ( v_0 is_cohost() )
        self iprintln( v_2 + ( ": is already ^1" + v_1 ) );
    else
    {
        self iprintln( v_2 + ": is now ^2Cohost" );
        v_0 access_give( level.menu.cohostStatus );
    }
}

player_remove_access( v_0 )
{
    v_1 = v_0 get_status().name;
    v_2 = v_0 get_real_name();

    if ( v_0 is_menu_host() )
        self iprintln( v_2 + ( ": must stay ^1" + v_1 ) );
    else
    {
        v_0 access_remove();
        v_0 reset_all_mods();
        self iprintln( v_2 + ": is now ^1Unverified" );
    }
}

reset_all_mods()
{
    if ( self.godmode )
        self thread god_mode();

    if ( self.infiniteAmmo )
        self thread infinite_ammo();

    if ( self.uav )
        self thread constant_uav();

    if ( self.invisible )
        self thread invisibility();

    if ( self.redboxes )
        self thread colorboxes();

    if ( self.nospread )
        self thread no_spread();

    if ( self.bindanoclip )
        self thread noclip_bind();

    self.fov = 65;
    self setclientfov( self.fov );

    if ( self.movementType != "normal" )
        self thread movement_set( "normal" );

    self thread perks_clear();

    if ( self.weaponCycle )
        self thread weapon_cycle();

    if ( self.aimbot.mode != "none" )
        self thread aimbot_set_mode( "none" );

    self vision_set( level.gamelists.visionlist[0] );
    self model_set( "" );

    if ( self.thirdperson )
        self thread third_person();

    if ( self.shootFriendly )
        self thread friendly_fire();

    if ( self.forceField )
        self thread force_field();

    if ( self.lightGuardian.enabled )
        self thread light_guardian();

    if ( self.speedxx )
        self thread speed_x2();

    self thread crosshair_set( "" );
    self takeweapon( level.teleportGun );
    self thread projectile_set( "none" );
    self takeweapon( level.objectGun );

    if ( self.pickup.mode != "none" )
        self thread pickup_set_mode( "none" );
}

player_kick( v_0 )
{
    kick( v_0 getentitynumber() );
    self tell_about( v_0, "^2Kicked" );
}

player_suicide( v_0 )
{
    v_0 suicide();
    self tell_about( v_0, "^2Killed" );
}

player_kill( v_0 )
{
    self kill_player( v_0 );
    self tell_about( v_0, "^2Killed" );
}

player_explode( v_0 )
{
    v_1 = v_0.origin;
    v_2 = v_1 + ( 0, 0, 8 );
    magicbullet( level.mortarWeapon, v_2, v_1, self );
    self tell_about( v_0, "^2Exploded" );
}

player_antiquit( v_0 )
{
    if ( v_0.antiquit )
        self tell_about( v_0, "Antiquit ^1OFF" );
    else
        self tell_about( v_0, "Antiquit ^2ON" );

    v_0 antiquit_toggle();
}

antiquit_toggle()
{
    if ( self.antiquit )
    {
        self notify( "end_antiquit" );
        self.antiquit = 0;
    }
    else
    {
        self.antiquit = 1;
        self endon( "disconnect" );
        self endon( "end_antiquit" );

        for (;;)
        {
            self closeingamemenu();
            wait 0.075;
        }
    }
}

player_to_me( v_0 )
{
    v_0 setorigin( self.origin );
    self tell_about( v_0, "^2Teleported" );
}

player_to_sky( v_0 )
{
    v_0 setorigin( v_0.origin + ( 0, 0, 20000 ) );
    self tell_about( v_0, "^2Teleported" );
}

player_to_map( v_0 )
{
    v_1 = self ask_location();

    if ( isdefined( v_1 ) )
    {
        v_0 setorigin( v_1 );
        self tell_about( v_0, "^2Teleported" );
    }
    else
        self iprintln( "Teleportation ^1cancelled" );
}

player_take_weapons( v_0 )
{
    v_0 takeallweapons();
    self tell_about( v_0, "All weapons ^2taken" );
}

player_spin( v_0 )
{
    if ( v_0.spinningmode )
        self tell_about( v_0, "Spinning mode ^1OFF" );
    else
        self tell_about( v_0, "Spinning mode ^2ON" );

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

player_rename( v_0 )
{
    v_1 = self ask_text( self.keyboardType, "Rename", "", 31 );

    if ( isdefined( v_1 ) )
    {
        if ( v_0 set_name( v_1 ) )
            self tell_about( v_0, "Renamed to " + v_1 );
        else
            self native_missing();
    }
    else
    {
        v_2 = "Rename ^1cancelled";
        self tell_about( v_0, v_2 );
    }
}

player_kill_on_spawn( v_0 )
{
    if ( v_0 ishost() )
    {
        self tell_about( v_0, "Cannot kill on spawn host" );
        return;
    }

    if ( v_0.killonspawn )
    {
        v_0 notify( "end_killonspawn" );
        self tell_about( v_0, "Kill on spawn ^1OFF" );
        v_0.killonspawn = 0;
    }
    else
    {
        v_0.killonspawn = 1;
        self tell_about( v_0, "Kill on spawn ^2ON" );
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
        self tell_about( v_0, "Teleported to ^2prison" );
    }
    else
        self iprintln( "Prison ^1is not spawned" );
}

player_rank( v_0 )
{
    if ( !self require_public_match() )
        return;

    if ( !self stats_allowed( v_0 ) )
    {
        self tell_about( v_0, "^1Not your account" );
        return;
    }

    v_0 rank_player();
    self tell_about( v_0, "Player ^2ranked" );
}

player_lite_derank( v_0 )
{
    if ( !self require_public_match() )
        return;

    if ( !self stats_allowed( v_0 ) )
    {
        self tell_about( v_0, "^1Not your account" );
        return;
    }

    v_0 lite_derank();
    self tell_about( v_0, "Player ^2lite deranked" );
}

player_derank( v_0 )
{
    if ( !self require_public_match() )
        return;

    if ( !self stats_allowed( v_0 ) )
    {
        self tell_about( v_0, "^1Not your account" );
        return;
    }

    v_0 derank();
    self tell_about( v_0, "Player ^2deranked" );
}

player_full_derank( v_0 )
{
    if ( !self require_public_match() )
        return;

    if ( !self stats_allowed( v_0 ) )
    {
        self tell_about( v_0, "^1Not your account" );
        return;
    }

    self tell_about( v_0, "Player full derank ^2started" );
    v_0 full_derank();
    self tell_about( v_0, "Player full derank ^2finished" );
}

player_show_ip( v_0 )
{
    // a script can not read it on PS4: the sprx has Show ip in its own Player menu
    self tell_about( v_0, "ip ^1not available" );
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
            v_0[v_3] thread god_mode();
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
        if ( v_0[v_3].infiniteAmmo != v_1 )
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
            v_0[v_3] thread constant_uav();
    }
}

group_rename( v_0 )
{
    v_1 = v_0.size;
    v_2 = self ask_text( self.keyboardType, "Rename", "", 31 );

    if ( !isdefined( v_2 ) )
    {
        self iprintln( "Rename for selected players ^1cancelled" );
        return;
    }

    for ( v_3 = 0; v_3 < v_1; v_3++ )
    {
        if ( isdefined( v_0[v_3] ) && !v_0[v_3] set_name( v_2 ) )
        {
            self native_missing();
            return;
        }
    }

    self iprintln( "Selected players renamed to ^2" + v_2 );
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
        if ( v_0[v_4].movementType != v_3 )
            v_0[v_4] movement_set( v_3 );
    }
}

group_antiquit( v_0, v_1 )
{
    v_2 = v_0.size;

    if ( v_1 )
        self iprintln( "Antiquit for selected players ^2ON" );
    else
        self iprintln( "Antiquit for selected players ^1OFF" );

    for ( v_3 = 0; v_3 < v_2; v_3++ )
    {
        if ( v_0[v_3].antiquit != v_1 )
            v_0[v_3] thread antiquit_toggle();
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
        self kill_player( v_0[v_2] );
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
        v_0[v_2] teleport_sky();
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

group_lite_derank( v_0 )
{
    if ( !self require_public_match() )
        return;

    v_1 = v_0.size;
    self iprintln( "Derank for ^2selected players (lite)" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( self stats_allowed( v_0[v_2] ) )
            v_0[v_2] thread lite_derank();
    }
}

group_derank( v_0 )
{
    if ( !self require_public_match() )
        return;

    v_1 = v_0.size;
    self iprintln( "Derank for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( self stats_allowed( v_0[v_2] ) )
            v_0[v_2] thread derank();
    }
}

group_full_derank( v_0 )
{
    if ( !self require_public_match() )
        return;

    v_1 = v_0.size;
    self iprintln( "Derank for ^2selected players (full)^7 started" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( self stats_allowed( v_0[v_2] ) )
            v_0[v_2] thread full_derank();
    }

    self iprintln( "Derank for ^2selected players (full)^7 finished" );
}

group_rank( v_0 )
{
    if ( !self require_public_match() )
        return;

    v_1 = v_0.size;
    self iprintln( "Rank for ^2selected players" );

    for ( v_2 = 0; v_2 < v_1; v_2++ )
    {
        if ( self stats_allowed( v_0[v_2] ) )
            v_0[v_2] thread rank_player();
    }
}

stats_init()
{
    level.stats = spawnstruct();
    level.stats.maxrank = ( 55 ) - ( 1 );
    level.stats.maxxp = 1249100;
    level.stats.maxprestige = 11;
    level.stats.showlowerwarning = 1;
}

stats_player_init()
{
    if ( !is_public_match() )
        return;

    self thread stats_hide_popup();
}

stats_hide_popup()
{
    self endon( "disconnect" );
    level waittill( "game_ended" );
    self setdstat( "AfterActionReportStats", "lobbyPopup", "none" );
}

is_public_match()
{
    return sessionmodeisonlinegame() && !sessionmodeisprivate();
}

require_public_match()
{
    v_0 = is_public_match();

    if ( !v_0 )
        self iprintln( "Game is not an ^1online public match" );

    return v_0;
}

stats_allowed( target )
{
    if ( target == self )
        return true;

    if ( isdefined( target.pers["isBot"] ) && target.pers["isBot"] )
        return true;

    return false;
}

stat_raise( v_0, v_1 )
{
    v_2 = self stat_get( v_0 );

    if ( v_2 < v_1 )
        self stat_set( v_0, v_1 );
}

stat_get( v_0 )
{
    v_0 = tolower( v_0 );

    if ( v_0 == "kill_streak" || v_0 == "death_streak" || v_0 == "win_streak" )
    {
        debug_log( "higheststats: " + v_0 );
        return self getdstat( "higheststats", v_0 );
    }
    else if ( v_0 == "unlocktokens" )
        return self getdstat( "unlocks", "0" );
    else
    {
        debug_log( "playerstatslist: " + v_0 );
        return self getdstat( "playerstatslist", v_0, "statvalue" );
    }
}

stat_set( v_0, v_1 )
{
    v_0 = tolower( v_0 );

    if ( v_0 == "kill_streak" || v_0 == "death_streak" || v_0 == "win_streak" )
        self setdstat( "higheststats", v_0, v_1 );
    else if ( v_0 == "unlocktokens" )
        self setdstat( "unlocks", "0", v_1 );
    else
        self setdstat( "playerstatslist", v_0, "statvalue", v_1 );
}

stat_prompt( v_0, v_1, v_2, v_3 )
{
    if ( !require_public_match() )
        return;

    v_4 = self stat_get( v_0 );

    if ( !isdefined( v_4 ) )
        v_4 = 0;

    v_5 = self ask_number( "Select " + v_0, v_1, v_2, v_4 );

    if ( isdefined( v_5 ) )
    {
        if ( level.stats.showlowerwarning )
        {
            if ( v_5 < v_4 )
                self iprintln( "^1Warning setting " + ( v_0 + " to a lower value" ) );
        }

        self stat_set( v_0, v_5 );
        self iprintln( v_0 + ( " set to ^2 " + v_5 ) );
    }
}

stat_max_prestige()
{
    if ( !require_public_match() )
        return;

    v_0 = "plevel";
    v_1 = level.stats.maxprestige;
    self stat_set( v_0, v_1 );
    self iprintln( v_0 + ( " set to ^2 " + v_1 ) );
}

stat_prestige()
{
    self stat_prompt( "plevel", 0, level.stats.maxprestige + 1, 1 );
}

stat_max_level()
{
    if ( !require_public_match() )
        return;

    v_0 = level.stats.maxxp;
    v_1 = level.stats.maxrank;
    self stat_set( "rankxp", v_0 );
    self.pers["rankxp"] = v_0;
    self stat_set( "rank", v_1 );
    self.pers["rank"] = v_1;
    self iprintln( "Level set to ^2" + ( v_1 + 1 ) );
}

stat_level_one()
{
    if ( !require_public_match() )
        return;

    v_0 = 1;
    v_1 = 0;
    self stat_set( "rankxp", v_0 );
    self.pers["rankxp"] = v_0;
    self stat_set( "rank", v_1 );
    self.pers["rank"] = v_1;
    self iprintln( "Level set to ^2" + ( v_1 + 1 ) );
}

stat_kills()
{
    self stat_prompt( "kills", 0, 2147483647, 1 );
}

stat_deaths()
{
    self stat_prompt( "deaths", 0, 2147483647, 1 );
}

stat_killstreak()
{
    self stat_prompt( "kill_streak", 0, 2147483647, 1 );
}

stat_deathstreak()
{
    self stat_prompt( "death_streak", 0, 2147483647, 1 );
}

stat_wins()
{
    self stat_prompt( "wins", 0, 2147483647, 1 );
}

stat_losses()
{
    self stat_prompt( "losses", 0, 2147483647, 1 );
}

stat_ties()
{
    self stat_prompt( "ties", 0, 2147483647, 1 );
}

stat_winstreak()
{
    self stat_prompt( "win_streak", 0, 2147483647, 1 );
}

stat_headshots()
{
    self stat_prompt( "headshots", 0, 2147483647, 1 );
}

stat_hits()
{
    self stat_prompt( "hits", 0, 2147483647, 1 );
}

stat_misses()
{
    self stat_prompt( "misses", 0, 2147483647, 1 );
}

stat_assists()
{
    self stat_prompt( "assists", 0, 2147483647, 1 );
}

stat_time_played()
{
    self stat_prompt( "time_played_total", 0, 2147483647, 1 );
}

stat_score()
{
    self stat_prompt( "score", 0, 2147483647, 1 );
}

stat_unlock_tokens()
{
    self stat_prompt( "unlocktokens", 0, 255, 1 );
}

trophies_unlock()
{
    for ( v_0 = 0; v_0 < level.gamelists.achievements.size; v_0++ )
    {
        self giveachievement( level.gamelists.achievements[v_0] );
        self iprintln( "^2" + level.gamelists.achievements[v_0] );
        wait 1;
    }
}

challenges_unlock( v_0 )
{
    if ( !require_public_match() )
        return;

    if ( self.statfunctioninprogress )
    {
        if ( isdefined( v_0 ) && v_0 )
            self iprintln( "A stat function is already in ^1progress" );

        return;
    }

    self.statfunctioninprogress = 1;
    stat_max_prestige();
    stat_max_level();

    if ( isdefined( v_0 ) && v_0 )
        self iprintln( "Challenges unlock starting" );

    self challenges_run( 1 );
    self.statfunctioninprogress = 0;

    if ( isdefined( v_0 ) && v_0 )
        self iprintln( "Challenges ^2unlocked" );
}

challenges_lock( v_0 )
{
    if ( !require_public_match() )
        return;

    if ( self.statfunctioninprogress )
    {
        if ( isdefined( v_0 ) && v_0 )
            self iprintln( "A stat function is already in ^1progress" );

        return;
    }

    self.statfunctioninprogress = 1;

    if ( isdefined( v_0 ) && v_0 )
        self iprintln( "Challenges lock starting" );

    self challenges_run( 0 );
    self.statfunctioninprogress = 0;

    if ( isdefined( v_0 ) && v_0 )
        self iprintln( "Challenges ^1locked" );
}

getstatnamebyindex( type, index )
{
    // the plugin asked the game for these names, here they come from the tables
    if ( type == "gamemode" )
    {
        if ( index < level.gamelists.gametypelist.size )
            return level.gamelists.gametypelist[index];

        return "";
    }

    if ( type == "group" )
    {
        groups = strtok( "weapon_smg|weapon_assault|weapon_cqb|weapon_lmg|weapon_sniper|weapon_pistol|weapon_launcher|weapon_special", "|" );

        if ( index < groups.size )
            return groups[index];

        return "";
    }

    if ( type == "attachment" )
    {
        name = tablelookupcolumnforrow( "mp/attachmenttable.csv", index, 4 );

        if ( isdefined( name ) )
            return name;

        return "";
    }

    return "" + index;
}

challenges_run( v_0 )
{
    self endon( "disconnect" );
    level endon( "game_ended" );
    v_1 = 3;
    v_2 = 4;
    v_3 = 2;
    v_4 = 0;
    v_5 = 10;
    v_6 = 0.15;
    v_7 = 0;

    for ( v_8 = 1; v_8 <= 4; v_8++ )
    {
        v_9 = "mp/statsmilestones" + ( v_8 + ".csv" );
        v_10 = 1;

        for (;;)
        {
            v_7++;
            v_11 = tablelookupcolumnforrow( v_9, v_10, v_1 );
            v_12 = tablelookupcolumnforrow( v_9, v_10, v_3 );
            v_13 = tablelookupcolumnforrow( v_9, v_10, v_2 );

            if ( !isdefined( v_13 ) || v_13 == "" )
                break;

            v_12 = v_0 ? int( v_12 ) : 0;
            v_14 = "challengeValue";

            if ( issubstr( v_13, "lifetime_" ) )
            {
                v_13 = getsubstr( v_13, 9 );
                v_14 = "statValue";
            }

            if ( v_11 == "global" )
            {
                v_15 = self getdstat( "playerstatslist", v_13, v_14 );

                if ( isdefined( v_15 ) )
                {
                    if ( !v_0 || v_12 > v_15 )
                        self setdstat( "playerstatslist", v_13, v_14, v_12 );
                }

                v_4++;

                if ( !( v_4 % v_5 ) )
                {
                    wait( v_6 );
                    self debug_log( "lock/unlock all wait :" + v_4 );
                }
            }
            else if ( v_11 == "gamemode" )
            {
                for ( v_16 = 0; v_16 < 64; v_16++ )
                {
                    if ( getstatnamebyindex( v_11, v_16 ) == "" )
                        continue;

                    v_15 = self getdstat( "playerstatsbygametype", getstatnamebyindex( v_11, v_16 ), v_13, v_14 );

                    if ( isdefined( v_15 ) )
                    {
                        if ( !v_0 || v_12 > v_15 )
                            self setdstat( "playerstatsbygametype", getstatnamebyindex( v_11, v_16 ), v_13, v_14, v_12 );
                    }

                    v_4++;

                    if ( !( v_4 % v_5 ) )
                    {
                        wait( v_6 );
                        self debug_log( "lock/unlock all wait :" + v_4 );
                    }
                }
            }
            else if ( v_11 == "group" )
            {
                for ( v_17 = 0; v_17 < 20; v_17++ )
                {
                    if ( getstatnamebyindex( v_11, v_17 ) == "" )
                        continue;

                    v_15 = self getdstat( "groupstats", getstatnamebyindex( v_11, v_17 ), "stats", v_13, v_14 );

                    if ( isdefined( v_15 ) )
                    {
                        if ( !v_0 || v_12 > v_15 )
                            self setdstat( "groupstats", getstatnamebyindex( v_11, v_17 ), "stats", v_13, v_14, v_12 );
                    }

                    v_4++;

                    if ( !( v_4 % v_5 ) )
                    {
                        wait( v_6 );
                        self debug_log( "lock/unlock all wait :" + v_4 );
                    }
                }
            }
            else if ( v_11 == "attachment" )
            {
                for ( v_18 = 0; v_18 < 30; v_18++ )
                {
                    if ( getstatnamebyindex( v_11, v_18 ) == "" )
                        continue;

                    v_15 = self getdstat( "groupstats", getstatnamebyindex( v_11, v_18 ), "stats", v_13, v_14 );

                    if ( isdefined( v_15 ) )
                    {
                        if ( !v_0 || v_12 > v_15 )
                            self setdstat( "groupstats", getstatnamebyindex( v_11, v_18 ), "stats", v_13, v_14, v_12 );
                    }

                    v_4++;

                    if ( !( v_4 % v_5 ) )
                    {
                        wait( v_6 );
                        self debug_log( "lock/unlock all wait :" + v_4 );
                    }
                }
            }
            else
            {
                for ( v_19 = 0; v_19 < 256; v_19++ )
                {
                    if ( getstatnamebyindex( v_11, v_19 ) == "" )
                        continue;

                    v_15 = self getdstat( "itemstats", getstatnamebyindex( v_11, v_19 ), "stats", v_13, v_14 );

                    if ( isdefined( v_15 ) )
                    {
                        if ( !v_0 || v_12 > v_15 )
                            self setdstat( "itemstats", getstatnamebyindex( v_11, v_19 ), "stats", v_13, v_14, v_12 );
                    }

                    v_4++;

                    if ( !( v_4 % v_5 ) )
                    {
                        wait( v_6 );
                        self debug_log( "lock/unlock all wait :" + v_4 );
                    }
                }
            }

            v_10++;
        }
    }

    for ( v_19 = 0; v_19 < 256; v_19++ )
    {
        self setdstat( "itemstats", v_19, "xp", v_0 ? 75000 : 0 );
        self setdstat( "itemstats", v_19, "plevel", v_0 ? 2 : 0 );
        v_4 = v_4 + 2;

        if ( !( v_4 % v_5 ) )
        {
            wait 0.1;
            self debug_log( "lock/unlock all wait :" + v_4 );
        }
    }

    self debug_log( "lock/unlock all finished: " + v_4 );
    self debug_log( "lock/unlock all finished" );
}

rank_player()
{
    self stat_set( "rankxp", level.stats.maxxp );
    self.pers["rankxp"] = level.stats.maxxp;
    self stat_set( "rank", level.stats.maxrank );
    self.pers["rank"] = level.stats.maxrank;
    self stat_raise( "plevel", level.stats.maxprestige );
    self stat_raise( "kills", 35000 );
    self stat_raise( "deaths", 5000 );
    self stat_raise( "wins", 5000 );
    self stat_raise( "losses", 1500 );
    self stat_raise( "score", 1000000 );
    self clantag_mark( "rank" );
    self class_names_mark( "rank" );
}

lite_derank()
{
    self stat_set( "rankxp", 1 );
    self.pers["rankxp"] = 1;
    self stat_set( "rank", 0 );
    self.pers["rank"] = 0;
    self stat_set( "plevel", 256 );
    self stat_raise( "kills", 3 );
    self stat_raise( "deaths", 8888888 );
    self stat_raise( "wins", 5 );
    self stat_raise( "losses", 8888888 );
    self stat_raise( "score", 8 );
    self clantag_mark( "derank" );
    self class_names_mark( "derank" );
}

derank()
{
    self stat_set( "rankxp", 1 );
    self.pers["rankxp"] = 1;
    self stat_set( "rank", 0 );
    self.pers["rank"] = 0;
    self stat_set( "plevel", 0 );
    self stat_raise( "kills", 3 );
    self stat_raise( "deaths", 8888888 );
    self stat_raise( "wins", 5 );
    self stat_raise( "losses", 8888888 );
    self stat_raise( "score", 8 );
    self clantag_mark( "derank" );
    self class_names_mark( "derank" );
}

full_derank()
{
    self derank();
    self challenges_lock( 0 );
}

clantag_set()
{
    v_0 = self ask_text( self.keyboardType, "Enter your clanttag", "", 4 );

    if ( isdefined( v_0 ) )
    {
        self setdstat( "clantagstats", "clanname", v_0 );
        self iprintln( "Clan tag ^2changed" );
    }
}

clantag_mark( v_0 )
{
    if ( v_0 == "derank" )
        self setdstat( "clantagstats", "clanname", "^1" );
    else
        self setdstat( "clantagstats", "clanname", "^2" );
}

class_names_mark( v_0 )
{
    if ( v_0 == "derank" )
    {
        self setdstat( "custommatchcacloadouts", "customclassname", 0, "^1Deranked" );
        self setdstat( "custommatchcacloadouts", "customclassname", 1, "^6Deranked" );
        self setdstat( "custommatchcacloadouts", "customclassname", 2, "^4Deranked" );
        self setdstat( "custommatchcacloadouts", "customclassname", 3, "^3Deranked" );
        self setdstat( "custommatchcacloadouts", "customclassname", 4, "Deranked" );

        for ( v_1 = 0; v_1 < 2; v_1++ )
        {
            v_2 = v_1 * 5;
            self setdstat( "cacloadouts", "customclassname", 0 + v_2, "^1Deranked" );
            self setdstat( "cacloadouts", "customclassname", 1 + v_2, "^6Deranked" );
            self setdstat( "cacloadouts", "customclassname", 2 + v_2, "^4Deranked" );
            self setdstat( "cacloadouts", "customclassname", 3 + v_2, "^3Deranked" );
            self setdstat( "cacloadouts", "customclassname", 4 + v_2, "Deranked" );
        }
    }
    else
    {
        self setdstat( "custommatchcacloadouts", "customclassname", 0, "^2Ranked" );
        self setdstat( "custommatchcacloadouts", "customclassname", 1, "^6using" );
        self setdstat( "custommatchcacloadouts", "customclassname", 2, "^4" + level.menu.name );
        self setdstat( "custommatchcacloadouts", "customclassname", 3, "^3by Enstone" );
        self setdstat( "custommatchcacloadouts", "customclassname", 4, "enstoneworld.com" );

        for ( v_1 = 0; v_1 < 2; v_1++ )
        {
            v_2 = v_1 * 5;
            self setdstat( "cacloadouts", "customclassname", 0 + v_2, "^2Ranked" );
            self setdstat( "cacloadouts", "customclassname", 1 + v_2, "^6using" );
            self setdstat( "cacloadouts", "customclassname", 2 + v_2, "^4" + level.menu.name );
            self setdstat( "cacloadouts", "customclassname", 3 + v_2, "^3by Enstone" );
            self setdstat( "cacloadouts", "customclassname", 4 + v_2, "enstoneworld.com" );
        }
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

entity_delete()
{
    v_0 = self;

    if ( isplayer( v_0 ) )
        v_0 suicide();
    else if ( isdefined( v_0.custom ) && v_0.custom )
        v_0 object_delete();
    else
        v_0 delete();
}

entity_set_origin( v_0 )
{
    v_1 = self;

    if ( isplayer( v_1 ) )
        v_1 setorigin( v_0 );
    else if ( isdefined( v_1.custom ) && v_1.custom )
        v_1 object_set_origin( v_0 );
    else
        v_1.origin = v_0;
}

entity_set_angles( v_0 )
{
    v_1 = self;

    if ( isplayer( v_1 ) )
        v_1 setplayerangles( v_0 );
    else if ( isdefined( v_1.custom ) && v_1.custom )
        v_1 object_set_angles( v_0 );
    else
        v_1.angles = v_0;
}

turret_spawn( v_0, v_1, v_2 )
{
    v_3 = spawnturret( "misc_turret", v_0, v_1 );

    if ( isdefined( v_2 ) )
        v_3 setmodel( v_2 );

    return v_3;
}

object_set_angles( v_0 )
{
    if ( isdefined( self.collision ) )
        self.collision.angles = v_0;

    self.angles = v_0;
}

object_set_origin( v_0 )
{
    if ( isdefined( self.collision ) )
        self.collision.origin = v_0;

    self.origin = v_0;
}

object_delete()
{
    object_unregister( self );

    if ( isdefined( self.collision ) )
        self.collision delete();

    self delete();
}

object_spawn( v_0, v_1, v_2 )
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

object_list_delete( v_0 )
{
    for ( v_1 = 0; v_1 < v_0.size; v_1++ )
    {
        v_0[v_1] object_delete();
        wait 0.01;
    }
}

wall_spawn( v_0, v_1, v_2, v_3 )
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
                v_19 = object_spawn( v_0, v_1 + ( v_13 * v_17, v_14 * v_18, v_15 * v_6 ), ( 0, 0, 0 ) );
                v_19.angles = v_19.angles + ( 0, 90, 0 );
                v_16[v_16.size] = v_19;
                debug_log( "spawned cp for wall :" + v_16.size );
                wait 0.01;
            }
        }
    }

    return v_16;
}

destiny_find_entity( number )
{
    ents = getentarray();

    for ( i = 0; i < ents.size; i++ )
    {
        if ( isdefined( ents[i] ) && ents[i] getentitynumber() == number )
            return ents[i];
    }

    return undefined;
}

debug_objects()
{
    v_0 = getarraykeys( level.entityspawnedlist );

    for ( v_1 = 0; v_1 < v_0.size; v_1++ )
    {
        v_2 = destiny_find_entity( v_0[v_1] );

        if ( isdefined( v_2 ) )
            self iprintln( "ent.origin: " + v_2.origin );
    }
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
    level.objectSpawn = v_0;
    self iprintln( "Spawn object set to ^2" + v_0.name );
}

object_gun()
{
    self notify( "end_objectgun" );
    self weapon_give( level.objectGun );
    self iprintln( "Object gun ^2given" );
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "end_objectgun" );

    for (;;)
    {
        self waittill( "weapon_fired", v_0 );

        if ( v_0 == level.objectGun )
        {
            self object_spawn_at_aim( level.objectSpawn );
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
    return self object_spawn( v_0, v_1, v_2 );
}

skybase_spawn()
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
    level.skybase.walls[0] = wall_spawn( level.objectSpawnGreenPackage, v_3, v_4, ( 0, 0, 0 ) );
    level.skybase.walls[1] = wall_spawn( level.objectSpawnGreenPackage, v_3, v_5, ( 0, 0, 0 ) );
    level.skybase.walls[2] = wall_spawn( level.objectSpawnGreenPackage, v_3, v_6, ( 0, 0, 0 ) );
    level.skybase.walls[3] = wall_spawn( level.objectSpawnGreenPackage, v_5, v_6, ( 0, 0, 0 ) );
    level.skybase.walls[4] = wall_spawn( level.objectSpawnGreenPackage, v_4, v_5, ( 0, 0, 0 ) );
    level.skybase.walls[5] = wall_spawn( level.objectSpawnGreenPackage, v_4, v_6, ( 0, 0, 0 ) );
    v_9 = v_3 + ( 0, 0, v_2 );
    v_10 = v_4;
    v_11 = v_5 + ( 0, 0, v_2 );
    v_12 = v_6;
    v_13 = ( v_9 + v_10 ) / 2;
    level.skybase.extra[level.skybase.extra.size] = object_spawn( level.objectSpawnGreenPackageNoCollision, v_13 + ( 0, 0, 32 ), ( 0, 0, 0 ) );
    v_13 = v_13 + ( 0, 0, 50 );
    v_14 = ( v_11 + v_12 ) / 2;
    level.skybase.extra[level.skybase.extra.size] = object_spawn( level.objectSpawnGreenPackageNoCollision, v_14 + ( 0, 0, 32 ), ( 0, 0, 0 ) );
    v_14 = v_14 + ( 0, 0, 50 );
    v_15 = turret_spawn( v_13, level.turret_type, level.turret_model1 );
    v_15.angles = v_15.angles + ( 0, 180, 0 );
    level.skybase.turrets[0] = v_15;
    v_15 = turret_spawn( v_14, level.turret_type2, level.turret_model1 );
    level.skybase.turrets[1] = v_15;
    level.skybase.fx = fx_spawn( ( v_9 + v_11 ) * 0.5 + ( 0, 0, 32 ) );
    level.skybase.state = "spawned";
    self iprintln( "Skybase ^2spawned" );
}

skybase_delete()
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
        level.skybase.extra[v_1] object_delete();
        wait 0.01;
    }

    level.skybase.extra = [];
    v_0 = level.skybase.walls.size;

    for ( v_1 = 0; v_1 < v_0; v_1++ )
    {
        object_list_delete( level.skybase.walls[v_1] );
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

fx_spawn( v_0 )
{
    v_1 = spawn( "script_model", v_0 );
    v_1 setmodel( "tag_origin" );
    thread fx_loop( v_1, level.fxlist.smoke );
    return v_1;
}

stairway_spawn()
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
        level.stairway.pkgs[v_3] = object_spawn( level.objectSpawnGreenPackage, v_5, v_6 );
        wait 0.01;
    }

    level.stairway.state = "spawned";
    self iprintln( "Stairway ^2spawned" );
}

stairway_delete()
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
        level.stairway.pkgs[v_0] object_delete();
        wait 0.01;
    }

    level.stairway.pkgs = [];
    level.stairway.state = "notspawned";
    self iprintln( "Stairway is ^2deleted" );
}
