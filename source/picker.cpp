#include "headers.hpp"
#include "picker.hpp"

#include <math.h>
#include <pad.h>

#include <algorithm>
#include <atomic>
#include <string>

declareDetour(R_EndFrame)
declareDetour(scePadReadState)

static int64_t (*R_EndFrame_s)();
static int (*scePadReadState_s)(int32_t handle, ScePadData* data);

// Black Ops II 1.11, codmp.elf, relative to the image base
#define T6_R_EndFrame           0x771FD0
#define T6_R_RegisterMaterial   0x767C90
#define T6_DrawQuad             0x7715C0
#define T6_UI_GetFontHandle     0x3CB650
#define T6_UI_TextWidth         0x3CB790
#define T6_UI_DrawText          0x3CB800
#define T6_CL_DrawStretchPic    0x10A970
#define T6_scrPlaceView         0x10B37D0
#define T6_connectionState      0xFFE028

using R_RegisterMaterial_t = void* (*)(const char* name, int imageTrack, int errorIfMissing, int waitTime);
using DrawQuad_t = void (*)(const float* corners, const float* color, void* material, float w);
using UI_GetFontHandle_t = void* (*)(const float* place, int font, float scale);
using UI_TextWidth_t = int (*)(int client, const char* text, int maxChars, void* font, float scale);
using UI_DrawText_t = void (*)(const float* place, const char* text, int maxChars, void* font, int horz, int vert,
    float x, float y, float scale, const float* color, int style, int client);
using CL_DrawStretchPic_t = void (*)(const float* place, int horz, int vert, const float* color, void* material,
    float x, float y, float w, float h, float s0, float t0, float s1, float t1);

template <typename T>
static T gameFunction(uint64_t offset) {
    return (T)rebaseAddress(offset);
}

struct glyph {
    uint16_t letter;
    int8_t x0;
    int8_t y0;
    uint8_t dx;
    uint8_t pixelWidth;
    uint8_t pixelHeight;
    float s0;
    float t0;
    float s1;
    float t1;
};
static_assert(sizeof(glyph) == 24, "layout the engine uses");

struct fontInfo {
    const char* name;
    int32_t pixelHeight;
    int32_t isScalingAllowed;
    int32_t glyphCount;
    int32_t kerningPairsCount;
    void* material;
    void* glowMaterial;
    const glyph* glyphs;
    const void* kerningPairs;
};
static_assert(sizeof(fontInfo) == 56, "layout the engine uses");

// ---- the design, in 1920 x 1080 pixels

// the list sits in the middle of the screen's width, its last row this far down
static const float LAST_ROW_Y = 620.0f;
static const float ROW = 46.0f;
static const float SLANT = 0.28f;
static const float BLADE_LEFT = 30.0f;
static const float BLADE_WIDTH = 360.0f;
static const float BLADE_WIDTH_MAX = 680.0f;
static const float BLADE_HEIGHT = 42.0f;
static const float NAME_SIZE = 29.0f;
static const float NAME_SIZE_PICKED = 34.0f;
static const int ROWS = 7;

static const float CLOSE_TIME = 0.22f;
static const float LOAD_TIME = 0.60f;

static float clamp01(float v) {
    return v < 0.0f ? 0.0f : v > 1.0f ? 1.0f : v;
}

static float mix(float a, float b, float t) {
    return a + (b - a) * t;
}

static float easeOut(float t) {
    const float r = 1.0f - clamp01(t);
    return 1.0f - r * r * r * r;
}

// goes a little too far and settles
static float easeBack(float t) {
    t = clamp01(t) - 1.0f;
    return 1.0f + 2.2f * t * t * t + 1.2f * t * t;
}

struct slide {
    float from;
    float to;
    double start;

    void set(float v) {
        from = to = v;
        start = 0.0;
    }

    float at(double now, float seconds) const {
        return mix(from, to, easeOut((float)(now - start) / seconds));
    }

    void moveTo(float v, double now, float seconds) {
        from = at(now, seconds);
        to = v;
        start = now;
    }
};

