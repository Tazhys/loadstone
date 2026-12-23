#include "headers.hpp"
#include "picker.hpp"

declareDetour(DB_FindXAssetHeader)

#define MAX_SCRIPT_SIZE (16 * 1024 * 1024)

struct scriptOverride {
    const char* name;
    void* asset;
    int64_t size;
    int64_t mtimeSec;
    int64_t mtimeNsec;
};

static ScePthreadMutex g_scriptLock;
static scriptOverride g_scriptOverrides[128];
static int g_scriptOverrideCount = 0;

static bool isScriptName(const char* name) {
    if (!name)
        return false;

    const size_t len = strlen(name);

    return len > 4 &&
        (!strcasecmp(name + len - 4, ".gsc") || !strcasecmp(name + len - 4, ".csc"));
}

static bool scriptPath(char* out, size_t cap, const char* sub, const char* name) {
    const int n = snprintf(out, cap, "%s/%s", g_game->folder, sub);
    if (n <= 0 || (size_t)n >= cap)
        return false;

    size_t o = (size_t)n;

    for (const char* p = name; *p; ++p) {
        if (o + 1 >= cap)
            return false;

        char c = *p;

        if (c == '\\')
            c = '/';
        else if (c >= 'A' && c <= 'Z')
            c += 'a' - 'A';

        out[o++] = c;
    }

    out[o] = '\0';

    return strstr(out + n, "..") == nullptr;
}

// Black Ops III runs every mode from one executable, so its scripts are split by the mode being played.
static const char* modeFolder() {
    if (!isT7())
        return "";

    // the engine's session mode word: bits 0-3 are 0 zombies, 1 multiplayer, 2 campaign
    switch (*(const volatile uint32_t*)rebaseAddress(0xBC20268) & 0xF) {
    case 0:  return "zm/";
    case 1:  return "mp/";
    case 2:  return "sp/";
    default: return "";
    }
}

static bool scriptFileExists(char* path, size_t cap, const char* file, SceKernelStat* st) {
    return scriptPath(path, cap, modeFolder(), file) &&
        sceKernelStat(path, st) >= 0 && !SCE_KERNEL_S_ISDIR(st->st_mode);
}

static bool findScriptOverride(const char* tag, const char* name, char* path, size_t cap, SceKernelStat* st) {
    const bool entryScript =
        g_game->script && !strcasecmp(name, g_game->script);

    bool found = scriptFileExists(path, cap, name, st);

    if (!found && entryScript) {
        const char* file = strrchr(name, '/');
        found = scriptFileExists(path, cap, file ? file + 1 : name, st);
    }

    if (!found && entryScript)
        dbgPrint("[%s] %s requested, no replacement in %s/%s", tag, name, g_game->folder, modeFolder());

    return found;
}

static void* cachedScript(const char* name, const SceKernelStat& st, scriptOverride** slot) {
    for (int i = 0; i < g_scriptOverrideCount; ++i) {
        scriptOverride* entry = &g_scriptOverrides[i];

        if (strcmp(entry->name, name))
            continue;

        if (entry->size == st.st_size &&
            entry->mtimeSec == st.st_mtim.tv_sec && entry->mtimeNsec == st.st_mtim.tv_nsec)
            return entry->asset;

        *slot = entry;
        return nullptr;
    }

    const int capacity = (int)(sizeof(g_scriptOverrides) / sizeof(g_scriptOverrides[0]));

    *slot = g_scriptOverrideCount < capacity ? &g_scriptOverrides[g_scriptOverrideCount] : nullptr;
    return nullptr;
}

static void cacheScript(scriptOverride* slot, const char* name, void* asset, const SceKernelStat& st) {
    if (slot == &g_scriptOverrides[g_scriptOverrideCount])
        ++g_scriptOverrideCount;

    slot->name = name;
    slot->asset = asset;
    slot->size = st.st_size;
    slot->mtimeSec = st.st_mtim.tv_sec;
    slot->mtimeNsec = st.st_mtim.tv_nsec;
}

static rawFile* t5LoadScript(const char* name) {
    char path[512];
    SceKernelStat st;

    if (!findScriptOverride("T5", name, path, sizeof(path), &st))
        return nullptr;

    scriptOverride* slot = nullptr;

    if (void* cached = cachedScript(name, st, &slot))
        return (rawFile*)cached;

    if (!slot) {
        dbgPrint("[T5] load skipped %s: override table full", name);
        return nullptr;
    }

    size_t textLen = 0;
    char* text = readWholeFile(path, &textLen, MAX_SCRIPT_SIZE - 1);
    if (!text) {
        dbgPrint("[T5] load FAILED %s: could not read %s", name, path);
        return nullptr;
    }

    const char* src = text;
    if (textLen >= 3 && (uint8_t)src[0] == 0xEF && (uint8_t)src[1] == 0xBB && (uint8_t)src[2] == 0xBF) {
        src += 3;
        textLen -= 3;
    }

    const size_t inflated = textLen + 1;
    const size_t nameLen = strlen(name);

    rawFile* rawfile = (rawFile*)malloc(
        sizeof(rawFile) + sizeof(rawFileData) + zlibStoredSize(inflated) + nameLen + 1);
    if (!rawfile) {
        free(text);
        return nullptr;
    }

    rawFileData* header = (rawFileData*)(rawfile + 1);
    uint8_t* stream = (uint8_t*)(header + 1);

    const size_t streamLen = zlibStore(stream, (const uint8_t*)src, inflated);

    char* nameCopy = (char*)stream + streamLen;
    memcpy(nameCopy, name, nameLen + 1);

    header->inflatedSize = (int32_t)inflated;
    header->compressedSize = (int32_t)streamLen;

    rawfile->name = nameCopy;
    rawfile->len = (int32_t)(sizeof(rawFileData) + streamLen);
    rawfile->buffer = (const char*)header;

    free(text);

    cacheScript(slot, rawfile->name, rawfile, st);

    dbgPrint("[T5] loaded %s from %s (%zu bytes)", name, path, textLen);

    return rawfile;
}

