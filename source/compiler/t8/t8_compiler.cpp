// Black Ops 4 (T8, script VM 36, PS4) compiler.
//
// The statement and expression walk follows t7/t7_compiler.cpp, which follows
// t6/compiler.cpp (xensik gsc-tool, GPL-3). The object layout, name hashes and
// instruction sequences are ported from atian-cod-tools by ate47 (GPL-3).
//
// Instructions are u16 values aligned to 2; operands are aligned to their own
// size relative to the start of the object.

#include "stdinc.hpp"
#include "t6/t6.hpp"
#include "t6/parser.hpp"
#include "t6/lexer.hpp"

#include "t7/t7_prepass.hpp"
#include "t8/t8_compiler.hpp"
#include "t8/t8_opcodes.hpp"

namespace xsk::arc::t8
{
namespace
{

namespace ast = xsk::arc::ast;
using t7::func_info;
using t7::hash64_t8;
using t7::prepass_result;

constexpr std::uint64_t magic = 0x36000A0D43534780;
constexpr std::uint32_t default_checksum = 0x636E9D38;
constexpr std::size_t header_size = 0x60;
constexpr std::size_t export_size = 24;

enum : std::uint8_t
{
    export_autoexec = 0x02,
    export_private = 0x04,
    export_variadic = 0x20,

    import_reference = 1,
    import_function = 2,
    import_thread = 3,
    import_method = 5,
    import_method_thread = 6,
    import_developer = 0x10,
    import_get_call = 0x20, // unqualified name: may be an engine builtin

    local_by_ref = 0x01,
    local_vararg = 0x02,
};

// Names of the form hash_1234abcd (and var_, function_, ...) as the decompilers
// write them stand for the hash itself.
auto hash_pattern(std::string const& name, std::uint64_t& out) -> bool
{
    static char const* const prefixes[] = { "var_", "event_", "function_", "namespace_", "script_", "hash_", "file_" };

    for (auto const* prefix : prefixes)
    {
        auto const length = std::strlen(prefix);

        if (name.compare(0, length, prefix) != 0 || name.size() == length)
            continue;

        char* end = nullptr;
        out = std::strtoull(name.c_str() + length, &end, 16);

        if (*end == '\0')
            return true;
    }

    return false;
}

// Names of functions, namespaces, fields and variables: 32-bit.
auto hash32(std::string const& name) -> std::uint32_t
{
    std::uint64_t known;

    if (hash_pattern(name, known))
        return static_cast<std::uint32_t>(known);

    std::uint32_t hash = 0x4B9ACE2F;

    for (auto c : name)
    {
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32);
        else if (c == '\\') c = '/';

        auto const sum = static_cast<std::uint32_t>(static_cast<std::int32_t>(static_cast<signed char>(c))) + hash;
        auto const mixed = sum ^ (sum << 10);
        hash = mixed + (mixed >> 6);
    }

    auto const nine = 9 * hash;
    return 0x8001 * (nine ^ (nine >> 11));
}

// Script paths: 64-bit.
auto hash_path(std::string const& path) -> std::uint64_t
{
    std::uint64_t known;

    if (hash_pattern(path, known))
        return known;

    return hash64_t8(path);
}

auto crc32(std::uint8_t const* data, std::size_t size) -> std::uint32_t
{
    std::uint32_t crc = 0xFFFFFFFF;

    for (std::size_t i = 0; i < size; i++)
    {
        crc ^= data[i];
        for (int bit = 0; bit < 8; bit++)
            crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1)));
    }

    return ~crc;
}

class buffer
{
public:
    std::vector<std::uint8_t> data;

    auto pos() const -> std::uint32_t { return static_cast<std::uint32_t>(data.size()); }
    void align(std::size_t n) { while (data.size() % n) data.push_back(0); }
    void zero(std::size_t n) { data.insert(data.end(), n, 0); }

    // Little endian, aligned to the value's own size.
    template <typename T> void write(T value)
    {
        align(sizeof(T));
        data.insert(data.end(), sizeof(T), 0);
        patch(data.size() - sizeof(T), value);
    }

    template <typename T> void patch(std::size_t at, T value)
    {
        auto const v = static_cast<std::uint64_t>(value);

        for (std::size_t i = 0; i < sizeof(T); i++)
            data[at + i] = static_cast<std::uint8_t>(v >> (8 * i));
    }

    void string(std::string const& s)
    {
        data.insert(data.end(), s.begin(), s.end());
        data.push_back(0);
    }
};

using import_key = std::tuple<std::uint32_t, std::uint32_t, std::uint8_t, std::uint8_t>; // name, space, params, flags

struct signature
{
    std::size_t params;
    bool variadic;
};

struct case_group
{
    ast::expr const* label; // null for default
    std::vector<ast::stmt const*> body;
};

struct loop
{
    int brk;
    int cont; // -1: none
};

struct foreach_names
{
    std::string array, key, next;
};

auto is_dev_builtin(std::string const& name) -> bool
{
    return name == "assert" || name == "assertmsg" || name == "errormsg" || name == "println" || name == "throw";
}

// The objects the VM keeps for every script.
auto is_global(std::string const& name) -> bool
{
    return name == "level" || name == "game" || name == "anim" || name == "world" || name == "classes"
        || name == "mission" || name == "sharedstructs" || name == "memory";
}

class compiler
{
    std::string const& file_;
    prepass_result const& pre_;
    buffer out_;

    std::map<std::string, std::vector<std::uint32_t>> strings_;
    std::map<std::string, std::vector<std::uint32_t>> globals_;
    std::map<import_key, std::vector<std::uint32_t>> imports_;
    std::map<std::pair<std::uint32_t, std::uint32_t>, signature> locals_functions_;

    // Per function.
    func_info const* info_ = nullptr;
    std::vector<std::string> locals_;
    std::unordered_map<std::string, ast::expr const*> constants_;
    std::vector<int> labels_;
    std::vector<std::pair<std::uint32_t, int>> jumps_;
    std::vector<loop> loops_;
    std::map<ast::stmt_foreach const*, foreach_names> foreach_temps_;
    std::map<ast::stmt_switch const*, std::string> switch_temps_;
    std::size_t temps_ = 0;

public:
    compiler(std::string const& file, prepass_result const& pre) : file_(file), pre_(pre) {}

    auto run(std::string const& name, ast::program const& program) -> std::vector<std::uint8_t>;

private:
    template <typename Node>
    [[noreturn]] void fail(Node const& node, std::string const& what) const
    {
        // loc() is only non-const in the shared node types.
        throw comp_error(const_cast<Node&>(node).loc(), what);
    }

