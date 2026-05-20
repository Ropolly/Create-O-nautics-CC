from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import re

from .parser import find_static_requires


class BundleError(Exception):
    pass


_TEST_MARKER_RE = re.compile(r"^\s*--\s*#\s*Test\s*$", re.IGNORECASE | re.MULTILINE)
_RETURN_LINE_RE = re.compile(r"^\s*return\b.*$", re.MULTILINE)


def _strip_tests(source: str) -> str:
    match = _TEST_MARKER_RE.search(source)
    if not match:
        return source

    # Preserve a trailing `return ...` after the test section if present.
    tail = source[match.end() :]
    return_match = None
    for m in _RETURN_LINE_RE.finditer(tail):
        return_match = m

    if return_match:
        return source[: match.start()] + "\n" + tail[return_match.start() :]
    return source[: match.start()]


@dataclass(frozen=True)
class ResolvedModule:
    name: str
    path: Path
    source: str


@dataclass(frozen=True)
class BundlePlan:
    entry_path: Path
    root_dir: Path
    modules: list[ResolvedModule]
    entry_source: str


def module_name_to_path(root_dir: Path, name: str) -> Path:
    parts = name.split(".")
    return root_dir.joinpath(*parts).with_suffix(".lua")


def _read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def infer_root_dir(entry_path: Path) -> Path:
    entry_path = entry_path.resolve()
    if not entry_path.exists():
        return entry_path.parent

    entry_source = _read_text(entry_path)
    requires = [ref.module for ref in find_static_requires(entry_source, source_file=str(entry_path))]
    if not requires:
        return entry_path.parent

    # Prefer the closest ancestor directory that can resolve all *direct* requires.
    candidates = [entry_path.parent, *list(entry_path.parents)]
    seen: set[Path] = set()
    for root in candidates:
        root = root.resolve()
        if root in seen:
            continue
        seen.add(root)

        ok = True
        for name in requires:
            if not module_name_to_path(root, name).exists():
                ok = False
                break
        if ok:
            return root

    return entry_path.parent


def build_bundle_plan(*, entry_path: Path, root_dir: Path) -> BundlePlan:
    entry_path = entry_path.resolve()
    root_dir = root_dir.resolve()

    if not entry_path.exists():
        raise BundleError(f"entry file not found: {entry_path}")

    entry_source = _read_text(entry_path)

    modules: list[ResolvedModule] = []
    seen: set[str] = set()
    visiting: set[str] = set()

    def visit_module(name: str, required_by: Path) -> None:
        if name in seen:
            return
        if name in visiting:
            # Cycle; skip further expansion. Runtime cache handles it.
            return

        mod_path = module_name_to_path(root_dir, name)
        if not mod_path.exists():
            raise BundleError(
                "module not found: "
                + name
                + "\n  required by: "
                + str(required_by)
                + "\n  expected at: "
                + str(mod_path)
            )

        visiting.add(name)
        source_full = _read_text(mod_path)
        source = _strip_tests(source_full)

        for ref in find_static_requires(source, source_file=str(mod_path)):
            visit_module(ref.module, mod_path)

        visiting.remove(name)
        seen.add(name)
        modules.append(ResolvedModule(name=name, path=mod_path, source=source))

    for ref in find_static_requires(entry_source, source_file=str(entry_path)):
        visit_module(ref.module, entry_path)

    return BundlePlan(
        entry_path=entry_path,
        root_dir=root_dir,
        modules=modules,
        entry_source=entry_source,
    )