static scriptParseTree* t6LoadScript(const char* name) {
    char path[512];
    SceKernelStat st;

    // a picked script is cached under its own path, so going back and forth between scripts does not mix them up
    const bool picked = pickerScript(name, path, sizeof(path), &st);
    const char* key = picked ? path : name;

    if (!picked && !findScriptOverride("T6", name, path, sizeof(path), &st))
        return nullptr;

    scriptOverride* slot = nullptr;

    if (void* cached = cachedScript(key, st, &slot))
        return (scriptParseTree*)cached;

    if (!slot) {
        dbgPrint("[T6] load skipped %s: override table full", name);
        return nullptr;
    }

    size_t len = 0;
    char* buffer = readWholeFile(path, &len, MAX_SCRIPT_SIZE);
    if (!buffer) {
        dbgPrint("[T6] load FAILED %s: could not read %s", name, path);
        return nullptr;
    }

    if (len < 0x40 || *(const uint64_t*)buffer != GSC_MAGIC_T6) {
        size_t objLen = 0;
        const void* obj = GSC_CompileT6(name, buffer, len, &objLen);

        if (!obj || objLen < 0x40) {
            dbgPrint("[T6] compile FAILED %s: %s", name, GSC_CompileError());
            free(buffer);
            return nullptr;
        }

        char* compiled = (char*)malloc(objLen);
        if (!compiled) {
            dbgPrint("[T6] compile FAILED %s: out of memory for %zu bytes", name, objLen);
            free(buffer);
            return nullptr;
        }

        memcpy(compiled, obj, objLen);
        free(buffer);
        buffer = compiled;
        len = objLen;

        dbgPrint("[T6] compiled %s from source (%zu bytes)", name, len);
    }

    const size_t nameLen = strlen(name);

    const size_t keyLen = strlen(key);

    scriptParseTree* tree = (scriptParseTree*)malloc(sizeof(scriptParseTree) + nameLen + 1 + keyLen + 1);
    if (!tree) {
        free(buffer);
        return nullptr;
    }

    char* nameCopy = (char*)(tree + 1);
    memcpy(nameCopy, name, nameLen + 1);

    char* keyCopy = nameCopy + nameLen + 1;
    memcpy(keyCopy, key, keyLen + 1);

    tree->name = nameCopy;
    tree->len = (int32_t)len;
    tree->buffer = buffer;

    cacheScript(slot, keyCopy, tree, st);

    dbgPrint("[T6] loaded %s from %s (%zu bytes)", name, path, len);

    return tree;
}

// Black Ops III links a script in place and keeps 32 bit positions into it, so a replacement has to be
// writable, 8 byte aligned and within 2 GB of the script it replaces.
static void* allocNear(const void* original, size_t size) {
    const uint64_t base = (uint64_t)original;
    const uint64_t hints[] = { base, base - 0x10000000ull, base - 0x40000000ull, base + 0x10000000ull };

    for (uint64_t hint : hints) {
        void* out = (void*)(hint & ~0x3FFFull);
        if (sceKernelMmap(out, (size + 0x3FFF) & ~(size_t)0x3FFF, 3, 0x1000 /* private, anonymous */ | 0x2,
                          -1, 0, &out) < 0 || !out)
            continue;

        const uint64_t at = (uint64_t)out;
        if ((at > base ? at - base : base - at) < 0x7FFF0000ull)
            return out;

        sceKernelMunmap(out, (size + 0x3FFF) & ~(size_t)0x3FFF);
    }

    return nullptr;
}

struct compileJob {
    const char* name;
    const char* source;
    size_t length;
    const void* out;
    size_t outLength;
};

// The compiler recurses deeply, so it gets its own stack instead of the game thread's.
static void* compileThread(void* arg) {
    compileJob* job = (compileJob*)arg;
    job->out = GSC_CompileT7(job->name, job->source, job->length, &job->outLength);
    return nullptr;
}