    // ---- emission ---------------------------------------------------------

    void emit(op code) { out_.write<std::uint16_t>(static_cast<std::uint16_t>(code)); }
    void emit_u8(op code, std::uint8_t v) { emit(code); out_.write<std::uint8_t>(v); }
    void emit_u16(op code, std::uint16_t v) { emit(code); out_.write<std::uint16_t>(v); }
    void emit_u32(op code, std::uint32_t v) { emit(code); out_.write<std::uint32_t>(v); }
    void emit_u64(op code, std::uint64_t v) { emit(code); out_.write<std::uint64_t>(v); }

    auto new_label() -> int
    {
        labels_.push_back(-1);
        return static_cast<int>(labels_.size() - 1);
    }

    void place(int label) { labels_[label] = static_cast<int>(out_.pos()); }

    void jump(op code, int label)
    {
        emit(code);
        out_.write<std::uint16_t>(0);
        jumps_.push_back({ out_.pos() - 2, label });
    }

    void string_op(std::string const& value)
    {
        emit_u32(op::GetString, 0);
        strings_[value].push_back(out_.pos() - 4);
    }

    void global_op(op code, std::string const& name)
    {
        emit_u16(code, 0);
        globals_[name].push_back(out_.pos() - 2);
    }

    void import_ref(std::uint32_t position, std::string const& name, std::uint32_t space, std::size_t params, std::uint8_t flags)
    {
        imports_[{ hash32(name), space, static_cast<std::uint8_t>(params), flags }].push_back(position);
    }

    // ---- locals -----------------------------------------------------------

    void declare(std::string const& name)
    {
        if (std::find(locals_.begin(), locals_.end(), name) == locals_.end())
            locals_.push_back(name);
    }

    // Index from the most recently created variable.
    auto local_index(std::string const& name) const -> int
    {
        for (std::size_t i = 0; i < locals_.size(); i++)
        {
            if (locals_[i] == name) return static_cast<int>(locals_.size() - 1 - i);
        }

        return -1;
    }

    auto local_index(ast::expr_identifier const& name) const -> std::uint8_t
    {
        auto const index = local_index(name.value);

        if (index < 0)
            fail(name, "local variable '" + name.value + "' not found.");

        return static_cast<std::uint8_t>(index);
    }

    // The global object an expression names, or an empty string.
    auto global_of(ast::expr const& expr) const -> std::string
    {
        if (expr == ast::kind::expr_level) return "level";
        if (expr == ast::kind::expr_game) return "game";
        if (expr == ast::kind::expr_anim) return "anim";

        if (expr == ast::kind::expr_identifier)
        {
            auto const& name = expr.as_identifier->value;

            if (is_global(name) && local_index(name) < 0 && !constants_.count(name))
                return name;
        }

        return {};
    }

    void variable(op code, std::string const& name) { emit_u8(code, static_cast<std::uint8_t>(local_index(name))); }
    void eval_local(std::string const& name) { variable(op::EvalLocalVariableCached, name); }
    void set_local(std::string const& name) { variable(op::EvalLocalVariableRefCached, name); emit(op::SetVariableField); }

    // ---- collecting variables ---------------------------------------------

    void collect_lvalue(ast::expr const& expr)
    {
        if (expr == ast::kind::expr_identifier)
        {
            if (!is_global(expr.as_identifier->value))
                declare(expr.as_identifier->value);
        }
        else if (expr == ast::kind::expr_array)
            collect_lvalue(expr.as_array->obj);
    }

    void collect_assignment(ast::expr const& expr)
    {
        switch (expr.kind())
        {
            case ast::kind::expr_increment: collect_lvalue(expr.as_increment->lvalue); break;
            case ast::kind::expr_decrement: collect_lvalue(expr.as_decrement->lvalue); break;
            case ast::kind::expr_assign_equal:
            case ast::kind::expr_assign_add:
            case ast::kind::expr_assign_sub:
            case ast::kind::expr_assign_mul:
            case ast::kind::expr_assign_div:
            case ast::kind::expr_assign_mod:
            case ast::kind::expr_assign_shift_left:
            case ast::kind::expr_assign_shift_right:
            case ast::kind::expr_assign_bitwise_or:
            case ast::kind::expr_assign_bitwise_and:
            case ast::kind::expr_assign_bitwise_exor:
                collect_lvalue(expr.as_assign->lvalue);
                break;
            default: break;
        }
    }

    void collect_list(ast::stmt_list const& list)
    {
        for (auto const& entry : list.list)
            collect(entry);
    }

    void collect(ast::stmt const& stmt)
    {
        switch (stmt.kind())
        {
            case ast::kind::stmt_list: collect_list(*stmt.as_list); break;
            case ast::kind::stmt_expr: collect_assignment(stmt.as_expr->expr); break;
            case ast::kind::stmt_assign: collect_assignment(stmt.as_assign->expr); break;
            case ast::kind::stmt_if: collect(stmt.as_if->stmt); break;
            case ast::kind::stmt_ifelse:
                collect(stmt.as_ifelse->stmt_if);
                collect(stmt.as_ifelse->stmt_else);
                break;
            case ast::kind::stmt_while: collect(stmt.as_while->stmt); break;
            case ast::kind::stmt_dowhile: collect(stmt.as_dowhile->stmt); break;
            case ast::kind::stmt_for:
                collect(stmt.as_for->init);
                collect(stmt.as_for->stmt);
                collect(stmt.as_for->iter);
                break;
            case ast::kind::stmt_foreach:
            {
                auto const& node = *stmt.as_foreach;
                auto const number = std::to_string(++temps_);
                foreach_names names{ "$a" + number, "$k" + number, "$n" + number };

                if (node.use_key)
                {
                    if (node.key_expr != ast::kind::expr_identifier)
                        fail(node, "foreach key must be a local variable");

                    names.key = node.key_expr.as_identifier->value;
                }

                if (node.value_expr != ast::kind::expr_identifier)
                    fail(node, "foreach value must be a local variable");

                declare(names.array);
                declare(names.key);
                declare(node.value_expr.as_identifier->value);
                declare(names.next);
                foreach_temps_[&node] = names;
                collect(node.stmt);
                break;
            }
            case ast::kind::stmt_switch:
            {
                auto const temp = "$s" + std::to_string(++temps_);
                declare(temp);
                switch_temps_[stmt.as_switch.get()] = temp;
                collect_list(*stmt.as_switch->stmt);
                break;
            }
            case ast::kind::stmt_case: collect_list(*stmt.as_case->stmt); break;
            case ast::kind::stmt_default: collect_list(*stmt.as_default->stmt); break;
            default: break;
        }
    }

