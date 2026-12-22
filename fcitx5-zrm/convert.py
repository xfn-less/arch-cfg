"""Convert the current four-key Moran tables to LibIME's text format."""

import argparse
import re
from pathlib import Path


ALPHABET = "abcdefghijklmnopqrstuvwxyz=;"
CODE = re.compile(r"[a-z=;]{1,4}\Z")


def read_entries(source):
    _, marker, body = source.read_text(encoding="utf-8").partition("\n...\n")
    if not marker:
        raise ValueError(f"Missing Rime dictionary header: {source}")
    for line in body.splitlines():
        if not line or line.startswith("# ") or "\t" not in line:
            continue
        word, raw_code, *_ = line.split("\t")
        yield raw_code.strip(), word


def quote(word):
    return '"' + word.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("tables", nargs="+", type=Path)
    args = parser.parse_args()

    entries = {}
    skipped = 0
    for table in args.tables:
        for code, word in read_entries(table):
            if not word or not CODE.fullmatch(code):
                skipped += 1
                continue
            entries.setdefault(code, {})[word] = None
    if not entries:
        raise ValueError("No entries matched the four-key alphabet")

    with args.output.open("w", encoding="utf-8") as output:
        output.write(f"KeyCode={ALPHABET}\nLength=4\n[Data]\n")
        for code, words in entries.items():
            for word in words:
                output.write(f"{code} {quote(word)}\n")

    print(f"Wrote {sum(map(len, entries.values()))} entries; skipped {skipped} outside the four-key table.")


if __name__ == "__main__":
    main()