struct t7Override {
    scriptParseTree* tree;       // the game's entry
    const char* original;        // its own buffer
    const char* installed;       // ours
    char path[256];              // the file it came from
    int64_t size, mtimeSec, mtimeNsec;
};

static t7Override g_t7Overrides[64];
static int g_t7OverrideCount = 0;

// Points the game's entry at our script. The entry itself, and its length, stay as they are.
static void t7LoadScript(const char* name, scriptParseTree* tree) {
    if (!tree || !tree->buffer)
        return;

    t7Override* entry = nullptr;
    for (int i = 0; i < g_t7OverrideCount; ++i)
        if (g_t7Overrides[i].tree == tree)
            entry = &g_t7Overrides[i];

    char path[512];
    SceKernelStat st;

    if (!findScriptOverride("T7", name, path, sizeof(path), &st)) {
        if (entry && tree->buffer == entry->installed)
            tree->buffer = entry->original;
        return;
    }

    if (entry && tree->buffer == entry->installed && entry->size == st.st_size && !strcmp(entry->path, path) &&
        entry->mtimeSec == st.st_mtim.tv_sec && entry->mtimeNsec == st.st_mtim.tv_nsec)
        return;

    if (!entry) {
        if (g_t7OverrideCount >= (int)(sizeof(g_t7Overrides) / sizeof(g_t7Overrides[0])))
            return;
        entry = &g_t7Overrides[g_t7OverrideCount];
    }

    // the game reloaded its zone, or this is the first time: that buffer is the real script
    const char* original = (g_t7Overrides + g_t7OverrideCount != entry && tree->buffer == entry->installed)
        ? entry->original : tree->buffer;

    if (*(const uint64_t*)original != GSC_MAGIC_T7) {
        dbgPrint("[T7] %s: the game's script has an unexpected header, left alone", name);
        return;
    }

    size_t len = 0;
    char* data = readWholeFile(path, &len, MAX_SCRIPT_SIZE);
    if (!data) {
        dbgPrint("[T7] load FAILED %s: could not read %s", name, path);
        return;
    }

    const void* object = data;
    size_t objectLength = len;

    if (len < 0x48 || *(const uint64_t*)data != GSC_MAGIC_T7) {
        compileJob job = { name, data, len, nullptr, 0 };
        ScePthreadAttr attr;
        ScePthread thread;
        scePthreadAttrInit(&attr);
        scePthreadAttrSetstacksize(&attr, 2 * 1024 * 1024);

        if (scePthreadCreate(&thread, &attr, compileThread, &job, "Loadstone Compile") == 0)
            scePthreadJoin(thread, nullptr);
        scePthreadAttrDestroy(&attr);

        if (!job.out || job.outLength < 0x48) {
            dbgPrint("[T7] compile FAILED %s: %s", name, GSC_CompileError());
            free(data);
            return;
        }

        object = job.out;
        objectLength = job.outLength;
        dbgPrint("[T7] compiled %s from source (%zu bytes)", name, objectLength);
    }

    char* memory = (char*)allocNear(original, objectLength);
    if (!memory) {
        dbgPrint("[T7] load FAILED %s: no memory near the game's script", name);
        free(data);
        return;
    }

    memcpy(memory, object, objectLength);
    free(data);
    *(uint32_t*)(memory + 8) = *(const uint32_t*)(original + 8);     // keep the game's checksum

    if (entry == g_t7Overrides + g_t7OverrideCount)
        ++g_t7OverrideCount;

    *entry = { tree, original, memory, {}, st.st_size, st.st_mtim.tv_sec, st.st_mtim.tv_nsec };
    snprintf(entry->path, sizeof(entry->path), "%s", path);
    tree->buffer = memory;

    dbgPrint("[T7] loaded %s from %s (%zu bytes) at %p", name, path, objectLength, memory);
}

static void t7Restore() {
    for (int i = 0; i < g_t7OverrideCount; ++i)
        if (g_t7Overrides[i].tree->buffer == g_t7Overrides[i].installed)
            g_t7Overrides[i].tree->buffer = g_t7Overrides[i].original;
}

// Ghosts, Modern Warfare Remastered and Black Ops 4 scripts may be compiled already or plain source.
typedef const void* (*iwCompile_t)(const char*, const void*, size_t, size_t*);

struct iwJob {
    iwCompile_t compile;
    compileJob job;
};

static void* iwCompileThread(void* arg) {
    iwJob* work = (iwJob*)arg;
    work->job.out = work->compile(work->job.name, work->job.source, work->job.length, &work->job.outLength);
    return nullptr;
}

// Same deep recursion as Black Ops III, so the same large stack. The result lasts until the next compile.
static const char* iwCompileSource(const char* tag, iwCompile_t compile, const char* name,
                                   const char* source, size_t length, size_t* outLength) {
    iwJob work = { compile, { name, source, length, nullptr, 0 } };
    ScePthreadAttr attr;
    ScePthread thread;
    scePthreadAttrInit(&attr);
    scePthreadAttrSetstacksize(&attr, 2 * 1024 * 1024);

    if (scePthreadCreate(&thread, &attr, iwCompileThread, &work, "Loadstone Compile") == 0)
        scePthreadJoin(thread, nullptr);
    scePthreadAttrDestroy(&attr);

    if (!work.job.out) {
        dbgPrint("[%s] compile FAILED %s: %s", tag, name, GSC_CompileError());
        return nullptr;
    }

    *outLength = work.job.outLength;
    dbgPrint("[%s] compiled %s from source (%zu bytes)", tag, name, work.job.outLength);
    return (const char*)work.job.out;
}

