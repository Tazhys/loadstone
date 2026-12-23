// Revolution by Enstone - Black Ops 2 multiplayer - GSC rewrite for PS4
// The PS3 original is compiled PowerPC code, not a script. This is the same menu written
// as GSC: pages, texts, look, animations, buttons, flight model and damage values come from
// the PS3 file. The helper functions underneath are from the Destiny PS4 port.
//
// Loadstone:  /data/Loadstone/t6/mp/Revolution/_clientids.gsc
// Open:     hold L2 (aim) + press R3 (melee)
// Up/down:  D-pad     Select: Square     Back/close: R3
// Keyboard: D-pad moves, Square adds a letter, R3 removes one, X confirms (empty = cancel)
//
// Credits:
//   Enstone                         the original menu
//   Tazhys                          porting the menu and GSC to PS4
//   The original author             reversing Revolution (lost to time, thank you)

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
    init_level_vars();
    thread no_forfeit_loop();
}

init_level_vars()
{
    level.fxlist = spawnstruct();
    level.fxlist.smallexplosion = loadfx( "explosions/fx_exp_equipment_lg" );
    level.fxlist.smoke = loadfx( "env/smoke/fx_smoke_supply_drop_blue_mp" );
    level.fxlist.emp_drone_damage = loadfx( "weapon/sentry_gun/fx_sentry_gun_emp_stun" );
    level.fxlist.flares_warbird = loadfx( "weapon/remote_mortar/fx_rmt_mortar_laser_loop" );
    level.fxlist.nuke = loadfx( "vehicle/vexplosion/fx_vexplode_u2_exp_mp" );
    level.advert = spawnstruct();
    level.advert.enabled = 0;
    level.advert.text = "Revolution mod menu by Enstone";
    level.all_state = [];
    level.firerain = spawnstruct();
    level.firerain.enabled = 0;
    level.firerain.projectile = "ai_tank_drone_rocket_mp";
    level.timescale = 1.0;
    level.doHeart = spawnstruct();
    level.doHeart.text = "Revolution by Enstone";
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
    dvar_default( "revolution2_menu_theme", "small" );
    dvar_default( "revolution2_menu_sounds", 1 );
    dvar_default( "revolution2_menu_rumbles", 1 );
    dvar_default( "revolution2_menu_xoffset", 128 );
    dvar_default( "revolution2_menu_yoffset", 0 );
    dvar_default( "revolution2_menu_colorname", "default" );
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

    precachemodel( "veh_t6_air_attack_heli_mp_light" );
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
    self.infinite_ks = 0;
    self.head_index = 0;
    self.head_model = undefined;
    self.electric = 0;
    self.vision_index = 0;
    self.tag_index = 0;
    self.mortar_time = 0;
    self.forge = 0;
    self.forge_all = 0;
    self.forge_nearest = 0;
    self.forge_entity = undefined;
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
    self.head_index = 0;
    self.head_model = undefined;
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

config_set( v_0, v_1 )
{
    setdvar( "revolution2_" + v_0, v_1 );
}

config_get( v_0 )
{
    return getdvar( "revolution2_" + v_0 );
}

config_get_int( v_0 )
{
    return getdvarint( "revolution2_" + v_0 );
}

config_get_float( v_0 )
{
    return getdvarfloat( "revolution2_" + v_0 );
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
        level.textAnchor settext( "revolution_anchor" );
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
    level.menu.name = "Revolution";
    level.menu.viewOptionCount = 18;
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
    self.menu.back_color = ( 0, 0, 0 );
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
        self.menu.color = ( 0, 1, 0 );
        self.menu.xOffset = 128;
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

    self.menu.back_color = ( 0, 0, 0 );
    self menu_set_theme( theme_small() );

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
    self iprintln( "^2Revolution^7 menu made by ^1Enstone" );
    self iprintln( "Press [{+melee}]+[{+speed_throw}] to open menu" );
}

menu_welcome()
{
    status = "^2VIP";

    if ( self is_menu_host() )
        status = "^3Host";
    else if ( self is_admin() )
        status = "^1Admin";

    self welcome_message( "Welcome to " + level.gameinfo.hostname + "^7's modded lobby !", "Your status : " + status );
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

menu_scroll( down )
{
    // goes round at both ends
    count = self category_size();

    if ( count < 1 )
        return;

    if ( down )
        self.menu.currentSelectedOptionIndex = ( self.menu.currentSelectedOptionIndex + 1 ) % count;
    else
        self.menu.currentSelectedOptionIndex = ( self.menu.currentSelectedOptionIndex + count - 1 ) % count;

    self theme_small_move_selector();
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
    // Buttons of the PS3 menu: L2 + R3 opens, d-pad up/down moves, Square selects,
    // R3 goes back and closes from the main page.
    self endon( "death" );
    self endon( "disconnect" );
    self endon( "destroy_menu" );
    held_melee = 1;
    held_use = 1;
    held_up = 1;
    held_down = 1;

    for (;;)
    {
        wait 0.05;
        melee = self meleebuttonpressed();
        use = self usebuttonpressed();
        up = self actionslotonebuttonpressed();
        down = self actionslottwobuttonpressed();
        delay = 0;

        if ( !self.menu.lockMenu )
        {
            if ( !self.menu.isInMenu )
            {
                if ( melee && !held_melee && self adsbuttonpressed() )
                {
                    self menu_open();
                    self sound_open();
                    self rumble_open();
                    delay = 0.3;
                }
            }
            else if ( melee && !held_melee )
            {
                self menu_back();
                self sound_back();
                self rumble_back();
                delay = 0.1;
            }
            else if ( down && !held_down )
            {
                self menu_scroll( 1 );
                self sound_scroll();
                self rumble_scroll();
            }
            else if ( up && !held_up )
            {
                self menu_scroll( 0 );
                self sound_scroll();
                self rumble_scroll();
            }
            else if ( use && !held_use )
            {
                self rev_select_flash();
                self menu_select();
                self sound_select();
                self rumble_select();
                delay = 0.2;
            }
        }

        held_melee = melee;
        held_use = use;
        held_up = up;
        held_down = down;

        if ( delay > 0 )
            wait( delay );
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
    self add_category( "mainmenu", "Main Menu", undefined );
    self add_option( "mainmenu", "Main Mods Menu", ::open_category, "mainmodsmenu" );
    self add_option( "mainmenu", "Fun Menu", ::open_category, "funmenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "Aimbot Menu", ::open_category, "aimbotmenu" );
    self add_option( "mainmenu", "Weapon Menu", ::open_category, "weaponmenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "Killstreak Menu", ::open_category, "killstreakmenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "Projectile Menu", ::open_category, "projectilemenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "Players Menu", ::open_category, "playermenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "All Players Menu", ::open_category, "allplayersmenu" );
    self add_option( "mainmenu", "Teleport Menu", ::open_category, "teleportmenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "Lobby Menu", ::open_category, "lobbymenu" );
    if ( self is_menu_host() )
        self add_option( "mainmenu", "Map Menu", ::open_category, "mapmenu" );
    if ( self is_menu_host() )
        self add_option( "mainmenu", "Gametype Menu", ::open_category, "gametypemenu" );
    if ( self is_menu_host() )
        self add_option( "mainmenu", "Account Menu", ::open_category, "accountmenu" );
    if ( self is_admin() )
        self add_option( "mainmenu", "Forge Menu", ::open_category, "forgemenu" );
    if ( self is_menu_host() )
        self add_option( "mainmenu", "Host Menu", ::open_category, "hostmenu" );
    self add_option( "mainmenu", "Theme Menu", ::open_category, "thememenu" );

    self build_mainmodsmenu();
    self build_funmenu();
    self build_aimbotmenu();
    self build_weaponmenu();
    self build_killstreakmenu();
    self build_projectilemenu();
    self build_playermenu();
    self build_allplayersmenu();
    self build_teleportmenu();
    self build_lobbymenu();
    self build_mapmenu();
    self build_gametypemenu();
    self build_accountmenu();
    self build_forgemenu();
    self build_hostmenu();
    self build_thememenu();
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

keyboard_draw( title )
{
    // sits to the left of the menu, which stays open
    x = self.menu.xOffset;
    huds = self.keyboard.huds;
    huds.keyBack = self hud_shader( "white", 260, 160, x - 256, 0, "center", "middle", "center", "middle", self.menu.back_color, 0 );
    huds.keyBack.sort = 197;
    huds.keySelect = self hud_shader( "white", 16, 16, x - 368, -22, "center", "middle", "center", "middle", self.menu.color, 0 );
    huds.keySelect.sort = 199;
    huds.keys = self hud_text( level.keyboard.str, "smallfixed", 1.0, x - 256, -22, "center", "middle", "center", "middle", ( 1, 1, 1 ), 0, ( 0, 0, 0 ), 0 );
    huds.keys.sort = 200;
    huds.keyInfo = self hud_text( "Keyboard : " + title + "\n^7[{+melee}] to remove a char   [{+usereload}] to enter a char   [{+gostand}] to validate", "default", 1.0, x - 256, -72, "center", "middle", "center", "middle", ( 1, 1, 1 ), 0, ( 0, 0, 0 ), 0 );
    huds.keyInfo.sort = 200;
    huds.keyText = self hud_text( "", "default", 1.0, x - 256, -46, "center", "middle", "center", "middle", ( 1, 1, 1 ), 1, ( 0, 0, 0 ), 0 );
    huds.keyText.sort = 200;
    huds.keyBack fadeovertime( 0.12 );
    huds.keyBack.alpha = 0.56;
    huds.keySelect fadeovertime( 0.12 );
    huds.keySelect.alpha = 1;
    huds.keys fadeovertime( 0.12 );
    huds.keys.alpha = 1;
    huds.keyInfo fadeovertime( 0.12 );
    huds.keyInfo.alpha = 1;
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

keyboard_run( title, limit )
{
    self endon( "death" );
    self endon( "disconnect" );
    self.menu.lockMenu = 1;
    self thread keyboard_cleanup();
    self keyboard_draw( title );
    text = "";
    col = 0;
    row = 0;
    wait 0.15;

    for (;;)
    {
        key = self wait_any( "+actionslot 1", "+actionslot 2", "+actionslot 3", "+actionslot 4", "+gostand", "+melee_zoom", "+usereload" );

        if ( key == "+usereload" )
        {
            if ( text.size >= limit )
                self iprintln( "Max chars ^1entered" );
            else
                text = text + level.keyboard.chars[row][col];

            set_text( self.keyboard.huds.keyText, text );
        }
        else if ( key == "+melee_zoom" )
        {
            if ( text.size > 0 )
                text = getsubstr( text, 0, text.size - 1 );

            set_text( self.keyboard.huds.keyText, text );
        }
        else if ( key == "+gostand" )
        {
            self keyboard_erase();
            self notify( "global_keyboard_text_finished" );
            self.menu.lockMenu = 0;

            if ( text == "" )
                return undefined;

            return text;
        }
        else
        {
            if ( key == "+actionslot 1" )
                row = ( row + level.keyboard.maxY - 1 ) % level.keyboard.maxY;
            else if ( key == "+actionslot 2" )
                row = ( row + 1 ) % level.keyboard.maxY;
            else if ( key == "+actionslot 3" )
                col = ( col + level.keyboard.maxX - 1 ) % level.keyboard.maxX;
            else
                col = ( col + 1 ) % level.keyboard.maxX;

            self.keyboard.huds.keySelect moveovertime( 0.05 );
            self.keyboard.huds.keySelect.x = self.menu.xOffset - 368 + col * 18;
            self.keyboard.huds.keySelect.y = -22 + row * 18.2;
        }
    }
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

slider_init_level()
{
    level.valueselector = spawnstruct();
}

slider_init_player()
{
    self.valueselector = spawnstruct();
    self.valueselector.huds = spawnstruct();
}

theme_set_color( name )
{
    self.menu.color = theme_color_by_name( name );
    self [[ self.menu.theme.menu__update_color ]]();

    if ( self ishost() )
        config_set( "menu_colorname", name );
}

theme_color_by_name( name )
{
    if ( name == "blue" )
        return ( 0, 0.44, 1 );

    if ( name == "red" )
        return ( 1, 0.31, 0 );

    if ( name == "green" )
        return ( 0, 1, 0.31 );

    if ( name == "yellow" )
        return ( 1, 1, 0.19 );

    if ( name == "black" )
        return ( 0, 0, 0 );

    return ( 0, 1, 0 );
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
    // straight from the PS3 file. x is counted from the menu's own position.
    self.menu.constants.MainMenuBackground_color = self.menu.back_color;
    self.menu.constants.Option_y = 66.5;
    self.menu.constants.Option_yInterval = 20.55;
}

theme_small_move_selector()
{
    self.menu.huds.selectShader moveovertime( 0.1 );
    self.menu.huds.selectShader.y = self rev_option_y();
}

theme_small_shift_options( up )
{
    // every page fits, nothing to shift
}

theme_small_hud_draw_empty( first )
{
    self.menu.huds.mainBackground = self rev_panel( 200, 0, self.menu.back_color, 0.56, 197 );
    self.menu.huds.upBackground = self rev_panel( 4, -100, self.menu.color, 0.88, 198 );
    self.menu.huds.downBackground = self rev_panel( 4, 100, self.menu.color, 0.88, 198 );
    self.menu.huds.selectShader = self hud_shader( "white", 200, 18, self.menu.xOffset, self rev_option_y(), "center", "top", "center", "middle", self.menu.color, 0 );
    self.menu.huds.selectShader.sort = 199;
    self.menu.huds.selectShader fadeovertime( 0.3 );
    self.menu.huds.selectShader.alpha = 1;
    self.menu.huds.mainMenuTitle = self rev_text( level.menu.name, 2.9, 0, -5, "center", 0.3 );
    self.menu.huds.mainMenuTitle.glowcolor = ( 0, 0, 0 );
    self.menu.huds.mainMenuTitle.glowalpha = 1;
    self.menu.huds.copyrightText = self rev_text( "^3by Enstone", 1.25, 0, 18, "center", 0.3 );
}

theme_small_hud_draw_contents( first )
{
    time = 0.12;

    if ( self.menu.currentCategory == "mainmenu" )
        time = 0.3;

    // like the original, a page is one block of text with a line per option
    options = self visible_options();
    block = "";

    for ( i = 0; i < options.size; i++ )
        block = block + options[i].name + "\n";

    self.menu.huds.categoryTitle = self rev_text( self category_title(), 1.85, 0, 40, "center", 0.05 );
    self.menu.huds.optionBlock = self rev_text( block, 1.74, -92, self.menu.constants.Option_y, "left", time );

    if ( !first )
        self theme_small_move_selector();
}

theme_small_hud_destroy_empty( closing )
{
    self.menu.huds.mainMenuTitle destroy();
    self.menu.huds.copyrightText destroy();
    self.menu.huds.mainBackground rev_panel_leave( 0 );
    self.menu.huds.upBackground rev_panel_leave( -100 );
    self.menu.huds.downBackground rev_panel_leave( 100 );
}

theme_small_hud_destroy_contents( closing )
{
    self.menu.huds.categoryTitle destroy();
    self.menu.huds.optionBlock destroy();

    if ( closing )
        self.menu.huds.selectShader destroy();
}

theme_small_update_color()
{
    self.menu.huds.upBackground rev_recolor( self.menu.color );
    self.menu.huds.downBackground rev_recolor( self.menu.color );
    self.menu.huds.selectShader rev_recolor( self.menu.color );
    self.menu.huds.mainBackground rev_recolor( self.menu.back_color );
}

theme_small_update_position()
{
    self rev_place( self.menu.huds.mainBackground, 0 );
    self rev_place( self.menu.huds.upBackground, -100 );
    self rev_place( self.menu.huds.downBackground, 100 );
    self rev_place( self.menu.huds.selectShader, 0 );
    self rev_place( self.menu.huds.mainMenuTitle, 0 );
    self rev_place( self.menu.huds.copyrightText, 0 );
    self rev_place( self.menu.huds.categoryTitle, 0 );
    self rev_place( self.menu.huds.optionBlock, -92 );
}

lobby_super_jump()
{
    if ( isdefined( level.super_jump ) && level.super_jump )
    {
        level.super_jump = 0;
        setdvar( "jump_height", 39 );
        self iprintln( "Super jump ^1OFF" );
    }
    else
    {
        level.super_jump = 1;
        setdvar( "jump_height", 780 );
        self iprintln( "Super jump ^2ON" );
    }
}

lobby_super_speed()
{
    if ( getdvarint( "g_speed" ) == 400 )
    {
        setdvar( "g_speed", 190 );
        self iprintln( "Super speed ^1OFF" );
    }
    else
    {
        setdvar( "g_speed", 400 );
        self iprintln( "Super speed ^2ON" );
    }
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
    old = level.timescale;

    if ( old == 1 )
        level.timescale = 1.2;
    else if ( old == 1.2 )
        level.timescale = 0.7;
    else
        level.timescale = 1;

    setslowmotion( old, level.timescale, 0.05 );
    self iprintln( "Timescale ^2" + level.timescale );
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

perks_all()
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

weapon_cycle()
{
    if ( self.weaponCycle )
    {
        self.weaponCycle = 0;
        self notify( "end_weaponcycle" );
        self iprintln( "Weapon cycling ^1OFF" );
        return;
    }

    self.weaponCycle = 1;
    self iprintln( "Weapon cycling ^2ON" );
    self iprintln( "Hold [{+gostand}] to get a new weapon" );
    self endon( "disconnect" );
    self endon( "end_weaponcycle" );

    for (;;)
    {
        wait 1;

        if ( self jumpbuttonpressed() && !self.menu.lockMenu && self is_playing() )
        {
            name = level.gamelists.weaponcyclelist[randomint( level.gamelists.weaponcyclelist.size )];
            self weapon_give( name );
            self camo_set( randomint( 44 ) );
            self iprintln( name + " ^2given" );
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
    if ( gettime() < self.mortar_time )
    {
        self iprintln( "Wait ^12s^7 between mortar strikes" );
        return;
    }

    self.mortar_time = gettime() + 2000;
    players = get_players_list();
    from = self.origin + ( 0, 0, 3500 );

    for ( i = 0; i < players.size; i++ )
    {
        if ( players[i] != self && players[i] is_playing() && !self is_teammate( players[i] ) )
            magicbullet( "remote_missile_bomblet_mp", from, players[i].origin, self );
    }

    self iprintln( "Mortar strike ^2launched" );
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
        self iprintln( "Redboxes ^1OFF" );
    }
    else
    {
        self.redboxes = 1;
        self iprintln( "Redboxes ^2ON" );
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
        self iprintln( "Unlimited VSat ^1OFF" );
    }
    else
    {
        self setclientuivisibilityflag( "g_compassShowEnemies", 1 );
        self.uav = 1;
        self iprintln( "Unlimited VSat ^2ON" );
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

movement_set( type )
{
    if ( self.movementType == type )
        return;

    if ( self.movementType == "anoclip" )
    {
        self noclip_stop();
        self iprintln( "Advanced noclip ^1OFF" );
    }
    else if ( self.movementType == "ufo" )
    {
        self noclip_stop();
        self iprintln( "Ufo mode ^1OFF" );
    }
    else if ( self.movementType == "helicopter" )
    {
        self heli_stop();
        self iprintln( "Helicopter ^1destroyed" );
    }
    else if ( self.movementType == "freeze" )
    {
        self freezecontrols( 0 );
        self iprintln( "Freeze ^1OFF" );
    }

    self.movementType = type;

    if ( type == "anoclip" )
    {
        self iprintln( "Advanced noclip ^2ON" );
        self iprintln( "Press [{+breath_sprint}] to move faster" );
        self thread movement_on_death();
        self noclip_loop();
    }
    else if ( type == "ufo" )
    {
        self iprintln( "Ufo mode ^2ON" );
        self thread movement_on_death();
        self ufo_loop();
    }
    else if ( type == "helicopter" )
    {
        self iprintln( "Helicopter ^2spawned" );
        self iprintln( "Press [{+changeseat}] to shoot" );
        self iprintln( "Use left joystick to control tilt" );
        self iprintln( "Use [{+speed_throw}]/[{+attack}] to rotate" );
        self iprintln( "Use [{+frag}]/[{+smoke}] to increase/decrease altitude" );
        self thread movement_on_death();
        self heli_loop();
    }
    else if ( type == "freeze" )
    {
        self freezecontrols( 1 );
        self iprintln( "Freeze ^2ON" );
    }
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
        self iprintln( "Advanced noclip ^1unbound" );
        return;
    }

    self iprintln( "Advanced noclip ^2bound to [{+frag}]" );
    self.bindanoclip = 1;
    self endon( "disconnect" );
    self endon( "end_bind_anoclip" );

    for (;;)
    {
        self waittill( "+frag" );

        if ( self.movementType == "helicopter" )
            self iprintln( "^1Leave helicopter first" );
        else if ( self.movementType == "ufo" )
            self iprintln( "^1Deactivate ufomode first" );
        else
            self thread movement_toggle( "anoclip" );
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
        self tell_about( v_0, "Unlimited VSat ^1OFF" );
    else
        self tell_about( v_0, "Unlimited VSat ^2ON" );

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

    if ( self.infinite_ks )
        self thread infinite_killstreaks();

    if ( self.electric )
        self thread electric_field();

    if ( self.forge )
        self thread forge_mode();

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
        self iprintln( "Unlimited VSat for selected players ^2ON" );
    else
        self iprintln( "Unlimited VSat for selected players ^1OFF" );

    for ( v_3 = 0; v_3 < v_2; v_3++ )
    {
        if ( v_0[v_3].uav != v_1 )
            v_0[v_3] thread constant_uav();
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

trophies_unlock()
{
    for ( v_0 = 0; v_0 < level.gamelists.achievements.size; v_0++ )
    {
        self giveachievement( level.gamelists.achievements[v_0] );
        self iprintln( "^2" + level.gamelists.achievements[v_0] );
        wait 1;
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

object_set_origin( v_0 )
{
    if ( isdefined( self.collision ) )
        self.collision.origin = v_0;

    self.origin = v_0;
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

object_register( v_0 )
{
    level.entityspawnedlist[v_0 getentitynumber()] = 1;
}

object_spawn_at_aim( v_0 )
{
    v_1 = self aim_position( 140.0 );
    v_2 = ( 0, 0, 0 );
    self iprintln( "Object '" + ( v_0.name + "' ^2spawned" ) );
    return self object_spawn( v_0, v_1, v_2 );
}

theme_set_background( color )
{
    self.menu.back_color = color;
    self.menu.constants.MainMenuBackground_color = color;
    self [[ self.menu.theme.menu__update_color ]]();
}

theme_slide()
{
    self.menu.xOffset = self.menu.xOffset + 5;

    if ( self.menu.xOffset > 250 )
        self.menu.xOffset = 0;

    self [[ self.menu.theme.menu__update_position ]]();
    self iprintln( "Menu is at X = ^2" + self.menu.xOffset );

    if ( self ishost() )
        config_set( "menu_xoffset", self.menu.xOffset );
}

rev_panel( width, x, color, alpha, sort )
{
    // starts off screen, bottom left, and slides in
    elem = self hud_shader( "white", width, 777, x - 448, 576, "center", "middle", "center", "middle", color, alpha );
    elem.sort = sort;
    elem moveovertime( 0.18 );
    elem.x = self.menu.xOffset + x;
    elem.y = 0;
    return elem;
}

rev_panel_leave( x )
{
    // leaves to the bottom right
    self moveovertime( 0.2 );
    self.x = 448 + x;
    self.y = 576;
    self destroy_after( 0.2 );
}

rev_text( text, scale, x, y, align, time )
{
    elem = self hud_text( text, "small", scale, self.menu.xOffset + x, y, "center", "top", align, "middle", ( 1, 1, 1 ), 0, ( 0, 0, 0 ), 0 );
    elem.sort = 200;
    elem fadeovertime( time );
    elem.alpha = 1;
    return elem;
}

rev_option_y()
{
    return self.menu.constants.Option_y + self.menu.constants.Option_yInterval * self.menu.currentSelectedOptionIndex;
}

rev_select_flash()
{
    // the bar jumps to a small one and grows back
    self.menu.huds.selectShader setshader( "white", 80, 6 );
    self.menu.huds.selectShader scaleovertime( 0.09, 200, 18 );
}

rev_place( elem, x )
{
    elem moveovertime( 0.1 );
    elem.x = self.menu.xOffset + x;
}

rev_recolor( color )
{
    self fadeovertime( 0.12 );
    self.color = color;
}

noclip_broken()
{
    self iprintln( "^1Noclip is currently broken, sorry" );
}

movement_toggle( type )
{
    if ( self.movementType == type )
        self movement_set( "normal" );
    else
        self movement_set( type );
}

movement_on_death()
{
    self endon( "disconnect" );
    self endon( "end_anoclip" );
    self waittill( "death" );
    // in its own thread: switching off ends this one
    self thread movement_set( "normal" );
}

ufo_loop()
{
    // same numbers as the PS3 code: 9 units flat and 8 up/down, every 15 ms
    self.anoclip.entity = spawn( "script_origin", self.origin );
    self playerlinkto( self.anoclip.entity );
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "end_anoclip" );

    for (;;)
    {
        stick = self getnormalizedmovement();
        yaw = ( 0, self getplayerangles()[1], 0 );
        step = 30 * ( stick[0] * anglestoforward( yaw ) + stick[1] * anglestoright( yaw ) );

        if ( self adsbuttonpressed() )
            step = step - ( 0, 0, 26 );

        if ( self attackbuttonpressed() )
            step = step + ( 0, 0, 26 );

        self.anoclip.entity.origin = self.anoclip.entity.origin + step;
        wait 0.05;
    }
}

heli_loop()
{
    // Flight model from the PS3 code (DoHelicopter). It ran every 15 ms, a script runs
    // every 50 ms, so each step is multiplied by 50 / 15.
    self endon( "disconnect" );
    self endon( "death" );
    self endon( "end_anoclip" );
    ticks = 50 / 15;
    tilt = 0;
    roll = 0;
    yaw = self getplayerangles()[1];
    place = self.origin + ( 0, 0, 1500 );
    self.anoclip.entity = spawn( "script_model", place );
    self.anoclip.entity setmodel( "veh_t6_air_attack_heli_mp_light" );
    self.anoclip.entity notsolid();
    self.anoclip.entity.angles = ( 0, yaw, 0 );
    self setorigin( place );
    self playerlinkto( self.anoclip.entity );
    self disableweapons();
    self hide();
    self set_invulnerable( 1 );
    self setclientthirdperson( 1 );

    if ( self ishost() )
        setdvar( "cg_thirdPersonRange", "800" );

    reload = 0;

    for (;;)
    {
        stick = self getnormalizedmovement();
        turn = 0;
        climb = 0;

        if ( self adsbuttonpressed() )
            turn = turn + 3.5;

        if ( self attackbuttonpressed() )
            turn = turn - 3.5;

        if ( self fragbuttonpressed() )
            climb = climb + 18;

        if ( self secondaryoffhandbuttonpressed() )
            climb = climb - 18;

        yaw = yaw + turn * ticks;
        tilt = heli_tilt( tilt, stick[0], ticks );
        roll = heli_tilt( roll, stick[1], ticks );
        flat = ( 0, yaw, 0 );
        // full stick is 127 on the pad, and the PS3 code moves a quarter of that
        push = stick[0] * anglestoforward( flat ) + stick[1] * anglestoright( flat );
        place = place + ( 127 * 0.25 * cos( tilt ) * ticks ) * push + ( 0, 0, ( climb - 1 ) * ticks );
        angles = ( tilt, yaw, roll );
        self.anoclip.entity moveto( place, 0.05 );
        self.anoclip.entity rotateto( angles, 0.05 );
        reload = reload - 1;

        if ( self changeseatbuttonpressed() && reload <= 0 )
        {
            aim = anglestoforward( angles );
            muzzle = place + 150 * aim - ( 0, 0, 100 );
            magicbullet( "ai_tank_drone_rocket_mp", muzzle, muzzle + 1000 * aim, self );
            reload = 3;
        }

        wait 0.05;
    }
}

heli_tilt( angle, stick, ticks )
{
    angle = angle + 2 * stick * ticks;

    if ( angle > 27 )
        angle = 27;

    if ( angle < -27 )
        angle = -27;

    back = 0.5 * ticks;

    if ( angle >= back )
        return angle - back;

    if ( angle <= -1 * back )
        return angle + back;

    return 0;
}

heli_stop()
{
    self noclip_stop();
    self setclientthirdperson( self.thirdperson );

    if ( self ishost() )
        setdvar( "cg_thirdPersonRange", "120" );

    self enableweapons();

    if ( !self.invisible )
        self show();

    if ( !self.godmode )
        self set_invulnerable( 0 );
}

infinite_killstreaks()
{
    if ( self.infinite_ks )
    {
        self notify( "end_infinite_ks" );
        self.infinite_ks = 0;
        self iprintln( "Unlimited KS ^1OFF" );
        return;
    }

    self.infinite_ks = 1;
    self iprintln( "Unlimited KS ^2ON" );
    self endon( "disconnect" );
    self endon( "end_infinite_ks" );

    for (;;)
    {
        weapons = self getweaponslist();

        for ( i = 0; i < weapons.size; i++ )
        {
            if ( maps\mp\killstreaks\_killstreaks::iskillstreakweapon( weapons[i] ) )
                self setweaponammoclip( weapons[i], 1 );
        }

        wait 0.05;
    }
}

crosshair_toggle()
{
    if ( isdefined( self.crosshair.hudelem ) )
        self crosshair_set( "" );
    else
        self crosshair_set( "+" );
}

vision_cycle()
{
    names = strtok( "default|infrared|remote_mortar_infrared|taser_mine_shock", "|" );
    labels = strtok( "default|night|black & white|bright", "|" );
    self.vision_index = ( self.vision_index + 1 ) % names.size;
    self vision_set( names[self.vision_index] );
    self iprintln( "Vision " + labels[self.vision_index] + " ^2set ^7(" + ( self.vision_index + 1 ) + "/4)" );
}

debug_model()
{
    if ( self.fakemodel.enabled )
    {
        self model_set( "" );
        self iprintln( "Debug player model ^1OFF" );
    }
    else
    {
        self iprintln( "Debug player model ^2ON" );
        self model_set( "defaultactor" );
    }
}

head_cycle()
{
    models = strtok( "t6_wpn_supply_drop_trap|t6_wpn_supply_drop_detect|defaultvehicle|t6_wpn_turret_sentry_gun", "|" );
    labels = strtok( "black package|red package|debug vehicle|sentry gun|default", "|" );

    if ( isdefined( self.head_model ) )
    {
        self detach( self.head_model, "j_head" );
        self.head_model = undefined;
    }

    if ( self.head_index < models.size )
    {
        self.head_model = models[self.head_index];
        self attach( self.head_model, "j_head" );
    }

    self iprintln( "Head set to ^2" + labels[self.head_index] );
    self.head_index = ( self.head_index + 1 ) % labels.size;
}

electric_field()
{
    if ( self.electric )
    {
        self notify( "end_electric" );
        self.electric = 0;
        self iprintln( "Electric field ^1OFF" );
        return;
    }

    self.electric = 1;
    self iprintln( "Electric field ^2ON" );
    self endon( "disconnect" );
    self endon( "end_electric" );

    for (;;)
    {
        if ( self is_playing() )
        {
            playfxontag( level.fxlist.emp_drone_damage, self, "j_head" );
            playfxontag( level.fxlist.emp_drone_damage, self, "tag_origin" );
            playfxontag( level.fxlist.emp_drone_damage, self, "pelvis" );
            playfxontag( level.fxlist.emp_drone_damage, self, "torso_stabilizer" );
            self shock_others( 100, 150, 50 );
        }

        wait 1.5;
    }
}

shock_others( range, most, least )
{
    players = get_players_list();

    for ( i = 0; i < players.size; i++ )
    {
        gap = distance( self.origin, players[i].origin );

        if ( players[i] != self && gap < range && players[i] is_playing() && !self is_teammate( players[i] ) )
            players[i] dodamage( most - ( most - least ) * gap / range, self.origin, self );
    }
}

aimbot_toggle()
{
    if ( self.aimbot.mode == "none" )
        self aimbot_set_mode( "fair" );
    else
        self aimbot_set_mode( "none" );
}

aimbot_unfair()
{
    if ( self.aimbot.mode == "unfair" )
        self aimbot_set_mode( "fair" );
    else
        self aimbot_set_mode( "unfair" );
}

aimbot_next_tag()
{
    tags = strtok( "j_head|j_neck|j_shoulder_le|j_shoulder_ri|j_elbow_le|j_elbow_ri|j_knee_le|j_knee_ri|j_ankle_le|j_ankle_ri", "|" );
    labels = strtok( "head|neck|left shoulder|right shoulder|left elbow|right elbow|left knee|right knee|left ankle|right ankle", "|" );
    self.tag_index = ( self.tag_index + 1 ) % tags.size;
    self.aimbot.tag = tags[self.tag_index];
    self iprintln( "Aim to ^2" + labels[self.tag_index] + " ^7(" + ( self.tag_index + 1 ) + "/10)" );
}

camo_random()
{
    self camo_set( randomintrange( 1, 45 ) );
    self iprintln( "New camo ^2given" );
}

weapon_named( name, label )
{
    self weapon_give( name );
    self iprintln( label + " ^2given" );
}

projectile_blast( type, label )
{
    self notify( "end_projectile" );
    self.projectile = type;
    self iprintln( "Projectile ^2" + label );
    self endon( "disconnect" );
    self endon( "end_projectile" );

    for (;;)
    {
        self waittill( "weapon_fired" );
        spot = self aim_position();

        if ( type == "nuke" )
        {
            playfx( level.fxlist.nuke, spot );
            self radiusdamage( spot, 300, 400, 80, self );
        }
        else
            self radiusdamage( spot, 100, 200, 20, self );
    }
}

teleport_all_to_me()
{
    self group_to_me( list_everyone( self is_menu_host(), 0 ) );
}

teleport_all_to_sky()
{
    self group_to_sky( list_everyone( self is_menu_host(), 0 ) );
}

all_toggle( what )
{
    on = !isdefined( level.all_state[what] ) || !level.all_state[what];
    level.all_state[what] = on;
    list = list_everyone( self is_menu_host(), 1 );

    if ( what == "god" )
        self group_god_mode( list, on );
    else if ( what == "ammo" )
        self group_ammo( list, on );
    else if ( what == "vsat" )
        self group_uav( list, on );
    else if ( what == "freeze" )
        self group_freeze( list_everyone( self is_menu_host(), 0 ), on );
    else if ( what == "antiquit" )
        self group_antiquit( list_everyone( 0, 0 ), on );
    else if ( what == "ks" || what == "invisible" )
    {
        for ( i = 0; i < list.size; i++ )
        {
            if ( what == "ks" && list[i].infinite_ks != on )
                list[i] thread infinite_killstreaks();
            else if ( what == "invisible" && list[i].invisible != on )
                list[i] thread invisibility();
        }
    }
}

all_kick()
{
    self group_kick( list_everyone( 0, 0 ) );
}

player_killstreaks( player )
{
    if ( player.infinite_ks )
        self tell_about( player, "Unlimited KS ^1OFF" );
    else
        self tell_about( player, "Unlimited KS ^2ON" );

    player infinite_killstreaks();
}

lobby_advertise()
{
    if ( level.advert.enabled )
    {
        level notify( "end_advert" );
        level.advert.enabled = 0;
        self iprintln( "Advertise ^1OFF" );
        return;
    }

    level.advert.enabled = 1;
    self iprintln( "Advertise ^2ON" );
    level endon( "end_advert" );

    for (;;)
    {
        iprintlnbold( level.advert.text );
        wait 8;
    }
}

lobby_advertise_text()
{
    text = self ask_text( self.keyboardType, "Enter your advertise text", "", 40 );

    if ( isdefined( text ) )
        level.advert.text = text;
}

forge_mode()
{
    if ( self.forge )
    {
        self notify( "end_forge" );
        self forge_drop();
        self.forge = 0;
        self iprintln( "Forge mode ^1OFF" );
        return;
    }

    self.forge = 1;
    self iprintln( "Forge mode ^2ON" );
    self iprintln( "Hold [{+smoke}] to pickup elements" );
    self endon( "disconnect" );
    self endon( "end_forge" );

    for (;;)
    {
        if ( self secondaryoffhandbuttonpressed() && self is_playing() && self.movementType != "helicopter" )
        {
            if ( !isdefined( self.forge_entity ) )
            {
                self.forge_entity = self forge_find();

                if ( isdefined( self.forge_entity ) && isplayer( self.forge_entity ) )
                    self.forge_entity freezecontrols( 1 );
            }

            if ( isdefined( self.forge_entity ) )
                self.forge_entity move_to( self geteye() + 140 * anglestoforward( self getplayerangles() ) - ( 0, 0, 10 ) );
        }
        else
            self forge_drop();

        wait 0.05;
    }
}

forge_drop()
{
    if ( isdefined( self.forge_entity ) && isplayer( self.forge_entity ) && self.forge_entity.movementType != "freeze" )
        self.forge_entity freezecontrols( 0 );

    self.forge_entity = undefined;
}

forge_find()
{
    if ( !self.forge_nearest )
    {
        found = self aim_entity();

        if ( !isdefined( found ) )
            return undefined;

        if ( isplayer( found ) )
        {
            if ( self can_pickup( found ) )
                return found;

            return undefined;
        }

        if ( self.forge_all )
            return found;

        return undefined;
    }

    best = self nearest_player();

    if ( !self.forge_all )
        return best;

    things = getentarray( "script_model", "classname" );

    for ( i = 0; i < things.size; i++ )
    {
        if ( !isdefined( best ) || distancesquared( self.origin, things[i].origin ) < distancesquared( self.origin, best.origin ) )
            best = things[i];
    }

    return best;
}

forge_entities()
{
    self.forge_all = !self.forge_all;

    if ( self.forge_all )
        self iprintln( "Pickup ^2all entity type" );
    else
        self iprintln( "Only pickup ^2clients" );
}

forge_method()
{
    self.forge_nearest = !self.forge_nearest;

    if ( self.forge_nearest )
        self iprintln( "Pickup ^2the nearest object" );
    else
        self iprintln( "Pickup ^2objects by aim" );
}

forge_spawn( object )
{
    self object_spawn_at_aim( object );
}

build_mainmodsmenu()
{
    self add_category( "mainmodsmenu", "Main Mods Menu", "mainmenu" );
    self add_option( "mainmodsmenu", "God mode", ::god_mode );
    self add_option( "mainmodsmenu", "Advanced noclip", ::noclip_broken );
    self add_option( "mainmodsmenu", "Bind noclip to R1", ::noclip_broken );
    self add_option( "mainmodsmenu", "Ufo mode", ::movement_toggle, "ufo" );
    self add_option( "mainmodsmenu", "Infinite ammo", ::infinite_ammo );
    self add_option( "mainmodsmenu", "Unlimited VSat", ::constant_uav );
    self add_option( "mainmodsmenu", "Unlimited KS", ::infinite_killstreaks );
    self add_option( "mainmodsmenu", "Invisibility", ::invisibility );
    self add_option( "mainmodsmenu", "Freeze", ::movement_toggle, "freeze" );
    self add_option( "mainmodsmenu", "Field of view", ::fov_cycle );
    self add_option( "mainmodsmenu", "Set all perks", ::perks_all );
    self add_option( "mainmodsmenu", "Suicide", ::suicide_me );
}

build_funmenu()
{
    self add_category( "funmenu", "Fun Menu", "mainmenu" );
    self add_option( "funmenu", "Crosshair +", ::crosshair_toggle );
    self add_option( "funmenu", "Speed x2", ::speed_x2 );
    self add_option( "funmenu", "Clone me", ::clone_me );
    self add_option( "funmenu", "Teleport gun", ::teleport_gun );
    self add_option( "funmenu", "Third person", ::third_person );
    self add_option( "funmenu", "Change vision", ::vision_cycle );
    self add_option( "funmenu", "Debug model", ::debug_model );
    self add_option( "funmenu", "Change head", ::head_cycle );
    if ( self is_admin() )
        self add_option( "funmenu", "Mortar strike", ::mortar_strike );
    if ( self is_admin() )
        self add_option( "funmenu", "Pilot helicopter", ::movement_toggle, "helicopter" );
    if ( self is_admin() )
        self add_option( "funmenu", "Electric field", ::electric_field );
}

build_aimbotmenu()
{
    self add_category( "aimbotmenu", "Aimbot Menu", "mainmenu" );
    self add_option( "aimbotmenu", "Aimbot", ::aimbot_toggle );
    self add_option( "aimbotmenu", "Aiming required", ::aimbot_toggle_option, "aiming" );
    self add_option( "aimbotmenu", "Unfair mode", ::aimbot_unfair );
    self add_option( "aimbotmenu", "Aim to ...", ::aimbot_next_tag );
    self add_option( "aimbotmenu", "Through walls", ::aimbot_toggle_option, "throughWalls" );
}

build_weaponmenu()
{
    self add_category( "weaponmenu", "Weapon Menu", "mainmenu" );
    self add_option( "weaponmenu", "New camo", ::camo_random );
    self add_option( "weaponmenu", "Peacekeeper", ::weapon_named, "peacekeeper_mp", "Peacekeeper" );
    self add_option( "weaponmenu", "AS-50", ::weapon_named, "as50_mp", "AS-50" );
    self add_option( "weaponmenu", "AN-94", ::weapon_named, "an94_mp", "AN-94" );
    self add_option( "weaponmenu", "RPG", ::weapon_named, "usrpg_mp", "RPG" );
    self add_option( "weaponmenu", "Death Machine", ::weapon_named, "minigun_mp", "Death Machine" );
    self add_option( "weaponmenu", "War Machine", ::weapon_named, "m32_mp", "War Machine" );
    self add_option( "weaponmenu", "Weapon cycle", ::weapon_cycle );
}

build_killstreakmenu()
{
    self add_category( "killstreakmenu", "Killstreak Menu", "mainmenu" );
    self add_option( "killstreakmenu", "Radar", ::killstreak_give, "radar_mp", "Radar" );
    self add_option( "killstreakmenu", "CounterUAV", ::killstreak_give, "counteruav_mp", "CounterUAV" );
    self add_option( "killstreakmenu", "Care package", ::killstreak_give, "inventory_supply_drop_mp", "Care package" );
    self add_option( "killstreakmenu", "Guardian", ::killstreak_give, "microwaveturret_mp", "Guardian" );
    self add_option( "killstreakmenu", "Hellstorm", ::killstreak_give, "remote_missile_mp", "Hellstorm" );
    self add_option( "killstreakmenu", "Mortar", ::killstreak_give, "planemortar_mp", "Mortar" );
    self add_option( "killstreakmenu", "Turret", ::killstreak_give, "autoturret_mp", "Turret" );
    self add_option( "killstreakmenu", "DragonFire", ::killstreak_give, "qrdrone_mp", "DragonFire" );
    self add_option( "killstreakmenu", "AGR", ::killstreak_give, "inventory_ai_tank_drop_mp", "AGR" );
    self add_option( "killstreakmenu", "Escort drone", ::killstreak_give, "helicopter_guard_mp", "Escort drone" );
    self add_option( "killstreakmenu", "EMP", ::killstreak_give, "emp_mp", "EMP" );
    self add_option( "killstreakmenu", "Warthog", ::killstreak_give, "straferun_mp", "Warthog" );
    self add_option( "killstreakmenu", "Lodestar", ::killstreak_give, "remote_mortar_mp", "Lodestar" );
    self add_option( "killstreakmenu", "Dogs", ::killstreak_give, "dogs_mp", "Dogs" );
    self add_option( "killstreakmenu", "Swarm", ::killstreak_give, "missile_swarm_mp", "Swarm" );
    self add_option( "killstreakmenu", "Package marker", ::killstreak_give, "microwaveturret_drop_mp", "Package marker" );
}

build_projectilemenu()
{
    self add_category( "projectilemenu", "Projectile Menu", "mainmenu" );
    self add_option( "projectilemenu", "Default", ::projectile_set, "none", "default" );
    self add_option( "projectilemenu", "Smaw", ::projectile_set, "smaw_mp", "Smaw" );
    self add_option( "projectilemenu", "RPG", ::projectile_set, "usrpg_mp", "RPG" );
    self add_option( "projectilemenu", "Arrow", ::projectile_set, "crossbow_mp", "Arrow" );
    self add_option( "projectilemenu", "Grenade launcher", ::projectile_set, "inventory_m32_mp", "Grenade launcher" );
    self add_option( "projectilemenu", "AGR rocket", ::projectile_set, "ai_tank_drone_rocket_mp", "AGR rocket" );
    self add_option( "projectilemenu", "Missile", ::projectile_set, "remote_missile_bomblet_mp", "Missile" );
    self add_option( "projectilemenu", "Explosive bullet", ::projectile_blast, "explosive", "explosive bullet" );
    self add_option( "projectilemenu", "Nuke", ::projectile_blast, "nuke", "nuke" );
}

build_playermenu()
{
    self add_category( "playermenu", "Players Menu", "mainmenu" );
    players = get_players_list();

    for ( i = 0; i < players.size; i++ )
        self build_player_page( players[i], "pMenu_" + i );
}

build_allplayersmenu()
{
    self add_category( "allplayersmenu", "All Players Menu", "mainmenu" );
    self add_option( "allplayersmenu", "God mode", ::all_toggle, "god" );
    self add_option( "allplayersmenu", "Infinite Ammo", ::all_toggle, "ammo" );
    self add_option( "allplayersmenu", "Unlimited VSat", ::all_toggle, "vsat" );
    self add_option( "allplayersmenu", "Unlimited KS", ::all_toggle, "ks" );
    self add_option( "allplayersmenu", "Invisibility", ::all_toggle, "invisible" );
    self add_option( "allplayersmenu", "Freeze", ::all_toggle, "freeze" );
    if ( self is_menu_host() )
        self add_option( "allplayersmenu", "Kick", ::all_kick );
    self add_option( "allplayersmenu", "Antiquit", ::all_toggle, "antiquit" );
}

build_teleportmenu()
{
    self add_category( "teleportmenu", "Teleport Menu", "mainmenu" );
    self add_option( "teleportmenu", "Save my location", ::location_save );
    self add_option( "teleportmenu", "Teleport me to saved loc.", ::teleport_saved );
    self add_option( "teleportmenu", "Teleport me to sky", ::teleport_sky );
    self add_option( "teleportmenu", "Teleport me to crosshair", ::teleport_crosshair );
    if ( self is_admin() )
        self add_option( "teleportmenu", "Teleport all to me", ::teleport_all_to_me );
    if ( self is_admin() )
        self add_option( "teleportmenu", "Teleport all to sky", ::teleport_all_to_sky );
    if ( self is_menu_host() )
        self add_option( "teleportmenu", "Auto teleport all to saved loc.", ::teleport_all_loop );
}

build_lobbymenu()
{
    self add_category( "lobbymenu", "Lobby Menu", "mainmenu" );
    self add_option( "lobbymenu", "Super speed", ::lobby_super_speed );
    self add_option( "lobbymenu", "Super jump", ::lobby_super_jump );
    self add_option( "lobbymenu", "Timescale", ::lobby_timescale );
    self add_option( "lobbymenu", "Fast restart", ::lobby_restart, 0 );
    self add_option( "lobbymenu", "Unlimited time, lives & score", ::lobby_unlimited_game );
    self add_option( "lobbymenu", "Advertise", ::lobby_advertise );
    self add_option( "lobbymenu", "Advertise text", ::lobby_advertise_text );
    self add_option( "lobbymenu", "DoHearts", ::lobby_doheart );
    self add_option( "lobbymenu", "DoHearts text", ::lobby_doheart_text );
    self add_option( "lobbymenu", "Scrollbar", ::lobby_scrollbar );
    self add_option( "lobbymenu", "Typewriter message", ::lobby_message_prompt );
    self add_option( "lobbymenu", "Spawn a bot", ::bots_add, 1 );
    self add_option( "lobbymenu", "Kick bots", ::bots_kick );
    self add_option( "lobbymenu", "Fire rain", ::lobby_firerain );
}

build_mapmenu()
{
    self add_category( "mapmenu", "Map Menu", "mainmenu" );

    for ( i = 0; i < level.gamelists.mapnamelist.size; i++ )
        self add_option( "mapmenu", level.gamelists.mapnamelist[i], ::lobby_change_map, level.gamelists.maplist[i] );
}

build_gametypemenu()
{
    self add_category( "gametypemenu", "Gametype Menu", "mainmenu" );

    for ( i = 0; i < level.gamelists.gametypenamelist.size; i++ )
        self add_option( "gametypemenu", level.gamelists.gametypenamelist[i], ::lobby_change_gametype, level.gamelists.gametypelist[i] );
}

build_accountmenu()
{
    self add_category( "accountmenu", "Account Menu", "mainmenu" );
    self add_option( "accountmenu", "Unlock all trophies", ::trophies_unlock );
}

build_forgemenu()
{
    self add_category( "forgemenu", "Forge Menu", "mainmenu" );
    self add_option( "forgemenu", "Forge mode", ::forge_mode );
    self add_option( "forgemenu", "Pick-up entities", ::forge_entities );
    self add_option( "forgemenu", "Pick-up method", ::forge_method );
    self add_option( "forgemenu", "Spawn black package", ::forge_spawn, level.objectSpawnBlackPackage );
    self add_option( "forgemenu", "Spawn red package", ::forge_spawn, level.objectSpawnRedGlowPackage );
    self add_option( "forgemenu", "Spawn AGR model", ::forge_spawn, level.objectSpawnDroneTank );
}

build_hostmenu()
{
    self add_category( "hostmenu", "Host Menu", "mainmenu" );
    self add_option( "hostmenu", "Redboxes", ::colorboxes );
}

build_thememenu()
{
    self add_category( "thememenu", "Theme Menu", "mainmenu" );
    self add_option( "thememenu", "Blue shaders", ::theme_set_color, "blue" );
    self add_option( "thememenu", "Red shaders", ::theme_set_color, "red" );
    self add_option( "thememenu", "Green shaders", ::theme_set_color, "green" );
    self add_option( "thememenu", "Yellow shaders", ::theme_set_color, "yellow" );
    self add_option( "thememenu", "Black shaders", ::theme_set_color, "black" );
    self add_option( "thememenu", "Black background", ::theme_set_background, ( 0, 0, 0 ) );
    self add_option( "thememenu", "Blue background", ::theme_set_background, ( 0, 0, 0.45 ) );
    self add_option( "thememenu", "Red background", ::theme_set_background, ( 0.45, 0, 0 ) );
    self add_option( "thememenu", "Green background", ::theme_set_background, ( 0, 0.35, 0 ) );
    self add_option( "thememenu", "Yellow background", ::theme_set_background, ( 0.45, 0.45, 0 ) );
    self add_option( "thememenu", "Move menu", ::theme_slide );
}

build_player_page( player, page )
{
    label = player get_status().prefix + player get_real_name();

    if ( self outranks( player ) )
        self add_option( "playermenu", label, ::open_category, page );
    else
        self add_option( "playermenu", label, ::open_category, page, "^1Cannot access to a " + player get_status().name + " player" );

    self add_category( page, player get_real_name(), "playermenu" );
    self add_option( page, "God mode", ::player_god_mode, player );
    self add_option( page, "Infinite Ammo", ::player_ammo, player );
    self add_option( page, "Unlimited VSat", ::player_uav, player );
    self add_option( page, "Unlimited KS", ::player_killstreaks, player );
    self add_option( page, "Invisibility", ::player_invisible, player );
    self add_option( page, "Freeze", ::player_freeze, player );
    self add_option( page, "Kick", ::player_kick, player );
    self add_option( page, "Give VIP menu", ::player_give_vip, player );

    if ( self is_menu_host() )
        self add_option( page, "Give Admin menu", ::player_give_admin, player );

    if ( self is_menu_host() )
        self add_option( page, "Remove menu access", ::player_remove_access, player );
    self add_option( page, "Teleport to me", ::player_to_me, player );
    self add_option( page, "Teleport to sky", ::player_to_sky, player );
    self add_option( page, "Suicide", ::player_suicide, player );
    self add_option( page, "Explode", ::player_explode, player );
    self add_option( page, "Spinning mode", ::player_spin, player );
    self add_option( page, "Antiquit", ::player_antiquit, player );
    self add_option( page, "Take all", ::player_take_weapons, player );
}