    // ---- statements -------------------------------------------------------

    void statement_list(ast::stmt_list const& list)
    {
        for (auto const& entry : list.list)
            statement(entry);
    }

    void statement(ast::stmt const& stmt)
    {
        switch (stmt.kind())
        {
            case ast::kind::null: break;
            case ast::kind::stmt_list: statement_list(*stmt.as_list); break;
            case ast::kind::stmt_expr: assignment(stmt.as_expr->expr); break;
            case ast::kind::stmt_assign: assignment(stmt.as_assign->expr); break;
            case ast::kind::stmt_call:
                if (stmt.as_call->expr == ast::kind::expr_call)
                    call(stmt.as_call->expr.as_call->call, nullptr, true);
                else if (stmt.as_call->expr == ast::kind::expr_method)
                    call(stmt.as_call->expr.as_method->call, &stmt.as_call->expr.as_method->obj, true);
                else
                    fail(*stmt.as_call, "unknown call statement expression");
                break;
            case ast::kind::stmt_const:
            {
                auto const& node = *stmt.as_const;

                if (constants_.count(node.lvalue->value))
                    fail(node, "duplicated constant '" + node.lvalue->value + "'");

                if (local_index(node.lvalue->value) >= 0)
                    fail(node, "constant already defined as local variable '" + node.lvalue->value + "'");

                constants_[node.lvalue->value] = &node.rvalue;
                break;
            }
            case ast::kind::stmt_wait:
                value(stmt.as_wait->time);
                emit(op::Wait);
                break;
            case ast::kind::stmt_waittillframeend: emit(op::WaitTillFrameEnd); break;
            case ast::kind::stmt_if:
            {
                auto const end = new_label();
                branch(stmt.as_if->test, false, end);
                statement(stmt.as_if->stmt);
                place(end);
                break;
            }
            case ast::kind::stmt_ifelse:
            {
                auto const other = new_label();
                auto const end = new_label();
                branch(stmt.as_ifelse->test, false, other);
                statement(stmt.as_ifelse->stmt_if);
                jump(op::Jump, end);
                place(other);
                statement(stmt.as_ifelse->stmt_else);
                place(end);
                break;
            }
            case ast::kind::stmt_while:
            {
                auto const top = new_label();
                auto const end = new_label();
                place(top);
                if (!always_true(stmt.as_while->test))
                    branch(stmt.as_while->test, false, end);
                body(stmt.as_while->stmt, { end, top });
                jump(op::Jump, top);
                place(end);
                break;
            }
            case ast::kind::stmt_dowhile:
            {
                auto const top = new_label();
                auto const next = new_label();
                auto const end = new_label();
                place(top);
                body(stmt.as_dowhile->stmt, { end, next });
                place(next);
                if (always_true(stmt.as_dowhile->test))
                    jump(op::Jump, top);
                else
                    branch(stmt.as_dowhile->test, true, top);
                place(end);
                break;
            }
            case ast::kind::stmt_for:
            {
                auto const& node = *stmt.as_for;
                auto const top = new_label();
                auto const next = new_label();
                auto const end = new_label();
                statement(node.init);
                place(top);
                if (!always_true(node.test))
                    branch(node.test, false, end);
                body(node.stmt, { end, next });
                place(next);
                statement(node.iter);
                jump(op::Jump, top);
                place(end);
                break;
            }
            case ast::kind::stmt_foreach: foreach_statement(*stmt.as_foreach); break;
            case ast::kind::stmt_switch: switch_statement(*stmt.as_switch); break;
            case ast::kind::stmt_break:
                if (loops_.empty()) fail(*stmt.as_break, "illegal break statement");
                jump(op::Jump, loops_.back().brk);
                break;
            case ast::kind::stmt_continue:
                if (loops_.empty() || loops_.back().cont < 0) fail(*stmt.as_continue, "illegal continue statement");
                jump(op::Jump, loops_.back().cont);
                break;
            case ast::kind::stmt_return:
                if (stmt.as_return->expr != ast::kind::null)
                {
                    value(stmt.as_return->expr);
                    emit(op::Return);
                }
                else
                    emit(op::End);
                break;
            case ast::kind::stmt_prof_begin:
            case ast::kind::stmt_prof_end:
                break;
            default:
                fail(stmt, "statement not supported for Black Ops 4");
        }
    }

    void body(ast::stmt const& stmt, loop const& entry)
    {
        loops_.push_back(entry);
        statement(stmt);
        loops_.pop_back();
    }

    auto always_true(ast::expr const& expr) const -> bool
    {
        switch (expr.kind())
        {
            case ast::kind::null:
            case ast::kind::expr_true:
                return true;
            case ast::kind::expr_integer:
                return std::strtoll(expr.as_integer->value.c_str(), nullptr, 10) != 0;
            default:
                return false;
        }
    }

    // Jumps to label when the condition is `when`.
    void branch(ast::expr const& test, bool when, int label)
    {
        if (test == ast::kind::expr_not)
        {
            value(test.as_not->rvalue);
            jump(when ? op::JumpOnFalse : op::JumpOnTrue, label);
        }
        else
        {
            value(test);
            jump(when ? op::JumpOnTrue : op::JumpOnFalse, label);
        }
    }

    void foreach_statement(ast::stmt_foreach const& node)
    {
        auto const& names = foreach_temps_.at(&node);
        auto const& item = node.value_expr.as_identifier->value;
        auto const top = new_label();
        auto const next = new_label();
        auto const end = new_label();

        value(node.array_expr);
        set_local(names.array);
        variable(op::FirstArrayKeyCached, names.array);
        set_local(names.key);

        place(top);
        eval_local(names.key);
        emit(op::IsDefined);
        jump(op::JumpOnFalse, end);
        eval_local(names.key);
        eval_local(names.array);
        emit(op::EvalArray);
        set_local(item);
        eval_local(names.key);
        eval_local(names.array);
        variable(op::SetNextArrayKeyCached, names.next);

        body(node.stmt, { end, next });

        place(next);
        eval_local(names.next);
        set_local(names.key);
        jump(op::Jump, top);
        place(end);
    }

