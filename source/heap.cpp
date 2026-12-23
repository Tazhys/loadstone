// Heap.cpp : the module's own heap for operator new / delete.
//
// Inside the game process the whole malloc heap is tiny (about 200 KB measured, and a request for even 512 KB fails), which the
// script compilers outgrow: the game then terminates inside a std::vector reallocation or writes through a null pointer. So the
// module's C++ allocations come from a pool inside its own data segment (zero-filled by the loader when the module is mapped, so
// no allocation can fail later) with size-class free lists. When the pool is full, more regions are mapped as they are needed
// (compiling a large Black Ops 4 menu takes about 18 MB); only if that fails does it fall back to malloc.
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstdlib>
#include <new>

#include <kernel.h>

namespace
{
    constexpr size_t   kRegionBytes = 8u * 1024u * 1024u;
    constexpr size_t   kHeader = 16;                                   // keeps payloads 16-byte aligned
    constexpr uint32_t kClass[] = { 32, 48, 64, 96, 128, 192, 256, 384, 512, 768, 1024, 2048, 4096 };
    constexpr int      kClasses = sizeof(kClass) / sizeof(kClass[0]);
    struct FreeNode { FreeNode* next; };

    alignas(16) char g_pool[kRegionBytes];                              // .bss
    constexpr int    kRegions = 16;
    constexpr size_t kGrowBytes = 16u * 1024u * 1024u;
    struct Region { char* base; size_t used, cap; };
    Region           g_regions[kRegions] = { { g_pool, 0, kRegionBytes } };
    int              g_regionCount = 1;
    FreeNode*        g_free[kClasses] = {};
    struct Large { size_t size; Large* next; };                        // a freed large block's payload
    Large*           g_large = nullptr;
    std::atomic_flag g_lock = ATOMIC_FLAG_INIT;

    struct Guard { Guard() { while (g_lock.test_and_set(std::memory_order_acquire)) {} } ~Guard() { g_lock.clear(std::memory_order_release); } };

    // Takes <bytes> from the newest region, mapping another one if it does not fit. The lock is held.
    char* Carve(size_t bytes)
    {
        Region* r = &g_regions[g_regionCount - 1];
        if (r->used + bytes > r->cap)
        {
            if (g_regionCount >= kRegions) return nullptr;
            const size_t size = ((bytes > kGrowBytes ? bytes : kGrowBytes) + 0x3FFF) & ~static_cast<size_t>(0x3FFF);
            void* memory = nullptr;
            if (sceKernelMmap(nullptr, size, 3 /* read, write */, 0x1000 /* anonymous */ | 0x2 /* private */,
                              -1, 0, &memory) < 0 || !memory)
                return nullptr;
            r = &g_regions[g_regionCount++];
            *r = { static_cast<char*>(memory), 0, size };
        }
        char* p = r->base + r->used; r->used += bytes;
        return p;
    }

    bool Owns(const char* p)
    {
        for (int i = 0; i < g_regionCount; ++i)
            if (p >= g_regions[i].base + kHeader && p < g_regions[i].base + g_regions[i].cap) return true;
        return false;
    }

    void* Alloc(size_t n)
    {
        if (n == 0) n = 1;
        int c = 0; while (c < kClasses && kClass[c] < n) ++c;
        if (c < kClasses)
        {
            Guard g;
            if (g_free[c]) { FreeNode* f = g_free[c]; g_free[c] = f->next; return f; }
            if (char* p = Carve(kHeader + kClass[c]))
            {
                *reinterpret_cast<uint32_t*>(p) = static_cast<uint32_t>(c);
                return p + kHeader;
            }
        }
        // Large blocks come from the pool too: in Ghosts the game's malloc cannot serve them. A freed one is
        // reused by the next request it is big enough for, so compiling again does not use up the pool.
        {
            Guard g;
            const size_t need = (n + 15) & ~static_cast<size_t>(15);
            Large** best = nullptr;
            for (Large** at = &g_large; *at; at = &(*at)->next)
                if ((*at)->size >= need && (!best || (*at)->size < (*best)->size)) best = at;
            if (best)
            {
                Large* block = *best; *best = block->next;
                return block;
            }
            if (char* p = Carve(kHeader + need))
            {
                *reinterpret_cast<uint32_t*>(p) = static_cast<uint32_t>(kClasses);
                *reinterpret_cast<size_t*>(p + 8) = need;
                return p + kHeader;
            }
        }
        return std::malloc(n);
    }

    void Free(void* q)
    {
        if (!q) return;
        char* p = static_cast<char*>(q);
        if (Owns(p))
        {
            const uint32_t c = *reinterpret_cast<uint32_t*>(p - kHeader);
            if (c >= static_cast<uint32_t>(kClasses))
            {
                Guard g; Large* block = static_cast<Large*>(q);
                block->size = *reinterpret_cast<size_t*>(p - 8); block->next = g_large; g_large = block;
                return;
            }
            Guard g; FreeNode* f = static_cast<FreeNode*>(q); f->next = g_free[c]; g_free[c] = f;
            return;
        }
        std::free(q);
    }
}

void* operator new(std::size_t n)                                        { return Alloc(n); }
void* operator new[](std::size_t n)                                      { return Alloc(n); }
void* operator new(std::size_t n, const std::nothrow_t&) noexcept        { return Alloc(n); }
void* operator new[](std::size_t n, const std::nothrow_t&) noexcept      { return Alloc(n); }
void  operator delete(void* p) noexcept                                  { Free(p); }
void  operator delete[](void* p) noexcept                                { Free(p); }
void  operator delete(void* p, std::size_t) noexcept                     { Free(p); }
void  operator delete[](void* p, std::size_t) noexcept                   { Free(p); }
void  operator delete(void* p, const std::nothrow_t&) noexcept           { Free(p); }
void  operator delete[](void* p, const std::nothrow_t&) noexcept         { Free(p); }
