// Black Ops 4 (script VM 36), PS4 opcode numbers.
//
// Taken from atian-cod-tools by ate47 (GPL-3): the PLATFORM_PLAYSTATION
// registrations in gsc_opcodes_t8_36.hpp. Every instruction has many
// interchangeable values; the first one is listed here.

#pragma once

#include <cstdint>

namespace xsk::arc::t8
{

enum class op : std::uint16_t
{
    ClearParams = 0x00C,
    CheckClearParams = 0x00D,
    PreScriptCall = 0x00E,
    End = 0x011,
    GetUnsignedShort = 0x013,           // u16
    GetSelf = 0x01A,
    GetZero = 0x01B,
    SizeOf = 0x020,
    BitAnd = 0x021,
    Jump = 0x024,                       // s16
    Minus = 0x025,
    ScriptFunctionCallPointer = 0x02A,  // u8 params
    GetFloat = 0x02F,                   // f32
    ProfileStop = 0x031,
    GetByte = 0x038,                    // u8
    FirstArrayKeyCached = 0x03F,        // u8 index
    EvalArray = 0x041,
    JumpOnTrueExpr = 0x046,             // s16
    VectorConstant = 0x047,             // u8 flags
    WaitTillFrameEnd = 0x049,
    GetTime = 0x050,
    DevblockBegin = 0x051,              // s16, always skips on retail
    Notify = 0x053,
    GetUndefined = 0x054,
    GetLongInteger = 0x05A,             // u64
    Wait = 0x062,
    ScriptThreadCallPointer = 0x065,    // u8 params
    GetNegUnsignedInteger = 0x068,      // u32
    ScriptMethodThreadCallPointer = 0x06A, // u8 params
    CreateArray = 0x06C,
    EvalFieldVariableRef = 0x06E,       // u32 name
    ScriptMethodCallPointer = 0x07B,    // u8 params
    CastFieldObject = 0x07C,
    GetNegUnsignedShort = 0x07D,        // u16
    GetVector = 0x07F,                  // f32 x, y, z
    GetString = 0x080,                  // u32, patched by the linker
    EvalLocalVariableDefined = 0x082,   // u8 index
    GetResolveFunction = 0x0B1,         // u64, patched by the linker
    BoolNot = 0x08E,
    ShiftLeft = 0x08F,
    GreaterThanOrEqualTo = 0x095,
    EvalArrayRef = 0x09C,
    SuperEqual = 0x0A0,
    Multiply = 0x0A1,
    ProfileStart = 0x0A5,
    Vector = 0x0A8,
    JumpOnFalse = 0x0AB,                // s16
    ScriptFunctionCall = 0x0AF,         // u8 params, u64
    Dec = 0x0B9,
    JumpOnFalseExpr = 0x0BC,            // s16
    GetHash = 0x0C0,                    // u64
    EndOnCallback = 0x0C2,              // u8 count
    Plus = 0x0C9,
    SetNextArrayKeyCached = 0x0CC,      // u8 index
    ShiftRight = 0x0D0,
    BitOr = 0x0D3,
    WaitTillMatch = 0x0D5,              // u8 count
    SetVariableField = 0x0D6,
    WaitTill = 0x0DD,                   // u8 count
    LessThanOrEqualTo = 0x0E7,
    WaittillTimeout = 0x0FB,            // u8 count
    GetGlobal = 0x0FF,                  // u16, patched by the linker
    ScriptMethodCall = 0x100,           // u8 params, u64
    EvalLocalVariableCached = 0x103,    // u8 index
    BoolComplement = 0x126,
    GetGlobalObject = 0x13C,            // u16, patched by the linker
    JumpOnTrue = 0x148,                 // s16
    GetUnsignedInteger = 0x157,         // u32
    WaitFrame = 0x169,
    NotEqual = 0x16E,
    SafeCreateLocalVariables = 0x170,   // u8 count, { u32 name, u8 flags }
    GreaterThan = 0x179,
    EvalLocalVariableRefCached = 0x17E, // u8 index
    DecTop = 0x197,
    IsDefined = 0x19B,
    CastAndEvalFieldVariable = 0x19D,   // u32 name
    LessThan = 0x1A1,
    Modulus = 0x1BA,
    Divide = 0x1BC,
    Inc = 0x1C3,
    VectorScale = 0x1D2,
    ScriptMethodThreadCall = 0x1D8,     // u8 params, u64
    ScriptThreadCall = 0x1F9,           // u8 params, u64
    BitXor = 0x22B,
    Return = 0x240,
    GetNegByte = 0x2DF,                 // u8
    Equal = 0x2CA,
    EndOn = 0x6C7,                      // u8 count
};

} // namespace xsk::arc::t8