// ---- shared between the pad hook, the frame hook and the script loader

static std::atomic<bool> g_open{ false };          // the pad belongs to the picker
static std::atomic<bool> g_openRequested{ false };
static std::atomic<int32_t> g_pad{ -1 };
static std::atomic<uint32_t> g_down{ 0 };
static std::atomic<uint32_t> g_pressed{ 0 };
static uint32_t g_hidden = 0;                      // stays hidden from the game until it is let go

static ScePthreadMutex g_pickLock;
static std::string g_pick;                         // as listed: "name.gsc", or a menu folder
static std::string g_pickMain;                     // the file that stands in for the entry script
static std::string g_pickDir;                      // the menu folder, empty for a loose script

// ---- only touched by the frame hook

struct menu {
    std::string name;       // file or folder name in the game's folder
    std::string main;       // path of its main script, inside the game's folder
    bool folder;
};

static std::vector<menu> g_files;
static int g_selected = 0;
static int g_top = 0;
static float g_bladeWidth = BLADE_WIDTH;
static float g_firstX, g_firstY;                   // where the top row is, set when the list opens
static slide g_blade, g_tip, g_scroll;
static double g_openedAt, g_closedAt, g_loadedAt, g_repeatAt;
static bool g_drawing = false;

static const float* g_place;
static void* g_white;
static void* g_font;
static bool g_fontReadable;

static double seconds() {
    return (double)sceKernelGetProcessTime() / 1000000.0;
}

static bool inLobby() {
    return *(const volatile int32_t*)rebaseAddress(T6_connectionState) == 0;
}

// ---- drawing

static float unitX(float px) {
    return (px * g_place[16] / 1920.0f - g_place[20]) / (g_place[30] * g_place[0]);
}

static float unitY(float px) {
    return (px * g_place[17] / 1080.0f - g_place[21]) / (g_place[30] * g_place[1]);
}

// the engine draws a size of 1.0 as 48 units
static float textScale(float px) {
    return px * g_place[17] / 1080.0f / (48.0f * g_place[30] * g_place[1]);
}

static const glyph* findGlyph(const fontInfo* font, uint8_t letter) {
    const int direct = letter - 0x20;

    if (direct >= 0 && direct < font->glyphCount && font->glyphs[direct].letter == letter)
        return &font->glyphs[direct];

    for (int i = 0; i < font->glyphCount; ++i)
        if (font->glyphs[i].letter == letter)
            return &font->glyphs[i];

    return nullptr;
}

// Slanted names are drawn from the font's own letters. Only if the font looks the way it should, and its letters
// add up to the width the game reports; otherwise the names are drawn straight by the game.
static bool fontReadable(void* handle) {
    const fontInfo* font = (const fontInfo*)handle;

    if (font->pixelHeight < 4 || font->pixelHeight > 256 || font->glyphCount < 96 || font->glyphCount > 0x10000 ||
        !quickPtr((uintptr_t)font->material) || !quickPtr((uintptr_t)font->glyphs))
        return false;

    const uintptr_t glyphs = (uintptr_t)font->glyphs;
    const size_t size = (size_t)font->glyphCount * sizeof(glyph);

    if (readableEnd(glyphs, size) < glyphs + size)
        return false;

    const char* sample = "teleport_flags";
    float width = 0.0f;

    for (const char* p = sample; *p; ++p) {
        const glyph* g = findGlyph(font, (uint8_t)*p);
        if (!g)
            return false;

        width += g->dx;
    }

    width *= 48.0f / font->pixelHeight;

    const float reported = (float)gameFunction<UI_TextWidth_t>(T6_UI_TextWidth)(0, sample, 0, handle, 1.0f);
    dbgPrint("[Picker] font %d px, %d letters, width %d, game says %d",
        font->pixelHeight, font->glyphCount, (int)width, (int)reported);

    return fabsf(width - reported) <= reported * 0.1f + 2.0f;
}

