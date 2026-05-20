from __future__ import annotations

from dataclasses import dataclass
from typing import Iterable


@dataclass(frozen=True)
class RequireRef:
    module: str
    source_file: str


def _is_ident_char(ch: str) -> bool:
    return ch.isalnum() or ch == "_"


def _skip_ws(src: str, i: int) -> int:
    n = len(src)
    while i < n and src[i].isspace():
        i += 1
    return i


def _scan_static_requires(source: str, *, source_file: str) -> list[RequireRef]:
    refs: list[RequireRef] = []
    i = 0
    n = len(source)
    in_string: str | None = None

    while i < n:
        ch = source[i]

        if in_string:
            if ch == "\\" and i + 1 < n:
                i += 2
                continue
            if ch == in_string:
                in_string = None
            i += 1
            continue

        if ch in ("'", '"'):
            in_string = ch
            i += 1
            continue

        # Comments
        if ch == "-" and i + 1 < n and source[i + 1] == "-":
            # Block comment --[[ ... ]]
            if i + 3 < n and source[i + 2] == "[" and source[i + 3] == "[":
                i += 4
                while i + 1 < n and not (source[i] == "]" and source[i + 1] == "]"):
                    i += 1
                i = i + 2 if i + 1 < n else n
                continue

            # Single-line comment
            i += 2
            while i < n and source[i] != "\n":
                i += 1
            continue

        # Look for require token outside strings/comments
        if source.startswith("require", i):
            prev = source[i - 1] if i > 0 else ""
            nxt = source[i + 7] if i + 7 < n else ""
            if (prev and _is_ident_char(prev)) or (nxt and _is_ident_char(nxt)):
                i += 1
                continue

            j = _skip_ws(source, i + 7)
            if j >= n or source[j] != "(":
                i += 1
                continue

            j = _skip_ws(source, j + 1)
            if j >= n or source[j] not in ("'", '"'):
                i += 1
                continue

            quote = source[j]
            j += 1
            start = j
            while j < n:
                if source[j] == "\\" and j + 1 < n:
                    j += 2
                    continue
                if source[j] == quote:
                    break
                j += 1

            if j >= n or source[j] != quote:
                i += 1
                continue

            name = source[start:j].strip()
            j += 1
            j = _skip_ws(source, j)
            if j >= n or source[j] != ")":
                i += 1
                continue

            if name:
                refs.append(RequireRef(module=name, source_file=source_file))
            i = j + 1
            continue

        i += 1

    return refs


def find_static_requires(source: str, *, source_file: str) -> list[RequireRef]:
    return _scan_static_requires(source, source_file=source_file)


def iter_require_names(source: str) -> Iterable[str]:
    for ref in find_static_requires(source, source_file="<memory>"):
        yield ref.module
