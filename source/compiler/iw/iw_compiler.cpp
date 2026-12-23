// Compiler back end for the Infinity Ward script VM (Ghosts, Modern Warfare Remastered; PS4).
//
// Code generation and local variable tracking follow xensik gsc-tool (GPL-3): gsc/compiler.cpp,
// gsc/assembler.cpp and gsc/common/scope.cpp, rewritten to work from the T6 syntax tree and to emit in one pass.

#include "stdinc.hpp"
#include "t6/t6.hpp"
#include "t6/parser.hpp"
#include "t6/lexer.hpp"

#include "iw/iw_compiler.hpp"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <optional>

#define IW_OPCODES(X) \
    X(End) X(Return) X(voidCodepos) X(notify) X(endon) X(wait) X(waittill) X(waittillmatch) X(waittillmatch2) \
    X(waittillFrameEnd) X(clearparams) X(checkclearparams) X(GetUndefined) X(GetZero) X(GetByte) X(GetNegByte) \
    X(GetUnsignedShort) X(GetNegUnsignedShort) X(GetInteger) X(GetFloat) X(GetVector) X(GetString) X(GetIString) \
    X(GetSelf) X(GetLevel) X(GetGame) X(GetAnim) X(GetSelfObject) X(GetLevelObject) X(GetAnimObject) X(GetGameRef) \
    X(EmptyArray) X(AddArray) X(EvalArray) X(EvalArrayRef) X(ClearArray) X(size) X(vector) \
    X(CreateLocalVariable) X(RemoveLocalVariables) X(SafeCreateVariableFieldCached) X(SafeSetVariableFieldCached0) \
    X(SafeSetVariableFieldCached) X(SafeSetWaittillVariableFieldCached) \
    X(EvalLocalVariableCached0) X(EvalLocalVariableCached1) X(EvalLocalVariableCached2) X(EvalLocalVariableCached3) \
    X(EvalLocalVariableCached4) X(EvalLocalVariableCached5) X(EvalLocalVariableCached) \
    X(EvalLocalVariableObjectCached) X(EvalLocalArrayCached) X(EvalNewLocalArrayRefCached0) \
    X(EvalLocalArrayRefCached0) X(EvalLocalArrayRefCached) X(EvalLocalVariableRefCached0) X(EvalLocalVariableRefCached) \
    X(SetNewLocalVariableFieldCached0) X(SetLocalVariableFieldCached0) X(SetLocalVariableFieldCached) \
    X(ClearLocalVariableFieldCached0) X(ClearLocalVariableFieldCached) X(SetVariableField) \
    X(EvalFieldVariable) X(EvalFieldVariableRef) X(ClearFieldVariable) X(CastFieldObject) \
    X(EvalSelfFieldVariable) X(EvalSelfFieldVariableRef) X(SetSelfFieldVariableField) \
    X(EvalLevelFieldVariable) X(EvalLevelFieldVariableRef) X(SetLevelFieldVariableField) \
    X(EvalAnimFieldVariable) X(EvalAnimFieldVariableRef) X(SetAnimFieldVariableField) \
    X(plus) X(minus) X(multiply) X(divide) X(mod) X(shift_left) X(shift_right) X(bit_or) X(bit_and) X(bit_ex_or) \
    X(equality) X(inequality) X(less) X(greater) X(less_equal) X(greater_equal) X(inc) X(dec) \
    X(BoolNot) X(BoolComplement) X(CastBool) X(JumpOnFalse) X(JumpOnTrue) X(JumpOnFalseExpr) X(JumpOnTrueExpr) \
    X(jump) X(jumpback) X(switch) X(endswitch) X(DecTop) X(PreScriptCall) \
    X(CallBuiltin0) X(CallBuiltin1) X(CallBuiltin2) X(CallBuiltin3) X(CallBuiltin4) X(CallBuiltin5) X(CallBuiltin) \
    X(CallBuiltinMethod0) X(CallBuiltinMethod1) X(CallBuiltinMethod2) X(CallBuiltinMethod3) X(CallBuiltinMethod4) \
    X(CallBuiltinMethod5) X(CallBuiltinMethod) X(GetBuiltinFunction) X(GetBuiltinMethod) \
    X(ScriptLocalFunctionCall) X(ScriptLocalFunctionCall2) X(ScriptLocalMethodCall) X(ScriptLocalThreadCall) \
    X(ScriptLocalMethodThreadCall) X(GetLocalFunction) \
    X(ScriptFarFunctionCall) X(ScriptFarFunctionCall2) X(ScriptFarMethodCall) X(ScriptFarThreadCall) \
    X(ScriptFarMethodThreadCall) X(GetFarFunction) \
    X(ScriptFunctionCallPointer) X(ScriptMethodCallPointer) X(ScriptThreadCallPointer) X(ScriptMethodThreadCallPointer)

namespace xsk::arc::iw
{
namespace
{

namespace ast = xsk::arc::ast;
using std::uint8_t;
using std::uint16_t;
using std::uint32_t;

enum class op : uint8_t
{
#define IW_ENUM(n) n##_,
    IW_OPCODES(IW_ENUM)
#undef IW_ENUM
};

auto find_id(name_id const* table, std::size_t count, std::string const& name) -> name_id const*
{
    auto const end = table + count;
    auto const it = std::lower_bound(table, end, name,
        [](name_id const& entry, std::string const& key) { return std::strcmp(entry.name, key.c_str()) < 0; });

    return (it != end && name == it->name) ? it : nullptr;
}

// ---- local variable scopes -----------------------------------------------

enum abort_type { abort_none, abort_continue, abort_break, abort_return };

struct variable
{
    std::string name;
    uint8_t create;
    bool init;
};

struct scope
{
    abort_type abort = abort_none;
    int loc_break = -1;
    int loc_cont = -1;
    uint32_t create_count = 0;
    uint32_t public_count = 0;
    std::vector<variable> vars;

    auto find(std::size_t start, std::string const& name) const -> int
    {
        for (auto i = start; i < vars.size(); i++)
            if (vars[i].name == name) return static_cast<int>(i);

        return -1;
    }

    void transfer(scope& child) const
    {
        child.abort = abort_none;
        child.loc_break = loc_break;
        child.loc_cont = loc_cont;

        for (std::size_t i = 0; i < child.public_count || i < create_count; i++)
        {
            auto const pos = child.find(i, vars[i].name);

            if (pos < 0)
            {
                child.public_count++;
                child.vars.insert(child.vars.begin() + i, vars[i]);
            }
            else
            {
                if (pos > static_cast<int>(i))
                    std::rotate(child.vars.rend() - pos - 1, child.vars.rend() - pos, child.vars.rend() - i);
                else
                    std::rotate(child.vars.begin() + pos, child.vars.begin() + pos + 1, child.vars.begin() + i + 1);

                child.vars[i].init = vars[i].init;

                if (child.public_count <= i)
                    child.public_count++;
            }
        }

        child.create_count = create_count;
    }

    void copy(scope& child) const
    {
        child.vars = vars;
        child.create_count = create_count;
        child.public_count = 0;
    }

    void append(std::vector<scope*> const& childs)
    {
        if (childs.empty()) return;

        for (std::size_t i = 0; i < childs[0]->vars.size(); i++)
        {
            auto const& var = childs[0]->vars[i];

            if (find(0, var.name) >= 0) continue;

            auto everywhere = true;

            for (std::size_t j = 1; j < childs.size(); j++)
                if (childs[j]->find(0, var.name) < 0) everywhere = false;

            if (everywhere) vars.push_back(var);
        }
    }

    void merge(std::vector<scope*> const& childs) const
    {
        for (auto* child : childs)
        {
            child->public_count = static_cast<uint32_t>(vars.size());

            for (std::size_t j = 0; j < vars.size(); j++)
            {
                auto const pos = child->find(j, vars[j].name);

                if (pos < 0)
                    child->vars.insert(child->vars.begin() + j, vars[j]);
                else if (pos > static_cast<int>(j))
                    std::rotate(child->vars.rend() - pos - 1, child->vars.rend() - pos, child->vars.rend() - j);
            }
        }
    }

    void init(scope const& child)
    {
        create_count = child.create_count;

        for (uint32_t i = 0; i < create_count; i++)
            vars[i].init = true;
    }

    void init(std::vector<scope*> const& childs)
    {
        if (childs.empty()) return;

        auto count = childs[0]->public_count;

        for (auto const* child : childs)
            count = std::min(child->public_count, count);

        create_count = count;

        for (uint32_t i = 0; i < count; i++)
        {
            if (vars[i].init) continue;

            auto all = true;

            for (auto const* child : childs)
                if (!child->vars[i].init) all = false;

            if (all) vars[i].init = true;
        }
    }
};

// A switch arrives from the parser as one flat list; this is one label with the statements under it.
struct case_group
{
    ast::expr const* label = nullptr; // null for default
    std::vector<ast::stmt const*> body;
    scope* scp = nullptr;
};

// ---- compiler --------------------------------------------------------------

class compiler
{
    game const& game_;
    std::string const& file_;