    // A switch is compiled as compares and jumps.
    void switch_statement(ast::stmt_switch const& node)
    {
        auto const& temp = switch_temps_.at(&node);
        std::vector<case_group> groups;
        auto has_default = false;

        for (auto const& entry : node.stmt->list)
        {
            if (entry == ast::kind::stmt_case)
            {
                groups.push_back({ &entry.as_case->label, {} });
                for (auto const& s : entry.as_case->stmt->list)
                    groups.back().body.push_back(&s);
            }
            else if (entry == ast::kind::stmt_default)
            {
                if (has_default) fail(node, "a switch can only have one default");
                has_default = true;
                groups.push_back({ nullptr, {} });
                for (auto const& s : entry.as_default->stmt->list)
                    groups.back().body.push_back(&s);
            }
            else
            {
                if (groups.empty()) fail(entry, "missing case statement");
                groups.back().body.push_back(&entry);
            }
        }

        auto const end = new_label();
        auto fallback = end;
        std::vector<int> starts;

        for (auto const& group : groups)
        {
            starts.push_back(new_label());
            if (group.label == nullptr) fallback = starts.back();
        }

        value(node.test);
        set_local(temp);
        eval_local(temp);
        emit(op::IsDefined);
        jump(op::JumpOnFalse, fallback);

        for (std::size_t i = 0; i < groups.size(); i++)
        {
            auto const* label = groups[i].label;

            if (label == nullptr)
                continue;

            if (*label != ast::kind::expr_integer && *label != ast::kind::expr_string && *label != ast::kind::expr_hash
                && *label != ast::kind::expr_negate && *label != ast::kind::expr_identifier)
                fail(node, "case type must be int or string");

            if (*label == ast::kind::expr_identifier && !constants_.count(label->as_identifier->value))
                fail(node, "case label must be a constant");

            auto const marker = std::strlen(t7::hash_case_marker);

            if (*label == ast::kind::expr_string && label->as_string->value.compare(0, marker, t7::hash_case_marker) == 0)
                emit_u64(op::GetHash, std::strtoull(label->as_string->value.c_str() + marker, nullptr, 16));
            else
                value(*label);

            eval_local(temp);
            emit(op::Equal);
            jump(op::JumpOnTrue, starts[i]);
        }

        jump(op::Jump, fallback);

        loops_.push_back({ end, loops_.empty() ? -1 : loops_.back().cont });

        for (std::size_t i = 0; i < groups.size(); i++)
        {
            place(starts[i]);
            for (auto const* s : groups[i].body)
                statement(*s);
        }

        loops_.pop_back();
        place(end);
    }

    // ---- assignment -------------------------------------------------------

    void assignment(ast::expr const& expr)
    {
        switch (expr.kind())
        {
            case ast::kind::null:
                return;
            case ast::kind::expr_increment:
                reference(expr.as_increment->lvalue);
                emit(op::Inc);
                return;
            case ast::kind::expr_decrement:
                reference(expr.as_decrement->lvalue);
                emit(op::Dec);
                return;
            default:
                break;
        }

        auto code = op::End;

        switch (expr.kind())
        {
            case ast::kind::expr_assign_equal: break;
            case ast::kind::expr_assign_add: code = op::Plus; break;
            case ast::kind::expr_assign_sub: code = op::Minus; break;
            case ast::kind::expr_assign_mul: code = op::Multiply; break;
            case ast::kind::expr_assign_div: code = op::Divide; break;
            case ast::kind::expr_assign_mod: code = op::Modulus; break;
            case ast::kind::expr_assign_shift_left: code = op::ShiftLeft; break;
            case ast::kind::expr_assign_shift_right: code = op::ShiftRight; break;
            case ast::kind::expr_assign_bitwise_or: code = op::BitOr; break;
            case ast::kind::expr_assign_bitwise_and: code = op::BitAnd; break;
            case ast::kind::expr_assign_bitwise_exor: code = op::BitXor; break;
            default: fail(expr, "unknown expression statement");
        }

        auto const& node = *expr.as_assign;

        if (code == op::End)
        {
            value(node.rvalue);
        }
        else
        {
            value(node.lvalue);
            value(node.rvalue);
            emit(code);
        }

        reference(node.lvalue);
        emit(op::SetVariableField);
    }

    // Leaves a reference to a variable for SetVariableField / Inc / Dec.
    void reference(ast::expr const& expr)
    {
        switch (expr.kind())
        {
            case ast::kind::expr_paren:
                reference(expr.as_paren->child);
                break;
            case ast::kind::expr_identifier:
                if (constants_.count(expr.as_identifier->value))
                    fail(expr, "variable name already defined as constant '" + expr.as_identifier->value + "'");
                emit_u8(op::EvalLocalVariableRefCached, local_index(*expr.as_identifier));
                break;
            case ast::kind::expr_field:
                value(expr.as_field->obj);
                emit(op::CastFieldObject);
                emit_u32(op::EvalFieldVariableRef, hash32(expr.as_field->field->value));
                break;
            case ast::kind::expr_array:
            {
                auto const& node = *expr.as_array;
                value(node.key);

                auto const global = global_of(node.obj);

                if (!global.empty())
                    global_op(op::GetGlobalObject, global);
                else if (node.obj == ast::kind::expr_identifier || node.obj == ast::kind::expr_field || node.obj == ast::kind::expr_array)
                    reference(node.obj);
                else
                    fail(expr, "invalid array lvalue");

                emit(op::EvalArrayRef);
                break;
            }
            default:
                fail(expr, "invalid lvalue");
        }
    }

    // ---- expressions ------------------------------------------------------

    void reversed(std::vector<ast::expr> const& list)
    {
        for (auto i = list.size(); i-- > 0;)
            value(list[i]);
    }

    void script_call(op code, std::string const& name, std::uint32_t space, std::size_t params, std::uint8_t flags)
    {
        emit(code);
        auto const position = out_.pos() - 2;
        out_.write<std::uint8_t>(static_cast<std::uint8_t>(params));
        out_.write<std::uint64_t>(hash32(name) | (static_cast<std::uint64_t>(space) << 32));
        import_ref(position, name, space, params, flags);
    }

    // The namespace a name written as name or space::name refers to.
    template <typename Node>
    auto name_space_of(Node const& node, std::string const& path) const -> std::uint32_t
    {
        if (path.find('/') != std::string::npos)
            fail(node, "call by namespace, not by path: add '#using " + path + ";' and write namespace::function");

        return hash32(path.empty() ? info_->name_space : path);
    }

