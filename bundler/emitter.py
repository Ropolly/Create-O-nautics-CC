from __future__ import annotations

from pathlib import Path

from .resolver import BundlePlan


def _indent(text: str, prefix: str) -> str:
    lines = text.splitlines(keepends=True)
    return "".join(prefix + ln if ln.strip("\r\n") != "" else prefix.rstrip(" ") + ln for ln in lines)


def _lua_quote(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def emit_bundle(plan: BundlePlan) -> str:
    out: list[str] = []

    out.append("-- bundled by bundle\n\n")
    out.append("local __native_require = require\n")
    out.append("local __modules = {}\n")
    out.append("local __cache = {}\n\n")

    out.append("local function require(name)\n")
    out.append("    if __cache[name] ~= nil then\n")
    out.append("        return __cache[name]\n")
    out.append("    end\n\n")
    out.append("    local loader = __modules[name]\n")
    out.append("    if loader then\n")
    out.append("        local placeholder = {}\n")
    out.append("        __cache[name] = placeholder\n")
    out.append("        local result = loader()\n")
    out.append("        if result == nil then\n")
    out.append("            result = true\n")
    out.append("        end\n")
    out.append("        __cache[name] = result\n")
    out.append("        return result\n")
    out.append("    end\n\n")
    out.append("    if __native_require then\n")
    out.append("        return __native_require(name)\n")
    out.append("    end\n\n")
    out.append('    error("module not found: " .. tostring(name))\n')
    out.append("end\n\n")

    for mod in plan.modules:
        rel = _safe_relpath(mod.path, plan.root_dir)
        out.append(f"-- BEGIN MODULE: {mod.name}\n")
        out.append(f"--# source: {rel}\n")
        out.append(f"__modules[{_lua_quote(mod.name)}] = function()\n")
        out.append(_indent(mod.source, "    "))
        if not mod.source.endswith("\n"):
            out.append("\n")
        out.append("end\n\n")
        out.append(f"-- END MODULE: {mod.name}\n\n")

    entry_rel = _safe_relpath(plan.entry_path, plan.root_dir)
    out.append(f"-- BEGIN ENTRY: {entry_rel}\n")
    out.append(f"--# source: {entry_rel}\n")
    out.append(plan.entry_source)
    if not plan.entry_source.endswith("\n"):
        out.append("\n")
    out.append(f"-- END ENTRY: {entry_rel}\n")

    return "".join(out)


def _safe_relpath(path: Path, root: Path) -> str:
    try:
        return path.resolve().relative_to(root.resolve()).as_posix()
    except Exception:
        return path.as_posix()