    std::vector<uint8_t> code_;
    std::vector<uint8_t> stack_;

    std::map<std::string, ast::decl_thread const*> locals_;
    std::map<std::string, uint32_t> offsets_;                     // function -> bytecode position
    std::vector<std::pair<uint32_t, std::string>> local_refs_;    // instruction position -> function

    // Per function.
    std::unordered_map<std::string, ast::expr const*> constants_;
    std::map<void const*, std::unique_ptr<scope>> scopes_;
    std::map<ast::stmt_foreach const*, std::pair<std::string, std::string>> foreach_temps_;
    std::map<ast::stmt_switch const*, std::vector<case_group>> switches_;
    std::vector<std::string> frame_;
    std::vector<scope*> breaks_, continues_;
    bool can_break_ = false, can_continue_ = false;
    std::vector<int> labels_;                                     // label -> bytecode position
    struct jump_ref { uint32_t at; int label; op code; };
    std::vector<jump_ref> jumps_;
    int temps_ = 0;

public:
    compiler(game const& target, std::string const& file) : game_(target), file_(file) {}

    auto run(ast::program const& program) -> std::vector<uint8_t>;

private:
    template <typename Node>
    [[noreturn]] void fail(Node const& node, std::string const& what) const
    {
        // loc() is only non-const in the shared node types.
        throw comp_error(const_cast<Node&>(node).loc(), what);
    }

    // ---- bytes --------------------------------------------------------------

    static void put(std::vector<uint8_t>& out, std::uint64_t value, int bytes)
    {
        for (auto i = 0; i < bytes; i++)
            out.push_back(static_cast<uint8_t>(value >> (8 * i)));
    }

    static void patch(std::vector<uint8_t>& out, std::size_t at, std::uint64_t value, int bytes)
    {
        for (auto i = 0; i < bytes; i++)
            out[at + i] = static_cast<uint8_t>(value >> (8 * i));
    }

    void str(std::string const& s)
    {
        stack_.insert(stack_.end(), s.begin(), s.end());
        stack_.push_back(0);
    }

    auto here() const -> uint32_t { return static_cast<uint32_t>(code_.size()); }
    void emit(op code) { code_.push_back(game_.opcodes[static_cast<uint8_t>(code)]); }
    void emit_u8(op code, std::uint64_t v) { emit(code); put(code_, v, 1); }
    void emit_u16(op code, std::uint64_t v) { emit(code); put(code_, v, 2); }
    void emit_u32(op code, std::uint64_t v) { emit(code); put(code_, v, 4); }

    void emit_float(float value)
    {
        uint32_t bits;
        std::memcpy(&bits, &value, sizeof(bits));
        put(code_, bits, 4);
    }

    void emit_string(op code, std::string const& value)
    {
        emit_u32(code, 0);
        str(value);
    }

    auto token_id(std::string const& name) const -> uint32_t
    {
        if (name.rfind("_id_", 0) == 0)
            return static_cast<uint32_t>(std::strtoul(name.c_str() + 4, nullptr, 16));

        auto const* entry = find_id(game_.tokens, game_.token_count, name);

        return entry ? entry->id : 0;
    }

    void emit_field(op code, std::string const& name)
    {
        auto id = token_id(name);

        if (id == 0) id = 0xFFFFFFFF;

        emit_u16(code, id);

        if (id > game_.max_string_id)
        {
            put(stack_, 0, 2);
            str(name);
        }
    }

    // A file or function name in the stack: its id, or zero and the text.
    void stack_name(std::string const& name)
    {
        auto const id = token_id(name);
        put(stack_, id, 2);

        if (id == 0) str(name);
    }

    // A builtin without a known name is written _func_<id> or _meth_<id>.
    auto builtin(name_id const* table, std::size_t count, char const* prefix, std::string const& name) const
        -> std::optional<uint32_t>
    {
        if (name.rfind(prefix, 0) == 0)
            return static_cast<uint32_t>(std::strtoul(name.c_str() + std::strlen(prefix), nullptr, 16));

        if (auto const* entry = find_id(table, count, name)) return entry->id;

        return std::nullopt;
    }

    auto builtin_function(std::string const& name) const -> std::optional<uint32_t>
    {
        return builtin(game_.functions, game_.function_count, "_func_", name);
    }

    auto builtin_method(std::string const& name) const -> std::optional<uint32_t>
    {
        return builtin(game_.methods, game_.method_count, "_meth_", name);
    }

    // ---- labels -------------------------------------------------------------

    auto new_label() -> int
    {
        labels_.push_back(-1);
        return static_cast<int>(labels_.size() - 1);
    }

    void place(int label) { labels_[label] = static_cast<int>(here()); }

    auto here_label() -> int
    {
        auto const label = new_label();
        place(label);
        return label;
    }

    void jump(op code, int label)
    {
        jumps_.push_back({ here(), label, code });
        emit(code);
        put(code_, 0, (code == op::jump_ || code == op::switch_) ? 4 : 2);
    }

    void resolve_jumps()
    {
        for (auto const& ref : jumps_)
        {
            auto const target = static_cast<std::int64_t>(labels_[ref.label]);
            auto const at = static_cast<std::int64_t>(ref.at);

            if (ref.code == op::jump_)
                patch(code_, ref.at + 1, static_cast<std::uint64_t>(target - at - 5), 4);
            else if (ref.code == op::switch_)
                patch(code_, ref.at + 1, static_cast<std::uint64_t>(target - at - 4), 4);
            else
            {
                auto const offset = ref.code == op::jumpback_ ? at + 3 - target : target - at - 3;

                if (offset < -32768 || offset > 65535)
                    throw std::runtime_error("[ERROR]:compiler:" + file_ + ": a block is too long to jump over");

                patch(code_, ref.at + 1, static_cast<std::uint64_t>(offset), 2);
            }
        }
    }

    // A 24 bit offset to a place in this script, counted from `from`.
    void put_offset(std::int64_t offset) { put(code_, static_cast<std::uint64_t>((offset << 10) >> 8), 3); }

    // ---- variables ----------------------------------------------------------

    void variable_register(std::string const& name, scope& scp)
    {
        if (scp.find(0, name) >= 0) return;

        for (std::size_t i = 0; i < frame_.size(); i++)
        {
            if (frame_[i] == name)
            {
                scp.vars.push_back({ name, static_cast<uint8_t>(i), false });
                return;
            }
        }

        scp.vars.push_back({ name, static_cast<uint8_t>(frame_.size()), false });
        frame_.push_back(name);

        if (frame_.size() > 255)
            throw std::runtime_error("[ERROR]:compiler:" + file_ + ": too many local variables in one function");
    }

    auto lookup(ast::expr_identifier const& name, scope& scp) const -> std::size_t
    {
        auto const index = scp.find(0, name.value);

        if (index < 0) fail(name, "local variable '" + name.value + "' not found");

        return static_cast<std::size_t>(index);
    }

    void create(variable& var) { emit_u8(op::CreateLocalVariable_, var.create); var.init = true; }

    auto variable_initialize(ast::expr_identifier const& name, scope& scp) -> uint8_t
    {
        auto const i = lookup(name, scp);

        if (scp.vars[i].init) fail(name, "local variable '" + name.value + "' already initialized");

        for (std::size_t j = 0; j < i; j++)
            if (!scp.vars[j].init) create(scp.vars[j]);

        scp.vars[i].init = true;
        scp.create_count = static_cast<uint32_t>(i + 1);

        return scp.vars[i].create;
    }

    auto variable_create(ast::expr_identifier const& name, scope& scp) -> uint8_t
    {
        auto const i = lookup(name, scp);

        if (!scp.vars[i].init)
        {
            create(scp.vars[i]);
            scp.create_count++;
        }

        return static_cast<uint8_t>(scp.create_count - 1 - i);
    }

    // Index from the most recently created variable.
    auto variable_access(ast::expr_identifier const& name, scope& scp) const -> uint8_t
    {
        auto const i = lookup(name, scp);

        if (!scp.vars[i].init) fail(name, "local variable '" + name.value + "' not initialized");

        return static_cast<uint8_t>(scp.create_count - 1 - i);
    }

    void create_locals(scope& scp)
    {
        for (auto i = scp.create_count; i < scp.public_count; i++)
            create(scp.vars[i]);

        if (scp.create_count != scp.public_count)
            scp.create_count = scp.public_count;
    }

    void remove_locals(scope& scp)
    {
        if (scp.abort != abort_none) return;

        auto const count = static_cast<int>(scp.create_count) - static_cast<int>(scp.public_count);

        if (count > 0) emit_u8(op::RemoveLocalVariables_, static_cast<std::uint64_t>(count));
    }