// Black Ops 4: compiles the source at <path> as the script <name>. The result lasts until the next compile. Nothing here
// uses the game's malloc heap, which is too small for a menu's source.
static const char* t8CompileFile(const char* path, size_t size, const char* name, size_t* outLength) {
    if (!size || size > MAX_SCRIPT_SIZE) {
        dbgPrint("[T8] load FAILED: %s has a wrong size", path);
        return nullptr;
    }

    std::vector<char> source(size);
    size_t got = 0;
    const int fd = sceKernelOpen(path, SCE_KERNEL_O_RDONLY, 0);
    while (fd >= 0 && got < size) {
        const ssize_t r = sceKernelRead(fd, &source[got], size - got);
        if (r <= 0)
            break;
        got += (size_t)r;
    }
    if (fd >= 0)
        sceKernelClose(fd);

    if (got != size) {
        dbgPrint("[T8] load FAILED: could not read %s", path);
        return nullptr;
    }

    return iwCompileSource("T8", GSC_CompileT8, name, source.data(), size, outLength);
}

// Black Ops 4: the FNV-1a hash it names assets with.
static uint64_t t8Hash(const char* name) {
    uint64_t hash = 0xCBF29CE484222325ull;

    for (; *name; ++name) {
        char c = *name;

        if (c == '\\')
            c = '/';
        else if (c >= 'A' && c <= 'Z')
            c += 'a' - 'A';

        hash = (hash ^ (uint8_t)c) * 0x100000001B3ull;
    }

    return hash & 0x7FFFFFFFFFFFFFFFull;
}

struct t8Override {
    scriptParseTreeT8* tree;     // the game's entry
    const char* original;        // its own buffer and length
    uint32_t originalLen;
    const char* installed;       // ours
    int64_t size, mtimeSec, mtimeNsec;
};

static t8Override g_t8Override;

static void t8Restore() {
    if (g_t8Override.tree && g_t8Override.tree->buffer == g_t8Override.installed) {
        g_t8Override.tree->buffer = g_t8Override.original;
        g_t8Override.tree->len = g_t8Override.originalLen;
    }
}

// Points the game's entry at "<script>" (source, compiled here) or else "<script>c" (already compiled), and puts the
// game's own back if both are gone.
static void t8LoadScript(scriptParseTreeT8* tree) {
    if (!tree || !tree->buffer)
        return;

    const bool ours = g_t8Override.tree == tree && tree->buffer == g_t8Override.installed;

    char file[256];
    snprintf(file, sizeof(file), "%s", strrchr(g_game->script, '/') + 1);

    char path[512];
    SceKernelStat st;

    const bool isSource = scriptPath(path, sizeof(path), "mp/", file) && sceKernelStat(path, &st) >= 0;
    const size_t fileLen = strlen(file);
    snprintf(file + fileLen, sizeof(file) - fileLen, "c");

    if (!isSource && (!scriptPath(path, sizeof(path), "mp/", file) || sceKernelStat(path, &st) < 0)) {
        dbgPrint("[T8] %s requested, no replacement in %s/mp/", g_game->script, g_game->folder);
        t8Restore();
        return;
    }

    if (ours && g_t8Override.size == st.st_size &&
        g_t8Override.mtimeSec == st.st_mtim.tv_sec && g_t8Override.mtimeNsec == st.st_mtim.tv_nsec)
        return;

    const char* original = ours ? g_t8Override.original : tree->buffer;
    const uint32_t originalLen = ours ? g_t8Override.originalLen : tree->len;

    if (*(const uint64_t*)original != GSC_MAGIC_T8) {
        dbgPrint("[T8] the game's script has an unexpected header, left alone");
        return;
    }

    size_t len = 0;
    char* data = nullptr;           // only set for a compiled file
    const char* object;

    if (isSource) {
        object = t8CompileFile(path, (size_t)st.st_size, g_game->script, &len);
        if (!object)
            return;
    }
    else {
        object = data = readWholeFile(path, &len, MAX_SCRIPT_SIZE);
    }

    if (!object || len < 0x60 || *(const uint64_t*)object != GSC_MAGIC_T8 ||
        *(const uint64_t*)(object + 0x10) != tree->name) {
        dbgPrint("[T8] load FAILED: %s is not a Black Ops 4 copy of %s", path, g_game->script);
        free(data);
        return;
    }

    char* memory = (char*)allocNear(original, len);

    if (!memory) {
        dbgPrint("[T8] load FAILED: no memory near the game's script");
        free(data);
        return;
    }

    memcpy(memory, object, len);
    free(data);
    *(uint32_t*)(memory + 8) = *(const uint32_t*)(original + 8);     // keep the game's checksum

    g_t8Override = { tree, original, originalLen, memory, st.st_size, st.st_mtim.tv_sec, st.st_mtim.tv_nsec };
    tree->len = (uint32_t)len;
    tree->buffer = memory;

    dbgPrint("[T8] loaded %s (%zu bytes) at %p", path, len, memory);
}

