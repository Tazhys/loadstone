// Source pre-pass for Black Ops 3 (T7) syntax. See t7_prepass.hpp.

#include "stdinc.hpp"
#include "t7/t7_prepass.hpp"

namespace xsk::arc::t7
{
namespace
{

enum class kind { space, newline, ident, number, string, punct };

struct token
{
    kind type;
    std::string text;
    std::size_t line;
};

auto lower(std::string s) -> std::string
{
    for (auto& c : s)
    {
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32);
    }

    return s;
}

[[noreturn]] void fail(std::string const& file, std::size_t line, std::string const& what)
{
    throw std::runtime_error("[ERROR]:compiler:" + file + ":" + std::to_string(line) + ": " + what);
}

auto is_word(char c) -> bool
{
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
}

// Splits the source into tokens. Comments and /# #/ blocks become blank space
// with their newlines kept; dev blocks never run on a retail build.
auto tokenize(std::string const& file, char const* data, std::size_t size) -> std::vector<token>
{
    std::vector<token> out;
    std::size_t i = 0, line = 1;

    auto at = [&](std::size_t n) -> char { return n < size ? data[n] : '\0'; };

    auto skip_block = [&](char end_a, char end_b, char const* what) {
        auto const start = line;
        i += 2;

        while (i < size && !(data[i] == end_a && at(i + 1) == end_b))
        {
            if (data[i] == '\n')
            {
                out.push_back({ kind::newline, "\n", line });
                line++;
            }
            i++;
        }

        if (i >= size) fail(file, start, std::string("unterminated ") + what);
        i += 2;
        out.push_back({ kind::space, " ", line });
    };

    while (i < size)
    {
        char const c = data[i];
        char const n = at(i + 1);

        if (c == '\0') break;

        if (c == '\n')
        {
            out.push_back({ kind::newline, "\n", line });
            line++;
            i++;
        }
        else if (c == ' ' || c == '\t' || c == '\r')
        {
            out.push_back({ kind::space, std::string(1, c), line });
            i++;
        }
        else if (c == '/' && n == '/')
        {
            while (i < size && data[i] != '\n') i++;
        }
        else if (c == '/' && n == '*') skip_block('*', '/', "comment");
        else if (c == '/' && n == '@') skip_block('@', '/', "script doc comment");
        else if (c == '/' && n == '#') skip_block('#', '/', "dev block");
        else if (c == '"')
        {
            std::string s(1, c);
            i++;

            while (i < size && data[i] != '"' && data[i] != '\n')
            {
                if (data[i] == '\\' && i + 1 < size) s += data[i++];
                s += data[i++];
            }

            if (i >= size || data[i] != '"') fail(file, line, "unterminated string");
            s += data[i++];
            out.push_back({ kind::string, s, line });
        }
        else if (is_word(c))
        {
            std::string s;
            auto const number = c >= '0' && c <= '9';

            // A backslash followed by a letter is a path separator.
            while (i < size && (is_word(data[i]) || (!number && data[i] == '\\' && is_word(at(i + 1))))) s += data[i++];

            out.push_back({ number ? kind::number : kind::ident, s, line });
        }
        else
        {
            static char const* const multi[] = { "===", "!==", "...", "<<=", ">>=", "&&", "||", "&=", "::", "->",
                                                 "==", "!=", "<=", ">=", "<<", ">>", "++", "--", "+=", "-=",
                                                 "*=", "/=", "%=", "|=", "^=" };
            std::string s(1, c);

            for (auto const* m : multi)
            {
                if (std::string_view(data + i, size - i).substr(0, std::strlen(m)) == m)
                {
                    s = m;
                    break;
                }
            }

            i += s.size();
            out.push_back({ kind::punct, s, line });
        }
    }

    return out;
}

// Names the shared grammar reads as operators rather than identifiers.
auto is_parser_keyword(std::string const& name) -> bool
{
    static std::set<std::string> const names = {
        "isdefined", "vectorscale", "anglestoup", "anglestoright", "anglestoforward", "angleclamp180",
        "vectortoangles", "abs", "gettime", "getdvar", "getdvarint", "getdvarfloat", "getdvarvector",
        "getdvarcolorred", "getdvarcolorgreen", "getdvarcolorblue", "getdvarcoloralpha", "getfirstarraykey",
        "getnextarraykey",
    };

    return names.count(name);
}

class rewriter
{
    std::string const& file_;
    std::vector<token> t_;
    dialect game_;

public:
    rewriter(std::string const& file, std::vector<token> tokens, dialect game) : file_(file), t_(std::move(tokens)), game_(game) {}