    auto scope_of(void const* key) -> scope& { return *scopes_.at(key); }

    auto new_scope(void const* key) -> scope&
    {
        auto& slot = scopes_[key];
        slot = std::make_unique<scope>();
        return *slot;
    }

    // ---- first pass: which variables each block declares --------------------

    void process_lvalue(ast::expr const& exp, scope& scp)
    {
        if (exp == ast::kind::expr_identifier)
            variable_register(exp.as_identifier->value, scp);
        else if (exp == ast::kind::expr_array)
            process_lvalue(exp.as_array->obj, scp);
    }

    void process_assignment(ast::expr const& exp, scope& scp)
    {
        switch (exp.kind())
        {
            case ast::kind::expr_increment: process_lvalue(exp.as_increment->lvalue, scp); break;
            case ast::kind::expr_decrement: process_lvalue(exp.as_decrement->lvalue, scp); break;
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
                process_lvalue(exp.as_assign->lvalue, scp);
                break;
            default: break;
        }
    }

    void process_list(std::vector<ast::stmt const*> const& list, scope& scp)
    {
        for (auto const* entry : list)
            process(*entry, scp);
    }

    static auto group_cases(ast::stmt_switch const& node) -> std::vector<case_group>
    {
        std::vector<case_group> groups;

        for (auto const& entry : node.stmt->list)
        {
            if (entry == ast::kind::stmt_case || entry == ast::kind::stmt_default)
            {
                auto const is_case = entry == ast::kind::stmt_case;
                groups.push_back({});
                groups.back().label = is_case ? &entry.as_case->label : nullptr;
                auto const& body = is_case ? entry.as_case->stmt : entry.as_default->stmt;

                if (body)
                    for (auto const& s : body->list)
                        groups.back().body.push_back(&s);
            }
            else
            {
                if (groups.empty())
                    throw comp_error(const_cast<ast::stmt_switch&>(node).loc(), "missing case statement");

                groups.back().body.push_back(&entry);
            }
        }

        return groups;
    }

    void process_loop_exit(scope& scp, abort_type type, std::vector<scope*>& list)
    {
        if (scp.abort != abort_none) return;

        list.push_back(&scp);
        scp.abort = type;
    }

    void process(ast::stmt const& stmt, scope& scp)
    {
        switch (stmt.kind())
        {
            case ast::kind::stmt_list:
                for (auto const& entry : stmt.as_list->list)
                    process(entry, scp);
                break;
            case ast::kind::stmt_expr: process_assignment(stmt.as_expr->expr, scp); break;
            case ast::kind::stmt_assign: process_assignment(stmt.as_assign->expr, scp); break;
            case ast::kind::stmt_waittill:
                for (auto const& entry : stmt.as_waittill->args->list)
                {
                    if (entry != ast::kind::expr_identifier)
                        fail(entry, "illegal waittill param, must be a local variable");

                    variable_register(entry.as_identifier->value, scp);
                }
                break;
            case ast::kind::stmt_if:
            {
                auto const& node = *stmt.as_if;
                auto& then = new_scope(&node.stmt);
                scp.copy(then);
                process(node.stmt, then);
                scp.merge({ &then });
                break;
            }
            case ast::kind::stmt_ifelse:
            {
                auto const& node = *stmt.as_ifelse;
                std::vector<scope*> childs;
                auto abort = abort_return;
                auto& then = new_scope(&node.stmt_if);
                auto& other = new_scope(&node.stmt_else);

                scp.copy(then);
                process(node.stmt_if, then);

                if (then.abort <= abort_return)
                {
                    abort = then.abort;
                    if (abort == abort_none) childs.push_back(&then);
                }

                scp.copy(other);
                process(node.stmt_else, other);

                if (other.abort <= abort)
                {
                    abort = other.abort;
                    if (abort == abort_none) childs.push_back(&other);
                }

                if (scp.abort == abort_none) scp.abort = abort;

                scp.append(childs);
                scp.merge(childs);
                break;
            }
            case ast::kind::stmt_while: process_while(stmt.as_while->test, stmt.as_while->stmt, scp); break;
            case ast::kind::stmt_dowhile: process_while(stmt.as_dowhile->test, stmt.as_dowhile->stmt, scp); break;
            case ast::kind::stmt_for:
            {
                auto const& node = *stmt.as_for;
                auto const constant = always_true(node.test);
                auto& body = new_scope(&node.stmt);
                auto& iter = new_scope(&node.iter);

                process(node.init, scp);

                auto const old_breaks = breaks_;
                auto const old_continues = continues_;
                breaks_.clear();
                continues_.clear();

                scp.copy(body);
                scp.copy(iter);
                process(node.stmt, body);
                continues_.push_back(&body);

                for (auto* blk : continues_) scp.append({ blk });

                process(node.iter, iter);
                scp.append({ &iter });
                scp.merge({ &iter });

                if (constant) scp.append(breaks_);

                scp.merge({ &body });
                breaks_ = old_breaks;
                continues_ = old_continues;
                break;
            }
            case ast::kind::stmt_foreach:
            {
                auto const& node = *stmt.as_foreach;
                auto const n = std::to_string(++temps_);
                auto const array = "$a" + n;
                auto key = "$k" + n;

                if (node.use_key)
                {
                    if (node.key_expr != ast::kind::expr_identifier)
                        fail(node, "foreach key must be a local variable");

                    key = node.key_expr.as_identifier->value;
                }

                if (node.value_expr != ast::kind::expr_identifier)
                    fail(node, "foreach value must be a local variable");

                foreach_temps_[&node] = { array, key };

                auto& body = new_scope(&node.stmt);
                auto& iter = new_scope(&node.key_expr);

                variable_register(array, scp);

                auto const old_breaks = breaks_;
                auto const old_continues = continues_;
                breaks_.clear();
                continues_.clear();

                scp.copy(body);
                scp.copy(iter);
                variable_register(node.value_expr.as_identifier->value, body);
                process(node.stmt, body);
                continues_.push_back(&body);

                for (auto* blk : continues_) scp.append({ blk });

                variable_register(key, iter);
                scp.append({ &iter });
                scp.merge({ &iter });
                scp.merge({ &body });
                breaks_ = old_breaks;
                continues_ = old_continues;
                break;
            }
            case ast::kind::stmt_switch: process_switch(*stmt.as_switch, scp); break;
            case ast::kind::stmt_break: process_loop_exit(scp, abort_break, breaks_); break;
            case ast::kind::stmt_continue: process_loop_exit(scp, abort_continue, continues_); break;
            case ast::kind::stmt_return:
                if (scp.abort == abort_none) scp.abort = abort_return;
                break;
            default: break;
        }
    }

    void process_while(ast::expr const& test, ast::stmt const& stmt, scope& scp)
    {
        auto const constant = always_true(test);
        auto const old_breaks = breaks_;
        auto const old_continues = continues_;
        breaks_.clear();
        continues_.clear();

        auto& body = new_scope(&stmt);
        scp.copy(body);
        process(stmt, body);
        continues_.push_back(&body);

        for (auto* blk : continues_) scp.append({ blk });

        if (constant) scp.append(breaks_);

        scp.merge({ &body });
        breaks_ = old_breaks;
        continues_ = old_continues;
    }

    void process_switch(ast::stmt_switch const& node, scope& scp)
    {
        auto& groups = switches_[&node] = group_cases(node);
        std::vector<scope*> childs;
        auto abort = abort_return;
        scope* fallback = nullptr;

        auto const old_breaks = breaks_;
        breaks_.clear();

        for (auto& group : groups)
        {
            auto& body = new_scope(&group);
            group.scp = &body;
            scp.copy(body);
            process_list(group.body, body);

            if (!group.label) fallback = &body;

            if (body.abort == abort_break)
            {
                body.abort = abort_none;
                abort = abort_none;
                childs.push_back(&body);
            }
            else if (body.abort != abort_none && body.abort <= abort)
            {
                abort = body.abort;
            }
        }

        if (fallback)
        {
            if (fallback->abort == abort_none)
            {
                breaks_.push_back(fallback);
                childs.push_back(fallback);

                if (scp.abort == abort_none) scp.abort = abort;
            }

            scp.append(breaks_);
            scp.merge(childs);
        }

        breaks_ = old_breaks;
    }

    // ---- statements ---------------------------------------------------------

    auto always_true(ast::expr const& test) const -> bool
    {
        switch (test.kind())
        {
            case ast::kind::null:
            case ast::kind::expr_true:
                return true;
            case ast::kind::expr_false:
                fail(test, "condition can't be always false");
            case ast::kind::expr_integer:
                if (std::strtoull(test.as_integer->value.c_str(), nullptr, 10) != 0) return true;
                fail(test, "condition can't be always false");
            default:
                return false;
        }
    }