static bool readyToDraw() {
    g_place = (const float*)rebaseAddress(T6_scrPlaceView);

    // zero until the renderer has started
    if (!(g_place[0] > 0.0f) || !(g_place[1] > 0.0f) || !(g_place[30] > 0.0f) ||
        !(g_place[16] > 0.0f) || !(g_place[17] > 0.0f))
        return false;

    // one font for every size, so a name does not change shape while it grows
    void* font = gameFunction<UI_GetFontHandle_t>(T6_UI_GetFontHandle)(
        g_place, 0, textScale(NAME_SIZE_PICKED) * g_place[1]);
    if (!font)
        return false;

    if (!g_white)
        g_white = gameFunction<R_RegisterMaterial_t>(T6_R_RegisterMaterial)("white", 7, 1, -1);
    if (!g_white)
        return false;

    if (font != g_font) {
        g_font = font;
        g_fontReadable = fontReadable(font);
        dbgPrint("[Picker] names are drawn %s", g_fontReadable ? "slanted" : "straight");
    }

    return true;
}

static float nameWidth(const char* text, float px) {
    const float width = (float)gameFunction<UI_TextWidth_t>(T6_UI_TextWidth)(0, text, 0, g_font, 1.0f);
    return width * px / 48.0f;
}

static void drawSlantedQuad(float left, float right, float y, const float* color) {
    const float lean = SLANT * BLADE_HEIGHT / 2.0f;
    const float sx = g_place[16] / 1920.0f;
    const float sy = g_place[17] / 1080.0f;
    const float top = (y - BLADE_HEIGHT / 2.0f) * sy;
    const float bottom = (y + BLADE_HEIGHT / 2.0f) * sy;

    const float corners[8] = {
        (left + lean) * sx, top, (right + lean) * sx, top,
        (right - lean) * sx, bottom, (left - lean) * sx, bottom,
    };

    gameFunction<DrawQuad_t>(T6_DrawQuad)(corners, color, g_white, 1.0f);
}

static void drawBlade(float left, float right, float y, const float* color) {
    if (right <= left || left > 1960.0f || color[3] <= 0.0f)
        return;

    drawSlantedQuad(left, right, y, color);

    // a half transparent pixel on each side softens the slanted edges
    const float edge[4] = { color[0], color[1], color[2], color[3] * 0.4f };
    drawSlantedQuad(left - 1.0f, left, y, edge);
    drawSlantedQuad(right, right + 1.0f, y, edge);
}

// x is where the name starts at the height of the row's centre
static void drawName(const char* text, float x, float y, float px, const float* color, int maxStrips) {
    if (color[3] <= 0.0f || x > 1960.0f)
        return;

    if (!g_fontReadable) {
        gameFunction<UI_DrawText_t>(T6_UI_DrawText)(g_place, text, 0x7FFFFFFF, g_font, 1, 1,
            unitX(x), unitY(y + px * 0.255f), textScale(px), color, 0, 0);
        return;
    }

    const fontInfo* font = (const fontInfo*)g_font;
    const CL_DrawStretchPic_t stretchPic = gameFunction<CL_DrawStretchPic_t>(T6_CL_DrawStretchPic);

    const float size = px / font->pixelHeight;
    const glyph* capital = findGlyph(font, 'H');
    const float baseline = y + (capital ? -capital->y0 * size / 2.0f : px * 0.255f);

    for (const char* p = text; *p; ++p) {
        const glyph* g = findGlyph(font, (uint8_t)*p);
        if (!g && !(g = findGlyph(font, '.')))
            continue;

        const float left = x + g->x0 * size;
        const float top = baseline + g->y0 * size;
        const float width = g->pixelWidth * size;
        const float height = g->pixelHeight * size;

        x += g->dx * size;

        if (*p == ' ' || width <= 0.0f || height <= 0.0f)
            continue;

        // a slanted letter is a stack of thin strips, each a pixel further over than the one below it
        const int strips = std::clamp((int)ceilf(height / 3.5f), 1, maxStrips);
        const float step = height / strips;

        for (int i = 0; i < strips; ++i) {
            const float stripTop = top + step * i;
            const float stripLeft = left + SLANT * (y - (stripTop + step / 2.0f));

            const float ux = unitX(stripLeft), uy = unitY(stripTop);

            stretchPic(g_place, 1, 1, color, font->material, ux, uy,
                unitX(stripLeft + width) - ux, unitY(stripTop + step) - uy,
                g->s0, mix(g->t0, g->t1, (float)i / strips),
                g->s1, mix(g->t0, g->t1, (float)(i + 1) / strips));
        }
    }
}

