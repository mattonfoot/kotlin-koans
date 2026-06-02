#!/usr/bin/env python3

"""Format JUnit Console output for readability.

Goals:
- Dim stacktrace blocks (the lines starting with "=>" and subsequent indented lines)
- Keep output otherwise intact so it still looks like JUnit
- Stdlib-only; ANSI color when stdout is a TTY (respects NO_COLOR)

Used by the root Makefile to avoid shell pipelines (keeps exit codes correct).
"""

from __future__ import annotations

import argparse
import os
import sys


class Ansi:
    reset = "\x1b[0m"
    bold = "\x1b[1m"
    dim = "\x1b[2m"


def use_color(mode: str) -> bool:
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


def format_output(text: str, *, color: bool) -> str:
    out: list[str] = []
    in_stack = False

    for raw in text.splitlines(True):
        line = raw.rstrip("\n")

        # Start of stacktrace block.
        if line.lstrip().startswith("=> "):
            in_stack = True
            out.append(f"{Ansi.dim}{line}{Ansi.reset}" if color else line)
            continue

        if in_stack:
            if not line.strip():
                in_stack = False
                out.append(line)
                continue
            # Most stacktrace lines are indented; dim everything until blank line.
            out.append(f"{Ansi.dim}{line}{Ansi.reset}" if color else line)
            continue

        # De-emphasize the summary block a bit (optional but improves scanability).
        if line.startswith("Test run finished after") or (line.startswith("[") and line.endswith("]")):
            out.append(f"{Ansi.dim}{line}{Ansi.reset}" if color else line)
            continue

        out.append(line)

    return "\n".join(out) + ("" if text.endswith("\n") else "")


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(add_help=False)
    p.add_argument("path")
    p.add_argument("--color", choices=["auto", "always", "never"], default="auto")
    args = p.parse_args(argv[1:])

    with open(args.path, "r", encoding="utf-8", errors="replace") as f:
        text = f.read()

    sys.stdout.write(format_output(text, color=use_color(args.color)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