    // Jumps to label when the condition is false.
    void unless(ast::expr const& test, scope& scp, int label)
    {
        if (test == ast::kind::expr_not)
        {
            value(test.as_not->rvalue, scp);
            jump(op::JumpOnTrue_, label);
        }
        else
        {
            value(test, scp);
            jump(op::JumpOnFalse_, label);
        }
    }

    // `last` is true for the final statement of the function: branches then end with End
    // instead of jumping to a shared epilogue.
    void list(std::vector<ast::stmt> const& entries, scope& scp, bool last)
    {
        ast::stmt const* tail = nullptr;

        for (auto const& entry : entries)
            if (!(entry == ast::kind::stmt_dev)) tail = &entry;

        for (auto const& entry : entries)
            statement(entry, scp, &entry == tail && last);
    }

    struct loop_state
    {
        std::vector<scope*> breaks, continues;
        bool can_break, can_continue;
    };

    auto enter_loop() -> loop_state
    {
        loop_state old{ breaks_, continues_, can_break_, can_continue_ };
        breaks_.clear();
        continues_.clear();
        return old;
    }

    void leave_loop(loop_state const& old)
    {
        breaks_ = old.breaks;
        continues_ = old.continues;
        can_break_ = old.can_break;
        can_continue_ = old.can_continue;
    }

    void statement(ast::stmt const& stmt, scope& scp, bool last)
    {
        switch (stmt.kind())
        {
            case ast::kind::null:
            case ast::kind::stmt_dev:
            case ast::kind::stmt_breakpoint:
            case ast::kind::stmt_prof_begin:
            case ast::kind::stmt_prof_end:
                break;
            case ast::kind::stmt_list: list(stmt.as_list->list, scp, last); break;
            case ast::kind::stmt_expr: assignment(stmt.as_expr->expr, scp); break;
            case ast::kind::stmt_assign: assignment(stmt.as_assign->expr, scp); break;
            case ast::kind::stmt_call: assignment(stmt.as_call->expr, scp); break;
            case ast::kind::stmt_const:
            {
                auto const& node = *stmt.as_const;

                if (!constants_.emplace(node.lvalue->value, &node.rvalue).second)
                    fail(node, "duplicated constant '" + node.lvalue->value + "'");
                break;
            }
            case ast::kind::stmt_endon:
                value(stmt.as_endon->event, scp);
                value(stmt.as_endon->obj, scp);
                emit(op::endon_);
                break;
            case ast::kind::stmt_notify:
                emit(op::voidCodepos_);
                reversed(stmt.as_notify->args->list, scp);
                value(stmt.as_notify->event, scp);
                value(stmt.as_notify->obj, scp);
                emit(op::notify_);
                break;
            case ast::kind::stmt_wait:
                value(stmt.as_wait->time, scp);
                emit(op::wait_);
                break;
            case ast::kind::stmt_waittill:
                value(stmt.as_waittill->event, scp);
                value(stmt.as_waittill->obj, scp);
                emit(op::waittill_);
                for (auto const& entry : stmt.as_waittill->args->list)
                    emit_u8(op::SafeSetWaittillVariableFieldCached_, variable_create(*entry.as_identifier, scp));
                emit(op::clearparams_);
                break;
            case ast::kind::stmt_waittillmatch:
                reversed(stmt.as_waittillmatch->args->list, scp);
                value(stmt.as_waittillmatch->event, scp);
                value(stmt.as_waittillmatch->obj, scp);
                emit_u8(op::waittillmatch_, stmt.as_waittillmatch->args->list.size());
                emit(op::waittillmatch2_);
                emit(op::clearparams_);
                break;
            case ast::kind::stmt_waittillframeend: emit(op::waittillFrameEnd_); break;
            case ast::kind::stmt_if:
            {
                auto const& node = *stmt.as_if;
                auto const end = new_label();
                unless(node.test, scp, end);
                auto& then = scope_of(&node.stmt);
                scp.transfer(then);
                statement(node.stmt, then, last);
                last ? emit(op::End_) : remove_locals(then);
                place(end);
                break;
            }
            case ast::kind::stmt_ifelse:
            {
                auto const& node = *stmt.as_ifelse;
                std::vector<scope*> childs;
                auto const other_label = new_label();
                auto const end = new_label();

                unless(node.test, scp, other_label);

                auto& then = scope_of(&node.stmt_if);
                scp.transfer(then);
                statement(node.stmt_if, then, last);
                remove_locals(then);

                if (then.abort == abort_none) childs.push_back(&then);

                if (last) emit(op::End_);
                else jump(op::jump_, end);

                place(other_label);

                auto& other = scope_of(&node.stmt_else);
                scp.transfer(other);
                statement(node.stmt_else, other, last);
                last ? emit(op::End_) : remove_locals(other);

                if (other.abort == abort_none) childs.push_back(&other);

                place(end);
                scp.init(childs);
                break;
            }
            case ast::kind::stmt_while:
            {
                auto const& node = *stmt.as_while;
                auto const old = enter_loop();
                can_break_ = can_continue_ = true;

                auto const end = new_label();
                auto const next = new_label();
                auto& body = scope_of(&node.stmt);

                scp.transfer(body);
                body.loc_break = end;
                body.loc_cont = next;
                create_locals(body);
                scp.init(body);

                auto const begin = here_label();
                auto const constant = always_true(node.test);

                if (!constant) unless(node.test, scp, end);

                statement(node.stmt, body, false);
                place(next);
                jump(op::jumpback_, begin);
                place(end);

                if (constant) scp.init(breaks_);

                leave_loop(old);
                break;
            }
            case ast::kind::stmt_dowhile:
            {
                auto const& node = *stmt.as_dowhile;
                auto const old = enter_loop();
                can_break_ = can_continue_ = true;

                auto const end = new_label();
                auto const next = new_label();
                auto& body = scope_of(&node.stmt);

                scp.transfer(body);
                body.loc_break = end;
                body.loc_cont = next;
                create_locals(body);
                scp.init(body);

                auto const begin = here_label();
                statement(node.stmt, body, false);
                place(next);

                auto const constant = always_true(node.test);

                if (!constant) unless(node.test, scp, end);

                jump(op::jumpback_, begin);
                place(end);

                if (constant) scp.init(breaks_);

                leave_loop(old);
                break;
            }
            case ast::kind::stmt_for:
            {
                auto const& node = *stmt.as_for;
                auto const old = enter_loop();
                can_break_ = can_continue_ = false;

                auto const end = new_label();
                auto const next = new_label();

                statement(node.init, scp, false);

                auto& body = scope_of(&node.stmt);
                scp.transfer(body);
                body.loc_break = end;
                body.loc_cont = next;
                create_locals(body);
                scp.init(body);

                auto& iter = scope_of(&node.iter);
                scp.transfer(iter);

                auto const begin = here_label();
                auto const constant = always_true(node.test);

                if (!constant) unless(node.test, scp, end);

                can_break_ = can_continue_ = true;
                statement(node.stmt, body, false);

                if (body.abort == abort_none) continues_.push_back(&body);

                can_break_ = can_continue_ = false;
                place(next);
                iter.init(continues_);
                statement(node.iter, iter, false);
                jump(op::jumpback_, begin);
                place(end);

                if (constant) scp.init(breaks_);

                leave_loop(old);
                break;
            }
            case ast::kind::stmt_foreach: foreach_statement(*stmt.as_foreach, scp); break;
            case ast::kind::stmt_switch: switch_statement(*stmt.as_switch, scp); break;
            case ast::kind::stmt_break:
                if (!can_break_ || scp.loc_break < 0) fail(*stmt.as_break, "illegal break statement");

                if (scp.abort == abort_none)
                {
                    breaks_.push_back(&scp);
                    remove_locals(scp);
                    scp.abort = abort_break;
                }

                jump(op::jump_, scp.loc_break);
                break;
            case ast::kind::stmt_continue:
                if (!can_continue_ || scp.loc_cont < 0) fail(*stmt.as_continue, "illegal continue statement");

                if (scp.abort == abort_none)
                {
                    continues_.push_back(&scp);
                    remove_locals(scp);
                    scp.abort = abort_continue;
                }

                jump(op::jump_, scp.loc_cont);
                break;
            case ast::kind::stmt_return:
                if (scp.abort == abort_none) scp.abort = abort_return;

                if (stmt.as_return->expr != ast::kind::null)
                {
                    value(stmt.as_return->expr, scp);
                    emit(op::Return_);
                }
                else
                    emit(op::End_);
                break;
            default:
                fail(stmt, "statement not supported by this game");
        }
    }