// Black Ops 4: adds whole new scripts next to the game's own, without replacing one. The engine links a map's scripts
// one by one, each after the ones it uses. When the turn comes to <after>, <file> is linked just before it, as if
// <after> had asked for it. Server scripts (.gscc) and client scripts (.cscc) both go through here.
struct t8Addon {
    const char* after;           // a script that every map of the mode loads
    const char* file;            // below the game's folder
    const char* name;            // what ours is called inside the game: any name the game does not use
    char* memory;                // ours, as the engine is using it now
    size_t mapped;
    char* oldMemory;             // the one before that
    size_t oldMapped;
};

static t8Addon g_t8Addons[] = {
    { "scripts/mp_common/load.gsc", "mp/menu.gscc", "loadstone/mp_menu.gsc" },
    { "scripts/mp_common/load.csc", "mp/menu.cscc", "loadstone/mp_menu.csc" },
    { "scripts/zm_common/load.gsc", "zm/menu.gscc", "loadstone/zm_menu.gsc" },
    { "scripts/zm_common/load.csc", "zm/menu.cscc", "loadstone/zm_menu.csc" },
};

// _GscObjLink(0 server / 1 client, script, run its autoexec functions). Below zero is a failure.
declareDetour(T8_LinkScript)
using T8_LinkScript_t = int (*)(uint32_t, char*, uint32_t);
static T8_LinkScript_t T8_LinkScript_s;

static constexpr uint64_t T8_LINK_SCRIPT = 0xA78320;
static constexpr uint64_t T8_LINKED = 0x3BC61B0;          // per side 0x3CF0 bytes of 24 byte entries, script first
static constexpr uint64_t T8_LINKED_COUNT = 0x3BCDB90;    // per side

static bool t8IsLinked(uint32_t side, uint64_t name) {
    const uint32_t count = ((const uint32_t*)rebaseAddress(T8_LINKED_COUNT))[side];
    const uint8_t* entry = (const uint8_t*)rebaseAddress(T8_LINKED) + (size_t)side * 0x3CF0;

    for (uint32_t i = 0; i < count && i < 0x3CF0 / 24; ++i, entry += 24) {
        const char* script = *(const char* const*)entry;
        if (script && *(const uint64_t*)(script + 0x10) == name)
            return true;
    }

    return false;
}

// The engine writes into a script when it links it, so every match gets a fresh copy of the file, compiled again if it is
// source.
// Read straight into its own mapping: the game's malloc heap is too small for a menu.
static char* t8ReadAddon(t8Addon& addon, const char* anchor) {
    char path[512];
    SceKernelStat st;

    // "<file>" without its last letter is the source, which wins
    char sourceFile[64];
    snprintf(sourceFile, sizeof(sourceFile), "%.*s", (int)strlen(addon.file) - 1, addon.file);

    const bool isSource = scriptPath(path, sizeof(path), "", sourceFile) && sceKernelStat(path, &st) >= 0;

    if (!isSource && (!scriptPath(path, sizeof(path), "", addon.file) || sceKernelStat(path, &st) < 0)) {
        dbgPrint("[T8] no %s or %s in %s", sourceFile, addon.file, g_game->folder);
        return nullptr;
    }

    size_t size = (size_t)st.st_size;
    const char* compiled = nullptr;

    if (isSource) {
        compiled = t8CompileFile(path, size, addon.name, &size);
        if (!compiled)
            return nullptr;
    }

    if (size < 0x60 || size > MAX_SCRIPT_SIZE) {
        dbgPrint("[T8] load FAILED: %s has a wrong size", path);
        return nullptr;
    }

    const size_t mapped = (size + 0x3FFF) & ~(size_t)0x3FFF;
    char* memory = (char*)allocNear(anchor, size);
    if (!memory) {
        dbgPrint("[T8] load FAILED %s: no memory near the game's scripts", path);
        return nullptr;
    }

    size_t got = 0;

    if (compiled) {
        memcpy(memory, compiled, size);
        got = size;
    }
    else {
        const int fd = sceKernelOpen(path, SCE_KERNEL_O_RDONLY, 0);
        while (fd >= 0 && got < size) {
            const ssize_t r = sceKernelRead(fd, memory + got, size - got);
            if (r <= 0)
                break;
            got += (size_t)r;
        }
        if (fd >= 0)
            sceKernelClose(fd);
    }

    if (got != size || *(const uint64_t*)memory != GSC_MAGIC_T8) {
        dbgPrint("[T8] load FAILED: %s is not a Black Ops 4 PS4 script", path);
        sceKernelMunmap(memory, mapped);
        return nullptr;
    }

    *(uint64_t*)(memory + 0x10) = t8Hash(addon.name);

    // two matches ago: nothing uses that one any more
    if (addon.oldMemory)
        sceKernelMunmap(addon.oldMemory, addon.oldMapped);

    addon.oldMemory = addon.memory;
    addon.oldMapped = addon.mapped;
    addon.memory = memory;
    addon.mapped = mapped;

    dbgPrint("[T8] adding %s (%zu bytes) at %p", path, size, memory);
    return memory;
}