// ---- the list

static bool endsWithGsc(const char* name) {
    const size_t len = strlen(name);
    return len > 4 && !strcasecmp(name + len - 4, ".gsc");
}

struct dirName {
    std::string name;
    bool folder;
};

static bool readFolder(const char* path, std::vector<dirName>& out) {
    // the kernel's directory record; the SDK keeps it in a separate header
    struct entry {
        uint32_t fileno;
        uint16_t reclen;
        uint8_t type;
        uint8_t namelen;
        char name[256];
    };

    static const size_t bufferSize = 0x10000;
    static const uint8_t directory = 4;
    alignas(8) static char buffer[bufferSize];

    out.clear();

    const int fd = sceKernelOpen(path, SCE_KERNEL_O_RDONLY | SCE_KERNEL_O_DIRECTORY, 0);
    if (fd < 0) {
        dbgPrint("[Picker] could not open %s (0x%X)", path, fd);
        return false;
    }

    int got;
    while ((got = sceKernelGetdents(fd, buffer, (int)bufferSize)) > 0) {
        for (int at = 0; at < got;) {
            const entry* e = (const entry*)(buffer + at);
            if (!e->reclen)
                break;

            if (e->fileno && e->name[0] != '.')
                out.push_back({ e->name, e->type == directory });

            at += e->reclen;
        }
    }

    sceKernelClose(fd);
    return true;
}

static bool isFile(const std::string& path) {
    SceKernelStat st;
    return sceKernelStat(path.c_str(), &st) >= 0 && !SCE_KERNEL_S_ISDIR(st.st_mode);
}

// A folder is a menu if it has the entry script (by its file name or its full game path), or just one .gsc file.
static std::string folderMain(const std::string& folder) {
    const std::string root = std::string(g_game->folder) + "/" + folder + "/";
    const char* slash = strrchr(g_game->script, '/');

    for (const char* wanted : { slash ? slash + 1 : g_game->script, g_game->script })
        if (isFile(root + wanted))
            return folder + "/" + wanted;

    std::vector<dirName> inside;
    if (!readFolder((std::string(g_game->folder) + "/" + folder).c_str(), inside))
        return "";

    std::string only;
    for (const dirName& d : inside) {
        if (d.folder || !endsWithGsc(d.name.c_str()))
            continue;

        if (!only.empty())
            return "";

        only = folder + "/" + d.name;
    }

    return only;
}

static void listFiles() {
    g_files.clear();

    std::vector<dirName> found;
    if (!readFolder(g_game->folder, found))
        return;

    for (const dirName& d : found) {
        if (d.folder) {
            const std::string main = folderMain(d.name);
            if (!main.empty())
                g_files.push_back({ d.name, main, true });
        }
        else if (endsWithGsc(d.name.c_str())) {
            g_files.push_back({ d.name, d.name, false });
        }
    }

    std::sort(g_files.begin(), g_files.end(), [](const menu& a, const menu& b) {
        return strcasecmp(a.name.c_str(), b.name.c_str()) < 0;
    });

    dbgPrint("[Picker] %d menus in %s", (int)g_files.size(), g_game->folder);
}

static std::string displayName(int i) {
    if (g_files.empty())
        return "no .gsc files";

    const menu& m = g_files[i];
    return m.folder ? m.name : m.name.substr(0, m.name.size() - 4);
}