    void foreach_statement(ast::stmt_foreach const& node, scope& scp)
    {
        auto const old = enter_loop();
        can_break_ = can_continue_ = false;

        auto const end = new_label();
        auto const next = new_label();
        auto const& names = foreach_temps_.at(&node);
        auto const where = const_cast<ast::stmt_foreach&>(node).loc();
        ast::expr_identifier array(where, names.first);
        ast::expr_identifier key(where, names.second);
        auto const& item = *node.value_expr.as_identifier;

        value(node.array_expr, scp);
        store(array, scp);
        load(array, scp);
        builtin_call("getfirstarraykey", 1, false, node);
        store(key, scp);

        auto& body = scope_of(&node.stmt);
        auto& iter = scope_of(&node.key_expr);

        scp.transfer(body);
        body.loc_break = end;
        body.loc_cont = next;
        create_locals(body);
        scp.init(body);
        scp.transfer(iter);

        auto const begin = here_label();
        load(key, scp);
        builtin_call("isdefined", 1, false, node);
        jump(op::JumpOnFalse_, end);

        can_break_ = can_continue_ = true;

        load(key, body);
        emit_u8(op::EvalLocalArrayCached_, variable_access(array, body));
        store(item, body);
        statement(node.stmt, body, false);

        if (body.abort == abort_none) continues_.push_back(&body);

        can_break_ = can_continue_ = false;
        place(next);
        iter.init(continues_);

        load(key, iter);
        load(array, iter);
        builtin_call("getnextarraykey", 2, false, node);
        store(key, iter);
        jump(op::jumpback_, begin);

        place(end);
        clear_local(array, scp);

        if (!node.use_key) clear_local(key, scp);

        leave_loop(old);
    }

    void switch_statement(ast::stmt_switch const& node, scope& scp)
    {
        auto const old_breaks = breaks_;
        auto const old_break = can_break_;
        breaks_.clear();

        auto const table = new_label();
        auto const end = new_label();

        value(node.test, scp);
        jump(op::switch_, table);
        can_break_ = true;

        struct entry
        {
            ast::expr const* label;
            int at;
        };

        std::vector<entry> cases;
        auto fallback_at = -1;
        scope* fallback = nullptr;
        auto& groups = switches_.at(&node);

        for (auto& group : groups)
        {
            auto const at = here_label();

            if (group.label)
            {
                if (!(*group.label == ast::kind::expr_integer) && !(*group.label == ast::kind::expr_string))
                    fail(node, "case type must be int or string");

                cases.push_back({ group.label, at });
            }
            else
            {
                if (fallback) fail(node, "a switch can only have one default");

                fallback_at = at;
                fallback = group.scp;
            }

            auto& body = *group.scp;
            scp.transfer(body);
            body.loc_break = end;

            for (auto const* s : group.body)
                statement(*s, body, false);

            if (!group.body.empty()) remove_locals(body);
        }

        // Integer cases are sorted highest first, as the original compiler does; strings keep source order.
        std::stable_sort(cases.begin(), cases.end(), [](entry const& a, entry const& b) {
            if (!(*a.label == ast::kind::expr_integer) || !(*b.label == ast::kind::expr_integer))
                return false;

            return std::atoi(a.label->as_integer->value.c_str()) > std::atoi(b.label->as_integer->value.c_str());
        });

        if (fallback)
        {
            if (fallback->abort == abort_none) breaks_.push_back(fallback);

            scp.init(breaks_);
        }

        place(table);
        auto const start = here();
        emit_u16(op::endswitch_, groups.size());
        std::uint64_t index = start + 3;
        std::uint64_t number = 0;

        for (auto const& entry : cases)
        {
            number++;

            if (*entry.label == ast::kind::expr_integer)
                put(code_, (static_cast<uint32_t>(std::atoi(entry.label->as_integer->value.c_str())) & 0xFFFFFF) + 0x800000, 4);
            else
            {
                put(code_, number, 4);
                str(entry.label->as_string->value);
            }

            put_offset(static_cast<std::int64_t>(labels_[entry.at]) - static_cast<std::int64_t>(index) - 4);
            index += 7;
        }

        if (fallback)
        {
            put(code_, 0, 4);
            str("\x01");
            put_offset(static_cast<std::int64_t>(labels_[fallback_at]) - static_cast<std::int64_t>(index) - 4);
        }

        place(end);
        can_break_ = old_break;
        breaks_ = old_breaks;
    }

    // ---- assignment -----------------------------------------------------------

    void assignment(ast::expr const& exp, scope& scp)
    {
        switch (exp.kind())
        {
            case ast::kind::null: return;
            case ast::kind::expr_call: call(exp.as_call->call, nullptr, scp, true); return;
            case ast::kind::expr_method: call(exp.as_method->call, &exp.as_method->obj, scp, true); return;
            case ast::kind::expr_increment:
                reference(exp.as_increment->lvalue, scp, false);
                emit(op::inc_);
                emit(op::SetVariableField_);
                return;
            case ast::kind::expr_decrement:
                reference(exp.as_decrement->lvalue, scp, false);
                emit(op::dec_);
                emit(op::SetVariableField_);
                return;
            case ast::kind::expr_assign_equal:
            {
                auto const& node = *exp.as_assign;

                if (node.rvalue == ast::kind::expr_undefined)
                    clear(node.lvalue, scp);
                else
                {
                    value(node.rvalue, scp);
                    reference(node.lvalue, scp, true);
                }
                return;
            }
            default: break;
        }

        op code;

        switch (exp.kind())
        {
            case ast::kind::expr_assign_add: code = op::plus_; break;
            case ast::kind::expr_assign_sub: code = op::minus_; break;
            case ast::kind::expr_assign_mul: code = op::multiply_; break;
            case ast::kind::expr_assign_div: code = op::divide_; break;
            case ast::kind::expr_assign_mod: code = op::mod_; break;
            case ast::kind::expr_assign_shift_left: code = op::shift_left_; break;
            case ast::kind::expr_assign_shift_right: code = op::shift_right_; break;
            case ast::kind::expr_assign_bitwise_or: code = op::bit_or_; break;
            case ast::kind::expr_assign_bitwise_and: code = op::bit_and_; break;
            case ast::kind::expr_assign_bitwise_exor: code = op::bit_ex_or_; break;
            default: fail(exp, "unknown expression statement");
        }

        value(exp.as_assign->lvalue, scp);
        value(exp.as_assign->rvalue, scp);
        emit(code);
        reference(exp.as_assign->lvalue, scp, true);
    }

    void clear_local(ast::expr_identifier const& name, scope& scp)
    {
        auto const index = variable_access(name, scp);

        if (index == 0) emit(op::ClearLocalVariableFieldCached0_);
        else emit_u8(op::ClearLocalVariableFieldCached_, index);
    }

    void clear(ast::expr const& exp, scope& scp)
    {
        switch (exp.kind())
        {
            case ast::kind::expr_array:
                value(exp.as_array->key, scp);
                if (exp.as_array->obj == ast::kind::expr_game) emit(op::GetGameRef_);
                else reference(exp.as_array->obj, scp, false);
                emit(op::ClearArray_);
                break;
            case ast::kind::expr_field:
                object(exp.as_field->obj, scp);
                emit_field(op::ClearFieldVariable_, exp.as_field->field->value);
                break;
            case ast::kind::expr_identifier:
                emit(op::GetUndefined_);
                store(*exp.as_identifier, scp);
                break;
            default:
                fail(exp, "unknown clear variable lvalue");
        }
    }

    // Stores the value on the stack into a local.
    void store(ast::expr_identifier const& name, scope& scp)
    {
        if (constants_.count(name.value))
            fail(name, "variable name already defined as constant '" + name.value + "'");

        if (!scp.vars[lookup(name, scp)].init)
            emit_u8(op::SetNewLocalVariableFieldCached0_, variable_initialize(name, scp));
        else
        {
            auto const index = variable_access(name, scp);

            if (index == 0) emit(op::SetLocalVariableFieldCached0_);
            else emit_u8(op::SetLocalVariableFieldCached_, index);
        }
    }

    // An lvalue: with `set`, stores the value on the stack into it; without, leaves a reference to it.
    void reference(ast::expr const& exp, scope& scp, bool set)
    {
        switch (exp.kind())
        {
            case ast::kind::expr_array: array_reference(*exp.as_array, scp, set); break;
            case ast::kind::expr_field: field_reference(*exp.as_field, scp, set); break;
            case ast::kind::expr_identifier:
                if (set)
                    store(*exp.as_identifier, scp);
                else
                {
                    auto const index = variable_access(*exp.as_identifier, scp);

                    if (index == 0) emit(op::EvalLocalVariableRefCached0_);
                    else emit_u8(op::EvalLocalVariableRefCached_, index);
                }
                break;
            default:
                fail(exp, "invalid lvalue");
        }
    }