int T8_LinkScript_h(uint32_t side, char* script, uint32_t autoexec) {
    if (script && side < 2 && *(const uint64_t*)script == GSC_MAGIC_T8) {
        const uint64_t name = *(const uint64_t*)(script + 0x10) & 0x7FFFFFFFFFFFFFFFull;

        for (t8Addon& addon : g_t8Addons) {
            if (name != t8Hash(addon.after) || t8IsLinked(side, t8Hash(addon.name)))
                continue;

            if (char* ours = t8ReadAddon(addon, script)) {
                const int result = T8_LinkScript_s(side, ours, autoexec);
                dbgPrint("[T8] %s %s (%d)", addon.file, result < 0 ? "link FAILED" : "linked", result);

                // the game stops with its own script error, which is better than running half a script
                if (result < 0)
                    return result;
            }
        }
    }

    return T8_LinkScript_s(side, script, autoexec);
}

static void t8HookLinker() {
    static const uint8_t expected[] = { 0x55, 0x48, 0x89, 0xE5, 0x41, 0x57, 0x41, 0x56, 0x41, 0x55, 0x41, 0x54, 0x53,
                                        0x48, 0x83, 0xEC, 0x78 };

    if (memcmp((const void*)rebaseAddress(T8_LINK_SCRIPT), expected, sizeof(expected))) {
        dbgPrint("[T8] this is not version 1.26: added scripts are off");
        return;
    }

    createDetour(T8_LinkScript, rebaseAddress(T8_LINK_SCRIPT));
}

// "<name>.gsc" (source) wins over "<name>" (compiled or source).
static bool findIwScript(const char* tag, const char* name, char* path, size_t cap, SceKernelStat* st) {
    char source[512];
    const int n = snprintf(source, sizeof(source), "%s.gsc", name);

    if (n > 0 && (size_t)n < sizeof(source) && scriptFileExists(path, cap, source, st))
        return true;

    return findScriptOverride(tag, name, path, cap, st);
}

// Ghosts. The file is [int size]["GSC\0"][compressedLen][len][bytecodeLen][zlib stack][bytecode],
// or plain source. The asset
// must sit in the game's own heap, and is built afresh at every link: the game frees it with the level and
// writes into the bytecode.
static scriptFile* iw6LoadScript(const char* name, const scriptFile* original) {
    char path[512];
    SceKernelStat st;

    if (!original || !findIwScript("IW6", name, path, sizeof(path), &st))
        return nullptr;

    static char file[1024 * 1024];
    const size_t size = (size_t)st.st_size;
    int fd = size <= sizeof(file) ? sceKernelOpen(path, SCE_KERNEL_O_RDONLY, 0) : -1;
    const bool read = fd >= 0 && sceKernelRead(fd, file, size) == (ssize_t)size;
    if (fd >= 0)
        sceKernelClose(fd);
    if (!read) {
        dbgPrint("[IW6] load FAILED %s: could not read %s", name, path);
        return nullptr;
    }

    // from "GSC\0" on: a compiled file has a length in front of it, the compiler's output does not
    const char* object = file + 4;
    size_t objectSize = size - 4;

    if (size < 8 || memcmp(object, "GSC", 4)) {
        object = iwCompileSource("IW6", GSC_CompileIW6, name, file, size, &objectSize);
        if (!object)
            return nullptr;
    }

    int32_t head[3] = {};
    if (objectSize < 16 ||
        (memcpy(head, object + 4, sizeof(head)), head[0] <= 0 || head[1] <= 0 || head[2] <= 0) ||
        16 + (size_t)head[0] + (size_t)head[2] != objectSize) {
        dbgPrint("[IW6] load FAILED %s: %s is not a compiled Ghosts script", name, path);
        return nullptr;
    }

    using pmemAlloc_t = void* (*)(size_t, size_t, uint32_t, int);
    const pmemAlloc_t pmemAlloc = (pmemAlloc_t)rebaseAddress(0x4820B0);

    const size_t dataSize = (size_t)head[0] + (size_t)head[2];
    scriptFile* script = (scriptFile*)pmemAlloc(sizeof(scriptFile), 8, 2, 5);
    char* data = (char*)pmemAlloc(dataSize + 1, 4, 2, 5);

    if (!script || !data) {
        dbgPrint("[IW6] load FAILED %s: the game has no script memory left", name);
        return nullptr;
    }

    memcpy(data, object + 16, dataSize);
    data[dataSize] = '\0';

    script->name = original->name;
    script->compressedLen = head[0];
    script->len = head[1];
    script->bytecodeLen = head[2];
    script->buffer = data;
    script->bytecode = (uint8_t*)data + head[0];

    dbgPrint("[IW6] loaded %s from %s (%zu bytes)", name, path, size);
    return script;
}

