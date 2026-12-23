// Compiler back end shared by the Infinity Ward engine games (Ghosts, Modern Warfare Remastered). Parsing is
// the same front end as Black Ops II (lexer, parser, syntax tree); this emits their bytecode and string stack.

#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace xsk::arc::iw
{

struct name_id
{
    char const* name;
    std::uint32_t id;
};

// Name tables are sorted by name.
struct game
{
    std::uint8_t const* opcodes;
    name_id const* functions;
    std::size_t function_count;
    name_id const* methods;
    std::size_t method_count;
    name_id const* tokens;
    std::size_t token_count;
    std::uint32_t max_string_id;
};

// The result is a script asset: "GSC\0", compressedLen, len, bytecodeLen, zlib string stack, bytecode.
// The T6 context must have been initialised first (it owns the token storage). Throws on error.
auto compile(game const& target, std::string const& name, std::uint8_t const* data, std::size_t size)
    -> std::vector<std::uint8_t>;

} // namespace xsk::arc::iw
