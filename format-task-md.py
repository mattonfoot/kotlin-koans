#!/usr/bin/env python3

"""Format koan task.md for readable console output.

- stdlib-only (no external dependencies)
- optional ANSI colors when stdout is a TTY (respects NO_COLOR)
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import sys
import textwrap


LINK_RE = re.compile(r"\[([^\]]+)\]\(([^)]+)\)")
BOLD_RE = re.compile(r"(\*\*|__)(.+?)\1")
ITALIC_RE = re.compile(r"(?<!\*)\*(?!\*)(.+?)(?<!\*)\*(?!\*)|_(.+?)_")
INLINE_CODE_RE = re.compile(r"`([^`]+)`")

URL_IN_PARENS_RE = re.compile(r"\((https?://[^)]+)\)")
INLINE_CODE_QUOTED_RE = re.compile(r"'([^']+)'")
LIST_PREFIX_RE = re.compile(r"^((-|\*|\d+\.)\s+)(.*)$")


class Ansi:
    reset = "\x1b[0m"
    bold = "\x1b[1m"
    dim = "\x1b[2m"

    cyan = "\x1b[36m"
    bright_cyan = "\x1b[96m"
    yellow = "\x1b[33m"
    blue = "\x1b[34m"
    magenta = "\x1b[35m"


def _use_color(mode: str) -> bool:
    mode = mode.lower()
    if mode == "never":
        return False
    if mode == "always":
        return True

    # auto
    if os.environ.get("NO_COLOR") is not None:
        return False
    if os.environ.get("TERM", "") == "dumb":
        return False
    if os.environ.get("FORCE_COLOR") in {"1", "true", "yes"}:
        return True
    return sys.stdout.isatty()


def _cleanup_inline(s: str) -> str:
    s = LINK_RE.sub(r"\1 (\2)", s)
    s = INLINE_CODE_RE.sub(lambda m: f"'{m.group(1)}'", s)
    s = BOLD_RE.sub(r"\2", s)

    # Handle *italic* and _italic_ (keep the content).
    def italic_repl(m: re.Match[str]) -> str:
        return m.group(1) or m.group(2) or ""

    s = ITALIC_RE.sub(italic_repl, s)
    return s


def _wrap_paragraph(lines: list[str], width: int) -> list[str]:
    text = " ".join(l.strip() for l in lines).strip()
    if not text:
        return [""]
    return textwrap.fill(text, width=width).splitlines()


def _style_line(line: str, *, color: bool, in_code: bool, heading: bool, underline: bool) -> str:
    if not color:
        return line

    if in_code:
        return f"{Ansi.dim}{line}{Ansi.reset}"

    if underline:
        return f"{Ansi.dim}{line}{Ansi.reset}"

    if heading:
        return f"{Ansi.bold}{Ansi.bright_cyan}{line}{Ansi.reset}"

    # List prefix
    m = LIST_PREFIX_RE.match(line)
    if m:
        prefix, body = m.group(1), m.group(3)
        line = f"{Ansi.magenta}{prefix}{Ansi.reset}{body}"

    # URLs inside (...) (after wrapping)
    line = URL_IN_PARENS_RE.sub(lambda m: f"({Ansi.blue}{m.group(1)}{Ansi.reset})", line)

    # Inline code rendered as 'code'
    line = INLINE_CODE_QUOTED_RE.sub(lambda m: f"{Ansi.yellow}'{m.group(1)}'{Ansi.reset}", line)

    return line


def format_markdown(md: str, *, width: int, color: bool) -> str:
    out: list[tuple[str, dict[str, bool]]] = []
    paragraph: list[str] = []
    in_code = False

    def flush_paragraph() -> None:
        nonlocal paragraph
        if paragraph:
            for l in _wrap_paragraph(paragraph, width):
                out.append((l, {"in_code": False, "heading": False, "underline": False}))
            paragraph = []

    for raw in md.splitlines():
        line = raw.rstrip("\n")
        stripped = line.strip()

        if stripped.startswith("```"):
            flush_paragraph()
            in_code = not in_code
            if in_code:
                out.append(("", {"in_code": False, "heading": False, "underline": False}))
                out.append(("--- code ---", {"in_code": True, "heading": False, "underline": False}))
            else:
                out.append(("---", {"in_code": True, "heading": False, "underline": False}))
                out.append(("", {"in_code": False, "heading": False, "underline": False}))
            continue

        if in_code:
            out.append(("    " + line, {"in_code": True, "heading": False, "underline": False}))
            continue

        if not stripped:
            flush_paragraph()
            out.append(("", {"in_code": False, "heading": False, "underline": False}))
            continue

        # Headings
        m = re.match(r"^(#{1,6})\s+(.*)$", stripped)
        if m:
            flush_paragraph()
            level = len(m.group(1))
            text = _cleanup_inline(m.group(2)).strip()
            out.append(("", {"in_code": False, "heading": False, "underline": False}))
            if level <= 2:
                title = text.upper()
                out.append((title, {"in_code": False, "heading": True, "underline": False}))
                out.append(("=" * len(text), {"in_code": False, "heading": False, "underline": True}))
            else:
                out.append((text, {"in_code": False, "heading": True, "underline": False}))
            out.append(("", {"in_code": False, "heading": False, "underline": False}))
            continue

        # Lists: do not wrap across bullet boundaries.
        if re.match(r"^(-|\*|\d+\.)\s+", stripped):
            flush_paragraph()
            out.append((_cleanup_inline(stripped), {"in_code": False, "heading": False, "underline": False}))
            continue

        paragraph.append(_cleanup_inline(stripped))

    flush_paragraph()

    # Trim trailing blank lines
    while out and out[-1][0] == "":
        out.pop()

    styled = [
        _style_line(line, color=color, in_code=meta["in_code"], heading=meta["heading"], underline=meta["underline"])
        for line, meta in out
    ]
    return "\n".join(styled) + "\n"


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(add_help=False)
    p.add_argument("path")
    p.add_argument("--color", choices=["auto", "always", "never"], default="auto")
    p.add_argument("--width", type=int)
    args = p.parse_args(argv[1:])

    width = args.width
    if width is None:
        width = min(shutil.get_terminal_size((100, 20)).columns, 110)

    with open(args.path, "r", encoding="utf-8") as f:
        md = f.read()

    sys.stdout.write(format_markdown(md, width=width, color=_use_color(args.color)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