    // endon, notify, waittill and the other calls that are instructions.
    // Returns false when the name is an ordinary function.
    template <typename Node>
    auto vm_call(Node const& node, std::string const& name, std::vector<ast::expr> const& args,
        ast::expr const* obj, bool is_stmt) -> bool
    {
        auto code = op::End;
        auto needs_object = true;
        auto counted = true;
        auto returns = false;
        std::size_t minimum = 1;

        if (name == "t8op_endon") code = op::EndOn;
        else if (name == "t8op_notify") { code = op::Notify; counted = false; }
        else if (name == "t8op_waittill") { code = op::WaitTill; returns = true; }
        else if (name == "t8op_waittillmatch") { code = op::WaitTillMatch; returns = true; minimum = 2; }
        else if (name == "endoncallback") { code = op::EndOnCallback; minimum = 2; }
        else if (name == "waittilltimeout") { code = op::WaittillTimeout; returns = true; minimum = 2; }
        else if (name == "waitframe") { code = op::WaitFrame; needs_object = false; counted = false; }
        else if (name == "profilestart") { code = op::ProfileStart; needs_object = false; counted = false; minimum = 0; }
        else if (name == "profilestop") { code = op::ProfileStop; needs_object = false; counted = false; minimum = 0; }
        else return false;

        auto const shown = name.compare(0, 5, "t8op_") == 0 ? name.substr(5) : name;

        if (needs_object != (obj != nullptr))
            fail(node, "'" + shown + (needs_object ? "' needs an object in front of it" : "' cannot have an object in front of it"));

        if (args.size() < minimum || args.size() > 255 || (code == op::WaitFrame && args.size() != 1))
            fail(node, "wrong number of arguments for '" + shown + "'");

        if (!is_stmt && !returns)
            fail(node, "'" + shown + "' does not return a value");

        if (code == op::Notify)
            emit(op::PreScriptCall);

        reversed(args);
        if (obj) value(*obj);
        emit(code);

        if (counted)
            out_.write<std::uint8_t>(static_cast<std::uint8_t>(args.size()));

        if (is_stmt && returns)
            emit(op::DecTop);

        return true;
    }

    void call(ast::call const& target, ast::expr const* obj, bool is_stmt)
    {
        if (target == ast::kind::expr_pointer)
        {
            auto const& node = *target.as_pointer;
            auto const& args = node.args->list;

            if (args.size() > 255) fail(node, "too many arguments");
            auto const thread = node.mode == ast::call::mode::thread;

            emit(op::PreScriptCall);
            reversed(args);
            if (obj) value(*obj);
            value(node.func);
            emit_u8(obj ? (thread ? op::ScriptMethodThreadCallPointer : op::ScriptMethodCallPointer)
                        : (thread ? op::ScriptThreadCallPointer : op::ScriptFunctionCallPointer),
                static_cast<std::uint8_t>(args.size()));
        }
        else if (target == ast::kind::expr_function)
        {
            auto const& node = *target.as_function;
            auto const& args = node.args->list;
            auto name = std::string{ node.name->value };
            auto const& path = node.path->value;
            auto const thread = node.mode == ast::call::mode::thread;

            if (path.empty() && !thread && vm_call(node, name, args, obj, is_stmt))
                return;

            // Names the pre-pass renamed to get them past the parser.
            if (name.compare(0, 5, "t8op_") == 0)
                name = name.substr(5);

            auto const space = name_space_of(node, path);
            auto const local = locals_functions_.find({ hash32(name), space });

            if (args.size() > 255) fail(node, "too many arguments");

            if (local != locals_functions_.end() && !local->second.variadic && args.size() > local->second.params)
                fail(node, "too many arguments for '" + name + "'");

            auto code = obj ? op::ScriptMethodCall : op::ScriptFunctionCall;
            std::uint8_t flags = obj ? import_method : import_function;

            if (thread)
            {
                code = obj ? op::ScriptMethodThreadCall : op::ScriptThreadCall;
                flags = obj ? import_method_thread : import_thread;
            }

            if (path.empty())
                flags |= import_get_call;

            auto const dev = is_stmt && !thread && local == locals_functions_.end()
                && (path.empty() || path == "sys") && is_dev_builtin(name);
            auto const skip = dev ? new_label() : -1;

            if (dev)
            {
                flags |= import_developer;
                jump(op::DevblockBegin, skip);
            }

            emit(op::PreScriptCall);
            reversed(args);
            if (obj) value(*obj);
            script_call(code, name, space, args.size(), flags);

            if (dev)
            {
                emit(op::DecTop);
                place(skip);
                return;
            }
        }
        else
            throw std::runtime_error("[ERROR]:compiler:" + file_ + ": unknown function call expression");

        if (is_stmt)
            emit(op::DecTop);
    }

    auto constant_number(ast::expr const& expr, float& out) const -> bool
    {
        if (expr == ast::kind::expr_integer)
            out = static_cast<float>(std::strtoll(expr.as_integer->value.c_str(), nullptr, 10));
        else if (expr == ast::kind::expr_float)
            out = std::strtof(expr.as_float->value.c_str(), nullptr);
        else if (expr == ast::kind::expr_negate && constant_number(expr.as_negate->rvalue, out))
            out = -out;
        else if (expr == ast::kind::expr_paren)
            return constant_number(expr.as_paren->child, out);
        else
            return false;

        return true;
    }

    // Constant vectors are one instruction: a flag byte when every component is
    // 0, 1 or -1, otherwise three floats.
    void vector_value(ast::expr_vector const& node)
    {
        float v[3];

        if (!constant_number(node.x, v[0]) || !constant_number(node.y, v[1]) || !constant_number(node.z, v[2]))
        {
            value(node.z);
            value(node.y);
            value(node.x);
            emit(op::Vector);
            return;
        }

        std::uint8_t flags = 0;
        auto unit = true;

        for (int i = 0; i < 3; i++)
        {
            auto const shift = 4 - 2 * i;

            if (v[i] == 1.0f) flags |= static_cast<std::uint8_t>(2 << shift);
            else if (v[i] == -1.0f) flags |= static_cast<std::uint8_t>(1 << shift);
            else if (v[i] != 0.0f) unit = false;
        }

        if (unit)
        {
            emit_u8(op::VectorConstant, flags);
            return;
        }

        emit(op::GetVector);

        for (auto const component : v)
        {
            std::uint32_t bits;
            std::memcpy(&bits, &component, 4);
            out_.write<std::uint32_t>(bits);
        }
    }