    auto next(std::size_t i) const -> std::size_t
    {
        for (i++; i < t_.size(); i++)
        {
            if (t_[i].type != kind::space && t_[i].type != kind::newline && !t_[i].text.empty()) break;
        }

        return i;
    }

    auto text(std::size_t i) const -> std::string { return i < t_.size() ? t_[i].text : std::string{}; }

    void blank(std::size_t i) { t_[i].text.clear(); }

    auto expect_ident(std::size_t i, char const* after) const -> std::string
    {
        if (i >= t_.size() || t_[i].type != kind::ident)
            fail(file_, i < t_.size() ? t_[i].line : 0, std::string("expected a name after ") + after);

        return lower(t_[i].text);
    }

    // Removes everything from i up to and including the next ';'.
    auto blank_statement(std::size_t i) -> std::size_t
    {
        auto const line = t_[i].line;

        for (; i < t_.size(); i++)
        {
            auto const end = t_[i].text == ";";
            if (t_[i].type != kind::newline) blank(i);
            if (end) return i;
        }

        fail(file_, line, "missing ';'");
    }

    // True when a '&' at this point is "address of function", not bitwise and.
    static auto unary_position(token const* prev) -> bool
    {
        if (prev == nullptr) return true;
        if (prev->type == kind::ident) return lower(prev->text) == "return" || lower(prev->text) == "case";
        if (prev->type == kind::number || prev->type == kind::string) return false;

        return prev->text != ")" && prev->text != "]";
    }

    auto run(std::string const& default_namespace) -> prepass_result
    {
        prepass_result result;
        auto name_space = lower(default_namespace);
        int depth = 0, parens = 0;
        bool autoexec = false, is_private = false, saw_function = false;
        token const* prev = nullptr;

        for (std::size_t i = 0; i < t_.size(); i++)
        {
            auto& tok = t_[i];

            if (tok.type == kind::space || tok.type == kind::newline || tok.text.empty())
                continue;

            auto const word = tok.type == kind::ident ? lower(tok.text) : std::string{};

            if (tok.text == "===" || tok.text == "!==")
                fail(file_, tok.line, "'" + tok.text + "' is not supported");

            if (tok.text == "->")
                fail(file_, tok.line, "classes ('->') are not supported");

            // sys::gettime() and friends: the parser treats these names as
            // keywords, which cannot follow "::".
            if (word == "sys" && text(next(i)) == "::" && is_parser_keyword(lower(text(next(next(i))))))
            {
                blank(next(i));
                blank(i);
                continue;
            }

            if (tok.text == "#")
            {
                auto const n = next(i);
                auto const directive = lower(text(n));

                if (n < t_.size() && t_[n].type == kind::string)
                {
                    // #"name" is a hash literal.
                    char buf[32];
                    auto const literal = t_[n].text.substr(1, t_[n].text.size() - 2);

                    if (game_ == dialect::t8)
                        std::snprintf(buf, sizeof(buf), "_hash_%016llx", static_cast<unsigned long long>(hash64_t8(literal)));
                    else
                        std::snprintf(buf, sizeof(buf), "_hash_%08x", hash_t7(literal));

                    tok.type = kind::ident;
                    tok.text = buf;

                    // The parser only takes strings and integers as case labels;
                    // the compiler turns this marked string back into a hash.
                    if (game_ == dialect::t8 && prev != nullptr && prev->text == "case")
                        tok.text = "\"" + std::string{ hash_case_marker } + std::string{ buf + 6 } + "\"";
                    blank(n);
                }
                else if (n == i + 1 && directive == "namespace")
                {
                    auto const id = next(n);
                    name_space = expect_ident(id, "#namespace");
                    i = blank_statement(i);
                    prev = nullptr;
                    continue;
                }
                else if (n == i + 1 && directive == "precache")
                {
                    // Only tells the asset linker what to pack; nothing at runtime.
                    i = blank_statement(i);
                    prev = nullptr;
                    continue;
                }
                else if (n == i + 1 && directive == "using_animtree")
                {
                    fail(file_, tok.line, "animation trees are not supported");
                }
                else if (n == i + 1 && (directive == "insert" || directive == "define" || directive == "if" || directive == "ifdef"))
                {
                    fail(file_, tok.line, "'#" + directive + "' (preprocessor) is not supported");
                }
                else if (n == i + 1 && t_[n].type == kind::ident)
                {
                    // #using / #include: left for the lexer, including the path.
                    for (; i < t_.size() && t_[i].text != ";"; i++) {}
                    prev = nullptr;
                    continue;
                }
            }
            else if (tok.text == ";" && parens == 0 && prev != nullptr && (prev->text == ";" || prev->text == "{" || prev->text == "}"))
            {
                // Stray semicolons are legal GSC but not in the grammar.
                blank(i);
                continue;
            }
            else if (game_ == dialect::t8 && tok.type == kind::ident
                && (word == "endon" || word == "notify" || word == "waittill" || word == "waittillmatch")
                && text(next(i)) == "(" && (prev == nullptr || (prev->text != "::" && prev->text != ".")))
            {
                tok.text = "t8op_" + word;
            }
            // Instructions in the T6 VM with a fixed argument count, ordinary
            // builtins here (getdvarint takes a default, for one).
            else if (game_ == dialect::t8 && tok.type == kind::ident && text(next(i)) == "("
                && (word == "anglestoup" || word == "anglestoright" || word == "anglestoforward"
                    || word == "angleclamp180" || word == "vectortoangles" || word == "abs" || word == "gettime"
                    || word.compare(0, 7, "getdvar") == 0 || word == "getfirstarraykey" || word == "getnextarraykey"))
            {
                tok.text = "t8op_" + word;
            }
            else if (game_ == dialect::t8 && depth == 0 && word == "event_handler")
            {
                fail(file_, tok.line, "'event_handler' functions are not supported");
            }
            else if (tok.text == "(") parens++;
            else if (tok.text == ")") parens--;
            else if (tok.text == "{") depth++;
            else if (tok.text == "}") depth--;
            else if (tok.text == "&")
            {
                auto const n = next(i);

                if (n < t_.size() && t_[n].type == kind::ident && unary_position(prev))
                {
                    // &func -> ::func, &space::func -> space::func
                    tok.text = text(next(n)) == "::" ? "" : "::";
                }
            }
            else if (depth == 0 && word == "function")
            {
                blank(i);
                saw_function = true;
                continue;
            }
            else if (depth == 0 && (word == "autoexec" || word == "private") && text(next(i)) != "(")
            {
                (word == "autoexec" ? autoexec : is_private) = true;
                blank(i);
                continue;
            }
            else if (depth == 0 && tok.type == kind::ident && text(next(i)) == "(")
            {
                func_info info;
                info.name = word;
                info.name_space = name_space;
                info.line = tok.line;
                info.autoexec = autoexec;
                info.is_private = is_private;
                i = parameters(next(i), info);
                result.functions.push_back(std::move(info));
                autoexec = is_private = saw_function = false;
                prev = &t_[i];
                continue;
            }

            if (!t_[i].text.empty()) prev = &t_[i];
        }

        for (auto const& entry : t_)
            result.source += entry.text;

        return result;
    }