static void openPicker(double now) {
    listFiles();

    scePthreadMutexLock(&g_pickLock);
    const std::string pick = g_pick;
    scePthreadMutexUnlock(&g_pickLock);

    g_selected = 0;
    for (size_t i = 0; i < g_files.size(); ++i)
        if (g_files[i].name == pick)
            g_selected = (int)i;

    g_top = std::clamp(g_selected - ROWS / 2, 0, std::max(0, (int)g_files.size() - ROWS));

    float longest = 0.0f;
    for (int i = 0; i < std::max(1, (int)g_files.size()); ++i)
        longest = std::max(longest, nameWidth(displayName(i).c_str(), NAME_SIZE_PICKED));

    g_bladeWidth = std::clamp(longest + BLADE_LEFT * 2.0f, BLADE_WIDTH, BLADE_WIDTH_MAX);

    // every row is a little further left than the one above, so the top one starts half that lean to the right
    const float below = (float)(std::clamp((int)g_files.size(), 1, ROWS) - 1);
    g_firstX = 960.0f - g_bladeWidth / 2.0f + BLADE_LEFT + below * ROW * SLANT / 2.0f;
    g_firstY = LAST_ROW_Y - below * ROW;

    g_blade.set((float)g_selected);
    g_tip.set((float)g_selected);
    g_scroll.set((float)g_top);

    g_openedAt = now;
    g_closedAt = g_loadedAt = 0.0;
    g_drawing = true;

    g_pressed = 0;
    g_open = true;
}

static void closePicker() {
    g_drawing = false;
    g_open = false;
}

static void moveTo(int i, double now) {
    g_selected = i;
    g_top = std::clamp(g_top, i - ROWS + 1, i);

    g_blade.moveTo((float)i, now, 0.16f);
    g_tip.moveTo((float)i, now, 0.27f);
    g_scroll.moveTo((float)g_top, now, 0.16f);
}

static void handleInput(double now) {
    const uint32_t pressed = g_pressed.exchange(0);
    const uint32_t down = g_down;
    const int count = (int)g_files.size();

    if (pressed & SCE_PAD_BUTTON_CIRCLE) {
        g_closedAt = now;
        return;
    }

    if (pressed & SCE_PAD_BUTTON_CROSS) {
        if (!count) {
            g_closedAt = now;
            return;
        }

        scePthreadMutexLock(&g_pickLock);
        g_pick = g_files[g_selected].name;
        g_pickMain = g_files[g_selected].main;
        g_pickDir = g_files[g_selected].folder ? g_files[g_selected].name : "";
        scePthreadMutexUnlock(&g_pickLock);

        dbgPrint("[Picker] picked %s", g_files[g_selected].name.c_str());
        g_loadedAt = now;
        return;
    }

    if (count < 2)
        return;

    const uint32_t arrows = SCE_PAD_BUTTON_UP | SCE_PAD_BUTTON_DOWN;

    if (pressed & arrows) {
        const int step = pressed & SCE_PAD_BUTTON_DOWN ? 1 : -1;
        moveTo((g_selected + step + count) % count, now);
        g_repeatAt = now + 0.35;
    }
    else if ((down & arrows) && now >= g_repeatAt) {
        // holding stops at the ends
        const int next = g_selected + (down & SCE_PAD_BUTTON_DOWN ? 1 : -1);
        if (next >= 0 && next < count)
            moveTo(next, now);

        g_repeatAt = now + 0.12;
    }
}

