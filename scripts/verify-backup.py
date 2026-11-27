#!/usr/bin/env python3
"""Compare two memory backups produced in this format.

A backup lists entries as `## ID <n> — <topic>` sections, each with a fenced
```text block holding the stored content.

Usage:
    verify-backup.py --old old.md --new new.md
    verify-backup.py --old old.md --new new.md --require "NO HARD-CODED IDs"
    verify-backup.py --self-test

Exit codes: 0 = nothing missing, 1 = differences, 2 = usage or parse error.
"""
from __future__ import annotations

import argparse
import re
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

HEADING = re.compile(r"^## ID (\d+) — (.+)$", re.MULTILINE)
CONTENT = re.compile(r"```text\n(.*?)\n```", re.DOTALL)


@dataclass(frozen=True)
class Entry:
    id: int
    topic: str
    content: str


def parse(path: Path) -> dict[int, Entry]:
    text = path.read_text(encoding="utf-8")
    headings = list(HEADING.finditer(text))
    if not headings:
        raise ValueError(f"{path}: no '## ID <n> — <topic>' sections found")
    entries: dict[int, Entry] = {}
    for index, match in enumerate(headings):
        start = match.end()
        end = headings[index + 1].start() if index + 1 < len(headings) else len(text)
        block = CONTENT.search(text, start, end)
        if block is None:
            raise ValueError(f"{path}: entry {match.group(1)} has no ```text block")
        entry_id = int(match.group(1))
        entries[entry_id] = Entry(
            id=entry_id,
            topic=match.group(2).strip().strip("`"),
            content=block.group(1),
        )
    return entries


def compare(old: dict[int, Entry], new: dict[int, Entry]) -> tuple[list[int], list[int], list[int]]:
    missing = sorted(i for i in old if i not in new)
    changed = sorted(i for i in old if i in new and old[i].content != new[i].content)
    added = sorted(i for i in new if i not in old)
    return missing, changed, added


def report(old_path: Path, new_path: Path, required: list[str]) -> int:
    try:
        old = parse(old_path)
        new = parse(new_path)
    except (OSError, ValueError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 2

    missing, changed, added = compare(old, new)
    print(f"old: {len(old)} entries — {old_path}")
    print(f"new: {len(new)} entries — {new_path}")

    if missing:
        print(f"MISSING in new: {missing}")
    if changed:
        print(f"CHANGED content: {changed}")
    if added:
        print(f"added since old: {added}")

    new_text = new_path.read_text(encoding="utf-8")
    absent = [phrase for phrase in required if phrase not in new_text]
    if absent:
        print("PHRASES not found in new:")
        for phrase in absent:
            print(f"  - {phrase}")

    if missing or changed or absent:
        print("RESULT: not safe to delete the old backup")
        return 1
    print("RESULT: every old entry is present and unchanged — safe to delete")
    return 0


def self_test() -> int:
    base = "# Backup\n\n## ID {i} — topic\n\n- Wichtigkeit: 4\n\n```text\n{body}\n```\n"
    old_text = base.format(i=1, body="eins") + "\n" + base.format(i=2, body="zwei")
    same_text = base.format(i=1, body="eins") + "\n" + base.format(i=2, body="zwei") + "\n" + base.format(i=3, body="drei")
    changed_text = base.format(i=1, body="eins geändert") + "\n" + base.format(i=2, body="zwei")
    missing_text = base.format(i=1, body="eins")

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        cases = {
            "identical_plus_new": (old_text, same_text, 0),
            "changed": (old_text, changed_text, 1),
            "missing": (old_text, missing_text, 1),
        }
        for name, (old_body, new_body, expected) in cases.items():
            old_path = root / f"{name}-old.md"
            new_path = root / f"{name}-new.md"
            old_path.write_text(old_body, encoding="utf-8")
            new_path.write_text(new_body, encoding="utf-8")
            print(f"--- {name}")
            code = report(old_path, new_path, [])
            if code != expected:
                print(f"SELF-TEST FAILED: {name} returned {code}, expected {expected}", file=sys.stderr)
                return 1
    print("SELF-TEST OK")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Compare two memory backups.")
    parser.add_argument("--old", type=Path, help="backup that must be fully contained")
    parser.add_argument("--new", type=Path, help="backup to check")
    parser.add_argument("--require", action="append", default=[], metavar="TEXT",
                        help="phrase that must appear in the new backup (repeatable); "
                             "case-sensitive, write it exactly as it appears in the store")
    parser.add_argument("--self-test", action="store_true", help="run built-in checks")
    args = parser.parse_args(argv)

    if args.self_test:
        return self_test()
    if args.old is None or args.new is None:
        parser.error("either --self-test or both --old and --new are required")
    return report(args.old, args.new, args.require)


if __name__ == "__main__":
    raise SystemExit(main())