    template <typename Node>
    void integer_value(Node const& node, long long v)
    {
        if (v == 0)
            emit(op::GetZero);
        else if (v > 0 && v <= 0xFF)
            emit_u8(op::GetByte, static_cast<std::uint8_t>(v));
        else if (v < 0 && v >= -0xFF)
            emit_u8(op::GetNegByte, static_cast<std::uint8_t>(-v));
        else if (v > 0 && v <= 0xFFFF)
            emit_u16(op::GetUnsignedShort, static_cast<std::uint16_t>(v));
        else if (v < 0 && v >= -0xFFFF)
            emit_u16(op::GetNegUnsignedShort, static_cast<std::uint16_t>(-v));
        else if (v > 0 && v <= 0xFFFFFFFFLL)
            emit_u32(op::GetUnsignedInteger, static_cast<std::uint32_t>(v));
        else if (v < 0 && v >= -0xFFFFFFFFLL)
            emit_u32(op::GetNegUnsignedInteger, static_cast<std::uint32_t>(-v));
        else
            emit_u64(op::GetLongInteger, static_cast<std::uint64_t>(v));
    }

    void float_value(float v)
    {
        std::uint32_t bits;
        std::memcpy(&bits, &v, 4);
        emit_u32(op::GetFloat, bits);
    }

    static auto binary_op(ast::kind kind) -> op
    {
        switch (kind)
        {
            case ast::kind::expr_equality: return op::Equal;
            case ast::kind::expr_inequality: return op::NotEqual;
            case ast::kind::expr_less: return op::LessThan;
            case ast::kind::expr_greater: return op::GreaterThan;
            case ast::kind::expr_less_equal: return op::LessThanOrEqualTo;
            case ast::kind::expr_greater_equal: return op::GreaterThanOrEqualTo;
            case ast::kind::expr_bitwise_or: return op::BitOr;
            case ast::kind::expr_bitwise_and: return op::BitAnd;
            case ast::kind::expr_bitwise_exor: return op::BitXor;
            case ast::kind::expr_shift_left: return op::ShiftLeft;
            case ast::kind::expr_shift_right: return op::ShiftRight;
            case ast::kind::expr_add: return op::Plus;
            case ast::kind::expr_sub: return op::Minus;
            case ast::kind::expr_mul: return op::Multiply;
            case ast::kind::expr_div: return op::Divide;
            default: return op::Modulus;
        }
    }

    void value(ast::expr const& expr)
    {
        switch (expr.kind())
        {
            case ast::kind::expr_paren: value(expr.as_paren->child); break;
            case ast::kind::expr_ternary:
            {
                auto const& node = *expr.as_ternary;
                auto const other = new_label();
                auto const end = new_label();
                branch(node.test, false, other);
                value(node.true_expr);
                jump(op::Jump, end);
                place(other);
                value(node.false_expr);
                place(end);
                break;
            }
            case ast::kind::expr_and:
            case ast::kind::expr_or:
            {
                auto const end = new_label();
                auto const is_and = expr == ast::kind::expr_and;
                value(is_and ? expr.as_and->lvalue : expr.as_or->lvalue);
                jump(is_and ? op::JumpOnFalseExpr : op::JumpOnTrueExpr, end);
                value(is_and ? expr.as_and->rvalue : expr.as_or->rvalue);
                place(end);
                break;
            }
            case ast::kind::expr_equality:
            case ast::kind::expr_inequality:
            case ast::kind::expr_less:
            case ast::kind::expr_greater:
            case ast::kind::expr_less_equal:
            case ast::kind::expr_greater_equal:
            case ast::kind::expr_bitwise_or:
            case ast::kind::expr_bitwise_and:
            case ast::kind::expr_bitwise_exor:
            case ast::kind::expr_shift_left:
            case ast::kind::expr_shift_right:
            case ast::kind::expr_add:
            case ast::kind::expr_sub:
            case ast::kind::expr_mul:
            case ast::kind::expr_div:
            case ast::kind::expr_mod:
                value(expr.as_binary->lvalue);
                value(expr.as_binary->rvalue);
                emit(binary_op(expr.kind()));
                break;
            case ast::kind::expr_complement:
                value(expr.as_complement->rvalue);
                emit(op::BoolComplement);
                break;
            case ast::kind::expr_negate:
            {
                auto const& rvalue = expr.as_negate->rvalue;

                if (rvalue == ast::kind::expr_integer)
                    integer_value(expr, -std::strtoll(rvalue.as_integer->value.c_str(), nullptr, 10));
                else if (rvalue == ast::kind::expr_float)
                    float_value(-std::strtof(rvalue.as_float->value.c_str(), nullptr));
                else
                {
                    emit(op::GetZero);
                    value(rvalue);
                    emit(op::Minus);
                }
                break;
            }
            case ast::kind::expr_not:
                value(expr.as_not->rvalue);
                emit(op::BoolNot);
                break;
            case ast::kind::expr_call: call(expr.as_call->call, nullptr, false); break;
            case ast::kind::expr_method: call(expr.as_method->call, &expr.as_method->obj, false); break;
            case ast::kind::expr_isdefined:
                value(expr.as_isdefined->arg);
                emit(op::IsDefined);
                break;
            case ast::kind::expr_vectorscale:
                value(expr.as_vectorscale->arg2);
                value(expr.as_vectorscale->arg1);
                emit(op::VectorScale);
                break;

            case ast::kind::expr_reference:
            {
                auto const& node = *expr.as_reference;
                auto const& path = node.path->value;
                auto const space = name_space_of(node, path);

                emit(op::GetResolveFunction);
                auto const position = out_.pos() - 2;
                out_.write<std::uint64_t>(0);
                import_ref(position, node.name->value, space, 0,
                    static_cast<std::uint8_t>(import_reference | (path.empty() ? import_get_call : 0)));
                break;
            }
            case ast::kind::expr_array:
                value(expr.as_array->key);
                value(expr.as_array->obj);
                emit(op::EvalArray);
                break;
            case ast::kind::expr_field:
                value(expr.as_field->obj);
                emit_u32(op::CastAndEvalFieldVariable, hash32(expr.as_field->field->value));
                break;
            case ast::kind::expr_size:
                value(expr.as_size->obj);
                emit(op::SizeOf);
                break;
            case ast::kind::expr_empty_array: emit(op::CreateArray); break;
            case ast::kind::expr_undefined: emit(op::GetUndefined); break;
            case ast::kind::expr_game: global_op(op::GetGlobal, "game"); break;
            case ast::kind::expr_self: emit(op::GetSelf); break;
            case ast::kind::expr_anim: global_op(op::GetGlobal, "anim"); break;
            case ast::kind::expr_level: global_op(op::GetGlobal, "level"); break;
            case ast::kind::expr_animation:
            case ast::kind::expr_animtree:
                fail(expr, "animations are not supported");
            case ast::kind::expr_identifier:
            {
                auto const found = constants_.find(expr.as_identifier->value);
                auto const global = global_of(expr);

                if (found != constants_.end())
                    value(*found->second);
                else if (!global.empty())
                    global_op(op::GetGlobal, global);
                else
                    emit_u8(op::EvalLocalVariableCached, local_index(*expr.as_identifier));
                break;
            }
            case ast::kind::expr_istring: string_op(expr.as_istring->value); break;
            case ast::kind::expr_string: string_op(expr.as_string->value); break;
            case ast::kind::expr_vector: vector_value(*expr.as_vector); break;
            case ast::kind::expr_hash:
                emit_u64(op::GetHash, std::strtoull(expr.as_hash->value.c_str(), nullptr, 16));
                break;
            case ast::kind::expr_float: float_value(std::strtof(expr.as_float->value.c_str(), nullptr)); break;
            case ast::kind::expr_integer:
                integer_value(expr, std::strtoll(expr.as_integer->value.c_str(), nullptr, 10));
                break;
            case ast::kind::expr_false: emit(op::GetZero); break;
            case ast::kind::expr_true: emit_u8(op::GetByte, 1); break;
            default:
                fail(expr, "expression not supported for Black Ops 4");
        }
    }

