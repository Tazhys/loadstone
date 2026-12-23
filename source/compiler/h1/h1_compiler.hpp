// Modern Warfare Remastered (PS4) compiler: the shared Infinity Ward back end with this game's tables.

#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace xsk::arc::h1
{

// See iw::compile.
auto compile(std::string const& name, std::uint8_t const* data, std::size_t size) -> std::vector<std::uint8_t>;

} // namespace xsk::arc::h1
