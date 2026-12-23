#pragma once

enum game {
    NONE,

    T5_CP,
    T5_MP,

    T6_SP,
    T6_ZM,
    T6_MP,

    T7,

    T8,

    IW6_MP,

    H1_MP,
};

struct gameInfo {
    game id;
    const char* label;
    uint64_t detect;             // address of detectText, relative to the image base
    const char* detectText;
    uint64_t DB_FindXAssetHeader;
    const char* script;
    const char* folder;
};

inline constexpr gameInfo gameTable[] = {
    { T5_CP, "T5_CP", 0x6E0556, "ui_multiplayer", 0x161A80, "maps/gametypes/cmp.gsc",              "/data/Loadstone/t5_cp" },
    { T5_MP, "T5_MP", 0x761B3B, "ui_multiplayer", 0x1CEA30, "maps/mp/gametypes/_clientids.gsc",    "/data/Loadstone/t5_mp" },

    { T6_SP, "T6_SP", 0x815B23, "ui_multiplayer", 0x1A6360, "maps/_callbacksetup.gsc",             "/data/Loadstone/t6/sp" },
    { T6_ZM, "T6_ZM", 0x952FC4, "ui_multiplayer", 0x1BFED0, "maps/mp/gametypes_zm/_clientids.gsc", "/data/Loadstone/t6/zm" },
    { T6_MP, "T6_MP", 0x956564, "ui_multiplayer", 0x1BED60, "maps/mp/gametypes/_clientids.gsc",    "/data/Loadstone/t6/mp" },

    // Black Ops III 1.33. Every mode shares one executable and one entry script.
    { T7, "T7", 0x12D49B2, "scriptparsetree", 0x8591B0, "scripts/shared/duplicaterender_mgr.gsc", "/data/Loadstone/t7" },

    // Black Ops 4 1.26. Precompiled script. Multiplayer has no human AI, so this one is safe to stand in for.
    { T8, "T8", 0x199EE87, "scriptparsetree", 0xDA44B0, "scripts/core_common/ai/systems/ai_interactables.gsc", "/data/Loadstone/t8" },

    // Ghosts 1.21 multiplayer. The script is precompiled; it stands in for maps/mp/gametypes/_playercards.
    { IW6_MP, "IW6_MP", 0x8251D7, "IsMultiplayer", 0x25FC10, "1499", "/data/Loadstone/iw6/mp" },

    // Modern Warfare Remastered 1.15 multiplayer. Precompiled scripts; any script with a file of its name is replaced.
    { H1_MP, "H1_MP", 0xB936F2, "maps/mp/agents/_scriptedAgents", 0x5B6590, nullptr, "/data/Loadstone/h1/mp" },
};

extern const gameInfo* g_game;

inline bool isT5() {
    return g_game && g_game->id <= T5_MP;
}

inline bool isT6() {
    return g_game && g_game->id >= T6_SP && g_game->id <= T6_MP;
}

inline bool isT7() {
    return g_game && g_game->id == T7;
}

inline bool isT8() {
    return g_game && g_game->id == T8;
}

inline bool isIW6() {
    return g_game && g_game->id == IW6_MP;
}

inline bool isH1() {
    return g_game && g_game->id == H1_MP;
}

enum assetType {
    ASSET_SCRIPTFILE_IW6 = 0x2C,
    ASSET_SCRIPTFILE_H1 = 0x30,
    ASSET_RAWFILE_T5 = 0x24,
    ASSET_SCRIPTPARSETREE_T6 = 0x31,
    ASSET_SCRIPTPARSETREE_T7 = 0x36,
    ASSET_SCRIPTPARSETREE_T8 = 0x30,
};

struct rawFileData {
    int32_t inflatedSize;
    int32_t compressedSize;
};

struct xAsset {
    const char* name;
    int32_t len;
    const char* buffer;
};

typedef xAsset rawFile;
typedef xAsset scriptParseTree;

// Black Ops 4 knows its assets by a hash of the name, not the name.
struct scriptParseTreeT8 {
    uint64_t name;
    uint64_t unused;
    const char* buffer;
    uint32_t len;
};
static_assert(sizeof(scriptParseTreeT8) == 0x20, "layout the engine expects");

struct scriptFile {
    const char* name;
    int32_t compressedLen;
    int32_t len;
    int32_t bytecodeLen;
    const char* buffer;
    uint8_t* bytecode;
};
static_assert(sizeof(scriptFile) == 0x28, "layout the engine expects");

inline constexpr uint64_t GSC_MAGIC_T6 = 0x06000A0D43534780ull;
inline constexpr uint64_t GSC_MAGIC_T7 = 0x1C000A0D43534780ull;
inline constexpr uint64_t GSC_MAGIC_T8 = 0x36000A0D43534780ull;

// Black Ops 4 takes five arguments and Black Ops III four; the older games ignore the extra ones. All are passed
// on whole, so nothing a game needs is cut off.
using DB_FindXAssetHeader_t = void* (*)(int, const char*, uint64_t, uint64_t, uint64_t);
inline DB_FindXAssetHeader_t DB_FindXAssetHeader_s;