    void array_reference(ast::expr_array const& node, scope& scp, bool set)
    {
        value(node.key, scp);

        switch (node.obj.kind())
        {
            case ast::kind::expr_game:
                emit(op::GetGameRef_);
                emit(op::EvalArrayRef_);
                break;
            case ast::kind::expr_array:
            case ast::kind::expr_field:
                reference(node.obj, scp, false);
                emit(op::EvalArrayRef_);
                break;
            case ast::kind::expr_identifier:
            {
                auto const& name = *node.obj.as_identifier;

                if (!scp.vars[lookup(name, scp)].init)
                    emit_u8(op::EvalNewLocalArrayRefCached0_, variable_initialize(name, scp));
                else
                {
                    auto const index = variable_access(name, scp);

                    if (index == 0) emit(op::EvalLocalArrayRefCached0_);
                    else emit_u8(op::EvalLocalArrayRefCached_, index);
                }
                break;
            }
            default:
                fail(node.obj, "invalid array lvalue");
        }

        if (set) emit(op::SetVariableField_);
    }

    void field_reference(ast::expr_field const& node, scope& scp, bool set)
    {
        auto const& field = node.field->value;

        switch (node.obj.kind())
        {
            case ast::kind::expr_level:
                emit_field(set ? op::SetLevelFieldVariableField_ : op::EvalLevelFieldVariableRef_, field);
                return;
            case ast::kind::expr_anim:
                emit_field(set ? op::SetAnimFieldVariableField_ : op::EvalAnimFieldVariableRef_, field);
                return;
            case ast::kind::expr_self:
                emit_field(set ? op::SetSelfFieldVariableField_ : op::EvalSelfFieldVariableRef_, field);
                return;
            case ast::kind::expr_identifier:
                emit_u8(op::EvalLocalVariableObjectCached_, variable_access(*node.obj.as_identifier, scp));
                break;
            case ast::kind::expr_array:
            case ast::kind::expr_field:
            case ast::kind::expr_call:
            case ast::kind::expr_method:
                value(node.obj, scp);
                emit(op::CastFieldObject_);
                break;
            default:
                fail(node.obj, "not an object");
        }

        emit_field(op::EvalFieldVariableRef_, field);

        if (set) emit(op::SetVariableField_);
    }

    // Leaves the object a field is cleared on.
    void object(ast::expr const& exp, scope& scp)
    {
        switch (exp.kind())
        {
            case ast::kind::expr_level: emit(op::GetLevelObject_); break;
            case ast::kind::expr_anim: emit(op::GetAnimObject_); break;
            case ast::kind::expr_self: emit(op::GetSelfObject_); break;
            case ast::kind::expr_identifier:
                emit_u8(op::EvalLocalVariableObjectCached_, variable_access(*exp.as_identifier, scp));
                break;
            case ast::kind::expr_array:
            case ast::kind::expr_field:
            case ast::kind::expr_call:
            case ast::kind::expr_method:
                value(exp, scp);
                emit(op::CastFieldObject_);
                break;
            default:
                fail(exp, "not an object");
        }
    }

    // ---- expressions --------------------------------------------------------

    struct number
    {
        bool integer;
        long long i;
        float f;

        auto real() const -> float { return integer ? static_cast<float>(i) : f; }
    };

    // The value of an expression made of numbers only.
    auto fold(ast::expr const& exp) const -> std::optional<number>
    {
        switch (exp.kind())
        {
            case ast::kind::expr_paren: return fold(exp.as_paren->child);
            case ast::kind::expr_integer: return number{ true, std::atoll(exp.as_integer->value.c_str()), 0 };
            case ast::kind::expr_float: return number{ false, 0, std::strtof(exp.as_float->value.c_str(), nullptr) };
            case ast::kind::expr_identifier:
            {
                auto const it = constants_.find(exp.as_identifier->value);
                return it != constants_.end() ? fold(*it->second) : std::nullopt;
            }
            case ast::kind::expr_negate:
            {
                auto v = fold(exp.as_negate->rvalue);
                if (v) { v->i = -v->i; v->f = -v->f; }
                return v;
            }
            case ast::kind::expr_add:
            case ast::kind::expr_sub:
            case ast::kind::expr_mul:
            case ast::kind::expr_div:
            case ast::kind::expr_mod:
            case ast::kind::expr_shift_left:
            case ast::kind::expr_shift_right:
            case ast::kind::expr_bitwise_or:
            case ast::kind::expr_bitwise_and:
            case ast::kind::expr_bitwise_exor:
            {
                auto const l = fold(exp.as_binary->lvalue);
                auto const r = fold(exp.as_binary->rvalue);

                if (!l || !r) return std::nullopt;

                if (l->integer && r->integer)
                {
                    auto const a = l->i, b = r->i;

                    switch (exp.kind())
                    {
                        case ast::kind::expr_add: return number{ true, a + b, 0 };
                        case ast::kind::expr_sub: return number{ true, a - b, 0 };
                        case ast::kind::expr_mul: return number{ true, a * b, 0 };
                        case ast::kind::expr_shift_left: return number{ true, a << (b & 63), 0 };
                        case ast::kind::expr_shift_right: return number{ true, a >> (b & 63), 0 };
                        case ast::kind::expr_bitwise_or: return number{ true, a | b, 0 };
                        case ast::kind::expr_bitwise_and: return number{ true, a & b, 0 };
                        case ast::kind::expr_bitwise_exor: return number{ true, a ^ b, 0 };
                        case ast::kind::expr_mod:
                            if (b == 0) return std::nullopt;
                            return number{ true, a % b, 0 };
                        default: break; // dividing two integers gives a float
                    }
                }

                auto const a = l->real(), b = r->real();

                switch (exp.kind())
                {
                    case ast::kind::expr_add: return number{ false, 0, a + b };
                    case ast::kind::expr_sub: return number{ false, 0, a - b };
                    case ast::kind::expr_mul: return number{ false, 0, a * b };
                    case ast::kind::expr_div:
                        if (b == 0.0f) return std::nullopt;
                        return number{ false, 0, a / b };
                    default: return std::nullopt;
                }
            }
            default: return std::nullopt;
        }
    }

    void integer(long long v)
    {
        if (v == 0) emit(op::GetZero_);
        else if (v > 0 && v < 256) emit_u8(op::GetByte_, v);
        else if (v < 0 && v > -256) emit_u8(op::GetNegByte_, -v);
        else if (v > 0 && v < 65536) emit_u16(op::GetUnsignedShort_, v);
        else if (v < 0 && v > -65536) emit_u16(op::GetNegUnsignedShort_, -v);
        else emit_u32(op::GetInteger_, static_cast<std::uint64_t>(v));
    }

    void real(float v)
    {
        emit(op::GetFloat_);
        emit_float(v);
    }

    void reversed(std::vector<ast::expr> const& args, scope& scp)
    {
        for (auto it = args.rbegin(); it != args.rend(); ++it)
            value(*it, scp);
    }

    void load(ast::expr_identifier const& name, scope& scp)
    {
        auto const constant = constants_.find(name.value);

        if (constant != constants_.end())
        {
            value(*constant->second, scp);
            return;
        }

        static constexpr op cached[] = { op::EvalLocalVariableCached0_, op::EvalLocalVariableCached1_,
            op::EvalLocalVariableCached2_, op::EvalLocalVariableCached3_, op::EvalLocalVariableCached4_,
            op::EvalLocalVariableCached5_ };

        auto const index = variable_access(name, scp);

        if (index < 6) emit(cached[index]);
        else emit_u8(op::EvalLocalVariableCached_, index);
    }

    void binary(ast::expr const& exp, op code, scope& scp)
    {
        value(exp.as_binary->lvalue, scp);
        value(exp.as_binary->rvalue, scp);
        emit(code);
    }

    void logical(ast::expr const& exp, op code, scope& scp)
    {
        auto const end = new_label();
        value(exp.as_binary->lvalue, scp);
        jump(code, end);
        value(exp.as_binary->rvalue, scp);
        emit(op::CastBool_);
        place(end);
    }

    // The parser gives a few builtins their own node types.
    template <typename Node>
    void named_builtin(std::string const& name, std::initializer_list<ast::expr const*> args, Node const& node, scope& scp)
    {
        for (auto it = std::rbegin(args); it != std::rend(args); ++it)
            value(**it, scp);

        builtin_call(name, args.size(), false, node);
    }