    // ---- functions --------------------------------------------------------

public:
    void function(ast::decl_thread const& thread, func_info const& info)
    {
        info_ = &info;
        locals_.clear();
        constants_.clear();
        labels_.clear();
        jumps_.clear();
        loops_.clear();
        foreach_temps_.clear();
        switch_temps_.clear();
        temps_ = 0;

        auto const& params = thread.params->list;

        for (auto const& entry : params)
        {
            auto const& name = entry == ast::kind::expr_assign_equal ? entry.as_assign_equal->lvalue : entry;

            if (name != ast::kind::expr_identifier)
                fail(entry, "invalid parameter");

            if (local_index(name.as_identifier->value) >= 0)
                fail(entry, "duplicated parameter '" + name.as_identifier->value + "'");

            declare(name.as_identifier->value);
        }

        collect_list(*thread.stmt);

        if (locals_.size() > 255)
            fail(thread, "too many local variables");

        // The VM takes the arguments off the stack as it creates the variables.
        if (locals_.empty())
            emit(op::CheckClearParams);
        else
        {
            emit_u8(op::SafeCreateLocalVariables, static_cast<std::uint8_t>(locals_.size()));

            for (std::size_t i = 0; i < locals_.size(); i++)
            {
                std::uint8_t flags = 0;

                if (i < params.size() && info.by_ref.count(locals_[i]))
                    flags |= local_by_ref;

                if (info.variadic && i + 1 == params.size())
                    flags |= local_vararg;

                out_.write<std::uint32_t>(hash32(locals_[i]));
                out_.write<std::uint8_t>(flags);
            }
        }

        // Default values.
        for (auto const& entry : params)
        {
            if (entry != ast::kind::expr_assign_equal)
                continue;

            auto const& name = entry.as_assign_equal->lvalue.as_identifier->value;
            auto const skip = new_label();
            variable(op::EvalLocalVariableDefined, name);
            jump(op::JumpOnTrue, skip);
            value(entry.as_assign_equal->rvalue);
            set_local(name);
            place(skip);
        }

        statement_list(*thread.stmt);
        emit(op::End);

        for (auto const& [position, label] : jumps_)
        {
            auto const delta = labels_[label] - static_cast<int>(position + 2);

            if (delta < -0x8000 || delta > 0x7FFF)
                fail(thread, "function is too large for a jump");

            out_.patch<std::uint16_t>(position, static_cast<std::uint16_t>(delta));
        }
    }
};

