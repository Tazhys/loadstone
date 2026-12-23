// Modern Warfare Remastered (PS4) compiler. See h1_compiler.hpp.

#include "stdinc.hpp"

#include "iw/iw_compiler.hpp"
#include "h1/h1_compiler.hpp"

namespace xsk::arc::h1
{
namespace
{
#include "h1/h1_tables.hpp"

constexpr iw::game target{
    opcodes,
    functions, std::size(functions),
    methods, std::size(methods),
    tokens, std::size(tokens),
    max_string_id,
};
} // namespace

auto compile(std::string const& name, std::uint8_t const* data, std::size_t size) -> std::vector<std::uint8_t>
{
    return iw::compile(target, name, data, size);
}

} // namespace xsk::arc::h1
