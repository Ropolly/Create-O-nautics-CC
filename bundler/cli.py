from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from pathlib import Path

from .emitter import emit_bundle
from .resolver import BundleError, build_bundle_plan, infer_root_dir


@dataclass(frozen=True)
class ProjectConfig:
    entry: str
    output: str
    root: str | None = None


def _load_project(path: Path) -> ProjectConfig:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        raise BundleError(f"project file not found: {path}")
    except json.JSONDecodeError as e:
        raise BundleError(f"invalid project JSON: {path}: {e}")

    if not isinstance(data, dict):
        raise BundleError(f"invalid project JSON: {path}: expected object")

    entry = data.get("entry")
    output = data.get("output")
    root = data.get("root")

    if not isinstance(entry, str) or not entry:
        raise BundleError(f"invalid project JSON: {path}: missing/invalid 'entry'")
    if not isinstance(output, str) or not output:
        raise BundleError(f"invalid project JSON: {path}: missing/invalid 'output'")
    if root is not None and (not isinstance(root, str) or not root):
        raise BundleError(f"invalid project JSON: {path}: invalid 'root'")

    return ProjectConfig(entry=entry, output=output, root=root)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="bundle")
    parser.add_argument("entry", nargs="?")
    parser.add_argument("output", nargs="?")
    parser.add_argument("--root", dest="root")
    parser.add_argument("--project", dest="project")

    ns = parser.parse_args(argv)

    try:
        if ns.project:
            proj_path = Path(ns.project)
            proj = _load_project(proj_path)

            entry_path = Path(proj.entry)
            output_path = Path(proj.output)
            root_dir = Path(proj.root) if proj.root else infer_root_dir(entry_path)
        else:
            if not ns.entry or not ns.output:
                parser.error("expected: bundle <entry> <output> [--root ROOT] or bundle --project bundle.json")

            entry_path = Path(ns.entry)
            output_path = Path(ns.output)
            root_dir = Path(ns.root) if ns.root else infer_root_dir(entry_path)

        plan = build_bundle_plan(entry_path=entry_path, root_dir=root_dir)
        bundled = emit_bundle(plan)

        # Allow output to be a directory path.
        out_str = str(output_path)
        if out_str.endswith(("/", "\\")) or (output_path.exists() and output_path.is_dir()):
            output_path.mkdir(parents=True, exist_ok=True)
            output_path = output_path / (entry_path.stem + ".lua")

        output_path.parent.mkdir(parents=True, exist_ok=True)
        output_path.write_text(bundled, encoding="utf-8")
        return 0

    except BundleError as e:
        print(f"bundle: error: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
