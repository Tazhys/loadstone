// Black Ops 4 (T8, script VM 36, PS4) compiler: source text to the object the
// engine links. Parsing is shared with T6 (lexer, parser, AST), and the source
// pre-pass with T7.

#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace xsk::arc::t8
{

// The T6 context must have been initialised first (it owns the token storage).
// `name` is the script's path inside the game, ending in .gsc or .csc. Throws on
// error. The result must be placed at an address aligned to at least 8 bytes.
auto compile(std::string const& name, std::uint8_t const* data, std::size_t size) -> std::vector<std::uint8_t>;

} // namespace xsk::arc::t8