    void value(ast::expr const& exp, scope& scp)
    {
        // Constant arithmetic is done here, as the original compiler does.
        if ((exp == ast::kind::expr_negate) || is_arithmetic(exp.kind()))
        {
            if (auto const v = fold(exp))
                return v->integer ? integer(v->i) : real(v->f);
        }

        switch (exp.kind())
        {
            case ast::kind::expr_paren: value(exp.as_paren->child, scp); break;
            case ast::kind::expr_true: emit_u8(op::GetByte_, 1); break;
            case ast::kind::expr_false: emit(op::GetZero_); break;
            case ast::kind::expr_integer: integer(std::atoll(exp.as_integer->value.c_str())); break;
            case ast::kind::expr_float: real(std::strtof(exp.as_float->value.c_str(), nullptr)); break;
            case ast::kind::expr_string: emit_string(op::GetString_, exp.as_string->value); break;
            case ast::kind::expr_istring: emit_string(op::GetIString_, exp.as_istring->value); break;
            case ast::kind::expr_undefined: emit(op::GetUndefined_); break;
            case ast::kind::expr_game: emit(op::GetGame_); break;
            case ast::kind::expr_self: emit(op::GetSelf_); break;
            case ast::kind::expr_anim: emit(op::GetAnim_); break;
            case ast::kind::expr_level: emit(op::GetLevel_); break;
            case ast::kind::expr_empty_array: emit(op::EmptyArray_); break;
            case ast::kind::expr_identifier: load(*exp.as_identifier, scp); break;
            case ast::kind::expr_vector: vector(*exp.as_vector, scp); break;
            case ast::kind::expr_size: value(exp.as_size->obj, scp); emit(op::size_); break;
            case ast::kind::expr_array:
            {
                auto const& node = *exp.as_array;
                value(node.key, scp);

                if (node.obj == ast::kind::expr_identifier && !constants_.count(node.obj.as_identifier->value))
                    emit_u8(op::EvalLocalArrayCached_, variable_access(*node.obj.as_identifier, scp));
                else
                {
                    value(node.obj, scp);
                    emit(op::EvalArray_);
                }
                break;
            }
            case ast::kind::expr_field:
            {
                auto const& node = *exp.as_field;
                auto const& field = node.field->value;

                switch (node.obj.kind())
                {
                    case ast::kind::expr_level: emit_field(op::EvalLevelFieldVariable_, field); break;
                    case ast::kind::expr_anim: emit_field(op::EvalAnimFieldVariable_, field); break;
                    case ast::kind::expr_self: emit_field(op::EvalSelfFieldVariable_, field); break;
                    default:
                        object(node.obj, scp);
                        emit_field(op::EvalFieldVariable_, field);
                        break;
                }
                break;
            }
            case ast::kind::expr_reference: function_reference(*exp.as_reference); break;
            case ast::kind::expr_call: call(exp.as_call->call, nullptr, scp, false); break;
            case ast::kind::expr_method: call(exp.as_method->call, &exp.as_method->obj, scp, false); break;
            case ast::kind::expr_not: value(exp.as_not->rvalue, scp); emit(op::BoolNot_); break;
            case ast::kind::expr_complement: value(exp.as_complement->rvalue, scp); emit(op::BoolComplement_); break;
            case ast::kind::expr_negate:
                emit(op::GetZero_);
                value(exp.as_negate->rvalue, scp);
                emit(op::minus_);
                break;
            case ast::kind::expr_ternary:
            {
                auto const& node = *exp.as_ternary;
                auto const other = new_label();
                auto const end = new_label();
                unless(node.test, scp, other);
                value(node.true_expr, scp);
                jump(op::jump_, end);
                place(other);
                value(node.false_expr, scp);
                place(end);
                break;
            }
            case ast::kind::expr_and: logical(exp, op::JumpOnFalseExpr_, scp); break;
            case ast::kind::expr_or: logical(exp, op::JumpOnTrueExpr_, scp); break;
            case ast::kind::expr_add: binary(exp, op::plus_, scp); break;
            case ast::kind::expr_sub: binary(exp, op::minus_, scp); break;
            case ast::kind::expr_mul: binary(exp, op::multiply_, scp); break;
            case ast::kind::expr_div: binary(exp, op::divide_, scp); break;
            case ast::kind::expr_mod: binary(exp, op::mod_, scp); break;
            case ast::kind::expr_shift_left: binary(exp, op::shift_left_, scp); break;
            case ast::kind::expr_shift_right: binary(exp, op::shift_right_, scp); break;
            case ast::kind::expr_bitwise_or: binary(exp, op::bit_or_, scp); break;
            case ast::kind::expr_bitwise_and: binary(exp, op::bit_and_, scp); break;
            case ast::kind::expr_bitwise_exor: binary(exp, op::bit_ex_or_, scp); break;
            case ast::kind::expr_equality: binary(exp, op::equality_, scp); break;
            case ast::kind::expr_inequality: binary(exp, op::inequality_, scp); break;
            case ast::kind::expr_less: binary(exp, op::less_, scp); break;
            case ast::kind::expr_greater: binary(exp, op::greater_, scp); break;
            case ast::kind::expr_less_equal: binary(exp, op::less_equal_, scp); break;
            case ast::kind::expr_greater_equal: binary(exp, op::greater_equal_, scp); break;
            case ast::kind::expr_isdefined: named_builtin("isdefined", { &exp.as_isdefined->arg }, *exp.as_isdefined, scp); break;
            case ast::kind::expr_gettime: named_builtin("gettime", {}, *exp.as_gettime, scp); break;
            case ast::kind::expr_abs: named_builtin("abs", { &exp.as_abs->arg }, *exp.as_abs, scp); break;
            case ast::kind::expr_getdvar: named_builtin("getdvar", { &exp.as_getdvar->arg }, *exp.as_getdvar, scp); break;
            case ast::kind::expr_getdvarint: named_builtin("getdvarint", { &exp.as_getdvarint->arg }, *exp.as_getdvarint, scp); break;
            case ast::kind::expr_getdvarfloat: named_builtin("getdvarfloat", { &exp.as_getdvarfloat->arg }, *exp.as_getdvarfloat, scp); break;
            case ast::kind::expr_getdvarvector: named_builtin("getdvarvector", { &exp.as_getdvarvector->arg }, *exp.as_getdvarvector, scp); break;
            case ast::kind::expr_vectortoangles: named_builtin("vectortoangles", { &exp.as_vectortoangles->arg }, *exp.as_vectortoangles, scp); break;
            case ast::kind::expr_angleclamp180: named_builtin("angleclamp180", { &exp.as_angleclamp180->arg }, *exp.as_angleclamp180, scp); break;
            case ast::kind::expr_anglestoforward: named_builtin("anglestoforward", { &exp.as_anglestoforward->arg }, *exp.as_anglestoforward, scp); break;
            case ast::kind::expr_anglestoright: named_builtin("anglestoright", { &exp.as_anglestoright->arg }, *exp.as_anglestoright, scp); break;
            case ast::kind::expr_anglestoup: named_builtin("anglestoup", { &exp.as_anglestoup->arg }, *exp.as_anglestoup, scp); break;
            case ast::kind::expr_vectorscale: named_builtin("vectorscale", { &exp.as_vectorscale->arg1, &exp.as_vectorscale->arg2 }, *exp.as_vectorscale, scp); break;
            default: fail(exp, "expression not supported by this game");
        }
    }

    static auto is_arithmetic(ast::kind kind) -> bool
    {
        switch (kind)
        {
            case ast::kind::expr_add:
            case ast::kind::expr_sub:
            case ast::kind::expr_mul:
            case ast::kind::expr_div:
            case ast::kind::expr_mod:
            case ast::kind::expr_shift_left:
            case ast::kind::expr_shift_right:
            case ast::kind::expr_bitwise_or:
            case ast::kind::expr_bitwise_and:
            case ast::kind::expr_bitwise_exor:
                return true;
            default:
                return false;
        }
    }

    void vector(ast::expr_vector const& node, scope& scp)
    {
        auto const x = fold(node.x);
        auto const y = fold(node.y);
        auto const z = fold(node.z);

        if (x && y && z)
        {
            emit(op::GetVector_);
            emit_float(x->real());
            emit_float(y->real());
            emit_float(z->real());
            return;
        }

        value(node.z, scp);
        value(node.y, scp);
        value(node.x, scp);
        emit(op::vector_);
    }

    // ---- calls ----------------------------------------------------------------

    template <typename Node>
    void builtin_call(std::string const& name, std::size_t argc, bool method, Node const& node)
    {
        auto entry = method ? builtin_method(name) : builtin_function(name);

        if (!entry) entry = method ? builtin_function(name) : builtin_method(name);

        if (!entry) fail(node, "unknown builtin '" + name + "'");

        static constexpr op functions[] = { op::CallBuiltin0_, op::CallBuiltin1_, op::CallBuiltin2_,
            op::CallBuiltin3_, op::CallBuiltin4_, op::CallBuiltin5_ };
        static constexpr op methods[] = { op::CallBuiltinMethod0_, op::CallBuiltinMethod1_, op::CallBuiltinMethod2_,
            op::CallBuiltinMethod3_, op::CallBuiltinMethod4_, op::CallBuiltinMethod5_ };

        if (argc < 6)
            emit_u16((method ? methods : functions)[argc], *entry);
        else
        {
            emit_u8(method ? op::CallBuiltinMethod_ : op::CallBuiltin_, argc);
            put(code_, *entry, 2);
        }
    }