    // Walks a declaration's parameter list, taking out "&" and "...". Returns
    // the index of the closing parenthesis.
    auto parameters(std::size_t open, func_info& info) -> std::size_t
    {
        int nest = 0;
        bool start = false; // at the start of a parameter

        for (auto i = open; i < t_.size(); i++)
        {
            auto const s = t_[i].text;

            if (s.empty() || t_[i].type == kind::space || t_[i].type == kind::newline)
                continue;

            if (s == "(" || s == "[")
            {
                start = nest == 0;
                nest++;
                continue;
            }

            if (s == ")" || s == "]")
            {
                if (--nest == 0) return i;
            }
            else if (nest == 1 && s == ",")
            {
                if (info.variadic) fail(file_, t_[i].line, "'...' must be the last parameter");
                start = true;
                continue;
            }
            else if (nest == 1 && start && s == "&" && next(i) < t_.size() && t_[next(i)].type == kind::ident)
            {
                auto const n = next(i);
                info.by_ref.insert(expect_ident(n, "'&'"));
                blank(i);
                continue;
            }
            else if (nest == 1 && start && s == "...")
            {
                t_[i].type = kind::ident;
                t_[i].text = "vararg";
                info.variadic = true;
            }

            start = false;
        }

        fail(file_, info.line, "unterminated parameter list");
    }
};

} // namespace

auto prepass(std::string const& file, char const* data, std::size_t size, std::string const& default_namespace, dialect game) -> prepass_result
{
    return rewriter{ file, tokenize(file, data, size), game }.run(default_namespace);
}

} // namespace xsk::arc::t7