// Modern Warfare Remastered. The file is ["GSC\0"][compressedLen][len][bytecodeLen][zlib stack][bytecode],
// or plain source.
// The bytecode must sit in the game's script memory: Scr_GetFunctionHandle treats a function outside its
// 2 MB as missing. Built afresh at every link, like Ghosts: the memory goes with the level.
static scriptFile* h1LoadScript(const char* name, const scriptFile* original) {
    char path[512];
    SceKernelStat st;

    if (!original || !findIwScript("H1", name, path, sizeof(path), &st))
        return nullptr;

    static char file[1024 * 1024];
    const size_t size = (size_t)st.st_size;
    int fd = size <= sizeof(file) ? sceKernelOpen(path, SCE_KERNEL_O_RDONLY, 0) : -1;
    const bool read = fd >= 0 && sceKernelRead(fd, file, size) == (ssize_t)size;
    if (fd >= 0)
        sceKernelClose(fd);

    if (!read) {
        dbgPrint("[H1] load FAILED %s: could not read %s", name, path);
        return nullptr;
    }

    const char* object = file;
    size_t objectSize = size;

    if (size < 4 || memcmp(file, "GSC", 4)) {
        object = iwCompileSource("H1", GSC_CompileH1, name, file, size, &objectSize);
        if (!object)
            return nullptr;
    }

    int32_t head[3] = {};
    if (objectSize < 16 ||
        (memcpy(head, object + 4, sizeof(head)), head[0] <= 0 || head[1] <= 0 || head[2] <= 0) ||
        16 + (size_t)head[0] + (size_t)head[2] != objectSize) {
        dbgPrint("[H1] load FAILED %s: %s is not a compiled script", name, path);
        return nullptr;
    }

    // PMem_Alloc(size, alignment, type, source): source 5 is script memory
    using pmemAlloc_t = void* (*)(size_t, size_t, uint32_t, int);
    const pmemAlloc_t pmemAlloc = (pmemAlloc_t)rebaseAddress(0x8C69A0);

    const size_t dataSize = (size_t)head[0] + (size_t)head[2];
    scriptFile* script = (scriptFile*)pmemAlloc(sizeof(scriptFile), 8, 2, 5);
    char* data = (char*)pmemAlloc(dataSize + 1, 4, 2, 5);

    if (!script || !data) {
        dbgPrint("[H1] load FAILED %s: the game has no script memory left", name);
        return nullptr;
    }

    memcpy(data, object + 16, dataSize);
    data[dataSize] = '\0';

    script->name = original->name;
    script->compressedLen = head[0];
    script->len = head[1];
    script->bytecodeLen = head[2];
    script->buffer = data;
    script->bytecode = (uint8_t*)data + head[0];

    dbgPrint("[H1] loaded %s from %s (%zu bytes) at %p", name, path, size, data);
    return script;
}

// Without this byte the engine rejects menu text that is not a localised string.
static bool iw6TextPatch(bool enable) {
    uint8_t* at = (uint8_t*)rebaseAddress(0x2AB1C);
    const uint8_t from = enable ? 0x74 : 0x75;

    if (*at != from)
        return false;

    sceKernelMprotect((void*)((uintptr_t)at & ~0x3FFFull), 0x4000, 7);
    *at = enable ? 0x75 : 0x74;
    return true;
}

// GSC: <hudelem> clearalltextafterhudelem(). The PS4 build of Ghosts left this method empty, so menus run out
// of the 511 text slots. This empties every slot after the one the given hud element uses.
static void iw6ClearAllTextAfterHudElem(uint32_t entref) {
    using getConfigstring_t = uint32_t (*)(int);
    using setConfigstring_t = void (*)(uint32_t, const char*);
    const getConfigstring_t getConfigstring = (getConfigstring_t)rebaseAddress(0x3E98D0);
    const setConfigstring_t setConfigstring = (setConfigstring_t)rebaseAddress(0x3E9730);
    const int firstTextSlot = 0x21D, textSlots = 0x1FF;

    if ((entref >> 16) != 1)
        return;

    const uint8_t* hudElems = *(const uint8_t* const*)rebaseAddress(0x34FE790);
    const int text = *(const int32_t*)(hudElems + (size_t)(entref & 0xFFFF) * 0xB8 + 0x84);
    if (text <= 0 || text >= textSlots)
        return;

    const uint32_t empty = *(const uint32_t*)rebaseAddress(0x51C6924);
    int cleared = 0;

    for (int i = text + 1; i < textSlots && getConfigstring(firstTextSlot + i) != empty; ++i, ++cleared)
        setConfigstring(firstTextSlot + i, "");

    static bool logged = false;
    if (!logged) {
        logged = true;
        dbgPrint("[IW6] cleared %d text slots after slot %d", cleared, text);
    }
}

