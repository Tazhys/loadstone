// Black Ops 3 (T7, script VM 1C, PS4) compiler: source text to the object the
// engine links. Parsing is shared with T6 (lexer, parser, AST).

#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace xsk::arc::t7
{

// The T6 context must have been initialised first (it owns the token storage).
// Throws on error. The result must be placed at an address aligned to at least
// 8 bytes: the VM aligns operand addresses, not offsets.
auto compile(std::string const& name, std::uint8_t const* data, std::size_t size) -> std::vector<std::uint8_t>;

} // namespace xsk::arc::t7