static void drawPicker(double now) {
    const float open = (float)(now - g_openedAt);
    const bool loading = g_loadedAt > 0.0;
    const float load = loading ? (float)(now - g_loadedAt) : 0.0f;
    const float leaving = g_closedAt > 0.0 ? clamp01((float)(now - g_closedAt) / CLOSE_TIME) : 0.0f;

    // 1 when it is all the way in; Circle runs it back out
    const float in = easeOut(open / 0.38f) * (1.0f - leaving * leaving);
    const float gone = easeOut((load - 0.34f) / 0.22f);
    const float shoot = easeOut((load - 0.08f) / 0.30f);

    const float scroll = g_scroll.at(now, 0.16f);
    const float blade = g_blade.at(now, 0.16f);
    const float bladeRow = blade - scroll;
    const float tipRow = g_tip.at(now, 0.27f) - scroll;

    const float restLeft = g_firstX - BLADE_LEFT;
    float left = mix(2030.0f, restLeft, in);
    float right = std::max(left, restLeft + g_bladeWidth) + (1.0f - in) * 300.0f + shoot * 900.0f;

    if (gone > 0.0f)
        left = mix(left, 2350.0f, gone);

    // flashes white when a script is picked, then cools back to red
    const float white = loading ? easeOut(load / 0.10f) * (1.0f - clamp01((load - 0.05f) / 0.22f)) : 0.0f;
    const float color[4] = { mix(0.839f, 1.0f, white), mix(0.094f, 1.0f, white), mix(0.118f, 1.0f, white), 1.0f };

    const float bladeShift = -bladeRow * ROW * SLANT;
    drawBlade(left + bladeShift, right + bladeShift, g_firstY + bladeRow * ROW, color);

    // the loose tip comes in a beat later and trails behind the blade
    const float tipAway = mix(620.0f, 0.0f, easeBack((open - 0.08f) / 0.42f)) + (1.0f - in) * 900.0f * (leaving > 0.0f);
    const float tipLeft = restLeft + g_bladeWidth + 10.0f + tipAway + shoot * 300.0f - tipRow * ROW * SLANT;
    const float tipColor[4] = { 0.839f, 0.094f, 0.118f, loading ? 1.0f - clamp01(load / 0.3f) : 1.0f };
    drawBlade(tipLeft, tipLeft + 8.0f, g_firstY + tipRow * ROW, tipColor);

    const int count = std::max(1, (int)g_files.size());
    const int first = std::max(0, (int)floorf(scroll));
    const int last = std::min(count - 1, first + ROWS);

    // long lists of long names use fewer strips a letter, to keep the number of draws down
    int letters = 1;
    for (int i = first; i <= last; ++i)
        letters += (int)displayName(i).size();
    const int maxStrips = std::clamp(900 / letters, 4, 12);

    // the menu in use is written in green
    scePthreadMutexLock(&g_pickLock);
    const std::string pick = g_pick;
    scePthreadMutexUnlock(&g_pickLock);

    for (int i = first; i <= last; ++i) {
        const float row = i - scroll;
        const float in2 = easeOut((open - 0.10f - 0.035f * row) / 0.34f);
        const float edge = clamp01(1.0f - std::max(-row, row - (ROWS - 1)));
        const float near = 1.0f - std::min(1.0f, fabsf(i - blade));

        float x = g_firstX - row * ROW * SLANT + (1.0f - in2) * 130.0f + leaving * leaving * 130.0f;
        float alpha = mix(0.55f, 1.0f, near) * in2 * edge * (1.0f - leaving);
        float shade = 1.0f;

        if (loading && i != g_selected) {
            const float away = easeOut(load / 0.22f);
            alpha *= 1.0f - away;
            x -= away * 26.0f;
        }
        else if (loading) {
            alpha *= 1.0f - easeOut((load - 0.36f) / 0.16f);
            x += gone * 120.0f;
            shade = 1.0f - 0.95f * white;
        }

        const std::string name = displayName(i);
        const float room = g_bladeWidth - BLADE_LEFT * 2.0f;
        const float widest = nameWidth(name.c_str(), NAME_SIZE_PICKED);
        const float fit = widest > room ? room / widest : 1.0f;

        const bool current = i < (int)g_files.size() && g_files[i].name == pick;
        const float nameColor[4] = { current ? shade * 0.25f : shade, shade, current ? shade * 0.35f : shade, alpha };
        drawName(name.c_str(), x, g_firstY + row * ROW, mix(NAME_SIZE, NAME_SIZE_PICKED, near) * fit, nameColor, maxStrips);
    }
}

