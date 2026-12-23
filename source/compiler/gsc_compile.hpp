#pragma once

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

const void* GSC_CompileT6(const char* name, const void* src, size_t srcLen, size_t* outLen);

// Black Ops 3 (PS4). The object must be copied to an 8 byte aligned, writable
// buffer before the engine links it; it is only valid until the next compile.
const void* GSC_CompileT7(const char* name, const void* src, size_t srcLen, size_t* outLen);

// Black Ops 4 (PS4). `name` is the script's path in the game, with .gsc or .csc;
// it is stored in the object. Same alignment and lifetime rules as T7.
const void* GSC_CompileT8(const char* name, const void* src, size_t srcLen, size_t* outLen);

// Ghosts and Modern Warfare Remastered. The result is "GSC\0", compressedLen, len, bytecodeLen, zlib string
// stack, bytecode; it is only valid until the next compile.
const void* GSC_CompileIW6(const char* name, const void* src, size_t srcLen, size_t* outLen);
const void* GSC_CompileH1(const char* name, const void* src, size_t srcLen, size_t* outLen);

const char* GSC_CompileError(void);

void GSC_CompileShutdown(void);

#ifdef __cplusplus
}
#endif