    void local_call(op code, std::string const& name)
    {
        local_refs_.push_back({ here(), name });
        emit(code);
        put(code_, 0, 3);
    }

    void far_call(op code, std::string const& path, std::string const& name)
    {
        stack_name(path);
        stack_name(name);
        emit(code);
        put(code_, 0, 3);
    }

    void function_reference(ast::expr_reference const& node)
    {
        auto const path = node.path ? node.path->value : std::string{};
        auto const& name = node.name->value;

        if (!path.empty())
            return far_call(op::GetFarFunction_, path, name);

        if (auto const entry = builtin_function(name))
            return emit_u16(op::GetBuiltinFunction_, *entry);

        if (auto const entry = builtin_method(name))
            return emit_u16(op::GetBuiltinMethod_, *entry);

        if (!locals_.count(name))
            fail(node, "unknown function '" + name + "' (name its file: path\\to\\file::" + name + ")");

        local_call(op::GetLocalFunction_, name);
    }

    // obj is null for a call without one.
    void call(ast::call const& target, ast::expr const* obj, scope& scp, bool statement)
    {
        if (target.kind() == ast::kind::expr_pointer)
        {
            auto const& node = *target.as_pointer;
            auto const threaded = node.mode == ast::call::mode::thread;
            auto const argc = node.args->list.size();

            if (!threaded) emit(op::PreScriptCall_);

            reversed(node.args->list, scp);

            if (obj) value(*obj, scp);

            value(node.func, scp);

            if (threaded)
                emit_u8(obj ? op::ScriptMethodThreadCallPointer_ : op::ScriptThreadCallPointer_, argc);
            else
                emit(obj ? op::ScriptMethodCallPointer_ : op::ScriptFunctionCallPointer_);
        }
        else
        {
            auto const& node = *target.as_function;
            auto const threaded = node.mode == ast::call::mode::thread;
            auto const argc = node.args->list.size();
            auto const path = node.path ? node.path->value : std::string{};
            auto const& name = node.name->value;
            auto const builtin = path.empty() && (builtin_function(name) || builtin_method(name));
            auto const local = path.empty() && !builtin;

            if (local && !locals_.count(name))
                fail(node, "unknown function '" + name + "' (name its file: path\\to\\file::" + name + ")");

            if (!builtin && !threaded && (obj || argc != 0))
                emit(op::PreScriptCall_);

            reversed(node.args->list, scp);

            if (obj) value(*obj, scp);

            if (builtin)
            {
                if (threaded) fail(node, "builtin calls can't be threaded");

                builtin_call(name, argc, obj != nullptr, node);
            }
            else if (threaded)
            {
                if (local) local_call(obj ? op::ScriptLocalMethodThreadCall_ : op::ScriptLocalThreadCall_, name);
                else far_call(obj ? op::ScriptFarMethodThreadCall_ : op::ScriptFarThreadCall_, path, name);

                put(code_, argc, 1);
            }
            else if (obj)
            {
                if (local) local_call(op::ScriptLocalMethodCall_, name);
                else far_call(op::ScriptFarMethodCall_, path, name);
            }
            else if (local)
                local_call(argc ? op::ScriptLocalFunctionCall_ : op::ScriptLocalFunctionCall2_, name);
            else
                far_call(argc ? op::ScriptFarFunctionCall_ : op::ScriptFarFunctionCall2_, path, name);
        }

        if (statement) emit(op::DecTop_);
    }

    // ---- functions ----------------------------------------------------------

    void function(ast::decl_thread const& func)
    {
        constants_.clear();
        scopes_.clear();
        switches_.clear();
        foreach_temps_.clear();
        frame_.clear();
        breaks_.clear();
        continues_.clear();
        labels_.clear();
        jumps_.clear();
        can_break_ = can_continue_ = false;
        temps_ = 0;

        auto& body = new_scope(&func);

        for (auto const& param : func.params->list)
        {
            if (param != ast::kind::expr_identifier) fail(param, "parameters must be names");

            variable_register(param.as_identifier->value, body);
        }

        for (auto const& entry : func.stmt->list)
            process(entry, body);

        auto const start = here();
        offsets_[func.name->value] = start;

        auto const header = stack_.size();
        put(stack_, 0, 4);
        stack_name(func.name->value);

        for (auto const& param : func.params->list)
        {
            auto const& name = *param.as_identifier;

            if (!body.vars[lookup(name, body)].init)
                emit_u8(op::SafeCreateVariableFieldCached_, variable_initialize(name, body));
            else
            {
                auto const index = variable_access(name, body);

                if (index == 0) emit(op::SafeSetVariableFieldCached0_);
                else emit_u8(op::SafeSetVariableFieldCached_, index);
            }
        }

        emit(op::checkclearparams_);
        list(func.stmt->list, body, true);
        emit(op::End_);

        resolve_jumps();
        patch(stack_, header, here() - start, 4);
    }
};

// A zlib stream of stored (uncompressed) blocks: valid for any inflater, needs no zlib library.
auto zlib_store(std::vector<uint8_t> const& data) -> std::vector<uint8_t>
{
    std::vector<uint8_t> out{ 0x78, 0x01 };
    std::size_t pos = 0;

    do
    {
        auto const len = std::min<std::size_t>(data.size() - pos, 0xFFFF);
        out.push_back(pos + len == data.size() ? 1 : 0);
        out.push_back(static_cast<uint8_t>(len));
        out.push_back(static_cast<uint8_t>(len >> 8));
        out.push_back(static_cast<uint8_t>(~len));
        out.push_back(static_cast<uint8_t>(~len >> 8));
        out.insert(out.end(), data.begin() + pos, data.begin() + pos + len);
        pos += len;
    } while (pos < data.size());

    uint32_t a = 1, b = 0;

    for (auto byte : data)
    {
        a = (a + byte) % 65521;
        b = (b + a) % 65521;
    }

    auto const sum = (b << 16) | a;

    for (int shift = 24; shift >= 0; shift -= 8)
        out.push_back(static_cast<uint8_t>(sum >> shift));

    return out;
}

auto compiler::run(ast::program const& program) -> std::vector<uint8_t>
{
    std::vector<ast::decl_thread const*> functions;

    if (!program.includes.empty())
        fail(*program.includes.front(), "#include is not supported for this game; call path\\to\\file::function instead");

    auto dev = 0;

    for (auto const& entry : program.declarations)
    {
        if (entry == ast::kind::decl_dev_begin) { dev++; continue; }
        if (entry == ast::kind::decl_dev_end) { dev--; continue; }
        if (dev > 0) continue;

        if (!(entry == ast::kind::decl_thread))
            throw comp_error(entry.loc(), "declaration not supported by this game");

        auto const& func = *entry.as_thread;
        auto const& name = func.name->value;

        if (builtin_function(name) || builtin_method(name))
            fail(func, "function name '" + name + "' already defined as builtin");

        if (!locals_.emplace(name, &func).second)
            fail(func, "function '" + name + "' is already defined");

        functions.push_back(&func);
    }

    code_.push_back(game_.opcodes[static_cast<uint8_t>(op::End_)]);

    for (auto const* func : functions)
        function(*func);

    for (auto const& [at, name] : local_refs_)
    {
        auto const offset = static_cast<std::int64_t>(offsets_.at(name)) - static_cast<std::int64_t>(at) - 1;
        patch(code_, at + 1, static_cast<std::uint64_t>((offset << 10) >> 8), 3);
    }

    auto const packed = zlib_store(stack_);
    std::vector<uint8_t> out{ 'G', 'S', 'C', 0 };
    put(out, packed.size(), 4);
    put(out, stack_.size(), 4);
    put(out, code_.size(), 4);
    out.insert(out.end(), packed.begin(), packed.end());
    out.insert(out.end(), code_.begin(), code_.end());

    return out;
}

} // namespace

auto compile(game const& target, std::string const& name, std::uint8_t const* data, std::size_t size)
    -> std::vector<std::uint8_t>
{
    // The parser keeps a pointer to the file name in every node.
    ast::program::ptr program(nullptr);
    xsk::arc::t6::lexer lexer(xsk::arc::build::prod, name, reinterpret_cast<char const*>(data), size);
    xsk::arc::t6::parser parser(lexer, program);

    if (parser.parse() || program == nullptr)
        throw std::runtime_error("[ERROR]:compiler:" + name + ": could not parse the file");

    return compiler{ target, name }.run(*program);
}

} // namespace xsk::arc::iw
