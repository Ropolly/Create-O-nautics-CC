from __future__ import annotations

import shutil
import subprocess
import unittest
from pathlib import Path

from bundler.emitter import emit_bundle
from bundler.resolver import build_bundle_plan


def _bundle_fixture(name: str) -> Path:
    base = Path(__file__).parent / name
    src = base / "src"
    dist = base / "dist"
    dist.mkdir(parents=True, exist_ok=True)

    out_path = dist / "bundle.lua"

    plan = build_bundle_plan(entry_path=src / "main.lua", root_dir=src)
    out_path.write_text(emit_bundle(plan), encoding="utf-8")

    return out_path


def _read(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def _count(haystack: str, needle: str) -> int:
    return haystack.count(needle)


def _lua_available() -> bool:
    return shutil.which("lua") is not None


def _run_lua(path: Path, cwd: Path) -> str:
    proc = subprocess.run(
        ["lua", str(path)],
        cwd=str(cwd),
        capture_output=True,
        text=True,
        check=True,
    )
    return proc.stdout.replace("\r\n", "\n").strip("\n")


class TestComplexProjects(unittest.TestCase):
    def test_project_deep_graph(self) -> None:
        out_path = _bundle_fixture("project_deep_graph")
        self.assertTrue(out_path.exists())

        lua_src = _read(out_path)

        modules = [
            "app.controller",
            "app.service",
            "domain.inventory",
            "domain.pricing",
            "domain.receipt",
            "util.math",
            "util.strings",
            "util.table",
        ]

        for mod in modules:
            self.assertEqual(
                1,
                _count(lua_src, f"-- BEGIN MODULE: {mod}\n"),
                msg=f"expected exactly one wrapper for module {mod}",
            )

        begin_entry = lua_src.find("-- BEGIN ENTRY:")
        self.assertNotEqual(-1, begin_entry)

        for mod in modules:
            self.assertLess(
                lua_src.find(f"-- BEGIN MODULE: {mod}\n"),
                begin_entry,
                msg="expected modules to be emitted before entry",
            )

        if _lua_available():
            got = _run_lua(out_path, cwd=out_path.parent)
            self.assertEqual(
                "DeepGraph: WATER x3 total=7.50 receipt=WATER|3|7.50",
                got,
            )

    def test_project_comments_and_strings(self) -> None:
        out_path = _bundle_fixture("project_comments_and_strings")
        self.assertTrue(out_path.exists())

        lua_src = _read(out_path)

        # Ensure fake requires weren't included as bundled modules.
        self.assertNotIn("-- BEGIN MODULE: missing.comment\n", lua_src)
        self.assertNotIn("-- BEGIN MODULE: missing.block\n", lua_src)
        self.assertNotIn("-- BEGIN MODULE: missing.string\n", lua_src)

        # Real modules should be present.
        for mod in ("real.alpha", "real.beta", "helpers.formatter"):
            self.assertIn(f"-- BEGIN MODULE: {mod}\n", lua_src)

        if _lua_available():
            got = _run_lua(out_path, cwd=out_path.parent)
            self.assertEqual("CS: Alpha->Beta", got)

    def test_project_computercraft_style(self) -> None:
        out_path = _bundle_fixture("project_computercraft_style")
        self.assertTrue(out_path.exists())

        lua_src = _read(out_path)

        self.assertIn("-- BEGIN MODULE: cc.turtle\n", lua_src)
        self.assertIn("-- BEGIN ENTRY:", lua_src)

        if _lua_available():
            got = _run_lua(out_path, cwd=out_path.parent)
            # Sorted keys in serializer: fuel then label.
            self.assertEqual("CCStyle: {fuel=100,label=demo}", got)


if __name__ == "__main__":
    unittest.main()