auto compiler::run(std::string const& name, ast::program const& program) -> std::vector<std::uint8_t>
{
    std::vector<ast::decl_thread const*> threads;

    for (auto const& decl : program.declarations)
    {
        if (decl == ast::kind::decl_thread)
            threads.push_back(decl.as_thread.get());
        else if (decl == ast::kind::decl_usingtree)
            fail(*decl.as_usingtree, "animation trees are not supported");
        else
            fail(decl, "unknown declaration");
    }

    if (threads.size() != pre_.functions.size())
        throw std::runtime_error("[ERROR]:compiler:" + file_ + ": could not match the functions to their declarations");

    if (threads.size() > 0xFFFF)
        throw std::runtime_error("[ERROR]:compiler:" + file_ + ": too many functions");

    for (std::size_t i = 0; i < threads.size(); i++)
    {
        auto const& info = pre_.functions[i];

        if (threads[i]->name->value != info.name)
            fail(*threads[i], "could not match the function to its declaration");

        // Unlike Black Ops 3, the count includes the variadic parameter.
        auto const count = threads[i]->params->list.size();

        if (count > 255)
            fail(*threads[i], "too many parameters");

        if (!locals_functions_.emplace(std::pair{ hash32(info.name), hash32(info.name_space) },
                signature{ count, info.variadic }).second)
            fail(*threads[i], "function '" + info.name + "' is already defined in namespace '" + info.name_space + "'");
    }

    out_.zero(header_size);

    // Includes are the hashes of the script paths, with their extension.
    auto const extension = name.size() >= 4 && name.compare(name.size() - 4, 4, ".csc") == 0 ? ".csc" : ".gsc";
    std::vector<std::uint64_t> includes;

    for (auto const& include : program.includes)
    {
        auto path = include->path->value;

        if (include->alias)
            fail(*include, "'#using ... as' is not supported; calls are by namespace");

        if (path.size() < 4 || (path.compare(path.size() - 4, 4, ".gsc") && path.compare(path.size() - 4, 4, ".csc")))
        {
            if (path.compare(0, 7, "script_"))
                path += extension;
        }

        auto const hash = hash_path(path);

        if (std::find(includes.begin(), includes.end(), hash) != includes.end())
            fail(*include, "duplicated include file '" + path + "'.");

        includes.push_back(hash);
    }

    if (includes.size() > 0xFFFF)
        throw std::runtime_error("[ERROR]:compiler:" + file_ + ": too many includes");

    auto const include_table = out_.pos();

    for (auto const hash : includes)
        out_.write<std::uint64_t>(hash);

    auto const export_table = out_.pos();
    out_.zero(threads.size() * export_size);

    // Autoexec functions first, in source order; the rest by name.
    std::vector<std::size_t> order(threads.size());

    for (std::size_t i = 0; i < order.size(); i++)
        order[i] = i;

    std::stable_sort(order.begin(), order.end(), [this](std::size_t a, std::size_t b) {
        auto const& left = pre_.functions[a];
        auto const& right = pre_.functions[b];

        if (left.autoexec != right.autoexec)
            return left.autoexec;

        return !left.autoexec && hash32(left.name) < hash32(right.name);
    });

    auto const code_start = out_.pos();

    for (std::size_t slot = 0; slot < order.size(); slot++)
    {
        auto const i = order[slot];
        auto const& info = pre_.functions[i];

        out_.align(8);
        out_.zero(8);

        auto const start = out_.pos();
        function(*threads[i], info);

        std::uint8_t flags = 0;
        if (info.autoexec) flags |= export_autoexec;
        if (info.is_private) flags |= export_private;
        if (info.variadic) flags |= export_variadic;

        auto const entry = export_table + slot * export_size;
        out_.patch<std::uint32_t>(entry, crc32(out_.data.data() + start, out_.pos() - start));
        out_.patch<std::uint32_t>(entry + 4, start);
        out_.patch<std::uint32_t>(entry + 8, hash32(info.name));
        out_.patch<std::uint32_t>(entry + 12, hash32(info.name_space));
        out_.patch<std::uint8_t>(entry + 20,
            static_cast<std::uint8_t>(locals_functions_.at({ hash32(info.name), hash32(info.name_space) }).params));
        out_.patch<std::uint8_t>(entry + 21, flags);
    }

    auto const code_size = out_.pos() - code_start;

    // Strings, then the table of the places that use each one.
    std::vector<std::uint32_t> offsets;

    for (auto const& [text, refs] : strings_)
    {
        offsets.push_back(out_.pos());
        out_.string(text);
    }

    out_.align(4);
    auto const string_table = out_.pos();
    std::size_t string_count = 0, string_index = 0;

    for (auto const& [text, refs] : strings_)
    {
        for (std::size_t first = 0; first < refs.size(); first += 255)
        {
            auto const n = std::min<std::size_t>(refs.size() - first, 255);
            out_.write<std::uint32_t>(offsets[string_index]);
            out_.write<std::uint8_t>(static_cast<std::uint8_t>(n));
            out_.write<std::uint8_t>(0); // type
            out_.write<std::uint16_t>(0);
            for (std::size_t i = 0; i < n; i++)
                out_.write<std::uint32_t>(refs[first + i]);
            string_count++;
        }

        string_index++;
    }

    auto const global_table = out_.pos();
    std::size_t global_count = 0;

    for (auto const& [global, refs] : globals_)
    {
        for (std::size_t first = 0; first < refs.size(); first += 255)
        {
            auto const n = std::min<std::size_t>(refs.size() - first, 255);
            out_.write<std::uint32_t>(hash32(global));
            out_.write<std::uint32_t>(static_cast<std::uint32_t>(n));
            for (std::size_t i = 0; i < n; i++)
                out_.write<std::uint32_t>(refs[first + i]);
            global_count++;
        }
    }

    auto const import_table = out_.pos();
    std::size_t import_count = 0;

    for (auto const& [key, refs] : imports_)
    {
        auto const& [func, space, params, flags] = key;

        for (std::size_t first = 0; first < refs.size(); first += 0xFFFF)
        {
            auto const n = std::min<std::size_t>(refs.size() - first, 0xFFFF);
            out_.write<std::uint32_t>(func);
            out_.write<std::uint32_t>(space);
            out_.write<std::uint16_t>(static_cast<std::uint16_t>(n));
            out_.write<std::uint8_t>(params);
            out_.write<std::uint8_t>(flags);
            for (std::size_t i = 0; i < n; i++)
                out_.write<std::uint32_t>(refs[first + i]);
            import_count++;
        }
    }

    if (string_count > 0xFFFF || import_count > 0x7FFF || global_count > 0xFFFF)
        throw std::runtime_error("[ERROR]:compiler:" + file_ + ": too many strings or imports");

    auto const end = out_.pos();

    out_.patch<std::uint64_t>(0x00, magic);
    out_.patch<std::uint32_t>(0x08, default_checksum);
    out_.patch<std::uint64_t>(0x10, hash_path(name));
    out_.patch<std::uint32_t>(0x18, include_table);
    out_.patch<std::uint16_t>(0x1C, static_cast<std::uint16_t>(string_count));
    out_.patch<std::uint16_t>(0x1E, static_cast<std::uint16_t>(threads.size()));
    out_.patch<std::uint32_t>(0x20, code_start);
    out_.patch<std::uint32_t>(0x24, string_table);
    out_.patch<std::uint16_t>(0x28, static_cast<std::uint16_t>(import_count));
    out_.patch<std::uint32_t>(0x2C, end);          // dev block strings
    out_.patch<std::uint32_t>(0x30, export_table);
    out_.patch<std::uint32_t>(0x38, import_table);
    out_.patch<std::uint16_t>(0x3C, static_cast<std::uint16_t>(global_count));
    out_.patch<std::uint32_t>(0x44, global_table);
    out_.patch<std::uint32_t>(0x48, end);          // script size
    out_.patch<std::uint32_t>(0x54, code_size);
    out_.patch<std::uint16_t>(0x58, static_cast<std::uint16_t>(includes.size()));

    return std::move(out_.data);
}

// scripts/zm/_foo.gsc -> _foo
auto default_namespace(std::string const& name) -> std::string
{
    auto const slash = name.find_last_of("/\\");
    auto base = slash == std::string::npos ? name : name.substr(slash + 1);
    auto const dot = base.find('.');

    return dot == std::string::npos ? base : base.substr(0, dot);
}

} // namespace

auto compile(std::string const& name, std::uint8_t const* data, std::size_t size) -> std::vector<std::uint8_t>
{
    auto const pre = t7::prepass(name, reinterpret_cast<char const*>(data), size, default_namespace(name), t7::dialect::t8);

    // The parser keeps a pointer to the file name in every node.
    ast::program::ptr program(nullptr);
    xsk::arc::t6::lexer lexer(xsk::arc::build::prod, name, pre.source.data(), pre.source.size());
    xsk::arc::t6::parser parser(lexer, program);

    if (parser.parse() || program == nullptr)
        throw std::runtime_error("[ERROR]:compiler:" + name + ": could not parse the file");

    return compiler{ name, pre }.run(name, *program);
}

} // namespace xsk::arc::t8