static void pickerFrame() {
    const bool requested = g_openRequested.exchange(false);

    if (!g_drawing && !requested)
        return;

    if (!inLobby() || !readyToDraw()) {
        closePicker();
        return;
    }

    const double now = seconds();

    if (!g_drawing)
        openPicker(now);
    else if (g_closedAt <= 0.0 && g_loadedAt <= 0.0)
        handleInput(now);

    if ((g_closedAt > 0.0 && now - g_closedAt >= CLOSE_TIME) || (g_loadedAt > 0.0 && now - g_loadedAt >= LOAD_TIME)) {
        closePicker();
        return;
    }

    drawPicker(now);
}

// ---- hooks

// Runs once a frame. Drawn before the original, the picker ends up on top of what the game drew.
int64_t R_EndFrame_h() {
    pickerFrame();
    return R_EndFrame_s();
}

int scePadReadState_h(int32_t handle, ScePadData* data) {
    const int result = scePadReadState_s(handle, data);

    if (result != 0 || !data || !data->connected)
        return result;

    const uint32_t chord = SCE_PAD_BUTTON_L3 | SCE_PAD_BUTTON_R3;

    if (!g_open && !g_hidden) {
        if ((data->buttons & chord) != chord || !inLobby())
            return result;

        g_pad = handle;
        g_down = data->buttons;
        g_openRequested = true;
    }

    if (handle != g_pad)
        return result;

    uint32_t buttons = data->buttons;

    if (g_open) {
        // the left stick moves the list too
        if (data->leftStick.y < 48)
            buttons |= SCE_PAD_BUTTON_UP;
        else if (data->leftStick.y > 208)
            buttons |= SCE_PAD_BUTTON_DOWN;

        data->leftStick.x = data->leftStick.y = 128;
        data->rightStick.x = data->rightStick.y = 128;
        data->analogButtons.l2 = data->analogButtons.r2 = 0;
    }

    g_pressed |= buttons & ~g_down;
    g_down = buttons;

    // A button the picker used stays hidden until it is let go, so the Circle that closes it does not also leave the lobby.
    g_hidden &= data->buttons;
    if (g_open || g_openRequested)
        g_hidden |= data->buttons;

    data->buttons &= ~g_hidden;

    return result;
}

// The entry script comes from the picked menu. A menu folder can also hold other scripts it replaces, under their full
// game paths in lowercase; they only apply while that menu is picked.
bool pickerScript(const char* name, char* path, size_t cap, SceKernelStat* st) {
    if (g_game->id != T6_MP)
        return false;

    const bool entry = !strcasecmp(name, g_game->script);

    scePthreadMutexLock(&g_pickLock);
    int n = 0;
    if (entry && !g_pickMain.empty()) {
        n = snprintf(path, cap, "%s/%s", g_game->folder, g_pickMain.c_str());
    }
    else if (!entry && !g_pickDir.empty() && !strstr(name, "..")) {
        std::string lower = name;
        for (char& c : lower)
            c = c == '\\' ? '/' : (c >= 'A' && c <= 'Z') ? (char)(c + 'a' - 'A') : c;

        n = snprintf(path, cap, "%s/%s/%s", g_game->folder, g_pickDir.c_str(), lower.c_str());
    }
    scePthreadMutexUnlock(&g_pickLock);

    return n > 0 && (size_t)n < cap && sceKernelStat(path, st) >= 0 && !SCE_KERNEL_S_ISDIR(st->st_mode);
}

void pickerStart() {
    if (g_game->id != T6_MP)
        return;

    scePthreadMutexInit(&g_pickLock, nullptr, "Picker");

    createDetour(scePadReadState, (uint64_t)&scePadReadState);

    // without the pad it could never be opened
    if (scePadReadState_d.installed)
        createDetour(R_EndFrame, rebaseAddress(T6_R_EndFrame));
}

void pickerStop() {
    removeDetour(R_EndFrame);
    removeDetour(scePadReadState);
}