// The empty method is one "ret" followed by padding: room for a jump.
static bool iw6ClearTextPatch(bool enable) {
    uint8_t* at = (uint8_t*)rebaseAddress(0x2DE8F0);
    static uint8_t original[14];
    static bool patched = false;

    if (enable == patched || (enable && (at[0] != 0xC3 || at[1] != 0x66)))
        return false;

    sceKernelMprotect((void*)((uintptr_t)at & ~0x3FFFull), 0x4000, 7);

    if (enable) {
        uint8_t jump[14] = { 0xFF, 0x25, 0, 0, 0, 0 };
        const uint64_t target = (uint64_t)&iw6ClearAllTextAfterHudElem;
        memcpy(jump + 6, &target, sizeof(target));
        memcpy(original, at, sizeof(original));
        memcpy(at, jump, sizeof(jump));
    } else {
        memcpy(at, original, sizeof(original));
    }

    patched = enable;
    return true;
}

void* DB_FindXAssetHeader_h(int type, const char* asset, uint64_t arg3, uint64_t arg4, uint64_t arg5) {
    void* original = DB_FindXAssetHeader_s(type, asset, arg3, arg4, arg5);

    if (isT8())
    {
        // the name is a hash here, and the type only fills the low byte
        static const uint64_t entry = t8Hash(g_game->script);

        if ((uint8_t)type != ASSET_SCRIPTPARSETREE_T8 || (uint64_t)asset != entry)
            return original;

        scePthreadMutexLock(&g_scriptLock);
        t8LoadScript((scriptParseTreeT8*)original);
        scePthreadMutexUnlock(&g_scriptLock);

        return original;
    }

    if (isIW6())
    {
        if (type != ASSET_SCRIPTFILE_IW6 || !asset || strcmp(asset, g_game->script))
            return original;

        scePthreadMutexLock(&g_scriptLock);

        scriptFile* custom = iw6LoadScript(asset, (const scriptFile*)original);

        scePthreadMutexUnlock(&g_scriptLock);

        return custom ? custom : original;
    }

    if (isH1())
    {
        if (type != ASSET_SCRIPTFILE_H1 || !asset)
            return original;

        scePthreadMutexLock(&g_scriptLock);

        scriptFile* custom = h1LoadScript(asset, (const scriptFile*)original);

        scePthreadMutexUnlock(&g_scriptLock);

        return custom ? custom : original;
    }

    if (isT7())
    {
        if (type != ASSET_SCRIPTPARSETREE_T7 || !isScriptName(asset))
            return original;

        scePthreadMutexLock(&g_scriptLock);
        t7LoadScript(asset, (scriptParseTree*)original);
        scePthreadMutexUnlock(&g_scriptLock);

        return original;
    }

    if (isT5())
    {
        if (type != ASSET_RAWFILE_T5 || !isScriptName(asset))
            return original;

        scePthreadMutexLock(&g_scriptLock);

        rawFile* custom = t5LoadScript(asset);

        scePthreadMutexUnlock(&g_scriptLock);

        return custom ? custom : original;
    }

    if (isT6())
    {
        if (type != ASSET_SCRIPTPARSETREE_T6 || !isScriptName(asset))
            return original;

        scePthreadMutexLock(&g_scriptLock);

        scriptParseTree* custom = t6LoadScript(asset);

        scePthreadMutexUnlock(&g_scriptLock);

        return custom ? custom : original;
    }

    return original;
}

void* start_thread(void*) {
    remove("/data/Loadstone/log.txt");

    getBaseAddress();

    detectAndNotifyGame();

    scePthreadMutexInit(&g_scriptLock, nullptr, "Scripts");

    if (!g_game)
        return nullptr;

    createDetour(DB_FindXAssetHeader, rebaseAddress(g_game->DB_FindXAssetHeader));

    pickerStart();

    if (isT8())
        t8HookLinker();

    if (isIW6()) {
        dbgPrint("[IW6] text patch %s", iw6TextPatch(true) ? "applied" : "NOT applied: unexpected byte");
        dbgPrint("[IW6] clearalltextafterhudelem %s", iw6ClearTextPatch(true) ? "supplied" : "NOT supplied: unexpected bytes");
    }

    return nullptr;
}

void* stop_thread(void*) {
    pickerStop();
    removeDetour(DB_FindXAssetHeader);
    removeDetour(T8_LinkScript);
    t7Restore();
    t8Restore();

    if (isIW6()) {
        iw6ClearTextPatch(false);
        iw6TextPatch(false);
    }

    return nullptr;
}

extern "C" {
    int module_start(size_t argc, const void* args) {
        ScePthread thread;

        scePthreadCreate(&thread, nullptr, start_thread, nullptr, "Loadstone Init");
        scePthreadJoin(thread, nullptr);

        return 0;
    }

    int module_stop(size_t argc, const void* args) {
        ScePthread thread;
        scePthreadCreate(&thread, nullptr, stop_thread, nullptr, "Loadstone Fini");
        scePthreadJoin(thread, nullptr);

        return 0;
    }
}
