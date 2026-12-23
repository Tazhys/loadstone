// Black Ops 3 (script VM 1C), PS4 opcode numbers.
//
// Every instruction has many interchangeable values; one is listed here. The
// numbers are the PLATFORM_PLAYSTATION registrations in atian-cod-tools
// (gsc_opcodes_t7_1c.hpp, dual MIT / GPL-3), each checked against the retail
// eboot's g_ScrVmOpcodeHandlers table. ShiftRight is missing from that list and
// was taken from the dispatch table (handler 0x770760).

#pragma once

#include <cstdint>

namespace xsk::arc::t7
{

enum class op : std::uint16_t
{
    End = 0x0010,
    Return = 0x068F,
    GetUndefined = 0x0958,
    GetZero = 0x069D,
    GetByte = 0x0167,                   // u8
    GetNegByte = 0x1E39,                // u8
    GetShort = 0x028D,                  // u16, zero extended by the VM
    GetNegUnsignedShort = 0x003D,       // u16
    GetInteger = 0x01CD,                // i32
    GetFloat = 0x0101,                  // f32
    GetString = 0x01A8,                 // u32, patched by the linker
    GetIString = 0x29E7,                // u32, patched by the linker
    GetHash = 0x08E3,                   // u32
    VectorConstant = 0x03C7,            // u8 flags
    Vector = 0x26A8,
    VectorScale = 0x2605,
    GetLevel = 0x009A,
    GetGame = 0x14A8,
    GetGameRef = 0x242A,
    GetAnim = 0x1A72,
    GetSelf = 0x0489,
    GetTime = 0x2FA2,
    EmptyArray = 0x3137,
    GetFunction = 0x11AB,               // u64, patched by the linker
    SafeCreateLocalVariables = 0x1599,  // u8 count, { u32 name, u8 flags }
    CheckClearParams = 0x000D,
    ClearParams = 0x000C,
    EvalLocalVariableCached = 0x01AB,   // u8 index
    EvalLocalVariableRefCached = 0x236A, // u8 index
    SetWaittillVariable = 0x16D2,       // u8 index
    SetVariableField = 0x2095,
    CastFieldObject = 0x205B,
    EvalFieldVariable = 0x074B,         // u32 name
    EvalFieldVariableRef = 0x0104,      // u32 name
    ClearFieldVariable = 0x0237,        // u32 name
    EvalArray = 0x0098,
    EvalArrayRef = 0x040A,
    ClearArray = 0x370C,
    FirstArrayKey = 0x1877,
    NextArrayKey = 0x001D,
    SizeOf = 0x1506,
    IsDefined = 0x1AB2,
    PreScriptCall = 0x000E,
    ScriptFunctionCall = 0x2E6C,        // u8 params, u64
    ScriptThreadCall = 0x048F,          // u8 params, u64
    ScriptMethodCall = 0x2781,          // u8 params, u64
    ScriptMethodThreadCall = 0x0A74,    // u8 params, u64
    ScriptFunctionCallPointer = 0x060D, // u8 params
    ScriptThreadCallPointer = 0x1BB2,   // u8 params
    ScriptMethodCallPointer = 0x015D,   // u8 params
    ScriptMethodThreadCallPointer = 0x233C, // u8 params
    DecTop = 0x217D,
    Jump = 0x0085,                      // s16
    JumpOnTrue = 0x01B8,                // s16
    JumpOnFalse = 0x01ED,               // s16
    JumpOnTrueExpr = 0x07EE,            // s16
    JumpOnFalseExpr = 0x002B,           // s16
    DevblockBegin = 0x1054,             // s16, always skips on retail
    Equal = 0x052A,
    NotEqual = 0x302E,
    LessThan = 0x35D7,
    LessThanOrEqualTo = 0x0042,
    GreaterThan = 0x0186,
    GreaterThanOrEqualTo = 0x11E5,
    BitOr = 0x0352,
    BitXor = 0x24DD,
    BitAnd = 0x0E15,
    ShiftLeft = 0x0031,
    ShiftRight = 0x0067,
    Plus = 0x184C,
    Minus = 0x0017,
    Multiply = 0x26D4,
    Divide = 0x0125,
    Modulus = 0x1B77,
    BoolNot = 0x1045,
    BoolComplement = 0x28BB,
    Inc = 0x0343,
    Dec = 0x0130,
    Wait = 0x0404,
    WaitTillFrameEnd = 0x29F1,
    WaitTill = 0x36A4,
    Notify = 0x23EA,
    EndOn = 0x1017,
};

} // namespace xsk::arc::t7
