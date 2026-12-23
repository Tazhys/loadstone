// Source pre-pass for Black Ops 3 (T7) syntax.
//
// The bison parser is the T6 one and its grammar is not in the tree, so the
// BO3-only syntax is rewritten (or recorded and removed) before lexing. Line
// numbers are preserved, so parser and compiler errors point at the right line.

#pragma once

#include <cstddef>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

namespace xsk::arc::t7
{

// Black Ops 3 name hash: FNV-1a from 0x4B9ACE2F over the lower cased name, with
// one extra multiply at the end.
inline auto hash_t7(std::string const& name) -> std::uint32_t
{
    std::uint32_t hash = 0x4B9ACE2F;

    for (auto c : name)
    {
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32);
        hash = (hash ^ static_cast<std::uint8_t>(c)) * 0x1000193u;
    }

    return hash * 0x1000193u;
}

// Black Ops 4 name hash of a #"literal": 64-bit FNV-1a, top bit cleared.
inline auto hash64_t8(std::string const& name) -> std::uint64_t
{
    std::uint64_t hash = 0xCBF29CE484222325ull;

    for (auto c : name)
    {
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32);
        else if (c == '\\') c = '/';
        hash = (hash ^ static_cast<std::uint8_t>(c)) * 0x100000001B3ull;
    }

    return hash & 0x7FFFFFFFFFFFFFFFull;
}

// Black Ops 4 also goes through this pre-pass. It differs in the width of
// #"literals", and endon, notify, waittill and waittillmatch are renamed to
// t8op_<name> so they parse as calls (waittill returns a value there).
enum class dialect { t7, t8 };

// Prefix of the string that stands for `case #"name":` on Black Ops 4.
constexpr char const* hash_case_marker = "__t8hash_";

// What a function declaration says that the T6 AST has no room for.
struct func_info
{
    std::string name;
    std::string name_space;
    std::size_t line = 0;
    bool autoexec = false;
    bool is_private = false;
    bool variadic = false;          // last parameter was "..."
    std::set<std::string> by_ref;   // parameters written as &name
};

struct prepass_result
{
    std::string source;
    std::vector<func_info> functions; // in declaration order
};

auto prepass(std::string const& file, char const* data, std::size_t size, std::string const& default_namespace, dialect game = dialect::t7) -> prepass_result;

} // namespace xsk::arc::t7
